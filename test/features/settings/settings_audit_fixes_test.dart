// Settings audit 2026-12-03: the fixes to Your relationship (End while
// paused, Resume, About us on its own), the busy confirm, account deletion,
// log out, the outside-perspective deep link, the relationship ids and the
// installed version.
import 'dart:async';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/features/auth/presentation/widgets/logout_action.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart';
import 'package:attune/features/safety/self_check/safety_self_check_service.dart';
import 'package:attune/features/settings/data/settings_data.dart';
import 'package:attune/features/settings/models/settings_config.dart';
import 'package:attune/features/settings/screens/settings_screen.dart';
import 'package:attune/features/settings/widgets/delete_account_action.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

SettingsConfig _row(String id) => SettingsConfig(
  id: id,
  title: id,
  subtitle: '',
  icon: Icons.circle,
  type: SettingsItemType.navigation,
);

/// Builds Settings' sections inside an app with a router, so a row's tap
/// can open its sheet. Returns the sections.
Future<List<SettingsSection>> _sections(
  WidgetTester t, {
  bool showRelationship = true,
  bool relationshipPaused = false,
  SettingsConfig? aboutUs,
  List<Override> overrides = const [],
}) async {
  late List<SettingsSection> sections;
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilConfig.builder(
        builder:
            (_) => MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    sections = SettingsDataSource.getSettingsSections(
                      context,
                      'u1',
                      showRelationship: showRelationship,
                      relationshipPaused: relationshipPaused,
                      aboutUs: aboutUs,
                    );
                    return const SizedBox();
                  },
                ),
              ),
            ),
      ),
    ),
  );
  return sections;
}

List<String>? _relationshipIds(List<SettingsSection> sections) {
  for (final s in sections) {
    if (s.id == 'relationship') return [for (final i in s.items) i.id];
  }
  return null;
}

SettingsConfig _item(List<SettingsSection> sections, String id) =>
    sections.expand((s) => s.items).firstWhere((i) => i.id == id);

User _user(String id) => User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-01-01T00:00:00Z',
);

class _FailingSignOut extends AuthOperations {
  _FailingSignOut(super.ref);
  int calls = 0;

  @override
  Future<void> signOut() async {
    calls++;
    throw Exception('SocketException: secret detail');
  }
}

