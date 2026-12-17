// lib/features/quiz/presentation/screens/communication_style_result_screen.dart

import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../domain/models/communication_style_result.dart';
import '../widgets/quiz_result_page.dart';
import '../widgets/quiz_result_reveal.dart';
import '../widgets/share_quiz_button.dart';
import '../widgets/confirm_retake.dart';
import '../widgets/quiz_data_use.dart';

class CommunicationStyleResultScreen extends ConsumerStatefulWidget {
  final CommunicationStyleResult result;

  const CommunicationStyleResultScreen({
    super.key,
    required this.result,
    this.reveal = false,
  });

  /// True right after finishing: the result card is revealed first.
  final bool reveal;

  @override
  ConsumerState<CommunicationStyleResultScreen> createState() =>
      _CommunicationStyleResultScreenState();
}

class _CommunicationStyleResultScreenState
    extends ConsumerState<CommunicationStyleResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _revealController;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  bool _showDetails = false;

  /// The card is face up: the rest of the result follows.
  void _onRevealed() {
    if (!mounted) return;
    setState(() => _showDetails = true);
    _revealController.forward();
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryDisplay = widget.result.getPrimaryDisplay();
    final summary = widget.result.getSummary();
    final description = widget.result.getDescription();
    final sortedData = widget.result.spectrumData;

    return QuizResultPage(
      onClose: () => Navigator.popUntil(context, (route) => route.isFirst),
      header: [
        // Your card (owner 2026-12-16).
        QuizResultReveal(
          icon: Icons.forum_outlined,
          eyebrow: 'Your communication style',
          title: primaryDisplay,
          subtitle: summary,
          reveal: widget.reveal,
          onRevealed: _onRevealed,
        ),
        Gap(Spacing.xl.h),
        QuizSpectrumStrip(
          animation: _revealController,
          items: [
            for (final item in sortedData)
              QuizSpectrumItem(
                label: item['label'] as String,
                value: item['value'] as int,
                main: item['key'] == widget.result.primary,
              ),
          ],
        ),
      ],
      sheet: _showDetails
          ? FadeTransition(
              opacity: _revealController,
              child: Builder(
                builder: (context) {
                  final colorScheme = Theme.of(context).colorScheme;
                  final textTheme = Theme.of(context).textTheme;
                  return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Description
                Text(
                  'What this means',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Gap(Spacing.md.h),
                Text(
                  description,
                  style: textTheme.bodyMedium,
                ),
                Gap(Spacing.xl.h),
                // Limitation note
                SemanticContainerWidget(
 title: '',
 content: '',
 icon: Icons.info_outline,
 backgroundColor: colorScheme.primary.withValues(alpha: 0.05),
 borderColor: Colors.transparent,
 iconColor: colorScheme.primary,
 textTheme: textTheme,
 child: Text(
                          'This reflects how you answered today. Communication can change with context, safety, culture, and relationship dynamics.',
                          style: textTheme.bodySmall,
                        ),
),
                Gap(Spacing.xl.h),
                // Actions
                ShareQuizButton(
                  quizType: 'communication',
                  result: widget.result,
                ),
                Gap(Spacing.md.h),
                // Outlined Retake; no Back to profile, the close icon
                // leaves (owner 2026-12-17).
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: 'Retake quiz',
                    onPressed: () async {
                      if (!await confirmRetake(context)) return;
                      if (!context.mounted) return;
                      context.pushReplacementNamed('communicationStyleQuiz');
                    },
                    size: ButtonSize.medium,
                    variant: ButtonVariant.outline,
                  ),
                ),
                // How this result is used, with room after the button
                // (owner 2026-12-17).
                Gap(Spacing.lg.h),
                QuizDataUseLink(
                  label: 'How your communication result is used',
                  notes: styleQuizDataUse('communication'),
                ),
              ],
                  );
                },
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
