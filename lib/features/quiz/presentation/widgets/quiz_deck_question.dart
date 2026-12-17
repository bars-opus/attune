import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_step_frame.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_question_card.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';

/// One quiz question as a card in the deck (owner 2026-12-16): the shared
/// card for Know yourself's quizzes and Ask 2. Sits under an
/// OnboardingDeckScope, which flips the deck when the question changes.
class QuizDeckQuestion extends StatelessWidget {
  const QuizDeckQuestion({
    super.key,
    required this.title,
    required this.about,
    required this.icon,
    required this.questionIndex,
    required this.totalQuestions,
    required this.prompt,
    required this.value,
    required this.onChanged,
    required this.onBack,
    required this.onNext,
    this.description,
    this.points = 5,
    this.lowLabel,
    this.highLabel,
    this.heroPrefix = 'quiz',
    this.iconHeroTag,
  });

  /// The header icon flies in from the quiz's intro (quizIconHeroTag).
  final Object? iconHeroTag;

  final String title;

  /// Two lines under the title on what the quiz is about (owner 2026-12-16;
  /// was "Question 1 of 18", now the count at the right).
  final String about;
  final IconData icon;

  /// 0-based.
  final int questionIndex;
  final int totalQuestions;
  final String prompt;

  /// The Read more story under the prompt.
  final String? description;
  final int? value;
  final ValueChanged<int> onChanged;

  /// Null on the first question: there is nothing to go back to.
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final int points;
  /// The ends of the scale; the app's own "No, not really" and "Yes,
  /// definitely" when null.
  final String? lowLabel;
  final String? highLabel;

  /// One Hero tag per question, so advancing does not try to fly the
  /// previous question's card into the next one's.
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isLastQuestion = questionIndex == totalQuestions - 1;
    final colorScheme = Theme.of(context).colorScheme;
    final hasAnswered = value != null;

    // No shake (owner 2026-12-16): the deck's own entrance brings it in.
    return OnboardingStepFrame(
        title: title,
        icon: icon,
        totalSegments: totalQuestions,
        progressValue: (questionIndex + 1) / totalQuestions,
        subtitle: about,
        subtitleFontSize: 14,
        iconHeroTag: iconHeroTag,
        trailing: QuizCount(
          current: questionIndex + 1,
          total: totalQuestions,
        ),
        child: QuizQuestionCard(
          questionNumber: questionIndex + 1,
          prompt: prompt,
          description: description,
          value: value,
          onChanged: onChanged,
          points: points,
          lowLabel: lowLabel,
          highLabel: highLabel,
          heroTag: '$heroPrefix-$questionIndex',
          footer: Column(
            children: [
              // A fixed gap rather than a Spacer: Spacer demands a bounded
              // height, which conflicts with the card's scroll fallback on
              // short screens (it expands to infinity when unbounded).
              Gap(Spacing.xl.h),
              AppButton(
                animateButton: false,
                textColor: colorScheme.surface,
                label: isLastQuestion ? loc.onboarding_quizFinish : loc.core_next,
                // Gated: you cannot advance past a question you never
                // answered, so the answers stored are real.
                onPressed: hasAnswered ? onNext : null,
                size: ButtonSize.small,
                elevation: 0,
                height: OnboardingTokens.actionButtonHeight.h,
              ),
              if (onBack != null) ...[
                Gap(Spacing.sm.h),
                AppTextButton(
                  alignment: Alignment.center,
                  text: loc.quiz_back,
                  fontSize: 12,
                  onPressed: onBack,
                ),
              ],
            ],
          ),
        ),
    );
  }
}
