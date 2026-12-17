// lib/features/quiz/presentation/open_quiz.dart
//
// Owner 2026-12-17: one rule for opening a quiz, wherever it is tapped
// (Know yourself, the Personal journal card): its result page when a
// result is really saved (quizStatusesFrom), otherwise its start.
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Opens [quizType] ('attachment', 'love_language', 'communication',
/// 'conflict'): the result when [status] has one, else the quiz's start.
void openQuiz(
  BuildContext context,
  String quizType,
  QuizCompletionStatus? status,
) {
  final done = status?.completed == true;
  switch (quizType) {
    case 'attachment' when done && status!.result != null:
      context.pushNamed(
        'attachmentQuizResult',
        extra: (result: status.result!, quizType: quizType),
      );
    case 'love_language' when done && status!.loveLanguageResult != null:
      context.pushNamed('loveLanguageResult', extra: status.loveLanguageResult);
    case 'love_language':
      context.pushNamed('loveLanguageQuiz');
    case 'communication' when done && status!.communicationStyleResult != null:
      context.pushNamed(
        'communicationStyleResult',
        extra: status.communicationStyleResult,
      );
    case 'conflict' when done && status!.conflictStyleResult != null:
      context.pushNamed(
        'conflictStyleResult',
        extra: status.conflictStyleResult,
      );
    default:
      // The quiz's intro (the attachment one is "Take a 3-minute look…").
      context.pushNamed('quizEntry', extra: quizType);
  }
}
