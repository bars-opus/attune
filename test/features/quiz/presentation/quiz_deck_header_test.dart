// Owner 2026-12-16: under each quiz's title, a two-line explanation of the
// quiz instead of "Question 1 of 18"; at the far right a plain "1/18" that
// rolls to the next number when the card changes.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/attachment_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/conflict_style_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_entry_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_likert_scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(WidgetTester t, Widget screen, {bool settle = true}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentUserIdProvider.overrideWithValue('user-ama'),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen),
      ),
    ),
  );
  // The intro's ring loops, so it never settles.
  settle ? await t.pumpAndSettle() : await t.pump(const Duration(seconds: 1));
}

Finder _count(int current, int total) => find.byWidgetPredicate(
  (w) => w is QuizCount && w.current == current && w.total == total,
);

void main() {
  for (final (screen, total, about) in [
    (
      const AttachmentQuizScreen(quizType: 'attachment') as Widget,
      25,
      'How you feel about closeness, distance and reassurance with a partner.',
    ),
    (
      const CommunicationStyleQuizScreen() as Widget,
      20,
      'How you say what you need, and how you listen when it matters.',
    ),
    (
      const ConflictStyleQuizScreen() as Widget,
      18,
      'What you tend to do when the two of you disagree about something.',
    ),
  ]) {
    testWidgets('$total questions: the explanation and 1/$total', (t) async {
      await _open(t, screen);
      expect(find.text(about), findsOneWidget);
      // Reads larger than an ordinary step subtitle (12).
      expect(t.widget<Text>(find.text(about)).style?.fontSize, 14);
      expect(find.textContaining('Question 1 of'), findsNothing);
      expect(_count(1, total), findsOneWidget);
      // The count sits to the right of the explanation.
      expect(
        t.getCenter(_count(1, total)).dx,
        greaterThan(t.getRect(find.text(about)).right),
      );
    });
  }

  // Owner 2026-12-16: the intro's icon flies into the header's icon, so
  // each intro and its quiz header carry the same hero tag.
  for (final (type, screen) in [
    ('attachment', const AttachmentQuizScreen(quizType: 'attachment') as Widget),
    ('communication', const CommunicationStyleQuizScreen() as Widget),
    ('conflict', const ConflictStyleQuizScreen() as Widget),
  ]) {
    testWidgets('$type: the intro icon and the header icon share a hero', (
      t,
    ) async {
      Finder hero() => find.byWidgetPredicate(
        (w) => w is Hero && w.tag == 'quiz-icon-$type',
      );
      await _open(t, QuizEntryScreen(quizType: type), settle: false);
      expect(hero(), findsOneWidget);
      await _open(t, screen);
      expect(hero(), findsOneWidget);
    });
  }

  testWidgets('the count rolls to 2 when the card changes', (t) async {
    await _open(t, const ConflictStyleQuizScreen());
    final point = find.descendant(
      of: find.byType(QuizLikertScale),
      matching: find.text('4'),
    );
    await t.ensureVisible(point);
    await t.pumpAndSettle();
    await t.tap(point);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Next'));
    await t.pumpAndSettle();
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(_count(2, 18), findsOneWidget);
    final roller = t.widget<AnimatedRollingCounter>(
      find.descendant(
        of: _count(2, 18),
        matching: find.byType(AnimatedRollingCounter),
      ),
    );
    expect(roller.count, 2);
    expect(roller.suffix, '/18');
  });

  testWidgets('screen readers hear the full position', (t) async {
    final handle = t.ensureSemantics();
    await _open(t, const ConflictStyleQuizScreen());
    expect(find.bySemanticsLabel('Question 1 of 18'), findsOneWidget);
    handle.dispose();
  });
}
