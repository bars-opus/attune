// The To-dos screen's Done tab (plan 2026-12-04-todos-done-tab-tick-sequence,
// Phase 2): what was ticked off in the last 30 days, built against the
// contract's list_planning_done_todos with the fake gateway.
import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_todos.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);
String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Noon local, [days] ago, as the server's timestamptz.
String _ago(int days) =>
    DateTime(
      _today.year,
      _today.month,
      _today.day - days,
      12,
    ).toUtc().toIso8601String();

DateTime _agoDay(int days) =>
    DateTime(_today.year, _today.month, _today.day - days);

/// The date a Done row shows: short this year, in full otherwise.
String _shown(DateTime d) =>
    d.year == _today.year
        ? MyDateFormat.toDateShort(d)
        : MyDateFormat.toDate(d);

/// One row exactly as list_planning_done_todos returns it (the contract).
Map<String, dynamic> doneJson(
  String id, {
  String text = 'Book flights',
  required String checkedAt,
  String? checkedBy = 'u-a',
  String? assignedTo,
  String entryId = 'e1',
  String entryTitle = 'Lisbon',
}) => {
  ...todoJson(
    id,
    text: text,
    assignedTo: assignedTo,
    entryId: entryId,
    entryTitle: entryTitle,
  ),
  'kind': 'todo',
  'in_todos_category': false,
  'checked_at': checkedAt,
  'checked_by': checkedBy,
};

/// A server for both lists: ticking moves a row from open to done, and
/// unticking moves it back.
class _Server {
  _Server({
    List<Map<String, dynamic>>? open,
    List<Map<String, dynamic>>? done,
    this.members = const [
      {'id': 'u-a', 'display_name': 'Ama Mensah'},
      {'id': 'u-b', 'display_name': 'Kofi Mensah'},
    ],
    this.truncated = false,
  }) : open =
           open ??
           [
             todoJson(
               'mine',
               text: 'Book flights',
               assignedTo: 'u-a',
               due: _ymd(_today.add(const Duration(days: 2))),
             ),
           ],
       done =
           done ??
           [
             doneJson(
               'gift',
               text: 'Buy a gift',
               checkedAt: _ago(1),
               checkedBy: 'u-b',
               entryId: 'e2',
               entryTitle: 'Birthday',
             ),
             doneJson(
               'visa',
               text: 'Sort the visas',
               checkedAt: _ago(3),
               checkedBy: 'u-a',
               assignedTo: 'u-a',
             ),
           ];

  final List<Map<String, dynamic>> open;
  final List<Map<String, dynamic>> done;
  final List<Map<String, dynamic>> members;
  bool truncated;

  /// Replaces the Done read (a failure, an older server, a slow reply).
  dynamic Function()? doneReply;

  late final g = FakePlanningGateway({
    'list_planning_todos':
        (_) => {
          'members': members,
          'todos': [...open],
          'truncated': false,
        },
    'list_planning_done_todos': (p) {
      final reply = doneReply;
      if (reply != null) return reply();
      return {
        'members': members,
        'todos': [...done],
        'truncated': truncated,
      };
    },
    'set_planning_block_item_checked': (p) {
      final id = p['p_id'] as String;
      if (p['p_checked'] == true) {
        final row = open.firstWhere((r) => r['id'] == id);
        open.remove(row);
        done.insert(0, {
          ...row,
          'kind': 'todo',
          'checked_at': _now.toUtc().toIso8601String(),
          'checked_by': 'u-a',
        });
      } else {
        final row = done.firstWhere((r) => r['id'] == id);
        done.remove(row);
        open.add({...row, 'checked_at': null, 'checked_by': null});
      }
      return fakeItemJson(id: id);
    },
  });
}

Widget _app(_Server s, {MediaQueryData? media, FakeHaptics? haptics, bool r4 = false}) {
  final app = planningTestApp(
    s.g,
    const PlanningTodosScreen(relationshipId: 'r1'),
    coupleName: 'The Mensahs',
    // The three-view bar (Round 4 off); Round 4 keeps Done last
    // (planning_todos_views_screen_test.dart).
    workspaceR4: r4,
    overrides: [
      if (haptics != null) hapticsProvider.overrideWithValue(haptics),
    ],
  );
  return media == null ? app : MediaQuery(data: media, child: app);
}

