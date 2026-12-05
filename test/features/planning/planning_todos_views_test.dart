// Round 4 Task 6 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
// the Today and Upcoming views (calendar days on the device's clock).
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_todos_test.dart' show todo;

List<String> _ids(List<PlanningTodo> l) => [for (final t in l) t.id];

void main() {
  final today = DateTime(2026, 12, 5, 23, 59);

  test('today and upcoming split at midnight', () {
    final all = [
      todo('later', due: '2026-12-15'),
      todo('yesterday', due: '2026-12-04'),
      todo('undated', assignedTo: 'u-a'),
      todo('tomorrow', due: '2026-12-06'),
      todo('today', due: '2026-12-05'),
    ];
    List<String> view(PlanningTodoFilter f) =>
        _ids(planningTodosFor(all, f, me: 'u-a', today: today));
    expect(view(PlanningTodoFilter.today), ['today']);
    expect(view(PlanningTodoFilter.upcoming), ['tomorrow', 'later']);
    expect(view(PlanningTodoFilter.overdue), ['yesterday']);
  });

  test('a UTC-midnight due date counts on its calendar day', () {
    final t = PlanningTodo(
      id: 'u',
      text: 'x',
      assignedTo: null,
      dueDate: DateTime.utc(2026, 12, 5),
      version: 1,
      blockId: 'b',
      entryId: 'e',
      entryTitle: 'E',
      categoryId: 'c',
      categoryName: 'C',
      categoryIcon: 'i',
      categoryColor: 'teal',
      categorySeedKey: null,
    );
    expect(
      planningTodosFor(
        [t],
        PlanningTodoFilter.today,
        me: 'u-a',
        today: DateTime(2026, 12, 5, 0, 30),
      ),
      [t],
    );
  });

  test("bills and the partner's to-dos are in Today and Upcoming", () {
    final all = [
      todo('bill', due: '2026-12-05', kind: 'bill'),
      todo('kofi', due: '2026-12-05', assignedTo: 'u-b'),
      todo('billSoon', due: '2026-12-09', kind: 'bill'),
    ];
    expect(
      _ids(planningTodosFor(all, PlanningTodoFilter.today, me: 'u-a', today: today)),
      ['bill', 'kofi'],
    );
    expect(
      _ids(planningTodosFor(all, PlanningTodoFilter.upcoming, me: 'u-a', today: today)),
      ['billSoon'],
    );
  });

  test('planningTodosByDay groups by calendar day, in order', () {
    final up = [
      todo('a', due: '2026-12-06'),
      todo('b', due: '2026-12-06'),
      todo('c', due: '2026-12-08'),
      todo('d', due: '2027-01-02'),
    ];
    final groups = planningTodosByDay(up);
    expect([for (final g in groups) g.day], [
      DateTime(2026, 12, 6),
      DateTime(2026, 12, 8),
      DateTime(2027, 1, 2),
    ]);
    expect([for (final g in groups) _ids(g.todos)], [
      ['a', 'b'],
      ['c'],
      ['d'],
    ]);
  });

  test('day labels: Tomorrow, the short date, the full date next year', () {
    String label(DateTime d) =>
        planningUpcomingDayLabel(d, today: today, tomorrow: 'Tomorrow');
    expect(label(DateTime(2026, 12, 6)), 'Tomorrow');
    expect(label(DateTime(2026, 12, 8)), 'Tue, 8 Dec');
    expect(label(DateTime(2027, 1, 2)), 'Saturday, January 2, 2027');
  });

  test('the views shown with the flag on and off', () {
    expect(planningTodoFiltersShown(r4: true), [
      PlanningTodoFilter.mine,
      PlanningTodoFilter.couple,
      PlanningTodoFilter.today,
      PlanningTodoFilter.upcoming,
      PlanningTodoFilter.overdue,
    ]);
    expect(planningTodoFiltersShown(r4: false), [
      PlanningTodoFilter.mine,
      PlanningTodoFilter.couple,
      PlanningTodoFilter.overdue,
    ]);
  });
}
