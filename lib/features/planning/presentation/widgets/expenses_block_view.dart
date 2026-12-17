import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/app_tabs.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/expense_view.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_bills.dart';
import '../../domain/planning_money.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'bill_amount_sheet.dart';
import 'bill_spend_view.dart';
import 'planning_two_tabs.dart';
import 'planning_rolling_amount.dart';

/// Currencies offered first in the expense editor; the plan's own currency
/// is always included.
const planningCommonCurrencies = [
  'GHS',
  'NGN',
  'KES',
  'ZAR',
  'USD',
  'EUR',
  'GBP',
  'CAD',
  'AUD',
  'JPY',
  'IDR',
];

/// Expense lines: what for, how much, who paid. Totals per currency; with
/// split on, each line can carry the other partner's share.
/// How this device shows each Expenses block (sort and partner filter),
/// kept while the app is open. Set from the block's ⋮ menu.
final planningExpenseViewProvider =
    StateProvider.family<PlanningExpenseView, String>(
      (ref, blockId) => const PlanningExpenseView(),
    );

class ExpensesBlockView extends ConsumerWidget {
  const ExpensesBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.detail,
    this.menu,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;

  /// The block's options menu, beside the title, so the lines and totals
  /// span the card (owner 2026-12-06).
  final Widget? menu;

