// Final review I2/I3 (plan docs/superpowers/plans/2026-12-05-journal-offline-search.md):
// queued writing syncs (and gets its crisis check) without the journal being
// opened; sign-out first tries to send it and asks before deleting it.
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/auth/presentation/widgets/logout_action.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/reflection_journal/data/models/journal_analysis.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/presentation/journal_sign_out_guard.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_journal.dart';
import 'support/journal_offline_support.dart';

List<Map<String, dynamic>> words(String t) => [
  {'insert': '$t\n'},
];

/// Writing queued offline in an earlier run, on [off]'s backend.
Future<String> _queuedEarlier(FakeJournalRepository repo, OfflineJournal off) async {
  final e = repo.addEntry(text: 'start');
  final before = JournalSync(
    store: JournalOutboxStore.forTesting(off.backend),
    repo: repo,
    userId: fakeJournalUser,
    onAnalysis: (_, JournalAnalysis __) {},
  );
  await before.start();
  repo.offline = true;
  await before.saveText(e.id, repo.blocks[e.id]!.first.id, 1, words('written last night'));
  before.dispose();
  repo.offline = false;
  return e.id;
}

ProviderContainer _container(FakeJournalRepository repo, OfflineJournal off, {bool tearDown = true}) {
  final c = ProviderContainer(overrides: [
    reflectionJournalRepositoryProvider.overrideWithValue(repo),
    ...off.overrides,
  ]);
  if (tearDown) addTearDown(c.dispose);
  return c;
}

Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _CountingSignOut extends AuthOperations {
  _CountingSignOut(super.ref);
  int calls = 0;

  @override
  Future<void> signOut() async => calls++;
}

Widget _app(Widget home) => ScreenUtilInit(designSize: const Size(390, 844), builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: home));

void main() {
  for (final on in [true, false]) {
    test('I2: the app start sends last run\'s writing, no journal screen (flag ${on ? 'on' : 'off'})', () async {
      final repo = FakeJournalRepository();
      final off = OfflineJournal(on: on);
      final id = await _queuedEarlier(repo, off);
      final c = _container(repo, off);
      c.read(journalOutboxStarterProvider);
      await _settle();
      expect(repo.blocks[id]!.first.plainText, 'written last night');
      expect(repo.analysed, [id]);
    });
  }

  test('I2: coming back online sends it', () async {
    final repo = FakeJournalRepository();
    final off = OfflineJournal();
    final id = await _queuedEarlier(repo, off);
    repo.offline = true;
    final c = _container(repo, off);
    c.read(journalOutboxStarterProvider);
    await _settle();
    repo.offline = false;
    off.online.add(true);
    await _settle();
    expect(repo.blocks[id]!.first.plainText, 'written last night');
  });

  group('I3: sign-out', () {
    Future<bool?> guard(WidgetTester t, ProviderContainer c) async {
      bool? result;
      await t.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: _app(Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await journalReadyToSignOut(context, c.read),
              child: const Text('Log out'),
            ),
          ),
        ),
      ));
      await t.tap(find.text('Log out'));
      await t.pumpAndSettle();
      return result;
    }

    testWidgets('nothing waiting: signs out, no question', (t) async {
      final repo = FakeJournalRepository();
      final c = _container(repo, OfflineJournal());
      expect(await guard(t, c), isTrue);
      expect(find.textContaining("isn't saved yet"), findsNothing);
    });

    testWidgets('waiting writing is sent first when it can be', (t) async {
      final repo = FakeJournalRepository();
      final off = OfflineJournal();
      final id = await t.runAsync(() => _queuedEarlier(repo, off));
      final c = _container(repo, off);
      expect(await guard(t, c), isTrue);
      expect(repo.blocks[id!]!.first.plainText, 'written last night');
    });

    for (final (choice, expected) in [('Keep me signed in', false), ('Sign out anyway', true)]) {
      testWidgets('still unsent: asked, $choice', (t) async {
        final repo = FakeJournalRepository();
        final off = OfflineJournal();
        await t.runAsync(() => _queuedEarlier(repo, off));
        repo.offline = true;
        final c = _container(repo, off, tearDown: false);
        bool? result;
        await t.pumpWidget(UncontrolledProviderScope(
          container: c,
          child: _app(Builder(
              builder: (context) => TextButton(
                onPressed: () async => result = await journalReadyToSignOut(context, c.read),
                child: const Text('Log out'),
              ),
            ),
          ),
        ));
        await t.tap(find.text('Log out'));
        await t.pumpAndSettle();
        expect(find.text("Some journal writing isn't saved yet. If you sign out now it will be deleted from this phone."), findsOneWidget);
        await t.tap(find.text(choice));
        await t.pumpAndSettle();
        expect(result, expected);
        await t.pumpWidget(const SizedBox());
        c.dispose(); // its retry timer goes with it
      });
    }
  });

  testWidgets('I3: Log out asks first, and Keep me signed in keeps the session', (t) async {
    final repo = FakeJournalRepository();
    final off = OfflineJournal();
    await t.runAsync(() => _queuedEarlier(repo, off));
    repo.offline = true;
    _CountingSignOut? auth;
    await t.pumpWidget(ProviderScope(
      overrides: [
        reflectionJournalRepositoryProvider.overrideWithValue(repo),
        ...off.overrides,
        authOperationsProvider.overrideWith((ref) => auth = _CountingSignOut(ref)),
      ],
      child: ScreenUtilConfig.builder(
        builder: (_) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(onPressed: () => LogoutAction.confirmAndSignOut(context), child: const Text('GO')),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.text('GO'));
    await t.pumpAndSettle();
    await t.tap(find.text('Log out'));
    await t.pumpAndSettle();
    expect(find.textContaining("isn't saved yet"), findsOneWidget);
    await t.tap(find.text('Keep me signed in'));
    await t.pumpAndSettle();
    expect(auth?.calls ?? 0, 0);
    await t.pumpWidget(const SizedBox());
  });
}
