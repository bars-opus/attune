import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/charts/app_bar_chart.dart';
import 'package:attune/core/widgets/charts/app_line_chart.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/app/theme/app_theme.dart' show ColorSchemeExtension;
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/goal_history.dart';
import '../../domain/goal_pace.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../planning_workspace_flag.dart';
import '../../domain/planning_money.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'goal_checkin_sheet.dart';
import 'planning_block_picker.dart';
import 'planning_progress_bar.dart';
import 'planning_rolling_amount.dart';
import 'package:attune/core/ui/text/large_text.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The pace line in two parts — its lead (bold) and the rest — or null
/// when there's nothing to say (no date, nothing to do, or reached).
(String, String)? _paceLine(AppLocalizations l, PlanningProgress p, String defaultCurrency) {
  // A habit starts fresh every Monday: no finish line, so no pace.
  if (p.isHabit) return null;
  final pace = planningGoalPace(
    done: p.isChecklist ? p.done : p.current,
    total: p.isChecklist ? p.total : (p.target ?? 0),
    startedOn: p.startedOn,
    targetDate: p.targetDate,
    today: DateTime.now(),
  );
  String qty(int n) => p.isChecklist
      ? l.planning_progressStepCount(n)
      : (p.isMoney ? formatPlanningMoney(n, p.currency ?? defaultCurrency) : '$n');
  return switch (pace) {
    null || PaceReached() => null,
    PaceNotStarted() => (
        p.isChecklist ? l.planning_progressPaceFirstStepLead : l.planning_progressPaceFirstAmountLead,
        l.planning_progressPaceFirstRest,
      ),
    PaceOverdue() => (l.planning_progressPaceOverdueLead, l.planning_progressPaceOverdueRest),
    PaceDueToday(:final left) => (l.planning_progressPaceTodayLead, l.planning_progressPaceTodayRest(qty(left))),
    PaceOnTrack(:final by) => (l.planning_progressPaceOnTrackLead, l.planning_progressPaceOnTrackRest(MyDateFormat.toDateShort(by))),
    PaceAhead(:final finish) => (l.planning_progressPaceAheadLead, l.planning_progressPaceAheadRest(MyDateFormat.toDateShort(finish))),
    PaceBehind(:final amount, :final perDay) => (
        l.planning_progressPaceBehindLead,
        perDay ? l.planning_progressPaceBehindDayRest(qty(amount)) : l.planning_progressPaceBehindWeekRest(qty(amount)),
      ),
  };
}

/// Will we make it? A goal's pace line — "On track" over "for Fri, 12 Dec",
/// "A little behind" over "about 2 steps a week…" — gentle, and about the
/// two of you. Shown above the goal's card; nothing when there's nothing to
/// say (no date, nothing to do, or reached).
class PlanningGoalPaceLine extends StatelessWidget {
  const PlanningGoalPaceLine({super.key, required this.block, required this.defaultCurrency});
  final PlanningBlock block;
  final String defaultCurrency;