  /// The sheet stays open until the save succeeds, and a new line keeps one
  /// id for the whole sheet, so a retry after a dropped response can't
  /// save the same money twice (checklist 2.18).
  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    PlanningItem? item,
  ) async {
    final ctl = ref.read(planningEntryProvider(args).notifier);
    // Read now: the save callbacks run after awaits.
    final l = AppLocalizations.of(context)!;
    await BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      // Neutral, so the fields stand out against it.
      backgroundColor: Theme.of(context).colorScheme.neutral,
      // Narrower sides than the default, so the cards have room (owner 2026-12-06).
      padding: Spacing.md,
      widget: ExpenseEditor(
        item: item,
        members: detail.members,
        me: ref.read(planningCurrentUserIdProvider),
        defaultCurrency: detail.entry.currency,
        splitOn: detail.entry.split != null,
        r6: ref.read(planningWorkspaceR6OnProvider),
        inBills: detail.entry.categorySeedKey == 'home_bills',
        today: ref.read(planningTodayProvider),
        billsV2: ref.read(planningBillsV2OnProvider),
        save: (fields, id) async {
          try {
            await ctl.saveRichItem(
              block.id,
              existing: item,
              id: id,
              fields: fields,
            );
            return null;
          } on PlanningStaleVersion {
            context.showInfoSnackbar(l.planning_expensePartnerChanged);
            return null;
          } catch (e) {
            return planningErrorText(l, mapPlanningError(e));
          }
        },
      ),
    );
  }

  /// Paid lines stay in the list, struck through, and count toward what's
  /// paid rather than what's left. Shared: the partner sees it too.
  ///
  /// A bill that repeats (Round 6) moves to next month once paid; the
  /// snackbar says so and Undo takes the payment back (within 10 minutes).
  Future<void> _togglePaid(
    BuildContext context,
    WidgetRef ref,
    PlanningItem item,
  ) async {
    final ctl = ref.read(planningEntryProvider(args).notifier);
    final bill = ref.read(planningWorkspaceR6OnProvider) && planningIsRepeatingBill(item);
    // Bills v2: a bill paid for this period is unpaid only within Undo;
    // after that, swiping pays its next due date early (review minor 8).
    final paid =
        bill
            ? (ref.read(planningBillsV2OnProvider)
                ? planningBillUndoable(item,
                    me: ref.read(planningCurrentUserIdProvider),
                    now: ref.read(planningClockProvider)())
                : planningBillPaidThisMonth(item, ref.read(planningTodayProvider)))
            : item.isChecked;
    // Bills v2: paying a bill asks "How much this time?" first, pre-filled
    // with the last amount; dismissing it pays nothing.
    int? amount;
    if (bill && !paid && ref.read(planningBillsV2OnProvider)) {
      final picked = await showPlanningBillAmountSheet(
        context,
        title: AppLocalizations.of(context)!.planning_expenseHowMuchThisTime,
        lastMinor: item.amountMinor,
        currency: item.currency ?? detail.entry.currency,
      );
      if (picked == null || !context.mounted) return;
      amount = picked.minor;
    }
    try {
      final outcome = await ctl.setChecked(block.id, item, !paid, amountMinor: amount);
      if (!bill || !context.mounted) return;
      if (outcome == TickOutcome.ignored) {
        ref.invalidate(planningEntryProvider(args));
        context.showInfoSnackbar(
          paid
              ? AppLocalizations.of(context)!.planning_expenseShowingLatest
              : AppLocalizations.of(context)!.planning_expenseAlreadyPaidLatest,
        );
        return;
      }
      if (paid || outcome != TickOutcome.synced || item.dueDate == null) return;
      final now =
          ref
              .read(planningEntryProvider(args))
              .valueOrNull
              ?.blocks
              .where((b) => b.id == block.id)
              .firstOrNull
              ?.items
              .where((i) => i.id == item.id)
              .firstOrNull;
      final next = now?.dueDate;
      final l = AppLocalizations.of(context)!;
      context.showInfoSnackbar(
        next == null
            ? l.planning_expenseBillPaid(
              item.text,
              MyDateFormat.toMonth(item.dueDate!),
            )
            : l.planning_expenseBillPaidNextDue(
              item.text,
              MyDateFormat.toMonth(item.dueDate!),
              MyDateFormat.toDayMonth(next),
            ),
        actionLabel: l.planning_expenseUndo,
        onAction: () async {
          try {
            await ctl.setChecked(block.id, now ?? item, false);
          } catch (e) {
            if (context.mounted) showPlanningError(context, e);
          }
        },
      );
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  /// Bills v2: a prepaid line's action. The amount (pre-filled with the
  /// last top-up) and who paid (the last payer); dismissing tops up nothing.
  Future<void> _topUp(
    BuildContext context,
    WidgetRef ref,
    PlanningItem item,
  ) async {
    final picked = await showPlanningBillAmountSheet(
      context,
      title: AppLocalizations.of(context)!.planning_expenseTopUp,
      lastMinor: item.lastDone?.amountMinor ?? item.amountMinor,
      currency: item.currency ?? detail.entry.currency,
      members: detail.members,
      paidBy:
          item.lastDone?.paidBy ??
          item.paidBy ??
          ref.read(planningCurrentUserIdProvider),
    );
    if (picked == null || !context.mounted) return;
    try {
      await ref
          .read(planningEntryProvider(args).notifier)
          .addTopup(block.id, item, amountMinor: picked.minor, paidBy: picked.paidBy);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    PlanningItem item,
  ) async {
    final ctl = ref.read(planningEntryProvider(args).notifier);
    final index = block.items.indexOf(item);
    try {
      await ctl.deleteItem(block.id, item.id);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
      return;
    }
    if (!context.mounted) return;
    final l = AppLocalizations.of(context)!;
    context.showInfoSnackbar(
      l.planning_expenseRemoved(item.text),
      actionLabel: l.planning_expenseUndo,
      onAction: () => ctl.restoreItem(block.id, item.id, index: index),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final r6 = ref.watch(planningWorkspaceR6OnProvider);
    final today = ref.watch(planningTodayProvider);
    // Bills v2: a block with bills lists what's due first, unless another
    // order was chosen from its menu.
    final billsV2 = ref.watch(planningBillsV2OnProvider);
    final view = planningExpenseViewFor(
      ref.watch(planningExpenseViewProvider(block.id)),
      block,
      billsV2: billsV2,
    );
    final rows = planningExpenseRows(block.items, view, today: today);
    final me = ref.watch(planningCurrentUserIdProvider);
    final clock = ref.watch(planningClockProvider);
    // What the swipe does: unpay, or pay. Bills v2: a repeating bill
    // unpays only within Undo, else pays its next one (review minor 8).
    bool unpays(PlanningItem i, bool paid) =>
        billsV2 && r6 && planningIsRepeatingBill(i)
            ? planningBillUndoable(i, me: me, now: clock())
            : paid;
    // Round 6: a bill that repeats reads as paid while this month's is.
    // A top-up (Bills v2) is never paid off.
    bool isPaid(PlanningItem i) =>
        !(billsV2 && i.topup) &&
        (r6 ? planningBillPaidThisMonth(i, today) : i.isChecked);
    final totals = planningExpenseTotals(rows, today: r6 ? today : null);
    String money(int Function(({int total, int paid}) t) pick) => totals.entries
        .map((e) => formatPlanningMoney(pick(e.value), e.key))
        .join(' · ');
    // One currency: the totals roll up when the block shows. Several are
    // shown side by side, as plain text.
    ({int minor, String currency})? roll(int Function(({int total, int paid}) t) pick) =>
        totals.length == 1
            ? (minor: pick(totals.values.single), currency: totals.keys.single)
            : null;
    final anyPaid = totals.values.any((t) => t.paid > 0);
    final allPaid =
        totals.isNotEmpty && totals.values.every((t) => t.paid == t.total);
    // Bills v2: a block with bills gets Bills | Spent, as a Budget's
    // Budget | Breakdown.
    final tabs = billsV2 && planningBlockHasBills(block);
    final body = <Widget>[
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
            child: Text(
              block.items.isEmpty
                  ? AppLocalizations.of(context)!.planning_expenseNothingSpent
                  : AppLocalizations.of(context)!.planning_expenseNothingPaidBy(
                    planningMemberName(context, detail.members, view.paidBy),
                  ),
              style: TextStyle(color: scheme.outline),
            ),
          ),
        // Names the columns: Item over the names (past the initials), Price over
        // the amounts.
        if (rows.isNotEmpty) ...[
          // A divider above Items and Prices too, room above it (owner 2026-12-06);
          // under Bills | Spent the tabs already mark the edge (owner 2026-12-07).
          if (!tabs) ...[const AppDivider(), const Gap(Spacing.sm)],
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.xs),
            child: Row(
              children: [
                SizedBox(
                  width: 45.h + Spacing.md.w,
                ), // InfoRowWidget's leading slot and gap
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.planning_expenseItemsHeader,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.planning_expensePricesHeader,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const AppDivider(),
        ],
        // Lines grow in, fade out and glide to their new place when added,
        // removed, put back, sorted or filtered; they settle in one after
        // another as the plan opens (owner 2026-12-07).
        AnimatedKeyedColumn(
          cascadeIn: true,
          // A short pause, then one line after another (owner 2026-12-07).
          cascadeDelay: const Duration(milliseconds: 150),
          cascadeStep: const Duration(milliseconds: 90),
          children: [
            for (final item in rows)
              for (final paid in [isPaid(item)])
              for (final topup in [billsV2 && item.topup])
              for (final unpay in [unpays(item, paid)])
              // A line and the divider under it move together; none under the last.
              KeyedSubtree(
                key: ValueKey('expense-line-${item.id}'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Dismissible(
                      key: ValueKey('expense-${item.id}'),
                      // Swipe right = delete, as everywhere in Planning; swipe left = paid / unpaid.
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: Spacing.horizontalMd,
                        color: scheme.errorContainer,
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: Spacing.horizontalMd,
                        color:
                            unpay
                                ? scheme.surfaceContainerHighest
                                : scheme.primaryContainer,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                              topup
                                  ? AppLocalizations.of(context)!.planning_expenseTopUp
                                  : unpay
                                  ? AppLocalizations.of(context)!.planning_expenseMarkUnpaid
                                  : AppLocalizations.of(context)!.planning_expenseMarkPaid,
                              style: TextStyle(
                                color:
                                    unpay
                                        ? scheme.onSurfaceVariant
                                        : scheme.onPrimaryContainer,
                              ),
                            ),
                            ),
                            const Gap(Spacing.sm),
                            Icon(
                              topup
                                  ? Icons.add_circle_outline_rounded
                                  : unpay
                                  ? Icons.undo_rounded
                                  : Icons.check_circle_outline_rounded,
                              color:
                                  unpay
                                      ? scheme.onSurfaceVariant
                                      : scheme.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ),
                      // The delete takes the row away itself (and puts it back if it fails),
                      // so the swipe never leaves a dismissed widget in the tree.
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.endToStart) {
                          await (topup
                              ? _topUp(context, ref, item)
                              : _togglePaid(context, ref, item));
                        } else {
                          await _delete(context, ref, item);
                        }
                        return false;
                      },
                      child: MergeSemantics(
                        // One node per line, so the actions below are offered on the row itself.
                        child: Semantics(
                          // The swipes, for people who can't swipe.
                          customSemanticsActions: {
                            CustomSemanticsAction(
                                  label:
                                      topup
                                          ? AppLocalizations.of(context)!.planning_expenseTopUp
                                          : unpay
                                          ? AppLocalizations.of(context)!.planning_expenseMarkUnpaid
                                          : AppLocalizations.of(context)!.planning_expenseMarkPaid,
                                ):
                                () => topup
                                    ? _topUp(context, ref, item)
                                    : _togglePaid(context, ref, item),
                            CustomSemanticsAction(label: AppLocalizations.of(context)!.planning_expenseDelete):
                                () => _delete(context, ref, item),
                          },
                          // The app's standard row; the full-width divider between lines
                          // comes from the list, not the row.
                          child: InfoRowWidget(
                            title: item.text,
                            // InfoRowWidget's title, at normal weight.
                            titleStyle: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onSurface,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.normal,
                            ),
                            subtitle: [
                              if (item.dueDate != null)
                                AppLocalizations.of(context)!.planning_expenseDue(
                                  formatPlanningRange(context, item.dueDate, null),
                                ),
                              // "Last top-up 3 days ago - GH₵200.00".
                              if (topup)
                                for (final l in [planningTopupLabel(AppLocalizations.of(context)!, item, today)])
                                  if (l != null) l,
                              // "Paid for December - Kofi" (Round 6): who
                              // paid that month, never who ticked it.
                              if (r6 &&
                                  paid &&
                                  planningIsRepeatingBill(item) &&
                                  item.lastDone != null)
                                planningBillPaidLabel(
                                  AppLocalizations.of(context)!,
                                  item,
                                  who: switch (item.lastDone!.paidBy ??
                                      item.paidBy) {
                                    null => null,
                                    final p when p == me => AppLocalizations.of(context)!.planning_expenseYou,
                                    final p => planningMemberName(context, 
                                      detail.members,
                                      p,
                                    ),
                                  },
                                ),
                            ].join('\n'),
                            subTitleMaxLines: 2,
                            // A bill that repeats carries the checklist's glyph;
                                // Bills v2: then what's due, in a tag.
                            titleBuilder:
                                r6 && planningIsRepeatingBill(item)
                                    ? (title) => Row(
                                      children: [
                                        Flexible(child: title),
                                        const Gap(Spacing.xs),
                                        Semantics(
                                          label: switch (planningBillMonths(item)) {
                                            3 => AppLocalizations.of(context)!.planning_expenseRepeatsEvery3Months,
                                            12 => AppLocalizations.of(context)!.planning_expenseRepeatsEveryYear,
                                            _ => AppLocalizations.of(context)!.planning_expenseRepeatsMonthly,
                                          },
                                          child: Icon(
                                            Icons.repeat_rounded,
                                            key: ValueKey(
                                              'expense-repeat-${item.id}',
                                            ),
                                            size: 16,
                                            color: scheme.primary,
                                          ),
                                        ),
                                        if (billsV2)
                                          for (final tag in [planningBillDueTag(AppLocalizations.of(context)!, item, today)])
                                            if (tag != null) ...[
                                              const Gap(Spacing.xs),
                                              Flexible(
                                                child: _DueTag(
                                                  key: ValueKey('expense-due-tag-${item.id}'),
                                                  text: tag,
                                                ),
                                              ),
                                            ],
                                      ],
                                    )
                                    : (billsV2 && planningBillDueTag(AppLocalizations.of(context)!, item, today) != null
                                        ? (title) => Row(
                                          children: [
                                            Flexible(child: title),
                                            const Gap(Spacing.xs),
                                            Flexible(
                                              child: _DueTag(
                                                key: ValueKey('expense-due-tag-${item.id}'),
                                                text: planningBillDueTag(AppLocalizations.of(context)!, item, today)!,
                                              ),
                                            ),
                                          ],
                                        )
                                        : null),

                            titleMaxLines: 2,
                            showDivider: false,
                            onTap: () => _edit(context, ref, item),
                            leadingWidget: Semantics(
                              label:
                                  AppLocalizations.of(context)!.planning_expensePaidBySemantics(
                                    planningMemberName(context, detail.members, item.paidBy),
                                  ),
                              excludeSemantics: true,
                              child: CircleAvatar(
                                radius: 14,
                                // Light primary until paid, then primary: the budget chart's colours.
                                backgroundColor:
                                    paid
                                        ? scheme.primary
                                        : scheme.primary.withValues(
                                          alpha: 0.18,
                                        ),
                                child: Text(
                                  detail.member(item.paidBy)?.initial ?? '?',
                                  style: TextStyle(
                                    fontSize: 12.h,
                                    color:
                                        paid
                                            ? scheme.onPrimary
                                            : scheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            trailing:
                                item.amountMinor != null &&
                                        item.currency != null
                                    ? Text(
                                      formatPlanningMoney(
                                        item.amountMinor!,
                                        item.currency!,
                                      ),
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                        // A paid amount is struck through and no longer counts toward what's left.
                                        decoration:
                                            paid
                                                ? TextDecoration.lineThrough
                                                : null,
                                        color:
                                            paid
                                                ? scheme.outline
                                                : null,
                                      ),
                                    )
                                    : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    if (item.id != rows.last.id)
                      const AppDivider(padding: EdgeInsets.all(0)),
                  ],
                ),
              ),
          ],
        ),
        if (totals.isNotEmpty) ...[
          const Gap(Spacing.xs),
          const AppDivider(),
          // Filtered to one partner, the totals are just theirs, and say so.
          if (view.paidBy != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.sm),
              child: Text(
                AppLocalizations.of(context)!.planning_expensePaidBySemantics(
                  planningMemberName(context, detail.members, view.paidBy),
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          // The subtotals once anything is paid, then the total: the app's
          // rows, amounts under Prices.
          if (anyPaid && !allPaid) ...[
            _TotalRow(
              icon: Icons.check_circle_outline_rounded,
              title: AppLocalizations.of(context)!.planning_expensePaid,
              emphasis: true,
              amount: money((t) => t.paid),
              roll: roll((t) => t.paid),
              amountColor: scheme.primary,
            ),
            AppDivider(),
            _TotalRow(
              icon: Icons.schedule_rounded,
              title: AppLocalizations.of(context)!.planning_expenseLeftToPay,
              amount: money((t) => t.total - t.paid),
              roll: roll((t) => t.total - t.paid),
              amountColor: scheme.error,
              emphasis: true,
            ),
            // Between the subtotals and the Total; with none, the divider
            // above the totals is the only one (owner 2026-12-06).
            AppDivider(),
          ],
          _TotalRow(
            icon: Icons.receipt_long_outlined,
            title: AppLocalizations.of(context)!.planning_expenseTotal,
            subtitle: allPaid ? AppLocalizations.of(context)!.planning_expenseAllPaid : '',
            amount: money((t) => t.total),
            roll: roll((t) => t.total),
            emphasis: !anyPaid || allPaid,
            bold: true,
          ),
          // The totals, then Add expense.
          const Gap(Spacing.sm),
          const AppDivider(),
          const Gap(Spacing.sm),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add_rounded),
            label: Text(AppLocalizations.of(context)!.planning_expenseAddExpense),
            onPressed: () => _edit(context, ref, null),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: Text(block.title ?? AppLocalizations.of(context)!.planning_expenseDefaultTitle, style: theme.textTheme.titleMedium)),
          if (menu != null) menu!,
        ]),
        Gap(tabs ? Spacing.sm : Spacing.lg),
        // Always this widget, so the list keeps its place (and plays its
        // motion once) when the flag loads after the plan (owner 2026-12-07).
        PlanningTwoTabs(
            showTabs: tabs,
            tabs: [
              AppTabItem(
                label: AppLocalizations.of(context)!.planning_expenseTabBills,
                icon: Icons.receipt_long_outlined,
              ),
              AppTabItem(
                label: AppLocalizations.of(context)!.planning_expenseTabSpent,
                icon: Icons.pie_chart_outline_rounded,
              ),
            ],
            first: Column(crossAxisAlignment: CrossAxisAlignment.start, children: body),
            second: BillSpendView(block: block, detail: detail),
          ),
      ],
    );
  }
}

/// A view with its order resolved: as chosen, else due order for a block
/// with bills under Bills v2, else the order added.
PlanningExpenseView planningExpenseViewFor(
  PlanningExpenseView view,
  PlanningBlock block, {
  required bool billsV2,
}) {
  if (view.sort != null) return view;
  return view.withSort(
    billsV2 && planningBlockHasBills(block) ? PlanningExpenseSort.due : PlanningExpenseSort.added,
  );
}

/// "Overdue" in the error colour; "Due today" / "Due in N days" in the
/// theme's tertiary: small, beside a bill's name.
class _DueTag extends StatelessWidget {
  const _DueTag({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The tag's text is planningBillDueTag's, in the app's language.
    final overdue = text == AppLocalizations.of(context)!.todos_overdue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs + 2, vertical: 1),
      decoration: BoxDecoration(
        color: (overdue ? scheme.errorContainer : scheme.tertiaryContainer),
        borderRadius: BorderRadiusTokens.smAll,
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: overdue ? scheme.onErrorContainer : scheme.onTertiaryContainer,
        ),
      ),
    );
  }
}

