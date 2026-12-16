// Home & bills v2, Task 2 (docs/superpowers/plans/2026-12-08-home-bills.md):
// bills repeat monthly, every 3 months or every year; a block with bills
// lists what's due first, with "Overdue" / "Due today" / "Due in N days".
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/domain/planning_bills.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> billJson(
  String id,
  String text, {
  String? due,
  String freq = 'monthly',
  bool repeat = true,
  String? paidFor,
  String sort = 'a',
  int minor = 10000,
  bool checked = false,
}) => {
  ...fakeItemJson(
    id: id,
    text: text,
    sortKey: sort,
    checkedAt: checked ? '2026-12-01T09:00:00Z' : null,
  ),
  'amount_minor': minor,
  'currency': 'GHS',
  'paid_by': 'u-a',
  'due_date': due,
  'repeat_rule': repeat ? {'freq': freq, 'anchor_day': 15} : null,
  'last_done':
      paidFor == null
          ? null
          : {'at': '2026-12-01T09:00:00Z', 'by': 'u-a', 'due_date': paidFor},
};

PlanningItem _item(Map<String, dynamic> j) => PlanningItem.fromJson(j);

FakePlanningGateway _gateway(List<Map<String, dynamic>> items) =>
    FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            seedKey: 'home_bills',
            categoryName: 'Home & bills',
            blocks: [
              fakeBlockJson(
                id: 'x',
                type: 'expenses',
                payload: {'title': 'Utilities'},
                items: items,
              ),
            ],
          ),
      'save_planning_rich_item':
          (p) => billJson(p['p_id'] as String, 'Water', due: '2026-12-20'),
    });

Widget _app(FakePlanningGateway g, {bool on = true}) => planningTestApp(
  g,
  _screen,
  billsV2: on,
  overrides: [
    planningClockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 10)),
  ],
);

