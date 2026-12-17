import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/stories/presentation/widgets/story_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The Couples screen while its first load is on the way (owner
/// 2026-12-04: the screen's own shape, not a spinner): my story ring, the
/// chat card, the journals card and the together card, each where the real
/// one lands. Screen readers hear "Loading chat" once.
class ConversationsSkeleton extends StatelessWidget {
  const ConversationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final avatar = 45.h;
    return Semantics(
      label: AppLocalizations.of(context)!.chat_loading,
      child: ExcludeSemantics(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: AppContentWidth.padded(
            context,
            const EdgeInsets.all(Spacing.md),
          ),
          children: [
            // My story ring (StoryRingsRow's box, + overhang included).
            Padding(
              padding: const EdgeInsets.only(top: Spacing.sm),
              child: Container(
                height: kStoryRingMineExtent,
                alignment: AlignmentDirectional.topStart,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: const SchimmerSkeleton(
                  width: kStoryRingOuterDiameter,
                  height: kStoryRingOuterDiameter,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // The chat: avatar, the couple's name and two preview lines.
            CardInkWell(
              borderRadius: BorderRadiusTokens.floatingNavAll,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SchimmerSkeleton(
                    width: avatar,
                    height: avatar,
                    shape: BoxShape.circle,
                  ),
                  Gap(Spacing.md.w),
                  const Expanded(
                    child: Column(
                      children: [
                        SchimmerSkeletonRowLines(title: 0.45, subtitle: 0.95),
                        SchimmerSkeletonBar(
                          widthFactor: 0.6,
                          barHeight: 10,
                          lineHeight: 17,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The journals: two rows, divided as the real ones are.
            CardInkWell(
              borderRadius: BorderRadiusTokens.floatingNavAll,
              child: Column(
                children: [
                  for (final (i, widths) in const [
                    (0, (0.7, 0.8)),
                    (1, (0.5, 0.75)),
                  ]) ...[
                    _IconRow(title: widths.$1, subtitle: widths.$2),
                    if (i == 0) const AppDivider(),
                  ],
                ],
              ),
            ),
            // Together: the days count beside Calendar, then one event row.
            CardInkWell(
              borderRadius: BorderRadiusTokens.floatingNavAll,
              child: Column(
                children: [
                  Row(
                    children: [
                      SchimmerSkeleton(width: 120.w, height: 40, raduis: 8),
                      const Spacer(),
                      SchimmerSkeleton(width: 72.w, height: 16, raduis: 6),
                    ],
                  ),
                  const Gap(Spacing.lg),
                  Row(
                    children: [
                      SchimmerSkeleton(
                        width: avatar,
                        height: avatar,
                        shape: BoxShape.circle,
                      ),
                      Gap(Spacing.md.w),
                      const Expanded(
                        child: SchimmerSkeletonRowLines(
                          title: 0.55,
                          subtitle: 0.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A journal row: its leading icon, then a title and a line.
class _IconRow extends StatelessWidget {
  const _IconRow({required this.title, required this.subtitle});

  final double title;
  final double subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
    child: Row(
      children: [
        const SchimmerSkeleton(width: 28, height: 28, raduis: 8),
        Gap(Spacing.md.w),
        Expanded(
          child: SchimmerSkeletonRowLines(title: title, subtitle: subtitle),
        ),
      ],
    ),
  );
}
