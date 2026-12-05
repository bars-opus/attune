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
  final rawEnd =
      linked?.dateEnd == null ? start : DateUtils.dateOnly(linked!.dateEnd!);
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
  if (now == start) return PlanningCountdownCounting(days: 0, target: start);
  return PlanningCountdownPast(
    daysAgo: planningDayDiff(now, end),
    target: start,
  );
}
