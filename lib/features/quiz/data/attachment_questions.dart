// lib/features/quiz/data/attachment_questions.dart
import 'package:attune/features/quiz/domain/models/question_data.dart';


class AttachmentQuestions {
  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        textFor: (loc) => loc.quiz_attachmentQ1,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.onboarding_quizScene02,
      ),
      QuestionData(
        globalIndex: 1,
        textFor: (loc) => loc.quiz_attachmentQ2,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ2Situation,
      ),
      QuestionData(
        globalIndex: 2,
        textFor: (loc) => loc.quiz_attachmentQ3,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.onboarding_quizScene08,
      ),
      QuestionData(
        globalIndex: 3,
        textFor: (loc) => loc.quiz_attachmentQ4Plain,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ4Situation,
      ),
      QuestionData(
        globalIndex: 4,
        textFor: (loc) => loc.quiz_attachmentQ5,
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ5Situation,
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        textFor: (loc) => loc.quiz_attachmentQ6,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.onboarding_quizScene11,
      ),
      QuestionData(
        globalIndex: 6,
        textFor: (loc) => loc.quiz_attachmentQ7,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.onboarding_quizScene14,
      ),
      QuestionData(
        globalIndex: 7,
        textFor: (loc) => loc.quiz_attachmentQ8,
        dimension: 'V',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ8Situation,
      ),
      QuestionData(
        globalIndex: 8,
        textFor: (loc) => loc.quiz_attachmentQ9Plain,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ9Situation,
      ),
      QuestionData(
        globalIndex: 9,
        textFor: (loc) => loc.quiz_attachmentQ10,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ10Situation,
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        textFor: (loc) => loc.quiz_attachmentQ11,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ11Situation,
      ),
      QuestionData(
        globalIndex: 11,
        textFor: (loc) => loc.quiz_attachmentQ12Plain,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ12Situation,
      ),
      QuestionData(
        globalIndex: 12,
        textFor: (loc) => loc.quiz_attachmentQ13,
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ13Situation,
      ),
      QuestionData(
        globalIndex: 13,
        textFor: (loc) => loc.quiz_attachmentQ14,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ14Situation,
      ),
      QuestionData(
        globalIndex: 14,
        textFor: (loc) => loc.quiz_attachmentQ15,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ15Situation,
      ),

      // Screen 4 — Questions 16 to 20
      QuestionData(
        globalIndex: 15,
        textFor: (loc) => loc.quiz_attachmentQ16,
        dimension: 'V',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ16Situation,
      ),
      QuestionData(
        globalIndex: 16,
        textFor: (loc) => loc.quiz_attachmentQ17Plain,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ17Situation,
      ),
      QuestionData(
        globalIndex: 17,
        textFor: (loc) => loc.quiz_attachmentQ18,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ18Situation,
      ),
      QuestionData(
        globalIndex: 18,
        textFor: (loc) => loc.quiz_attachmentQ19Plain,
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ19Situation,
      ),
      QuestionData(
        globalIndex: 19,
        textFor: (loc) => loc.quiz_attachmentQ20,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ20Situation,
      ),

      // Screen 5 — Questions 21 to 25
      QuestionData(
        globalIndex: 20,
        textFor: (loc) => loc.quiz_attachmentQ21Plain,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ21Situation,
      ),
      QuestionData(
        globalIndex: 21,
        textFor: (loc) => loc.quiz_attachmentQ22,
        dimension: 'V',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ22Situation,
      ),
      QuestionData(
        globalIndex: 22,
        textFor: (loc) => loc.quiz_attachmentQ23Plain,
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.onboarding_quizScene20,
      ),
      QuestionData(
        globalIndex: 23,
        textFor: (loc) => loc.quiz_attachmentQ24,
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.onboarding_quizScene23,
      ),
      QuestionData(
        globalIndex: 24,
        textFor: (loc) => loc.quiz_attachmentQ25Plain,
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        descriptionFor: (loc) => loc.quiz_attachmentQ25Situation,
      ),
    ];
  }
}
