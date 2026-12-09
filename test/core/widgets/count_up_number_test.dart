import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/core/widgets/count_up_number.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: Builder(
    builder:
        (c) => MediaQuery(
          data: MediaQuery.of(c).copyWith(disableAnimations: reduceMotion),
          child: Scaffold(body: Center(child: child)),
        ),
  ),
);

int _shown(WidgetTester t) =>
    t.widget<AnimatedRollingCounter>(find.byType(AnimatedRollingCounter)).count;

void main() {
  testWidgets('counts 0, 1, 2 … up to the number, every step shown', (t) async {
    await t.pumpWidget(_host(const CountUpNumber(count: 24)));
    expect(_shown(t), 0);

    final seen = <int>{_shown(t)};
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(milliseconds: 16));
      seen.add(_shown(t));
    }
    expect(seen, containsAll(List.generate(25, (i) => i)));
    await t.pumpAndSettle();
    expect(find.text('24'), findsOneWidget);
  });

  testWidgets('a big number still arrives in the same time', (t) async {
    await t.pumpWidget(_host(const CountUpNumber(count: 1626)));
    await t.pump(const Duration(milliseconds: 700));
    expect(_shown(t), inExclusiveRange(0, 1626));
    await t.pumpAndSettle();
    expect(find.text('1626'), findsOneWidget);
  });

  testWidgets('passes the format through', (t) async {
    await t.pumpWidget(_host(CountUpNumber(count: 1626, format: (n) => 'n$n')));
    await t.pumpAndSettle();
    expect(find.text('n1626'), findsOneWidget);
  });

  testWidgets('a new number counts on from where it is, not from 0', (t) async {
    await t.pumpWidget(_host(const CountUpNumber(count: 24)));
    await t.pumpAndSettle();
    await t.pumpWidget(_host(const CountUpNumber(count: 30)));
    await t.pump(const Duration(milliseconds: 16));
    expect(_shown(t), greaterThanOrEqualTo(24));
    await t.pumpAndSettle();
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('Reduce Motion: the number at once', (t) async {
    await t.pumpWidget(
      _host(const CountUpNumber(count: 24), reduceMotion: true),
    );
    expect(find.text('24'), findsOneWidget);
    expect(t.binding.transientCallbackCount, 0);
  });

  testWidgets('screen readers hear only the final number', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_host(const CountUpNumber(count: 24)));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('24'), findsOneWidget);
    await t.pumpAndSettle();
    handle.dispose();
  });
}
