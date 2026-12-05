import 'package:attune/core/utils/date_formatter.dart';

import '../data/planning_models.dart';

/// The To-dos list's views (owner-approved labels: Mine, Both of us,
/// Overdue). Round 4 adds Today and Upcoming, and the couple's view takes
/// the couple's chosen name (flag `planning_workspace_r4`).
enum PlanningTodoFilter { mine, couple, today, upcoming, overdue }

/// The views the To-dos screen shows, in order: Today and Upcoming only
/// with Round 4 on.
List<PlanningTodoFilter> planningTodoFiltersShown({required bool r4}) => [
  PlanningTodoFilter.mine,
  PlanningTodoFilter.couple,
  if (r4) PlanningTodoFilter.today,
  if (r4) PlanningTodoFilter.upcoming,
  PlanningTodoFilter.overdue,
];

/// A calendar date on its own, so device time zones and DST never shift a
/// comparison.
DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Due before the device's [today] (calendar days; due today is not
/// overdue). An undated to-do is never overdue.
bool planningTodoOverdue(PlanningTodo t, DateTime today) {
  final due = t.dueDate;
  return due != null && _day(due).isBefore(_day(today));
}

/// [all] narrowed to [f] and ordered: overdue (oldest first), then dated
/// (soonest first), then undated, each stable in server order.
///
/// mine: assigned to [me], or unassigned and either dated (exactly what
/// reminders send you; owner ruling) or in the To-dos category
/// ([PlanningTodo.inTodosCategory], listed even undated). The server reads
/// an owner outside the couple as unassigned, as the job does. Bills follow
/// the same rules. couple: all. overdue: [planningTodoOverdue], bills
/// included.
List<PlanningTodo> planningTodosFor(
  List<PlanningTodo> all,
  PlanningTodoFilter f, {
  required String me,
  required DateTime today,
}) {
  final kept = [
    for (final t in all)
      if (switch (f) {
        PlanningTodoFilter.mine =>
          t.assignedTo == me ||
              (t.assignedTo == null && (t.dueDate != null || t.inTodosCategory)),
        PlanningTodoFilter.couple => true,
        // Today and Upcoming: the couple's, bills included, by calendar day.
        PlanningTodoFilter.today =>
          t.dueDate != null && _day(t.dueDate!) == _day(today),
        PlanningTodoFilter.upcoming =>
          t.dueDate != null && _day(t.dueDate!).isAfter(_day(today)),
        PlanningTodoFilter.overdue => planningTodoOverdue(t, today),
      })
        t,
  ];
  final indexed = kept.indexed.toList();
  indexed.sort((a, b) {
    final da = a.$2.dueDate, db = b.$2.dueDate;
    if (da == null && db == null) return a.$1.compareTo(b.$1);
    if (da == null) return 1;
    if (db == null) return -1;
    final byDay = _day(da).compareTo(_day(db));
    return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
  });
  return [for (final (_, t) in indexed) t];
}

/// [upcoming] (dated, in date order) in runs of one calendar day, for the
/// Upcoming view's day headers. Undated to-dos are left out.
List<({DateTime day, List<PlanningTodo> todos})> planningTodosByDay(
  List<PlanningTodo> upcoming,
) {
  final out = <({DateTime day, List<PlanningTodo> todos})>[];
  for (final t in upcoming) {
    final due = t.dueDate;
    if (due == null) continue;
    final day = DateTime(due.year, due.month, due.day);
    if (out.isNotEmpty && out.last.day == day) {
      out.last.todos.add(t);
    } else {
      out.add((day: day, todos: [t]));
    }
  }
  return out;
}

/// An Upcoming header: [tomorrow] for the day after [today], else the
/// short date this year and the full date another year (the row's rule).
String planningUpcomingDayLabel(
  DateTime day, {
  required DateTime today,
  required String tomorrow,
}) {
  if (_day(day) == _day(today).add(const Duration(days: 1))) return tomorrow;
  return day.year == today.year
      ? MyDateFormat.toDateShort(day)
      : MyDateFormat.toDate(day);
}

/// Who a to-do is for: [you], the partner's display name, or [coupleName]
/// for an unassigned to-do (never "both of you"). An owner with a blank
/// name, or one no longer in [members], reads as the partner's name when
/// it is known, otherwise [partner]. Both labels come localized from the UI.
/// With [yourTurn] and [partnerTurn] (Round 4, flag on), a take-turns to-do
/// owned by a member reads "Your turn" / "{First}'s turn".
String planningTodoAssignee(
  PlanningTodo t, {
  required String me,
  required List<PlanningMember> members,
  required String coupleName,
  required String you,
  required String partner,
  String? yourTurn,
  String Function(String name)? partnerTurn,
}) {
  final id = t.assignedTo;
  if (id == null) return coupleName;
  final owner = members.where((m) => m.id == id).firstOrNull;
  // Round 4: a take-turns to-do says whose turn it is (never a count).
  if (yourTurn != null &&
      partnerTurn != null &&
      owner != null &&
      (t.item?.details.takeTurns ?? false)) {
    return id == me
        ? yourTurn
        : partnerTurn(planningFirstName(owner.displayName) ?? partner);
  }
  if (id == me) return you;
  final named = owner ?? members.where((m) => m.id != me).firstOrNull;
  final name = named?.displayName.trim() ?? '';
  return name.isEmpty ? partner : name;
}

/// Only digits, spaces and phone punctuation: a phone number, not a name.
final _phoneLike = RegExp(r'^[+\d\s().\-]*\d[+\d\s().\-]*$');

/// The first word of [displayName], or null when it is blank or only a
/// phone number (the account has no name yet).
String? planningFirstName(String? displayName) {
  final name = displayName?.trim() ?? '';
  if (name.isEmpty || _phoneLike.hasMatch(name)) return null;
  return name.split(RegExp(r'\s+')).first;
}

/// The first name of whoever ticked [t] off (a Done row's "Ticked by"),
/// or null when it isn't known: no ticker, one no longer in [members], or
/// a blank or phone-number name. The caller words "you" and the partner
/// fallback.
String? planningTodoTickerFirstName(
  PlanningTodo t,
  List<PlanningMember> members,
) {
  final id = t.checkedBy;
  if (id == null) return null;
  return planningFirstName(
    members.where((m) => m.id == id).firstOrNull?.displayName,
  );
}
