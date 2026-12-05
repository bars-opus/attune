import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:attune/core/widgets/app_days_count.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/planning_countdown.dart';
import '../../domain/planning_days.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'planning_block_picker.dart';

/// "12 days", "Tomorrow", "Today" — counted on this device's calendar.
String planningCountdownLabel(DateTime target, DateTime today) {
  // Calendar days, so a clock change never loses one (final review I3).
  final days = planningDayDiff(target, today);
  return switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    > 1 => '$days days',
    -1 => 'Yesterday',
    _ => '${-days} days ago',
  };
}

class CountdownBlockView extends ConsumerWidget {
  const CountdownBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.detail,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;

  /// Which Date block it counts to, from the app's sheet. The rest of the
  /// payload (its title) is kept.
  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    List<PlanningBlock> dates,
  ) async {
    final picked = await pickPlanningLink(
      context,
      title: 'Count to',
      current: block.countdownDateBlockId,
      options: [
        for (final d in dates)
          PlanningLinkOption(
            id: d.id,
            title: d.title ?? 'Date',
            subtitle: formatPlanningRange(d.dateStart, d.dateEnd),
            icon: Icons.event_rounded,
          ),
      ],
    );
    if (picked == null ||
        picked == block.countdownDateBlockId ||
        !context.mounted)
      return;
    try {
      await ref.read(planningEntryProvider(args).notifier).updateBlockPayload(
        block,
        {...block.payload, 'date_block_id': picked},
      );
    } on PlanningStaleVersion {
      if (context.mounted)
        context.showInfoSnackbar(
          'Your partner just changed the countdown. Showing theirs.',
        );
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final target = block.countdownTarget;
    final dates = [
      for (final b in detail.blocks)
        if (b.type == PlanningBlockType.date && b.dateStart != null) b,
    ];
    final counted =
        dates.where((d) => d.id == block.countdownDateBlockId).firstOrNull;
    final waitingOnPoll = detail.blocks.any(
      (b) => b.type == PlanningBlockType.datePoll,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(block.title ?? 'Countdown', style: theme.textTheme.titleMedium),
        const Gap(Spacing.md),
        if (ref.watch(planningWorkspaceR7OnProvider))
          _R7State(args: args, block: block, detail: detail)
        else if (target == null) ...[
          Text(
            'Pick a date',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.outline,
            ),
          ),
          Text(
            waitingOnPoll
                ? 'Lock a date in the poll and the countdown starts.'
                : 'Add a date to this plan and the countdown starts.',
            style: TextStyle(color: scheme.outline),
          ),
        ] else ...[
          // Like the couple's days-together count: the number big, "days"
          // over "to go" (or "ago"); on the day itself, Today.
          () {
            final days =
                DateUtils.dateOnly(
                  target,
                ).difference(DateUtils.dateOnly(DateTime.now())).inDays;
            if (days == 0) {
              return Text(
                'Today',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              );
            }
            return AppDaysCount(
              count: days.abs(),
              top: days.abs() == 1 ? 'day' : 'days',
              bottom: days > 0 ? 'to go' : 'ago',
              roll: true,
            );
          }(),
          const Gap(Spacing.xs),
          Text(
            DateFormat.yMMMMEEEEd().format(target),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
        // What it counts to; with more than one date, tap to choose another.
        if (counted != null) ...[
          const Gap(Spacing.sm),
          InfoRowWidget(
            icon: Icons.event_rounded,
            showAvatar: false,
            iconSize: 20,
            iconColor: scheme.primary,
            title: 'Counts to: ${counted.title ?? 'Date'}',
            subtitle: '',
            padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
            showDivider: false,
            showTrailingArrow: dates.length > 1,
            disableTrailing: dates.length < 2,
            onTap:
                dates.length > 1 ? () => _pickDate(context, ref, dates) : null,
          ),
        ],
      ],
    );
  }
}


