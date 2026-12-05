// Round 4 Task 5 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
// a take-turns item says whose turn it is ("Your turn" / "Kofi's turn"),
// never a count.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _members = [
  PlanningMember(id: 'u-a', displayName: 'Ama Mensah'),
  PlanningMember(id: 'u-b', displayName: 'Kofi Boateng'),
];

PlanningTodo _todo(String? who, {bool turns = true}) => PlanningTodo.fromJson({
  ...fakeItemJson(id: 't1', text: 'Bins', assignedTo: who),
  'due_date': '2026-12-08',
  'repeat_rule': {'freq': 'weekly', if (turns) 'turns': true},
  'block_id': 'b1',
  'entry_id': 'e1',
  'entry_title': 'Home',
  'category': {'id': 'c1', 'name': 'Home', 'icon': 'home', 'color': 'teal', 'seed_key': null},
});

String _who(
  PlanningTodo t, {
  List<PlanningMember> members = _members,
  bool labels = true,
}) => planningTodoAssignee(
  t,
  me: 'u-a',
  members: members,
  coupleName: 'The Harolds',
  you: 'You',
  partner: 'Your partner',
  yourTurn: labels ? 'Your turn' : null,
  partnerTurn: labels ? (name) => "$name's turn" : null,
);

Map<String, dynamic> _chore({String? who, bool turns = true}) => {
  ...fakeItemJson(id: 'i1', text: 'Bins', assignedTo: who),
  'due_date': '2026-12-08',
  'repeat_rule': {'freq': 'weekly', if (turns) 'turns': true},
};

Future<FakePlanningGateway> _plan(
  WidgetTester tester, {
  required Map<String, dynamic> item,
  bool r4 = true,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Map<String, RpcHandler> extra = const {},
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry':
        (_) => fakeEntryDetailJson(
          seedKey: 'home',
          categoryName: 'Home',
          blocks: [
            fakeBlockJson(id: 'cl', payload: {'title': 'Chores'}, items: [item]),
          ],
        ),
    ...extra,
  });
  await tester.pumpWidget(
    planningTestApp(
      g,
      Builder(
        builder:
            (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Directionality(
                textDirection: direction,
                child: const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
              ),
            ),
      ),
      workspaceR4: r4,
    ),
  );
  await tester.pumpAndSettle();
  return g;
}

void main() {
  group('planningTodoAssignee with turn labels', () {
    test('mine is "Your turn", the partner\'s is "{First}\'s turn"', () {
      expect(_who(_todo('u-a')), 'Your turn');
      expect(_who(_todo('u-b')), "Kofi's turn");
    });

    test('a blank partner name uses the partner fallback', () {
      expect(
        _who(
          _todo('u-b'),
          members: const [
            PlanningMember(id: 'u-a', displayName: 'Ama'),
            PlanningMember(id: 'u-b', displayName: ''),
          ],
        ),
        "Your partner's turn",
      );
    });

    test('without the labels, or without turns, unchanged', () {
      expect(_who(_todo('u-a'), labels: false), 'You');
      expect(_who(_todo('u-b'), labels: false), 'Kofi Boateng');
      expect(_who(_todo('u-b', turns: false)), 'Kofi Boateng');
      expect(_who(_todo(null, turns: false)), 'The Harolds');
    });

    test("the To-dos row line says whose turn", () {
      final t = _todo('u-a');
      expect(
        planningTodoInfoLine(
          t,
          assignee: _who(t),
          today: DateTime(2026, 12, 5),
          overdueLabel: 'Overdue',
        ),
        'Tue, 8 Dec - Your turn',
      );
    });
  });

  testWidgets("checklist row, R4 on: \"Kofi's turn\" and the swap glyph", (tester) async {
    await _plan(tester, item: _chore(who: 'u-b'));
    expect(find.text("Kofi's turn"), findsOneWidget);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp("Repeats, taking turns, Kofi's turn")), findsOneWidget);
  });

  testWidgets('checklist row, mine: "Your turn"', (tester) async {
    await _plan(tester, item: _chore(who: 'u-a'));
    expect(find.text('Your turn'), findsOneWidget);
  });

  testWidgets('checklist row, R4 off: only the repeat glyph', (tester) async {
    await _plan(tester, item: _chore(who: 'u-b'), r4: false);
    expect(find.text("Kofi's turn"), findsNothing);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
    expect(find.byIcon(Icons.repeat_rounded), findsOneWidget);
  });

  testWidgets('a plain repeat keeps its glyph and no turn line', (tester) async {
    await _plan(tester, item: _chore(who: 'u-b', turns: false));
    expect(find.textContaining('turn'), findsNothing);
    expect(find.byIcon(Icons.repeat_rounded), findsOneWidget);
  });

  testWidgets("after a tick, the rotated item reads \"Kofi's turn\"", (tester) async {
    final g = await _plan(
      tester,
      item: _chore(who: 'u-a'),
      extra: {
        'set_planning_block_item_checked':
            (_) => {..._chore(who: 'u-b'), 'due_date': '2026-12-15', 'version': 2},
      },
    );
    expect(find.text('Your turn'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked'), hasLength(1));
    expect(find.text("Kofi's turn"), findsOneWidget);
  });

  testWidgets('no digit in the turn line', (tester) async {
    await _plan(tester, item: _chore(who: 'u-b'));
    final t = tester.widget<Text>(find.text("Kofi's turn"));
    expect(t.data, isNot(matches(RegExp(r'\d'))));
  });

  testWidgets('RTL and 200%: the meta line wraps without overflow', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _plan(tester, item: _chore(who: 'u-b'), direction: TextDirection.rtl, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text("Kofi's turn"), findsOneWidget);
  });
}
