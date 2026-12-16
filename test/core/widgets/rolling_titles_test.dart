import 'package:attune/core/widgets/rolling_titles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, double position) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 200,
          child: RollingTitles(
            titles: const ['One', 'Two', 'Three'],
            position: position,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('at a whole step: only that title, in place', (tester) async {
    await _pump(tester, 1);
    expect(find.text('Two'), findsOneWidget);
    expect(find.text('One'), findsNothing);
    expect(find.text('Three'), findsNothing);
  });

  testWidgets('between steps: the leaving one rises out, the next rises in', (
    tester,
  ) async {
    await _pump(tester, 0.25);
    final one = tester.getCenter(find.text('One'));
    final two = tester.getCenter(find.text('Two'));
    // 18 a step: One is 4.5 above its place, Two 13.5 below its own.
    expect(two.dy - one.dy, closeTo(18, 0.01));
    final opacities =
        tester
            .widgetList<Opacity>(find.byType(Opacity))
            .map((o) => o.opacity)
            .toList();
    expect(opacities, containsAll([0.75, 0.25]));
  });

  testWidgets('reduce motion: no movement, one title at a time', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _pump(tester, 0.25);
    final one = tester.getCenter(find.text('One'));
    final two = tester.getCenter(find.text('Two'));
    expect(one.dy, two.dy);
    final shown = tester
        .widgetList<Opacity>(find.byType(Opacity))
        .where((o) => o.opacity > 0);
    expect(shown, hasLength(1));
  });
}
