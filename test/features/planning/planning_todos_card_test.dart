import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todos_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();
String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String _in(int days) => _ymd(DateTime(_now.year, _now.month, _now.day + days));

Map<String, dynamic> _recent() => {
  'id': 'p1',
  'title': 'Weekend',
  'status': 'active',
  'last_activity_at': _now.toUtc().toIso8601String(),
  'pinned': false,
  'date_start': null,
  'date_end': null,
  'checklist_done': 0,
  'checklist_total': 0,
  'category': {'id': 'c1', 'name': 'Trips', 'icon': 'plane', 'color': 'teal'},
};

FakePlanningGateway _gateway(List<Map<String, dynamic>>? todos) {
  final live = todos == null ? null : [...todos];
  return FakePlanningGateway({
    'get_planning_home':
        (_) => {
          'categories': [
            fakeCategoryJson(
              id: 'c1',
              seedKey: 'trips',
              name: 'Trips',
              icon: 'plane',
              color: 'teal',
            ),
          ],
        },
    'list_planning_recent':
        (_) => {
          'entries': [_recent()],
          'next_cursor': null,
        },
    if (live != null)
      'list_planning_todos':
          (_) => {
            'members': [
              {'id': 'u-a', 'display_name': 'Ama'},
              {'id': 'u-b', 'display_name': 'Kofi'},
            ],
            'todos': live,
            'truncated': false,
          },
    'set_planning_block_item_checked': (p) {
      live?.removeWhere((r) => r['id'] == p['p_id']);
      return fakeItemJson(
        id: p['p_id'] as String,
        checkedAt: '2026-12-03T09:00:00Z',
      );
    },
  });
}

List<Map<String, dynamic>> _five() => [
  todoJson('t1', text: 'First', assignedTo: 'u-a', due: _in(1)),
  todoJson('t2', text: 'Second', due: _in(2)),
  todoJson('t3', text: 'Third', assignedTo: 'u-a', due: _in(3)),
  todoJson('t4', text: 'Fourth', assignedTo: 'u-a', due: _in(4)),
  todoJson('t5', text: 'Partner one', assignedTo: 'u-b', due: _in(0)),
];

Widget _home(
  FakePlanningGateway g, {
  FakeHaptics? haptics,
  bool quiet = true,
}) => planningTestApp(
  g,
  const PlanningHomeScreen(relationshipId: 'r1'),
  coupleName: 'The Mensahs',
  overrides: [
    if (haptics != null) hapticsProvider.overrideWithValue(haptics),
    isQuietProvider.overrideWithValue(quiet),
  ],
);

