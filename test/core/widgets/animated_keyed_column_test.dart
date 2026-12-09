import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _row(String id) => SizedBox(key: ValueKey(id), height: 40, child: Text(id));

Widget _app(List<String> ids, {bool reduceMotion = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(body: AnimatedKeyedColumn(children: [for (final id in ids) _row(id)])),
      ),
    );

double _y(WidgetTester tester, String id) => tester.getTopLeft(find.text(id)).dy;

void main() {
  testWidgets('the first build shows everything at once, no entrance', (tester) async {
    await tester.pumpWidget(_app(['a', 'b']));
    expect(tester.getSize(find.byKey(const ValueKey('b'))).height, 40);
    expect(_y(tester, 'b') - _y(tester, 'a'), 40);
  });

  testWidgets('an added item grows open and fades in, pushing the next one down smoothly', (tester) async {
    await tester.pumpWidget(_app(['a', 'c']));
    final cBefore = _y(tester, 'c');
    await tester.pumpWidget(_app(['a', 'b', 'c']));
    await tester.pump(const Duration(milliseconds: 100));
    final cMid = _y(tester, 'c');
    expect(cMid, greaterThan(cBefore), reason: 'c is moving down');
    expect(cMid, lessThan(cBefore + 40), reason: 'but not there yet');
    final fade = tester.widget<FadeTransition>(
        find.ancestor(of: find.text('b'), matching: find.byType(FadeTransition)).first);
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(_y(tester, 'c'), cBefore + 40);
  });

  testWidgets('a removed item stays while it fades and closes, then is gone', (tester) async {
    await tester.pumpWidget(_app(['a', 'b', 'c']));
    final cBefore = _y(tester, 'c');
    await tester.pumpWidget(_app(['a', 'c']));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('b'), findsOneWidget, reason: 'still leaving');
    expect(_y(tester, 'c'), inExclusiveRange(cBefore - 40, cBefore));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsNothing);
    expect(_y(tester, 'c'), cBefore - 40);
  });

  // Owner 2026-12-04: leaving starts fast and slows in (no slow start then a
  // snap, which reads as a spring).
  testWidgets('a removed item closes fast at first, then slows to a stop', (tester) async {
    await tester.pumpWidget(_app(['a', 'b', 'c']));
    final cBefore = _y(tester, 'c');
    await tester.pumpWidget(_app(['a', 'c']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80)); // a quarter of the way
    final early = cBefore - _y(tester, 'c');
    expect(early, greaterThan(20), reason: 'over half the room closed in the first quarter');
    await tester.pump(const Duration(milliseconds: 160)); // three quarters
    final late = cBefore - _y(tester, 'c');
    expect(40 - late, lessThan(4), reason: 'the last quarter only settles');
    await tester.pumpAndSettle();
    expect(_y(tester, 'c'), cBefore - 40);
  });

  testWidgets('reordered items glide from where they were to where they now are', (tester) async {
    await tester.pumpWidget(_app(['a', 'b', 'c']));
    final aStart = _y(tester, 'a');
    final cStart = _y(tester, 'c');
    await tester.pumpWidget(_app(['c', 'b', 'a']));
    await tester.pump(); // first frame of the move: still where they were, no jump
    expect(_y(tester, 'a'), moreOrLessEquals(aStart));
    expect(_y(tester, 'c'), moreOrLessEquals(cStart));
    await tester.pump(const Duration(milliseconds: 120));
    expect(_y(tester, 'a'), inExclusiveRange(aStart, cStart));
    expect(_y(tester, 'c'), inExclusiveRange(aStart, cStart));
    await tester.pumpAndSettle();
    expect(_y(tester, 'a'), moreOrLessEquals(cStart));
    expect(_y(tester, 'c'), moreOrLessEquals(aStart));
  });

  testWidgets('with reduce motion, changes land at once', (tester) async {
    await tester.pumpWidget(_app(['a', 'b', 'c'], reduceMotion: true));
    final aStart = _y(tester, 'a');
    final cStart = _y(tester, 'c');
    await tester.pumpWidget(_app(['c', 'a'], reduceMotion: true));
    await tester.pump();
    expect(find.text('b'), findsNothing);
    expect(_y(tester, 'c'), moreOrLessEquals(aStart));
    expect(_y(tester, 'a'), moreOrLessEquals(aStart + 40));
    expect(cStart, isNot(aStart));
  });

  testWidgets('an item removed and put back (Undo) comes back in place', (tester) async {
    await tester.pumpWidget(_app(['a', 'b', 'c']));
    final bStart = _y(tester, 'b');
    await tester.pumpWidget(_app(['a', 'c']));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpWidget(_app(['a', 'b', 'c']));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);
    expect(_y(tester, 'b'), moreOrLessEquals(bStart));
  });

  // cascadeIn (owner 2026-12-08): the rows it first opens with settle in
  // one after another (fade and a small rise), with no change in height.
  group('cascadeIn', () {
    Widget app(List<String> ids, {bool on = true, bool reduce = false}) => MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Scaffold(
              body: AnimatedKeyedColumn(cascadeIn: on, children: [for (final id in ids) _row(id)]),
            ),
          ),
        );
    double opacity(WidgetTester t, String id) => t
        .widget<FadeTransition>(find
            .ancestor(of: find.text(id), matching: find.byType(FadeTransition))
            .first)
        .opacity
        .value;

    testWidgets('first rows settle in, the later ones a little after, heights untouched', (t) async {
      await t.pumpWidget(app(['a', 'b', 'c']));
      expect(find.byType(SettleIn), findsNWidgets(3));
      expect(t.getSize(find.byKey(const ValueKey('c'))).height, 40, reason: 'no growing');
      await t.pump(const Duration(milliseconds: 120));
      expect(opacity(t, 'a'), greaterThan(opacity(t, 'c')), reason: 'one after another');
      await t.pumpAndSettle();
      expect(opacity(t, 'c'), 1);
    });

    // cascadeStep (owner 2026-12-07, expenses): a short pause, then each
    // row starts only after the one before it has begun.
    testWidgets('with a step: a pause, then strictly one after another', (t) async {
      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: AnimatedKeyedColumn(
            cascadeIn: true,
            cascadeDelay: const Duration(milliseconds: 150),
            cascadeStep: const Duration(milliseconds: 90),
            children: [for (final id in ['a', 'b', 'c']) _row(id)],
          ),
        ),
      ));
      await t.pump(const Duration(milliseconds: 100));
      expect(opacity(t, 'a'), 0, reason: 'still the pause');
      await t.pump(const Duration(milliseconds: 100)); // 200ms
      expect(opacity(t, 'a'), greaterThan(0));
      expect(opacity(t, 'b'), 0, reason: 'b starts at 240ms');
      expect(opacity(t, 'c'), 0, reason: 'c starts at 330ms');
      await t.pumpAndSettle();
      expect(opacity(t, 'c'), 1);
    });

    testWidgets('with a step under reduce motion: at rest at once', (t) async {
      await t.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: AnimatedKeyedColumn(
              cascadeIn: true,
              cascadeDelay: const Duration(milliseconds: 150),
              cascadeStep: const Duration(milliseconds: 90),
              children: [for (final id in ['a', 'b']) _row(id)],
            ),
          ),
        ),
      ));
      await t.pump();
      expect(opacity(t, 'b'), 1);
    });

    testWidgets('a row added later grows open as before, no settle', (t) async {
      await t.pumpWidget(app(['a']));
      await t.pumpAndSettle();
      await t.pumpWidget(app(['a', 'b']));
      expect(find.ancestor(of: find.text('b'), matching: find.byType(SettleIn)), findsNothing);
    });

    testWidgets('off by default', (t) async {
      await t.pumpWidget(_app(['a', 'b']));
      expect(find.byType(SettleIn), findsNothing);
    });

    testWidgets('reduce motion: everything at rest at once', (t) async {
      await t.pumpWidget(app(['a', 'b'], reduce: true));
      await t.pump();
      expect(opacity(t, 'b'), 1);
    });
  });
}