/// Saves through [save], which returns null when done (the sheet closes)
/// or a message to show while the sheet stays open for a retry.
class ExpenseEditor extends StatefulWidget {
  const ExpenseEditor({
    super.key,
    required this.item,
    required this.members,
    required this.me,
    required this.defaultCurrency,
    required this.splitOn,
    required this.save,
    this.r6 = false,
    this.inBills = false,
    this.today,
    this.billsV2 = false,
  });
  final Future<String?> Function(Map<String, dynamic> fields, String id) save;
  final PlanningItem? item;
  final List<PlanningMember> members;
  final String? me;
  final String defaultCurrency;
  final bool splitOn;

  /// Round 6 on: "Repeats every month" and the Equal / amount / percentage
  /// split. Off: the editor exactly as before.
  final bool r6;

  /// A Home & bills plan: a new line with a due date repeats by default.
  final bool inBills;

  /// The device's today, for a repeat turned on with no due date.
  final DateTime? today;

  /// Bills v2: "Repeats" picks Never / Every month / Every 3 months /
  /// Every year in place of the monthly switch.
  final bool billsV2;

  @override
  State<ExpenseEditor> createState() => _ExpenseEditorState();
}

/// Bills v2: the kinds of expense line.
enum _Kind { bill, topup, oneOff }

