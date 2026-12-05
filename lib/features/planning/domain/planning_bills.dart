/// Round 6 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
/// bills that repeat every month, and the percentage split. Pure.
library;

import 'package:attune/core/utils/date_formatter.dart';

import '../data/planning_models.dart';
import 'planning_item_details.dart';

/// The other partner's share of [amountMinor]: [shareMinor] when set, else
/// [pct] percent rounded half up, else half (rounded down). The exact mirror
/// of the server's planning_v2_split_share.
int? planningSplitShare({
  required int? amountMinor,
  int? shareMinor,
  int? pct,
}) {
  if (shareMinor != null) return shareMinor;
  if (amountMinor == null) return null;
  if (pct != null) return (amountMinor * pct + 50) ~/ 100;
  return amountMinor ~/ 2;
}

/// An expense line that comes back every month once paid.
bool planningIsRepeatingBill(PlanningItem i) =>
    i.details.repeat is PlanningRepeatMonthly;

/// Whether [i] reads as paid on [today]: a repeating bill when the month
/// last paid for is this month or later (paid early counts); any other line
/// when it is ticked.
bool planningBillPaidThisMonth(PlanningItem i, DateTime today) {
  if (!planningIsRepeatingBill(i)) return i.isChecked;
  final paidFor = i.lastDone?.dueDate;
  if (paidFor == null) return false;
  return !DateTime(
    paidFor.year,
    paidFor.month,
    paidFor.day,
  ).isBefore(DateTime(today.year, today.month));
}

/// "Paid for December - Kofi": the month the last payment was for, and
/// [who] paid it (left out when no one is named). Only for a bill with a
/// payment.
String planningBillPaidLabel(PlanningItem i, {required String? who}) {
  final paidFor = i.lastDone?.dueDate;
  return MyDateFormat.join([
    if (paidFor != null)
      'Paid for ${MyDateFormat.toMonth(paidFor)}'
    else
      'Paid',
    if (who != null) who,
  ]);
}
