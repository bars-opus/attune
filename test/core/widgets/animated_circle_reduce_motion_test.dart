// Owner 2026-12-16 (Dating intro): the intro's circle breathes forever; with
// reduce motion it holds still, as the quiz loader does.
import 'package:attune/core/widgets/animated_circle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app() => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder:
      (_, __) => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AnimatedCircle(animateSize: true, animateShape: true),
          ),
        ),
      ),
);

void main() {
  testWidgets('reduce motion: the circle holds still', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(_app());
    await t.pumpAndSettle();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('without reduce motion it still breathes', (t) async {
    await t.pumpWidget(_app());
    await t.pump(const Duration(milliseconds: 500));
    expect(t.binding.hasScheduledFrame, isTrue);
  });
}
