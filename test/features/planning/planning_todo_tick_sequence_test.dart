// The sequential tick (plan 2026-12-04-todos-done-tab-tick-sequence, Phase
// 2): the box ticks, the petals play, and only once they finish does the
// row leave, with AnimatedKeyedColumn's removal. The server call and the
// Undo snackbar happen at tap time.
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todos_card.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();
String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String _in(int days) => _ymd(DateTime(_now.year, _now.month, _now.day + days));

/// The petals' own run (PetalBloom), and a little past it.
const _petals = Duration(milliseconds: 1800);

/// The hold with no petals (Quiet for a while, reduce motion).
const _hold = Duration(milliseconds: 400);

class _Server {
  _Server()
    : rows = [
        todoJson('t1', text: 'First', assignedTo: 'u-a', due: _in(1)),
        todoJson('t2', text: 'Second', assignedTo: 'u-a', due: _in(2)),
        todoJson('t3', text: 'Third', assignedTo: 'u-a', due: _in(3)),
        todoJson('t4', text: 'Fourth', assignedTo: 'u-a', due: _in(4)),
      ] {
    _all = [...rows];
  }

  final List<Map<String, dynamic>> rows;

  late final g = FakePlanningGateway({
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
    'list_planning_recent': (_) => {'entries': const [], 'next_cursor': null},
    'list_planning_todos':
        (_) => {
          'members': [
            {'id': 'u-a', 'display_name': 'Ama'},
            {'id': 'u-b', 'display_name': 'Kofi'},
          ],
          'todos': [...rows],
          'truncated': false,
        },
    'list_planning_done_todos':
        (_) => {'members': const [], 'todos': const [], 'truncated': false},
    'set_planning_block_item_checked': (p) {
      final id = p['p_id'] as String;
      if (p['p_checked'] == true) {
        rows.removeWhere((r) => r['id'] == id);
      } else if (!rows.any((r) => r['id'] == id)) {
        final i = _all.indexWhere((r) => r['id'] == id);
        final before = _all.take(i).map((r) => r['id']).toSet();
        rows.insert(
          rows.where((r) => before.contains(r['id'])).length,
          _all[i],
        );
      }
      return fakeItemJson(id: id);
    },
  });

  /// Every row in server order, ticked or not.
  late final List<Map<String, dynamic>> _all;
}

/// Pumps frame by frame, as a phone would, for [d].
Future<void> _frames(WidgetTester t, Duration d) async {
  const frame = Duration(milliseconds: 16);
  for (var left = d; left > Duration.zero; left -= frame) {
    await t.pump(left < frame ? left : frame);
  }
}

Widget _screen(
  _Server s, {
  bool quiet = false,
  FakeHaptics? haptics,
  bool reduceMotion = false,
}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(400, 800),
    disableAnimations: reduceMotion,
  ),
  child: planningTestApp(
    s.g,
    const PlanningTodosScreen(relationshipId: 'r1'),
    coupleName: 'The Mensahs',
    overrides: [
      isQuietProvider.overrideWithValue(quiet),
      hapticsProvider.overrideWithValue(haptics ?? FakeHaptics()),
    ],
  ),
);

Widget _home(_Server s, {bool quiet = false}) => planningTestApp(
  s.g,
  const PlanningHomeScreen(relationshipId: 'r1'),
  coupleName: 'The Mensahs',
  overrides: [
    isQuietProvider.overrideWithValue(quiet),
    hapticsProvider.overrideWithValue(FakeHaptics()),
  ],
);

Finder _row(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(PlanningTodoRow));

bool _ticked(WidgetTester t, String text) =>
    t
        .widget<Checkbox>(
          find.descendant(of: _row(text), matching: find.byType(Checkbox)),
        )
        .value ==
    true;

Future<void> _tick(WidgetTester t, String text) async {
  await t.tap(find.descendant(of: _row(text), matching: find.byType(Checkbox)));
  await t.pump();
}

