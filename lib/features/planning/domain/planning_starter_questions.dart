// One question when a plan starts from a template (owner 2026-12-06,
// docs/superpowers/specs/2026-12-06-plan-starter-questions-design.md).
//
// The question each template asks after Save in the New plan sheet, and the
// exact answer create_planning_entry takes (p_answers). The server fills the
// new plan from it in the same call.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

enum StarterPrompt {
  goal,
  dates,
  event,
  dateNight,
  baby,
  diet,
  groceries,
  wishlist,
  homeBills,
}

sealed class PlanningStarterQuestion {
  const PlanningStarterQuestion(this.promptKind);
  final StarterPrompt promptKind;

  /// The question, in [l]'s language.
  String prompt(AppLocalizations l) => switch (promptKind) {
    StarterPrompt.goal => l.planning_starter_goalPrompt,
    StarterPrompt.dates => l.planning_starter_datesPrompt,
    StarterPrompt.event => l.planning_starter_eventPrompt,
    StarterPrompt.dateNight => l.planning_starter_dateNightPrompt,
    StarterPrompt.baby => l.planning_starter_babyPrompt,
    StarterPrompt.diet => l.planning_starter_dietPrompt,
    StarterPrompt.groceries => l.planning_starter_groceriesPrompt,
    StarterPrompt.wishlist => l.planning_starter_wishlistPrompt,
    StarterPrompt.homeBills => l.planning_starter_homeBillsPrompt,
  };
}

/// Goals: the kind, then one detail (an amount, a number, times a week).
final class GoalQuestion extends PlanningStarterQuestion {
  const GoalQuestion() : super(StarterPrompt.goal);
}

/// Trips, Next visit: "I know them" (a range) or "Not yet".
final class DatesQuestion extends PlanningStarterQuestion {
  const DatesQuestion() : super(StarterPrompt.dates);
}

/// Baby, Date nights: one date.
final class DateQuestion extends PlanningStarterQuestion {
  const DateQuestion(super.promptKind);

  /// The row's name before a date is picked ("The date", "Due date").
  String label(AppLocalizations l) => switch (promptKind) {
    StarterPrompt.baby => l.planning_starter_babyLabel,
    _ => l.planning_starter_dateNightLabel,
  };
}

/// Events (owner 2026-12-08): the kind of day, then its date if known.
final class EventQuestion extends PlanningStarterQuestion {
  const EventQuestion() : super(StarterPrompt.event);
}

/// Diet: 1 to 7.
final class TimesAWeekQuestion extends PlanningStarterQuestion {
  const TimesAWeekQuestion() : super(StarterPrompt.diet);
}

/// Groceries, Wishlist, Home & bills: an amount in the plan's currency.
final class BudgetQuestion extends PlanningStarterQuestion {
  const BudgetQuestion(super.promptKind);
}

/// The question for a category's template key (seed or gallery key), or
/// null when it asks none.
PlanningStarterQuestion? planningStarterQuestion(
  String? templateKey,
) => switch (templateKey) {
  'goals' => const GoalQuestion(),
  'trips' || 'next_visit' => const DatesQuestion(),
  'events' => const EventQuestion(),
  // Date nights v2 (plan 2026-12-07-date-nights-v2): fills When.
  'date_nights' => const DateQuestion(StarterPrompt.dateNight),
  'baby' => const DateQuestion(StarterPrompt.baby),
  'diet' => const TimesAWeekQuestion(),
  'groceries' => const BudgetQuestion(StarterPrompt.groceries),
  'wishlist' => const BudgetQuestion(StarterPrompt.wishlist),
  'home_bills' => const BudgetQuestion(StarterPrompt.homeBills),
  _ => null,
};

/// [kind] is the app's goal kind id (money, count, checklist, habit); the
/// server calls a checklist goal "steps". [current]: how far along they
/// already are (money, count). [date]: the target date (never a habit's).
Map<String, dynamic> planningGoalAnswer(
  String kind,
  int? target, {
  int? current,
  DateTime? date,
}) => {
  'kind': kind == 'checklist' ? 'steps' : kind,
  'target': target,
  if (current != null && (kind == 'money' || kind == 'count'))
    'current': current,
  if (date != null && kind != 'habit') 'date': planningYmd(date),
};

/// A single day (or an end on the same day) is a start only.
Map<String, dynamic> planningDatesAnswer(DateTime start, DateTime? end) => {
  'start': planningYmd(start),
  'end': end == null || !end.isAfter(start) ? null : planningYmd(end),
};

/// A trip (101400): its dates when known, where it goes when known; null
/// with neither, so the plan is made as the template has it.
Map<String, dynamic>? planningTripAnswer({
  DateTime? start,
  DateTime? end,
  PlanningPlace? place,
}) {
  if (start == null && place == null) return null;
  return {
    if (start != null) ...planningDatesAnswer(start, end),
    if (place != null) 'place': place.toJson(),
  };
}

/// Whether a template asks where the plan goes after its dates (Trips;
/// Next visit has no place to fill).
bool planningAsksWhere(String? templateKey) => templateKey == 'trips';

Map<String, dynamic> planningDateAnswer(DateTime date) => {
  'date': planningYmd(date),
};

/// An event: its kind, and its day when known.
Map<String, dynamic> planningEventAnswer(String type, DateTime? date) => {
  'event_type': type,
  'date': date == null ? null : planningYmd(date),
};

Map<String, dynamic> planningTimesAWeekAnswer(int perWeek) => {
  'per_week': perWeek,
};

Map<String, dynamic> planningBudgetAnswer(int minor) => {'budget': minor};

/// A goal's target date until the couple picks one: three months from
/// [today], on the month's last day when it is shorter (as the server's
/// `+ interval '3 months'`).
DateTime planningGoalDefaultDate(DateTime today) {
  final last = DateTime(today.year, today.month + 4, 0).day;
  return DateTime(
    today.year,
    today.month + 3,
    today.day > last ? last : today.day,
  );
}
