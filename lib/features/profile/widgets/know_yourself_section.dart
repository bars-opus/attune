// lib/features/profile/presentation/widgets/know_yourself_section.dart

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/open_quiz.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KnowYourselfSection extends ConsumerWidget {
  const KnowYourselfSection({
    super.key,
    this.inSheet = false,
    this.showAttachment = true,
  });

  /// Off from Me's Know yourself card, which has the attachment quiz as
  /// its own row just above (owner 2026-12-17).
  final bool showAttachment;

  /// Me's quiz sheet (owner 2026-12-16): the title above with a divider,
  /// no card, and each quiz as the Healing "What happened?" pill. The
  /// profile keeps its card.
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final quizStatusAsync = ref.watch(userQuizzesStatusProvider);
    // Spec 5 (R5-6): communication and conflict wait for clinical sign-off.
    final signedOff =
        ref.watch(quizClinicalSignoffProvider).valueOrNull ?? false;

    if (inSheet) return _sheet(context, loc, quizStatusAsync, signedOff);

    return Container(
      padding: EdgeInsets.all(Spacing.md.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.profile_knowYourselfTitle,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          Gap(Spacing.md.h),

          quizStatusAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: ErrorStateWidget.from(error)),
            data:
                (quizStatus) => Column(
                  children: [
                    _buildQuizTile(
                      context,
                      title: loc.profile_attachmentStyle,
                      isCompleted: quizStatus['attachment']?.completed ?? false,
                      resultType: quizStatus['attachment']?.displayName,
                      onTap:
                          () => openQuiz(context, 'attachment', quizStatus['attachment']),
                    ),
                    AppDivider(
                      height: 32,
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.1),
                    ),
                    _buildQuizTile(
                      context,
                      title: loc.profile_loveLanguage,
                      startLabel: loc.profile_loveLanguageStart,
                      isCompleted:
                          quizStatus['love_language']?.completed ?? false,
                      resultType: quizStatus['love_language']?.displayName,
                      // Spec 5 (R5-5): no quiz intro; it is a short editor
                      // that can be changed any time.
                      onTap: () => openQuiz(
                      context,
                      'love_language',
                      quizStatus['love_language'],
                    ),
                    ),
                    AppDivider(
                      height: 32,
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.1),
                    ),
                    _buildQuizTile(
                      context,
                      title: loc.profile_communicationStyle,
                      comingSoon: !signedOff,
                      isCompleted:
                          quizStatus['communication']?.completed ?? false,
                      resultType: quizStatus['communication']?.displayName,
                      onTap:
                          () => openQuiz(context, 'communication', quizStatus['communication']),
                    ),
                    AppDivider(
                      height: 32,
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.1),
                    ),
                    _buildQuizTile(
                      context,
                      title: loc.profile_conflictStyle,
                      comingSoon: !signedOff,
                      isCompleted: quizStatus['conflict']?.completed ?? false,
                      resultType: quizStatus['conflict']?.displayName,
                      onTap:
                          () => openQuiz(context, 'conflict', quizStatus['conflict']),
                    ),
                  ],
                ),
          ),
        ],
      ),
    );
  }

  Widget _sheet(
    BuildContext context,
    AppLocalizations loc,
    AsyncValue<Map<String, QuizCompletionStatus>> quizStatusAsync,
    bool signedOff,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget pill({
      required String title,
      required IconData icon,
      required bool isCompleted,
      required VoidCallback onTap,
      bool comingSoon = false,
      String? startLabel,
    }) => AppChoiceCard(
      label: title,
      helper:
          comingSoon
              ? loc.profile_comingSoon
              : isCompleted
              ? loc.profile_viewYourResult
              : startLabel ?? loc.profile_startQuiz,
      // Small under the words (owner 2026-12-16).
      helperStyle: theme.textTheme.bodySmall,
      selected: false,
      pill: true,
      centered: true,
      large: true,
      indicator: false,
      enabled: !comingSoon,
      // The arrow's colour, not primary (owner 2026-12-16).
      leading: Icon(icon, size: 24, color: scheme.onSurfaceVariant),
      // The platform's own forward arrow (owner 2026-12-16).
      trailing: Icon(
        Icons.adaptive.arrow_forward,
        size: 22,
        color: scheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Room above the title (owner 2026-12-17).
        Gap(Spacing.md.h),
        // Centred in the Quizzes sheet (owner 2026-12-17).
        Text(
          loc.profile_knowYourselfTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        // A smaller gap to the first option (owner 2026-12-16).
        AppDivider(
          height: 16,
          padding: EdgeInsets.zero,
          color: scheme.outline.withValues(alpha: 0.1),
        ),
        quizStatusAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: ErrorStateWidget.from(error)),
          data:
              // No inset of their own; the sheet's 16 sides are enough
              // (owner 2026-12-16).
              (quizStatus) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showAttachment)
                  pill(
                    title: loc.profile_attachmentStyle,
                    icon: Icons.all_inclusive,
                    isCompleted: quizStatus['attachment']?.completed ?? false,
                    onTap:
                        () => openQuiz(context, 'attachment', quizStatus['attachment']),
                  ),
                  pill(
                    title: loc.profile_loveLanguage,
                    icon: Icons.volunteer_activism_outlined,
                    startLabel: loc.profile_loveLanguageStart,
                    isCompleted:
                        quizStatus['love_language']?.completed ?? false,
                    onTap: () => openQuiz(
                      context,
                      'love_language',
                      quizStatus['love_language'],
                    ),
                  ),
                  pill(
                    title: loc.profile_communicationStyle,
                    icon: Icons.forum_outlined,
                    comingSoon: !signedOff,
                    isCompleted:
                        quizStatus['communication']?.completed ?? false,
                    onTap:
                        () => openQuiz(context, 'communication', quizStatus['communication']),
                  ),
                  pill(
                    title: loc.profile_conflictStyle,
                    icon: Icons.handshake_outlined,
                    comingSoon: !signedOff,
                    isCompleted: quizStatus['conflict']?.completed ?? false,
                    onTap:
                        () => openQuiz(context, 'conflict', quizStatus['conflict']),
                  ),
                ],
              ),
        ),
      ],
    );
  }

  Widget _buildQuizTile(
    BuildContext context, {
    required String title,
    required bool isCompleted,
    String? resultType,
    required VoidCallback onTap,
    bool comingSoon = false,
    String? startLabel,
  }) {
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (comingSoon) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Spacing.sm.h),
        child: Row(
          children: [
            Expanded(child: Text(title, style: textTheme.titleMedium)),
            Text(
              loc.profile_comingSoon,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: Spacing.sm.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  if (isCompleted && resultType != null)
                    Text(
                      resultType,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ),
            if (isCompleted)
              Row(
                children: [
                  Text(
                    loc.profile_viewResult,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                  Gap(Spacing.xs.w),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ],
              )
            else
              Row(
                children: [
                  Text(
                    startLabel ?? loc.profile_startQuiz,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Gap(Spacing.xs.w),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