void main() {
  testWidgets(
    'tick: box ticked at once, petals, the row stays while they play, then animates out',
    (t) async {
      final haptics = FakeHaptics();
      final s = _Server();
      await t.pumpWidget(_screen(s, haptics: haptics));
      await t.pumpAndSettle();

      await _tick(t, 'First');
      // At tap time: the box, the firm tap, the petals and the server call.
      expect(_ticked(t, 'First'), isTrue);
      expect(haptics.mediumCount, 1);
      expect(find.byType(PetalBloom), findsOneWidget);
      expect(
        s.g.callsTo('set_planning_block_item_checked').single['p_checked'],
        isTrue,
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Ticked off'), findsOneWidget, reason: 'Undo at once');

      // While the petals play the row stays, ticked, in its place.
      await t.pump(const Duration(milliseconds: 1000));
      expect(find.byType(PetalBloom), findsOneWidget);
      expect(find.text('First'), findsOneWidget);
      expect(_ticked(t, 'First'), isTrue);

      // The petals end; the row leaves through the shared column.
      await t.pump(const Duration(milliseconds: 600));
      await t.pump();
      expect(find.byType(PetalBloom), findsNothing);
      expect(
        find.ancestor(
          of: find.text('First'),
          matching: find.byType(AnimatedKeyedColumn),
        ),
        findsOneWidget,
        reason: 'fading out, not gone at once',
      );
      final fade = t.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('First'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      await t.pump(const Duration(milliseconds: 150));
      expect(fade.opacity.value, lessThan(1));
      await t.pumpAndSettle();
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
    },
  );

  testWidgets('Quiet for a while: no petals; held ~400 ms, then out', (
    t,
  ) async {
    final haptics = FakeHaptics();
    final s = _Server();
    await t.pumpWidget(_screen(s, quiet: true, haptics: haptics));
    await t.pumpAndSettle();
    await _tick(t, 'First');
    expect(haptics.mediumCount, 1);
    expect(find.byType(PetalBloom), findsNothing);
    expect(_ticked(t, 'First'), isTrue);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('First'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
    expect(find.text('First'), findsNothing);
  });

  testWidgets('reduce motion: held briefly, then simply gone', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s, reduceMotion: true));
    await t.pumpAndSettle();
    final card = find.byKey(const ValueKey('planning-todos-list'));
    final before = t.getSize(card).height;
    await _tick(t, 'First');
    expect(find.byType(PetalBloom), findsNothing);
    expect(_ticked(t, 'First'), isTrue);
    expect(find.text('First'), findsOneWidget);
    await t.pump(_hold);
    await t.pump();
    expect(find.text('First'), findsNothing, reason: 'no removal animation');
    expect(t.getSize(card).height, lessThan(before));
    await t.pumpAndSettle();
  });

  testWidgets('Undo while the petals play: the box unticks and the row stays', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _tick(t, 'First');
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Undo'));
    await t.pump();
    expect(_ticked(t, 'First'), isFalse);
    expect(
      s.g.callsTo('set_planning_block_item_checked').last['p_checked'],
      isFalse,
    );
    await t.pump(_petals);
    await t.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(_ticked(t, 'First'), isFalse);
    // Still first: no jump.
    expect(
      t.getTopLeft(find.text('First')).dy,
      lessThan(t.getTopLeft(find.text('Second')).dy),
    );
  });

  testWidgets('Undo after it left: it comes back', (t) async {
    final s = _Server();
    s.g.handlers['set_planning_block_item_checked'] = (p) {
      if (p['p_checked'] == true) {
        s.rows.removeWhere((r) => r['id'] == p['p_id']);
      } else {
        s.rows.insert(
          0,
          todoJson('t1', text: 'First', assignedTo: 'u-a', due: _in(1)),
        );
      }
      return fakeItemJson(id: p['p_id'] as String);
    };
    await t.pumpWidget(_screen(s, quiet: true));
    await t.pumpAndSettle();
    await _tick(t, 'First');
    await t.pump(_hold);
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('First'), findsNothing);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(_ticked(t, 'First'), isFalse);
  });

  testWidgets('a failed tick: the box unticks and the row stays', (t) async {
    final s = _Server();
    s.g.handlers['set_planning_block_item_checked'] =
        (_) => throw PostgrestException(message: 'bad', code: '22023');
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _tick(t, 'First');
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('First'), findsOneWidget);
    expect(_ticked(t, 'First'), isFalse);
    await t.pump(_petals);
    await t.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(_ticked(t, 'First'), isFalse);
    expect(find.text('Ticked off'), findsNothing);
  });

  testWidgets('two quick ticks: each its own sequence, no row jumps', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    final thirdAt = t.getTopLeft(find.text('Third')).dy;
    final secondAt = t.getTopLeft(find.text('Second')).dy;

    await _tick(t, 'First');
    await t.pump(const Duration(milliseconds: 500));
    await _tick(t, 'Second');
    expect(find.byType(PetalBloom), findsNWidgets(2));
    expect(_ticked(t, 'First'), isTrue);
    expect(_ticked(t, 'Second'), isTrue);
    expect(t.getTopLeft(find.text('Second')).dy, secondAt);
    expect(t.getTopLeft(find.text('Third')).dy, thirdAt);
    expect(s.g.callsTo('set_planning_block_item_checked'), hasLength(2));

    // First's petals end first: it leaves; Second stays, ticked.
    await _frames(t, const Duration(milliseconds: 1700));
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    expect(_ticked(t, 'Second'), isTrue);
    expect(
      t.getTopLeft(find.text('Second')).dy,
      lessThan(t.getTopLeft(find.text('Third')).dy),
      reason: 'still above Third',
    );

    // Then Second's end, and it leaves too.
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    expect(find.text('Third'), findsOneWidget);
    expect(find.text('Fourth'), findsOneWidget);
  });

  testWidgets('a held row offers no edits while it leaves', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s, quiet: true));
    await t.pumpAndSettle();
    await _tick(t, 'First');
    final row = t.widget<PlanningTodoRow>(_row('First'));
    expect(row.onEdit, isNull);
    expect(row.ticked, isTrue);
    await t.pump(_hold);
    await t.pumpAndSettle();
  });

  group('the Planning home card', () {
    testWidgets('the same sequence: ticked, petals, then out', (t) async {
      final s = _Server();
      await t.pumpWidget(_home(s));
      await t.pumpAndSettle();
      expect(find.text('Fourth'), findsNothing, reason: 'three shown');

      await _tick(t, 'First');
      expect(_ticked(t, 'First'), isTrue);
      expect(find.byType(PetalBloom), findsOneWidget);
      await t.pump(const Duration(milliseconds: 1000));
      expect(find.text('First'), findsOneWidget);
      expect(
        find.text('Fourth'),
        findsNothing,
        reason: 'the row keeps its place',
      );

      await t.pump(const Duration(milliseconds: 900));
      await t.pumpAndSettle();
      expect(find.text('First'), findsNothing);
      expect(find.text('Fourth'), findsOneWidget, reason: 'the next moves up');
      expect(
        find.descendant(
          of: find.byType(PlanningTodosCard),
          matching: find.byType(AnimatedKeyedColumn),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the last to-do: the card stays until the row has gone', (
      t,
    ) async {
      final s = _Server();
      s.rows.removeRange(1, 4);
      await t.pumpWidget(_home(s, quiet: true));
      await t.pumpAndSettle();
      await _tick(t, 'First');
      expect(find.byType(PlanningTodoRow), findsOneWidget);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('First'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 200));
      await t.pumpAndSettle();
      expect(find.byType(PlanningTodoRow), findsNothing);
    });
  });
}
