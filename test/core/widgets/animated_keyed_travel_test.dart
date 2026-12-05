import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _row(String id) =>
    SizedBox(key: ValueKey(id), height: 40, child: Text(id));

/// Two columns under one AnimatedKeyedTravel, a gap between them (as a
/// Pinned section above the dated ones).
Widget _app(
  List<String> top,
  List<String> bottom, {
  bool reduceMotion = false,
  bool travel = true,
  bool dropEmptyTop = false,
}) {
  final body = ListView(
    children: [
      if (!dropEmptyTop || top.isNotEmpty)
        AnimatedKeyedColumn(
          key: const ValueKey('top'),
          children: [for (final id in top) _row(id)],
        ),
      const SizedBox(height: 100),
      AnimatedKeyedColumn(
        key: const ValueKey('bottom'),
        children: [for (final id in bottom) _row(id)],
      ),
    ],
  );
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Scaffold(body: travel ? AnimatedKeyedTravel(child: body) : body),
    ),
  );
}

/// The copy that flies between the columns.
final _traveller = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_Traveller',
);

double _flyingY(WidgetTester tester, String id) =>
    tester
        .getTopLeft(find.descendant(of: _traveller, matching: find.text(id)))
        .dy;

/// A semantics label holding [id] as one of its lines (rows of a column
/// merge into one node).
RegExp _line(String id) => RegExp('(^|\n)$id(\n|\$)');

double _y(WidgetTester tester, String id) =>
    tester.getTopLeft(find.text(id)).dy;

void main() {
  testWidgets('a child moved to another column glides there, not a jump', (
    tester,
  ) async {
    await tester.pumpWidget(_app(['x'], ['a', 'b', 'c']));
    final from = _y(tester, 'b');
    final to = _y(tester, 'x'); // it goes first in the top column
    await tester.pumpWidget(_app(['b', 'x'], ['a', 'c']));
    await tester.pump(); // first frame: still where it was
    expect(_flyingY(tester, 'b'), moreOrLessEquals(from, epsilon: 1));
    await tester.pump(const Duration(milliseconds: 100));
    final mid = _flyingY(tester, 'b');
    expect(
      mid,
      inExclusiveRange(to, from),
      reason: 'on its way up, between its old and new place',
    );
    await tester.pumpAndSettle();
    expect(_traveller, findsNothing);
    expect(find.text('b'), findsOneWidget, reason: 'the old place has closed');
    expect(_y(tester, 'b'), moreOrLessEquals(to));
    expect(_y(tester, 'x'), moreOrLessEquals(to + 40));
  });

  testWidgets('it glides down too (unpin)', (tester) async {
    await tester.pumpWidget(_app(['b', 'x'], ['a', 'c']));
    final from = _y(tester, 'b');
    await tester.pumpWidget(_app(['x'], ['a', 'b', 'c']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final mid = _flyingY(tester, 'b');
    await tester.pumpAndSettle();
    final to = _y(tester, 'b');
    expect(to, greaterThan(from));
    expect(mid, inExclusiveRange(from, to));
  });

  testWidgets(
    'a column that opens with the moved child (a new Pinned section) flies it in',
    (tester) async {
      await tester.pumpWidget(_app([], ['a', 'b'], dropEmptyTop: true));
      final from = _y(tester, 'b');
      await tester.pumpWidget(_app(['b'], ['a'], dropEmptyTop: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_flyingY(tester, 'b'), lessThan(from));
      await tester.pumpAndSettle();
      expect(find.text('b'), findsOneWidget);
    },
  );

  testWidgets('with reduce motion it lands at once', (tester) async {
    await tester.pumpWidget(_app(['x'], ['a', 'b'], reduceMotion: true));
    await tester.pumpWidget(_app(['b', 'x'], ['a'], reduceMotion: true));
    await tester.pump();
    expect(_traveller, findsNothing);
    expect(find.text('b'), findsOneWidget);
    expect(_y(tester, 'b'), lessThan(_y(tester, 'x')));
  });

  testWidgets('without AnimatedKeyedTravel each column only closes and opens', (
    tester,
  ) async {
    await tester.pumpWidget(_app(['x'], ['a', 'b'], travel: false));
    await tester.pumpWidget(_app(['b', 'x'], ['a'], travel: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_traveller, findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);
  });

  testWidgets('unpinning the last pinned one never overshoots its place', (
    tester,
  ) async {
    // Its old section closes as it flies, so its new place keeps rising.
    await tester.pumpWidget(_app(['b'], ['a', 'c']));
    await tester.pumpWidget(_app([], ['a', 'b', 'c']));
    await tester.pump();
    final seen = <double>[];
    for (var i = 0; i < 30 && _traveller.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (_traveller.evaluate().isEmpty) break;
      seen.add(_flyingY(tester, 'b'));
    }
    await tester.pumpAndSettle();
    final to = _y(tester, 'b');
    expect(seen, isNotEmpty);
    for (final y in seen) {
      expect(y, lessThanOrEqualTo(to + 0.5), reason: 'never past its place');
    }
  });

  testWidgets('pin then unpin at once: it flies back, never left hidden', (
    tester,
  ) async {
    await tester.pumpWidget(_app(['x'], ['a', 'b']));
    final home = _y(tester, 'b');
    await tester.pumpWidget(_app(['b', 'x'], ['a']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpWidget(_app(['x'], ['a', 'b']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(_traveller, findsAtLeastNWidgets(0));
    await tester.pumpAndSettle();
    expect(_traveller, findsNothing);
    expect(find.text('b'), findsOneWidget);
    expect(_y(tester, 'b'), moreOrLessEquals(home));
    expect(
      find.text('b').hitTestable(),
      findsOneWidget,
      reason: 'shown and tappable again',
    );
  });

  testWidgets('while it flies, its hidden place takes no taps or semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(['x'], ['a', 'b']));
    expect(find.semantics.byLabel(_line('b')), findsOneWidget);
    await tester.pumpWidget(_app(['b', 'x'], ['a']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_traveller, findsOneWidget);
    expect(find.text('b').hitTestable(), findsNothing);
    expect(find.semantics.byLabel(_line('b')), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('b').hitTestable(), findsOneWidget);
    expect(find.semantics.byLabel(_line('b')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('leaving the screen mid-flight is clean', (tester) async {
    await tester.pumpWidget(_app(['x'], ['a', 'b']));
    await tester.pumpWidget(_app(['b', 'x'], ['a']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_traveller, findsOneWidget);
    await tester.pumpWidget(const MaterialApp(home: Text('elsewhere')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_traveller, findsNothing);
  });

  testWidgets('the flying copy paints under a snack bar', (tester) async {
    await tester.pumpWidget(_app(['x'], ['a', 'b']));
    final messenger = tester.state<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    );
    await tester.pumpWidget(_app(['b', 'x'], ['a']));
    messenger.showSnackBar(const SnackBar(content: Text('Deleted')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The copy lives in the travel area's own overlay, inside the body,
    // so the Scaffold paints the snack bar after it.
    final overlays = find.ancestor(
      of: _traveller,
      matching: find.byType(Overlay),
    );
    expect(
      find.descendant(of: overlays.first, matching: find.byType(SnackBar)),
      findsNothing,
    );
    expect(
      find.ancestor(of: overlays.first, matching: find.byType(Scaffold)),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
  });
}
