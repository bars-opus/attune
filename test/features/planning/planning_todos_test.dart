import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

/// One row exactly as `list_planning_todos` returns it (migration
/// 20261203100100; [kind] from 20261203100500, left out = an older server).
Map<String, dynamic> todoJson(
  String id, {
  String text = 'Book flights',
  String? assignedTo,
  String? due,
  String entryId = 'e1',
  String entryTitle = 'Lisbon',
  int version = 1,
  String? kind,
}) => {
  'id': id,
  if (kind != null) 'kind': kind,
  'text': text,
  'assigned_to': assignedTo,
  'due_date': due,
  'version': version,
  'block_id': 'b-$entryId',
  'entry_id': entryId,
  'entry_title': entryTitle,
  'category': {
    'id': 'c1',
    'name': 'Trips',
    'icon': 'plane',
    'color': 'teal',
    'seed_key': 'trips',
  },
};

PlanningTodo todo(String id, {String? assignedTo, String? due, String? kind}) =>
    PlanningTodo.fromJson(
      todoJson(id, assignedTo: assignedTo, due: due, kind: kind),
    );

void main() {
  final today = DateTime(2026, 12, 3, 23, 59);

  test('fromJson reads every field and the category', () {
    final t = PlanningTodos.fromJson({
      'members': [
        {'id': 'u-a', 'display_name': 'Ama'},
        {'id': 'u-b', 'display_name': null},
      ],
      'todos': [
        todoJson('i1', assignedTo: 'u-a', due: '2026-12-05', version: 3),
        {
          ...todoJson('i2'),
          'category': {
            'id': 'c2',
            'name': 'Home',
            'icon': 'home',
            'color': 'amber',
            'seed_key': null,
          },
        },
      ],
      'truncated': true,
    });
    expect(t.truncated, isTrue);
    expect(t.members.map((m) => m.id), ['u-a', 'u-b']);
    expect(t.members.last.displayName, '');
    final a = t.todos.first;
    expect(a.id, 'i1');
    expect(a.text, 'Book flights');
    expect(a.assignedTo, 'u-a');
    expect((a.dueDate!.year, a.dueDate!.month, a.dueDate!.day), (2026, 12, 5));
    expect(a.version, 3);
    expect(a.blockId, 'b-e1');
    expect(a.entryId, 'e1');
    expect(a.entryTitle, 'Lisbon');
    expect(a.categoryId, 'c1');
    expect(a.categoryName, 'Trips');
    expect(a.categoryIcon, 'plane');
    expect(a.categoryColor, 'teal');
    expect(a.categorySeedKey, 'trips');
    final b = t.todos.last;
    expect(b.assignedTo, isNull);
    expect(b.dueDate, isNull);
    expect(b.categorySeedKey, isNull);
    expect(b.categoryName, 'Home');
  });

  test(
    'the repository calls list_planning_todos with the relationship',
    () async {
      final g = FakePlanningGateway({
        'list_planning_todos':
            (_) => {'members': [], 'todos': [], 'truncated': false},
      });
      final out = await PlanningRepository(g).listTodos('r1');
      expect(g.callsTo('list_planning_todos').single, {
        'p_relationship_id': 'r1',
      });
      expect(out.todos, isEmpty);
      expect(out.truncated, isFalse);
    },
  );

  group('filters', () {
    final mine = todo('mine', assignedTo: 'u-a', due: '2026-12-10');
    final theirs = todo('theirs', assignedTo: 'u-b', due: '2026-12-09');
    final shared = todo('shared', due: '2026-12-08');
    final all = [mine, theirs, shared];

    test("mine: mine and unassigned, not the partner's", () {
      expect(
        planningTodosFor(
          all,
          PlanningTodoFilter.mine,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['shared', 'mine'],
      );
    });

    test('couple: everything', () {
      expect(
        planningTodosFor(
          all,
          PlanningTodoFilter.couple,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['shared', 'theirs', 'mine'],
      );
    });

    test('overdue: before today only; today is not overdue', () {
      final due3 = todo('d3', assignedTo: 'u-a', due: '2026-12-03');
      final due2 = todo('d2', assignedTo: 'u-b', due: '2026-12-02');
      final none = todo('none', assignedTo: 'u-a');
      expect(planningTodoOverdue(due3, today), isFalse);
      expect(planningTodoOverdue(due2, today), isTrue);
      expect(planningTodoOverdue(none, today), isFalse);
      // The start of today is still today.
      expect(planningTodoOverdue(due3, DateTime(2026, 12, 3)), isFalse);
      // A UTC "today" compares by its own calendar date too.
      expect(planningTodoOverdue(due3, DateTime.utc(2026, 12, 4)), isTrue);
      expect(
        planningTodosFor(
          [due3, due2, none],
          PlanningTodoFilter.overdue,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['d2'],
      );
    });

    test('order: overdue oldest first, then soonest, then undated, stable', () {
      final list = [
        todo('undated1', assignedTo: 'u-a'),
        todo('soon2', due: '2026-12-06'),
        todo('late', due: '2026-12-01'),
        todo('soon1', assignedTo: 'u-a', due: '2026-12-04'),
        todo('oldest', due: '2026-11-20'),
        todo('undated2', assignedTo: 'u-b'),
        todo('soon1b', due: '2026-12-04'),
      ];
      expect(
        planningTodosFor(
          list,
          PlanningTodoFilter.couple,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['oldest', 'late', 'soon1', 'soon1b', 'soon2', 'undated1', 'undated2'],
      );
    });

    test('empty in, empty out for every filter', () {
      for (final f in PlanningTodoFilter.values) {
        expect(planningTodosFor(const [], f, me: 'u-a', today: today), isEmpty);
      }
    });
  });

  test(
    "assignee: You, the partner's name, Partner when blank, the couple name when unassigned",
    () {
      const members = [
        PlanningMember(id: 'u-a', displayName: 'Ama'),
        PlanningMember(id: 'u-b', displayName: 'Kofi'),
      ];
      String who(PlanningTodo t, {List<PlanningMember> m = members}) =>
          planningTodoAssignee(
            t,
            me: 'u-a',
            members: m,
            coupleName: 'The Mensahs',
            you: 'You',
            partner: 'Your partner',
          );
      expect(who(todo('a', assignedTo: 'u-a')), 'You');
      expect(who(todo('b', assignedTo: 'u-b')), 'Kofi');
      expect(
        who(
          todo('c', assignedTo: 'u-b'),
          m: const [
            PlanningMember(id: 'u-a', displayName: 'Ama'),
            PlanningMember(id: 'u-b', displayName: ''),
          ],
        ),
        'Your partner',
        reason: 'a blank name falls back to the localized label',
      );
      expect(who(todo('d', due: '2026-12-04')), 'The Mensahs');
      // An owner who is no longer a member reads as the partner, never blank.
      expect(who(todo('e', assignedTo: 'u-gone')), 'Kofi');
      expect(who(todo('f')).toLowerCase(), isNot(contains('both of you')));
    },
  );

  test('without / withTodo round-trip keeps the other rows', () {
    final all = PlanningTodos(
      members: const [],
      todos: [todo('a'), todo('b'), todo('c')],
      truncated: true,
    );
    final less = all.without('b');
    expect(less.todos.map((t) => t.id), ['a', 'c']);
    expect(less.truncated, isTrue);
    final back = less.withTodo(all.todos[1]);
    expect(back.todos.map((t) => t.id).toSet(), {'a', 'b', 'c'});
    // Putting back a row that is already there never duplicates it.
    expect(back.withTodo(all.todos[1]).todos.length, 3);
    expect(all.without('zzz').todos.length, 3);
  });

  test('info line: a short date this year, the full date in another year', () {
    String line(String due) => planningTodoInfoLine(
      todo('x', due: due),
      assignee: 'You',
      today: DateTime(2026, 12, 3),
      overdueLabel: 'Overdue',
    );
    expect(
      line('2026-12-10'),
      MyDateFormat.join([
        MyDateFormat.toDateShort(DateTime(2026, 12, 10)),
        'You',
      ]),
    );
    expect(
      line('2027-01-05'),
      MyDateFormat.join([MyDateFormat.toDate(DateTime(2027, 1, 5)), 'You']),
    );
    expect(
      line('2025-12-01'),
      MyDateFormat.join([
        MyDateFormat.toDate(DateTime(2025, 12, 1)),
        'Overdue',
        'You',
      ]),
    );
  });

  group('bills (final review I-1)', () {
    test(
      "kind 'bill' is a bill; 'todo' or no kind (an older server) is a to-do",
      () {
        expect(todo('b', due: '2026-12-05', kind: 'bill').isBill, isTrue);
        expect(todo('t', due: '2026-12-05', kind: 'todo').isBill, isFalse);
        expect(todo('o', due: '2026-12-05').isBill, isFalse);
        expect(todo('u', due: '2026-12-05', kind: 'later').isBill, isFalse);
      },
    );

    test('Mine holds unassigned bills and mine, never the partner\'s', () {
      final all = [
        todo('bill-both', due: '2026-12-08', kind: 'bill'),
        todo('bill-mine', assignedTo: 'u-a', due: '2026-12-09', kind: 'bill'),
        todo('bill-theirs', assignedTo: 'u-b', due: '2026-12-07', kind: 'bill'),
        todo('task', assignedTo: 'u-a', due: '2026-12-10'),
      ];
      expect(
        planningTodosFor(
          all,
          PlanningTodoFilter.mine,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['bill-both', 'bill-mine', 'task'],
      );
      expect(
        planningTodosFor(
          all,
          PlanningTodoFilter.couple,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['bill-theirs', 'bill-both', 'bill-mine', 'task'],
      );
    });

    test('Overdue holds overdue bills', () {
      final all = [
        todo('late-bill', due: '2026-12-01', kind: 'bill'),
        todo('soon-bill', due: '2026-12-05', kind: 'bill'),
        todo('late-task', assignedTo: 'u-a', due: '2026-11-30'),
      ];
      expect(
        planningTodosFor(
          all,
          PlanningTodoFilter.overdue,
          me: 'u-a',
          today: today,
        ).map((t) => t.id),
        ['late-task', 'late-bill'],
      );
    });

    test('info line: a bill says so after its date', () {
      expect(
        planningTodoInfoLine(
          todo('b', due: '2026-12-10', kind: 'bill'),
          assignee: 'The Mensahs',
          today: DateTime(2026, 12, 3),
          overdueLabel: 'Overdue',
          billLabel: 'Bill',
        ),
        MyDateFormat.join([
          MyDateFormat.toDateShort(DateTime(2026, 12, 10)),
          'Bill',
          'The Mensahs',
        ]),
      );
      expect(
        planningTodoInfoLine(
          todo('b', due: '2026-12-01', kind: 'bill'),
          assignee: 'The Mensahs',
          today: DateTime(2026, 12, 3),
          overdueLabel: 'Overdue',
          billLabel: 'Bill',
        ),
        MyDateFormat.join([
          MyDateFormat.toDateShort(DateTime(2026, 12, 1)),
          'Overdue',
          'Bill',
          'The Mensahs',
        ]),
      );
      // A to-do never carries the label.
      expect(
        planningTodoInfoLine(
          todo('t', due: '2026-12-10'),
          assignee: 'You',
          today: DateTime(2026, 12, 3),
          overdueLabel: 'Overdue',
          billLabel: 'Bill',
        ),
        isNot(contains('Bill')),
      );
    });
  });
}