  @override
  Widget build(BuildContext context) {
    final p = block.progress;
    final line = p == null ? null : _paceLine(AppLocalizations.of(context)!, p, defaultCurrency);
    if (line == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    // The verdict on its own line, then the detail; room before the card.
    return Padding(
      padding: const EdgeInsets.only(left: Spacing.xs, bottom: Spacing.md),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: line.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(text: '\n${line.$2}'),
        ]),
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

// ---- a goal's kind (Round 5) ----

/// The four kinds a goal can be, as the picker shows them.
List<PlanningLinkOption> _goalKinds(AppLocalizations l) => [
  PlanningLinkOption(
      id: 'money',
      title: l.planning_progressKindMoneyTitle,
      subtitle: l.planning_progressKindMoneySubtitle,
      icon: Icons.savings_outlined),
  PlanningLinkOption(
      id: 'count',
      title: l.planning_progressKindCountTitle,
      subtitle: l.planning_progressKindCountSubtitle,
      icon: Icons.exposure_plus_1_rounded),
  PlanningLinkOption(
      id: 'checklist',
      title: l.planning_progressKindChecklistTitle,
      subtitle: l.planning_progressKindChecklistSubtitle,
      icon: Icons.checklist_rounded),
  PlanningLinkOption(
      id: 'habit',
      title: l.planning_progressKindHabitTitle,
      subtitle: l.planning_progressKindHabitSubtitle,
      icon: Icons.repeat_rounded),
];

/// The same four, for the New plan question (planning_starter_question_step).
List<PlanningLinkOption> planningGoalKinds(AppLocalizations l) => _goalKinds(l);

/// A goal's kind id (money, count, checklist, habit).
String planningGoalKindOf(PlanningProgress p) =>
    p.isHabit ? 'habit' : (p.isChecklist ? 'checklist' : (p.isMoney ? 'money' : 'count'));

/// The kinds [block] can change to: anything while nothing is added; once
/// contributions are in, money and counted kinds don't mix (the server's
/// guard refuses it), and steps are always open. In steps mode the
/// contributions keep their kind through the unit (final review I1).
Set<String> planningGoalKindsAllowed(PlanningBlock block) {
  final p = block.progress!;
  if (block.items.isEmpty) return {'money', 'count', 'checklist', 'habit'};
  final money = p.isChecklist ? p.unit == 'money' : p.isMoney;
  return money ? {'money', 'checklist'} : {'count', 'habit', 'checklist'};
}

/// The payload a kind starts from (its mode and unit).
Map<String, dynamic> planningGoalKindPayload(String kind) => switch (kind) {
      'money' => {'mode': 'numeric', 'unit': 'money'},
      'count' => {'mode': 'numeric', 'unit': 'count'},
      'habit' => {'mode': 'habit'},
      _ => {'mode': 'checklist'},
    };

/// "What kind of goal?": the app's picker sheet. Resolves to the kind id, or
/// null when dismissed.
Future<String?> askPlanningGoalKind(BuildContext context, {String? current, Set<String>? allowed}) =>
    pickPlanningLink(
      context,
      title: AppLocalizations.of(context)!.planning_progressKindPickerTitle,
      current: current,
      options: [for (final k in _goalKinds(AppLocalizations.of(context)!)) if (allowed == null || allowed.contains(k.id)) k],
    );

/// A habit's "Times a week" (1 to 7), or null when cancelled.
Future<int?> askPlanningTimesAWeek(BuildContext context) async {
  final fields = await showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => _AmountDialog(
        title: AppLocalizations.of(context)!.planning_progressTimesAWeek,
        label: AppLocalizations.of(context)!.planning_progressTimesAWeek,
        action: AppLocalizations.of(context)!.commonSave,
        currency: null,
        example: 3,
        max: 7),
  );
  return fields?['amount_minor'] as int?;
}

/// "Change kind" from a goal's menu: the picker with its kind marked and only
/// the kinds its contributions allow. A habit needs a weekly number from 1 to
/// 7, so one with none (or more) is asked first; cancelling changes nothing.
Future<void> changePlanningGoalKind(
    BuildContext context, WidgetRef ref, PlanningEntryArgs args, PlanningBlock block) async {
  final p = block.progress;
  if (p == null) return;
  final current = planningGoalKindOf(p);
  final kind = await askPlanningGoalKind(context, current: current, allowed: planningGoalKindsAllowed(block));
  if (kind == null || kind == current || !context.mounted) return;
  int? perWeek;
  if (kind == 'habit' && (p.target == null || p.target! > 7)) {
    perWeek = await askPlanningTimesAWeek(context);
    if (perWeek == null || !context.mounted) return;
  }
  final ctl = ref.read(planningEntryProvider(args).notifier);
  try {
    await ctl.updateBlockPayload(block, {
      // Steps keep the contributions' unit (money stays money underneath);
      // a habit has none.
      ...Map<String, dynamic>.from(block.payload)..removeWhere((k, _) => k == 'unit' && kind == 'habit'),
      ...planningGoalKindPayload(kind),
    });
    if (perWeek != null) {
      final fresh = ref.read(planningEntryProvider(args)).valueOrNull?.blocks.where((b) => b.id == block.id).firstOrNull;
      if (fresh != null) await ctl.setTarget(fresh, perWeek, null);
    }
  } on PlanningStaleVersion {
    if (context.mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressPartnerChangedProgress);
  } on PlanningInvalidInput catch (e) {
    if (!context.mounted) return;
    if (e.field == 'mode') {
      context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressKindCantHold);
    } else {
      showPlanningError(context, e);
    }
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// The couple's progress toward a goal: contributions toward a target
/// (money or a count), or how much of a checklist is done.
class ProgressBlockView extends ConsumerWidget {
  const ProgressBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.defaultCurrency,
    this.members = const [],
    this.meId,
    this.menu,
  });
  final PlanningEntryArgs args;

  /// The block's options menu, at the end of the title row, so the goal
  /// takes the card's full width (owner 2026-12-06).
  final Widget? menu;
  final PlanningBlock block;
  final String defaultCurrency;

  /// The two of you, for who added what (Round 5); never a total per person.
  final List<PlanningMember> members;

  /// Who is reading; null reads the signed-in user.
  final String? meId;

  /// "You", the partner's first name, or "Someone" for a member who left.
  String _who(AppLocalizations l, String? userId, String? me) {
    if (userId != null && userId == me) return l.planning_progressWhoYou;
    final m = members.where((m) => m.id == userId).firstOrNull;
    if (m == null) return l.planning_progressWhoSomeone;
    return planningFirstName(m.displayName) ?? (m.displayName.isEmpty ? l.planning_progressWhoSomeone : m.displayName);
  }

  /// When it was added: a time today, otherwise the date. A habit mark
  /// counts for its day.
  String _when(AppLocalizations l, PlanningItem item, DateTime today) {
    final added = item.createdAt.toLocal();
    final day = item.countsFor ?? added;
    if (planningSameDay(day, today)) {
      return planningSameDay(added, today) ? MyDateFormat.toTime(added) : l.planning_progressToday;
    }
    return MyDateFormat.toDateShort(day);
  }

