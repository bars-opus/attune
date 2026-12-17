// lib/features/healing/presentation/screens/healing_reflection_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/quiz/presentation/widgets/number_badge.dart';

import '../providers/healing_providers.dart';
import '../widgets/healing_support.dart';

/// Same index order as [_reflectionPrompts]. Mirrors onboarding's
/// personalAnchorPrompts/personalAnchorExamples pattern (see
/// onboarding_models.dart) — every free-text, "answer these in your own
/// words" step in the app shows a heading, the question, the field, then
/// a few examples underneath, so an empty box is never the only starting
/// point. Kept local to this screen rather than promoted to a shared
/// constants file: unlike the onboarding anchors (reused across
/// AnchorsStep, Ask2Flow, and FAQ copy), these prompts have exactly one
/// call site.
const _reflectionPromptCount = 3;

String _reflectionPrompt(AppLocalizations loc, int index) {
  switch (index) {
    case 0:
      return loc.healing_reflectionQ1;
    case 1:
      return loc.healing_reflectionQ2;
    default:
      return loc.healing_reflectionQ3;
  }
}

List<String> _reflectionExamplesFor(AppLocalizations loc, int index) {
  switch (index) {
    case 0:
      return [
        loc.healing_reflectionEx1a,
        loc.healing_reflectionEx1b,
        loc.healing_reflectionEx1c,
      ];
    case 1:
      return [
        loc.healing_reflectionEx2a,
        loc.healing_reflectionEx2b,
        loc.healing_reflectionEx2c,
      ];
    default:
      return [
        loc.healing_reflectionEx3a,
        loc.healing_reflectionEx3b,
        loc.healing_reflectionEx3c,
      ];
  }
}

class HealingReflectionScreen extends ConsumerStatefulWidget {
  final HealingJourney journey;

  const HealingReflectionScreen({super.key, required this.journey});

  @override
  ConsumerState<HealingReflectionScreen> createState() =>
      _HealingReflectionScreenState();
}

class _HealingReflectionScreenState
    extends ConsumerState<HealingReflectionScreen> {
  // Same shape as AnchorsStep's own `controllers` field — one
  // TextEditingController per prompt, same index order as
  // _reflectionPrompts/_reflectionExamples.
  final _controllers = List.generate(
    _reflectionPromptCount,
    (_) => TextEditingController(),
  );
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadExistingAnswers();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadExistingAnswers() {
    final answers = widget.journey.reflectionAnswers;
    if (answers.isNotEmpty) {
      for (var i = 0; i < _controllers.length; i++) {
        _controllers[i].text = answers['answer${i + 1}'] ?? '';
      }
    }
  }

  Map<String, String> get _currentAnswers => {
    for (var i = 0; i < _controllers.length; i++)
      'answer${i + 1}': _controllers[i].text,
  };

  Future<void> _saveProgress() async {
    final answers = _currentAnswers;

    setState(() => _isSaving = true);

    try {
      await ref.read(
        updateReflectionProvider((
          journeyId: widget.journey.id,
          answers: answers,
        )).future,
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.healing_reflectionSaved),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healing_saveFailed('$e'),
            ),
          ),);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _completeStage() async {
    final answers = _currentAnswers;

    // Save first
    setState(() => _isSaving = true);

    try {
      await ref.read(
        updateReflectionProvider((
          journeyId: widget.journey.id,
          answers: answers,
        )).future,
      );

      await ref.read(completeReflectionProvider(widget.journey.id).future);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healing_completeFailed('$e'),
            ),
          ),);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(
        appBar: CircleAppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            loc.healing_reflectionTitle,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          centerTitle: false,
          actions: [
            // The round white pill, as every Save (owner 2026-12-06);
            // a second tap while saving does nothing.
            Padding(
              padding: EdgeInsets.only(right: Spacing.md.w),
              child: PillTextButton(
                label: loc.healing_reflectionSave,
                onPressed: _isSaving ? () {} : _saveProgress,
              ),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.all(Spacing.lg.w),
          children: [
            InfoRowWidget(
              subtitle: loc.healing_reflectionPrivateNote,
              title: loc.healing_reflectionIntro,
              icon: Icons.psychology,
              iconSize: 40.h,
              avatarRadius: 25.h,
              onTap: () {},
              disableTrailing: true,
              showAvatar: false,
              showDivider: false,
              showTrailingArrow: false,
            ),

            // Text(
            //   'Take a moment to reflect on what you learned.',
            //   style: textTheme.headlineSmall?.copyWith(
            //     fontWeight: FontWeight.w600,
            //   ),
            // ),
            // Gap(Spacing.sm.h),
            // Text(
            //   'This is private to you. Your answers will not be shared.',
            //   style: textTheme.bodySmall?.copyWith(
            //     color: colorScheme.onSurface.withValues(alpha: 0.6),
            //   ),
            // ),
            Gap(Spacing.lg.h),
            // AppDivider(),

            // Same per-field shape as onboarding's AnchorsStep (heading,
            // prompt-as-label, field, examples underneath) — see the doc on
            // _reflectionPrompts for why every free-text "answer in your own
            // words" step in the app now looks like this. Unlike
            // OnboardingStepFrame (which AnchorsStep itself uses), this
            // screen builds its own plain Scaffold/ListView rather than the
            // card-deck shell — OnboardingStepFrame requires an ancestor
            // OnboardingDeckScope that only onboarding's own PageView
            // provides, and this is a standalone pushed route with no such
            // ancestor. Reusing it here throws
            // "OnboardingDeckScope.of() called with no scope above it".
            ...List.generate(_reflectionPromptCount, (index) {
              return CardInkWell(
                child: Column(
                  children: [
                    Gap(Spacing.md.h),
                    NumberBadge(number: index + 1, tag: index.toString()),
                    Gap(Spacing.md.h),
                    Padding(
                      padding: EdgeInsets.only(bottom: Spacing.sm.h),
                      child: AppTextFormField(
                        fillColor: colorScheme.neutral,
                        controller: _controllers[index],
                        label: "${_reflectionPrompt(loc, index)}\n", // i18n-ignore: the question from the ARB
                        // The label carries the actual question text here
                        // (see AnchorsStep-matching layout above), not a
                        // short field name — sized up from the default
                        // 14sp so it reads as a heading over the field.
                        labelFontSize: 18.sp,
                        hintText: loc.healing_reflectionHint,
                        maxLines: 4,
                        maxLength: 500,
                        textInputAction:
                            index == _reflectionPromptCount - 1
                                ? TextInputAction.done
                                : TextInputAction.next,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: Spacing.sm.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.healing_reflectionExamples,
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Gap(Spacing.xs.h),
                          ..._reflectionExamplesFor(loc, index).map(
                            (example) => Padding(
                              padding: EdgeInsets.only(bottom: Spacing.xs.h),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '•  ',
                                    style: textTheme.headlineLarge?.copyWith(
                                      color: colorScheme.onSurface.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      example,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            // Spec 1 W9e: always here, whatever healing_ai_insights says.
            Gap(Spacing.md.h),
            const HealingNeedSupportLink(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: loc.healing_skipForNow,
                    onPressed: () => Navigator.pop(context),
                    size: ButtonSize.small,
                    height: 40.h,
                    customColor: colorScheme.surfaceContainerHighest,
                    textColor: colorScheme.onSurface,
                  ),
                ),
                Gap(Spacing.md.w),
                Expanded(
                  child: AppButton(
                    label: loc.healing_reflectionComplete,
                    onPressed: _isSaving ? null : _completeStage,
                    size: ButtonSize.small,
                    height: 40.h,
                    isLoading: _isSaving,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
