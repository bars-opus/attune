// Review fix round 1 (I3, I4): Planning home categories never jump. A
// moved category glides to its new place (and two quick moves never undo
// each other), a hidden one closes up at once, one shown again grows in,
// and the Hidden header closes with its last category.
import 'dart:async';

import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _traveller = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_Traveller',
);

double _y(WidgetTester t, String text) =>
    t.getTopLeft(find.text(text).first).dy;

double _opacity(WidgetTester t, Finder of) =>
    t
        .widget<FadeTransition>(
          find.ancestor(of: of, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value;

/// A server whose moves and hides wait for the test: each move takes the
/// next answer from [moves] (a Completer to finish, or one that errors).
class _Server {
  _Server({List<String>? order, Set<String>? hidden})
    : order = order ?? ['a', 'b', 'c'],
      hidden = hidden ?? {'h'};

  final List<String> order;
  final Set<String> hidden;
  final moves = <Completer<void>>[];
  Completer<void>? hide;

  late final gateway = FakePlanningGateway({
    'get_planning_home':
        (_) => {
          'categories': [
            for (final id in [...order, 'h'])
              {
                ...fakeCategoryJson(id: id, name: 'Cat $id'),
                'hidden': hidden.contains(id),
              },
          ],
        },
    'list_planning_recent': (_) => {'entries': [], 'next_cursor': null},
    'move_planning_category': (p) async {
      final answer = Completer<void>();
      moves.add(answer);
      await answer.future;
      final id = p['p_id'] as String;
      final after = p['p_after_id'] as String?;
      order.remove(id);
      order.insert(after == null ? 0 : order.indexOf(after) + 1, id);
      return {'moved': true};
    },
    'set_planning_category_hidden': (p) async {
      await hide?.future;
      p['p_hidden'] as bool
          ? hidden.add(p['p_id'] as String)
          : hidden.remove(p['p_id'] as String);
      return fakeCategoryJson(id: p['p_id'] as String);
    },
  });
}

Future<void> _open(WidgetTester t, _Server s) async {
  await t.pumpWidget(
    planningTestApp(s.gateway, const PlanningHomeScreen(relationshipId: 'r1')),
  );
  await t.pumpAndSettle();
}

Future<void> _menu(WidgetTester t, String category, String action) async {
  await t.tap(find.byTooltip('More for $category'));
  await t.pumpAndSettle();
  await t.tap(find.text(action));
  await t.pump(); // the change
  await t.pump(); // its first frame
}

void main() {
  testWidgets('Move down glides the category to its new place', (t) async {
    final s = _Server();
    await _open(t, s);
    final a = _y(t, 'Cat a');
    final b = _y(t, 'Cat b');
    await _menu(t, 'Cat a', 'Move down');
    await t.pump(const Duration(milliseconds: 120));
    expect(_traveller, findsNWidgets(2), reason: 'both swapped rows glide');
    final flying = t.getTopLeft(
      find.descendant(of: _traveller, matching: find.text('Cat a')),
    );
    expect(flying.dy, inExclusiveRange(a, b));
    s.moves.single.complete();
    await t.pumpAndSettle();
    expect(_traveller, findsNothing);
    expect(_y(t, 'Cat a'), moreOrLessEquals(b, epsilon: 1));
    expect(_y(t, 'Cat b'), moreOrLessEquals(a, epsilon: 1));
  });

  testWidgets('two quick moves: the first answer never undoes the second', (
    t,
  ) async {
    final s = _Server();
    await _open(t, s);
    await _menu(t, 'Cat a', 'Move down'); // b a c
    await t.pumpAndSettle();
    await _menu(t, 'Cat a', 'Move down'); // b c a
    await t.pumpAndSettle();
    expect(_y(t, 'Cat c'), lessThan(_y(t, 'Cat a')));
    s.moves.first.complete(); // the server now says b a c
    await t.pumpAndSettle();
    expect(
      _y(t, 'Cat c'),
      lessThan(_y(t, 'Cat a')),
      reason: 'still the order last asked for',
    );
    s.moves.last.complete();
    await t.pumpAndSettle();
    expect(_y(t, 'Cat b'), lessThan(_y(t, 'Cat c')));
    expect(_y(t, 'Cat c'), lessThan(_y(t, 'Cat a')));
  });

  testWidgets('a refused move goes back to the server order', (t) async {
    final s = _Server();
    await _open(t, s);
    await _menu(t, 'Cat a', 'Move down');
    await t.pumpAndSettle();
    expect(_y(t, 'Cat a'), greaterThan(_y(t, 'Cat b')));
    s.moves.single.completeError(StateError('refused'));
    await t.pumpAndSettle();
    expect(_y(t, 'Cat a'), lessThan(_y(t, 'Cat b')));
  });

  testWidgets('Hide closes the row at once; the rows below rise smoothly', (
    t,
  ) async {
    final s = _Server()..hide = Completer();
    await _open(t, s);
    final b = _y(t, 'Cat b');
    final a = _y(t, 'Cat a');
    await _menu(t, 'Cat a', 'Hide');
    await t.pump(const Duration(milliseconds: 100));
    expect(
      _opacity(t, find.text('Cat a')),
      inExclusiveRange(0, 1),
      reason: 'closing before the server answers',
    );
    expect(_y(t, 'Cat b'), inExclusiveRange(a, b));
    await t.pumpAndSettle();
    expect(find.text('Cat a'), findsNothing);
    expect(_y(t, 'Cat b'), moreOrLessEquals(a, epsilon: 1));
    s.hide!.complete();
    await t.pumpAndSettle();
    expect(find.text('Cat a'), findsNothing);
    expect(find.text('Hidden (2)'), findsOneWidget);
  });

  testWidgets('a refused Hide opens the row again', (t) async {
    final s = _Server()..hide = Completer();
    await _open(t, s);
    await _menu(t, 'Cat a', 'Hide');
    await t.pumpAndSettle();
    expect(find.text('Cat a'), findsNothing);
    s.hide!.completeError(StateError('refused'));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(_opacity(t, find.text('Cat a')), inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(find.text('Cat a'), findsOneWidget);
  });

  testWidgets('Show again grows the category in; the Hidden header closes', (
    t,
  ) async {
    final s = _Server()..hide = Completer();
    await _open(t, s);
    await t.tap(find.text('Hidden (1)'));
    await t.pumpAndSettle();
    await _menu(t, 'Cat h', 'Show again');
    await t.pump(const Duration(milliseconds: 100));
    // In the list, growing open, while the Hidden header closes.
    final listed = find.text('Cat h');
    expect(listed, findsNWidgets(2), reason: 'one opening, one closing');
    expect(_opacity(t, listed.first), inExclusiveRange(0, 1));
    expect(_opacity(t, find.text('Hidden (1)')), inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(find.text('Cat h'), findsOneWidget);
    expect(find.textContaining('Hidden ('), findsNothing);
    s.hide!.complete();
    await t.pumpAndSettle();
    expect(find.text('Cat h'), findsOneWidget);
    expect(find.textContaining('Hidden ('), findsNothing);
  });
}
