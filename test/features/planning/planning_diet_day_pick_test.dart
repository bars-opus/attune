// Diet (owner 2026-12-07): in the row sheet, the meal plan's Day is picked
// from Mon–Sun instead of typed, so the days stay consistent. The column
// stays text: only the sheet changes.
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _pick = ValueKey('planning-table-pick-c0');

Map<String, dynamic> _row(String id, String day) => {
  ...fakeItemJson(id: id, text: '', sortKey: 'm$id'),
  'cells': {'c0': day},
};

FakePlanningGateway _gateway({
  String? seedKey = 'diet',
  List<Map<String, dynamic>>? rows,
  Map<String, dynamic>? home,
}) => FakePlanningGateway({
  if (home != null) 'get_planning_home': (_) => home,
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        seedKey: seedKey ?? 'diet',
        categoryName: 'Diet',
        blocks: [
          fakeBlockJson(
            id: 't',
            type: 'table',
            payload: {
              'title': 'Meal plan',
              'columns': [
                {'key': 'c0', 'label': 'Day', 'type': 'text'},
                {'key': 'c1', 'label': 'Breakfast', 'type': 'text'},
              ],
            },
            items: rows ?? [_row('r1', 'Mon')],
          ),
        ],
      )..update(
        'entry',
        (e) => {...(e as Map<String, dynamic>), 'category_seed_key': seedKey},
      ),
  'save_planning_rich_item':
      (p) => {
        ...fakeItemJson(id: p['p_id'] as String),
        'cells': p['p_fields']['cells'],
      },
});

Future<void> _tapShown(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Map _sentCells(FakePlanningGateway g) =>
    (g.callsTo('save_planning_rich_item').single['p_fields'] as Map)['cells']
        as Map;

void main() {
  testWidgets('Add row: Day is picked from the week, then saved as text', (
    t,
  ) async {
    final g = _gateway();
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    await _tapShown(t, find.text('Add row'));
    expect(find.byKey(_pick), findsOneWidget);
    expect(
      find.widgetWithText(AppTextFormField, 'Day'),
      findsNothing,
      reason: 'not typed',
    );
    await t.tap(find.byKey(_pick));
    await t.pumpAndSettle();
    for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(d), findsWidgets, reason: d);
    }
    await t.tap(find.text('Wed').last);
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(AppTextFormField, 'Breakfast'),
      'Oats',
    );
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sentCells(g)['c0'], 'Wed');
    expect(_sentCells(g)['c1'], 'Oats');
  });

  testWidgets('a day typed before is kept, offered as it was', (t) async {
    final g = _gateway(rows: [_row('r1', 'monday')]);
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    await _tapShown(t, find.text('monday'));
    expect(
      find.descendant(of: find.byKey(_pick), matching: find.text('monday')),
      findsOneWidget,
    );
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sentCells(g)['c0'], 'monday', reason: 'untouched, not lost');
  });

  testWidgets('another plan\'s Day column is still typed', (t) async {
    await t.pumpWidget(planningTestApp(_gateway(seedKey: 'wedding'), _screen));
    await t.pumpAndSettle();
    await _tapShown(t, find.text('Add row'));
    expect(find.byKey(_pick), findsNothing);
    expect(find.widgetWithText(AppTextFormField, 'Day'), findsOneWidget);
  });

  // A Diet made from the gallery (before Diet was a starter) has no seed
  // key, only its template key: it picks the day too.
  testWidgets('a gallery-made Diet picks the day too', (t) async {
    final home = {
      'categories': [
        {...fakeCategoryJson(id: 'c1', name: 'Diet'), 'gallery_key': 'diet'},
      ],
    };
    await t.pumpWidget(
      planningTestApp(_gateway(seedKey: null, home: home), _screen),
    );
    await t.pumpAndSettle();
    await _tapShown(t, find.text('Add row'));
    expect(find.byKey(_pick), findsOneWidget);
  });
}
