// lib/features/healing/presentation/screens/healing_readiness_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:attune/features/healing/domain/services/readiness_scoring_service.dart';
import 'package:attune/features/healing/presentation/providers/healing_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HealingReadinessScreen extends ConsumerStatefulWidget {
  final HealingJourney journey;

  const HealingReadinessScreen({super.key, required this.journey});

  @override
  ConsumerState<HealingReadinessScreen> createState() =>
      _HealingReadinessScreenState();
}

class _HealingReadinessScreenState
    extends ConsumerState<HealingReadinessScreen> {
  final Map<String, dynamic> _answers = {};
  bool _isSubmitting = false;
  Map<String, dynamic>? _result;
  static String _scaleLabel(AppLocalizations loc, int index) {
    switch (index) {
      case 0:
        return loc.healing_scaleNotAtAll;
      case 1:
        return loc.healing_scaleALittle;
      case 2:
        return loc.healing_scaleSomewhat;
      case 3:
        return loc.healing_scaleMostly;
      default:
        return loc.healing_scaleCompletely;
    }
  }

  static const List<String> _questionKeys = [
    'q1',
    'q2',
    'q3',
    'q4',
    'q5',
    'q6',
    'q7',
  ];

  static String _questionText(AppLocalizations loc, String key) {
    switch (key) {
      case 'q1':
        return loc.healing_readinessQ1;
      case 'q2':
        return loc.healing_readinessQ2;
      case 'q3':
        return loc.healing_readinessQ3;
      case 'q4':
        return loc.healing_readinessQ4;
      case 'q5':
        return loc.healing_readinessQ5;
      case 'q6':
        return loc.healing_readinessQ6;
      default:
        return loc.healing_readinessQ7;
    }
  }

  bool get _allAnswered => _questionKeys.every(_answers.containsKey);

  Future<void> _submitReadiness() async {
    if (!_allAnswered || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final result = await ref.read(
        submitReadinessProvider((
          journeyId: widget.journey.id,
          answers: Map.from(_answers),
        )).future,
      );

      setState(() {
        _result = result;
        _isSubmitting = false;
      });
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healing_submitFailed('$e'),
            ),
          ),);
      }
    }
  }

  Widget _buildScaleRow(String key, String text) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentValue = _answers[key] as int?;

    return Container(
      padding: EdgeInsets.all(Spacing.md.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: textTheme.bodyMedium),
          Gap(Spacing.md.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              final value = index + 1;
              final isSelected = currentValue == value;
              final label = _scaleLabel(AppLocalizations.of(context)!, index);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _answers[key] = value;
                  });
                },
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isSelected
                                ? colorScheme.primary.withValues(alpha: 0.2)
                                : Colors.transparent,
                        border: Border.all(
                          color:
                              isSelected
                                  ? colorScheme.primary
                                  : colorScheme.outline.withValues(alpha: 0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$value',
                          style: TextStyle(
                            fontWeight:
                                isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                            color: isSelected ? colorScheme.primary : null,
                          ),
                        ),
                      ),
                    ),
                    Gap(Spacing.xs.h),
                    Text(
                      label,
                      style: textTheme.labelSmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;

    if (_result != null) {
      return _buildResultScreen(colorScheme, textTheme);
    }

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(loc.healing_stageTitleReadiness),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.healing_stageOfFive(5),
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.md.h),
            Text(
              loc.healing_readinessHeading,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.sm.h),
            Text(
              loc.healing_readinessDisclaimer,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Gap(Spacing.xl.h),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children:
                      _questionKeys.map((key) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: Spacing.md.h),
                          child: _buildScaleRow(key, _questionText(loc, key)),
                        );
                      }).toList(),
                ),
              ),
            ),

            Gap(Spacing.md.h),

            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: loc.healing_readinessCompleteWithoutScore,
                    onPressed:
                        _isSubmitting
                            ? null
                            : () async {
                              setState(() => _isSubmitting = true);
                              try {
                                await ref.read(
                                  completeReadinessWithoutScoreProvider(
                                    widget.journey.id,
                                  ).future,
                                );
                                if (!context.mounted) return;
                                Navigator.pop(context, true);
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      loc.healing_completeFailed('$e'),
                                    ),
                                  ),
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _isSubmitting = false);
                                }
                              }
                            },
                    size: ButtonSize.medium,
                    customColor: colorScheme.surfaceContainerHighest,
                    textColor: colorScheme.onSurface,
                  ),
                ),
                Gap(Spacing.md.w),
                Expanded(
                  child: AppButton(
                    label: loc.healing_readinessSubmit,
                    onPressed:
                        _allAnswered && !_isSubmitting
                            ? _submitReadiness
                            : null,
                    size: ButtonSize.medium,
                    isLoading: _isSubmitting,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen(ColorScheme colorScheme, TextTheme textTheme) {
    final score = _result?['score'] as int? ?? 0;
    final isEligible = _result?['is_eligible'] as bool? ?? false;
    final loc = AppLocalizations.of(context)!;
    final message = ReadinessScoringService.resultMessageFor(loc, _result);

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(loc.healing_readinessDoneTitle),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isEligible
                        ? colorScheme.primary.withValues(alpha: 0.1)
                        : colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.3,
                        ),
                border: Border.all(
                  color:
                      isEligible
                          ? colorScheme.primary
                          : colorScheme.outline.withValues(alpha: 0.2),
                  width: 4,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$score',
                      style: textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isEligible ? colorScheme.primary : null,
                      ),
                    ),
                    Text(
                      loc.healing_readinessScoreLabel,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Gap(Spacing.xl.h),
            Text(
              message,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Gap(Spacing.sm.h),
            Text(
              loc.healing_readinessScoringVersion(
                ReadinessScoringService.scoringVersion,
              ),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
                fontStyle: FontStyle.italic,
              ),
            ),
            Gap(Spacing.xl.h),
            Text(
              loc.healing_readinessNotClinical,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            Gap(Spacing.xl.h),
            AppButton(
              label:
                  isEligible
                      ? loc.healing_readinessToCompletion
                      : loc.healing_readinessBack,
              onPressed:
                  () => Navigator.popUntil(context, (route) => route.isFirst),
              size: ButtonSize.medium,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
