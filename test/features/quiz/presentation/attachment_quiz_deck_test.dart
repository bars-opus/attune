// Owner 2026-12-16: Know yourself's attachment quiz is one question per card
// (Ask 2's deck), each with a Read more story so people understand the
// statement. The 1-7 agree scale and the scoring stay as they were.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:convert';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/quiz/data/attachment_questions.dart';
import 'package:attune/features/quiz/presentation/screens/attachment_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_likert_scale.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Future<void> _open(WidgetTester t, [Map<String, Object> stored = const {}]) async {
  // A phone, as the deck is laid out for (the test default is 800x600).
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
              home: AttachmentQuizScreen(quizType: 'attachment'),
            ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _answer(WidgetTester t, int value) async {
  final point = find.descendant(
    of: find.byType(QuizLikertScale),
    matching: find.text('$value'),
  );
  await t.ensureVisible(point);
  await t.pumpAndSettle();
  await t.tap(point);
  await t.pumpAndSettle();
}

void main() {
  final questions = AttachmentQuestions.getAllQuestions();

  testWidgets('one question per card, with Read more and the 1-7 scale', (
    t,
  ) async {
    await _open(t);
    expect(_at(1, 25), findsOneWidget);
    expect(find.text(questions[0].textFor(_en)), findsOneWidget);
    expect(find.text(questions[1].textFor(_en)), findsNothing);
    expect(find.text('Read more'), findsOneWidget);
    expect(find.textContaining('Strongly disagree'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(QuizLikertScale), matching: find.text('7')),
      findsOneWidget,
    );
  });

  testWidgets('Next waits for an answer; Back keeps it', (t) async {
    await _open(t);
    expect(find.text('Next'), findsOneWidget);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(_at(1, 25), findsOneWidget);

    await _answer(t, 6);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(_at(2, 25), findsOneWidget);
    expect(find.text(questions[1].textFor(_en)), findsOneWidget);

    await t.tap(find.text('Back'));
    await t.pumpAndSettle();
    expect(_at(1, 25), findsOneWidget);
    final scale = t.widget<QuizLikertScale>(find.byType(QuizLikertScale));
    expect(scale.value, 6);
  });

  testWidgets('Continue opens the first question not yet answered', (t) async {
    await _open(t, {
      'quiz_progress_attachment': jsonEncode({
        'quizType': 'attachment',
        'currentScreen': 1,
        'answers': {for (var i = 0; i < 7; i++) '$i': 4},
        'lastUpdated': DateTime.utc(2026, 12, 16).toIso8601String(),
      }),
    });
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(_at(8, 25), findsOneWidget);
  });

  test('every statement has a Read more that describes the situation only', () {
    final banned = RegExp(
      r'\b(secure|insecure|anxious|avoidant|fearful|attachment|healthy|unhealthy|should)\b',
      caseSensitive: false,
    );
    for (final q in questions) {
      final d = q.descriptionFor?.call(_en);
      expect(d, isNotNull, reason: q.textFor(_en));
      expect(d!.trim().split(RegExp(r'\s+')).length, greaterThan(15), reason: q.textFor(_en));
      expect(banned.hasMatch(d), isFalse, reason: '${q.textFor(_en)}: $d');
    }
  });

  testWidgets('a small phone at twice the text size: no overflow', (t) async {
    t.view.physicalSize = const Size(375, 667);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
                builder:
                    (context, child) => MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: const TextScaler.linear(2)),
                      child: child!,
                    ),
                home: const AttachmentQuizScreen(quizType: 'attachment'),
              ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await _answer(t, 7);
    await t.ensureVisible(find.text('Next'));
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(_at(2, 25), findsOneWidget);
  });
}

/// Which question the card is on: the header's count (was the subtitle
/// "Question n of N" before 2026-12-16).
Finder _at(int current, int total) => find.byWidgetPredicate(
  (w) => w is QuizCount && w.current == current && w.total == total,
);
