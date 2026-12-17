// Home & bills v2, Task 4 (docs/superpowers/plans/2026-12-08-home-bills.md):
// prepaid top-ups. A top-up line has no due date and is never paid off; its
// action is "Top up" (amount + who paid), and it reads "Last top-up …".
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/domain/planning_bills.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_bills_v2_test.dart' show billJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

String _m(int minor) => formatPlanningMoney(minor, 'GHS');

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> topupJson(
  String id,
  String text, {
  int minor = 20000,
  String? lastDay,
  int? lastMinor,
  String sort = 'b',
}) => {
  ...billJson(id, text, repeat: false, minor: minor, sort: sort),
  'topup': true,
  'last_done':
      lastDay == null
          ? null
          : {
            'at': '${lastDay}T09:00:00Z',
            'by': 'u-a',
            'due_date': lastDay,
            'paid_by': 'u-b',
            'amount_minor': lastMinor ?? minor,
          },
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
      'add_planning_topup':
          (p) => topupJson(
            'k',
            'Power',
            minor: p['p_amount_minor'] as int,
            lastDay: '2026-12-10',
          ),
      'save_planning_rich_item':
          (p) => {
            ...billJson(p['p_id'] as String, 'Power', repeat: false),
            'topup': true,
          },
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

  group('model', () {
    test('reads topup and the last amount', () {
      final i = _item(
        topupJson('k', 'Power', lastDay: '2026-12-07', lastMinor: 15000),
      );
      expect(i.topup, isTrue);
      expect(i.lastDone?.amountMinor, 15000);
      expect(_item(billJson('b', 'Water')).topup, isFalse);
    });
  });

  group('planningTopupLabel', () {
    test('3 days ago, with the last amount', () {
      final i = _item(
        topupJson('k', 'Power', lastDay: '2026-12-07', lastMinor: 20000),
      );
      expect(
        planningTopupLabel(_en, i, today),
        'Last top-up 3 days ago - ${_m(20000)}',
      );
    });

    test('today and yesterday', () {
      expect(
        planningTopupLabel(
          _en,
          _item(topupJson('k', 'P', lastDay: '2026-12-10')),
          today,
        ),
        'Last top-up today - ${_m(20000)}',
      );
      expect(
        planningTopupLabel(
          _en,
          _item(topupJson('k', 'P', lastDay: '2026-12-09')),
          today,
        ),
        'Last top-up yesterday - ${_m(20000)}',
      );
    });

    test('nothing before the first top-up', () {
      expect(planningTopupLabel(_en, _item(topupJson('k', 'P')), today), isNull);
    });
  });

  group('lists', () {
    test('totals skip top-ups', () {
      final items = [
        _item(billJson('b', 'Water', minor: 5000)),
        _item(topupJson('k', 'Power', minor: 20000)),
      ];
      expect(planningExpenseTotals(items, today: today)['GHS']?.total, 5000);
    });

    test('a block with only a top-up holds bills', () {
      final b = PlanningBlock.fromJson(
        fakeBlockJson(
          id: 'x',
          type: 'expenses',
          items: [topupJson('k', 'Power')],
        ),
      );
      expect(planningBlockHasBills(b), isTrue);
    });
  });

  group('row', () {
    testWidgets('swipe says Top up; Save sends the amount and who paid', (
      t,
    ) async {
      final g = _gateway([topupJson('k', 'Power', lastDay: '2026-12-07')]);
      await t.pumpWidget(_app(g));
      await t.pumpAndSettle();
      expect(
        find.text('Last top-up 3 days ago - ${_m(20000)}'),
        findsOneWidget,
      );
      final row = find.byKey(const ValueKey('expense-k'));
      await t.ensureVisible(row);
      await t.pumpAndSettle();
      await t.drag(row, const Offset(-500, 0));
      await t.pumpAndSettle();
      expect(find.text('Top up'), findsWidgets);
      final field = find.widgetWithText(AppTextFormField, 'Amount');
      expect(t.widget<AppTextFormField>(field).controller!.text, '200.00');
      expect(find.byKey(const ValueKey('bill-amount-paid-by')), findsOneWidget);
      await t.enterText(field, '150');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final call = g.callsTo('add_planning_topup').single;
      expect(call['p_id'], 'k');
      expect(call['p_amount_minor'], 15000);
      expect(call['p_paid_by'], 'u-b', reason: 'last payer, pre-picked');
      expect(call['p_op_id'], isA<String>());
      expect(g.callsTo('set_planning_block_item_checked'), isEmpty);
    });

    testWidgets('a top-up is never struck through', (t) async {
      final g = _gateway([topupJson('k', 'Power', lastDay: '2026-12-10')]);
      await t.pumpWidget(_app(g));
      await t.pumpAndSettle();
      final amount = t.widget<Text>(find.text(_m(20000)).first);
      expect(amount.style?.decoration, isNot(TextDecoration.lineThrough));
    });
  });

  group('editor', () {
    testWidgets('Kind: Top-up hides repeat and due date, sends topup', (
      t,
    ) async {
      final g = _gateway([billJson('c', 'Power', due: '2026-12-15')]);
      await t.pumpWidget(_app(g));
      await t.pumpAndSettle();
      await t.tap(find.text('Power'));
      await t.pumpAndSettle();
      final kind = find.byKey(const ValueKey('expense-kind-pick'));
      await t.ensureVisible(kind);
      await t.pumpAndSettle();
      await t.tap(kind);
      await t.pumpAndSettle();
      await t.tap(find.text('Top-up').last);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('expense-repeat-pick')), findsNothing);
      expect(find.text('No due date'), findsNothing);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final sent =
          g.callsTo('save_planning_rich_item').single['p_fields'] as Map;
      expect(sent['topup'], true);
      expect(sent['repeat'], isNull);
      expect(sent.containsKey('repeat'), isTrue);
      expect(sent['due_date'], isNull);
    });

    testWidgets('flag off: no Kind', (t) async {
      final g = _gateway([billJson('c', 'Power', due: '2026-12-15')]);
      await t.pumpWidget(_app(g, on: false));
      await t.pumpAndSettle();
      await t.tap(find.text('Power'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('expense-kind-pick')), findsNothing);
    });
  });

  group('review minors', () {
    test('a future-dated last period is not a top-up yet (minor 7)', () {
      final i = _item({
        ...topupJson('k', 'Power'),
        'last_done': {
          'at': '2026-12-01T09:00:00Z',
          'by': 'u-a',
          'due_date': '2027-01-15',
          'amount_minor': 20000,
        },
      });
      expect(planningTopupLabel(_en, i, today), isNull);
    });

    test('the budget breakdown leaves top-ups out (minor 4)', () {
      final expenses = PlanningBlock.fromJson(
        fakeBlockJson(
          id: 'x',
          type: 'expenses',
          items: [
            billJson('w', 'Water', repeat: false, minor: 5000, sort: 'a'),
            billJson('i', 'Internet', repeat: false, minor: 3000, sort: 'b'),
            topupJson('k', 'Power', minor: 20000, sort: 'c'),
          ],
        ),
      );
      final budget = PlanningBlock.fromJson(
        fakeBlockJson(id: 'g', type: 'budget'),
      );
      final chart =
          planningBudgetChart(_en, budget, [budget, expenses], planCurrency: 'GHS')!;
      expect([for (final x in chart.slices) x.label], ['Water', 'Internet']);
    });

    testWidgets('a top-up whose answer was lost reuses its op id (minor 5)', (
      t,
    ) async {
      var calls = 0;
      final g = FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              seedKey: 'home_bills',
              categoryName: 'Home & bills',
              blocks: [
                fakeBlockJson(
                  id: 'x',
                  type: 'expenses',
                  payload: {'title': 'Utilities'},
                  items: [topupJson('k', 'Power', lastDay: '2026-12-07')],
                ),
              ],
            ),
        'add_planning_topup': (p) {
          if (calls++ == 0) throw Exception('connection reset');
          return topupJson('k', 'Power', lastDay: '2026-12-10');
        },
      });
      await t.pumpWidget(_app(g));
      await t.pumpAndSettle();
      Future<void> topUp() async {
        final row = find.byKey(const ValueKey('expense-k'));
        await t.ensureVisible(row);
        await t.pumpAndSettle();
        await t.drag(row, const Offset(-500, 0));
        await t.pumpAndSettle();
        await t.tap(find.text('Save'));
        await t.pumpAndSettle();
      }

      await topUp();
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await topUp();
      final ops = [
        for (final c in g.callsTo('add_planning_topup')) c['p_op_id'],
      ];
      expect(ops, hasLength(2));
      expect(ops[1], ops[0]);
    });
  });
}
