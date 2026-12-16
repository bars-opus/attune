// Home & bills v2, Task 6 (docs/superpowers/plans/2026-12-08-home-bills.md):
// the Spent tab. Calendar periods (month, Jan–Mar quarters, year), what was
// paid in each per bill, and the change against the period before.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'dart:async';

import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/features/planning/domain/bill_spend.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_bills_v2_test.dart' show billJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

String _m(int minor, [String c = 'GHS']) => formatPlanningMoney(minor, c);

Map<String, dynamic> _line(
  String id,
  String text,
  int minor, {
  String currency = 'GHS',
  Map<String, int>? by,
}) => {
  'item_id': id,
  'text': text,
  'currency': currency,
  'minor': minor,
  'by': by ?? {'u-a': minor},
};

void main() {
  group('periods', () {
    final d = DateTime(2026, 12, 10);

    test('ranges', () {
      expect(planningSpendRange(PlanningSpendPeriod.month, d), (
        from: DateTime(2026, 12),
        to: DateTime(2026, 12, 31),
      ));
      expect(planningSpendRange(PlanningSpendPeriod.quarter, d), (
        from: DateTime(2026, 10),
        to: DateTime(2026, 12, 31),
      ));
      expect(planningSpendRange(PlanningSpendPeriod.year, d), (
        from: DateTime(2026),
        to: DateTime(2026, 12, 31),
      ));
    });

    test('quarter boundaries', () {
      expect(
        planningSpendRange(PlanningSpendPeriod.quarter, DateTime(2026, 3, 31)),
        (from: DateTime(2026, 1), to: DateTime(2026, 3, 31)),
      );
      expect(
        planningSpendRange(PlanningSpendPeriod.quarter, DateTime(2026, 4, 1)),
        (from: DateTime(2026, 4), to: DateTime(2026, 6, 30)),
      );
      expect(
        planningSpendRange(PlanningSpendPeriod.month, DateTime(2028, 2, 3)).to,
        DateTime(2028, 2, 29),
      );
    });

    test('step crosses years', () {
      expect(
        planningSpendStep(PlanningSpendPeriod.month, DateTime(2027, 1, 20), -1),
        DateTime(2026, 12),
      );
      expect(
        planningSpendStep(
          PlanningSpendPeriod.quarter,
          DateTime(2027, 2, 1),
          -1,
        ),
        DateTime(2026, 10),
      );
      expect(
        planningSpendStep(PlanningSpendPeriod.year, d, -1),
        DateTime(2025),
      );
    });

    test('labels', () {
      expect(planningSpendLabel(PlanningSpendPeriod.month, d), 'December 2026');
      expect(
        planningSpendLabel(PlanningSpendPeriod.quarter, d),
        'Oct–Dec 2026',
      );
      expect(planningSpendLabel(PlanningSpendPeriod.year, d), '2026');
    });
  });

  group('change', () {
    test('up, down, same; none without a previous', () {
      expect(
        planningSpendChangeLabel(_en, 11800, 10000, PlanningSpendPeriod.quarter),
        'Up 18% on last quarter',
      );
      expect(
        planningSpendChangeLabel(_en, 9500, 10000, PlanningSpendPeriod.month),
        'Down 5% on last month',
      );
      expect(
        planningSpendChangeLabel(_en, 10000, 10000, PlanningSpendPeriod.year),
        'Same as last year',
      );
      expect(
        planningSpendChangeLabel(_en, 10000, 0, PlanningSpendPeriod.month),
        isNull,
      );
    });
  });

  group('model', () {
    test('totals per currency, the plan\'s first', () {
      final s = PlanningBillSpend.fromJson({
        'lines': [
          _line('t', 'TV', 9000, currency: 'USD'),
          _line('p', 'Power', 30000),
          _line('w', 'Water', 5000),
        ],
      });
      final totals = s.totals(planCurrency: 'GHS');
      expect(totals.keys.toList(), ['GHS', 'USD']);
      expect(totals['GHS'], 35000);
      expect(s.minorFor('p', 'GHS'), 30000);
      expect(s.minorFor('x', 'GHS'), 0);
    });

    test('chart reads in the total\'s currency (minor 9)', () {
      final s = PlanningBillSpend.fromJson({
        'lines': [
          _line('t', 'TV', 900000, currency: 'USD'),
          _line('p', 'Power', 30000),
          _line('w', 'Water', 5000),
        ],
      });
      final first = s.totals(planCurrency: 'GHS').keys.first;
      expect(
        planningSpendChartFrom(_en, s.chartLines, currency: first)!.currency,
        'GHS',
      );
    });

    test('chart: a slice per bill, highest first', () {
      final s = PlanningBillSpend.fromJson({
        'lines': [_line('w', 'Water', 5000), _line('p', 'Power', 30000)],
      });
      final chart = planningSpendChartFrom(_en, s.chartLines)!;
      expect([for (final x in chart.slices) x.label], ['Power', 'Water']);
    });
  });

  group('view', () {
    FakePlanningGateway gateway({
      List<Map<String, dynamic>>? items,
      bool empty = false,
    }) => FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            seedKey: 'home_bills',
            categoryName: 'Home & bills',
            blocks: [
              fakeBlockJson(
                id: 'x',
                type: 'expenses',
                payload: {'title': 'Utilities'},
                items: items ?? [billJson('p', 'Power', due: '2026-12-15')],
              ),
            ],
          ),
      'get_planning_bill_spend':
          (p) =>
              empty
                  ? {'lines': []}
                  : p['p_from'] == '2026-12-01'
                  ? {
                    'lines': [
                      _line('p', 'Power', 11800),
                      _line('w', 'Water', 5000),
                      _line('t', 'TV', 2000, currency: 'USD'),
                    ],
                  }
                  : p['p_from'] == '2026-11-01'
                  ? {
                    'lines': [
                      _line('p', 'Power', 10000),
                      _line('w', 'Water', 5000),
                    ],
                  }
                  : {
                    'lines': [_line('p', 'Power', 40000)],
                  },
    });

    Widget app(FakePlanningGateway g, {bool on = true}) => planningTestApp(
      g,
      _screen,
      billsV2: on,
      overrides: [
        planningClockProvider.overrideWithValue(
          () => DateTime(2026, 12, 10, 10),
        ),
      ],
    );

    Future<void> openSpent(WidgetTester t) async {
      final tab = find.text('Spent');
      await t.ensureVisible(tab);
      await t.pumpAndSettle();
      await t.tap(tab);
      await t.pumpAndSettle();
    }

    testWidgets('tabs show only with the flag and bills', (t) async {
      await t.pumpWidget(app(gateway()));
      await t.pumpAndSettle();
      expect(find.text('Bills'), findsOneWidget);
      expect(find.text('Spent'), findsOneWidget);
    });

    testWidgets('flag off: no tabs', (t) async {
      await t.pumpWidget(app(gateway(), on: false));
      await t.pumpAndSettle();
      expect(find.text('Spent'), findsNothing);
    });

    testWidgets('no bills: no tabs', (t) async {
      await t.pumpWidget(
        app(gateway(items: [billJson('o', 'Taxi', repeat: false)])),
      );
      await t.pumpAndSettle();
      expect(find.text('Spent'), findsNothing);
    });

    testWidgets('Spent: this month, per bill with change, total', (t) async {
      final g = gateway();
      await t.pumpWidget(app(g));
      await t.pumpAndSettle();
      await openSpent(t);
      expect(find.text('December 2026'), findsOneWidget);
      final calls = g.callsTo('get_planning_bill_spend');
      expect(calls.first['p_block_id'], 'x');
      expect(
        {for (final c in calls) '${c['p_from']}..${c['p_to']}'},
        {'2026-12-01..2026-12-31', '2026-11-01..2026-11-30'},
      );
      expect(find.text('Power'), findsWidgets);
      expect(find.text('Up 18% on last month'), findsWidgets);
      expect(
        find.text(_m(2000, 'USD')),
        findsWidgets,
        reason: 'other currency still listed',
      );
      expect(find.byKey(const ValueKey('bill-spend-next')), findsOneWidget);
      expect(
        t
            .widget<IconButton>(find.byKey(const ValueKey('bill-spend-next')))
            .onPressed,
        isNull,
        reason: 'no future periods',
      );
    });

    testWidgets('Quarter asks for Oct–Dec; Previous steps back', (t) async {
      final g = gateway();
      await t.pumpWidget(app(g));
      await t.pumpAndSettle();
      await openSpent(t);
      await t.tap(find.text('Quarter'));
      await t.pumpAndSettle();
      expect(find.text('Oct–Dec 2026'), findsOneWidget);
      expect(
        g
            .callsTo('get_planning_bill_spend')
            .any(
              (c) => c['p_from'] == '2026-10-01' && c['p_to'] == '2026-12-31',
            ),
        isTrue,
      );
      await t.tap(find.byKey(const ValueKey('bill-spend-previous')));
      await t.pumpAndSettle();
      expect(find.text('Jul–Sep 2026'), findsOneWidget);
    });

    // Owner 2026-12-07: after a restart the flag arrives after the list;
    // the tabs appearing must not rebuild the list (it animated twice).
    testWidgets('the flag arriving late keeps the list as it is', (t) async {
      final flag = Completer<bool>();
      await t.pumpWidget(planningTestApp(
        gateway(),
        _screen,
        billsV2Flag: flag.future,
        overrides: [planningClockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 10))],
      ));
      await t.pumpAndSettle();
      expect(find.text('Spent'), findsNothing);
      final before = t.state(find.byType(AnimatedKeyedColumn).first);
      flag.complete(true);
      await t.pumpAndSettle();
      expect(find.text('Spent'), findsOneWidget);
      expect(identical(t.state(find.byType(AnimatedKeyedColumn).first), before), isTrue);
    });

    testWidgets('empty period', (t) async {
      await t.pumpWidget(app(gateway(empty: true)));
      await t.pumpAndSettle();
      await openSpent(t);
      expect(find.text('Nothing paid in this period.'), findsOneWidget);
    });
  });
}