  String _amount(PlanningProgress p, int v) =>
      p.isMoney ? formatPlanningMoney(v, p.currency ?? defaultCurrency) : '$v';

  Future<void> _add(BuildContext context, WidgetRef ref, PlanningProgress p) async {
    final fields = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AmountDialog(
          title: AppLocalizations.of(context)!.planning_progressAddTitle,
          label: AppLocalizations.of(context)!.planning_progressAmount,
          action: AppLocalizations.of(context)!.planning_progressAdd,
          withNote: true,
          example: 50,
          currency: p.isMoney ? (p.currency ?? defaultCurrency) : null),
    );
    if (fields == null || !context.mounted) return;
    try {
      await ref.read(planningEntryProvider(args).notifier).saveRichItem(block.id, fields: fields);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  /// Money (or a count) taken back out (owner 2026-12-06): saved below
  /// zero, never more than the goal holds.
  Future<void> _takeOut(BuildContext context, WidgetRef ref, PlanningProgress p) async {
    final currency = p.isMoney ? (p.currency ?? defaultCurrency) : null;
    final fields = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AmountDialog(
          title: AppLocalizations.of(context)!.planning_progressDeductTitle,
          label: AppLocalizations.of(context)!.planning_progressAmount,
          action: AppLocalizations.of(context)!.planning_progressDeduct,
          withNote: true,
          example: 20,
          noteHint: AppLocalizations.of(context)!.planning_progressDeductNoteHint,
          helper: AppLocalizations.of(context)!.planning_progressInGoal(_amount(p, p.current)),
          max: p.current, currency: currency),
    );
    if (fields == null || !context.mounted) return;
    try {
      await ref.read(planningEntryProvider(args).notifier).saveRichItem(block.id,
          fields: {...fields, 'amount_minor': -(fields['amount_minor'] as int)});
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _setTarget(BuildContext context, WidgetRef ref, PlanningProgress p) async {
    final currency = p.isMoney ? (p.currency ?? defaultCurrency) : null;
    final change = p.target != null;
    final fields = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AmountDialog(
          // With a target set, it opens filled in (owner 2026-12-06).
          title: change
              ? AppLocalizations.of(context)!.planning_progressChangeTargetTitle
              : AppLocalizations.of(context)!.planning_progressSetTargetTitle,
          label: AppLocalizations.of(context)!.planning_progressTargetLabel,
          action: AppLocalizations.of(context)!.commonSave,
          currency: currency, example: 1000, initial: p.target),
    );
    if (fields == null || !context.mounted) return;
    try {
      await ref.read(planningEntryProvider(args).notifier).setTarget(block, fields['amount_minor'] as int, currency);
    } on PlanningStaleVersion {
      if (context.mounted) {
        context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressPartnerChangedTarget);
      }
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  /// Which checklist it tracks, from the app's sheet. The rest of the
  /// payload (mode, title) is kept.
  Future<void> _pickChecklist(BuildContext context, WidgetRef ref, List<PlanningBlock> lists) async {
    final current = block.progress!.checklistBlockId;
    final picked = await pickPlanningLink(
      context,
      title: AppLocalizations.of(context)!.planning_progressTrackTitle,
      current: current,
      options: [
        for (final l in lists)
          PlanningLinkOption(
            id: l.id,
            title: l.title ?? AppLocalizations.of(context)!.planning_progressChecklistDefault,
            subtitle: l.items.isEmpty
                ? AppLocalizations.of(context)!.planning_progressNoStepsYet
                : AppLocalizations.of(context)!.planning_progressStepCount(l.items.length),
            icon: Icons.checklist_rounded,
          ),
      ],
    );
    if (picked == null || picked == current || !context.mounted) return;
    try {
      await ref.read(planningEntryProvider(args).notifier).updateBlockPayload(block, {
        ...block.payload,
        'checklist_block_id': picked,
      });
    } on PlanningStaleVersion {
      if (context.mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressPartnerChangedProgress);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, PlanningItem item) async {
    final ctl = ref.read(planningEntryProvider(args).notifier);
    final index = block.items.indexOf(item);
    try {
      await ctl.deleteItem(block.id, item.id);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
      return;
    }
    if (!context.mounted) return;
    context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressRemoved,
        actionLabel: AppLocalizations.of(context)!.todos_undo, onAction: () async {
      try {
        await ctl.restoreItem(block.id, item.id, index: index);
      } on PlanningHabitDayTaken catch (e) {
        // The day was counted again while this mark was away (final review M3).
        if (!context.mounted) return;
        context.showInfoSnackbar(_takenMessage(context, e, meId ?? ref.read(planningCurrentUserIdProvider)));
        ref.invalidate(planningEntryProvider(args));
      } catch (e) {
        if (context.mounted) showPlanningError(context, e);
      }
    });
  }

  /// "Kofi already counted that day - 07:40 PM" (a date when not today);
  /// "Already counted for that day" when the server didn't say who.
  String _takenMessage(BuildContext context, PlanningHabitDayTaken e, String? me) {
    final l = AppLocalizations.of(context)!;
    final at = e.at?.toLocal();
    if (e.by == null || at == null) return l.planning_progressCountedAlready;
    final now = DateTime.now();
    final when = planningSameDay(at, now) ? MyDateFormat.toTime(at) : MyDateFormat.toDateShort(at);
    return MyDateFormat.join([l.planning_progressCountedAlreadyBy(_who(l, e.by, me)), when]);
  }

  DateTime _today(WidgetRef ref) {
    final now = ref.read(planningClockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  // ---- a habit (Round 5) ----

  Future<void> _markHabit(BuildContext context, WidgetRef ref, {DateTime? day}) async {
    try {
      await ref.read(planningEntryProvider(args).notifier).markHabit(block.id, day: day);
    } on PlanningHabitDayTaken catch (e) {
      if (!context.mounted) return;
      // Who counted it and when (final review M8).
      context.showInfoSnackbar(_takenMessage(context, e, meId ?? ref.read(planningCurrentUserIdProvider)));
      // Someone else counted it first: show theirs.
      ref.invalidate(planningEntryProvider(args));
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  /// One of the last seven days (today first); days already counted say so
  /// and are not sent.
  Future<void> _anotherDay(BuildContext context, WidgetRef ref, PlanningProgress p, DateTime today) async {
    final days = [for (var i = 0; i < 7; i++) DateTime(today.year, today.month, today.day - i)];
    bool taken(DateTime d) => p.markedDays.any((m) => planningSameDay(m, d));
    final picked = await pickPlanningLink(
      context,
      title: AppLocalizations.of(context)!.planning_progressWhichDay,
      current: null,
      options: [
        for (final (i, d) in days.indexed)
          PlanningLinkOption(
            id: planningYmd(d),
            title: i == 0
                ? AppLocalizations.of(context)!.planning_progressToday
                : (i == 1 ? AppLocalizations.of(context)!.planning_progressYesterday : MyDateFormat.toDateShort(d)),
            subtitle: taken(d) ? AppLocalizations.of(context)!.planning_progressAlreadyCounted : '',
            icon: taken(d) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          ),
      ],
    );
    if (picked == null || !context.mounted) return;
    final day = days.firstWhere((d) => planningYmd(d) == picked);
    if (taken(day)) {
      context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressCountedAlready);
      return;
    }
    await _markHabit(context, ref, day: day);
  }

  Future<void> _timesAWeek(BuildContext context, WidgetRef ref) async {
    final n = await askPlanningTimesAWeek(context);
    if (n == null || !context.mounted) return;
    try {
      await ref.read(planningEntryProvider(args).notifier).setTarget(block, n, null);
    } on PlanningStaleVersion {
      if (context.mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_progressPartnerChangedTarget);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Widget _habitView(BuildContext context, WidgetRef ref, PlanningProgress p) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = ref.watch(planningClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final me = meId ?? ref.watch(planningCurrentUserIdProvider);
    final per = p.perWeek;
    final todayMark = block.items.where((i) => i.countsFor != null && planningSameDay(i.countsFor!, today)).firstOrNull;
    final countedToday = todayMark != null || p.markedDays.any((d) => planningSameDay(d, today));
    final l = AppLocalizations.of(context)!;
    final summary =
        per == null ? l.planning_progressThisWeek(p.current) : l.planning_progressThisWeekOf(p.current, per);
    final weekStart = p.weekStart ?? planningWeekStart(today);
    // This week's marks only: the dots carry the week, the chart the weeks before.
    final thisWeek = [
      for (final i in block.items)
        if (i.countsFor != null && !i.countsFor!.isBefore(weekStart)) i,
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(block.title ?? AppLocalizations.of(context)!.planning_progressDefaultTitle, style: theme.textTheme.titleMedium)),
        if (menu != null) menu!,
      ]),
      const Gap(Spacing.sm),
      Semantics(
        label: summary,
        excludeSemantics: true,
        child: PlanningProgressBar(fraction: p.fraction, segments: per != null && per >= 2 && per <= 7 ? per : null),
      ),
      const Gap(Spacing.xs),
      Row(children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PlanningRollingCount(count: p.current, suffix: per == null
                    ? ' ${l.planning_progressThisWeekSuffix}'
                    : ' ${l.planning_progressThisWeekOfSuffix(per)}'),
          ),
        ),
      ]),
      // A week counted is said quietly: a habit is never finished.
      if (p.weekDone)
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Text(l.planning_progressWeekDone, style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
        ),
      _ProgressChart(block: block, value: (v) => '$v'),
      const Gap(Spacing.md),
      _HabitWeek(days: planningWeekDays(weekStart), marked: p.markedDays, today: today),
      const Gap(Spacing.md),
      AppButton(
        label: countedToday ? l.planning_progressCountedToday : l.planning_progressDidItToday,
        iconData: Icons.check_rounded,
        isDisabled: countedToday,
        onPressed: () => _markHabit(context, ref),
      ),
      if (todayMark != null)
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Text(
            MyDateFormat.join([_who(l, todayMark.createdBy, me), MyDateFormat.toTime(todayMark.createdAt.toLocal())]),
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      Wrap(spacing: Spacing.sm, children: [
        TextButton(onPressed: () => _anotherDay(context, ref, p, today), child: Text(l.planning_progressAnotherDay)),
        TextButton(onPressed: () => _timesAWeek(context, ref), child: Text(l.planning_progressTimesAWeek)),
      ]),
      _contributions(context, ref, p, thisWeek, today, whoWhen: true),
      ..._checkin(context, ref, p, me),
    ]);
  }

  /// Round 5: the weekly "How's it going?" prompt (only to me, only when
  /// mine for this week is missing) and the goal's story.
  List<Widget> _checkin(BuildContext context, WidgetRef ref, PlanningProgress p, String? me) => [
        if (p.checkinOn && p.myCheckinThisWeek == null)
          _CheckinPrompt(args: args, block: block),
        if (p.checkins.isNotEmpty)
          _GoalStory(args: args, block: block, me: me, who: (id) => _who(AppLocalizations.of(context)!, id, me)),
      ];

  /// Each contribution, newest last; swipe right to take one back. One
  /// added opens, one taken back closes up (AnimatedKeyedColumn). Round 5:
  /// a second line says who added it and when (never a total per person).
  Widget _contributions(BuildContext context, WidgetRef ref, PlanningProgress p, List<PlanningItem> items,
      DateTime today, {required bool whoWhen}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AnimatedKeyedColumn(children: [
        for (final item in items)
          Dismissible(
            key: ValueKey('contribution-${item.id}'),
            direction: DismissDirection.startToEnd, // swipe right = delete, as everywhere in Planning
            background: Container(
              alignment: Alignment.centerLeft,
              padding: Spacing.horizontalMd,
              color: scheme.errorContainer,
              child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
            ),
            // The delete takes the row away itself (and puts it back if it fails),
            // so the swipe never leaves a dismissed widget in the tree.
            confirmDismiss: (_) async {
              await _delete(context, ref, item);
              return false;
            },
            child: _contributionRow(context, p, item, today,
                whoWhen: whoWhen, me: meId ?? ref.watch(planningCurrentUserIdProvider)),
          ),
      ]),
      if (whoWhen && block.itemsMore)
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Text(AppLocalizations.of(context)!.planning_progressLatest60,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ),
    ]);
  }

  Widget _contributionRow(BuildContext context, PlanningProgress p, PlanningItem item, DateTime today,
      {required bool whoWhen, required String? me}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context)!;
    final minor = item.amountMinor ?? 0;
    // Below zero: deducted (owner 2026-12-06), with a true minus sign.
    final out = minor < 0;
    final label = Text(
        item.text.isEmpty
            ? (p.isHabit ? l.planning_progressRowCounted : out ? l.planning_progressRowDeducted : l.planning_progressRowAdded)
            : item.text,
        style: TextStyle(color: item.text.isEmpty ? scheme.outline : null));
    final amount = out ? '−${_amount(p, -minor)}' : '+${_amount(p, minor)}';
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(children: [
        Expanded(
          child: whoWhen
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  label,
                  Text(MyDateFormat.join([_who(l, item.createdBy, me), _when(l, item, today)]),
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ])
              : label,
        ),
        // Spec 1 W10a: above the normal size the amount shares the
        // row (it wraps) instead of leaving the label no width.
        if (!p.isHabit)
          Flexible(
            flex: isTextScaledUp(context) ? 1 : 0,
            // Deducted in grey (owner 2026-12-06); the minus says it.
            child: Text(amount,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyLarge?.copyWith(color: out ? scheme.onSurfaceVariant : null)),
          ),
      ]),
    );
    if (!whoWhen) return row;
    return Semantics(
      label: p.isHabit
          ? l.planning_progressSemCounted(_who(l, item.createdBy, me), _when(l, item, today))
          : out
              ? l.planning_progressSemDeducted(_amount(p, -minor), _who(l, item.createdBy, me), _when(l, item, today))
              : l.planning_progressSemAdded(amount, _who(l, item.createdBy, me), _when(l, item, today)),
      excludeSemantics: true,
      child: row,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = block.progress!;
    final r5 = ref.watch(planningWorkspaceR5OnProvider);
    if (r5 && p.isHabit) return _habitView(context, ref, p);
    final lists = [
      for (final b in ref.watch(planningEntryProvider(args)).valueOrNull?.blocks ?? const <PlanningBlock>[])
        if (b.type == PlanningBlockType.checklist) b,
    ];
    final tracked = lists.where((l) => l.id == p.checklistBlockId).firstOrNull;
    final l = AppLocalizations.of(context)!;
    final summary = p.isChecklist
        ? (p.total == 0 ? l.planning_progressAddStepsPrompt : l.planning_progressStepsDone(p.done, p.total))
        : (p.target == null
            ? l.planning_progressSoFar(_amount(p, p.current))
            : l.planning_progressAmountOf(_amount(p, p.current), _amount(p, p.target!)));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(block.title ?? AppLocalizations.of(context)!.planning_progressDefaultTitle, style: theme.textTheme.titleMedium)),
        if (menu != null) menu!,
      ]),
      // No bar at the top (owner 2026-12-06): the line says how far, and
      // carries the percent for screen readers.
      // Room above and below how far (owner 2026-12-06).
      const Gap(Spacing.md),
      Semantics(
        label: l.planning_progressSemSummary(summary, (p.fraction * 100).round()),
        excludeSemantics: true,
        // How far, as 3/7, and the percent at the other end, larger and
        // bold (owner 2026-12-06). No percent without a target.
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(
            child: p.isChecklist
                ? (p.total == 0 ? Text(summary) : PlanningRollingCount(count: p.done, suffix: '/${p.total}'))
                : p.isMoney
                    ? PlanningRollingMoney(
                        minor: p.current,
                        currency: p.currency ?? defaultCurrency,
                        suffix: p.target == null ? ' ${l.planning_progressSoFarSuffix}' : ' / ${_amount(p, p.target!)}',
                      )
                    : PlanningRollingCount(
                        count: p.current,
                        suffix: p.target == null ? ' ${l.planning_progressSoFarSuffix}' : '/${_amount(p, p.target!)}',
                      ),
          ),
          if (p.isChecklist ? p.total > 0 : p.target != null) ...[
            const Gap(Spacing.sm),
            Text(
              '${(p.fraction * 100).round()}%',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary),
            ),
          ],
        ]),
      ),
      const Gap(Spacing.md),
      if (p.isComplete)
        Text(l.planning_progressReached, style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
      if (r5)
        _ProgressChart(
          block: block,
          value: (v) => p.isChecklist ? l.planning_progressStepCount(v) : _amount(p, v),
        ),
      // No "By: Target date" row (owner 2026-12-06): the pace line above
      // the card and the plan's own date already say it.
      // Each contribution, newest last; swipe right to take one back.
      // Room above and below the list (owner 2026-12-06).
      if (!p.isChecklist)
        Padding(
          key: const ValueKey('goal-contributions'),
          padding: const EdgeInsets.only(top: Spacing.lg, bottom: Spacing.md),
          child: _contributions(context, ref, p, block.items, _today(ref), whoWhen: r5),
        ),
      // What it tracks; with more than one checklist, tap to choose another.
      // Which checklist this goal follows and what ticking it does, as an
      // info note (owner 2026-12-06: "Tracks: Packing" wasn't clear).
      if (p.isChecklist && tracked != null) ...[
        const Gap(Spacing.md),
        Builder(builder: (context) {
          final name = tracked.title ?? l.planning_progressChecklistDefault;
          final choose = lists.length > 1;
          final title = l.planning_progressFollowsTitle(name);
          final body = choose ? l.planning_progressFollowsBodyChoose(name) : l.planning_progressFollowsBody(name);
          final onTap = choose ? () => _pickChecklist(context, ref, lists) : null;
          return Semantics(
            container: true,
            button: choose,
            label: l.planning_progressFollowsSem(title, body),
            onTap: onTap,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SemanticContainerWidget(
                title: title,
                content: body,
                icon: Icons.checklist_rounded,
                prefixIcon: choose ? Icons.chevron_right_rounded : null,
                iconColor: scheme.info,
                backgroundColor: scheme.info.withValues(alpha: 0.1),
                borderColor: scheme.info,
                textTheme: theme.textTheme,
              ),
            ),
          );
        }),
      ],
      // Add, Deduct and the target on one line (owner 2026-12-06); at large
      // text they wrap.
      if (!p.isChecklist)
        Builder(builder: (context) {
          final buttons = [
            TextButton.icon(
                key: const ValueKey('goal-add'),
                icon: const Icon(Icons.add_rounded),
                label: Text(l.planning_progressAdd),
                onPressed: () => _add(context, ref, p)),
            // Only with something in it to deduct.
            if (p.current > 0)
              TextButton.icon(
                  key: const ValueKey('goal-deduct'),
                  // Grey, not red: deducting is ordinary, not a mistake
                  // (owner 2026-12-06).
                  style: TextButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
                  icon: const Icon(Icons.remove_rounded),
                  label: Text(l.planning_progressDeduct),
                  onPressed: () => _takeOut(context, ref, p)),
            TextButton(
                key: const ValueKey('goal-target'),
                onPressed: () => _setTarget(context, ref, p),
                child: Text(p.target == null ? l.planning_progressSetTarget : l.planning_progressChangeTarget)),
          ];
          if (isTextScaledUp(context)) return Wrap(spacing: Spacing.sm, children: buttons);
          // Add and Deduct at their size; the target gets the rest, so
          // "Change target" stays on one line (owner 2026-12-06).
          return Row(children: [
            ...buttons.take(buttons.length - 1),
            Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: buttons.last)),
          ]);
        }),
      if (r5) ..._checkin(context, ref, p, meId ?? ref.watch(planningCurrentUserIdProvider)),
    ]);
  }
}

