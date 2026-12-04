// Items in the To-dos category are to-dos even with no owner and no date
// (personalised starters final fix pass I3): the server flags them with
// `in_todos_category`; Mine treats an unassigned, undated one as mine (like
// an unassigned dated one), Both of us shows all, Overdue is unchanged.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> _inTodos(
  String id, {
  String text = 'Call the plumber',
  String? assignedTo,
  String? due,
}) => {
  ...todoJson(
    id,
    text: text,
    assignedTo: assignedTo,
    due: due,
    entryId: 'e-week',
    entryTitle: 'This week',
  ),
  'in_todos_category': true,
  'category': {
    'id': 'c-todos',
    'name': 'To-dos',
    'icon': 'check',
    'color': 'green',
    'seed_key': 'todos',
  },
};

FakePlanningGateway _gateway(List<Map<String, dynamic>> todos) =>
    FakePlanningGateway({
      'get_planning_home':
          (_) => {
            'categories': [
              fakeCategoryJson(
                id: 'c-todos',
                seedKey: 'todos',
                name: 'To-dos',
                icon: 'check',
              ),
            ],
          },
      'list_planning_recent': (_) => {'entries': [], 'next_cursor': null},
      'list_planning_todos':
          (_) => {
            'members': [
              {'id': 'u-a', 'display_name': 'Ama'},
              {'id': 'u-b', 'display_name': 'Kofi'},
            ],
            'todos': todos,
            'truncated': false,
          },
    });

void main() {
  final today = DateTime(2026, 12, 3, 12);

  group('model', () {
    test('reads in_todos_category; an older server (no field) means false', () {
      expect(PlanningTodo.fromJson(_inTodos('a')).inTodosCategory, isTrue);
      expect(
        PlanningTodo.fromJson(todoJson('b', due: '2026-12-05')).inTodosCategory,
        isFalse,
      );
    });
  });

  group('filters', () {
    final plain = PlanningTodo.fromJson(_inTodos('plain'));
    final theirs = PlanningTodo.fromJson(_inTodos('theirs', assignedTo: 'u-b'));
    final mineDated = PlanningTodo.fromJson(
      todoJson('dated', assignedTo: 'u-a', due: '2026-12-01'),
    );
    // Not in the To-dos category, no owner, no date: the server never sends
    // one, and Mine would not claim it.
    final stray = PlanningTodo.fromJson(todoJson('stray'));
    final all = [plain, theirs, mineDated, stray];

    List<String> ids(PlanningTodoFilter f) => [
      for (final t in planningTodosFor(all, f, me: 'u-a', today: today)) t.id,
    ];

    test(
      'Mine: an unassigned, undated To-dos item is mine; the partner\'s is not',
      () {
        expect(ids(PlanningTodoFilter.mine), ['dated', 'plain']);
      },
    );

    test('Both of us: everything', () {
      expect(ids(PlanningTodoFilter.couple), [
        'dated',
        'plain',
        'theirs',
        'stray',
      ]);
    });

    test('Overdue: unchanged (an undated item is never overdue)', () {
      expect(ids(PlanningTodoFilter.overdue), ['dated']);
    });
  });

  test('the controller keeps the flag through a load', () async {
    final g = _gateway([_inTodos('plain')]);
    final c = ProviderContainer(overrides: planningOverrides(g));
    addTearDown(c.dispose);
    final todos = await c.read(planningTodosProvider('r1').future);
    expect(todos.todos.single.inTodosCategory, isTrue);
  });

  testWidgets(
    'the To-dos card shows an item from the To-dos category with no owner or date',
    (t) async {
      await t.pumpWidget(
        planningTestApp(
          _gateway([_inTodos('plain')]),
          const PlanningHomeScreen(relationshipId: 'r1'),
          coupleName: 'The Mensahs',
          overrides: [isQuietProvider.overrideWithValue(true)],
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(PlanningTodoRow), findsOneWidget);
      expect(find.text('Call the plumber'), findsOneWidget);
      expect(
        find.textContaining('The Mensahs'),
        findsWidgets,
        reason: 'unassigned reads as the couple',
      );
    },
  );
}
