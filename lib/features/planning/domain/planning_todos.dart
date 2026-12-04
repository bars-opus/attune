import '../data/planning_models.dart';

/// The To-dos list's three views (owner-approved labels: Mine, Both of us,
/// Overdue).
enum PlanningTodoFilter { mine, couple, overdue }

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

/// Who a to-do is for: [you], the partner's display name, or [coupleName]
/// for an unassigned to-do (never "both of you"). An owner with a blank
/// name, or one no longer in [members], reads as the partner's name when
/// it is known, otherwise [partner]. Both labels come localized from the UI.
String planningTodoAssignee(
  PlanningTodo t, {
  required String me,
  required List<PlanningMember> members,
  required String coupleName,
  required String you,
  required String partner,
}) {
  final id = t.assignedTo;
  if (id == null) return coupleName;
  if (id == me) return you;
  final owner = members.where((m) => m.id == id).firstOrNull;
  final named = owner ?? members.where((m) => m.id != me).firstOrNull;
  final name = named?.displayName.trim() ?? '';
  return name.isEmpty ? partner : name;
}
