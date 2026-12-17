// lib/features/healing/presentation/screens/healing_reflection_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/onboarding/presentation/widgets/answer_prompt_card.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_deck_card.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_deck_scope.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_step_frame.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';

import '../providers/healing_providers.dart';
import '../widgets/healing_stage_notes.dart';
import '../widgets/healing_support.dart';

/// Same index order as [_reflectionPrompt]. Mirrors onboarding's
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
  // _reflectionPrompt/_reflectionExamplesFor.
  final _controllers = List.generate(
    _reflectionPromptCount,
    (_) => TextEditingController(),
  );
  bool _isSaving = false;

  /// The prompt on the card (0-based): one at a time, as Know yourself's
  /// quizzes (owner 2026-12-17).
  int _index = 0;

  bool get _isLast => _index == _reflectionPromptCount - 1;

  void _go(int to) {
    FocusScope.of(context).unfocus();
    setState(() => _index = to);
  }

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
        ).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healing_saveFailed('$e'),
            ),
          ),
        );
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
        ).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healing_completeFailed('$e'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final total = _reflectionPromptCount;

    return PopScope(
      // Back goes a prompt back; what was written stays in its field.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_index - 1);
      },
      child: GestureDetector(
        onTap: FocusScope.of(context).unfocus,
        child: Scaffold(
          appBar: CircleAppBar(
            backgroundColor: Colors.transparent,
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
          body: SafeArea(
            top: false,
            child: OnboardingDeckScope(
              cardKey: _index,
              accent: OnboardingDeckAccent.single,
              enableDeck: true,
              // Free text, nothing scored: the quizzes' frame and count,
              // with the shared prompt card (owner 2026-12-17).
              child: OnboardingStepFrame(
                title: loc.healing_reflectionTitle,
                subtitle: loc.healing_reflectionSubtitle,
                subtitleFontSize: 14,
                icon: healingStageIcon(1),
                iconHeroTag: healingStageIconHeroTag(1),
                totalSegments: total,
                progressValue: (_index + 1) / total,
                trailing: QuizCount(current: _index + 1, total: total),
                child: AnswerPromptCard(
                  key: ValueKey(_index),
                  number: _index + 1,
                  prompt: _reflectionPrompt(loc, _index),
                  examples: _reflectionExamplesFor(loc, _index),
                  controller: _controllers[_index],
                  maxLength: 500,
                  framed: false,
                  textInputAction: TextInputAction.done,
                  footer: Column(
                    children: [
                      Gap(Spacing.xl.h),
                      AppButton(
                        animateButton: false,
                        textColor: colorScheme.surface,
                        label:
                            _isLast
                                ? loc.healing_reflectionCompleteLabel
                                : loc.core_next,
                        onPressed:
                            _isLast
                                ? (_isSaving ? null : _completeStage)
                                : () => _go(_index + 1),
                        isLoading: _isLast && _isSaving,
                        size: ButtonSize.small,
                        elevation: 0,
                        height: OnboardingTokens.actionButtonHeight.h,
                      ),
                      if (_index > 0) ...[
                        Gap(Spacing.sm.h),
                        AppTextButton(
                          alignment: Alignment.center,
                          text: loc.flow_back,
                          fontSize: 12,
                          onPressed: () => _go(_index - 1),
                        ),
                      ],
                      Gap(Spacing.sm.h),
                      AppTextButton(
                        alignment: Alignment.center,
                        text: loc.healing_skipForNow,
                        fontSize: 12,
                        onPressed: () => Navigator.pop(context),
                      ),
                      // Spec 1 W9e: always here, whatever
                      // healing_ai_insights says.
                      Gap(Spacing.md.h),
                      const HealingNeedSupportLink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
