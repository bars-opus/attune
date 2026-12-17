// Owner 2026-12-17: after a quiz, "Analysing your answers..." shows on the
// glow page's backdrop with the shape that morphs between a circle and a
// box (AnimatedCircle), not the old green circle; the result then fades
// in. The same for every quiz.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/animated_circle.dart';
import 'package:attune/core/widgets/glow_sheet_scroll.dart';
import 'package:attune/features/quiz/presentation/quiz_result_route.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_processing_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget _app(Widget child, {ThemeData? theme}) => ProviderScope(
  child: ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme, home: child),
  ),
);

const _view = QuizProcessingView(
  caption: 'Understanding how you show up in relationships',
  semanticsLabel: 'Saving your result',
);

LinearGradient _backdrop(WidgetTester t) {
  final box = t.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(QuizProcessingView),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as BoxDecoration).gradient! as LinearGradient;
}

void main() {
  testWidgets('the morphing shape, not the green circle', (t) async {
    await t.pumpWidget(_app(_view));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(AnimatedCircle), findsOneWidget);
    final circles = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
    );
    expect(circles, findsNothing);
    expect(find.text('Analysing your answers...'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the dark green glow behind it, in $mode (owner 2026-12-17)',
        (t) async {
      await t.pumpWidget(
        _app(
          _view,
          theme:
              mode == ThemeMode.dark
                  ? AppTheme.darkTheme
                  : AppTheme.lightTheme,
        ),
      );
      await t.pump(const Duration(milliseconds: 500));
      const p = GlowPalette.darkPalette;
      expect(_backdrop(t).colors, [p.ink, p.inkLow, p.glow]);
      expect(
        t.widget<Text>(find.text('Analysing your answers...')).style!.color,
        p.text,
      );
    });
  }

  testWidgets('love language shows it while saving, as the other quizzes do', (
    t,
  ) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder:
              (_, __) => LoveLanguageQuizScreen(
                save: (r) => Future<void>.delayed(const Duration(seconds: 1)),
                onSaved: (_) {},
              ),
        ),
      ],
    );
    await t.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('loving-words-aLot')));
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pump();
    expect(find.byType(QuizProcessingView), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.byType(QuizProcessingView), findsNothing);
  });

  test('just after a quiz the result fades in; opened later, a usual page', () {
    const child = SizedBox();
    final fresh = quizResultPage(
      key: const ValueKey('a'),
      name: 'r',
      reveal: true,
      child: child,
    );
    expect(fresh, isA<CustomTransitionPage<void>>());
    final later = quizResultPage(
      key: const ValueKey('b'),
      name: 'r',
      reveal: false,
      child: child,
    );
    expect(later, isA<MaterialPage<void>>());
  });

  test('the page keeps its route name, so Close leaves the quiz flow '
      '(owner 2026-12-17)', () {
    for (final reveal in [true, false]) {
      final page = quizResultPage(
        key: const ValueKey('a'),
        name: 'attachmentQuizResult',
        reveal: reveal,
        child: const SizedBox(),
      );
      expect(page.name, 'attachmentQuizResult');
    }
  });
}