void main() {
  final today = DateTime(2026, 12, 10);

  group('repeats', () {
    test('every 3 months and every year are bills; the wire round-trips', () {
      final q = _item(
        billJson('q', 'Water', due: '2027-01-15', freq: 'quarterly'),
      );
      final y = _item(
        billJson('y', 'Insurance', due: '2027-03-15', freq: 'yearly'),
      );
      expect(planningIsRepeatingBill(q), isTrue);
      expect(planningIsRepeatingBill(y), isTrue);
      expect(planningBillMonths(q), 3);
      expect(planningBillMonths(y), 12);
      expect(q.details.repeat!.toJson()['freq'], 'quarterly');
      expect(y.details.repeat!.toJson()['freq'], 'yearly');
    });

    test('a quarterly bill paid in October reads paid until January', () {
      final q = _item(
        billJson(
          'q',
          'Water',
          due: '2027-01-15',
          freq: 'quarterly',
          paidFor: '2026-10-15',
        ),
      );
      expect(planningBillPaidNow(q, DateTime(2026, 11, 2)), isTrue);
      expect(planningBillPaidNow(q, DateTime(2026, 12, 31)), isTrue);
      expect(planningBillPaidNow(q, DateTime(2027, 1, 1)), isFalse);
    });

    test('a yearly bill reads paid for twelve months', () {
      final y = _item(
        billJson(
          'y',
          'Insurance',
          due: '2027-03-15',
          freq: 'yearly',
          paidFor: '2026-03-15',
        ),
      );
      expect(planningBillPaidNow(y, DateTime(2027, 2, 28)), isTrue);
      expect(planningBillPaidNow(y, DateTime(2027, 3, 1)), isFalse);
    });
  });

  group('due tag', () {
    test('a paid bill still tags its next due date (review I1)', () {
      final rent = _item(
        billJson('r', 'Rent', due: '2027-01-01', paidFor: '2026-12-01'),
      );
      expect(planningBillDueTag(_en, rent, DateTime(2026, 12, 28)), 'Due in 4 days');
      final water = _item(
        billJson('w', 'Water', due: '2027-04-05', freq: 'quarterly', paidFor: '2027-01-05'),
      );
      expect(planningBillDueTag(_en, water, DateTime(2027, 3, 30)), 'Due in 6 days');
      final rows = planningExpenseRows(
        [_item(billJson('n', 'Bulbs', repeat: false, sort: 'a')), rent],
        const PlanningExpenseView(sort: PlanningExpenseSort.due),
        today: DateTime(2026, 12, 28),
      );
      expect([for (final i in rows) i.text], ['Rent', 'Bulbs']);
    });

    String? tag(String due) =>
        planningBillDueTag(_en, _item(billJson('b', 'B', due: due)), today);
    test('overdue, today, soon, later', () {
      expect(tag('2026-12-09'), 'Overdue');
      expect(tag('2026-12-10'), 'Due today');
      expect(tag('2026-12-11'), 'Due in 1 day');
      expect(tag('2026-12-13'), 'Due in 3 days');
      expect(tag('2026-12-17'), 'Due in 7 days');
      expect(tag('2026-12-18'), isNull);
    });
    test('none when paid now or with no due date', () {
      expect(
        planningBillDueTag(
          _en,
          _item(billJson('b', 'B', due: '2027-01-15', paidFor: '2026-12-15')),
          today,
        ),
        isNull,
      );
      expect(
        planningBillDueTag(_en, _item(billJson('b', 'B', repeat: false)), today),
        isNull,
      );
      expect(
        planningBillDueTag(
          _en,
          _item(
            billJson('b', 'B', due: '2026-12-09', repeat: false, checked: true),
          ),
          today,
        ),
        isNull,
      );
    });
  });

  test('due order: unpaid by due date, then the rest as added', () {
    final items = [
      _item(billJson('a', 'Internet', due: '2026-12-28', sort: 'a')),
      _item(billJson('b', 'TV', repeat: false, sort: 'b')),
      _item(billJson('c', 'Water', due: '2026-12-05', sort: 'c')),
      _item(
        billJson(
          'd',
          'Rent',
          due: '2027-01-15',
          paidFor: '2026-12-15',
          sort: 'd',
        ),
      ),
      _item(billJson('e', 'Power', due: '2026-12-12', sort: 'e')),
    ];
    final rows = planningExpenseRows(
      items,
      const PlanningExpenseView(sort: PlanningExpenseSort.due),
      today: today,
    );
    expect(
      [for (final i in rows) i.text],
      // Rent is paid for December; its next due date (15 Jan) still
      // orders it, ahead of TV with none (review I1).
      ['Water', 'Power', 'Internet', 'Rent', 'TV'],
    );
  });

  testWidgets('a block with bills opens in due order, with tags', (t) async {
    await t.pumpWidget(
      _app(
        _gateway([
          billJson('a', 'Internet', due: '2026-12-28', sort: 'a'),
          billJson('c', 'Water', due: '2026-12-05', sort: 'c'),
        ]),
      ),
    );
    await t.pumpAndSettle();
    expect(
      t.getTopLeft(find.text('Water')).dy,
      lessThan(t.getTopLeft(find.text('Internet')).dy),
    );
    expect(find.byKey(const ValueKey('expense-due-tag-c')), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('expense-due-tag-a')),
      findsNothing,
      reason: '18 days away',
    );
  });

  testWidgets('flag off: the order added, no tags', (t) async {
    await t.pumpWidget(
      _app(
        _gateway([
          billJson('a', 'Internet', due: '2026-12-28', sort: 'a'),
          billJson('c', 'Water', due: '2026-12-05', sort: 'c'),
        ]),
        on: false,
      ),
    );
    await t.pumpAndSettle();
    expect(
      t.getTopLeft(find.text('Internet')).dy,
      lessThan(t.getTopLeft(find.text('Water')).dy),
    );
    expect(find.text('Overdue'), findsNothing);
  });

  testWidgets('the editor picks every 3 months', (t) async {
    final g = _gateway([billJson('c', 'Water', due: '2026-12-15')]);
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await t.tap(find.text('Water'));
    await t.pumpAndSettle();
    final pick = find.byKey(const ValueKey('expense-repeat-pick'));
    await t.ensureVisible(pick);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('expense-repeat-row')), findsNothing);
    await t.tap(pick);
    await t.pumpAndSettle();
    await t.tap(find.text('Every 3 months').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final sent = g.callsTo('save_planning_rich_item').single['p_fields'] as Map;
    expect(sent['repeat'], {'freq': 'quarterly'});
  });
}
