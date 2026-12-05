import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_filer_chip.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:attune/home/widgets/tabs_with_content.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);
String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
final _soon = _today.add(const Duration(days: 2));
final _later = _today.add(const Duration(days: 5));
final _past = _today.subtract(const Duration(days: 3));

/// Mine (u-a), unassigned, the partner's (u-b), and one of mine overdue.
List<Map<String, dynamic>> _rows() => [
  todoJson(
    'past',
    text: 'Pay the plumber',
    assignedTo: 'u-b',
    due: _ymd(_past),
    entryId: 'e3',
    entryTitle: 'House',
  ),
  todoJson(
    'mine',
    text: 'Book flights',
    assignedTo: 'u-a',
    due: _ymd(_soon),
    entryId: 'e1',
    entryTitle: 'Lisbon',
  ),
  todoJson(
    'shared',
    text: 'Buy a gift',
    due: _ymd(_later),
    entryId: 'e2',
    entryTitle: 'Birthday',
  ),
  todoJson(
    'theirs',
    text: 'Call the vet',
    assignedTo: 'u-b',
    entryId: 'e2',
    entryTitle: 'Birthday',
  ),
];

Map<String, dynamic> _list(
  List<Map<String, dynamic>> rows, {
  bool truncated = false,
}) => {
  'members': [
    {'id': 'u-a', 'display_name': 'Ama'},
    {'id': 'u-b', 'display_name': 'Kofi'},
  ],
  'todos': rows,
  'truncated': truncated,
};

FakePlanningGateway _gateway({
  List<Map<String, dynamic>>? rows,
  bool truncated = false,
}) {
  final g = FakePlanningGateway();
  final live = rows ?? _rows();
  g.handlers['list_planning_todos'] = (_) => _list(live, truncated: truncated);
  g.handlers['set_planning_block_item_checked'] = (p) {
    live.removeWhere((r) => r['id'] == p['p_id']);
    return fakeItemJson(
      id: p['p_id'] as String,
      checkedAt: '2026-12-03T09:00:00Z',
    );
  };
  return g;
}

Widget _app(FakePlanningGateway g, {MediaQueryData? media}) {
  final app = planningTestApp(
    g,
    const PlanningTodosScreen(relationshipId: 'r1'),
    coupleName: 'The Mensahs',
    // These pin the three-view bar (Round 4 off); Round 4's views:
    // planning_todos_views_screen_test.dart.
    workspaceR4: false,
  );
  return media == null ? app : MediaQuery(data: media, child: app);
}

/// The app's tab bar (owner 2026-12-04), not filter chips.
Finder _chip(String label) => find.widgetWithText(Tab, label);

