// lib/features/quiz/data/communication_style_questions.dart
import 'package:attune/features/quiz/domain/models/question_data.dart';


class CommunicationStyleQuestions {
  static const String quizType = 'communication';
  // 2: plain wording, same items and scoring (owner 2026-12-16).
  static const int instrumentVersion = 2;

  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        textFor: (loc) => loc.quiz_communicationQ1Plain,
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ1Situation,
      ),
      QuestionData(
        globalIndex: 1,
        textFor: (loc) => loc.quiz_communicationQ2Plain,
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ2Situation,
      ),
      QuestionData(
        globalIndex: 2,
        textFor: (loc) => loc.quiz_communicationQ3Plain,
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ3Situation,
      ),
      QuestionData(
        globalIndex: 3,
        textFor: (loc) => loc.quiz_communicationQ4Plain,
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ4Situation,
      ),
      QuestionData(
        globalIndex: 4,
        textFor: (loc) => loc.quiz_communicationQ5Plain,
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ5Situation,
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        textFor: (loc) => loc.quiz_communicationQ6Plain,
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ6Situation,
      ),
      QuestionData(
        globalIndex: 6,
        textFor: (loc) => loc.quiz_communicationQ7Plain,
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ7Situation,
      ),
      QuestionData(
        globalIndex: 7,
        textFor: (loc) => loc.quiz_communicationQ8Plain,
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ8Situation,
      ),
      QuestionData(
        globalIndex: 8,
        textFor: (loc) => loc.quiz_communicationQ9Plain,
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ9Situation,
      ),
      QuestionData(
        globalIndex: 9,
        textFor: (loc) => loc.quiz_communicationQ10Plain,
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ10Situation,
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        textFor: (loc) => loc.quiz_communicationQ11Plain,
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ11Situation,
      ),
      QuestionData(
        globalIndex: 11,
        textFor: (loc) => loc.quiz_communicationQ12Plain,
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ12Situation,
      ),
      QuestionData(
        globalIndex: 12,
        textFor: (loc) => loc.quiz_communicationQ13Plain,
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ13Situation,
      ),
      QuestionData(
        globalIndex: 13,
        textFor: (loc) => loc.quiz_communicationQ14Plain,
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ14Situation,
      ),
      QuestionData(
        globalIndex: 14,
        textFor: (loc) => loc.quiz_communicationQ15Plain,
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ15Situation,
      ),

      // Screen 4 — Questions 16 to 20
      QuestionData(
        globalIndex: 15,
        textFor: (loc) => loc.quiz_communicationQ16Plain,
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ16Situation,
      ),
      QuestionData(
        globalIndex: 16,
        textFor: (loc) => loc.quiz_communicationQ17,
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ17Situation,
      ),
      QuestionData(
        globalIndex: 17,
        textFor: (loc) => loc.quiz_communicationQ18Plain,
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ18Situation,
      ),
      QuestionData(
        globalIndex: 18,
        textFor: (loc) => loc.quiz_communicationQ19Plain,
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ19Situation,
      ),
      QuestionData(
        globalIndex: 19,
        textFor: (loc) => loc.quiz_communicationQ20Plain,
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_communicationQ20Situation,
      ),
    ];
  }
}
