/// Home & bills v2 (plan docs/superpowers/plans/2026-12-08-home-bills.md):
/// the Spent tab. Calendar periods, what was paid in one per bill, and the
/// change against the period before. Pure.
library;

import 'package:intl/intl.dart';

import 'expense_view.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// This month; a quarter (Jan–Mar, Apr–Jun, Jul–Sep, Oct–Dec); the year.
enum PlanningSpendPeriod { month, quarter, year }

int _months(PlanningSpendPeriod p) => switch (p) {
  PlanningSpendPeriod.month => 1,
  PlanningSpendPeriod.quarter => 3,
  PlanningSpendPeriod.year => 12,
};

DateTime _start(PlanningSpendPeriod p, DateTime d) => switch (p) {
  PlanningSpendPeriod.month => DateTime(d.year, d.month),
  PlanningSpendPeriod.quarter => DateTime(d.year, (d.month - 1) ~/ 3 * 3 + 1),
  PlanningSpendPeriod.year => DateTime(d.year),
};

/// The first and last day of the period [day] falls in.
({DateTime from, DateTime to}) planningSpendRange(
  PlanningSpendPeriod p,
  DateTime day,
) {
  final from = _start(p, day);
  return (from: from, to: DateTime(from.year, from.month + _months(p), 0));
}

/// The first day of the period [by] periods from the one [day] is in.
DateTime planningSpendStep(PlanningSpendPeriod p, DateTime day, int by) {
  final from = _start(p, day);
  return DateTime(from.year, from.month + _months(p) * by);
}

/// "December 2026", "Oct–Dec 2026", "2026".
String planningSpendLabel(PlanningSpendPeriod p, DateTime day) {
  final r = planningSpendRange(p, day);
  return switch (p) {
    PlanningSpendPeriod.month => DateFormat('MMMM y').format(r.from),
    PlanningSpendPeriod.quarter =>
      '${DateFormat('MMM').format(r.from)}–${DateFormat('MMM').format(r.to)} ${r.to.year}',
    PlanningSpendPeriod.year => '${r.from.year}',
  };
}

/// "Up 18% on last quarter", "Down 5% on last month", "Same as last year";
/// null when nothing was paid the period before (no fair comparison).
String? planningSpendChangeLabel(
  AppLocalizations l,
  int now,
  int before,
  PlanningSpendPeriod p,
) {
  if (before <= 0) return null;
  final period = p.name;
  final pct = ((now - before) * 100 / before).round();
  if (pct == 0) return l.planning_spendChangeSame(period);
  return pct > 0
      ? l.planning_spendChangeUp(period, pct)
      : l.planning_spendChangeDown(period, -pct);
}

/// One bill's spend in a period, in one currency, with who paid what.
class PlanningBillSpendLine {
  const PlanningBillSpendLine({
    required this.itemId,
    required this.text,
    required this.currency,
    required this.minor,
    this.by = const {},
  });

  final String itemId;
  final String text;
  final String currency;
  final int minor;
  final Map<String, int> by;

  factory PlanningBillSpendLine.fromJson(Map<String, dynamic> j) =>
      PlanningBillSpendLine(
        itemId: j['item_id'] as String,
        text: (j['text'] as String?) ?? '',
        currency: j['currency'] as String,
        minor: (j['minor'] as num).toInt(),
        by: {
          for (final e in (j['by'] as Map? ?? const {}).entries)
            e.key as String: (e.value as num).toInt(),
        },
      );
}

/// What went on bills in a period (get_planning_bill_spend), highest first.
class PlanningBillSpend {
  const PlanningBillSpend(this.lines);
  final List<PlanningBillSpendLine> lines;

  factory PlanningBillSpend.fromJson(Map<String, dynamic> j) =>
      PlanningBillSpend(
        [
          for (final l in (j['lines'] as List? ?? const []))
            PlanningBillSpendLine.fromJson(Map<String, dynamic>.from(l as Map)),
        ]..sort((a, b) => b.minor.compareTo(a.minor)),
      );

  /// The total per currency: the plan's first, then the rest by size.
  Map<String, int> totals({required String planCurrency}) {
    final sums = <String, int>{};
    for (final l in lines) {
      sums[l.currency] = (sums[l.currency] ?? 0) + l.minor;
    }
    final keys =
        sums.keys.toList()..sort((a, b) {
          if (a == planCurrency) return -1;
          if (b == planCurrency) return 1;
          return sums[b]!.compareTo(sums[a]!);
        });
    return {for (final k in keys) k: sums[k]!};
  }

  /// What [itemId] took in [currency]; 0 when nothing.
  int minorFor(String itemId, String currency) => lines
      .where((l) => l.itemId == itemId && l.currency == currency)
      .fold(0, (sum, l) => sum + l.minor);

  /// One counted slice per bill, for [planningSpendChartFrom].
  List<PlanningChartLine> get chartLines => [
    for (final l in lines)
      (
        label: l.text,
        minor: l.minor,
        currency: l.currency,
        kind: PlanningChartSlice.counted,
      ),
  ];
}
