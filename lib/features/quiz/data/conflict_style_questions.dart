// lib/features/quiz/data/conflict_style_questions.dart

import 'package:attune/features/quiz/domain/models/question_data.dart';

class ConflictStyleQuestions {
  static const String quizType = 'conflict';
  // 2: plain wording, same items and scoring (owner 2026-12-16).
  static const int instrumentVersion = 2;

  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        textFor: (loc) => loc.quiz_conflictQ1Plain,
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ1Situation,
      ),
      QuestionData(
        globalIndex: 1,
        textFor: (loc) => loc.quiz_conflictQ2Plain,
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ2Situation,
      ),
      QuestionData(
        globalIndex: 2,
        textFor: (loc) => loc.quiz_conflictQ3Plain,
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ3Situation,
      ),
      QuestionData(
        globalIndex: 3,
        textFor: (loc) => loc.quiz_conflictQ4Plain,
        dimension: 'accommodating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ4Situation,
      ),
      QuestionData(
        globalIndex: 4,
        textFor: (loc) => loc.quiz_conflictQ5Plain,
        dimension: 'compromising',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ5Situation,
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        textFor: (loc) => loc.quiz_conflictQ6Plain,
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ6Situation,
      ),
      QuestionData(
        globalIndex: 6,
        textFor: (loc) => loc.quiz_conflictQ7Plain,
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ7Situation,
      ),
      QuestionData(
        globalIndex: 7,
        textFor: (loc) => loc.quiz_conflictQ8Plain,
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ8Situation,
      ),
      QuestionData(
        globalIndex: 8,
        textFor: (loc) => loc.quiz_conflictQ9Plain,
        dimension: 'accommodating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ9Situation,
      ),
      QuestionData(
        globalIndex: 9,
        textFor: (loc) => loc.quiz_conflictQ10Plain,
        dimension: 'compromising',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ10Situation,
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        textFor: (loc) => loc.quiz_conflictQ11Plain,
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ11Situation,
      ),
      QuestionData(
        globalIndex: 11,
        textFor: (loc) => loc.quiz_conflictQ12Plain,
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ12Situation,
      ),
      QuestionData(
        globalIndex: 12,
        textFor: (loc) => loc.quiz_conflictQ13Plain,
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ13Situation,
      ),
      QuestionData(
        globalIndex: 13,
        textFor: (loc) => loc.quiz_conflictQ14Plain,
        dimension: 'accommodating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ14Situation,
      ),
      QuestionData(
        globalIndex: 14,
        textFor: (loc) => loc.quiz_conflictQ15Plain,
        dimension: 'compromising',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ15Situation,
      ),

      // Screen 4 — Questions 16 to 18
      QuestionData(
        globalIndex: 15,
        textFor: (loc) => loc.quiz_conflictQ16Plain,
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ16Situation,
      ),
      QuestionData(
        globalIndex: 16,
        textFor: (loc) => loc.quiz_conflictQ17Plain,
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ17Situation,
      ),
      QuestionData(
        globalIndex: 17,
        textFor: (loc) => loc.quiz_conflictQ18Plain,
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_conflictQ18Situation,
      ),
    ];
  }
}