class _ExpenseEditorState extends State<ExpenseEditor> {
  // A mic in What for (dictation, plan 2026-12-03); none in amounts.
  late final _label = DictationTextEditingController(
    text: widget.item?.text ?? '',
    maxCodePoints: 120,
  );
  late final _amount = TextEditingController(
    text: _initialAmount(widget.item?.amountMinor),
  );
  late final _share = TextEditingController(
    text: _initialAmount(widget.item?.splitShareMinor),
  );
  late String _currency = widget.item?.currency ?? widget.defaultCurrency;
  late String? _paidBy = widget.item?.paidBy ?? widget.me;
  late bool _equal = widget.item?.splitShareMinor == null;

  /// Round 6: how the other person's share is set.
  late _SplitMode _mode =
      widget.item?.splitPct != null
          ? _SplitMode.percent
          : (widget.item?.splitShareMinor != null
              ? _SplitMode.amount
              : _SplitMode.equal);
  late final _pct = TextEditingController(
    text: widget.item?.splitPct?.toString() ?? '',
  );

  /// Round 6: the line's repeat as it was, and as set now. A new line in
  /// Home & bills turns it on when a due date is first picked.
  late final bool _repeatBefore =
      widget.item != null && planningIsRepeatingBill(widget.item!);
  late bool _repeat = _repeatBefore;
  bool _repeatTouched = false;

