/// Date nights v2 (docs/superpowers/plans/2026-12-07-date-nights-v2.md):
/// the in-app "What we loved" nudge. Pure. Never a push (Round 7: no noise,
/// no guilt).
library;

import '../data/planning_models.dart';

/// Where SharedPreferences keeps the dates "Not now" hid, on this phone.
const planningLovedNudgeDismissedKey = 'planning_loved_nudge_dismissed';

/// A date whose last day was 1 to 3 days before [now], with nothing in
/// "What we loved" yet, and not put away (review 5).
bool planningLovedNudge(PlanningDateLogRow r, DateTime now) {
  if ((r.loved ?? '').trim().isNotEmpty || r.status == 'archived') return false;
  // Calendar days, in UTC, so a clock change never shifts the window
  // (review 6).
  DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final days = day(now).difference(day(r.dateEnd ?? r.dateStart)).inDays;
  return days >= 1 && days <= 3;
}
