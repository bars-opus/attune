// lib/features/quiz/data/communication_style_questions.dart
import 'package:attune/features/quiz/domain/models/question_data.dart';


class CommunicationStyleQuestions {
  static const String quizType = 'communication';
  static const int instrumentVersion = 1;

  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        textFor: (loc) => loc.quiz_communicationQ1,
        dimension: 'assertive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 1,
        textFor: (loc) => loc.quiz_communicationQ2,
        dimension: 'passive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 2,
        textFor: (loc) => loc.quiz_communicationQ3,
        dimension: 'aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 3,
        textFor: (loc) => loc.quiz_communicationQ4,
        dimension: 'passive_aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 4,
        textFor: (loc) => loc.quiz_communicationQ5,
        dimension: 'assertive',
        isReverseScored: false,
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        textFor: (loc) => loc.quiz_communicationQ6,
        dimension: 'passive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 6,
        textFor: (loc) => loc.quiz_communicationQ7,
        dimension: 'aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 7,
        textFor: (loc) => loc.quiz_communicationQ8,
        dimension: 'passive_aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 8,
        textFor: (loc) => loc.quiz_communicationQ9,
        dimension: 'assertive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 9,
        textFor: (loc) => loc.quiz_communicationQ10,
        dimension: 'passive',
        isReverseScored: false,
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        textFor: (loc) => loc.quiz_communicationQ11,
        dimension: 'aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 11,
        textFor: (loc) => loc.quiz_communicationQ12,
        dimension: 'passive_aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 12,
        textFor: (loc) => loc.quiz_communicationQ13,
        dimension: 'assertive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 13,
        textFor: (loc) => loc.quiz_communicationQ14,
        dimension: 'passive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 14,
        textFor: (loc) => loc.quiz_communicationQ15,
        dimension: 'aggressive',
        isReverseScored: false,
      ),

      // Screen 4 — Questions 16 to 20
      QuestionData(
        globalIndex: 15,
        textFor: (loc) => loc.quiz_communicationQ16,
        dimension: 'passive_aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 16,
        textFor: (loc) => loc.quiz_communicationQ17,
        dimension: 'assertive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 17,
        textFor: (loc) => loc.quiz_communicationQ18,
        dimension: 'passive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 18,
        textFor: (loc) => loc.quiz_communicationQ19,
        dimension: 'aggressive',
        isReverseScored: false,
      ),
      QuestionData(
        globalIndex: 19,
        textFor: (loc) => loc.quiz_communicationQ20,
        dimension: 'passive_aggressive',
        isReverseScored: false,
      ),
    ];
  }
}
