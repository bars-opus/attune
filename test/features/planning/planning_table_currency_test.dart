// A table's money reads in its budget's currency (owner 2026-12-07): the
// budget that counts it, else the plan's first budget, else the plan's.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _tableJson() => fakeBlockJson(
  id: 't',
  type: 'table',
  sortKey: 'B',
  payload: {
    'title': 'Itinerary',
    'columns': [
      {'key': 'c1', 'label': 'Plan', 'type': 'text'},
      {'key': 'c3', 'label': 'Cost', 'type': 'money'},
    ],
  },
  items: [
    {
      ...fakeItemJson(id: 'r1', text: ''),
      'cells': {'c1': 'Hotel', 'c3': 12000},
    },
    {
      ...fakeItemJson(id: 'r2', text: ''),
      'cells': {'c1': 'Taxi', 'c3': 3000},
    },
  ],
);

Map<String, dynamic> _budgetJson(
  String id, {
  String? currency,
  String? source,
  String sortKey = 'A',
}) => {
  ...fakeBlockJson(
    id: id,
    type: 'budget',
    payload: {'title': 'Budget'},
    sortKey: sortKey,
  ),
  'target_minor': currency == null ? null : 50000,
  'target_currency': currency,
  'computed': {
    'spent_minor': 12000,
    'other_currencies': [],
    'source': source == null ? 'all' : 'table',
    'source_block_id': source,
  },
};

PlanningBlock _b(Map<String, dynamic> j) => PlanningBlock.fromJson(j);

void main() {
  final table = _b(_tableJson());

  test('no budget: the plan currency', () {
    expect(planningTableCurrency(table, [table], planCurrency: 'GHS'), 'GHS');
  });

  test('a budget that counts it: that budget\'s currency', () {
    final blocks = [
      _b(_budgetJson('b1', currency: 'EUR', sortKey: 'A')),
      _b(_budgetJson('b2', currency: 'USD', source: 't', sortKey: 'C')),
      table,
    ];
    expect(planningTableCurrency(table, blocks, planCurrency: 'GHS'), 'USD');
  });

  test('else the plan\'s first budget; one with no target yet reads as the plan', () {
    expect(
      planningTableCurrency(
        table,
        [_b(_budgetJson('b1', currency: 'EUR')), table],
        planCurrency: 'GHS',
      ),
      'EUR',
    );
    expect(
      planningTableCurrency(
        table,
        [_b(_budgetJson('b1')), table],
        planCurrency: 'GHS',
      ),
      'GHS',
    );
  });

  test('a budget on the table breaks it down in the budget\'s currency', () {
    final budget = _b(_budgetJson('b1', currency: 'USD', source: 't'));
    final chart = planningBudgetChart(
      _en,
      budget,
      [budget, table],
      planCurrency: 'GHS',
    );
    expect(chart, isNotNull);
    expect(chart!.currency, 'USD');
    expect(chart.otherCurrencies, isFalse, reason: 'the rows are not a second currency');
  });

  testWidgets('the table\'s Total and Cost field read in the budget\'s currency', (
    t,
  ) async {
    final g = FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              _budgetJson('b1', currency: 'USD', source: 't'),
              _tableJson(),
            ],
          ),
    });
    // Tall enough for the budget and the whole table at once.
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    expect(
      find.text(formatPlanningMoney(15000, 'USD'), skipOffstage: false),
      findsWidgets,
    );
    await t.ensureVisible(find.text('Add row'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add row'));
    await t.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: find.text('USD')),
      findsOneWidget,
      reason: 'the Cost field says USD',
    );
  });
}
