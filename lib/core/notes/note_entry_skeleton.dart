import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// A note page on its way (owner 2026-12-06): a title, its date line, a few
/// lines of writing and a block card, where the real page will appear. One
/// look for both journals' entries (a Planning plan with its flights, goals
/// or lists; a personal journal entry), never a spinner.
class NoteEntrySkeleton extends StatelessWidget {
  const NoteEntrySkeleton({super.key, this.label});

  /// What screen readers hear, once: e.g. "Loading plan".
  final String? label;

  static const _gap = SizedBox(height: Spacing.sm);

  @override
  Widget build(BuildContext context) => Semantics(
    label: label ?? l10nOf(context).core_loading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppContentWidth.padded(context, Spacing.allMd),
        children: [
          // Title, then its date line.
          const SchimmerSkeletonBar(
            widthFactor: 0.6,
            barHeight: 24,
            lineHeight: 32,
          ),
          const SchimmerSkeletonBar(widthFactor: 0.3, barHeight: 12),
          const SizedBox(height: Spacing.lg),
          // A few lines of writing.
          for (final w in const [1.0, 0.94, 0.88, 0.55])
            SchimmerSkeletonBar(widthFactor: w, barHeight: 12),
          const SizedBox(height: Spacing.md),
          // A block (a list, a flight, a goal): a card of rows.
          CardInkWell(
            // Flat, as the workspace's blocks.
            elevation: 0,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.xs,
              ),
              child: Column(
                children: [
                  for (final w in const [0.5, 0.65, 0.4])
                    SchimmerSkeletonRowLines(title: w, subtitle: 0.25),
                  _gap,
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          for (final w in const [0.9, 0.7])
            SchimmerSkeletonBar(widthFactor: w, barHeight: 12),
        ],
      ),
    ),
  );
}
