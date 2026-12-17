import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/onboarding/domain/onboarding_models.dart';
import 'package:attune/features/onboarding/presentation/widgets/answer_prompt_card.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_step_frame.dart';

class AnchorsStep extends StatelessWidget {
  const AnchorsStep({
    super.key,
    required this.mode,
    required this.controllers,
    required this.onNext,
  });

  final OnboardingMode mode;
  final List<TextEditingController> controllers;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final loc = AppLocalizations.of(context)!;
    final prompts =
        mode == OnboardingMode.couples
            ? relationshipAnchorPromptsOf(loc)
            : personalAnchorPromptsOf(loc);
    final examples =
        mode == OnboardingMode.couples
            ? relationshipAnchorExamplesOf(loc)
            : personalAnchorExamplesOf(loc);

    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: OnboardingStepFrame(
        title:
            mode == OnboardingMode.couples
                ? loc.onboarding_anchorsStepTitleCouples
                : loc.onboarding_anchorsStepTitlePersonal,
        icon: Icons.anchor_outlined,
        subtitle: loc.onboarding_anchorsStepSubtitle,
        child: Column(
          children: [
            AppDivider(), Gap(Spacing.xl.h),
            // A plain (non-scrolling, shrink-wrapping) list: the card surface
            // already wraps this whole child in a SingleChildScrollView, so the
            // fields scroll with the rest of the content. A nested scrollable
            // (ListView) or an Expanded here would demand a bounded height the
            // scroll fallback never provides — that was the MISSING-constraints
            // crash. Every sibling step follows this same fixed-Gap pattern.
            ...List.generate(
              prompts.length,
              (index) => AnswerPromptCard(
                number: index + 1,
                prompt: prompts[index],
                examples: examples[index],
                controller: controllers[index],
                textInputAction:
                    index == prompts.length - 1
                        ? TextInputAction.done
                        : TextInputAction.next,
                // The room the card kept under its examples.
                footer: Gap((Spacing.xl - Spacing.md).h),
              ),
            ),
            Gap(Spacing.xl.h),
            AppButton(
              label: loc.commonContinue,
              textColor: colorScheme.surface,
              onPressed: () => _submit(context),
              size: ButtonSize.small,
              height: OnboardingTokens.actionButtonHeight.h,
            ),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final hasEmptyAnswer = controllers.any((c) => c.text.trim().isEmpty);
    if (hasEmptyAnswer) {
      context.showErrorSnackbar('Answer all three anchors to continue.');
      return;
    }
    onNext();
  }
}
