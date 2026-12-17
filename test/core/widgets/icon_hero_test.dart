// Owner 2026-12-16: the intro's big icon flies into the quiz header's
// top-left icon (and back on close). Opt-in through a hero tag on the two
// shared widgets; without one they are unchanged. Reduce motion: no flight.
import 'package:attune/core/intro/presentation/widgets/intro_brief_layout.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _tag = 'quiz-icon-conflict';

Widget _intro({String? tag}) => Scaffold(
  body: IntroBriefLayout(
    icon: Icons.handshake_outlined,
    title: 'Conflict style',
    subtitle: '18 questions',
    paragraph: 'Words.',
    iconHeroTag: tag,
  ),
);

Widget _header({String? tag}) => Scaffold(
  body: Align(
    alignment: Alignment.topLeft,
    child: InfoRowWidget(
      title: 'Conflict style',
      subtitle: 'About',
      icon: Icons.handshake_outlined,
      iconSize: 40,
      showAvatar: false,
      disableTrailing: true,
      iconHeroTag: tag,
    ),
  ),
);

Future<void> _app(WidgetTester t, Widget home, {bool reduceMotion = false}) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  if (reduceMotion) {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  return t.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: home),
    ),
  );
}

void main() {
  testWidgets('without a tag neither widget adds a Hero', (t) async {
    await _app(
      t,
      Column(
        children: [
          Expanded(child: _intro()),
          SizedBox(height: 120, child: _header()),
        ],
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(Hero), findsNothing);
  });

  testWidgets('the intro icon flies into the header icon, shrinking', (
    t,
  ) async {
    await _app(t, _intro(tag: _tag));
    await t.pump(const Duration(seconds: 1));
    final nav = t.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(builder: (_) => _header(tag: _tag)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    // Mid-flight: one icon on its way, between the two sizes.
    final flying = t.getSize(
      find.ancestor(
        of: find.byIcon(Icons.handshake_outlined),
        matching: find.byType(FittedBox),
      ),
    );
    expect(flying.height, greaterThan(40));
    expect(flying.height, lessThan(80));
    await t.pumpAndSettle();
    expect(find.byType(FittedBox), findsNothing);
    expect(t.getSize(find.byIcon(Icons.handshake_outlined)).height, 40);
  });

  testWidgets('reduce motion: no flight', (t) async {
    await _app(t, _intro(tag: _tag), reduceMotion: true);
    await t.pump();
    expect(find.byType(Hero), findsNothing);
  });
}
