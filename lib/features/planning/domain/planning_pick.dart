/// Round 6 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
/// the pick list's two sections. Pure. Hearts are private: only my own
/// heart and whether we both hearted a row ever reach the app.
library;

import 'package:attune/core/utils/date_formatter.dart';

import '../data/planning_models.dart';
import 'planning_table_counts.dart' show planningFoldText;
import 'package:attune/i10n/generated/app_localizations.dart';

/// The rows we both hearted (newest match first) and every other row in
/// list order. [mineOnly] keeps only rows I hearted; [query] matches the
/// label or the note, case and accents ignored.
({List<PlanningItem> matches, List<PlanningItem> rest}) planningPickGroups(
  List<PlanningItem> items, {
  bool mineOnly = false,
  String query = '',
}) {
  final q = planningFoldText(query.trim());
  final shown = [
    for (final i in items)
      if ((!mineOnly || i.likedByMe) &&
          (q.isEmpty ||
              planningFoldText(i.text).contains(q) ||
              planningFoldText(i.details.notes ?? '').contains(q)))
        i,
  ];
  final matches = [
    for (final i in shown)
      if (i.matched) i,
  ];
  final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  matches.sort(
    (a, b) => (b.matchedAt ?? epoch).compareTo(a.matchedAt ?? epoch),
  );
  return (
    matches: matches,
    rest: [
      for (final i in shown)
        if (!i.matched) i,
    ],
  );
}

/// The heading over the rows we both chose.
String planningPickMatchLabel(AppLocalizations l, PlanningPickKind k) => switch (k) {
  PlanningPickKind.names => l.planning_pickBothLove,
  PlanningPickKind.ideas => l.planning_pickBothLiked,
};

/// Date nights v2: when an idea was last done, by month ("Last time:
/// November 2026"). Never a count (Round 7: no scorecards).
String planningLastTimeLabel(AppLocalizations l, DateTime d) =>
    l.planning_pickLastTime(MyDateFormat.toMonthYear(d));
