// lib/features/me/presentation/widgets/know_yourself_card.dart
//
// Owner 2026-12-17: Me's "Know yourself" card, the Personal journal card's
// look. The attachment quiz is its first row (your style once taken);
// "Understand how you love" opens the Know yourself sheet without
// attachment, which is already just above.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/features/quiz/presentation/open_quiz.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KnowYourselfCard extends ConsumerWidget {
  const KnowYourselfCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final attachment =
        ref.watch(userQuizzesStatusProvider).valueOrNull?['attachment'];
    final savedAttachment =
        attachment?.completed == true ? attachment!.result : null;
    // Spec 5 (R5-6): communication and conflict wait for clinical sign-off;
    // the line names only what can be taken.
    final signedOff =
        ref.watch(quizClinicalSignoffProvider).valueOrNull ?? false;

    // The Personal journal card's shape, spacing and dividers.
    return CardInkWell(
      borderRadius: BorderRadiusTokens.floatingNavAll,
      enableFeedback: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: Spacing.sm.h),
          Semantics(
            header: true,
            child: Text(
              loc.profile_knowYourselfTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: Spacing.md.h),
          // Once taken, the row is your result: your style and its short
          // line; the attachment icon either way (owner 2026-12-17).
          SpaceRow(
            key: const ValueKey('first-quiz-row'),
            title:
                savedAttachment == null
                    ? loc.flow_firstQuiz
                    : attachmentDisplayName(loc, savedAttachment.resultType),
            subtitle:
                savedAttachment == null
                    ? loc.flow_firstQuizLine
                    : attachmentPoeticDescription(
                      loc,
                      savedAttachment.resultType,
                    ),
            subtitleMaxLines: 2,
            icon: Icons.all_inclusive,
            divider: true,
            onTap: () => openQuiz(context, 'attachment', attachment),
          ),
          SpaceRow(
            key: const ValueKey('know-yourself-love-row'),
            title: loc.me_knowYourselfLoveTitle,
            subtitle:
                signedOff
                    ? loc.me_knowYourselfLoveLine
                    : loc.me_knowYourselfLoveLineSoon,
            subtitleMaxLines: 2,
            icon: Icons.volunteer_activism_outlined,
            onTap: () => openQuizzes(context, showAttachment: false),
          ),
          SizedBox(height: Spacing.sm.h),
        ],
      ),
    );
  }
}
