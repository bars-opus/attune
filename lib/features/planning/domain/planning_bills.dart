/// Round 6 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
/// bills that repeat every month, and the percentage split. Pure.
library;

import 'package:attune/core/utils/date_formatter.dart';

import '../data/planning_models.dart';
import 'planning_item_details.dart';
import 'planning_money.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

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

/// An expense line that comes back once paid: every month, every 3 months
/// or every year (Bills v2).
bool planningIsRepeatingBill(PlanningItem i) => planningBillMonths(i) > 0;

/// How many months a bill's period is: 1, 3 or 12; 0 for a line that
/// doesn't repeat.
int planningBillMonths(PlanningItem i) => switch (i.details.repeat) {
  PlanningRepeatMonthly() => 1,
  PlanningRepeatQuarterly() => 3,
  PlanningRepeatYearly() => 12,
  _ => 0,
};

/// Whether [i] reads as paid on [today]: a repeating bill when the due date
/// last paid for falls in its current period (this month for a monthly
/// bill; this month or the 2 before for every 3 months; the last 12 months
/// for a yearly one), so paying early counts; any other line when ticked.
bool planningBillPaidNow(PlanningItem i, DateTime today) {
  final months = planningBillMonths(i);
  if (months == 0) return i.isChecked;
  final paidFor = i.lastDone?.dueDate;
  if (paidFor == null) return false;
  return !DateTime(
    paidFor.year,
    paidFor.month,
    paidFor.day,
  ).isBefore(DateTime(today.year, today.month - (months - 1)));
}

/// Whether swiping [i] takes its last payment back: [me] paid it within
/// the server's 10-minute Undo. Otherwise a bill paid for this period is
/// paid early for its next due date (review minor 8).
bool planningBillUndoable(
  PlanningItem i, {
  required String? me,
  required DateTime now,
}) {
  final last = i.lastDone;
  return last != null &&
      me != null &&
      last.by == me &&
      now.difference(last.at) < const Duration(minutes: 10);
}

/// Round 6's name, kept for its callers: [planningBillPaidNow].
bool planningBillPaidThisMonth(PlanningItem i, DateTime today) =>
    planningBillPaidNow(i, today);

/// Whether [i]'s due date is done with: a ticked one-off. A repeating
/// bill's due date is always the next unpaid one (paying rolls it on), so
/// it never is, even while this period reads as paid (review I1).
bool planningBillDueSettled(PlanningItem i) =>
    !planningIsRepeatingBill(i) && i.isChecked;

/// What's coming, beside an unpaid line with a due date: "Overdue",
/// "Due today", "Due in N days" up to a week away; null otherwise (paid
/// now, no due date, or further off).
String? planningBillDueTag(AppLocalizations l, PlanningItem i, DateTime today) {
  final due = i.dueDate;
  if (due == null || planningBillDueSettled(i)) return null;
  final days =
      DateTime(due.year, due.month, due.day)
          .difference(DateTime(today.year, today.month, today.day))
          .inDays;
  if (days < 0) return l.todos_overdue;
  if (days == 0) return l.planning_billDueToday;
  if (days <= 7) return l.planning_billDueInDays(days);
  return null;
}

/// A block that holds bills (any line that repeats, or a top-up): it lists
/// what's due first by default.
bool planningBlockHasBills(PlanningBlock b) =>
    b.items.any((i) => i.topup || planningIsRepeatingBill(i));

/// "Last top-up 3 days ago - GH₵200.00" ("today", "yesterday"; past a month
/// its date): a top-up line's last top-up, by the day it was made, with
/// what it was. Null before the first.
String? planningTopupLabel(AppLocalizations l, PlanningItem i, DateTime now) {
  final last = i.lastDone;
  if (last == null) return null;
  final at = last.dueDate ?? last.at.toLocal();
  final day = DateTime(at.year, at.month, at.day);
  final days = DateTime(now.year, now.month, now.day).difference(day).inDays;
  // A bill period still to come (a bill made a top-up) isn't a top-up.
  if (days < 0) return null;
  final when = switch (days) {
    0 => l.planning_topupToday,
    1 => l.planning_topupYesterday,
    <= 30 => l.planning_topupDaysAgo(days),
    _ => l.planning_topupOnDate(MyDateFormat.toDayMonth(day)),
  };
  final minor = last.amountMinor ?? i.amountMinor;
  return MyDateFormat.join([
    when,
    if (minor != null && i.currency != null)
      formatPlanningMoney(minor, i.currency!),
  ]);
}

/// "Paid for December - Kofi": the month the last payment was for, and
/// [who] paid it (left out when no one is named). Only for a bill with a
/// payment.
String planningBillPaidLabel(
  AppLocalizations l,
  PlanningItem i, {
  required String? who,
}) {
  final paidFor = i.lastDone?.dueDate;
  return MyDateFormat.join([
    if (paidFor != null)
      l.planning_billPaidFor(MyDateFormat.toMonth(paidFor))
    else
      l.planning_billPaid,
    if (who != null) who,
  ]);
}
