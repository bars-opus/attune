// lib/features/quiz/presentation/screens/quiz_result_screen.dart

import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/data/local/quiz_progress_store.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/presentation/widgets/spectrum_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuizResultScreen extends ConsumerStatefulWidget {
  final AttachmentResult result;
  final String quizType;

  const QuizResultScreen({
    super.key,
    required this.result,
    required this.quizType,
  });

  @override
  ConsumerState<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends ConsumerState<QuizResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _revealController;
  bool _showTypeName = false;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Stage 1: Type name fades in after 100ms
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _showTypeName = true;
        });
      }
    });

    // Stage 1 holds for 1.5 seconds
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() {
          _showDetails = true;
        });
        _revealController.forward();
      }
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CircleCloseButton(
          onPressed:
              () => _leave(),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Background (always visible)
            Container(
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                physics:
                    _showDetails ? null : const NeverScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.all(Spacing.lg.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title (fades in with details)
                      if (_showDetails)
                        FadeTransition(
                          opacity: _revealController,
                          child: Text(
                            loc.quiz_attachmentYourStyle,
                            style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ),
                      if (_showDetails) Gap(Spacing.md.h),

                      // Type name (large, Attune green)
                      if (_showTypeName)
                        FadeTransition(
                          opacity: AlwaysStoppedAnimation(1.0),
                          child: Text(
                            attachmentDisplayName(loc, widget.result.resultType),
                            style: textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),

                      if (_showDetails) ...[
                        Gap(Spacing.xl.h),

                        // Poetic description
                        Text(
                          attachmentPoeticDescription(loc, widget.result.resultType),
                          style: textTheme.bodyLarge,
                        ),

                        Gap(Spacing.xl.h),

                        // Spectrum section
                        Text(
                          loc.quiz_yourSpectrum,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Gap(Spacing.md.h),

                        // Spectrum bars (animated)
                        SpectrumBar(
                          label: loc.quiz_spectrumSecure,
                          percentage: widget.result.securePercentage,
                          color: _getSpectrumColor('secure'),
                          animation: _revealController,
                        ),
                        Gap(Spacing.sm.h),
                        SpectrumBar(
                          label: loc.quiz_spectrumAnxious,
                          percentage: widget.result.anxiousPercentage,
                          color: _getSpectrumColor('anxious'),
                          animation: _revealController,
                        ),
                        Gap(Spacing.sm.h),
                        SpectrumBar(
                          label: loc.quiz_spectrumAvoidant,
                          percentage: widget.result.avoidantPercentage,
                          color: _getSpectrumColor('avoidant'),
                          animation: _revealController,
                        ),
                        Gap(Spacing.sm.h),
                        SpectrumBar(
                          label: loc.quiz_spectrumFearful,
                          percentage: widget.result.fearfulPercentage,
                          color: _getSpectrumColor('fearful'),
                          animation: _revealController,
                        ),

                        Gap(Spacing.xl.h),

                        // What this means in practice
                        Text(
                          loc.quiz_attachmentInPractice,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Gap(Spacing.md.h),

                        // Practice bullets
                        ...attachmentPracticeBullets(loc, widget.result.resultType).map(
                          (bullet) => Padding(
                            padding: EdgeInsets.only(bottom: Spacing.md.h),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 18,
                                  color: colorScheme.primary,
                                ),
                                Gap(Spacing.sm.w),
                                Expanded(
                                  child: Text(
                                    bullet,
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Gap(Spacing.xl.h),

                        // Snapshot disclaimer
                        SemanticContainerWidget(
 title: '',
 content: '',
 icon: Icons.info_outline,
 backgroundColor: colorScheme.primary.withValues(alpha: 0.05),
 borderColor: Colors.transparent,
 iconColor: colorScheme.primary,
 textTheme: textTheme,
 child: Text(
                                  loc.quiz_attachmentSnapshot,
                                  style: textTheme.bodySmall,
                                ),
),

                        Gap(Spacing.md.h),

                        // Instrument caveat (Spec 5, research 06 §3 F9).
                        Text(
                          loc.quiz_attachmentCaveat,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),

                        Gap(Spacing.xl.h),

                        // Action buttons
                        _buildActionButtons(context),

                        Gap(Spacing.lg.h),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Loading overlay during reveal (prevents interaction)
            if (!_showDetails)
              Container(
                color: colorScheme.surface,
                child: const Center(child: SizedBox.shrink()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // No share action: an attachment result is about you (Spec 5, F9 (3)).
    return Column(
      children: [
        // Retake and Back buttons
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppLocalizations.of(context)!.quiz_retake,
                onPressed: () => _retakeQuiz(),
                size: ButtonSize.medium,
                customColor: colorScheme.surfaceContainerHighest,
                textColor: colorScheme.onSurface,
              ),
            ),
            Gap(Spacing.md.w),
            Expanded(
              child: AppButton(
                // Back to wherever the quiz or this result was opened
                // from (journal onboarding Spec 3, fix round 1, I-3).
                label: AppLocalizations.of(context)!.commonDone,
                onPressed: () => _leave(),
                size: ButtonSize.medium,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The quiz flow's routes, by name (app_router.dart).
  static const _quizFlow = {
    'quizEntry',
    'attachmentQuiz',
    'attachmentQuizLoading',
    'attachmentQuizResult',
  };

  /// Leaves the quiz flow only, landing where it was opened from; opened
  /// from the first route (Me, Profile), that is the first route, as before.
  void _leave() => Navigator.popUntil(
    context,
    (route) => route.isFirst || !_quizFlow.contains(route.settings.name),
  );

  void _retakeQuiz() async {
    // Clear any saved progress for this quiz
    final prefs = await SharedPreferences.getInstance();
    final progressStore = QuizProgressStore(prefs);
    await progressStore.clearProgress(widget.quizType);

    if (!mounted) return;
    // Leaves the quiz flow and starts it again on top of wherever it was
    // opened from (the journal, the relationship space, Me), rather than
    // replacing the whole stack (fix round 1, I-3).
    final router = GoRouter.of(context);
    _leave();
    router.pushNamed('quizEntry', extra: 'attachment');
  }

  Color _getSpectrumColor(String type) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (type) {
      case 'secure':
        return colorScheme.primary;
      case 'anxious':
        return Colors.orange;
      case 'avoidant':
        return Colors.blue;
      case 'fearful':
        return Colors.purple;
      default:
        return colorScheme.primary;
    }
  }
}
