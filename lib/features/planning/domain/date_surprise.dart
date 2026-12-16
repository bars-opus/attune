// Surprise us (owner 2026-12-08): a pick from every kind of date, the
// whole library and the couple's own ideas, not only the ones they both
// liked. A match still says so. Pure.
library;

import 'dart:math';

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

import '../data/planning_models.dart';
import 'date_idea_library.dart';

/// One idea Surprise us can land on: one of the couple's own ([item]), a
/// library idea ([library]), or both (a library idea already on their list).
@immutable
class DateSurprisePick {
  const DateSurprisePick({required this.title, this.item, this.library});

  final String title;

  /// On their ideas list; null for a library idea not added yet.
  final PlanningItem? item;

  /// The library idea it is, if any.
  final DateIdea? library;

  /// They both liked it.
  bool get matched => item?.matched ?? false;

  /// What it is: their note, else the library's.
  String? about(AppLocalizations l) {
    final note = item?.details.notes?.trim();
    return note != null && note.isNotEmpty ? note : library?.about(l);
  }

  String get key => dateIdeaNameKey(title);
}

/// Every idea: their own (as on the list), then the library's not on it.
/// Their ideas planned since [since] ([lastPlanned], by item id) are left
/// out, as before (a date not repeated within a month).
List<DateSurprisePick> dateSurprisePool(
  List<PlanningItem> own, {
  required AppLocalizations l,
  List<DateIdea> library = dateIdeaLibrary,
  Map<String, DateTime> lastPlanned = const {},
  DateTime? since,
}) {
  final mine = {for (final i in own) dateIdeaNameKey(i.text)};
  bool recent(PlanningItem i) {
    final at = lastPlanned[i.id];
    return since != null && at != null && !at.isBefore(since);
  }

  return [
    for (final i in own)
      if (i.text.trim().isNotEmpty && !recent(i))
        DateSurprisePick(
          title: i.text,
          item: i,
          library: dateIdeaNamed(i.text),
        ),
    for (final idea in library)
      if (!mine.contains(dateIdeaNameKey(idea.title(l))))
        DateSurprisePick(title: idea.title(l), library: idea),
  ];
}

/// The next pick: one not [shown] yet, at random; once every one has been
/// shown, any but the last. Null for an empty pool.
DateSurprisePick? dateSurpriseNext(
  List<DateSurprisePick> pool, {
  required Set<String> shown,
  String? last,
  Random? random,
}) {
  if (pool.isEmpty) return null;
  final rng = random ?? Random();
  var left = [
    for (final p in pool)
      if (!shown.contains(p.key)) p,
  ];
  if (left.isEmpty) {
    shown.clear();
    left = [
      for (final p in pool)
        if (p.key != last) p,
    ];
    if (left.isEmpty) left = pool;
  }
  final pick = left[rng.nextInt(left.length)];
  shown.add(pick.key);
  return pick;
}