/// Returns {'amount_minor': int, 'label'?: String} or null when cancelled.
class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.label,
    required this.action,
    required this.currency,
    this.withNote = false,
    this.example = 0,
    this.max,
    this.initial,
    this.noteHint,
    this.helper,
  });
  final String title;

  /// Filled in to start (a target being changed).
  final int? initial;
  final String? noteHint;

  /// A line under the amount ("GHS 70.00 in this goal").
  final String? helper;
  final String label;
  final String action;
  final String? currency; // null = a whole-number count

  /// The figure the empty amount field suggests ("50.00", "1,000.00").
  final int example;
  final bool withNote;

  /// The most it takes (a habit's 7 a week); above it Save stays off.
  final int? max;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _amount = TextEditingController(text: _initialText());

  String _initialText() {
    final v = widget.initial;
    if (v == null) return '';
    final c = widget.currency;
    // The figure without its currency (the field shows that): "1,000.00".
    return c == null ? '$v' : formatPlanningMoney(v, c).replaceAll(RegExp(r'[^0-9.,]'), '');
  }
  // A mic in the note (dictation, plan 2026-12-03); none in the amount.
  final _note = DictationTextEditingController(maxCodePoints: 120);

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _parsed {
    final c = widget.currency;
    if (c != null) return parsePlanningMoney(_amount.text, c);
    final n = int.tryParse(_amount.text.trim());
    return n == null || n < 0 || n > planningMaxMinor ? null : n;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final parsed = _parsed;
    final max = widget.max;
    final valid = parsed != null && parsed > 0 && (max == null || parsed <= max);
    return AlertDialog(
      // At large text the fields scroll instead of overflowing.
      scrollable: true,
      title: Text(widget.title),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        AppTextFormField(
          controller: _amount,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: widget.currency != null),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(widget.currency != null ? r'[0-9.,]' : r'[0-9]'))],
          label: widget.label,
          hintText: widget.currency == null
              ? '${widget.example}'
              : planningMoneyHint(widget.currency!, widget.example),
          suffixText: widget.currency,
          helperText: widget.helper,
          onChanged: (_) => setState(() {}),
        ),
        if (widget.withNote)
          AppTextFormField(
            controller: _note,
            dictation: true,
            label: l.planning_progressNoteLabel,
            hintText: widget.noteHint ?? l.planning_progressNoteHintDefault,
            textInputAction: TextInputAction.done,
            inputFormatters: [CodePointLengthFormatter(120)],
          ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(
          onPressed: valid
              ? () {
                  // Any Add (a screen reader's too, with no touch): the words
                  // heard land first.
                  _note.keepDictatedWords(DictationStopReason.submitted);
                  Navigator.pop(context, <String, dynamic>{
                    'amount_minor': _parsed,
                    if (_note.text.trim().isNotEmpty) 'label': _note.text.trim(),
                  });
                }
              : null,
          child: Text(widget.action),
        ),
      ],
    );
  }
}