void main() {
  testWidgets(
    'Mine first: mine and unassigned, with plan, category, date and who',
    (tester) async {
      await tester.pumpWidget(_app(_gateway()));
      await tester.pumpAndSettle();

      expect(find.text('To-dos'), findsOneWidget);
      expect(find.text('Book flights'), findsOneWidget);
      expect(find.text('Buy a gift'), findsOneWidget);
      expect(find.text('Call the vet'), findsNothing);
      expect(find.text('Pay the plumber'), findsNothing);
      expect(find.text(MyDateFormat.join(['Lisbon', 'Trips'])), findsOneWidget);
      expect(
        find.text(MyDateFormat.join([MyDateFormat.toDateShort(_soon), 'You'])),
        findsOneWidget,
      );
      expect(
        find.text(
          MyDateFormat.join([MyDateFormat.toDateShort(_later), 'The Mensahs']),
        ),
        findsOneWidget,
      );
      // Soonest first.
      expect(
        tester.getTopLeft(find.text('Book flights')).dy,
        lessThan(tester.getTopLeft(find.text('Buy a gift')).dy),
      );
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '');
      expect(
        texts.where((t) => t.toLowerCase().contains('both of you')),
        isEmpty,
      );
    },
  );

  testWidgets("Both of us shows the partner's too; Overdue only past dates", (
    tester,
  ) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(_app(_gateway()));
    await tester.pumpAndSettle();

    await tester.tap(_chip('Both of us'));
    await tester.pumpAndSettle();
    // Tabs, as the journals': no tap of their own.
    expect(haptics, isEmpty);
    for (final t in [
      'Pay the plumber',
      'Book flights',
      'Buy a gift',
      'Call the vet',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(
      find.text('Kofi'),
      findsOneWidget,
      reason: 'the undated partner row names them',
    );
    // Overdue first, with "Overdue" after its date, never in error red.
    expect(
      tester.getTopLeft(find.text('Pay the plumber')).dy,
      lessThan(tester.getTopLeft(find.text('Book flights')).dy),
    );

    await tester.tap(_chip('Overdue'));
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
    expect(find.text('Pay the plumber'), findsOneWidget);
    expect(find.text('Book flights'), findsNothing);
    expect(find.text('Call the vet'), findsNothing);
    final overdue = find.text(
      MyDateFormat.join([MyDateFormat.toDateShort(_past), 'Overdue', 'Kofi']),
    );
    expect(overdue, findsOneWidget);
    final scheme = Theme.of(tester.element(overdue)).colorScheme;
    expect(tester.widget<Text>(overdue).style?.color, isNot(scheme.error));
  });

  testWidgets('tick: the row goes, Ticked off with Undo, the RPC is called', (
    tester,
  ) async {
    final g = _gateway();
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Book flights, not done'));
    await tester.pump();
    // Shown ticked for a moment (the sequential tick, owner 2026-12-04),
    // then it leaves (planning_todo_tick_sequence_test.dart).
    expect(find.bySemanticsLabel('Book flights, done'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ticked off'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    final call = g.callsTo('set_planning_block_item_checked').single;
    expect(call['p_checked'], isTrue);
    expect(call['p_id'], 'mine');

    // Undo sends it back unticked and the row returns.
    g.handlers['set_planning_block_item_checked'] =
        (p) => fakeItemJson(id: p['p_id'] as String);
    g.handlers['list_planning_todos'] = (_) => _list(_rows());
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      g.callsTo('set_planning_block_item_checked').last['p_checked'],
      isFalse,
    );
    expect(find.text('Book flights'), findsOneWidget);
  });

  testWidgets('tap a row opens its plan', (tester) async {
    final g = _gateway();
    g.handlers['get_planning_entry'] =
        (_) => fakeEntryDetailJson(id: 'e1', title: 'Lisbon');
    g.handlers['mark_planning_category_seen'] = (_) => {};
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book flights'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final screen = tester.widget<PlanningEntryScreen>(
      find.byType(PlanningEntryScreen),
    );
    expect(screen.entryId, 'e1');
    expect(screen.relationshipId, 'r1');
    expect(screen.categoryName, 'Trips');
  });

  testWidgets('loading shows the Planning list skeleton with one label', (
    tester,
  ) async {
    final reply = Completer<dynamic>();
    final g = FakePlanningGateway({'list_planning_todos': (_) => reply.future});
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(g));
    await tester.pump();
    expect(find.byType(PlanningEntriesSkeleton), findsOneWidget);
    expect(find.bySemanticsLabel('Loading to-dos'), findsOneWidget);
    reply.complete(_list(_rows()));
    await tester.pumpAndSettle();
    expect(find.byType(PlanningEntriesSkeleton), findsNothing);
    expect(find.text('Book flights'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a failed load: the shared Planning error state, then the list', (
    tester,
  ) async {
    final g = FakePlanningGateway();
    var fail = true;
    g.handlers['list_planning_todos'] = (_) {
      if (fail) throw Exception('SocketException: offline');
      return _list(_rows());
    };
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();

    expect(find.byType(PlanningErrorState), findsOneWidget);
    expect(
      find.text('Could not reach Attune. Check your connection and try again.'),
      findsOneWidget,
    );

    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Book flights'), findsOneWidget);
  });

  testWidgets('offline Undo keeps the list on screen', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    // Offline from here on: ticks queue, and the list can't be read.
    g.handlers['set_planning_block_item_checked'] =
        (_) => throw Exception('SocketException: offline');
    g.handlers['list_planning_todos'] =
        (_) => throw Exception('SocketException: offline');
    await tester.tap(find.bySemanticsLabel('Book flights, not done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanningErrorState), findsNothing);
    expect(find.text('Book flights'), findsOneWidget);
    expect(find.text('Buy a gift'), findsOneWidget);
  });

  testWidgets('a refresh that fails keeps the list and says so calmly', (
    tester,
  ) async {
    final g = _gateway();
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    g.handlers['list_planning_todos'] =
        (_) => throw Exception('SocketException: offline');
    await tester.fling(find.text('Book flights'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.byType(PlanningErrorState), findsNothing);
    expect(find.text('Book flights'), findsOneWidget);
  });

  testWidgets('ticking inside the plan offline, then back: the row is gone', (
    tester,
  ) async {
    final g = _gateway();
    g.handlers['mark_planning_category_seen'] = (_) => {};
    g.handlers['get_planning_entry'] =
        (_) => fakeEntryDetailJson(
          id: 'e1',
          title: 'Lisbon',
          blocks: [
            fakeBlockJson(
              id: 'b-e1',
              items: [fakeItemJson(id: 'mine', text: 'Book flights')],
            ),
          ],
        );
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book flights'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
    g.handlers['set_planning_block_item_checked'] =
        (_) => throw Exception('SocketException: offline');
    await tester.tap(find.bySemanticsLabel('Book flights, not done'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(PlanningTodosScreen), findsOneWidget);
    expect(find.text('Book flights'), findsNothing);
    expect(find.text('Buy a gift'), findsOneWidget);
  });

  testWidgets(
    "the filters are the app's tab bar, as the journals and the guide",
    (tester) async {
      await tester.pumpWidget(_app(_gateway()));
      await tester.pumpAndSettle();
      expect(find.byType(TabsWithContent), findsOneWidget);
      expect(find.byType(AppFilterChip), findsNothing);
      for (final label in ['Mine', 'Both of us', 'Overdue']) {
        expect(_chip(label), findsOneWidget, reason: label);
      }
      // 48dp targets: the guideline test below checks every tab.
    },
  );

  testWidgets('opened on Overdue, the Overdue tab is the one showing', (
    tester,
  ) async {
    await tester.pumpWidget(
      planningTestApp(
        _gateway(),
        const PlanningTodosScreen(
          relationshipId: 'r1',
          initialFilter: PlanningTodoFilter.overdue,
        ),
        coupleName: 'The Mensahs',
        workspaceR4: false,
      ),
    );
    await tester.pumpAndSettle();
    final controller = DefaultTabController.maybeOf(
      tester.element(_chip('Overdue')),
    );
    final bar = tester.widget<TabBar>(find.byType(TabBar));
    expect((bar.controller ?? controller)!.index, 2);
  });

  testWidgets('Overdue is recomputed when the app comes back', (tester) async {
    var clock = _today.add(const Duration(hours: 9));
    await tester.pumpWidget(
      planningTestApp(
        _gateway(),
        const PlanningTodosScreen(relationshipId: 'r1'),
        coupleName: 'The Mensahs',
        workspaceR4: false,
        overrides: [planningClockProvider.overrideWithValue(() => clock)],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(' - Overdue'), findsNothing);
    // Left open over two nights; then the app comes back.
    clock = _soon.add(const Duration(days: 1, hours: 8));
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(
      find.text(
        MyDateFormat.join([MyDateFormat.toDateShort(_soon), 'Overdue', 'You']),
      ),
      findsOneWidget,
    );
  });

  testWidgets('empty: per-filter copy', (tester) async {
    await tester.pumpWidget(_app(_gateway(rows: [])));
    await tester.pumpAndSettle();
    expect(find.text('Nothing on your list'), findsOneWidget);
    expect(
      find.text(
        'Add it in the To-dos category, or give any checklist item an owner or a due date, and it shows here.',
      ),
      findsOneWidget,
    );
    await tester.tap(_chip('Both of us'));
    await tester.pumpAndSettle();
    expect(find.text('No to-dos yet'), findsOneWidget);
    await tester.tap(_chip('Overdue'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing overdue'), findsOneWidget);
  });

  testWidgets('200% text: rows and chips lay out without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        _gateway(),
        media: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(_chip('Both of us'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(PlanningTodoRow), findsWidgets);
  });

  testWidgets('tap targets meet 48dp and every control is labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(_gateway()));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('reduce motion: removal does not animate', (tester) async {
    await tester.pumpWidget(
      _app(
        _gateway(),
        media: const MediaQueryData(
          size: Size(400, 800),
          disableAnimations: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('planning-todos-list'));
    final before = tester.getSize(card).height;
    await tester.tap(find.bySemanticsLabel('Book flights, not done'));
    await tester.pump();
    // Held, ticked, for a moment; then simply gone (the sequential tick).
    expect(find.text('Book flights'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Book flights'), findsNothing);
    expect(
      tester.getSize(card).height,
      lessThan(before),
      reason: 'no size animation',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('truncated: the note shows', (tester) async {
    await tester.pumpWidget(_app(_gateway(truncated: true)));
    await tester.pumpAndSettle();
    expect(find.text('Showing the first 200.'), findsOneWidget);
  });

  group('bills (final review I-1)', () {
    List<Map<String, dynamic>> withBills() => [
      ..._rows(),
      todoJson(
        'water',
        text: 'Water',
        due: _ymd(_soon),
        entryId: 'e9',
        entryTitle: 'House',
        kind: 'bill',
      ),
      todoJson(
        'rates',
        text: 'Rates',
        due: _ymd(_past),
        entryId: 'e9',
        entryTitle: 'House',
        kind: 'bill',
      ),
    ];

    testWidgets('a bill shows in Mine, marked as a bill, with no tick box', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_gateway(rows: withBills())));
      await tester.pumpAndSettle();

      expect(find.text('Water'), findsOneWidget);
      expect(find.text('Rates'), findsOneWidget);
      expect(
        find.text(
          MyDateFormat.join([
            MyDateFormat.toDateShort(_soon),
            'Bill',
            'The Mensahs',
          ]),
        ),
        findsOneWidget,
      );
      final water = find.ancestor(
        of: find.text('Water'),
        matching: find.byType(PlanningTodoRow),
      );
      expect(
        find.descendant(of: water, matching: find.byType(Checkbox)),
        findsNothing,
      );
      final task = find.ancestor(
        of: find.text('Book flights'),
        matching: find.byType(PlanningTodoRow),
      );
      expect(
        find.descendant(of: task, matching: find.byType(Checkbox)),
        findsOneWidget,
      );
      // Screen readers hear it's a bill and when it's due, never "not done".
      expect(find.bySemanticsLabel('Water, not done'), findsNothing);
      expect(
        find.bySemanticsLabel(
          'Water, bill due ${MyDateFormat.toDate(_soon)}, in House',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Rates, bill overdue since ${MyDateFormat.toDate(_past)}, in House',
        ),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('Overdue holds the overdue bill', (tester) async {
      await tester.pumpWidget(_app(_gateway(rows: withBills())));
      await tester.pumpAndSettle();
      await tester.tap(_chip('Overdue'));
      await tester.pumpAndSettle();
      expect(find.text('Rates'), findsOneWidget);
      expect(find.text('Water'), findsNothing);
      expect(
        find.text(
          MyDateFormat.join([
            MyDateFormat.toDateShort(_past),
            'Overdue',
            'Bill',
            'The Mensahs',
          ]),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tapping a bill opens its plan at the line', (tester) async {
      final g = _gateway(rows: withBills());
      g.handlers['get_planning_entry'] =
          (_) => fakeEntryDetailJson(id: 'e9', title: 'House');
      g.handlers['mark_planning_category_seen'] = (_) => {};
      await tester.pumpWidget(_app(g));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Water'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final screen = tester.widget<PlanningEntryScreen>(
        find.byType(PlanningEntryScreen),
      );
      expect(screen.entryId, 'e9');
      expect(screen.highlightItemId, 'water');
      expect(g.callsTo('set_planning_block_item_checked'), isEmpty);
    });

    testWidgets('200% text on a narrow phone: bill rows fit', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          _gateway(rows: withBills()),
          media: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Water'), findsOneWidget);
    });
  });

  test('the filter enum backs the five views (three with Round 4 off)', () {
    expect(PlanningTodoFilter.values, hasLength(5));
    expect(planningTodoFiltersShown(r4: false), hasLength(3));
  });
}
