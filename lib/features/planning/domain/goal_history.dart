// A goal's progress over time (Planning workspace Round 5): the server's
// history read, the week maths for habits, and the chart series. Pure, so
// it is tested without widgets. Nothing here knows who did what: the
// history carries no user (no scorecards).

import 'package:attune/i10n/generated/app_localizations.dart';

/// get_planning_progress_history: points for a number or steps goal, or the
/// last 12 weeks for a habit.
class PlanningProgressHistory {
  const PlanningProgressHistory({
    required this.mode,
    this.points = const [],
    this.weeks = const [],
    this.perWeek,
    this.startedOn,
  });

  final String mode;
  final List<({DateTime at, int value, int? total})> points;
  final List<({DateTime weekStart, int count})> weeks;
  final int? perWeek;
  final DateTime? startedOn;

  bool get isHabit => mode == 'habit';

  factory PlanningProgressHistory.fromJson(Map<String, dynamic> j) => PlanningProgressHistory(
        mode: (j['mode'] as String?) ?? 'numeric',
        points: [
          for (final p in (j['points'] as List? ?? const []))
            (
              at: DateTime.parse((p as Map)['at'] as String),
              value: (p['value'] as num).toInt(),
              total: (p['total'] as num?)?.toInt(),
            ),
        ],
        weeks: [
          for (final w in (j['weeks'] as List? ?? const []))
            (
              weekStart: DateTime.parse((w as Map)['week_start'] as String),
              count: (w['count'] as num).toInt(),
            ),
        ],
        perWeek: (j['per_week'] as num?)?.toInt(),
        startedOn: j['started_on'] == null ? null : DateTime.parse(j['started_on'] as String),
      );
}

/// The Monday of [day]'s week, as a date (no time).
DateTime planningWeekStart(DateTime day) {
  final d = DateTime(day.year, day.month, day.day);
  return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

/// The seven days of the week starting [weekStart], Monday first.
List<DateTime> planningWeekDays(DateTime weekStart) => [
      for (var i = 0; i < 7; i++) DateTime(weekStart.year, weekStart.month, weekStart.day + i),
    ];

/// Same calendar day.
bool planningSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// The line a number or steps goal draws: from 0 on the day it started (when
/// the first point is later), through every snapshot, to [now] at the last
/// value.
List<({DateTime at, double y})> planningChartSeries(PlanningProgressHistory h, {required DateTime now}) {
  if (h.points.isEmpty) return const [];
  final out = <({DateTime at, double y})>[];
  final start = h.startedOn;
  if (start != null && start.isBefore(h.points.first.at) && !planningSameDay(start, h.points.first.at)) {
    out.add((at: start, y: 0));
  }
  for (final p in h.points) {
    out.add((at: p.at, y: p.value.toDouble()));
  }
  if (now.isAfter(h.points.last.at)) out.add((at: now, y: h.points.last.value.toDouble()));
  return out;
}

/// What a screen reader hears for a goal's chart: the couple's numbers
/// only, never a name. [value] formats an amount ("GHS 35.00", "3 steps").
String planningHistorySummary(
  AppLocalizations l,
  PlanningProgressHistory h, {
  required String Function(int) value,
  required String Function(DateTime) date,
  DateTime? now,
}) {
  if (h.isHabit) {
    final last = h.weeks.isEmpty ? 0 : h.weeks.last.count;
    final per = h.perWeek;
    return per == null
        ? l.planning_historyThisWeek(last, h.weeks.length)
        : l.planning_historyThisWeekOf(last, per, h.weeks.length);
  }
  final series = planningChartSeries(h, now: now ?? DateTime.now());
  if (series.isEmpty) return l.planning_historyNoProgress;
  final first = series.first;
  final last = h.points.last;
  final target = last.total;
  final from = value(first.y.round());
  final fromDate = date(first.at);
  final to = value(last.value);
  final toDate = date(last.at);
  return target == null
      ? l.planning_historyFromTo(from, fromDate, to, toDate)
      : l.planning_historyFromToTarget(from, fromDate, to, toDate, value(target));
}