  /// Bills v2: the repeat's wire freq ('monthly', 'quarterly', 'yearly'),
  /// as it was and as set now; null for none.
  late final String? _freqBefore =
      widget.item?.details.repeat?.toJson()['freq'] as String?;
  late String? _freq = _repeatBefore ? _freqBefore : null;

  /// Bills v2: Bill (repeats), Top-up (prepaid: no due date, no repeat) or
  /// One-off, as it was and as set now.
  late final bool _topupBefore = widget.item?.topup ?? false;
  late _Kind _kind =
      _topupBefore ? _Kind.topup : (_repeatBefore ? _Kind.bill : _Kind.oneOff);

  /// A bill's due date: optional, shown on the calendar.
  late DateTime? _due = widget.item?.dueDate;
  late final String _id = widget.item?.id ?? const Uuid().v4();
  bool _saving = false;
  String? _error;

  /// Set once Done is tapped with something missing, so its field says what.
  bool _tried = false;

  Future<void> _submit() async {
    if (_saving) return; // Done again while the first save is in flight
    // Any Save (a screen reader's too, with no touch): the words heard land
    // first.
    _label.keepDictatedWords(DictationStopReason.submitted);
    if (!_valid) {
      setState(() => _tried = true);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final fields = <String, dynamic>{
      'label': _label.text.trim(),
      'amount_minor': _amountMinor,
      'currency': _currency,
      'paid_by': _paidBy,
      'split_share_minor': _shareMinor,
      'due_date': _due == null ? null : planningYmd(_due!),
    };
    if (widget.r6) {
      if (widget.splitOn) {
        switch (_mode) {
          case _SplitMode.equal:
            fields['split_share_minor'] = null;
            if (widget.item?.splitPct != null) fields['split_pct'] = null;
          case _SplitMode.amount:
            fields['split_share_minor'] = parsePlanningMoney(
              _share.text,
              _currency,
            );
          case _SplitMode.percent:
            fields.remove('split_share_minor');
            fields['split_pct'] = _pctValue;
        }
      }
      // Sent only when it changed, so an edit doesn't resend the rule.
      if (widget.billsV2) {
        if (_freq != (_repeatBefore ? _freqBefore : null)) {
          fields['repeat'] = _freq == null ? null : {'freq': _freq};
        }
        if ((_kind == _Kind.topup) != _topupBefore) {
          fields['topup'] = _kind == _Kind.topup;
        }
      } else if (_repeat != _repeatBefore) {
        fields['repeat'] = _repeat ? {'freq': 'monthly'} : null;
      }
    }
    final error = await widget.save(fields, _id);
    if (!mounted) return;
    if (error == null) {
      popPlanningSheet(context);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  String _initialAmount(int? minor) {
    if (minor == null) return '';
    final digits = planningCurrencyDigits(
      widget.item?.currency ?? widget.defaultCurrency,
    );
    if (digits == 0) return '$minor';
    final s = minor.toString().padLeft(digits + 1, '0');
    return '${s.substring(0, s.length - digits)}.${s.substring(s.length - digits)}';
  }

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    _share.dispose();
    _pct.dispose();
    super.dispose();
  }

  /// The percentage typed, when it is a whole number from 0 to 100.
  int? get _pctValue {
    final n = int.tryParse(_pct.text.trim());
    return n != null && n >= 0 && n <= 100 ? n : null;
  }

  bool get _pctInvalid =>
      widget.r6 &&
      widget.splitOn &&
      _mode == _SplitMode.percent &&
      _pct.text.trim().isNotEmpty &&
      _pctValue == null;

  void _setDue(DateTime? d) {
    setState(() {
      // A new Home & bills line repeats once it has a due date, unless
      // the switch was already set by hand.
      if (widget.r6 &&
          widget.inBills &&
          widget.item == null &&
          !_repeatTouched &&
          _due == null &&
          d != null) {
        _repeat = true;
        _freq ??= 'monthly';
        if (_kind == _Kind.oneOff) _kind = _Kind.bill;
      }
      _due = d;
    });
  }

  void _setRepeat(bool on) => setState(() {
    _repeatTouched = true;
    _repeat = on;
    // As the server would: a bill that repeats needs a due date.
    if (on && _due == null) {
      final t = widget.today ?? DateTime.now();
      _due = DateTime(t.year, t.month, t.day);
    }
  });

  /// A group of the sheet's fields: a flat card with room top and bottom.
  Widget _card(Widget child) => CardInkWell(
        elevation: 0,
        semanticContainer: false,
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.lg),
        child: child,
      );

  /// Bills v2: what kind of line. A bill repeats (every month by default);
  /// a top-up has no due date and no repeat; a one-off neither repeats.
  Widget _kindPick() => GlassSelect<_Kind>(
    key: const ValueKey('expense-kind-pick'),
    value: _kind,
    decoration: InputDecoration(labelText: AppLocalizations.of(context)!.planning_expenseKind),
    items: [
      (_Kind.bill, AppLocalizations.of(context)!.planning_expenseKindBill),
      (_Kind.topup, AppLocalizations.of(context)!.planning_expenseKindTopUp),
      (_Kind.oneOff, AppLocalizations.of(context)!.planning_expenseKindOneOff),
    ],
    onChanged: (k) {
      if (k == _kind) return;
      _kind = k;
      switch (k) {
        case _Kind.bill:
          _freq ??= 'monthly';
          _setRepeat(true);
        case _Kind.topup:
          _freq = null;
          _setRepeat(false);
          setState(() => _due = null);
        case _Kind.oneOff:
          _freq = null;
          _setRepeat(false);
      }
    },
  );

  /// Bills v2: how often a bill repeats (a repeat needs a due date, as the
  /// switch's). Never is the Kind "One-off".
  Widget _repeatPick() => GlassSelect<String?>(
    key: const ValueKey('expense-repeat-pick'),
    value: _freq,
    decoration: InputDecoration(labelText: AppLocalizations.of(context)!.planning_expenseRepeats),
    items: [
      ('monthly', AppLocalizations.of(context)!.planning_expenseEveryMonth),
      ('quarterly', AppLocalizations.of(context)!.planning_expenseEvery3Months),
      ('yearly', AppLocalizations.of(context)!.planning_expenseEveryYear),
    ],
    onChanged: (v) {
      _freq = v;
      _setRepeat(v != null);
    },
  );

  /// "Repeats every month": the whole row toggles (no ListTile in sheets).
  Widget _repeatRow(ColorScheme scheme) => MergeSemantics(
    child: InkWell(
      key: const ValueKey('expense-repeat-row'),
      onTap: () => _setRepeat(!_repeat),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
        child: Row(
          children: [
            Icon(Icons.repeat_rounded, color: scheme.primary),
            const Gap(Spacing.md),
            Expanded(child: Text(AppLocalizations.of(context)!.planning_expenseRepeatsEveryMonth)),
            Switch(value: _repeat, onChanged: _setRepeat),
          ],
        ),
      ),
    ),
  );

