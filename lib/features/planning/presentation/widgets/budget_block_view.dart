import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/app_tabs.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/charts/arc_gauge.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/expense_view.dart';
import '../../domain/planning_money.dart';
import '../planning_providers.dart';
import '../planning_workspace_flag.dart';
import '../planning_ui.dart';
import 'expenses_block_view.dart' show planningCommonCurrencies;
import 'planning_block_picker.dart';
import 'planning_rolling_amount.dart';
import 'planning_spend_chart.dart';
import 'planning_two_tabs.dart';

/// How a budget names what it counts, in its Counts row.
String planningBudgetSourceLabel(AppLocalizations l, PlanningBlock source) => switch (source.type) {
  _ when source.isGroceries => l.planning_budgetSourceGroceries(source.title ?? l.planning_budgetShoppingList),
  PlanningBlockType.table => l.planning_budgetSourceTable(source.title ?? l.planning_tableDefaultTitle),
  PlanningBlockType.wishlist => l.planning_budgetSourceWishlist(source.title ?? l.planning_budgetWishlist),
  _ => source.title ?? l.planning_expenseDefaultTitle,
};

/// A message written around one {amount} placeholder, split into the words
/// before and after it, for [PlanningRollingMoney]'s prefix and suffix. The
/// language decides the order.
(String, String) _aroundAmount(String Function(String amount) message) {
  const mark = '\u0001';
  final parts = message(mark).split(mark);
  return (parts.first, parts.length > 1 ? parts.last : '');
}

/// A target against what it counts — all of the plan's expense lines, one
/// Expenses block, or a table's money columns (its Counts row). Spent is
/// computed by the server; other currencies are shown, never converted.
class BudgetBlockView extends ConsumerWidget {
  const BudgetBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.defaultCurrency,
    this.menu,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final String defaultCurrency;

  /// The block's options menu, beside the title, so the gauge and tabs
  /// span the card (owner 2026-12-06).
  final Widget? menu;

  String get _currency => block.targetCurrency ?? defaultCurrency;

