import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_deck_card.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_deck_scope.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_deck_question.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The tag a quiz's intro icon and its header icon share, so the icon flies
/// from the intro into the header (owner 2026-12-16). [quizType] as the
/// quizEntry route takes it: attachment, communication, conflict.
String quizIconHeroTag(String quizType) => 'quiz-icon-$quizType';

/// Know yourself's quizzes, one question per card (owner 2026-12-16; was
/// five a page): the page, its close and back, and the card. Each quiz
/// keeps its own saving and scoring.
class QuizDeckBody extends StatelessWidget {
  const QuizDeckBody({
    super.key,
    required this.title,
    required this.about,
    required this.icon,
    required this.questions,
    required this.index,
    required this.answers,
    required this.onAnswer,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
    required this.heroPrefix,
    required this.quizType,
  });

  /// As the quizEntry route takes it; ties the header icon to the intro's.
  final String quizType;

  final String title;

  /// Two lines under the title on what the quiz is about.
  final String about;
  final IconData icon;
  final List<QuestionData> questions;

  /// The question on the card (0-based).
  final int index;
  final Map<int, int?> answers;
  final void Function(int globalIndex, int value) onAnswer;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  /// The close, and Back on the first question: asks before leaving.
  final VoidCallback onClose;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final question = questions[index];
    final loc = AppLocalizations.of(context)!;
    return PopScope(
      // Back goes a question back; on the first it asks before leaving.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        index > 0 ? onPrevious() : onClose();
      },
      child: Scaffold(
        appBar: CircleAppBar(leading: CircleCloseButton(onPressed: onClose)),
        body: SafeArea(
          top: false,
          child: OnboardingDeckScope(
            cardKey: index,
            accent: OnboardingDeckAccent.single,
            enableDeck: true,
            child: QuizDeckQuestion(
              title: title,
              about: about,
              icon: icon,
              questionIndex: index,
              totalQuestions: questions.length,
              prompt: question.textFor(loc),
              description: question.descriptionFor?.call(loc),
              value: answers[question.globalIndex],
              onChanged: (v) => onAnswer(question.globalIndex, v),
              onBack: index == 0 ? null : onPrevious,
              onNext: onNext,
              // The instruments' own 1-7 agree scale: the prompts are
              // statements, and the scoring reads 1-7.
              points: 7,
              lowLabel: loc.quiz_stronglyDisagreeOneLine,
              highLabel: loc.quiz_stronglyAgreeOneLine,
              heroPrefix: heroPrefix,
              iconHeroTag: quizIconHeroTag(quizType),
            ),
          ),
        ),
      ),
    );
  }
}