/// A habit's week: seven dots, Monday first (in reading order), filled for a
/// day counted, outlined for today. No names, no colour for an empty day
/// beyond its outline. A dot fills with a short settle; at once with reduce
/// motion.
class _HabitWeek extends StatelessWidget {
  const _HabitWeek({required this.days, required this.marked, required this.today});
  final List<DateTime> days;
  final List<DateTime> marked;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduce = reduceMotionOf(context);
    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        for (final d in days)
          Builder(builder: (context) {
            final filled = marked.any((m) => planningSameDay(m, d));
            final isToday = planningSameDay(d, today);
            return Semantics(
              label: filled
                  ? AppLocalizations.of(context)!.planning_progressDaySemCounted(DateFormat('EEEE').format(d))
                  : AppLocalizations.of(context)!.planning_progressDaySemNotYet(DateFormat('EEEE').format(d)),
              excludeSemantics: true,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedContainer(
                  key: ValueKey(filled ? 'habit-day-filled' : (isToday ? 'habit-day-today' : 'habit-day-empty')),
                  duration: reduce ? Duration.zero : kSettleDuration,
                  curve: Curves.easeOutCubic,
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? scheme.primary : Colors.transparent,
                    border: Border.all(
                      color: isToday ? scheme.primary : scheme.outlineVariant,
                      width: isToday ? 2 : 1,
                    ),
                  ),
                  child: filled ? Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary) : null,
                ),
                const Gap(Spacing.xs),
                Text(DateFormat('EEEEE').format(d),
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
              ]),
            );
          }),
      ],
    );
  }
}

