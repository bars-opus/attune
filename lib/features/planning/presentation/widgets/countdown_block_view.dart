import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_date_range_picker.dart';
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
import 'countdown_panel.dart';
import 'planning_block_picker.dart';

/// "12 days", "Tomorrow", "Today" — counted on this device's calendar.
String planningCountdownLabel(AppLocalizations l, DateTime target, DateTime today) {
  // Calendar days, so a clock change never loses one (final review I3).
  final days = planningDayDiff(target, today);
  return switch (days) {
    0 => l.planning_countdownToday,
    1 => l.planning_countdownTomorrow,
    > 1 => l.planning_countdownDaysAway(days),
    -1 => l.planning_countdownYesterday,
    _ => l.planning_countdownDaysAgo(-days),
  };
}

class CountdownBlockView extends StatefulWidget {
  const CountdownBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.detail,
    this.menu,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;

  /// The block's options, on the heading line (the card has no right
  /// padding, so the body below adds its own).
  final Widget? menu;

  @override
  State<CountdownBlockView> createState() => _CountdownBlockViewState();
}

/// Holds the date being turned on the wheel (owner 2026-12-06): the
/// countdown follows it live behind the sheet; only closing the sheet
/// saves, and the saved block shows again after.
class _CountdownBlockViewState extends State<CountdownBlockView> {
  PlanningBlock? _preview;

  @override
  Widget build(BuildContext context) => _CountdownBody(
    args: widget.args,
    block: _preview ?? widget.block,
    detail: widget.detail,
    menu: widget.menu,
    onPreview: (b) {
      if (mounted) setState(() => _preview = b);
    },
  );
}