  int? get _amountMinor => parsePlanningMoney(_amount.text, _currency);
  int? get _shareMinor =>
      _equal ? null : parsePlanningMoney(_share.text, _currency);

  bool get _valid =>
      _label.text.trim().isNotEmpty &&
      _amountMinor != null &&
      (widget.r6 && widget.splitOn
          ? switch (_mode) {
            _SplitMode.equal => true,
            _SplitMode.amount => () {
              final share = parsePlanningMoney(_share.text, _currency);
              return share != null && share <= _amountMinor!;
            }(),
            _SplitMode.percent => _pctValue != null,
          }
          : (_equal || (_shareMinor != null && _shareMinor! <= _amountMinor!)));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelColor = scheme.onSurface.withValues(alpha: 0.6);
    final currencies =
        {
          widget.defaultCurrency,
          _currency,
          ...planningCommonCurrencies,
        }.toList();
    final labelError =
        _tried && _label.text.trim().isEmpty ? AppLocalizations.of(context)!.planning_expenseSayWhatFor : null;
    final amountError =
        _amount.text.isNotEmpty && _amountMinor == null
            ? AppLocalizations.of(context)!.planning_expenseEnterAmountLike
            : (_tried && _amount.text.trim().isEmpty
                ? AppLocalizations.of(context)!.planning_expenseEnterAmount
                : null);
    final byAmount =
        widget.r6 && widget.splitOn ? _mode == _SplitMode.amount : !_equal;
    final typedShare = parsePlanningMoney(_share.text, _currency);
    final shareError =
        byAmount &&
                _tried &&
                (typedShare == null ||
                    (_amountMinor != null && typedShare > _amountMinor!))
            ? AppLocalizations.of(context)!.planning_expenseEnterShare
            : null;
    final pctError =
        _pctInvalid || (_tried && _mode == _SplitMode.percent && _pctValue == null)
            ? AppLocalizations.of(context)!.planning_expenseEnterPercent
            : null;
    final pctShare =
        _pctValue == null || _amountMinor == null
            ? null
            : planningSplitShare(amountMinor: _amountMinor, pct: _pctValue);
    // Compact fields, with room for an error line only while there is one.
    double? height(String? error) =>
        error == null ? FormTokens.compactFieldHeight : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Done saves; something missing keeps the sheet open and its field says what.
        BottomSheetHeader(
            actionLabel: AppLocalizations.of(context)!.commonSave,
          title: widget.item == null ? AppLocalizations.of(context)!.planning_expenseAddExpense : AppLocalizations.of(context)!.planning_expenseEditExpense,
          // A percentage over 100 keeps the sheet open (_valid); a null
          // onPressed would close it.
          onPressed: _submit,
        ),
        if (_saving) const LinearProgressIndicator(),
        Flexible(
          child: SingleChildScrollView(
            // The sheet doesn't shrink for the keyboard: room under the
            // fields for it, so they still scroll into view (owner 2026-12-06).
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Room between Save and the first card (owner 2026-12-06).
                const Gap(Spacing.lg),
                // What for and Amount on one card; the due date and its
                // repeat on another; flat, with room top and bottom
                // (owner 2026-12-06).
                _card(Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                AppTextFormField(
                  controller: _label,
                  dictation: true,
                  autofocus: widget.item == null,
                  textCapitalization: TextCapitalization.sentences,
                  label: AppLocalizations.of(context)!.planning_expenseWhatFor,
                  hintText: AppLocalizations.of(context)!.planning_expenseWhatForHint,
                  labelColor: labelColor,
                  height: height(labelError),
                  errorText: labelError,
                  inputFormatters: [CodePointLengthFormatter(120)],
                  onChanged: (_) => setState(() {}),
                ),
                const Gap(Spacing.sm),
                AppTextFormField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  label: AppLocalizations.of(context)!.planning_expenseAmount,
                  hintText: planningMoneyHint(_currency),
                  labelColor: labelColor,
                  // The suffix holds the box at 48, so the currency sits centred in it.
                  height: amountError == null ? kMinInteractiveDimension : null,
                  errorText: amountError,
                  onChanged: (_) => setState(() {}),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: Spacing.sm),
                    child: GlassSelect<String>(
                      value: _currency,
                      items: [for (final c in currencies) (c, c)],
                      onChanged: (c) => setState(() => _currency = c),
                    ),
                  ),
                ),
                  ],
                )),
                const Gap(Spacing.sm),
                _card(Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                if (widget.r6 && widget.billsV2) ...[
                  _kindPick(),
                  // Room, not a line, above the due date (owner 2026-12-07).
                  if (_kind != _Kind.topup) const Gap(Spacing.md),
                ],
                // The same row the checklist picks a to-do's due date from.
                if (!(widget.r6 && widget.billsV2 && _kind == _Kind.topup))
                InfoRowWidget(
                  icon: Icons.event_rounded,
                  showAvatar: false,
                  iconSize: 20.h,
                  iconColor: scheme.primary,
                  title:
                      _due == null
                          ? AppLocalizations.of(context)!.planning_expenseNoDueDate
                          : AppLocalizations.of(context)!.planning_expenseDue(formatPlanningRange(context, _due, null)),
                  subtitle: '',
                  padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                  showDivider: false,
                  showTrailingArrow: _due == null,
                  trailing:
                      _due == null
                          ? null
                          : IconButton(
                            tooltip: AppLocalizations.of(context)!.planning_expenseClearDueDate,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() => _due = null),
                          ),
                  onTap: () async {
                    final d = await pickPlanningDate(
                      context,
                      initial: _due,
                      onChanged: widget.r6 ? _setDue : (d) => setState(() => _due = d),
                    );
                    if (!mounted) return;
                    if (widget.r6) {
                      _setDue(d);
                    } else {
                      setState(() => _due = d);
                    }
                  },
                ),
                if (widget.r6 && !widget.billsV2) ...[
                  // The app's divider between the date and its repeat.
                  const AppDivider(),
                  _repeatRow(scheme),
                ],
                if (widget.r6 && widget.billsV2 && _kind == _Kind.bill) ...[
                  const AppDivider(),
                  _repeatPick(),
                ],
                  ],
                )),
                // The same gap as between the other cards (owner 2026-12-06).
                const Gap(Spacing.sm),
                // Paid by on its own flat card too (owner 2026-12-06).
                _card(Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                Text(
                  AppLocalizations.of(context)!.planning_expensePaidByLabel,
                  // Centred over its choice (owner 2026-12-06).
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: labelColor),
                ),
                const Gap(Spacing.xs),
                // The same segmented choice as the checklist's "Who's on it".
                SegmentedButton<String>(
                  segments: [
                    for (final m in widget.members)
                      ButtonSegment(
                        value: m.id,
                        label: Text(
                          m.id == widget.me
                              ? AppLocalizations.of(context)!.planning_expenseMe
                              : (m.displayName.isEmpty
                                  ? AppLocalizations.of(context)!.planning_expensePartner
                                  : m.displayName),
                        ),
                      ),
                  ],
                  selected: {if (_paidBy != null) _paidBy!},
                  // Only before anyone is chosen (no "me" to default to).
                  emptySelectionAllowed: _paidBy == null,
                  onSelectionChanged: (s) {
                    if (s.isNotEmpty) setState(() => _paidBy = s.first);
                  },
                ),
                  ],
                )),
                if (widget.splitOn && widget.r6) ...[
                  const Gap(Spacing.sm),
                  GlassSelect<_SplitMode>(
                    key: const ValueKey('expense-split-mode'),
                    value: _mode,
                    decoration: InputDecoration(labelText: AppLocalizations.of(context)!.planning_expenseSplit),
                    items: [
                      (_SplitMode.equal, AppLocalizations.of(context)!.planning_expenseSplitEqual),
                      (_SplitMode.amount, AppLocalizations.of(context)!.planning_expenseSplitAmount),
                      (_SplitMode.percent, AppLocalizations.of(context)!.planning_expenseSplitPercent),
                    ],
                    onChanged: (m) => setState(() => _mode = m),
                  ),
                  if (_mode == _SplitMode.amount) ...[
                    const Gap(Spacing.sm),
                    AppTextFormField(
                      controller: _share,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      label: AppLocalizations.of(context)!.planning_expenseOtherShare,
                      hintText: planningMoneyHint(_currency),
                      labelColor: labelColor,
                      helperText:
                          shareError == null
                              ? AppLocalizations.of(context)!.planning_expenseOtherShareHelper
                              : null,
                      errorText: shareError,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                  if (_mode == _SplitMode.percent) ...[
                    const Gap(Spacing.sm),
                    AppTextFormField(
                      key: const ValueKey('expense-split-pct'),
                      controller: _pct,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      label: AppLocalizations.of(context)!.planning_expenseOtherSharePercent,
                      hintText: '50',
                      labelColor: labelColor,
                      suffixText: '%',
                      helperText:
                          pctError == null && pctShare != null
                              ? '= ${formatPlanningMoney(pctShare, _currency)}'
                              : null,
                      errorText: pctError,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ],
                if (widget.splitOn && !widget.r6) ...[
                  const Gap(Spacing.xs),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(AppLocalizations.of(context)!.planning_expenseSplitEqually),
                    value: _equal,
                    onChanged: (v) => setState(() => _equal = v),
                  ),
                  if (!_equal)
                    AppTextFormField(
                      controller: _share,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      label: AppLocalizations.of(context)!.planning_expenseOtherShare,
                      hintText: planningMoneyHint(_currency),
                      labelColor: labelColor,
                      helperText:
                          shareError == null
                              ? AppLocalizations.of(context)!.planning_expenseOtherShareHelper
                              : null,
                      errorText: shareError,
                      onChanged: (_) => setState(() {}),
                    ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Spacing.sm),
                    child: Text(_error!, style: TextStyle(color: scheme.error)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// How the other person's share is set (Round 6).
enum _SplitMode { equal, amount, percent }

/// A line of an Expenses block's totals: the app's InfoRowWidget, with the
/// amount at the end, under Prices.
class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.icon,
    required this.title,
    required this.amount,
    this.roll,
    this.subtitle = '',
    this.emphasis = false,
    this.amountColor,
    this.bold = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;

  /// The amount as a figure, so it rolls; null shows [amount] as it is.
  final ({int minor, String currency})? roll;

  /// The figure that matters most: what's left to pay, or the total.
  final bool emphasis;

  /// Colours only the amount (with its currency); the title and icon keep
  /// theirs. Null keeps the usual text colour.
  final Color? amountColor;

  /// The amount in bold (the Total row).
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InfoRowWidget(
      icon: icon,
      iconSize: 0,
      title: title,
      titleFontSize: 12.h,

      subtitle: subtitle,
      showAvatar: false,
      showDivider: false,
      trailing: () {
        final style = (emphasis
                ? theme.textTheme.titleSmall
                : theme.textTheme.bodyLarge)
            ?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: amountColor,
              fontWeight: bold ? FontWeight.bold : null,
            );
        final r = roll;
        return r == null
            ? Text(amount, style: style)
            : PlanningRollingMoney(minor: r.minor, currency: r.currency, style: style);
      }(),
    );
  }
}
