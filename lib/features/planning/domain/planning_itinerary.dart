/// Round 7 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
/// a table grouped by day — a trip's itinerary. Pure.
library;

import 'package:attune/core/utils/date_formatter.dart';
import 'package:flutter/material.dart' show DateUtils;

import '../data/planning_models.dart';
import 'planning_days.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Trips longer than this show only the days that have rows.
const planningItineraryFillDays = 31;

/// One day of an itinerary. [day] null: the rows with no day yet.
/// [dayNumber]: the day of the trip (1 = its first day), null outside it.
class PlanningItineraryDay {
  const PlanningItineraryDay({
    required this.day,
    required this.dayNumber,
    required this.rows,
  });

  final DateTime? day;
  final int? dayNumber;
  final List<PlanningItem> rows;
}

/// The trip's dates: the Date block a countdown counts to, else the first
/// Date block with a date (in block order). End = start for a single day.
({DateTime start, DateTime end})? planningTripRange(PlanningEntryDetail d) {
  final dated = [
    for (final b in d.blocks)
      if (b.type == PlanningBlockType.date && b.dateStart != null) b,
  ];
  if (dated.isEmpty) return null;
  final linked = {
    for (final b in d.blocks)
      if (b.type == PlanningBlockType.countdown &&
          b.countdownDateBlockId != null)
        b.countdownDateBlockId,
  };
  final block =
      dated.where((b) => linked.contains(b.id)).firstOrNull ?? dated.first;
  final start = DateUtils.dateOnly(block.dateStart!);
  final end = DateUtils.dateOnly(block.dateEnd ?? block.dateStart!);
  return (start: start, end: end.isBefore(start) ? start : end);
}

DateTime? _cellDay(Object? v) {
  if (v is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)) return null;
  final d = DateTime.tryParse(v);
  // DateTime.parse rolls 2027-02-31 into March; that is not a real day.
  if (d == null || d.toIso8601String().substring(0, 10) != v) return null;
  return DateUtils.dateOnly(d);
}

/// Rows grouped by their [dayKey] date, earliest first; rows keep list
/// order within a day. With [trip] (and [fillEmptyDays]) every day of a
/// trip up to [planningItineraryFillDays] long is shown, even with no rows.
/// Rows with no (or no real) date come last.
List<PlanningItineraryDay> planningItineraryGroups(
  List<PlanningItem> rows, {
  required String dayKey,
  ({DateTime start, DateTime end})? trip,
  bool fillEmptyDays = true,
}) {
  final byDay = <DateTime, List<PlanningItem>>{};
  final undated = <PlanningItem>[];
  for (final r in rows) {
    final d = _cellDay(r.cells[dayKey]);
    if (d == null) {
      undated.add(r);
    } else {
      (byDay[d] ??= []).add(r);
    }
  }
  if (trip != null && fillEmptyDays) {
    final span = planningDayDiff(trip.end, trip.start) + 1;
    if (span <= planningItineraryFillDays) {
      for (var i = 0; i < span; i++) {
        byDay.putIfAbsent(
          DateUtils.addDaysToDate(DateUtils.dateOnly(trip.start), i),
          () => [],
        );
      }
    }
  }
  int? number(DateTime d) {
    if (trip == null) return null;
    final s = DateUtils.dateOnly(trip.start);
    final e = DateUtils.dateOnly(trip.end);
    if (d.isBefore(s) || d.isAfter(e)) return null;
    return planningDayDiff(d, s) + 1;
  }

  final days = byDay.keys.toList()..sort();
  return [
    for (final d in days)
      PlanningItineraryDay(day: d, dayNumber: number(d), rows: byDay[d]!),
    if (undated.isNotEmpty)
      PlanningItineraryDay(day: null, dayNumber: null, rows: undated),
  ];
}

/// "Day 1 - Sun, 14 Mar", "Sat, 20 Mar" outside the trip, or "No day yet".
String planningItineraryHeader(AppLocalizations l, PlanningItineraryDay g) {
  if (g.day == null) return l.planning_itineraryNoDay;
  final date = MyDateFormat.toDateShort(g.day!);
  return g.dayNumber == null
      ? date
      : MyDateFormat.join([l.planning_itineraryDayNumber(g.dayNumber!), date]);
}
