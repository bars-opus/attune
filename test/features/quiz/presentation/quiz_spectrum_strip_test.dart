import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Animation<double> a) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
        home: Scaffold(
          body: QuizSpectrumStrip(
            animation: a,
            items: const [
              QuizSpectrumItem(label: 'Secure', value: 80, main: true),
              QuizSpectrumItem(label: 'Anxious', value: 40),
              QuizSpectrumItem(label: 'Avoidant', value: 0),
            ],
          ),
        ),
      ),
    );

double _h(WidgetTester t, String label) =>
    t.getSize(find.byKey(ValueKey('spectrum-bar-$label'))).height;

void main() {
  testWidgets('each bar stands as tall as its share; the main one is green',
      (t) async {
    await t.pumpWidget(_host(const AlwaysStoppedAnimation(1)));
    // Above the small stub every bar has, height follows the share.
    expect(_h(t, 'Secure') - 6, closeTo(2 * (_h(t, 'Anxious') - 6), 1));
    // Even 0% keeps a small stub, so every style is still visible.
    expect(_h(t, 'Avoidant'), greaterThan(0));
    final main = t.widget<DecoratedBox>(
      find.byKey(const ValueKey('spectrum-bar-Secure')),
    );
    final other = t.widget<DecoratedBox>(
      find.byKey(const ValueKey('spectrum-bar-Anxious')),
    );
    expect((main.decoration as BoxDecoration).color, quizGreen);
    expect((other.decoration as BoxDecoration).color, isNot(quizGreen));
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Secure'), findsOneWidget);
  });

  testWidgets('the bars grow with the reveal', (t) async {
    final c = AnimationController(vsync: const TestVSync());
    addTearDown(c.dispose);
    await t.pumpWidget(_host(c));
    final small = _h(t, 'Secure');
    c.value = 1;
    await t.pump();
    expect(_h(t, 'Secure'), greaterThan(small));
  });

  testWidgets('screen readers hear each style with its share', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_host(const AlwaysStoppedAnimation(1)));
    expect(find.bySemanticsLabel('Secure, 80%'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the bars stand a little taller', (t) async {
    await t.pumpWidget(_host(const AlwaysStoppedAnimation(1)));
    expect(_h(t, 'Secure') - 6, closeTo((160 - 6) * 0.8, 1));
  });

  testWidgets('the bars come in one after another, left to right', (t) async {
    final c = AnimationController(vsync: const TestVSync());
    addTearDown(c.dispose);
    await t.pumpWidget(_host(c));
    c.value = 0.3;
    await t.pump();
    // The first bar is on its way before the second has started.
    expect(_h(t, 'Secure'), greaterThan(6.5));
    expect(_h(t, 'Anxious'), closeTo(6, 0.5));
    c.value = 1;
    await t.pump();
    expect(_h(t, 'Anxious') - 6, closeTo((160 - 6) * 0.4, 1));
  });

  // Owner 2026-12-17: a label on two lines must not lift its bar.
  testWidgets('every bar stands on the same line, whatever its label',
      (t) async {
    await t.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
          home: Scaffold(
            body: QuizSpectrumStrip(
              animation: AlwaysStoppedAnimation(1),
              items: [
                QuizSpectrumItem(label: 'Collaborating', value: 92, main: true),
                QuizSpectrumItem(label: 'Avoiding', value: 71),
                QuizSpectrumItem(label: 'Accommodating', value: 56),
                QuizSpectrumItem(label: 'Two whole words here', value: 40),
                QuizSpectrumItem(label: 'Calm', value: 30),
              ],
            ),
          ),
        ),
      ),
    );
    double bottom(String l) =>
        t.getBottomLeft(find.byKey(ValueKey('spectrum-bar-$l'))).dy;
    for (final l in ['Avoiding', 'Accommodating', 'Two whole words here', 'Calm']) {
      expect(bottom(l), closeTo(bottom('Collaborating'), 0.5), reason: l);
    }
  });
}
