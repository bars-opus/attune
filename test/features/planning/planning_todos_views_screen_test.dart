// Round 4 Task 7 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
// the To-dos screen's Today and Upcoming tabs, and the couple's own name on
// the couple's tab.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

// Saturday 5 December 2026, at noon.
final _clock = DateTime(2026, 12, 5, 12);

Map<String, dynamic> _turnsRow(String id, String text, String who, String due) => {
  ...fakeItemJson(id: id, text: text, assignedTo: who),
  ...todoJson(id, text: text, assignedTo: who, due: due, entryTitle: 'Home'),
  'repeat_rule': {'freq': 'daily', 'turns': true},
};

List<Map<String, dynamic>> _rows() => [
  todoJson('past', text: 'Pay the plumber', assignedTo: 'u-a', due: '2026-12-02'),
  todoJson('today', text: 'Water plants', assignedTo: 'u-a', due: '2026-12-05'),
  todoJson('kofi', text: 'Call the vet', assignedTo: 'u-b', due: '2026-12-05'),
  todoJson('bill', text: 'Rent', due: '2026-12-05', kind: 'bill', entryTitle: 'Home & bills'),
  todoJson('tomorrow', text: 'Book flights', assignedTo: 'u-a', due: '2026-12-06'),
  todoJson('tue', text: 'Buy a gift', due: '2026-12-08'),
  todoJson('tue2', text: 'Wrap it', assignedTo: 'u-b', due: '2026-12-08'),
  todoJson('undated', text: 'Fix the shelf', assignedTo: 'u-a'),
];

Map<String, dynamic> _list(List<Map<String, dynamic>> rows) => {
  'members': [
    {'id': 'u-a', 'display_name': 'Ama'},
    {'id': 'u-b', 'display_name': 'Kofi'},
  ],
  'todos': rows,
  'truncated': false,
};

FakePlanningGateway _gateway({List<Map<String, dynamic>>? rows}) {
  final g = FakePlanningGateway();
  final live = rows ?? _rows();
  g.handlers['list_planning_todos'] = (_) => _list(live);
  g.handlers['list_planning_done_todos'] = (_) => _list(const []);
  return g;
}

Widget _app(
  FakePlanningGateway g, {
  bool r4 = true,
  String? coupleName = 'The Harolds',
  PlanningTodoFilter initial = PlanningTodoFilter.mine,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) => planningTestApp(
  g,
  Builder(
    builder:
        (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: direction,
            child: PlanningTodosScreen(relationshipId: 'r1', initialFilter: initial),
          ),
        ),
  ),
  coupleName: coupleName,
  workspaceR4: r4,
  overrides: [planningClockProvider.overrideWithValue(() => _clock)],
);

List<String?> _labels(WidgetTester t) => [
  for (final tab in t.widgetList<Tab>(find.byType(Tab)))
    t
        .widget<Text>(find.descendant(of: find.byWidget(tab), matching: find.byType(Text)))
        .data,
];

