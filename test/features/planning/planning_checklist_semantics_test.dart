// Round 3 final review I4, applied to Round 1's checklist row: the row's
// checkbox is one screen-reader node (its label says the item and done/not
// done) and it must still have a tap action that ticks the item.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

void main() {
  testWidgets('screen reader: a checklist row ticks from its tap action', (tester) async {
    final semantics = tester.ensureSemantics();
    final g = FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              fakeBlockJson(id: 'cl', payload: {'title': 'Packing'}, items: [fakeItemJson(id: 'i1', text: 'Passport')]),
            ],
          ),
      'set_planning_block_item_checked':
          (p) => {...fakeItemJson(id: 'i1', text: 'Passport'), 'checked_at': '2026-12-05T10:00:00Z'},
    });
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    tester.semantics.tap(find.semantics.byLabel(RegExp(r'^Passport, not done')));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single, containsPair('p_id', 'i1'));
    expect(g.callsTo('set_planning_block_item_checked').single['p_checked'], true);
    semantics.dispose();
  });
}