class _CountdownBody extends ConsumerWidget {
  const _CountdownBody({
    required this.args,
    required this.block,
    required this.detail,
    required this.onPreview,
    this.menu,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;
  final Widget? menu;

  /// A date to show while it's being picked; null shows the saved one.
  final ValueChanged<PlanningBlock?> onPreview;

  /// One line per day; the bar thins them, and fits what it can.
  static const _everyDay = 1 << 20;

  static const _single = '_single';
  static const _range = '_range';

  /// The date choices (owner 2026-12-06: the countdown and its date are one
  /// item): the plan's Date blocks, a single date, or a start and an end.
  /// A plan date is followed (its own cleared); its own date stops
  /// following any Date block. The rest of the payload (its title) is kept.
  Future<void> _chooseDate(
    BuildContext context,
    WidgetRef ref,
    List<PlanningBlock> dates,
  ) async {
    // Its When (owner 2026-12-07): the date is set here, on that Date block.
    final merged = planningCountdownMergedDate(block, detail);
    if (merged != null) return _setMergedDate(context, ref, merged);
    final following = block.dateStart == null ? block.countdownDateBlockId : null;
    final picked = await pickPlanningLink(
      context,
      title: AppLocalizations.of(context)!.planning_countdownChooseTitle,
      current: following,
      options: [
        for (final d in dates)
          PlanningLinkOption(
            id: d.id,
            title: d.title ?? AppLocalizations.of(context)!.planning_countdownDateFallback,
            subtitle: formatPlanningRange(context, d.dateStart, d.dateEnd),
            icon: Icons.event_rounded,
          ),
        PlanningLinkOption(
          id: _single,
          title: AppLocalizations.of(context)!.planning_countdownSingleDate,
          subtitle: '',
          icon: Icons.today_rounded,
        ),
        PlanningLinkOption(
          id: _range,
          title: AppLocalizations.of(context)!.planning_countdownDateRange,
          subtitle: '',
          icon: Icons.date_range_rounded,
        ),
      ],
    );
    if (picked == null || picked == following || !context.mounted) return;
    final own = {...block.payload}..remove('date_block_id');
    DateTime? start;
    DateTime? end;
    if (picked == _single) {
      start = await pickPlanningDate(
        context,
        initial: block.dateStart ?? block.countdownTarget ?? ref.read(planningTodayProvider),
        // The countdown follows the wheel live.
        onChanged: (d) => onPreview(block.copyWith(
          dates: (start: d, end: null),
          computed: {...block.computed, 'target_date': planningYmd(d), 'date_block_id': null},
        )),
      );
    } else if (picked == _range) {
      final now = DateTime.now();
      final r = await showAppDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 10),
      );
      if (r == null) return;
      start = r.start;
      end = DateUtils.isSameDay(r.start, r.end) ? null : r.end;
    }
    if (!context.mounted) {
      onPreview(null);
      return;
    }
    try {
      await ref.read(planningEntryProvider(args).notifier).setDate(
        block,
        start,
        end,
        payload: start == null ? {...block.payload, 'date_block_id': picked} : own,
      );
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_countdownPartnerChangedCountdown,
        );
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    } finally {
      // The saved block (or, if it failed, the one before) shows again.
      onPreview(null);
    }
  }

  static const _remove = '_remove';

  /// The countdown stands in for [date] (the plan's When): a single date,
  /// a start and an end, or none, saved on that Date block; the countdown
  /// keeps following it.
  Future<void> _setMergedDate(
    BuildContext context,
    WidgetRef ref,
    PlanningBlock date,
  ) async {
    final picked = await pickPlanningLink(
      context,
      title: date.title ?? AppLocalizations.of(context)!.planning_countdownDateFallback,
      current: null,
      options: [
        PlanningLinkOption(
          id: _single,
          title: AppLocalizations.of(context)!.planning_countdownSingleDate,
          subtitle: '',
          icon: Icons.today_rounded,
        ),
        PlanningLinkOption(
          id: _range,
          title: AppLocalizations.of(context)!.planning_countdownDateRange,
          subtitle: '',
          icon: Icons.date_range_rounded,
        ),
        if (date.dateStart != null)
          PlanningLinkOption(
            id: _remove,
            title: AppLocalizations.of(context)!.planning_countdownRemoveDate,
            subtitle: '',
            icon: Icons.event_busy_rounded,
          ),
      ],
    );
    if (picked == null || !context.mounted) return;
    DateTime? start;
    DateTime? end;
    if (picked == _single) {
      start = await pickPlanningDate(
        context,
        initial: date.dateStart ?? ref.read(planningTodayProvider),
        // The countdown follows the wheel live.
        onChanged: (d) => onPreview(block.copyWith(
          computed: {...block.computed, 'target_date': planningYmd(d), 'date_block_id': date.id},
        )),
      );
    } else if (picked == _range) {
      final now = DateTime.now();
      final r = await showAppDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 10),
      );
      if (r == null) return;
      start = r.start;
      end = DateUtils.isSameDay(r.start, r.end) ? null : r.end;
    }
    if (!context.mounted) {
      onPreview(null);
      return;
    }
    try {
      await ref.read(planningEntryProvider(args).notifier).setDate(date, start, end);
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(AppLocalizations.of(context)!.planning_countdownPartnerChangedDate);
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    } finally {
      onPreview(null);
    }
  }

  /// The panel for a countdown with a date (counting, together, past);
  /// null while the date is still being picked. The date itself sits on the
  /// heading line ([_dateLine]); the panel says it only when it says
  /// something else ("Day 3 of 5").
  Widget? _panel(BuildContext context, AppLocalizations loc, WidgetRef ref, VoidCallback onTap) {
    final today = ref.watch(planningTodayProvider);
    final state = planningCountdownState(block, detail, today);
    final title = block.title ?? loc.planning_countdownDefaultTitle;
    PlanningCountdownPanel build(String chip, String line, int lit, int total, String days, {bool show = false}) =>
        PlanningCountdownPanel(
          title: title,
          chip: chip,
          line: show ? line : null,
          onTap: onTap,
          lit: lit,
          total: total,
          semanticsLabel: loc.planning_countdownSemantics(title, chip, line, days),
        );
    switch (state) {
      case PlanningCountdownCounting(:final days, :final target):
        final l = planningCountdownLines(addedAt: block.createdAt, target: target, today: today, maxLines: _everyDay);
        final chip = switch (days) {
          0 => loc.planning_countdownToday,
          1 => loc.planning_countdownTomorrow,
          _ => loc.planning_countdownDaysToGo(days),
        };
        return build(chip, MyDateFormat.toDate(target), l.lit, l.total,
            loc.planning_countdownDaysGone(l.gone, l.totalDays));
      case PlanningCountdownTogether(:final dayNumber, :final totalDays):
        return build(loc.planning_countdownTogetherNow, loc.planning_countdownDayOf(dayNumber, totalDays), dayNumber, totalDays,
            loc.planning_countdownDaysTogether(dayNumber, totalDays), show: true);
      case PlanningCountdownPast(:final daysAgo, :final target):
        // Counted from the last day, so a visit shows its whole range.
        final end = detail.blocks.where((b) => b.id == block.countdownDateBlockId).firstOrNull?.dateEnd;
        final l = planningCountdownLines(addedAt: block.createdAt, target: target, today: today, maxLines: _everyDay);
        return build(
          loc.planning_countdownDaysAgo(daysAgo),
          end == null || DateUtils.isSameDay(end, target) ? MyDateFormat.toDate(target) : formatPlanningRange(context, target, end),
          l.total,
          l.total,
          loc.planning_countdownAllDaysGone,
        );
      // No date yet: the panel, empty, with Pick a date (owner 2026-12-06).
      case PlanningCountdownNoDate():
        return PlanningCountdownPanel(
          title: title,
          chip: loc.planning_countdownNoDateYet,
          lit: 0,
          total: 0,
          onTap: onTap,
          action: loc.planning_countdownPickDate,
          semanticsLabel: loc.planning_countdownNoDateSemantics(title),
        );
      default:
        return null;
    }
  }

  /// The heading line: the date it counts to (a range for a trip), from
  /// its Date block, else the computed target.
  String? _dateLine(BuildContext context, PlanningBlock? counted) {
    final start = counted?.dateStart ?? block.countdownTarget;
    if (start == null) return null;
    final end = counted?.dateEnd;
    return end == null || DateUtils.isSameDay(end, start)
        ? MyDateFormat.toDate(start)
        : formatPlanningRange(context, start, end);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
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
    final r7 = ref.watch(planningWorkspaceR7OnProvider);
    // Once there is a date, the panel (owner 2026-12-06): it carries the
    // title itself.
    void choose() => _chooseDate(context, ref, dates);
    final panel = r7 ? _panel(context, loc, ref, choose) : null;
    // What it counts to; with more than one date, tap to choose another.
    InfoRowWidget linkRow(String text) => InfoRowWidget(
      // No icon (owner 2026-12-06): the words line up with the panel's
      // tile below.
      leadingWidget: const SizedBox.shrink(),
      avatarRadius: 0,
      iconSize: 0,
      showAvatar: false,
      title: text,
      subtitle: '',
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      showDivider: false,
      showTrailingArrow: true,
      onTap: choose,
    );
    // Its own When (hidden as a block) needs no "Counts to" (owner 2026-12-07).
    final countsTo = counted == null || (r7 && planningCountdownMergedDate(block, detail) != null)
        ? null
        : linkRow(loc.planning_countdownCountsTo(counted.title ?? loc.planning_countdownDateFallback));
    final dateLine = _dateLine(context, counted);
    final dateRow = dateLine == null ? null : linkRow(dateLine);
    // Owner 2026-12-06: the date on the menu's line, left; the panel under
    // both, the card's full width.
    if (panel != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: Spacing.smMd),
                  child: dateRow ?? const SizedBox.shrink(),
                ),
              ),
              if (menu != null) menu!,
            ],
          ),
          const Gap(Spacing.sm),
          panel,
        ],
      );
    }
    // The card is tight for the panel; the plain states keep their room.
    return Padding(
      padding: const EdgeInsets.only(left: Spacing.md),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                block.title ?? loc.planning_countdownDefaultTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (menu != null) menu!,
          ],
        ),
        const Gap(Spacing.md),
        Padding(
          padding: const EdgeInsets.only(right: Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        if (r7)
          _R7State(args: args, block: block, detail: detail)
        else if (target == null) ...[
          Text(
            loc.planning_countdownPickDate,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.outline,
            ),
          ),
          Text(
            waitingOnPoll
                ? loc.planning_countdownAddDateHintPoll
                : loc.planning_countdownAddDateHint,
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
                loc.planning_countdownToday,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              );
            }
            return AppDaysCount(
              count: days.abs(),
              top: loc.planning_countdownDayUnit(days.abs()),
              bottom: days > 0 ? loc.planning_countdownToGoCaption : loc.planning_countdownAgoCaption,
              roll: true,
            );
          }(),
          const Gap(Spacing.xs),
          Text(
            DateFormat.yMMMMEEEEd().format(target),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
              if (countsTo != null) ...[const Gap(Spacing.sm), countsTo],
            ],
          ),
        ),
      ],
      ),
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
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = planningCountdownState(
      block,
      detail,
      ref.watch(planningTodayProvider),
    );
    // A headline and a quiet line, read as one label.
    Widget said(String headline, String line, {Color? colour}) => Semantics(
      label: loc.planning_countdownSaid(headline, line),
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
        loc.planning_countdownPickDate,
        loc.planning_countdownAddDateHint,
      ),
      PlanningCountdownPickDates(:final poll, :final stage, :final ready) => () {
        final pollTitle = poll.title ?? loc.planning_countdownThePoll;
        if (stage == PlanningPollStage.ready && ready != null) {
          final couple = coupleLabel(
            ref.watch(coupleNameProvider(args.relationshipId)).valueOrNull,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              said(
                loc.planning_countdownReadyWorks(formatPlanningRange(context, ready.dateStart, ready.dateEnd), couple),
                loc.planning_countdownLockStarts,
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
              loc.planning_countdownPickYourDates,
              stage == PlanningPollStage.empty
                  ? loc.planning_countdownSuggestDates(pollTitle)
                  : loc.planning_countdownMarkDates(pollTitle),
            ),
            TextButton(
              key: const ValueKey('planning-countdown-go-to'),
              onPressed: () => _goToBlock(context, poll.id),
              child: Text(loc.planning_countdownGoTo(pollTitle)),
            ),
          ],
        );
      }(),
      PlanningCountdownCounting(:final days, :final target) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (days == 0)
            Text(
              loc.planning_countdownToday,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            )
          else
            AppDaysCount(
              count: days,
              top: loc.planning_countdownDayUnit(days),
              bottom: loc.planning_countdownToGoCaption,
              roll: true,
            ),
          date(MyDateFormat.toDate(target)),
        ],
      ),
      // Calm: no petals, just where the visit is.
      PlanningCountdownTogether(:final dayNumber, :final totalDays) => Semantics(
        label: loc.planning_countdownTogetherSemantics(dayNumber, totalDays),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.planning_countdownTogetherNow,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.primary,
                height: 1.1,
              ),
            ),
            date(loc.planning_countdownDayOf(dayNumber, totalDays)),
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
              top: loc.planning_countdownDayUnit(daysAgo),
              bottom: loc.planning_countdownAgoCaption,
              roll: true,
            ),
            date(
              end == null || DateUtils.isSameDay(end, target)
                  ? MyDateFormat.toDate(target)
                  : formatPlanningRange(context, target, end),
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
    label: AppLocalizations.of(context)!.planning_countdownLockIt,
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
