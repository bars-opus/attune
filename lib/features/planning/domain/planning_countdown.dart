/// Round 7 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
/// what a countdown shows. Before a poll locks it helps pick the dates;
/// once there is a date it counts, shows the days of a visit, then how
/// long ago. Pure. It reads only whether every member chose an option,
/// never a count of anyone's votes.
library;

import 'package:flutter/material.dart' show DateUtils;

import '../data/planning_models.dart';
import 'planning_days.dart';

enum PlanningPollStage { empty, voting, ready }

sealed class PlanningCountdownState {
  const PlanningCountdownState();
}

/// No date and no poll: "Pick a date".
class PlanningCountdownNoDate extends PlanningCountdownState {
  const PlanningCountdownNoDate();
}

/// A poll is still open. [ready]: the first option every member chose.
class PlanningCountdownPickDates extends PlanningCountdownState {
  const PlanningCountdownPickDates({
    required this.poll,
    required this.stage,
    this.ready,
  });
  final PlanningBlock poll;
  final PlanningPollStage stage;
  final PlanningItem? ready;
}

/// [days] to go (0: today).
class PlanningCountdownCounting extends PlanningCountdownState {
  const PlanningCountdownCounting({required this.days, required this.target});
  final int days;
  final DateTime target;
}

/// Inside the dates: day [dayNumber] of [totalDays].
class PlanningCountdownTogether extends PlanningCountdownState {
  const PlanningCountdownTogether({
    required this.dayNumber,
    required this.totalDays,
  });
  final int dayNumber;
  final int totalDays;
}

/// The dates have passed.
class PlanningCountdownPast extends PlanningCountdownState {
  const PlanningCountdownPast({required this.daysAgo, required this.target});
  final int daysAgo;
  final DateTime target;
}

PlanningCountdownState planningCountdownState(
  PlanningBlock countdown,
  PlanningEntryDetail d,
  DateTime today,
) {
  final target = countdown.countdownTarget;
  final now = DateUtils.dateOnly(today);
  if (target == null) {
    final poll =
        d.blocks.where((b) => b.type == PlanningBlockType.datePoll).firstOrNull;
    if (poll == null) return const PlanningCountdownNoDate();
    if (poll.items.isEmpty) {
      return PlanningCountdownPickDates(
        poll: poll,
        stage: PlanningPollStage.empty,
      );
    }
    final members = [for (final m in d.members) m.id];
    final ready =
        members.isEmpty
            ? null
            : poll.items
                .where((o) => members.every(o.votes.contains))
                .firstOrNull;
    return PlanningCountdownPickDates(
      poll: poll,
      stage: ready == null ? PlanningPollStage.voting : PlanningPollStage.ready,
      ready: ready,
    );
  }
  final start = DateUtils.dateOnly(target);
  final linked =
      d.blocks.where((b) => b.id == countdown.countdownDateBlockId).firstOrNull;
  // A linked Date block's end; else the countdown's own (owner 2026-12-06).
  final endDate = linked != null ? linked.dateEnd : countdown.dateEnd;
  final rawEnd = endDate == null ? start : DateUtils.dateOnly(endDate);
  final end = rawEnd.isBefore(start) ? start : rawEnd;
  if (now.isBefore(start)) {
    return PlanningCountdownCounting(
      days: planningDayDiff(start, now),
      target: start,
    );
  }
  if (end.isAfter(start) && !now.isAfter(end)) {
    return PlanningCountdownTogether(
      dayNumber: planningDayDiff(now, start) + 1,
      totalDays: planningDayDiff(end, start) + 1,
    );
  }
  // The day itself (a calendar day, whatever the date's time zone).
  if (DateUtils.isSameDay(now, start)) {
    return PlanningCountdownCounting(days: 0, target: start);
  }
  return PlanningCountdownPast(
    daysAgo: planningDayDiff(now, end),
    target: start,
  );
}

/// The countdown's lines (owner 2026-12-06): [gone] days since it was
/// added, [left] days to the date, of [totalDays]. Drawn as [total] lines,
/// [lit] of them lit: one line a day up to [maxLines], then shared out
/// across [maxLines]. While a day is left one line stays dark; once a day
/// has gone one is lit.
class PlanningCountdownLines {
  const PlanningCountdownLines({
    required this.gone,
    required this.left,
    required this.totalDays,
    required this.total,
    required this.lit,
  });
  final int gone;
  final int left;
  final int totalDays;
  final int total;
  final int lit;
}

/// [addedAt]: when the countdown was added; null (just made here) or later
/// than [today] counts from [today].
PlanningCountdownLines planningCountdownLines({
  required DateTime? addedAt,
  required DateTime target,
  required DateTime today,
  int maxLines = 20,
}) {
  final now = DateUtils.dateOnly(today);
  final end = DateUtils.dateOnly(target);
  var start = addedAt == null ? now : DateUtils.dateOnly(addedAt.toLocal());
  if (start.isAfter(now)) start = now;
  final totalDays = planningDayDiff(end, start);
  if (totalDays <= 0 || !now.isBefore(end)) {
    final lines = totalDays <= 0 ? 1 : (totalDays < maxLines ? totalDays : maxLines);
    return PlanningCountdownLines(
      gone: totalDays < 0 ? 0 : totalDays,
      left: 0,
      totalDays: totalDays < 0 ? 0 : totalDays,
      total: lines,
      lit: lines,
    );
  }
  final gone = planningDayDiff(now, start).clamp(0, totalDays);
  final left = totalDays - gone;
  final total = totalDays < maxLines ? totalDays : maxLines;
  var lit = (gone * total / totalDays).round();
  if (gone > 0 && lit == 0) lit = 1;
  if (left > 0 && lit >= total) lit = total - 1;
  return PlanningCountdownLines(
    gone: gone,
    left: left,
    totalDays: totalDays,
    total: total,
    lit: lit,
  );
}

/// The Date block a countdown stands in for (owner 2026-12-07: a template's
/// countdown and its When are one thing, not shown twice). A countdown with
/// no date of its own follows the plan's one Date block (a template's When),
/// or will once it has a date. Null when the countdown has its own date or
/// the plan has more than one Date.
PlanningBlock? planningCountdownMergedDate(
  PlanningBlock countdown,
  PlanningEntryDetail d,
) {
  if (countdown.type != PlanningBlockType.countdown ||
      countdown.dateStart != null) {
    return null;
  }
  final dates = [
    for (final b in d.blocks)
      if (b.type == PlanningBlockType.date) b,
  ];
  // With more than one date the countdown chooses which (Count to), so
  // each Date stays a block of its own.
  if (dates.length != 1) return null;
  final only = dates.single;
  // The server follows it once it has a date; before, it will.
  return only.dateStart == null || only.id == countdown.countdownDateBlockId
      ? only
      : null;
}

/// The Date blocks the plan's countdowns stand in for: shown and edited in
/// the countdown, so hidden as blocks of their own.
Set<String> planningCountdownMergedDateIds(PlanningEntryDetail d) => {
  for (final b in d.blocks)
    if (planningCountdownMergedDate(b, d) case final date?) date.id,
};