void main() {
  group('Your relationship (audit B1, B2, R4)', () {
    testWidgets('linked: Pause and End', (t) async {
      final s = await _sections(t);
      expect(_relationshipIds(s), ['pause_relationship', 'endRelationship']);
    });

    testWidgets('paused: Resume takes Pause\'s place; End stays', (t) async {
      final s = await _sections(t, relationshipPaused: true);
      expect(_relationshipIds(s), ['resume_relationship', 'endRelationship']);
    });

    testWidgets('a pending invite or the ending window: About us alone', (
      t,
    ) async {
      final s = await _sections(
        t,
        showRelationship: false,
        aboutUs: _row('about_us'),
      );
      expect(_relationshipIds(s), ['about_us']);
    });

    testWidgets('nothing to show: no section', (t) async {
      final s = await _sections(t, showRelationship: false);
      expect(_relationshipIds(s), isNull);
    });

    testWidgets('End while paused opens the end sheet (active-or-paused id)', (
      t,
    ) async {
      final s = await _sections(
        t,
        relationshipPaused: true,
        overrides: [
          activeRelationshipIdProvider.overrideWith((ref) async => null),
          activeOrPausedRelationshipIdProvider.overrideWith(
            (ref) async => 'r-paused',
          ),
        ],
      );
      _item(s, 'endRelationship').onTap!();
      await t.pumpAndSettle();
      expect(find.text('No active relationship to end.'), findsNothing);
      expect(find.text('End your shared space?'), findsOneWidget);
    });

    testWidgets('Resume opens its confirmation', (t) async {
      final s = await _sections(
        t,
        relationshipPaused: true,
        overrides: [
          activeOrPausedRelationshipIdProvider.overrideWith(
            (ref) async => 'r-paused',
          ),
        ],
      );
      _item(s, 'resume_relationship').onTap!();
      await t.pumpAndSettle();
      expect(find.text('Resume your shared space?'), findsOneWidget);
    });
  });

  group('relationship ids (audit B1, R3)', () {
    test('active looks up active only; End/Resume active or paused', () async {
      final asked = <List<String>>[];
      final container = ProviderContainer(
        overrides: [
          relationshipLookupUserIdProvider.overrideWithValue('u1'),
          relationshipIdLookupProvider.overrideWithValue(({
            required userId,
            required statuses,
          }) async {
            asked.add(statuses);
            return statuses.contains('paused') ? 'r-paused' : null;
          }),
        ],
      );
      addTearDown(container.dispose);
      expect(await container.read(activeRelationshipIdProvider.future), isNull);
      expect(
        await container.read(activeOrPausedRelationshipIdProvider.future),
        'r-paused',
      );
      expect(asked, [
        ['active'],
        ['active', 'paused'],
      ]);
    });

    test('a different account reads afresh', () async {
      final auth = StreamController<User?>();
      addTearDown(auth.close);
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          relationshipIdLookupProvider.overrideWithValue(
            ({required userId, required statuses}) async => 'rel-$userId',
          ),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(activeRelationshipIdProvider, (_, __) {});
      addTearDown(sub.close);
      auth.add(_user('a'));
      await Future<void>.delayed(Duration.zero);
      expect(
        await container.read(activeRelationshipIdProvider.future),
        'rel-a',
      );
      auth.add(_user('b'));
      await Future<void>.delayed(Duration.zero);
      expect(
        await container.read(activeRelationshipIdProvider.future),
        'rel-b',
      );
      auth.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(await container.read(activeRelationshipIdProvider.future), isNull);
    });
  });

  group('busy confirm (audit R1)', () {
    Future<void> open(WidgetTester t, Widget dialog) async {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        ScreenUtilConfig.builder(
          builder:
              (_) => MaterialApp(
                home: Scaffold(
                  body: Builder(
                    builder:
                        (context) => TextButton(
                          onPressed:
                              () =>
                                  BottomSheetUtils.showDocumentationBottomSheet(
                                    context: context,
                                    maxHeight: 400,
                                    widget: dialog,
                                  ),
                          child: const Text('GO'),
                        ),
                  ),
                ),
              ),
        ),
      );
      await t.tap(find.text('GO'));
      await t.pumpAndSettle();
    }

    testWidgets('busy until done, once, then closes and confirms', (t) async {
      final work = Completer<void>();
      var runs = 0;
      var confirmed = 0;
      await open(
        t,
        ConfirmationDialog(
          type: ConfirmationType.warning,
          title: 'Delete?',
          message: '',
          confirmText: 'Delete',
          onConfirmAsync: () {
            runs++;
            return work.future;
          },
          onConfirm: () => confirmed++,
        ),
      );
      await t.tap(find.text('Delete'));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Delete?'), findsOneWidget);
      // A second tap and Back do nothing while it runs.
      await t.tap(find.byType(CircularProgressIndicator), warnIfMissed: false);
      await t.binding.handlePopRoute();
      await t.pump();
      expect(runs, 1);
      expect(confirmed, 0);
      expect(find.text('Delete?'), findsOneWidget);
      work.complete();
      await t.pumpAndSettle();
      expect(find.text('Delete?'), findsNothing);
      expect(confirmed, 1);
    });

    testWidgets('without it: closes and confirms at once, as before', (
      t,
    ) async {
      var confirmed = 0;
      await open(
        t,
        ConfirmationDialog(
          type: ConfirmationType.info,
          title: 'Sure?',
          message: '',
          confirmText: 'Yes',
          onConfirm: () => confirmed++,
        ),
      );
      await t.tap(find.text('Yes'));
      await t.pumpAndSettle();
      expect(confirmed, 1);
      expect(find.text('Sure?'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  Future<GoRouter> pumpWithRouter(
    WidgetTester t,
    void Function(BuildContext context) onGo, {
    List<Override> overrides = const [],
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder:
              (_, __) => Scaffold(
                body: Builder(
                  builder:
                      (context) => TextButton(
                        onPressed: () => onGo(context),
                        child: const Text('GO'),
                      ),
                ),
              ),
        ),
        GoRoute(
          path: RouteNames.intro,
          builder: (_, __) => const Scaffold(body: Text('INTRO')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: ScreenUtilConfig.builder(
          builder:
              (_) => MaterialApp.router(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: router,
              ),
        ),
      ),
    );
    await t.tap(find.text('GO'));
    await t.pumpAndSettle();
    return router;
  }

  group('delete account (audit R2)', () {
    testWidgets('deleted, then sign-out fails: still deleted, signed out, '
        'landed on the intro', (t) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      late _FailingSignOut ops;
      var deletes = 0;
      await pumpWithRouter(
        t,
        (context) => DeleteAccountAction.confirmAndDelete(
          context,
          deleteAccount: () async => deletes++,
          clearSurfaces: () async {},
        ),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authOperationsProvider.overrideWith(
            (ref) => ops = _FailingSignOut(ref),
          ),
        ],
      );
      await t.tap(find.text('Delete permanently'));
      await t.pump();
      // The device teardown talks to plugins: let it finish for real.
      for (var i = 0; i < 20 && find.text('INTRO').evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.pumpAndSettle();
      expect(deletes, 1);
      expect(ops.calls, 1);
      expect(
        find.text('Could not delete your account. Please try again.'),
        findsNothing,
      );
      expect(find.text('Your account has been deleted.'), findsOneWidget);
      expect(find.text('INTRO'), findsOneWidget);
    });

    testWidgets('a refused deletion says so and stays', (t) async {
      await pumpWithRouter(
        t,
        (context) => DeleteAccountAction.confirmAndDelete(
          context,
          deleteAccount: () async => throw StateError('offline'),
          clearSurfaces: () async {},
        ),
      );
      await t.tap(find.text('Delete permanently'));
      await t.pumpAndSettle();
      expect(
        find.text('Could not delete your account. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('INTRO'), findsNothing);
    });
  });

  group('log out (audit R9)', () {
    testWidgets('a question, and a failure is a calm line, never the error', (
      t,
    ) async {
      await pumpWithRouter(
        t,
        LogoutAction.confirmAndSignOut,
        overrides: [
          authOperationsProvider.overrideWith((ref) => _FailingSignOut(ref)),
        ],
      );
      expect(find.text('Are you sure you want to log out?'), findsOneWidget);
      await t.tap(find.text('Log out'));
      await t.pumpAndSettle();
      expect(find.textContaining('secret detail'), findsNothing);
      expect(
        find.text(
          "Couldn't sign you out. Check your connection and try again.",
        ),
        findsOneWidget,
      );
    });
  });

  group('outside perspective deep link (audit)', () {
    Future<String?> redirect(WidgetTester t, {required bool on}) async {
      String? result;
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            safetySelfCheckEnabledProvider.overrideWith((ref) async => on),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              // Read once, as the Settings row does, before the link.
              ref.watch(safetySelfCheckEnabledProvider);
              return const SizedBox();
            },
          ),
        ),
      );
      await t.pump();
      result = outsidePerspectiveRedirect(t.element(find.byType(SizedBox)));
      return result;
    }

    testWidgets('flag off: back to Settings', (t) async {
      expect(await redirect(t, on: false), RouteNames.settings);
    });

    testWidgets('flag on: opens', (t) async {
      expect(await redirect(t, on: true), isNull);
    });
  });

  testWidgets('the Settings footer shows the installed version (audit R9)', (
    t,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Attune',
      packageName: 'com.barsopus.attune',
      version: '9.8.7',
      buildNumber: '65',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: ScreenUtilConfig.builder(
          builder:
              (_) => const MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: SettingsScreen(currentUserId: ''),
              ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.textContaining('App Version'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('App Version 9.8.7 (65)'), findsOneWidget);
  });
}