Future<void> _open(WidgetTester t, String tab) async {
  final f = find.widgetWithText(Tab, tab);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets("the tabs: Mine, the couple's name, Today, Upcoming, Overdue, Done", (t) async {
    await t.pumpWidget(_app(_gateway()));
    await t.pumpAndSettle();
    expect(_labels(t), ['Mine', 'The Harolds', 'Today', 'Upcoming', 'Overdue', 'Done']);
  });

  testWidgets('no couple name yet: Couples', (t) async {
    await t.pumpWidget(_app(_gateway(), coupleName: null));
    await t.pumpAndSettle();
    expect(_labels(t)[1], 'Couples');
  });

  testWidgets('R4 off: Mine, Both of us, Overdue, Done', (t) async {
    await t.pumpWidget(_app(_gateway(), r4: false));
    await t.pumpAndSettle();
    expect(_labels(t), ['Mine', 'Both of us', 'Overdue', 'Done']);
  });

  testWidgets("Today: only today's, the partner's and a bill too", (t) async {
    await t.pumpWidget(_app(_gateway()));
    await t.pumpAndSettle();
    await _open(t, 'Today');
    expect(find.text('Water plants'), findsOneWidget);
    expect(find.text('Call the vet'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Pay the plumber'), findsNothing);
    expect(find.text('Book flights'), findsNothing);
    expect(find.text('Fix the shelf'), findsNothing);
  });

  testWidgets('Upcoming: by day, Tomorrow first, rows under their header', (t) async {
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(_gateway()));
    await t.pumpAndSettle();
    await _open(t, 'Upcoming');
    final tomorrow = find.text('Tomorrow');
    final tue = find.text(MyDateFormat.toDateShort(DateTime(2026, 12, 8)));
    expect(tomorrow, findsOneWidget);
    expect(tue, findsOneWidget);
    expect(find.text('Water plants'), findsNothing);
    double y(Finder f) => t.getTopLeft(f).dy;
    expect(y(tomorrow), lessThan(y(find.text('Book flights'))));
    expect(y(find.text('Book flights')), lessThan(y(tue)));
    expect(y(tue), lessThan(y(find.text('Buy a gift'))));
    expect(y(tue), lessThan(y(find.text('Wrap it'))));
    expect(find.bySemanticsLabel('Tomorrow'), findsOneWidget);
  });

  testWidgets('ticking a daily repeat in Today moves it to Upcoming', (t) async {
    final rows = [_turnsRow('d1', 'Walk the dog', 'u-a', '2026-12-05')];
    final g = _gateway(rows: rows);
    g.handlers['set_planning_block_item_checked'] = (p) {
      rows
        ..clear()
        ..add(_turnsRow('d1', 'Walk the dog', 'u-b', '2026-12-06'));
      return {...fakeItemJson(id: 'd1', text: 'Walk the dog', assignedTo: 'u-b'), 'due_date': '2026-12-06'};
    };
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await _open(t, 'Today');
    expect(find.text('Walk the dog'), findsOneWidget);
    await t.tap(find.byType(Checkbox).first);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked'), hasLength(1));
    // The tick's Undo snackbar, then a refetch brings it back on its next date.
    final container = ProviderScope.containerOf(t.element(find.byType(PlanningTodosScreen)));
    container.invalidate(planningTodosProvider('r1'));
    await t.pumpAndSettle();
    expect(find.text('Walk the dog'), findsNothing);
    await _open(t, 'Upcoming');
    expect(find.text('Walk the dog'), findsOneWidget);
    expect(find.textContaining("Kofi's turn"), findsOneWidget);
  });

  testWidgets('Undo puts the row back as Your turn', (t) async {
    final rows = [_turnsRow('d1', 'Walk the dog', 'u-a', '2026-12-05')];
    final g = _gateway(rows: rows);
    g.handlers['set_planning_block_item_checked'] = (p) {
      final on = p['p_checked'] == true;
      rows
        ..clear()
        ..add(_turnsRow('d1', 'Walk the dog', on ? 'u-b' : 'u-a', on ? '2026-12-06' : '2026-12-05'));
      return {
        ...fakeItemJson(id: 'd1', text: 'Walk the dog', assignedTo: on ? 'u-b' : 'u-a'),
        'due_date': on ? '2026-12-06' : '2026-12-05',
      };
    };
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await _open(t, 'Today');
    expect(find.textContaining('Your turn'), findsOneWidget);
    await t.tap(find.byType(Checkbox).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.textContaining('Your turn'), findsOneWidget);
    final calls = g.callsTo('set_planning_block_item_checked');
    expect(calls.last['p_checked'], false);
  });

  testWidgets('opened on Overdue: Overdue shows, with R4 on and off', (t) async {
    for (final r4 in [true, false]) {
      await t.pumpWidget(_app(_gateway(), r4: r4, initial: PlanningTodoFilter.overdue));
      await t.pumpAndSettle();
      expect(find.text('Pay the plumber'), findsOneWidget, reason: 'r4: $r4');
      expect(find.text('Water plants'), findsNothing, reason: 'r4: $r4');
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('empty Today and Upcoming say so', (t) async {
    await t.pumpWidget(_app(_gateway(rows: [todoJson('u', text: 'Fix the shelf', assignedTo: 'u-a')])));
    await t.pumpAndSettle();
    await _open(t, 'Today');
    expect(find.text('Nothing due today'), findsOneWidget);
    expect(find.text('Give a to-do a due date and it shows here.'), findsOneWidget);
    await _open(t, 'Upcoming');
    expect(find.text('Nothing coming up'), findsOneWidget);
  });

  testWidgets('200% text, RTL: six tabs scroll, headers no overflow', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(_gateway(), textScale: 2, direction: TextDirection.rtl));
    await t.pumpAndSettle();
    await _open(t, 'Upcoming');
    expect(t.takeException(), isNull);
    expect(find.text('Tomorrow'), findsOneWidget);
    await _open(t, 'Done');
    expect(t.takeException(), isNull);
  });

  testWidgets('reduce motion: a tick in Upcoming takes the row away at once', (t) async {
    final rows = _rows();
    final g = _gateway(rows: rows);
    g.handlers['set_planning_block_item_checked'] = (p) {
      rows.removeWhere((r) => r['id'] == p['p_id']);
      return fakeItemJson(id: p['p_id'] as String, checkedAt: '2026-12-05T12:00:00Z');
    };
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _app(g),
      ),
    );
    await t.pumpAndSettle();
    await _open(t, 'Upcoming');
    await t.tap(find.byType(Checkbox).first);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('Book flights'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