  Future<void> _setTarget(BuildContext context, WidgetRef ref) async {
    final computed = block.budget;
    final picked = await BottomSheetUtils.showDocumentationBottomSheet<
      ({int minor, String currency})
    >(
      context: context,
      // Neutral, so the field stands out against it.
      backgroundColor: Theme.of(context).colorScheme.neutral,
      widget: _BudgetSheet(
        currency: _currency,
        planCurrency: defaultCurrency,
        initialMinor: block.targetMinor,
        // What it counts now, per currency, for the hint on a switch. A
        // table's money follows the budget's currency, so nothing is left
        // out by a switch (owner 2026-12-07).
        counted: computed?.source == PlanningBudgetSource.table ? const {} : {
          if (computed != null && computed.spentMinor > 0)
            _currency: computed.spentMinor,
          for (final o in computed?.otherCurrencies ?? const <(String, int)>[])
            if (o.$2 > 0) o.$1: o.$2,
        },
      ),
    );
    if (picked == null || !context.mounted) return;
    try {
      await ref
          .read(planningEntryProvider(args).notifier)
          .setTarget(block, picked.minor, picked.currency);
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_budgetPartnerChanged,
        );
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  /// Counts: all expenses, one Expenses block or a money table. The rest of
  /// the payload (its title) is kept.
  Future<void> _chooseSource(
    BuildContext context,
    WidgetRef ref,
    List<PlanningBlock> sources,
    String? current,
  ) async {
    final chosen = await pickPlanningLink(
      context,
      title: AppLocalizations.of(context)!.planning_budgetWhatItCounts,
      sheetKey: const ValueKey('planning-budget-source-sheet'),
      current: current ?? '',
      options: [
        PlanningLinkOption(
          id: '',
          title: AppLocalizations.of(context)!.planning_budgetAllExpenses,
          subtitle: AppLocalizations.of(context)!.planning_budgetAllExpensesHint,
          icon: Icons.receipt_long_outlined,
        ),
        for (final b in sources)
          PlanningLinkOption(
            id: b.id,
            title:
                b.title ??
                switch (b.type) {
                  _ when b.isGroceries => AppLocalizations.of(context)!.planning_budgetShoppingList,
                  PlanningBlockType.table => AppLocalizations.of(context)!.planning_tableDefaultTitle,
                  PlanningBlockType.wishlist => AppLocalizations.of(context)!.planning_budgetWishlist,
                  _ => AppLocalizations.of(context)!.planning_expenseDefaultTitle,
                },
            subtitle: switch (b.type) {
              _ when b.isGroceries =>
                AppLocalizations.of(context)!.planning_budgetSubGroceries(
                  b.title ?? AppLocalizations.of(context)!.planning_budgetShoppingList,
                ),
              PlanningBlockType.table => AppLocalizations.of(context)!.planning_budgetSubTable,
              PlanningBlockType.wishlist =>
                AppLocalizations.of(context)!.planning_budgetSubWishlist(
                  b.title ?? AppLocalizations.of(context)!.planning_budgetWishlist,
                ),
              _ => AppLocalizations.of(context)!.planning_expenseDefaultTitle,
            },
            icon: switch (b.type) {
              _ when b.isGroceries => Icons.shopping_cart_outlined,
              PlanningBlockType.table => Icons.table_chart_outlined,
              PlanningBlockType.wishlist => Icons.card_giftcard_rounded,
              _ => Icons.payments_outlined,
            },
          ),
      ],
    );
    if (chosen == null || chosen == (current ?? '') || !context.mounted) return;
    final payload = {...block.payload}..remove('source_block_id');
    if (chosen.isNotEmpty) payload['source_block_id'] = chosen;
    try {
      await ref
          .read(planningEntryProvider(args).notifier)
          .updateBlockPayload(block, payload);
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_budgetPartnerChanged,
        );
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blocks =
        ref.watch(planningEntryProvider(args)).valueOrNull?.blocks ?? const [];
    // Wishlists count only with Round 2 on; shopping lists with Round 3.
    final wishlists = ref.watch(planningWorkspaceR2OnProvider);
    final groceries = ref.watch(planningWorkspaceR3OnProvider);
    final sources = [
      for (final b in blocks)
        if (PlanningEntryController.isBudgetSource(b) &&
            (wishlists || b.type != PlanningBlockType.wishlist) &&
            (groceries || !b.isGroceries))
          b,
    ];
    final computed =
        block.budget ??
        const PlanningBudgetComputed(spentMinor: 0, otherCurrencies: []);
    // What the server really counted; a link to a deleted block reads as
    // all expenses, as it is counted.
    final counted =
        computed.source == PlanningBudgetSource.all
            ? null
            : blocks.where((b) => b.id == computed.sourceBlockId).firstOrNull;
    // A shopping list's budget reads its Estimated total, not money spent.
    final estimate = computed.source == PlanningBudgetSource.groceries;
    final target = block.targetMinor;
    final spent = computed.spentMinor;
    final over = target != null && spent > target;
    // Round 6: a bill that repeats reads as paid while this month's is,
    // exactly as the Expenses view reads it.
    final r6 = ref.watch(planningWorkspaceR6OnProvider);
    final today = ref.watch(planningTodayProvider);
    final chart = planningBudgetChart(
      AppLocalizations.of(context)!,
      block,
      blocks,
      planCurrency: defaultCurrency,
      today: r6 ? today : null,
    );
    // Budget: the gauge, what it counts and Set budget. Breakdown: only the
    // chart of what it counts, and its key.
    final progress = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (target == null)
          PlanningRollingMoney(
            minor: spent,
            currency: _currency,
            prefix:
                _aroundAmount(
                  estimate ? l.planning_budgetNoneEstimated : l.planning_budgetNoneSpent,
                ).$1,
            suffix:
                _aroundAmount(
                  estimate ? l.planning_budgetNoneEstimated : l.planning_budgetNoneSpent,
                ).$2,
            style: TextStyle(color: scheme.outline),
          )
        else ...[
          // Room above the gauge, as below it (owner 2026-12-07).
          const Gap(Spacing.lg),
          // What's left of the budget, as a gauge; red once it's over.
          Center(
            child: ArcGauge(
              fraction: target == 0 ? 1 : spent / target,
              over: over,
              headline:
                  over
                      ? l.planning_budgetOver(formatPlanningMoney(spent - target, _currency))
                      : l.planning_budgetLeft(formatPlanningMoney(target - spent, _currency)),
              // Rolls up with the arc as it fills.
              headlineBuilder:
                  (style) => PlanningRollingMoney(
                    minor: over ? spent - target : target - spent,
                    currency: _currency,
                    prefix: _aroundAmount(over ? l.planning_budgetOver : l.planning_budgetLeft).$1,
                    suffix: _aroundAmount(over ? l.planning_budgetOver : l.planning_budgetLeft).$2,
                    style: style,
                    textAlign: TextAlign.center,
                  ),
              caption: l.planning_budgetOf(formatPlanningMoney(target, _currency)),
              semanticLabel: l.planning_newPlanBudget,
            ),
          ),
          Center(
            child: PlanningRollingMoney(
              minor: spent,
              currency: _currency,
              prefix: _aroundAmount(estimate ? l.planning_budgetEstimatedAmount : l.planning_budgetSpentAmount).$1,
              suffix: _aroundAmount(estimate ? l.planning_budgetEstimatedAmount : l.planning_budgetSpentAmount).$2,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
        if (computed.otherCurrencies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Text(
              (estimate ? l.planning_budgetAlsoEstimated : l.planning_budgetAlsoSpent)(
                computed.otherCurrencies.map((o) => formatPlanningMoney(o.$2, o.$1)).join(' · '),
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.outline),
            ),
          ),
        // Room, then a divider above Counts (owner 2026-12-07).
        const Gap(Spacing.lg),
        const AppDivider(),
        const Gap(Spacing.sm),
        InfoRowWidget(
          icon: Icons.filter_list_rounded,
          showAvatar: false,
          iconSize: 20,
          iconColor: scheme.primary,
          title:
              l.planning_budgetCounts(counted == null ? l.planning_budgetAllExpenses : planningBudgetSourceLabel(l, counted)),
          subtitle: '',
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
          showDivider: false,
          showTrailingArrow: true,
          onTap: () => _chooseSource(context, ref, sources, counted?.id),
        ),
        const Gap(Spacing.sm),
        const AppDivider(),
        const Gap(Spacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.savings_outlined),
            label: Text(l.planning_budgetSet),
            onPressed: () => _setTarget(context, ref),
          ),
        ),
      ],
    );
    final breakdown =
        chart == null
            ? Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
              child: Center(
                child: Text(
                  l.planning_budgetBreakdownEmpty,
                  style: TextStyle(color: scheme.outline),
                ),
              ),
            )
            : PlanningSpendChart(chart: chart);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(child: Text(block.title ?? l.planning_newPlanBudget, style: theme.textTheme.titleMedium)),
          if (menu != null) menu!,
        ]),
        const Gap(Spacing.sm),
        PlanningTwoTabs(
          tabs: [
            AppTabItem(label: l.planning_newPlanBudget, icon: Icons.donut_large_rounded),
            AppTabItem(label: l.planning_budgetTabBreakdown, icon: Icons.pie_chart_outline_rounded),
          ],
          first: progress,
          second: breakdown,
        ),
      ],
    );
  }
}

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({
    required this.currency,
    required this.planCurrency,
    required this.initialMinor,
    this.counted = const {},
  });
  final String currency;
  final String planCurrency;
  final int? initialMinor;

  /// What the budget counts now, per currency (minor units).
  final Map<String, int> counted;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  // Changeable, as an expense's (owner 2026-12-07): a trip abroad budgets
  // in the currency it spends.
  late String _currency = widget.currency;
  late final _c = TextEditingController(
    text:
        widget.initialMinor == null
            ? ''
            : formatPlanningMoney(
              widget.initialMinor!,
              widget.currency,
            ).replaceAll(RegExp(r'[^0-9.,]'), ''),
  );

  /// Set once Done is tapped with nothing usable, so the field says why.
  bool _tried = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Done saves; an empty or unreadable amount keeps the sheet open.
  void _done() {
    final parsed = parsePlanningMoney(_c.text, _currency);
    if (parsed == null) {
      setState(() => _tried = true);
      return;
    }
    popPlanningSheet(context, (minor: parsed, currency: _currency));
  }

  @override
  Widget build(BuildContext context) {
    final parsed = parsePlanningMoney(_c.text, _currency);
    final currencies =
        {_currency, widget.planCurrency, ...planningCommonCurrencies}.toList();
    // Switching away from what's been counted leaves it out: say so, never
    // a silent drop in the gauge (owner 2026-12-07).
    final leftOut = [
      for (final e in widget.counted.entries)
        if (e.key != _currency) formatPlanningMoney(e.value, e.key),
    ];
    final hint =
        _currency != widget.currency && leftOut.isNotEmpty
            ? AppLocalizations.of(context)!.planning_budgetOnlyCurrency(
              _currency,
              leftOut.reduce((a, b) => AppLocalizations.of(context)!.planning_budgetAmountsJoin(a, b)),
            )
            : null;
    final error =
        (_c.text.isNotEmpty || _tried) && parsed == null
            ? AppLocalizations.of(context)!.planning_budgetEnterAmount
            : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: AppLocalizations.of(context)!.planning_budgetSet, actionLabel: AppLocalizations.of(context)!.commonSave, onPressed: _done),
        AppTextFormField(
          controller: _c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          label: AppLocalizations.of(context)!.planning_newPlanBudget,
          hintText: planningMoneyHint(_currency, 500),
          labelColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.6),
          // The suffix holds the box at 48, so the currency sits centred
          // in it, as in the expense sheet.
          height: error == null ? kMinInteractiveDimension : null,
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: Spacing.sm),
            child: GlassSelect<String>(
              value: _currency,
              items: [for (final c in currencies) (c, c)],
              onChanged: (c) => setState(() => _currency = c),
            ),
          ),
          errorText: error,
          onChanged: (_) => setState(() {}),
          onFieldSubmitted: (_) => _done(),
        ),
        if (hint != null) ...[
          const Gap(Spacing.sm),
          Text(
            hint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
