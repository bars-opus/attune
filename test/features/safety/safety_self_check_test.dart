// Spec 8 (research 06 F14; plan review I1, M1): the private safety check.
// Four items (clinician sign-off pending: [DRAFT]), each yes / no / prefer
// not to say; the answers go to the server and are never shown again; the
// card shown at the end comes from the server.
import 'package:attune/features/safety/self_check/safety_self_check_screen.dart';
import 'package:attune/features/safety/self_check/safety_self_check_service.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Fake extends SafetySelfCheckService {
  _Fake(this.card);
  final String card;
  Map<String, String>? sent;

  @override
  Future<String> submit(
    String relationshipId,
    Map<String, String> answers,
  ) async {
    sent = answers;
    if (card == 'throw') throw Exception('offline');
    return card;
  }
}

Future<_Fake> _pump(WidgetTester t, String card) async {
  t.view.physicalSize = const Size(1170, 4000);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  final fake = _Fake(card);
  await t.pumpWidget(
    ProviderScope(
      overrides: [safetySelfCheckServiceProvider.overrideWithValue(fake)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => const MaterialApp(
              // The page count's words (one question to a page, 2026-12-02).
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SafetySelfCheckScreen(relationshipId: 'r1'),
            ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return fake;
}

/// One question to a page (owner 2026-12-02): answer [item], then the
/// bottom button (Continue, or Done on the last).
Future<void> _answer(WidgetTester t, int item, String label) async {
  final chip = find.byKey(ValueKey('safety-q$item-$label'));
  await t.tap(chip);
  await t.pump();
  await t.tap(
    find.widgetWithText(FilledButton, item == 4 ? 'Done' : 'Continue'),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'four items, one to a page; each must be answered to go on',
    (t) async {
      final fake = await _pump(t, 'none');
      expect(find.bySemanticsLabel('Step 1 of 4'), findsOneWidget);
      expect(find.textContaining('never stored'), findsOneWidget);
      expect(
        t
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
            .onPressed,
        isNull,
      );
      await _answer(t, 1, 'no');
      expect(find.bySemanticsLabel('Step 2 of 4'), findsOneWidget);
      await _answer(t, 2, 'prefer_not');
      // Back keeps what was chosen.
      await t.tap(find.byTooltip('Back'));
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Step 2 of 4'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Continue'));
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Step 3 of 4'), findsOneWidget);
      await _answer(t, 3, 'no');
      await _answer(t, 4, 'yes');
      expect(fake.sent, {
        'q1': 'no',
        'q2': 'prefer_not',
        'q3': 'no',
        'q4': 'yes',
      });
    },
  );

  // Back on the first question, and close, leave at once (a maybePop there
  // looped back into Back for ever and froze the phone, 2026-12-02).
  for (final how in ['Back', 'Leave the check-in']) {
    testWidgets('$how on the first question leaves', (t) async {
      await _pump(t, 'none');
      final nav = t.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const SafetySelfCheckScreen(relationshipId: 'r1'),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(SafetySelfCheckScreen), findsNWidgets(1));
      await t.tap(find.byTooltip(how));
      await t.pumpAndSettle();
      expect(find.byType(SafetySelfCheckScreen, skipOffstage: false), findsOneWidget);
    });
  }

  testWidgets('the system back on the first question leaves', (t) async {
    await _pump(t, 'none');
    final nav = t.state<NavigatorState>(find.byType(Navigator));
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const SafetySelfCheckScreen(relationshipId: 'r1'),
      ),
    );
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(SafetySelfCheckScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('the server decides the card: resources once', (t) async {
    await _pump(t, 'resources');
    for (var i = 1; i <= 4; i++) {
      await _answer(t, i, 'no');
    }
    expect(find.text("You don't have to face this alone."), findsOneWidget);
    expect(find.text('See support options'), findsOneWidget);
    // The answers are not shown back.
    expect(find.textContaining('[DRAFT]'), findsNothing);
  });

  testWidgets('all prefer-not: the plain link; no answers repeated', (t) async {
    await _pump(t, 'plain');
    for (var i = 1; i <= 4; i++) {
      await _answer(t, i, 'prefer_not');
    }
    expect(find.text('Support is here whenever you want it.'), findsOneWidget);
    expect(find.text("You don't have to face this alone."), findsNothing);
  });

  // Final review m-5: nothing is stored, so the screen never says "save".
  testWidgets('a failed send says so, without promising storage', (t) async {
    await _pump(t, 'throw');
    for (var i = 1; i <= 4; i++) {
      await _answer(t, i, 'no');
    }
    expect(find.text("Couldn't send it. Try again."), findsOneWidget);
    expect(find.textContaining('save'), findsNothing);
  });

  test('the entry row reads the same whatever was answered (I1)', () {
    expect(
      safetySelfCheckRowTitle,
      'A private check-in about how safe you feel',
    );
    expect(safetySelfCheckDue(null, DateTime(2026, 10, 18)), isTrue);
    expect(
      safetySelfCheckDue(DateTime(2026, 7, 1), DateTime(2026, 10, 18)),
      isTrue,
    );
    expect(
      safetySelfCheckDue(DateTime(2026, 9, 1), DateTime(2026, 10, 18)),
      isFalse,
    );
  });
}