/// Round 7: what the countdown shows, by [planningCountdownState]. Before
/// the poll locks it helps pick the dates; it never shows a vote count.
class _R7State extends ConsumerWidget {
  const _R7State({
    required this.args,
    required this.block,
    required this.detail,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = planningCountdownState(
      block,
      detail,
      ref.watch(planningTodayProvider),
    );
    // A headline and a quiet line, read as one label.
    Widget said(String headline, String line, {Color? colour}) => Semantics(
      label: 'Countdown. $headline. $line',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            headline,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colour ?? scheme.outline,
            ),
          ),
          Text(line, style: TextStyle(color: scheme.outline)),
        ],
      ),
    );
    Widget date(String text) => Padding(
      padding: const EdgeInsets.only(top: Spacing.xs),
      child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
    );

    return switch (state) {
      PlanningCountdownNoDate() => said(
        'Pick a date',
        'Add a date to this plan and the countdown starts.',
      ),
      PlanningCountdownPickDates(:final poll, :final stage, :final ready) => () {
        final pollTitle = poll.title ?? 'the poll';
        if (stage == PlanningPollStage.ready && ready != null) {
          final couple = coupleLabel(
            ref.watch(coupleNameProvider(args.relationshipId)).valueOrNull,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              said(
                '${formatPlanningRange(ready.dateStart, ready.dateEnd)} works for $couple',
                'Lock it in and the countdown starts.',
                colour: scheme.primary,
              ),
              const Gap(Spacing.sm),
              _LockButton(args: args, pollId: poll.id, optionId: ready.id),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            said(
              'Pick your dates',
              stage == PlanningPollStage.empty
                  ? 'Suggest a few dates in $pollTitle and the countdown starts.'
                  : 'Mark the dates that work for you in $pollTitle.',
            ),
            TextButton(
              key: const ValueKey('planning-countdown-go-to'),
              onPressed: () => _goToBlock(context, poll.id),
              child: Text('Go to $pollTitle'),
            ),
          ],
        );
      }(),
      PlanningCountdownCounting(:final days, :final target) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (days == 0)
            Text(
              'Today',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            )
          else
            AppDaysCount(
              count: days,
              top: days == 1 ? 'day' : 'days',
              bottom: 'to go',
              roll: true,
            ),
          date(MyDateFormat.toDate(target)),
        ],
      ),
      // Calm: no petals, just where the visit is.
      PlanningCountdownTogether(:final dayNumber, :final totalDays) => Semantics(
        label: 'Countdown. Together now. Day $dayNumber of $totalDays',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Together now',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.primary,
                height: 1.1,
              ),
            ),
            date('Day $dayNumber of $totalDays'),
          ],
        ),
      ),
      PlanningCountdownPast(:final daysAgo, :final target) => () {
        // Counted from the last day, so a visit shows its whole range.
        final end =
            detail.blocks
                .where((b) => b.id == block.countdownDateBlockId)
                .firstOrNull
                ?.dateEnd;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppDaysCount(
              count: daysAgo,
              top: daysAgo == 1 ? 'day' : 'days',
              bottom: 'ago',
              roll: true,
            ),
            date(
              end == null || DateUtils.isSameDay(end, target)
                  ? MyDateFormat.toDate(target)
                  : formatPlanningRange(target, end),
            ),
          ],
        );
      }(),
    };
  }
}

/// "Lock it in": locks the option both chose, as the poll's own button
/// does; busy while it runs, a light tap on success.
class _LockButton extends ConsumerStatefulWidget {
  const _LockButton({
    required this.args,
    required this.pollId,
    required this.optionId,
  });
  final PlanningEntryArgs args;
  final String pollId;
  final String optionId;

  @override
  ConsumerState<_LockButton> createState() => _LockButtonState();
}

class _LockButtonState extends ConsumerState<_LockButton> {
  bool _busy = false;

  Future<void> _lock() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(planningEntryProvider(widget.args).notifier)
          .lockPoll(widget.pollId, widget.optionId);
      HapticFeedback.lightImpact();
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    key: const ValueKey('planning-countdown-lock'),
    label: 'Lock it in',
    isLoading: _busy,
    onPressed: _busy ? null : _lock,
  );
}

/// Brings the block [blockId] (keyed `block-<id>` by the plan screen) into
/// view. The plan's list is lazy, so a block further down may not be built:
/// each frame either finds it or jumps most of a screen on (the plan's own
/// reveal does the same, planning_doc_scope.dart). Bounded to 24 frames.
void _goToBlock(BuildContext context, String blockId) {
  final scrollable = Scrollable.maybeOf(context);
  if (scrollable == null) return;
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final key = ValueKey('block-$blockId');
  Element? find() {
    Element? hit;
    void visit(Element e) {
      if (hit != null) return;
      if (e.widget.key == key) {
        hit = e;
        return;
      }
      e.visitChildElements(visit);
    }

    if (scrollable.mounted) scrollable.context.visitChildElements(visit);
    return hit;
  }

  var frames = 0;
  void step(Duration _) {
    if (!scrollable.mounted || frames++ >= 24) return;
    final target = find();
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.1,
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    final p = scrollable.position;
    if (p.pixels >= p.maxScrollExtent) return;
    p.jumpTo(math.min(p.pixels + p.viewportDimension * 0.8, p.maxScrollExtent));
    SchedulerBinding.instance.addPostFrameCallback(step);
    SchedulerBinding.instance.scheduleFrame();
  }

  step(Duration.zero);
}
