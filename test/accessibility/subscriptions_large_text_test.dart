// Subscriptions phase 4, accessibility pass (design §11): the paywall
// sheet, the Plan screen (free month and covered-twice), the Plus notice,
// the plan note and the Plus mark at text scale 1.0, 1.3 and 2.0 on a small
// phone: nothing overflows, buttons stay at least 48dp tall, and screen
// readers hear the Plus mark and Dismiss.
import 'package:attune/features/subscriptions/presentation/paywall_sheet.dart';
import 'package:attune/features/subscriptions/presentation/plan_screen.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plan_note_card.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:attune/features/subscriptions/presentation/widgets/premium_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/subscriptions/support/subscription_harness.dart';

const _scales = [1.0, 1.3, 2.0];

Future<void> _pump(
  WidgetTester t,
  SubsHarness h,
  Widget home,
  double scale,
) async {
  t.view.physicalSize = const Size(360 * 3, 740 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 740),
        textScaler: TextScaler.linear(scale),
      ),
      child: h.app(home),
    ),
  );
  await t.pumpAndSettle();
}

/// Every visible button is at least 48dp tall.
void _tallButtons(WidgetTester t, String where) {
  for (final type in [
    FilledButton,
    OutlinedButton,
    TextButton,
    IconButton,
    ElevatedButton,
  ]) {
    for (final e in find.byType(type).evaluate()) {
      final size = t.getSize(find.byWidget(e.widget).first);
      expect(
        size.height,
        greaterThanOrEqualTo(48),
        reason: '$where: $type ${size.height}',
      );
    }
  }
}

Widget _opener() => Scaffold(
  body: Builder(
    builder:
        (c) => Center(
          child: TextButton(
            onPressed: () => showPaywallSheet(c, topic: PaywallTopic.couples),
            child: const Text('Open'),
          ),
        ),
  ),
);

void main() {
  for (final scale in _scales) {
    testWidgets('paywall_sheet_large_text x$scale', (t) async {
      final h = SubsHarness(
        state: stateJson(
          tier: 'couples',
          source: 'trial',
          trialEndsAt: '2027-01-20T10:30:00Z',
        ),
      );
      await _pump(t, h, _opener(), scale);
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      _tallButtons(t, 'paywall');
    });

    testWidgets('plan_screen_trial_large_text x$scale', (t) async {
      final h = SubsHarness(
        state: stateJson(
          tier: 'couples',
          source: 'trial',
          trialEndsAt: '2027-01-20T10:30:00Z',
          notes: [
            noteJson(
              kind: 'trial_last',
              body:
                  "Your free month of Couples ends on Wednesday, January 20, 2027. You've been using AI sessions, 36 Questions and Pulse history. Everything you made stays.",
            ),
          ],
        ),
      );
      await _pump(t, h, const PlanScreen(), scale);
      expect(t.takeException(), isNull);
      _tallButtons(t, 'plan trial');
    });

    testWidgets('plan_screen_redundant_large_text x$scale', (t) async {
      final h = SubsHarness(
        state: stateJson(
          tier: 'couples',
          source: 'partner',
          covered: true,
          covererName: 'Kofi',
          redundant: true,
          mine: mineJson(billingIssue: true),
        ),
      );
      await _pump(t, h, const PlanScreen(), scale);
      expect(t.takeException(), isNull);
      _tallButtons(t, 'plan redundant');
    });

    testWidgets('notice_note_mark_large_text x$scale', (t) async {
      final h = SubsHarness(
        state: stateJson(
          relationshipId: null,
          notes: [
            noteJson(
              kind: 'cover_ended',
              action: 'solo',
              body:
                  "The Couples plan that covered you ended with the relationship. Everything you made stays. Solo is there if you'd like your own extras.",
            ),
          ],
        ),
      );
      await _pump(
        t,
        h,
        const Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                PremiumNotice(message: 'Pulse history is part of Plus.'),
                PlanNotesSlot(),
                PlusMark(feature: '36 Questions'),
              ],
            ),
          ),
        ),
        scale,
      );
      expect(t.takeException(), isNull);
      _tallButtons(t, 'notice/note');
      final handle = t.ensureSemantics();
      expect(
        find.bySemanticsLabel('36 Questions, Plus feature'),
        findsOneWidget,
      );
      expect(find.byTooltip('Dismiss'), findsOneWidget);
      // IconButton names itself through its tooltip, which screen readers
      // announce with the button.
      final dismiss = t.getSemantics(
        find.descendant(
          of: find.byType(PlanNoteCard),
          matching: find.byType(IconButton),
        ),
      );
      expect(dismiss.tooltip, 'Dismiss');
      expect(dismiss.hasFlag(SemanticsFlag.isButton), isTrue);
      handle.dispose();
    });
  }
}
