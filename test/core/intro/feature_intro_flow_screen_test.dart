import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/core/intro/presentation/screens/feature_intro_flow_screen.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/rolling_titles.dart';

class _FakeDocs implements DocumentationModule {
  @override
  String get id => 'fakeFeature';

  @override
  IconData get icon => Icons.star;

  @override
  int get order => 1;

  @override
  String getTitle(BuildContext context) => 'Fake Feature';

  @override
  String getSubtitle(BuildContext context) => 'A feature for testing';

  @override
  List<ManualSection> getSections(BuildContext context) => [
        ManualSection(
          id: 'fake_section',
          title: 'Fake Section',
          icon: Icons.info,
          category: 'Fake Feature',
          order: 1,
          contents: [
            ManualContent(
              id: 'fake_content',
              title: 'Fake content title',
              content: 'Fake content body',
              type: ManualContentType.text,
              order: 1,
            ),
          ],
        ),
      ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
        const FAQModel(
          id: 'fake_faq',
          question: 'Is this a real FAQ?',
          answer: 'No, it is a fake one for testing.',
          category: 'Fake Feature',
          order: 1,
        ),
      ];
}

void main() {
  Widget buildTestable({required VoidCallback onComplete}) {
    return MaterialApp(
      home: ScreenUtilInit(
        designSize: const Size(800, 600),
        builder: (_, __) => FeatureIntroFlowScreen(
          module: _FakeDocs(),
          briefParagraph: 'This is the brief intro paragraph.',
          launchLabel: 'Get started',
          onComplete: onComplete,
        ),
      ),
    );
  }

  testWidgets('starts on page 1 with brief intro content, no Back control', (tester) async {
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Welcome\nTo Fake Feature'), findsOneWidget);
    expect(find.text('This is the brief intro paragraph.'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
  });

  testWidgets('Continue advances page 1 to page 2 (documentation)', (tester) async {
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    // AppButton wraps its content in a 500ms AnimatedScaleFade entrance
    // animation; settle it before interacting, and again after each tap —
    // otherwise flutter_test's hit-test pre-check on the still-animating
    // button (and the PageView scroll animation) can misfire as a false
    // positive, or the tap can land before the button's final position.
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Fake content title'), findsOneWidget);
  });

  testWidgets('Continue advances page 2 to page 3 (FAQ)', (tester) async {
    // Forward-only since de817695's redesign: the Back control was
    // replaced by the progress bar, so this covers the advance and the
    // absence of a way back, rather than a return trip.
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Is this a real FAQ?'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
  });

  testWidgets('final CTA on page 3 calls onComplete', (tester) async {
    var completed = false;
    await tester.pumpWidget(buildTestable(onComplete: () => completed = true));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Get started'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(completed, isTrue);
  });

  testWidgets('Skip on page 1 calls onComplete immediately', (tester) async {
    var completed = false;
    await tester.pumpWidget(buildTestable(onComplete: () => completed = true));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Skip intro'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(completed, isTrue);
  });

  // Owner 2026-12-16: a close at the top that leaves the intro, and the
  // platform's back arrow beside the bottom button.
  Widget pushed({TargetPlatform? platform}) => MaterialApp(
    theme: ThemeData(platform: platform),
    home: ScreenUtilInit(
      designSize: const Size(800, 600),
      builder:
          (_, __) => Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder:
                                (_) => FeatureIntroFlowScreen(
                                  module: _FakeDocs(),
                                  briefParagraph: 'Brief.',
                                  launchLabel: 'Get started',
                                  onComplete: () {},
                                ),
                          ),
                        ),
                    child: const Text('open'),
                  ),
                ),
          ),
    ),
  );

  Future<void> continueOnce(WidgetTester tester) async {
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('a close at the top leaves the intro', (tester) async {
    await tester.pumpWidget(pushed());
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CircleCloseButton), findsOneWidget);
    expect(find.byType(CircleBackButton), findsNothing);
    await tester.tap(find.byType(CircleCloseButton));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(FeatureIntroFlowScreen), findsNothing);
  });

  for (final (platform, icon) in [
    (TargetPlatform.iOS, Icons.arrow_back_ios_new),
    (TargetPlatform.android, Icons.arrow_back),
  ]) {
    testWidgets('the bottom back is the ${platform.name} arrow and goes '
        'back a page', (tester) async {
      await tester.pumpWidget(pushed(platform: platform));
      await tester.tap(find.text('open'));
      await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
      await continueOnce(tester);
      final back = find.byType(CircleBackButton);
      expect(back, findsOneWidget);
      expect(
        find.descendant(of: back, matching: find.byIcon(icon)),
        findsOneWidget,
      );
      // Beside the bottom button, not in the bar.
      expect(
        tester.getCenter(back).dy,
        closeTo(tester.getCenter(find.text('Continue')).dy, 30),
      );
      await tester.tap(back);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(FeatureIntroFlowScreen), findsOneWidget);
      expect(find.text('Brief.'), findsOneWidget);
    });
  }

  // Owner 2026-12-16: the pages glide like the stepped sheet's: quick off
  // the mark, a long soft landing (650 ms, easeOutQuart). Reduce motion:
  // they jump.
  double page(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!.page!;

  testWidgets('the page switch glides over 650 ms', (tester) async {
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    // easeOutQuart at 250/650: well past half, not there yet.
    expect(page(tester), greaterThan(0.75));
    expect(page(tester), lessThan(0.99));
    await tester.pump(const Duration(milliseconds: 420));
    expect(page(tester), 1.0);
  });

  testWidgets('reduce motion: the page jumps', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump();
    expect(page(tester), 1.0);
  });

  // Owner 2026-12-16: "Welcome To …" as "Ready to meet someone?": 34, bold.
  testWidgets('the welcome heading is 34 and bold', (tester) async {
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    await tester.pump(const Duration(milliseconds: 600));
    final title = tester.widget<Text>(find.text('Welcome\nTo Fake Feature'));
    expect(title.style?.fontSize, 34);
    expect(title.style?.fontWeight, FontWeight.bold);
  });

  // Owner 2026-12-16: the bar's "Docs" / "FAQs" roll over with the page,
  // as the stepped sheets' titles do (the one shared RollingTitles).
  testWidgets('the bar title rolls with the page', (tester) async {
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(RollingTitles), findsOneWidget);
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // Mid-roll: Docs on its way out, FAQs on its way in, apart.
    final docs = tester.getCenter(find.text('Docs'));
    final faqs = tester.getCenter(find.text('FAQs'));
    expect(docs.dy, isNot(faqs.dy));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Docs'), findsNothing);
    expect(find.text('FAQs'), findsOneWidget);
  });

  // Owner 2026-12-16: the pages slide sideways.
  testWidgets('the pages slide horizontally', (tester) async {
    await tester.pumpWidget(buildTestable(onComplete: () {}));
    expect(
      tester.widget<PageView>(find.byType(PageView)).scrollDirection,
      Axis.horizontal,
    );
  });
}
