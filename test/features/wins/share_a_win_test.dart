// Spec 7 (research 06 B2, B9 (b)): "Share a win" and the support chips.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:io';

import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show partnerNameProvider;
import 'package:attune/features/together/data/together_repository.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/wins/domain/win_card.dart';
import 'package:attune/features/wins/presentation/share_win_sheet.dart';
import 'package:attune/features/wins/presentation/support_chips_sheet.dart';
import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import '../together/together_repository_test.dart' show FakeTogetherGateway;

Widget _app(Widget home, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: home)),
      ),
    );

void main() {
  test('the ask-about-it draft: the title, then the one question; no AI', () {
    expect(
      winDraft('Got the grant!'),
      'Got the grant! What was the best part?',
    );
    expect(
      winDraft('Passed my driving test.'),
      'Passed my driving test! What was the best part?',
    );
    expect(winDraft('  new job  '), 'new job! What was the best part?');
  });

  test('cards parse from rows', () {
    final c = WinCard.fromRow({
      'event_id': 'e1',
      'title': 'Got the grant!',
      'created_at': '2026-10-18T09:00:00Z',
    });
    expect([c.eventId, c.title], ['e1', 'Got the grant!']);
  });

  testWidgets('the line names the calendar and the partner', (t) async {
    final g = FakeTogetherGateway({'share_a_win': (_) => 'e1'});
    final repo = togetherRepositoryProvider.overrideWithValue(TogetherRepository(g));
    await t.pumpWidget(_app(
      const ShareWinSheet(relationshipId: 'r1'),
      overrides: [repo, partnerNameProvider.overrideWith((ref) async => 'Harold')],
    ));
    await t.pumpAndSettle();
    expect(
      find.text('It goes on your calendar, and Harold can ask you about it.'),
      findsOneWidget,
    );
    // No name yet: "your partner", never "they".
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(
      const ShareWinSheet(relationshipId: 'r1'),
      overrides: [repo, partnerNameProvider.overrideWith((ref) async => null)],
    ));
    await t.pumpAndSettle();
    expect(
      find.text('It goes on your calendar, and your partner can ask you about it.'),
      findsOneWidget,
    );
  });

  testWidgets('a prefilled title starts ready; none starts empty', (t) async {
    final g = FakeTogetherGateway({'share_a_win': (_) => 'e1'});
    final overrides = [togetherRepositoryProvider.overrideWithValue(TogetherRepository(g))];
    await t.pumpWidget(_app(const ShareWinSheet(relationshipId: 'r1', initialTitle: 'X'), overrides: overrides));
    TextField title() => t.widget<TextField>(
        find.descendant(of: find.byKey(const ValueKey('win-title')), matching: find.byType(TextField)));
    expect(title().controller!.text, 'X');
    expect(t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Share')).onPressed, isNotNull);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_app(const ShareWinSheet(relationshipId: 'r1'), overrides: overrides));
    expect(title().controller!.text, '');
  });

  testWidgets('sharing a win sends title and note; nothing without a title', (
    t,
  ) async {
    final g = FakeTogetherGateway({'share_a_win': (_) => 'e1'});
    await t.pumpWidget(
      _app(
        const ShareWinSheet(relationshipId: 'r1'),
        overrides: [
          togetherRepositoryProvider.overrideWithValue(TogetherRepository(g)),
        ],
      ),
    );
    expect(
      t
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Share'))
          .onPressed,
      isNull,
    );
    await t.enterText(
      find.byKey(const ValueKey('win-title')),
      'Got the grant!',
    );
    await t.enterText(
      find.byKey(const ValueKey('win-note')),
      'Three years of work',
    );
    await t.pump();
    await t.tap(find.text('Share'));
    await t.pump();
    expect(g.calls.single.$1, 'share_a_win');
    expect(g.calls.single.$2, {
      'p_relationship_id': 'r1',
      'p_title': 'Got the grant!',
      'p_note': 'Three years of work',
    });
  });

  testWidgets(
    'support chips put a fixed, editable draft in the composer; they never send',
    (t) async {
      String? picked;
      await t.pumpWidget(_app(SupportChipsSheet(onPick: (d) => picked = d)));
      expect(find.text('I need to vent'), findsOneWidget);
      expect(find.text('Help me decide'), findsOneWidget);
      expect(find.text('Just sit with me'), findsOneWidget);
      await t.tap(find.text('Just sit with me'));
      expect(picked, 'Can you just sit with me for a bit?');
    },
  );

  test('no counts, totals or streaks in the feature (M15)', () {
    for (final f
        in Directory(
          'lib/features/wins',
        ).listSync(recursive: true).whereType<File>()) {
      final src = f.readAsStringSync();
      expect(
        RegExp(r'\b(count|total|streak)\b', caseSensitive: false).hasMatch(src),
        isFalse,
        reason: f.path,
      );
      expect(RegExp(r'\.length\}').hasMatch(src), isFalse, reason: f.path);
    }
  });

  // Stories Wave 3: the Together hub is kept mounted behind the privacy
  // cover, so the cards no longer refetch by being re-created on a return.
  testWidgets('the win cards refetch when Attune is on screen again, without '
      'a remount', (t) async {
    var rows = [
      {
        'event_id': 'e1',
        'title': 'Got the grant!',
        'created_at': '2026-10-18T09:00:00Z',
      },
    ];
    final g = FakeTogetherGateway({'list_win_cards': (_) => rows});
    await t.pumpWidget(
      _app(
        Consumer(
          builder:
              (_, ref, __) => Column(
                children: [
                  for (final w
                      in ref.watch(winCardsProvider('r1')).valueOrNull ??
                          const <WinCard>[])
                    Text(w.title),
                ],
              ),
        ),
        overrides: [
          togetherRepositoryProvider.overrideWithValue(TogetherRepository(g)),
          winsEnabledProvider.overrideWith((ref) async => true),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Got the grant!'), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    // The partner shared another while this phone was away.
    rows = [
      ...rows,
      {
        'event_id': 'e2',
        'title': 'Passed my test',
        'created_at': '2026-10-19T09:00:00Z',
      },
    ];
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Passed my test'), findsOneWidget);
  });
}
