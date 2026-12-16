import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/bill_spend.dart';
import '../../domain/expense_view.dart';
import '../../domain/planning_money.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'planning_rolling_amount.dart';
import 'planning_spend_chart.dart';

/// Bills v2's Spent tab (plan docs/superpowers/plans/2026-12-08-home-bills.md):
/// what went on a block's bills this month, quarter or year, stepping back
/// with Previous; the total, a chart, each bill highest first with its
/// change on the period before, and (split on) who paid what.
class BillSpendView extends ConsumerStatefulWidget {
  const BillSpendView({super.key, required this.block, required this.detail});
  final PlanningBlock block;
  final PlanningEntryDetail detail;

  @override
  ConsumerState<BillSpendView> createState() => _BillSpendViewState();
}

class _BillSpendViewState extends ConsumerState<BillSpendView> {
  PlanningSpendPeriod _period = PlanningSpendPeriod.month;

  /// A day in the period shown; null is the current one.
  DateTime? _day;

  ({String blockId, DateTime from, DateTime to, int stamp}) _key(
    DateTime day,
    int stamp,
  ) {
    final r = planningSpendRange(_period, day);
    return (blockId: widget.block.id, from: r.from, to: r.to, stamp: stamp);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(planningTodayProvider);
    final day = _day ?? today;
    // Any change to the lines (a payment, a top-up) loads the figures again.
    final stamp = Object.hashAll([
      for (final i in widget.block.items)
        (i.id, i.version, i.lastDone?.at, i.checkedAt),
    ]);
    final now = ref.watch(planningBillSpendProvider(_key(day, stamp)));
    final before =
        ref
            .watch(
              planningBillSpendProvider(
                _key(planningSpendStep(_period, day, -1), stamp),
              ),
            )
            .valueOrNull;
    final next = planningSpendStep(_period, day, 1);
    final me = ref.watch(planningCurrentUserIdProvider);
    final splitOn = widget.detail.entry.split != null;
    final planCurrency = widget.detail.entry.currency;
    String who(String id) =>
        id == me ? loc.planning_billSpendYou : planningMemberName(context, widget.detail.members, id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PlanningSpendPeriod>(
          key: const ValueKey('bill-spend-period'),
          segments: [
            ButtonSegment(
              value: PlanningSpendPeriod.month,
              label: Text(loc.planning_billSpendMonth),
            ),
            ButtonSegment(
              value: PlanningSpendPeriod.quarter,
              label: Text(loc.planning_billSpendQuarter),
            ),
            ButtonSegment(value: PlanningSpendPeriod.year, label: Text(loc.planning_billSpendYear)),
          ],
          selected: {_period},
          showSelectedIcon: false,
          onSelectionChanged:
              (s) => setState(() {
                _period = s.first;
                _day = null; // back to the current period
              }),
        ),
        const Gap(Spacing.sm),
        Row(
          children: [
            IconButton(
              key: const ValueKey('bill-spend-previous'),
              tooltip: loc.planning_billSpendPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed:
                  () => setState(
                    () => _day = planningSpendStep(_period, day, -1),
                  ),
            ),
            Expanded(
              child: Text(
                planningSpendLabel(_period, day),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
            ),
            IconButton(
              key: const ValueKey('bill-spend-next'),
              tooltip: loc.planning_billSpendNext,
              icon: const Icon(Icons.chevron_right_rounded),
              // No periods still to come.
              onPressed:
                  next.isAfter(today)
                      ? null
                      : () => setState(() => _day = next),
            ),
          ],
        ),
        const Gap(Spacing.sm),
        switch (now) {
          AsyncData(:final value) => _body(
            context,
            value,
            before,
            planCurrency: planCurrency,
            who: splitOn ? who : null,
          ),
          AsyncError() => Row(
            children: [
              Expanded(
                child: Text(
                  loc.planning_billSpendLoadError,
                  style: TextStyle(color: scheme.outline),
                ),
              ),
              TextButton(
                onPressed:
                    () => ref.invalidate(
                      planningBillSpendProvider(_key(day, stamp)),
                    ),
                child: Text(loc.errorRetry),
              ),
            ],
          ),
          // The app's skeleton while it loads (owner 2026-12-07).
          _ => Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            child: SchimmerSkeletonLines(
              semanticsLabel: loc.planning_billSpendLoading,
            ),
          ),
        },
      ],
    );
  }

  Widget _body(
    BuildContext context,
    PlanningBillSpend spend,
    PlanningBillSpend? before, {
    required String planCurrency,
    required String Function(String id)? who,
  }) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (spend.lines.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
        child: Text(
          loc.planning_billSpendEmpty,
          style: TextStyle(color: scheme.outline),
        ),
      );
    }
    final totals = spend.totals(planCurrency: planCurrency);
    final first = totals.entries.first;
    final overall =
        before == null
            ? null
            : planningSpendChangeLabel(
              loc,
              first.value,
              before.totals(planCurrency: planCurrency)[first.key] ?? 0,
              _period,
            );
    final chart = planningSpendChartFrom(loc, spend.chartLines, currency: first.key);
    final amountStyle = theme.textTheme.titleSmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The total, per currency (the plan's first), with its change.
        InfoRowWidget(
          title: loc.planning_billSpendTotal,
          subtitle: overall ?? '',
          icon: Icons.receipt_long_outlined,
          iconColor: scheme.primary,
          iconSize: 20,
          showAvatar: false,
          showDivider: false,
          trailing:
              totals.length == 1
                  ? PlanningRollingMoney(
                    minor: first.value,
                    currency: first.key,
                    style: amountStyle?.copyWith(fontWeight: FontWeight.bold),
                  )
                  : Text(
                    totals.entries
                        .map((e) => formatPlanningMoney(e.value, e.key))
                        .join(' · '),
                    style: amountStyle?.copyWith(fontWeight: FontWeight.bold),
                  ),
        ),
        if (chart != null) ...[
          const Gap(Spacing.md),
          PlanningSpendChart(chart: chart),
        ],
        const Gap(Spacing.sm),
        const AppDivider(),
        // Each bill settles in, one after another (owner 2026-12-07).
        AnimatedKeyedColumn(
          cascadeIn: true,
          children: [
            for (final (n, l) in spend.lines.indexed)
              KeyedSubtree(
                key: ValueKey('spent-${l.itemId}-${l.currency}'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InfoRowWidget(
                      title: l.text,
                      subtitle: [
                        if (before != null)
                          for (final c in [
                            planningSpendChangeLabel(
              loc,
                              l.minor,
                              before.minorFor(l.itemId, l.currency),
                              _period,
                            ),
                          ])
                            if (c != null) c,
                        // Who paid what, when the plan splits costs.
                        if (who != null && l.by.isNotEmpty)
                          [
                            for (final e in l.by.entries)
                              '${who(e.key)} ${formatPlanningMoney(e.value, l.currency)}',
                          ].join(' · '),
                      ].join('\n'),
                      subTitleMaxLines: 2,
                      titleMaxLines: 2,
                      icon: Icons.receipt_outlined,
                      iconColor: scheme.primary,
                      iconSize: 20,
                      showAvatar: false,
                      showDivider: false,
                      trailing: Text(
                        formatPlanningMoney(l.minor, l.currency),
                        style: amountStyle,
                      ),
                    ),
                    if (n < spend.lines.length - 1)
                      const AppDivider(padding: EdgeInsets.zero),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
