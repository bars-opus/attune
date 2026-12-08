// Owner 2026-12-08: a plan's Wishlist, checklist and table rows settle in
// one after another as the plan opens, rather than just showing up.
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_wishlist_model_test.dart' show wishJson, wishlistBlockJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Future<void> _open(
  WidgetTester t,
  Map<String, dynamic> block, {
  bool r2 = false,
}) async {
  await t.pumpWidget(
    planningTestApp(
      FakePlanningGateway({
        'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [block]),
        'get_planning_entry_computed': (_) => [],
      }),
      _screen,
      workspaceR2: r2,
    ),
  );
  await t.pumpAndSettle();
}

void _settles(String text) => expect(
  find.ancestor(of: find.text(text), matching: find.byType(SettleIn)),
  findsWidgets,
  reason: '$text settles in',
);

void main() {
  testWidgets('wishlist rows settle in', (t) async {
    await _open(
      t,
      wishlistBlockJson(
        items: [wishJson(id: 'w1', text: 'Lamp', owner: 'u-a')],
      ),
      r2: true,
    );
    _settles('Lamp');
  });

  testWidgets('checklist rows settle in', (t) async {
    await _open(
      t,
      fakeBlockJson(
        id: 'c',
        type: 'checklist',
        items: [fakeItemJson(id: 'i1', text: 'Milk')],
      ),
    );
    _settles('Milk');
  });

  testWidgets('table rows settle in', (t) async {
    await _open(
      t,
      fakeBlockJson(
        id: 't',
        type: 'table',
        payload: {
          'title': 'Meal plan',
          'columns': [
            {'key': 'c0', 'label': 'Day', 'type': 'text'},
          ],
        },
        items: [
          {
            ...fakeItemJson(id: 'r1', text: ''),
            'cells': {'c0': 'Mon'},
          },
        ],
      ),
    );
    _settles('Mon');
  });
}
