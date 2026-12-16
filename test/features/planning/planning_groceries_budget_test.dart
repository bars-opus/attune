// Planning workspace Round 3, Task 8: a budget can follow a shopping list
// and then reads its Estimated total; its breakdown is one slice per aisle.
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/budget_block_view.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/tap_in_reach.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _item(String id, String text, {String? section, String? checkedAt, int? price, double? qty}) => {
  ...fakeItemJson(id: id, text: text, section: section, checkedAt: checkedAt, sortKey: 'V$id'),
  'amount_minor': price,
  'currency': price == null ? null : 'GHS',
  'quantity': qty,
};

final _list = fakeBlockJson(
  id: 'gl',
  payload: {'title': 'Saturday shop', 'mode': 'groceries'},
  items: [
    _item('1', 'Milk', section: 'Dairy', price: 150, qty: 2),
    _item('2', 'Cheese', section: 'Dairy', price: 900),
    _item('3', 'Bananas', section: 'Produce', price: 50, qty: 6),
    _item('4', 'Tomatoes', section: 'Produce', price: 400, checkedAt: '2026-12-01T10:00:00Z'),
    _item('5', 'Soap', section: 'Household'),
  ],
);

final _plainList = fakeBlockJson(id: 'cl', payload: {'title': 'Packing'});

Map<String, dynamic> _budget({String source = 'all', String? sourceId, int? target = 50000, int spent = 0}) => {
  ...fakeBlockJson(
    id: 'b1',
    type: 'budget',
    payload: {'title': 'Food budget', if (sourceId != null) 'source_block_id': sourceId},
  ),
  'target_minor': target,
  'target_currency': 'GHS',
  'computed': {'spent_minor': spent, 'other_currencies': [], 'source': source, 'source_block_id': sourceId},
};

FakePlanningGateway _gateway(List<Map<String, dynamic>> blocks) => FakePlanningGateway({
  'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks),
  'update_planning_block':
      (p) => {
        ..._budget(source: 'groceries', sourceId: (p['p_payload'] as Map)['source_block_id'] as String?),
        'payload': p['p_payload'],
        'version': 2,
      },
});

Future<void> _scrollTo(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);
  await t.pumpAndSettle();
}

Future<void> _openCounts(WidgetTester t, String label) async {
  final counts = find.widgetWithText(InfoRowWidget, label);
  await _scrollTo(t, counts);
  await t.tap(counts);
  await t.pumpAndSettle();
}

final _sheet = find.byKey(const ValueKey('planning-budget-source-sheet'));

void main() {
  testWidgets('with Round 3 on, a shopping list is a choice and choosing it saves the link', (t) async {
    final g = _gateway([_list, _plainList, _budget()]);
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    await _openCounts(t, 'Counts: All expenses');
    expect(find.descendant(of: _sheet, matching: find.text('Saturday shop - estimated total')), findsOneWidget);
    expect(find.descendant(of: _sheet, matching: find.byIcon(Icons.shopping_cart_outlined)), findsOneWidget);
    expect(
      find.descendant(of: _sheet, matching: find.text('Packing')),
      findsNothing,
      reason: 'a plain list has no prices',
    );
    await tapInReach(t, find.descendant(of: _sheet, matching: find.widgetWithText(InfoRowWidget, 'Saturday shop')));
    await t.pumpAndSettle();
    expect((g.callsTo('update_planning_block').single['p_payload'] as Map)['source_block_id'], 'gl');
    expect(find.widgetWithText(InfoRowWidget, 'Counts: Saturday shop (estimate)'), findsOneWidget);
  });

  testWidgets('with Round 3 off, no shopping list choice', (t) async {
    await t.pumpWidget(planningTestApp(_gateway([_list, _budget()]), _screen, workspaceR3: false));
    await t.pumpAndSettle();
    await _openCounts(t, 'Counts: All expenses');
    expect(find.descendant(of: _sheet, matching: find.text('Saturday shop - estimated total')), findsNothing);
  });

  testWidgets('a groceries budget with no target says Estimated total', (t) async {
    await t.pumpWidget(
      planningTestApp(
        _gateway([_list, _budget(source: 'groceries', sourceId: 'gl', target: null, spent: 2100)]),
        _screen,
      ),
    );
    await t.pumpAndSettle();
    final line = find.textContaining('No budget set. Estimated total: ');
    await _scrollTo(t, line);
    expect(line, findsOneWidget);
    expect(find.textContaining('Spent so far'), findsNothing);
  });

  testWidgets('a groceries budget with a target reads estimated, not spent', (t) async {
    await t.pumpWidget(
      planningTestApp(
        _gateway([
          _list,
          {
            ..._budget(source: 'groceries', sourceId: 'gl', spent: 2100),
            'computed': {
              'spent_minor': 2100,
              'other_currencies': [
                {'currency': 'USD', 'minor': 500},
              ],
              'source': 'groceries',
              'source_block_id': 'gl',
            },
          },
        ]),
        _screen,
      ),
    );
    await t.pumpAndSettle();
    final estimated = find.textContaining(' estimated');
    await _scrollTo(t, find.textContaining('Also estimated'));
    expect(estimated, findsWidgets);
    expect(find.textContaining('Also estimated'), findsOneWidget);
    expect(find.textContaining(' spent'), findsNothing);
  });

  test('labels: (estimate) in the Counts row', () {
    expect(planningBudgetSourceLabel(AppLocalizationsEn(), PlanningBlock.fromJson(_list)), 'Saturday shop (estimate)');
  });

  test('the breakdown is one slice per aisle of the open priced items', () {
    final blocks = [
      PlanningBlock.fromJson(_list),
      PlanningBlock.fromJson(_budget(source: 'groceries', sourceId: 'gl', target: null)),
    ];
    final chart = planningBudgetChart(_en, blocks.last, blocks, planCurrency: 'GHS')!;
    // Dairy 300 + 900; Produce 300 (the ticked tomatoes left out); Household unpriced.
    expect([for (final s in chart.slices) s.label], ['Dairy', 'Produce']);
    expect([for (final s in chart.slices) s.value], [12.0, 3.0]);
  });

  test('all in one aisle: one slice per item instead (owner 2026-12-06)', () {
    final oneAisle = fakeBlockJson(
      id: 'gl',
      payload: {'title': 'Saturday shop', 'mode': 'groceries'},
      items: [
        _item('1', 'Milk', price: 150, qty: 2),
        _item('2', 'Cheese', price: 900),
        _item('3', 'Eggs', price: 500),
      ],
    );
    final blocks = [
      PlanningBlock.fromJson(oneAisle),
      PlanningBlock.fromJson(_budget(source: 'groceries', sourceId: 'gl', target: null)),
    ];
    final chart = planningBudgetChart(_en, blocks.last, blocks, planCurrency: 'GHS');
    expect(chart, isNotNull, reason: 'three priced items have a breakdown');
    expect([for (final s in chart!.slices) s.label], ['Cheese', 'Eggs', 'Milk']);
    expect([for (final s in chart.slices) s.value], [9.0, 5.0, 3.0]);
  });
}
