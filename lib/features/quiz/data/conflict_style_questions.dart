// lib/features/quiz/data/conflict_style_questions.dart

import 'package:attune/features/quiz/domain/models/question_data.dart';

class ConflictStyleQuestions {
  static const String quizType = 'conflict';
  static const int instrumentVersion = 1;

  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        textFor: (loc) => loc.quiz_conflictQ1,
        dimension: 'collaborating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 1,
        textFor: (loc) => loc.quiz_conflictQ2,
        dimension: 'competing',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 2,
        textFor: (loc) => loc.quiz_conflictQ3,
        dimension: 'avoiding',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 3,
        textFor: (loc) => loc.quiz_conflictQ4,
        dimension: 'accommodating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 4,
        textFor: (loc) => loc.quiz_conflictQ5,
        dimension: 'compromising',
        isReverseScored: false,
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        textFor: (loc) => loc.quiz_conflictQ6,
        dimension: 'collaborating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 6,
        textFor: (loc) => loc.quiz_conflictQ7,
        dimension: 'competing',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 7,
        textFor: (loc) => loc.quiz_conflictQ8,
        dimension: 'avoiding',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 8,
        textFor: (loc) => loc.quiz_conflictQ9,
        dimension: 'accommodating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 9,
        textFor: (loc) => loc.quiz_conflictQ10,
        dimension: 'compromising',
        isReverseScored: false,
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        textFor: (loc) => loc.quiz_conflictQ11,
        dimension: 'collaborating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 11,
        textFor: (loc) => loc.quiz_conflictQ12,
        dimension: 'competing',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 12,
        textFor: (loc) => loc.quiz_conflictQ13,
        dimension: 'avoiding',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 13,
        textFor: (loc) => loc.quiz_conflictQ14,
        dimension: 'accommodating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 14,
        textFor: (loc) => loc.quiz_conflictQ15,
        dimension: 'compromising',
        isReverseScored: false,
      ),

      // Screen 4 — Questions 16 to 18
      QuestionData(
        globalIndex: 15,
        textFor: (loc) => loc.quiz_conflictQ16,
        dimension: 'collaborating',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 16,
        textFor: (loc) => loc.quiz_conflictQ17,
        dimension: 'competing',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 17,
        textFor: (loc) => loc.quiz_conflictQ18,
        dimension: 'avoiding',
        isReverseScored: false,
      ),
    ];
  }
}
