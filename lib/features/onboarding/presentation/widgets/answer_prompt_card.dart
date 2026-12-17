import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/widgets/number_badge.dart';

/// One "answer in your own words" prompt as a card: the number, the
/// question over its field, then a few examples so an empty box is never
/// the only starting point. Shared by onboarding's anchors and Healing's
/// reflection (owner 2026-12-17).
class AnswerPromptCard extends StatelessWidget {
  const AnswerPromptCard({
    super.key,
    required this.number,
    required this.prompt,
    required this.examples,
    required this.controller,
    this.maxLength,
    this.textInputAction = TextInputAction.next,
    this.footer,
    this.framed = true,
  });

  /// False inside a deck card, which is already the card (Healing's
  /// reflection); true on a plain page (anchors).
  final bool framed;

  /// 1-based.
  final int number;
  final String prompt;
  final List<String> examples;
  final TextEditingController controller;
  final int? maxLength;
  final TextInputAction textInputAction;

  /// Under the examples, inside the card (the deck's Next and Back).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final muted = colorScheme.onSurface.withValues(alpha: 0.5);
    final exampleStyle = theme.textTheme.bodySmall?.copyWith(color: muted);

    final body = Column(
      children: [
        Gap(Spacing.md.h),
        NumberBadge(number: number, tag: '${number - 1}'),
        Gap(Spacing.md.h),
        Padding(
          padding: EdgeInsets.only(bottom: Spacing.sm.h),
          child: AppTextFormField(
            fillColor: colorScheme.neutral,
            controller: controller,
            // The label carries the question itself, sized up from the
            // default 14sp so it reads as a heading over the field.
            label: '$prompt\n', // i18n-ignore: the question, already translated
            labelFontSize: 18.sp,
            hintText: loc.onboarding_anchorsStepHint,
            maxLines: 4,
            maxLength: maxLength,
            textInputAction: textInputAction,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: Spacing.sm.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.onboarding_anchorsStepExamples,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Gap(Spacing.xs.h),
              for (final example in examples)
                Padding(
                  padding: EdgeInsets.only(bottom: Spacing.xs.h),
                  // On the text's baseline, so the dot sits on the first
                  // line however many lines the example takes (owner
                  // 2026-12-17; a larger dot sat between the lines).
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      ExcludeSemantics(child: Text('•', style: exampleStyle)),
                      Gap(Spacing.sm.w),
                      Expanded(child: Text(example, style: exampleStyle)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (footer != null) footer!,
        Gap(Spacing.md.h),
      ],
    );
    return framed ? CardInkWell(child: body) : body;
  }
}
