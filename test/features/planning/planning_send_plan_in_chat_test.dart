// A plan's own menu sends it to the couple chat as a card, no caption
// (owner 2026-12-11), through the chat's plan send; only while plan sharing
// is on, never for a template.
import 'package:attune/features/planning/presentation/planning_contact_share.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

FakePlanningGateway _gateway() => FakePlanningGateway({
  'get_planning_entry': (_) => fakeEntryDetailJson(blocks: const []),
});

Future<List<(String, PlanningPlanShare)>> _open(
  WidgetTester tester, {
  bool enabled = true,
  bool sends = true,
}) async {
  final sent = <(String, PlanningPlanShare)>[];
  await tester.pumpWidget(
    planningTestApp(
      _gateway(),
      const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
      overrides: [
        planningPlanSendEnabledProvider.overrideWith((ref) async => enabled),
        planningPlanSenderProvider.overrideWithValue((ref, rel, plan) async {
          sent.add((rel, plan));
          return sends;
        }),
      ],
    ),
  );
  await tester.pumpAndSettle();
  return sent;
}

void main() {
  testWidgets('Send in chat sends this plan to the couple chat', (
    tester,
  ) async {
    final sent = await _open(tester);
    await tester.tap(find.byTooltip('Plan options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send in chat'));
    await tester.pumpAndSettle();

    expect(sent, hasLength(1));
    expect(sent.single.$1, 'r1');
    expect(sent.single.$2.entryId, 'e1');
    expect(find.textContaining('was sent to'), findsOneWidget);
  });

  testWidgets('a chat that can’t take it says so', (tester) async {
    await _open(tester, sends: false);
    await tester.tap(find.byTooltip('Plan options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send in chat'));
    await tester.pumpAndSettle();

    expect(find.textContaining('the plan wasn’t sent'), findsOneWidget);
  });

  testWidgets('plan sharing off: no Send in chat', (tester) async {
    await _open(tester, enabled: false);
    await tester.tap(find.byTooltip('Plan options'));
    await tester.pumpAndSettle();

    expect(find.text('Send in chat'), findsNothing);
  });
}
