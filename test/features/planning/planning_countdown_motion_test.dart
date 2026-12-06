// The countdown animates in (owner 2026-12-06): the bars rise left to
// right, the days gone light up one after another and the percent counts
// up; a new day lights only the new bar. Reduce motion: all at once.
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _panel({int lit = 4, int total = 8, bool reduce = false}) => MaterialApp(
  theme: ThemeData(useMaterial3: true),
  home: MediaQuery(
    data: MediaQueryData(size: const Size(400, 800), disableAnimations: reduce),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: PlanningCountdownPanel(
          title: 'Lisbon',
          chip: '4 days to go',
          lit: lit,
          total: total,
          semanticsLabel: 'Lisbon, 4 days to go',
        ),
      ),
    ),
  ),
);

Finder _line(int i) => find.byKey(ValueKey('countdown-line-$i'));
Color _color(WidgetTester t, int i) => (t.widget<Container>(_line(i)).decoration! as BoxDecoration).color!;
double _height(WidgetTester t, int i) => t.getSize(_line(i)).height;

void main() {
  testWidgets('the bars rise in, left first, and settle at full height', (t) async {
    await t.pumpWidget(_panel());
    await t.pump(const Duration(milliseconds: 60));
    expect(_height(t, 0), lessThan(PlanningCountdownLinesBar.height));
    expect(_height(t, 0), greaterThanOrEqualTo(_height(t, 7)), reason: 'left rises first');
    await t.pumpAndSettle();
    for (var i = 0; i < 8; i++) {
      expect(_height(t, i), PlanningCountdownLinesBar.height);
    }
  });

  testWidgets('the days gone light up one after another', (t) async {
    await t.pumpWidget(_panel());
    await t.pumpAndSettle();
    final lit = _color(t, 0);
    final unlit = _color(t, 7);
    expect(lit, isNot(unlit));
    // From the start again: early on the first bar is lit before the fourth.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_panel());
    await t.pump(const Duration(milliseconds: 500));
    expect(_color(t, 0), isNot(_color(t, 3)), reason: 'one after another');
    await t.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      expect(_color(t, i), lit);
    }
    for (var i = 4; i < 8; i++) {
      expect(_color(t, i), unlit);
    }
  });

  testWidgets('the percent rolls up from zero with the bars, then reads as text', (t) async {
    await t.pumpWidget(_panel());
    final counter = t.widget<AnimatedRollingCounter>(find.byType(AnimatedRollingCounter));
    expect(counter.count, 50);
    expect(counter.fromZero, isTrue);
    expect(counter.duration, PlanningCountdownLinesBar.introDuration);
    await t.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('a new day lights only the new bar', (t) async {
    await t.pumpWidget(_panel());
    await t.pumpAndSettle();
    final lit = _color(t, 0);
    await t.pumpWidget(_panel(lit: 5));
    await t.pump(const Duration(milliseconds: 16));
    expect(_color(t, 0), lit, reason: 'the days already gone stay lit');
    expect(_height(t, 0), PlanningCountdownLinesBar.height, reason: 'no second rise');
    await t.pumpAndSettle();
    expect(_color(t, 4), lit);
  });

  testWidgets('a new date (more or fewer days): the bars settle into their new count', (t) async {
    await t.pumpWidget(_panel());
    await t.pumpAndSettle();
    await t.pumpWidget(_panel(total: 12));
    await t.pump(const Duration(milliseconds: 16));
    expect(find.byKey(const ValueKey('countdown-line-11')), findsOneWidget);
    expect(_height(t, 0), lessThan(PlanningCountdownLinesBar.height), reason: 'settling');
    await t.pumpAndSettle();
    expect(_height(t, 11), PlanningCountdownLinesBar.height);
  });

  testWidgets('reduce motion: everything in place on the first frame', (t) async {
    await t.pumpWidget(_panel(reduce: true));
    expect(_height(t, 0), PlanningCountdownLinesBar.height);
    expect(_color(t, 3), isNot(_color(t, 4)));
    expect(find.text('50%'), findsOneWidget);
  });
}