Finder _tab(String label) => find.widgetWithText(Tab, label);

Future<void> _openDone(WidgetTester t) async {
  // A narrow screen scrolls the tab bar to it first.
  await t.ensureVisible(_tab('Done'));
  await t.pumpAndSettle();
  await t.tap(_tab('Done'));
  await t.pumpAndSettle();
}

Checkbox _box(WidgetTester t, String text) => t.widget<Checkbox>(
  find.descendant(
    of: find.ancestor(
      of: find.text(text),
      matching: find.byType(PlanningTodoRow),
    ),
    matching: find.byType(Checkbox),
  ),
);

void main() {
  group('model and repository', () {
    test('a done row reads checked_at (local) and checked_by', () {
      final t = PlanningTodo.fromJson(
        doneJson('i1', checkedAt: '2026-12-03T09:00:00Z', checkedBy: 'u-b'),
      );
      expect(t.checkedAt, DateTime.utc(2026, 12, 3, 9).toLocal());
      expect(t.checkedAt!.isUtc, isFalse);
      expect(t.checkedBy, 'u-b');
      final open = PlanningTodo.fromJson(todoJson('i2'));
      expect(open.checkedAt, isNull);
      expect(open.checkedBy, isNull);
    });

    test('listDoneTodos calls the RPC with the relationship', () async {
      final s = _Server();
      final out = await PlanningRepository(s.g).listDoneTodos('r1');
      expect(s.g.callsTo('list_planning_done_todos').single, {
        'p_relationship_id': 'r1',
      });
      expect(out!.todos.map((t) => t.id), ['gift', 'visa']);
    });

    test('an older server (no such function) answers null', () async {
      for (final code in ['PGRST202', '42883']) {
        final g = FakePlanningGateway({
          'list_planning_done_todos':
              (_) => throw PostgrestException(message: 'nope', code: code),
        });
        expect(await PlanningRepository(g).listDoneTodos('r1'), isNull);
      }
    });

    test('any other failure throws', () async {
      final g = FakePlanningGateway({
        'list_planning_done_todos':
            (_) => throw Exception('SocketException: offline'),
      });
      await expectLater(
        PlanningRepository(g).listDoneTodos('r1'),
        throwsA(isA<PlanningError>()),
      );
    });

    test('who ticked it: first name; blank or phone-like is null', () {
      const members = [
        PlanningMember(id: 'u-a', displayName: 'Ama Mensah'),
        PlanningMember(id: 'u-b', displayName: 'Kofi Mensah'),
      ];
      PlanningTodo by(String? id) => PlanningTodo.fromJson(
        doneJson('x', checkedAt: _ago(0), checkedBy: id),
      );
      expect(planningTodoTickerFirstName(by('u-b'), members), 'Kofi');
      expect(planningTodoTickerFirstName(by(null), members), isNull);
      for (final name in ['', '   ', '+233 24 123 4567', '0241234567']) {
        expect(
          planningTodoTickerFirstName(by('u-b'), [
            PlanningMember(id: 'u-b', displayName: name),
          ]),
          isNull,
          reason: name,
        );
      }
    });
  });

  testWidgets('Done is the fourth tab, after Overdue, with its icon', (
    t,
  ) async {
    await t.pumpWidget(_app(_Server()));
    await t.pumpAndSettle();
    final labels = [
      for (final tab in t.widgetList<Tab>(find.byType(Tab)))
        (t.widget<Text>(
          find.descendant(of: find.byWidget(tab), matching: find.byType(Text)),
        )).data,
    ];
    expect(labels, ['Mine', 'Both of us', 'Overdue', 'Done']);
    expect(
      find.descendant(
        of: _tab('Done'),
        matching: find.byIcon(Icons.task_alt_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Round 4 on: Done is still the last tab, after Overdue', (t) async {
    await t.pumpWidget(_app(_Server(), r4: true));
    await t.pumpAndSettle();
    final labels = [
      for (final tab in t.widgetList<Tab>(find.byType(Tab)))
        (t.widget<Text>(
          find.descendant(of: find.byWidget(tab), matching: find.byType(Text)),
        )).data,
    ];
    expect(labels, ['Mine', 'The Mensahs', 'Today', 'Upcoming', 'Overdue', 'Done']);
  });

  testWidgets('the Done read starts when the screen opens', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    expect(s.g.callsTo('list_planning_done_todos'), hasLength(1));
  });

  testWidgets('Done rows: ticked, newest first, plan, and who ticked it when', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(_Server()));
    await t.pumpAndSettle();
    await _openDone(t);

    expect(find.text('Buy a gift'), findsOneWidget);
    expect(find.text('Sort the visas'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Buy a gift')).dy,
      lessThan(t.getTopLeft(find.text('Sort the visas')).dy),
      reason: "the server's order: newest first",
    );
    expect(_box(t, 'Buy a gift').value, isTrue);
    expect(find.text(MyDateFormat.join(['Birthday', 'Trips'])), findsOneWidget);
    expect(
      find.text(MyDateFormat.join(['Ticked by Kofi', _shown(_agoDay(1))])),
      findsOneWidget,
    );
    expect(
      find.text(MyDateFormat.join(['Ticked by you', _shown(_agoDay(3))])),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Buy a gift, done'), findsOneWidget);
    final texts = t
        .widgetList<Text>(find.byType(Text))
        .map((x) => x.data ?? '');
    expect(
      texts.where(
        (x) =>
            x.toLowerCase().contains('you both') ||
            x.toLowerCase().contains('both of you'),
      ),
      isEmpty,
    );
    handle.dispose();
  });

  testWidgets(
    "a partner with a blank or phone-number name: 'Ticked by your partner'",
    (t) async {
      for (final name in ['', '+233 24 123 4567']) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _app(
            _Server(
              members: [
                const {'id': 'u-a', 'display_name': 'Ama'},
                {'id': 'u-b', 'display_name': name},
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        await _openDone(t);
        expect(
          find.text(
            MyDateFormat.join(['Ticked by your partner', _shown(_agoDay(1))]),
          ),
          findsOneWidget,
          reason: name,
        );
        expect(find.textContaining('+233'), findsNothing);
      }
    },
  );

  testWidgets('a ticker who is no longer a member: Ticked off and the date', (
    t,
  ) async {
    final s = _Server(
      done: [
        doneJson('old', text: 'Old one', checkedAt: _ago(2), checkedBy: null),
      ],
    );
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    expect(
      find.text(MyDateFormat.join(['Ticked off', _shown(_agoDay(2))])),
      findsOneWidget,
    );
  });

  testWidgets('a bill never shows in Done', (t) async {
    final s = _Server(
      done: [
        {...doneJson('w', text: 'Water', checkedAt: _ago(1)), 'kind': 'bill'},
        doneJson('visa', text: 'Sort the visas', checkedAt: _ago(3)),
      ],
    );
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    expect(find.text('Water'), findsNothing);
    expect(find.text('Sort the visas'), findsOneWidget);
  });

  testWidgets('empty: the 30-day line', (t) async {
    await t.pumpWidget(_app(_Server(done: [])));
    await t.pumpAndSettle();
    await _openDone(t);
    expect(
      find.text('Nothing ticked off in the last 30 days.'),
      findsOneWidget,
    );
  });

  testWidgets('truncated: the older-ones line', (t) async {
    await t.pumpWidget(_app(_Server(truncated: true)));
    await t.pumpAndSettle();
    await _openDone(t);
    expect(find.text('Older ones stay in their plans.'), findsOneWidget);
  });

  testWidgets('loading: the Planning skeleton, then the rows', (t) async {
    final s = _Server();
    final reply = Completer<dynamic>();
    s.doneReply = () => reply.future;
    await t.pumpWidget(_app(s));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(_tab('Done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(PlanningEntriesSkeleton), findsOneWidget);
    reply.complete({'members': s.members, 'todos': s.done, 'truncated': false});
    await t.pumpAndSettle();
    expect(find.byType(PlanningEntriesSkeleton), findsNothing);
    expect(find.text('Buy a gift'), findsOneWidget);
  });

  testWidgets('a failed load: the calm error state with Retry', (t) async {
    final s = _Server();
    s.doneReply = () => throw Exception('SocketException: offline');
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    expect(find.byType(PlanningErrorState), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    s.doneReply = null;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Buy a gift'), findsOneWidget);
    // The open tabs were never affected.
    await t.tap(_tab('Mine'));
    await t.pumpAndSettle();
    expect(find.text('Book flights'), findsOneWidget);
  });

  testWidgets('an older server: no Done tab, the three others as before', (
    t,
  ) async {
    final s = _Server();
    s.doneReply =
        () => throw PostgrestException(message: 'not found', code: 'PGRST202');
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    expect(_tab('Done'), findsNothing);
    for (final label in ['Mine', 'Both of us', 'Overdue']) {
      expect(_tab(label), findsOneWidget, reason: label);
    }
    expect(find.text('Book flights'), findsOneWidget);
  });

  testWidgets('tap a done row opens its plan at the item', (t) async {
    final s = _Server();
    s.g.handlers['get_planning_entry'] =
        (_) => fakeEntryDetailJson(id: 'e2', title: 'Birthday');
    s.g.handlers['mark_planning_category_seen'] = (_) => {};
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    await t.tap(find.text('Buy a gift'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final screen = t.widget<PlanningEntryScreen>(
      find.byType(PlanningEntryScreen),
    );
    expect(screen.entryId, 'e2');
    expect(screen.highlightItemId, 'gift');
  });

  testWidgets('long-press a done row: Open plan only', (t) async {
    await t.pumpWidget(_app(_Server()));
    await t.pumpAndSettle();
    await _openDone(t);
    await t.longPress(find.text('Buy a gift'));
    await t.pumpAndSettle();
    expect(find.text('Open plan'), findsOneWidget);
    expect(find.text('Change due date'), findsNothing);
    expect(find.text('No due date'), findsNothing);
    expect(find.text('Assign to'), findsNothing);
  });

  testWidgets(
    'untick: un-checks, box clears at once, Undo offered, the row leaves, Mine gets it',
    (t) async {
      final haptics = FakeHaptics();
      final s = _Server();
      await t.pumpWidget(_app(s, haptics: haptics));
      await t.pumpAndSettle();
      await _openDone(t);
      final openReads = s.g.callsTo('list_planning_todos').length;

      await t.tap(find.bySemanticsLabel('Sort the visas, done'));
      await t.pump();
      final call = s.g.callsTo('set_planning_block_item_checked').single;
      expect(call['p_id'], 'visa');
      expect(call['p_checked'], isFalse);
      // The box clears at once; the row is still there for a moment.
      expect(find.text('Sort the visas'), findsOneWidget);
      expect(_box(t, 'Sort the visas').value, isFalse);
      expect(haptics.selectionCount, 1);
      expect(
        find.byType(PetalBloom),
        findsNothing,
        reason: 'no petals to untick',
      );
      await t.pump(const Duration(milliseconds: 200));
      expect(find.text('Unticked'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('Sort the visas'), findsOneWidget);
      // Then it animates out of Done.
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 100));
      expect(
        find.text('Sort the visas'),
        findsOneWidget,
        reason: 'animating out',
      );
      await t.pumpAndSettle();
      expect(find.text('Sort the visas'), findsNothing);
      expect(s.g.callsTo('list_planning_todos').length, greaterThan(openReads));

      await t.tap(_tab('Mine'));
      await t.pumpAndSettle();
      expect(find.text('Sort the visas'), findsOneWidget, reason: 'open again');
    },
  );

  testWidgets('Undo an untick: it is ticked again and back in Done', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    await t.tap(find.bySemanticsLabel('Sort the visas, done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(find.text('Sort the visas'), findsNothing);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(
      s.g.callsTo('set_planning_block_item_checked').last['p_checked'],
      isTrue,
    );
    expect(find.text('Sort the visas'), findsOneWidget);
    expect(_box(t, 'Sort the visas').value, isTrue);
  });

  testWidgets('Undo before the row leaves keeps it, ticked', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    await t.tap(find.bySemanticsLabel('Sort the visas, done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    await t.tap(find.text('Undo'));
    await t.pump();
    expect(_box(t, 'Sort the visas').value, isTrue);
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(find.text('Sort the visas'), findsOneWidget);
  });

  testWidgets('a failed untick: the box ticks again and the row stays', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    s.g.handlers['set_planning_block_item_checked'] =
        (_) => throw PostgrestException(message: 'bad', code: '22023');
    await t.tap(find.bySemanticsLabel('Sort the visas, done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(find.text('Sort the visas'), findsOneWidget);
    expect(_box(t, 'Sort the visas').value, isTrue);
    expect(find.text('Unticked'), findsNothing);
  });

  testWidgets('ticking on Mine refreshes Done', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    final reads = s.g.callsTo('list_planning_done_todos').length;
    await t.tap(find.bySemanticsLabel('Book flights, not done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(s.g.callsTo('list_planning_done_todos').length, greaterThan(reads));
    await _openDone(t);
    expect(find.text('Book flights'), findsOneWidget);
    expect(
      find.text(MyDateFormat.join(['Ticked by you', _shown(_today)])),
      findsOneWidget,
    );
  });

  // Review I1: a background Done read never speaks over the Undo.
  const offline =
      'Could not reach Attune. Check your connection and try again.';

  testWidgets('an offline tick keeps Ticked off and Undo, and says no error', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    final reads = s.g.callsTo('list_planning_done_todos').length;
    s.g.handlers['set_planning_block_item_checked'] =
        (_) => throw Exception('SocketException: offline');
    s.doneReply = () => throw Exception('SocketException: offline');
    await t.tap(find.bySemanticsLabel('Book flights, not done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Ticked off'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text(offline), findsNothing);
    expect(
      s.g.callsTo('list_planning_done_todos').length,
      reads,
      reason: 'a queued tick does not read Done again',
    );
  });

  testWidgets('a failing background Done read shows nothing', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    final reads = s.g.callsTo('list_planning_done_todos').length;
    s.doneReply = () => throw Exception('SocketException: offline');
    await t.tap(find.bySemanticsLabel('Book flights, not done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 300));
    expect(
      s.g.callsTo('list_planning_done_todos').length,
      greaterThan(reads),
      reason: 'a synced tick reads Done again',
    );
    expect(find.text('Ticked off'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text(offline), findsNothing);
  });

  testWidgets('an untick whose Done read fails keeps Unticked and Undo', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    s.doneReply = () => throw Exception('SocketException: offline');
    await t.tap(find.bySemanticsLabel('Sort the visas, done'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Unticked'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text(offline), findsNothing);
    expect(find.text('Buy a gift'), findsOneWidget, reason: 'Done stays');
  });

  testWidgets('a pull to refresh on Done that fails says so', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    s.doneReply = () => throw Exception('SocketException: offline');
    await t.fling(find.text('Buy a gift'), const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(find.text(offline), findsOneWidget);
    expect(find.text('Buy a gift'), findsOneWidget, reason: 'the list stays');
  });

  testWidgets('pull to refresh reads Done again', (t) async {
    final s = _Server();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await _openDone(t);
    final reads = s.g.callsTo('list_planning_done_todos').length;
    s.done.insert(
      0,
      doneJson('new', text: 'Pack bags', checkedAt: _ago(0), checkedBy: 'u-b'),
    );
    await t.fling(find.text('Buy a gift'), const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(s.g.callsTo('list_planning_done_todos').length, greaterThan(reads));
    expect(find.text('Pack bags'), findsOneWidget);
  });

  testWidgets('200% text on a narrow phone: four tabs and Done rows fit', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(
        _Server(),
        media: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await _openDone(t);
    expect(t.takeException(), isNull);
    expect(find.text('Buy a gift'), findsOneWidget);
  });

  testWidgets('Done: 48dp targets and every control labelled', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(_Server()));
    await t.pumpAndSettle();
    await _openDone(t);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
