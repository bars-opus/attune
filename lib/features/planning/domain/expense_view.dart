import '../data/planning_models.dart';
import 'planning_bills.dart';
import 'planning_groceries.dart';
import 'planning_money.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// How an Expenses block's lines are ordered on this device.
/// [due] (Bills v2): unpaid lines by due date, soonest (most overdue)
/// first, then the rest in the order added.
enum PlanningExpenseSort { added, lowest, highest, due }

/// Which partner's payments an Expenses block shows; null id is everyone.
class PlanningExpensePayer {
  const PlanningExpensePayer(this.id);
  final String? id;

  @override
  bool operator ==(Object other) => other is PlanningExpensePayer && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One viewer's way of looking at an Expenses block. It changes only what
/// this person sees, never the expenses themselves.
class PlanningExpenseView {
  const PlanningExpenseView({this.sort, this.paidBy});

  /// As chosen from the menu; null: the block's default (due order for a
  /// block with bills under Bills v2, else the order added).
  final PlanningExpenseSort? sort;

  /// Show only what this member paid; null shows everyone's.
  final String? paidBy;

  PlanningExpenseView withSort(PlanningExpenseSort sort) => PlanningExpenseView(sort: sort, paidBy: paidBy);
  PlanningExpenseView withPayer(String? paidBy) => PlanningExpenseView(sort: sort, paidBy: paidBy);
}

/// [items] as [view] shows them. Amounts compare in whole currency units,
/// so ¥1,000 is not "more" than GH₵50 just for having no cents; a line
/// with no amount goes last either way. Ties keep the order added.
///
/// [PlanningExpenseSort.due] reads paid-now against [today] (required for it).
List<PlanningItem> planningExpenseRows(List<PlanningItem> items, PlanningExpenseView view, {DateTime? today}) {
  final rows = [for (final i in items) if (view.paidBy == null || i.paidBy == view.paidBy) i];
  final sort = view.sort ?? PlanningExpenseSort.added;
  if (sort == PlanningExpenseSort.added) return rows;
  if (sort == PlanningExpenseSort.due) {
    final day = today ?? DateTime.now();
    DateTime? dueOf(PlanningItem i) => i.dueDate == null || planningBillDueSettled(i) ? null : i.dueDate;
    final indexed = [for (var n = 0; n < rows.length; n++) (n, rows[n], dueOf(rows[n]))];
    indexed.sort((a, b) {
      final (an, _, ad) = a;
      final (bn, _, bd) = b;
      if (ad == null || bd == null) {
        if (ad == null && bd == null) return an.compareTo(bn);
        return ad == null ? 1 : -1;
      }
      final byDue = ad.compareTo(bd);
      return byDue != 0 ? byDue : an.compareTo(bn);
    });
    return [for (final (_, item, _) in indexed) item];
  }
  double? whole(PlanningItem i) {
    if (i.amountMinor == null) return null;
    var divisor = 1;
    for (var d = planningCurrencyDigits(i.currency ?? ''); d > 0; d--) {
      divisor *= 10;
    }
    return i.amountMinor! / divisor;
  }

  final indexed = [for (var n = 0; n < rows.length; n++) (n, rows[n], whole(rows[n]))];
  indexed.sort((a, b) {
    final (an, _, av) = a;
    final (bn, _, bv) = b;
    if (av == null || bv == null) {
      if (av == null && bv == null) return an.compareTo(bn);
      return av == null ? 1 : -1;
    }
    final byAmount = sort == PlanningExpenseSort.lowest ? av.compareTo(bv) : bv.compareTo(av);
    return byAmount != 0 ? byAmount : an.compareTo(bn);
  });
  return [for (final (_, item, _) in indexed) item];
}

/// Per currency: the sum of [items], and how much of it is marked paid.
///
/// With [today] (Round 6), a bill that repeats counts as paid when this
/// month's is paid ([planningBillPaidThisMonth]).
Map<String, ({int total, int paid})> planningExpenseTotals(List<PlanningItem> items, {DateTime? today}) {
  final out = <String, ({int total, int paid})>{};
  for (final i in items) {
    // A top-up's amount is its last top-up, not a sum owed (Bills v2).
    if (i.amountMinor == null || i.currency == null || i.topup) continue;
    final t = out[i.currency!] ?? (total: 0, paid: 0);
    final paid = today == null ? i.isChecked : planningBillPaidThisMonth(i, today);
    out[i.currency!] = (total: t.total + i.amountMinor!, paid: t.paid + (paid ? i.amountMinor! : 0));
  }
  return out;
}

bool _paid(PlanningItem i, DateTime? today) =>
    today == null ? i.isChecked : planningBillPaidThisMonth(i, today);

/// What a chart slice stands for, which sets its colour: an expense or row
/// paid or not, a table row that is simply counted (its table has no yes/no
/// column), or what's left of the budget.
enum PlanningChartSlice { paid, unpaid, counted, left }

typedef PlanningChart = ({
  String currency,
  List<({String label, double value, PlanningChartSlice kind})> slices,
  bool otherCurrencies,
});

typedef PlanningChartLine = ({String label, int minor, String currency, PlanningChartSlice kind});

/// What an Expenses block's lines look like as a chart: a slice per line,
/// biggest first, in whole units of the currency with the most spent, each
/// paid or not. With [budgetLeft] in that currency and above zero, a last
/// slice shows what's left of the budget. Past [limit] slices the smallest
/// lines share one "Other", paid only if all of them are. Null with fewer
/// than two amounts, when a chart would say nothing. Other currencies are
/// left out, never converted, and [otherCurrencies] says so. With [today]
/// (Round 6), a bill that repeats is paid while this month's is.
PlanningChart? planningExpenseChart(
  AppLocalizations l,
  List<PlanningItem> items, {
  ({int minor, String currency})? budgetLeft,
  int limit = 8,
  DateTime? today,
}) => _chart(
  l,
  [
    for (final i in items)
      if (i.amountMinor != null && i.currency != null)
        (
          label: i.text,
          minor: i.amountMinor!,
          currency: i.currency!,
          kind: _paid(i, today) ? PlanningChartSlice.paid : PlanningChartSlice.unpaid,
        ),
  ],
  budgetLeft: budgetLeft,
  limit: limit,
);

/// The currency a [table]'s money reads in (owner 2026-12-07): the
/// budget that counts it, else the plan's first budget, else the plan's.
/// The server counts a linked table in that budget's currency too.
String planningTableCurrency(
  PlanningBlock table,
  List<PlanningBlock> blocks, {
  required String planCurrency,
}) {
  final budgets = [
    for (final b in blocks)
      if (b.type == PlanningBlockType.budget) b,
  ];
  final budget =
      budgets.where((b) => b.budget?.sourceBlockId == table.id).firstOrNull ??
      budgets.firstOrNull;
  return budget?.targetCurrency ?? planCurrency;
}

/// A Budget's breakdown: the lines of what it counts — every Expenses
/// block's, one Expenses block's, a shopping list's (its aisles' estimates),
/// a Wishlist's (the viewer's own gifts and
/// ideas only), or a table's rows (named by their first
/// text cell, their money cells added up, paid by their first yes/no
/// column) — in the budget's currency, with what's left of its target.
/// With [today] (Round 6), a bill that repeats is paid while this month's
/// is, as in the Expenses view.
PlanningChart? planningBudgetChart(
  AppLocalizations l,
  PlanningBlock budget,
  List<PlanningBlock> blocks, {
  required String planCurrency,
  int limit = 8,
  DateTime? today,
}) {
  final computed = budget.budget;
  final currency = budget.targetCurrency ?? planCurrency;
  final source = computed?.source ?? PlanningBudgetSource.all;
  final lines = <PlanningChartLine>[];
  if (source == PlanningBudgetSource.table) {
    final table = blocks.where((b) => b.id == computed?.sourceBlockId).firstOrNull;
    if (table == null) return null;
    final text = table.columns.where((c) => c.type == PlanningColumnType.text).firstOrNull;
    final money = [for (final c in table.columns) if (c.type == PlanningColumnType.money) c];
    final paid = table.columns.where((c) => c.type == PlanningColumnType.check).firstOrNull;
    for (final (n, row) in table.items.indexed) {
      final minor = money.fold<int>(0, (sum, c) {
        final v = row.cells[c.key];
        return v is num ? sum + v.toInt() : sum;
      });
      final label = text == null ? null : row.cells[text.key];
      lines.add((
        label: label is String && label.trim().isNotEmpty ? label : l.planning_expenseRowN(n + 1),
        minor: minor,
        // A table's money reads in its budget's currency (owner 2026-12-07).
        currency: currency,
        kind: paid == null
            ? PlanningChartSlice.counted
            : (row.cells[paid.key] == true ? PlanningChartSlice.paid : PlanningChartSlice.unpaid),
      ));
    }
  } else if (source == PlanningBudgetSource.groceries) {
    // One slice per aisle of what's still to buy and has a price; all in
    // one aisle, one slice per item instead (owner 2026-12-06), so a list
    // of a few things still has a breakdown.
    final list = blocks.where((b) => b.id == computed?.sourceBlockId).firstOrNull;
    if (list == null) return null;
    final open = [for (final i in list.items) if (!i.isChecked && i.details.priceMinor != null) i];
    final aisles = planningAisleGroups(open, list.aisleMemory);
    if (aisles.length == 1) {
      for (final i in open) {
        lines.add((label: i.text, minor: planningItemEstimate(i), currency: currency, kind: PlanningChartSlice.counted));
      }
    } else {
      for (final g in aisles) {
        lines.add((
          label: g.aisle,
          minor: g.items.fold(0, (sum, i) => sum + planningItemEstimate(i)),
          currency: currency,
          kind: PlanningChartSlice.counted,
        ));
      }
    }
  } else if (source == PlanningBudgetSource.wishlist) {
    // Only what the viewer has: wishes they are getting (paid once given)
    // and their private ideas. Never anyone else's claim or wish.
    final list = blocks.where((b) => b.id == computed?.sourceBlockId).firstOrNull;
    if (list == null) return null;
    for (final w in list.items) {
      if (!w.claimedByMe || w.amountMinor == null) continue;
      lines.add((
        label: w.text,
        minor: w.amountMinor!,
        currency: w.currency ?? planCurrency,
        kind: w.wishGivenAt != null ? PlanningChartSlice.paid : PlanningChartSlice.unpaid,
      ));
    }
    for (final d in list.ideas) {
      if (d.amountMinor == null) continue;
      lines.add((label: d.text, minor: d.amountMinor!, currency: planCurrency, kind: PlanningChartSlice.unpaid));
    }
  } else {
    for (final b in blocks) {
      if (b.type != PlanningBlockType.expenses) continue;
      if (source == PlanningBudgetSource.expenses && b.id != computed?.sourceBlockId) continue;
      for (final i in b.items) {
        // A top-up's amount is its last top-up, never counted (as the server).
        if (i.amountMinor == null || i.currency == null || i.topup) continue;
        lines.add((
          label: i.text,
          minor: i.amountMinor!,
          currency: i.currency!,
          kind: _paid(i, today) ? PlanningChartSlice.paid : PlanningChartSlice.unpaid,
        ));
      }
    }
  }
  final target = budget.targetMinor;
  return _chart(
    l,
    lines,
    currency: currency,
    budgetLeft: target == null ? null : (minor: target - (computed?.spentMinor ?? 0), currency: currency),
    limit: limit,
  );
}

/// Bills v2's Spent tab: what went on each bill in a period as a chart,
/// biggest first, in the currency with the most spent.
/// [currency] (the total's first) when given, so the two agree.
PlanningChart? planningSpendChartFrom(
  AppLocalizations l,
  List<PlanningChartLine> lines, {
  String? currency,
}) => _chart(l, lines, currency: currency);

PlanningChart? _chart(
  AppLocalizations l,
  List<PlanningChartLine> lines, {
  String? currency,
  ({int minor, String currency})? budgetLeft,
  int limit = 8,
}) {
  final totals = <String, int>{};
  for (final l in lines) {
    totals[l.currency] = (totals[l.currency] ?? 0) + l.minor;
  }
  if (totals.isEmpty) return null;
  final shown = currency ?? totals.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  var divisor = 1;
  for (var d = planningCurrencyDigits(shown); d > 0; d--) {
    divisor *= 10;
  }
  final kept = [
    for (final l in lines)
      if (l.currency == shown && l.minor > 0) (label: l.label, value: l.minor / divisor, kind: l.kind),
  ];
  final hasLeft = budgetLeft != null && budgetLeft.currency == shown && budgetLeft.minor > 0;
  // Two slices at least: one amount and what's left of the budget will do,
  // so a budget with one gift still shows its share (owner 2026-12-08).
  if (kept.isEmpty || kept.length + (hasLeft ? 1 : 0) < 2) return null;
  final indexed = [for (final (n, l) in kept.indexed) (n, l)]
    ..sort((a, b) {
      final byValue = b.$2.value.compareTo(a.$2.value);
      return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
    });
  var slices = [for (final (_, l) in indexed) l];
  final left = hasLeft
      ? (label: l.planning_expenseLeftInBudget, value: budgetLeft.minor / divisor, kind: PlanningChartSlice.left)
      : null;
  final room = left == null ? limit : limit - 1;
  if (slices.length > room) {
    final rest = slices.skip(room - 1);
    final kinds = {for (final l in rest) l.kind};
    slices = [
      ...slices.take(room - 1),
      (
        label: l.planning_expenseOther,
        value: rest.fold<double>(0, (sum, l) => sum + l.value),
        // Paid (or counted) only if all of them are.
        kind: kinds.length == 1 ? kinds.single : PlanningChartSlice.unpaid,
      ),
    ];
  }
  return (
    currency: shown,
    slices: [...slices, if (left != null) left],
    otherCurrencies: totals.keys.any((c) => c != shown),
  );
}