/// "Progress over time" (Round 5): a stepped line for a number or steps goal,
/// weekly bars for a habit. The couple's numbers only, never a name. While it
/// loads, a skeleton; a failed read or too little to draw shows nothing (the
/// chart is a nicety, not worth an error card).
class _ProgressChart extends ConsumerWidget {
  const _ProgressChart({required this.block, required this.value});
  final PlanningBlock block;

  /// How an amount reads ("GHS 35.00", "3 steps").
  final String Function(int) value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final async = ref.watch(
        planningProgressHistoryProvider((blockId: block.id, stamp: planningProgressStamp(block))));
    final h = async.valueOrNull;
    Widget section(Widget chart) => Padding(
          padding: const EdgeInsets.only(top: Spacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(AppLocalizations.of(context)!.planning_progressOverTime, style: theme.textTheme.titleSmall),
            const Gap(Spacing.sm),
            chart,
          ]),
        );
    if (h == null) {
      return async.isLoading ? section(const SchimmerSkeleton(height: 220)) : const SizedBox.shrink();
    }
    final summary = planningHistorySummary(AppLocalizations.of(context)!, h, value: value, date: MyDateFormat.toDateShort);
    if (h.isHabit) {
      if (h.weeks.isEmpty) return const SizedBox.shrink();
      // Taller than the default (owner 2026-12-06).
      return section(AppBarChart(
        height: 200,
        bars: [for (final w in h.weeks) (label: MyDateFormat.toDayMonth(w.weekStart), value: w.count.toDouble())],
        semanticLabel: summary,
        target: h.perWeek?.toDouble(),
      ));
    }
    final series = planningChartSeries(h, now: DateTime.now());
    if (h.points.length < 2 || series.length < 2) return const SizedBox.shrink();
    final total = h.points.last.total;
    return section(AppLineChart(
      height: 220,
      points: series,
      semanticLabel: summary,
      target: total?.toDouble(),
      yLabel: (v) => value(v.round()),
      xLabel: MyDateFormat.toDateShort,
    ));
  }
}

