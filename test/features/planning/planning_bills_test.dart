// Planning workspace Round 6, Task 7: the split share mirror, repeating
// bills, and totals that count this month's paid bills.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/domain/planning_bills.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _en = AppLocalizationsEn();

PlanningItem bill({
  String id = 'b1',
  int amount = 150000,
  bool repeat = true,
  String? paidFor,
  String? checkedAt,
}) =>
    PlanningItem.fromJson({
      ...fakeItemJson(id: id, text: 'Rent', checkedAt: checkedAt),
      'amount_minor': amount,
      'currency': 'GHS',
      'repeat_rule': repeat ? {'freq': 'monthly', 'anchor_day': 1} : null,
      'last_done': paidFor == null ? null : {'at': '2026-12-01T09:00:00Z', 'by': 'u-b', 'due_date': paidFor},
    });

void main() {
  test('planningSplitShare mirrors planning_v2_split_share (Task 1 percent_rounding)', () {
    const pcts = [0, 1, 33, 50, 67, 100];
    const want = {
      1: [0, 0, 0, 1, 1, 1],
      3: [0, 0, 1, 2, 2, 3],
      999: [0, 10, 330, 500, 669, 999],
      1001: [0, 10, 330, 501, 671, 1001],
    };
    for (final MapEntry(key: amount, value: shares) in want.entries) {
      for (var n = 0; n < pcts.length; n++) {
        expect(planningSplitShare(amountMinor: amount, pct: pcts[n]), shares[n], reason: '$amount × ${pcts[n]}%');
      }
    }
    const big = 100000000000;
    for (final p in pcts) {
      expect(planningSplitShare(amountMinor: big, pct: p), big * p ~/ 100);
    }
    expect(planningSplitShare(amountMinor: 999), 499);
    expect(planningSplitShare(amountMinor: 1), 0);
    expect(planningSplitShare(amountMinor: 10000, shareMinor: 2500, pct: 40), 2500);
    expect(planningSplitShare(amountMinor: 10000, pct: 40), 4000);
    expect(planningSplitShare(amountMinor: null, pct: 40), isNull);
  });

  group('planningBillPaidThisMonth', () {
    test('paid for this month → paid', () {
      expect(planningBillPaidThisMonth(bill(paidFor: '2026-12-01'), DateTime(2026, 12, 5)), isTrue);
    });
    test('paid for last month → not paid on the 1st', () {
      expect(planningBillPaidThisMonth(bill(paidFor: '2026-11-30'), DateTime(2026, 12, 1)), isFalse);
    });
    test('paid early for next month → paid', () {
      expect(planningBillPaidThisMonth(bill(paidFor: '2027-01-01'), DateTime(2026, 12, 28)), isTrue);
    });
    test('never paid → not paid', () {
      expect(planningBillPaidThisMonth(bill(), DateTime(2026, 12, 5)), isFalse);
    });
    test('a line that does not repeat is paid when ticked', () {
      expect(planningBillPaidThisMonth(bill(repeat: false, checkedAt: '2026-10-01T00:00:00Z'), DateTime(2026, 12, 5)),
          isTrue);
      expect(planningBillPaidThisMonth(bill(repeat: false), DateTime(2026, 12, 5)), isFalse);
    });
  });

  test('planningIsRepeatingBill and the paid label', () {
    expect(planningIsRepeatingBill(bill()), isTrue);
    expect(planningIsRepeatingBill(bill(repeat: false)), isFalse);
    expect(planningBillPaidLabel(_en, bill(paidFor: '2026-12-01'), who: 'Kofi'), 'Paid for December - Kofi');
  });

  test('planningExpenseTotals with today counts this month\'s paid bills', () {
    final items = [bill(id: 'rent', paidFor: '2026-12-01'), bill(id: 'water', amount: 5000, paidFor: '2026-11-01')];
    expect(planningExpenseTotals(items)['GHS'], (total: 155000, paid: 0));
    expect(planningExpenseTotals(items, today: DateTime(2026, 12, 5))['GHS'], (total: 155000, paid: 150000));
    final plain = <PlanningItem>[bill(id: 'p', repeat: false, amount: 700, checkedAt: '2026-12-02T00:00:00Z')];
    expect(planningExpenseTotals(plain, today: DateTime(2026, 12, 5))['GHS'], (total: 700, paid: 700));
  });
}
