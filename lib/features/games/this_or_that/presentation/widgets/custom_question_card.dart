// lib/features/games/this_or_that/presentation/widgets/custom_question_card.dart

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/games/this_or_that/data/models/custom_question.dart';
import 'package:attune/features/games/this_or_that/domain/this_or_that_tones.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomQuestionCard extends ConsumerWidget {
  final CustomQuestion question;
  final bool isOwnQuestion;
  final VoidCallback? onDeleted;
  final VoidCallback? onPrivacyChanged;
  final VoidCallback? onReported;

  const CustomQuestionCard({
    super.key,
    required this.question,
    required this.isOwnQuestion,
    this.onDeleted,
    this.onPrivacyChanged,
    this.onReported,
  });

  String _toneDisplay(AppLocalizations l) {
    switch (question.tone) {
      case 'connecting':
        return '💙 ${thisOrThatToneName(l, 'connecting')}';
      case 'romantic':
        return '❤️ ${thisOrThatToneName(l, 'romantic')}';
      case 'playful':
        return '😄 ${thisOrThatToneName(l, 'playful')}';
      case 'spicy':
        return '🔥 ${thisOrThatToneName(l, 'spicy')}';
      case 'intimate':
        return '🌙 ${thisOrThatToneName(l, 'intimate')}';
      default:
        return question.tone;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: Spacing.md.h),
      padding: EdgeInsets.all(Spacing.md.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with tone and menu
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Spacing.sm.w,
                  vertical: Spacing.xs.h,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(BorderRadiusTokens.sm.r),
                ),
                child: Text(
                  _toneDisplay(l),
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const Spacer(),
              if (isOwnQuestion)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18),
                  onSelected: (value) async {
                    if (value == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder:
                            (context) => AlertDialog(
                              title: Text(l.games_thisOrThat_deleteQuestionTitle),
                              content: Text(
                                l.games_thisOrThat_deleteQuestionBody,
                              ),
                              actions: [
                                TextButton(
                                  onPressed:
                                      () => Navigator.pop(context, false),
                                  child: Text(l.games_thisOrThat_cancel),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  child: Text(l.games_thisOrThat_delete),
                                ),
                              ],
                            ),
                      );
                      if (confirm == true) {
                        await ref.read(
                          deleteCustomQuestionProvider(question.id).future,
                        );
                        onDeleted?.call();
                      }
                    } else if (value == 'toggle_privacy') {
                      await ref.read(
                        toggleCustomQuestionPrivacyProvider((
                          id: question.id,
                          isPrivate: !question.isPrivate,
                        )).future,
                      );
                      onPrivacyChanged?.call();
                    }
                  },
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          value: 'toggle_privacy',
                          child: Text(l.games_thisOrThat_shareOrPrivate),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            l.games_thisOrThat_delete,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                ),
              if (!isOwnQuestion)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18),
                  onSelected: (value) async {
                    if (value == 'report') {
                      final reason = await showDialog<String>(
                        context: context,
                        builder:
                            (context) => AlertDialog(
                              title: Text(l.games_thisOrThat_reportQuestion),
                              content: Text(l.games_thisOrThat_reportBody),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, null),
                                  child: Text(l.games_thisOrThat_cancel),
                                ),
                                TextButton(
                                  onPressed:
                                      () => Navigator.pop(
                                        context,
                                        'inappropriate',
                                      ),
                                  child: Text(l.games_thisOrThat_inappropriate),
                                ),
                                TextButton(
                                  onPressed:
                                      () => Navigator.pop(context, 'offensive'),
                                  child: Text(l.games_thisOrThat_offensive),
                                ),
                              ],
                            ),
                      );
                      if (reason != null) {
                        await ref.read(
                          reportCustomQuestionProvider((
                            id: question.id,
                            reason: reason,
                          )).future,
                        );
                        onReported?.call();
                      }
                    }
                  },
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          value: 'report',
                          child: Text(l.games_thisOrThat_report),
                        ),
                      ],
                ),
            ],
          ),
          Gap(Spacing.md.h),
          // Question text
          Text(
            question.questionText,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          Gap(Spacing.sm.h),
          // Options
          Row(
            children: [
              _buildOptionChip(question.optionA, question.emojiA, colorScheme),
              Gap(Spacing.md.w),
              _buildOptionChip(question.optionB, question.emojiB, colorScheme),
            ],
          ),
          Gap(Spacing.sm.h),
          // Usage count
          Text(
            l.games_thisOrThat_usedTimes(question.timesUsed),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionChip(String text, String? emoji, ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Spacing.sm.w,
        vertical: Spacing.xs.h,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.sm.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null && emoji.isNotEmpty) Text(emoji),
          if (emoji != null && emoji.isNotEmpty) Gap(Spacing.xs.w),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
