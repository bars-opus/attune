import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/domain/onboarding_models.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_step_frame.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_question_card.dart';

class AttachmentQuizStep extends StatelessWidget {
  const AttachmentQuizStep({
    super.key,
    required this.questionIndex,
    required this.answers,
    required this.onChanged,
    required this.onBack,
    required this.onNext,
  });

  final int questionIndex;
  final List<int?> answers;
  final ValueChanged<int> onChanged;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final question = attachmentQuestions[questionIndex];
    final isLastQuestion = questionIndex == attachmentQuestions.length - 1;
    final answer = answers[questionIndex];
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final hasAnswered = answer != null;

    return ShakeTransition(
      child: OnboardingStepFrame(
        title: loc.onboarding_quizStepTitle,
        icon: Icons.psychology_outlined,
        totalSegments: attachmentQuestions.length,
        progressValue: (questionIndex + 1) / attachmentQuestions.length,
        subtitle:
            loc.onboarding_quizStepProgress(
              questionIndex + 1,
              attachmentQuestions.length,
            ),
        child: QuizQuestionCard(
          questionNumber: questionIndex + 1,
          prompt: question.promptOf(loc),
          description: question.descriptionOf(loc),
          value: answer,
          onChanged: onChanged,
          // One tag per question, so advancing does not try to fly the previous
          // question's card into the next one's.
          heroTag: 'attachment-$questionIndex',
          footer: Column(
            children: [
              // A fixed gap rather than a Spacer: Spacer demands a bounded
              // height, which conflicts with the card's scroll fallback on short
              // screens (it expands to infinity when the height is unbounded).
              Gap(Spacing.xl.h),
              AppButton(
                animateButton: false,
                textColor: colorScheme.surface,
                label: isLastQuestion
                        ? loc.onboarding_quizFinish
                        : loc.onboarding_quizNext,
                // Gated: you cannot advance past a question you never
                // answered, so the reflection we store is real.
                onPressed: hasAnswered ? onNext : null,
                size: ButtonSize.small,
                elevation: 0,
                height: OnboardingTokens.actionButtonHeight.h,
              ),
              // No Back on the first question — there is nothing to go back to.
              if (onBack != null) ...[
                Gap(Spacing.sm.h),
                AppTextButton(
                  alignment: Alignment.center,
                  text: loc.flow_back,
                  fontSize: 12,
                  onPressed: onBack,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