/// "How's it going?": a small card asking for this week's line. "Not this
/// week" puts it off on this phone until next Monday. It says nothing about
/// whether the partner has written.
class _CheckinPrompt extends ConsumerStatefulWidget {
  const _CheckinPrompt({required this.args, required this.block});
  final PlanningEntryArgs args;
  final PlanningBlock block;

  @override
  ConsumerState<_CheckinPrompt> createState() => _CheckinPromptState();
}

class _CheckinPromptState extends ConsumerState<_CheckinPrompt> {
  /// Weeks put off, by key; read once.
  bool? _putOff;
  String? _readKey;

  String _key(DateTime week) => 'planning_checkin_later_${widget.block.id}_${planningYmd(week)}';

  Future<void> _read(String key) async {
    _readKey = key;
    final prefs = await SharedPreferences.getInstance();
    if (mounted && _readKey == key) setState(() => _putOff = prefs.getBool(key) ?? false);
  }

  Future<void> _later(String key) async {
    setState(() => _putOff = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, true);
  }

  @override
  Widget build(BuildContext context) {
    final week = planningWeekStart(ref.watch(planningTodayProvider));
    final key = _key(week);
    if (_readKey != key) {
      _putOff = null;
      _read(key);
    }
    if (_putOff != false) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      key: const ValueKey('goal-checkin-prompt'),
      padding: const EdgeInsets.only(top: Spacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(Spacing.md),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.xs),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(AppLocalizations.of(context)!.planning_progressCheckinTitle, style: theme.textTheme.titleSmall),
            const Gap(Spacing.xs),
            Text(AppLocalizations.of(context)!.planning_progressCheckinBody,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            Wrap(spacing: Spacing.sm, children: [
              TextButton(
                onPressed: () => showGoalCheckinSheet(context, args: widget.args, block: widget.block),
                child: Text(AppLocalizations.of(context)!.planning_progressAdd),
              ),
              TextButton(onPressed: () => _later(key), child: Text(AppLocalizations.of(context)!.planning_progressCheckinNotThisWeek)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// "How it's been going": the goal's check-ins, newest first — a face, the
/// line, who and the week. No counts, no gaps marked. The newest four, then
/// "Show all" in place. Mine for this week opens to edit.
class _GoalStory extends StatefulWidget {
  const _GoalStory({required this.args, required this.block, required this.me, required this.who});
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final String? me;
  final String Function(String? userId) who;

  @override
  State<_GoalStory> createState() => _GoalStoryState();
}

class _GoalStoryState extends State<_GoalStory> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = widget.block.checkins;
    final shown = _all ? all : all.take(4).toList();
    return Padding(
      key: const ValueKey('goal-story'),
      padding: const EdgeInsets.only(top: Spacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(AppLocalizations.of(context)!.planning_progressStoryTitle, style: theme.textTheme.titleSmall),
        const Gap(Spacing.xs),
        AnimatedKeyedColumn(children: [
          for (final c in shown)
            Builder(
              key: ValueKey('checkin-${c.id}'),
              builder: (context) {
                final editable = c.userId == widget.me && c.id == widget.block.checkinMineThisWeek;
                final row = ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: double.infinity),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${planningFeelingEmoji(c.feeling)}  ${c.line}', style: theme.textTheme.bodyLarge),
                      Text(
                        MyDateFormat.join([widget.who(c.userId), AppLocalizations.of(context)!.planning_progressWeekOf(MyDateFormat.toDateShort(c.weekStart))]),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ]),
                  ),
                );
                if (!editable) return row;
                return InkWell(
                  onTap: () => showGoalCheckinSheet(context, args: widget.args, block: widget.block, mine: c),
                  child: row,
                );
              },
            ),
        ]),
        if (!_all && all.length > 4)
          TextButton(onPressed: () => setState(() => _all = true), child: Text(AppLocalizations.of(context)!.planning_progressShowAll)),
      ]),
    );
  }
}
