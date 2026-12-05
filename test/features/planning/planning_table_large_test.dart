// Planning workspace Round 6, Task 9: 500-row tables build in pages of 50,
// and Add row stays until the 500 cap.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway(int n) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
            fakeBlockJson(id: 't', type: 'table', payload: {
              'title': 'Guests',
              'columns': [
                {'key': 'c0', 'label': 'Name', 'type': 'text'},
              ],
            }, items: [
              for (var i = 0; i < n; i++)
                {...fakeItemJson(id: 'r$i', text: '', sortKey: 'k${i.toString().padLeft(4, '0')}'), 'cells': {'c0': 'Guest $i'}},
            ]),
          ]),
    });

int _rows(WidgetTester tester) => find.byKey(const ValueKey('planning-table-row'), skipOffstage: false).evaluate().length;

void main() {
  testWidgets('312 rows build 50, Show more adds 50, Add row stays', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(312), _screen));
    await tester.pumpAndSettle();
    expect(_rows(tester), 50);
    final more = find.text('Show 50 more of 312', skipOffstage: false);
    expect(more, findsOneWidget);
    // The page is long; press the button itself rather than aim for it.
    tester.widget<TextButton>(find.ancestor(of: more, matching: find.byType(TextButton))).onPressed!();
    await tester.pumpAndSettle();
    expect(_rows(tester), 100);
    expect(find.text('Add row', skipOffstage: false), findsOneWidget, reason: 'the cap is 500, not 50');
  });

  testWidgets('at 500 rows Add row is gone', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(500), _screen));
    await tester.pumpAndSettle();
    expect(_rows(tester), 50);
    expect(find.text('Add row', skipOffstage: false), findsNothing);
  });

  testWidgets('paging is not flag-gated', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(120), _screen, workspaceR6: false));
    await tester.pumpAndSettle();
    expect(_rows(tester), 50);
    expect(find.text('Add row', skipOffstage: false), findsOneWidget);
  });
}