void main() {
  testWidgets('shows up to three of mine under Recent (owner 2026-12-03)', (t) async {
    await t.pumpWidget(_home(_gateway(_five())));
    await t.pumpAndSettle();

    expect(find.text('To-dos'), findsOneWidget);
    expect(find.byType(PlanningTodoRow), findsNWidgets(planningTodosCardShown));
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('Third'), findsOneWidget);
    expect(find.text('Fourth'), findsNothing);
    expect(
      find.text('Partner one'),
      findsNothing,
      reason: "the card shows mine, not the partner's",
    );
    // In one card, under Recent, above the categories.
    final card = find.ancestor(
      of: find.text('First'),
      matching: find.byType(CardInkWell),
    );
    expect(
      find.descendant(of: card.first, matching: find.text('Third')),
      findsOneWidget,
    );
    // Recent and its plans, then To-dos.
    expect(
      t.getTopLeft(find.text('Weekend')).dy,
      lessThan(t.getTopLeft(find.text('To-dos')).dy),
    );
    expect(
      t.getTopLeft(find.text('Recent')).dy,
      lessThan(t.getTopLeft(find.text('First')).dy),
    );
  });

  testWidgets("falls back to the couple's when none are mine", (t) async {
    await t.pumpWidget(
      _home(
        _gateway([
          todoJson('t5', text: 'Partner one', assignedTo: 'u-b', due: _in(1)),
        ]),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('To-dos'), findsOneWidget);
    expect(find.text('Partner one'), findsOneWidget);
  });

  testWidgets('a bill on the card: marked as a bill, no tick box', (t) async {
    await t.pumpWidget(
      _home(
        _gateway([
          todoJson(
            'w1',
            text: 'Water',
            due: _in(1),
            entryId: 'e9',
            entryTitle: 'House',
            kind: 'bill',
          ),
          todoJson('t1', text: 'First', assignedTo: 'u-a', due: _in(2)),
        ]),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Water'), findsOneWidget);
    final row = find.ancestor(
      of: find.text('Water'),
      matching: find.byType(PlanningTodoRow),
    );
    expect(
      find.descendant(of: row, matching: find.byType(Checkbox)),
      findsNothing,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('Bill')),
      findsOneWidget,
    );
    expect(
      find.byType(Checkbox),
      findsOneWidget,
      reason: 'the to-do keeps its',
    );
  });

  testWidgets('nothing when empty or failing', (t) async {
    await t.pumpWidget(_home(_gateway(const [])));
    await t.pumpAndSettle();
    expect(find.text('To-dos'), findsNothing);
    expect(find.text('Recent'), findsOneWidget);
    expect(find.text('Trips'), findsWidgets);

    // No handler: the call throws, and the card stays out of the way.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_home(_gateway(null)));
    await t.pumpAndSettle();
    expect(find.text('To-dos'), findsNothing);
    expect(find.text('Trips'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('See all opens the To-dos screen', (t) async {
    await t.pumpWidget(_home(_gateway(_five())));
    await t.pumpAndSettle();
    final seeAll = find.descendant(
      of: find.byType(PlanningTodosCard),
      matching: find.text('See all'),
    );
    await t.tap(seeAll);
    await t.pumpAndSettle();
    expect(find.byType(PlanningTodosScreen), findsOneWidget);
    expect(find.text('Fourth'), findsOneWidget, reason: 'the full list');
  });

  testWidgets('a tick on the card removes the row', (t) async {
    final g = _gateway(_five());
    await t.pumpWidget(_home(g));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('First, not done'));
    await t.pump();
    expect(
      g.callsTo('set_planning_block_item_checked').single['p_checked'],
      isTrue,
    );
    // Shown ticked for a moment (the sequential tick), then it leaves.
    expect(find.bySemanticsLabel('First, done'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    // The next of mine moves up.
    expect(find.text('Fourth'), findsOneWidget);
    expect(find.text('Ticked off'), findsOneWidget);
  });

  testWidgets('200% text on a narrow phone: the card fits', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
        child: _home(_gateway(_five())),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(PlanningTodosCard), findsOneWidget);
  });

  // Owner 2026-12-03: a tick you can feel, and the app's petals.
  testWidgets('a tick: a firm tap and petals from the tick box', (t) async {
    final haptics = FakeHaptics();
    await t.pumpWidget(_home(_gateway(_five()), haptics: haptics, quiet: false));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('First, not done'));
    await t.pump();
    expect(haptics.mediumCount, 1);
    expect(haptics.lightCount, 0, reason: 'one tap, not two');
    expect(find.byType(PetalBloom), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byType(PetalBloom), findsNothing, reason: 'gone once faded');
  });

  testWidgets('Quiet for a while: the tap, no petals', (t) async {
    final haptics = FakeHaptics();
    await t.pumpWidget(_home(_gateway(_five()), haptics: haptics));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('First, not done'));
    await t.pump();
    expect(haptics.mediumCount, 1);
    expect(find.byType(PetalBloom), findsNothing);
    await t.pumpAndSettle();
  });

  testWidgets('reduce motion: no petals', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(
      _home(_gateway(_five()), haptics: FakeHaptics(), quiet: false),
    );
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('First, not done'));
    await t.pump();
    expect(find.byType(PetalBloom), findsNothing);
    await t.pumpAndSettle();
  });
}
