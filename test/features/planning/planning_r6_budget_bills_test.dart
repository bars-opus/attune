// Round 6 final review I3: the Budget breakdown reads a repeating bill as
// paid while this month's is paid, exactly like the Expenses view
// (planningBillPaidThisMonth with today from planningClockProvider).
import 'package:attune/core/widgets/charts/app_pie_chart.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _bill(String id, String text, int minor, {String? paidFor}) => {
      ...fakeItemJson(id: id, text: text, sortKey: id),
      'amount_minor': minor,
      'currency': 'GHS',
      'paid_by': 'u-a',
      'due_date': paidFor == null ? '2026-12-20' : '2027-01-01',
      'repeat_rule': {'freq': 'monthly', 'anchor_day': paidFor == null ? 20 : 1},
      'last_done': paidFor == null ? null : {'at': '2026-12-01T09:00:00Z', 'by': 'u-b', 'due_date': paidFor},
    };

Map<String, dynamic> get _budget => {
      ...fakeBlockJson(id: 'bud', type: 'budget', sortKey: 'a', payload: {'title': 'Budget'}),
      'target_minor': 300000,
      'target_currency': 'GHS',
      'computed': {'spent_minor': 154000, 'other_currencies': [], 'source': 'all', 'source_block_id': null},
    };

Future<AppPieChart> _chart(WidgetTester t, {required bool r6}) async {
  await t.pumpWidget(planningTestApp(
    FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'home_bills', categoryName: 'Home & bills', blocks: [
            _budget,
            fakeBlockJson(id: 'x', type: 'expenses', sortKey: 'b', payload: {'title': 'Bills'}, items: [
              _bill('1', 'Rent', 150000, paidFor: '2026-12-01'),
              _bill('2', 'Water', 4000),
            ]),
          ]),
    }),
    _screen,
    workspaceR6: r6,
    overrides: [planningClockProvider.overrideWithValue(() => DateTime(2026, 12, 5, 10))],
  ));
  await t.pumpAndSettle();
  await t.tap(find.text('Breakdown'));
  await t.pumpAndSettle();
  return t.widget<AppPieChart>(find.byType(AppPieChart));
}

void main() {
  testWidgets('a bill paid for this month shows as paid in the Budget breakdown', (t) async {
    final chart = await _chart(t, r6: true);
    final scheme = Theme.of(t.element(find.byType(AppPieChart))).colorScheme;
    expect([for (final s in chart.slices) s.label], ['Rent', 'Water', 'Left in budget']);
    expect(chart.slices[0].color, scheme.primary, reason: 'Rent is paid for December');
    expect(chart.slices[1].color, scheme.primary.withValues(alpha: 0.18), reason: 'Water is not');
    expect(find.text('Paid'), findsOneWidget);
  });

  testWidgets('with Round 6 off the breakdown reads the tick only', (t) async {
    final chart = await _chart(t, r6: false);
    final scheme = Theme.of(t.element(find.byType(AppPieChart))).colorScheme;
    expect(chart.slices[0].color, scheme.primary.withValues(alpha: 0.18));
    expect(find.text('Paid'), findsNothing);
  });
}
