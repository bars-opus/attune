// Round 1 Task 12: "Remind me again" from a single-item reminder, and the
// plan menu's "Tell me when {First} changes this plan".
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

FakePlanningGateway _gateway({bool ticked = false, bool muted = false}) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(activityMuted: muted, blocks: [
            fakeBlockJson(id: 'c', payload: {'title': 'Bills'}, items: [
              fakeItemJson(id: 'i1', text: 'Pay water', checkedAt: ticked ? '2026-12-01T10:00:00Z' : null),
            ]),
          ]),
      'snooze_planning_item_reminder': (_) => null,
      'set_planning_activity_muted': (_) => null,
    });

Future<void> _open(WidgetTester tester, FakePlanningGateway g, {bool offerSnooze = true, bool flag = true}) async {
  await tester.pumpWidget(planningTestApp(
    g,
    PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1', highlightItemId: 'i1', offerSnooze: offerSnooze),
    workspaceR1: flag,
  ));
  await tester.pumpAndSettle();
}

DateTime _until(FakePlanningGateway g) =>
    DateTime.parse(g.callsTo('snooze_planning_item_reminder').single['p_until'] as String);

void main() {
  testWidgets('opened from a reminder: the snooze sheet; otherwise not', (tester) async {
    await _open(tester, _gateway());
    expect(find.text('Remind me again'), findsOneWidget);
    expect(find.text('In 1 hour'), findsOneWidget);
    expect(find.text('Tomorrow morning'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Remind me again'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _open(tester, _gateway(), offerSnooze: false);
    expect(find.text('Remind me again'), findsNothing);
  });

  testWidgets('"In 1 hour" snoozes the item for an hour', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    final before = DateTime.now();
    await tester.tap(find.text('In 1 hour'));
    await tester.pumpAndSettle();
    expect(g.callsTo('snooze_planning_item_reminder').single['p_id'], 'i1');
    final until = _until(g);
    expect(until.difference(before.add(const Duration(hours: 1))).inSeconds.abs(), lessThan(60));
    expect(find.text('Remind me again'), findsNothing);
  });

  testWidgets('"Tomorrow morning" snoozes until 09:00 tomorrow, local', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    await tester.tap(find.text('Tomorrow morning'));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    expect(_until(g).toLocal(), DateTime(now.year, now.month, now.day + 1, 9));
  });

  testWidgets('a ticked item, or the round off: no sheet', (tester) async {
    await _open(tester, _gateway(ticked: true));
    expect(find.text('Remind me again'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _open(tester, _gateway(), flag: false);
    expect(find.text('Remind me again'), findsNothing);
  });

  testWidgets('the plan menu: "Tell me when Kofi changes this plan", ticked by default; tapping mutes', (tester) async {
    final g = _gateway();
    await _open(tester, g, offerSnooze: false);
    await tester.tap(find.byTooltip('Plan options'));
    await tester.pumpAndSettle();
    expect(find.text('Tell me when Kofi changes this plan'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget, reason: 'ticked by default');
    await tester.tap(find.text('Tell me when Kofi changes this plan'));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_activity_muted').single, {'p_entry_id': 'e1', 'p_muted': true});
    await tester.tap(find.byTooltip('Plan options'));
    await tester.pumpAndSettle();
    expect(find.text('Tell me when Kofi changes this plan'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing, reason: 'muted: not ticked');
  });

  testWidgets('the round off: no activity row', (tester) async {
    await _open(tester, _gateway(), offerSnooze: false, flag: false);
    await tester.tap(find.byTooltip('Plan options'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tell me when'), findsNothing);
  });
}
