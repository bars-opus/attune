// Owner 2026-12-16: Communication style and Conflict style use the same
// one-question card as the attachment quiz, each statement with a Read
// more story. Scoring and the 1-7 agree scale are unchanged.
import 'dart:convert';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/quiz/data/communication_style_questions.dart';
import 'package:attune/features/quiz/data/conflict_style_questions.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/screens/conflict_style_quiz_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_likert_scale.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(
  WidgetTester t,
  Widget screen, [
  Map<String, Object> stored = const {},
]) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentUserIdProvider.overrideWithValue('user-ama'),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(home: screen),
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

Future<void> _tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text));
  await t.pumpAndSettle();
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

void _situationOnly(List<QuestionData> questions, RegExp styleWords) {
  final banned = RegExp(r'\b(healthy|unhealthy|should|better|worse)\b',
      caseSensitive: false);
  for (final q in questions) {
    final d = q.description;
    expect(d, isNotNull, reason: q.text);
    expect(d!.trim().split(RegExp(r'\s+')).length, greaterThan(15),
        reason: q.text);
    expect(banned.hasMatch(d), isFalse, reason: '${q.text}: $d');
    expect(styleWords.hasMatch(d), isFalse, reason: '${q.text}: $d');
  }
}

void main() {
  for (final (name, screen, total, key, questions) in [
    (
      'Communication style',
      const CommunicationStyleQuizScreen() as Widget,
      20,
      'communication_style_quiz_progress_${CommunicationStyleQuestions.instrumentVersion}_user-ama',
      CommunicationStyleQuestions.getAllQuestions(),
    ),
    (
      'Conflict style',
      const ConflictStyleQuizScreen() as Widget,
      18,
      'conflict_style_quiz_progress_${ConflictStyleQuestions.instrumentVersion}_user-ama',
      ConflictStyleQuestions.getAllQuestions(),
    ),
  ]) {
    group(name, () {
      testWidgets('one question per card, with Read more and the 1-7 scale',
          (t) async {
        await _open(t, screen);
        expect(find.text(name), findsOneWidget);
        expect(_at(1, total), findsOneWidget);
        expect(find.text(questions[0].text), findsOneWidget);
        expect(find.text(questions[1].text), findsNothing);
        expect(find.text('Read more'), findsOneWidget);
        expect(find.textContaining('Strongly disagree'), findsOneWidget);
      });

      testWidgets('Next waits for an answer; Back keeps it', (t) async {
        await _open(t, screen);
        await _tapText(t, 'Next');
        expect(_at(1, total), findsOneWidget);
        await _answer(t, 5);
        await _tapText(t, 'Next');
        expect(_at(2, total), findsOneWidget);
        await _tapText(t, 'Back');
        expect(
          t.widget<QuizLikertScale>(find.byType(QuizLikertScale)).value,
          5,
        );
      });

      testWidgets('Continue opens the first question not yet answered',
          (t) async {
        await _open(t, screen, {
          key: jsonEncode({
            'answers': {for (var i = 0; i < 6; i++) '$i': 3},
            'currentScreen': 1,
          }),
        });
        await t.tap(find.text('Continue'));
        await t.pumpAndSettle();
        expect(_at(7, total), findsOneWidget);
      });
    });
  }

  test('every Read more describes the situation only', () {
    _situationOnly(
      CommunicationStyleQuestions.getAllQuestions(),
      RegExp(r'\b(assertive|passive|aggressive|passive-aggressive)\b',
          caseSensitive: false),
    );
    _situationOnly(
      ConflictStyleQuestions.getAllQuestions(),
      RegExp(r'\b(collaborat\w*|competing|avoiding|accommodat\w*|compromising)\b',
          caseSensitive: false),
    );
  });
}

/// Which question the card is on: the header's count (was the subtitle
/// "Question n of N" before 2026-12-16).
Finder _at(int current, int total) => find.byWidgetPredicate(
  (w) => w is QuizCount && w.current == current && w.total == total,
);
