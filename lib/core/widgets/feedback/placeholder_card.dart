import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';

/// A still stand-in for a card whose content is on its way (owner
/// 2026-12-02): a light card with grey lines where the words will be, in
/// place of a spinner or a bar. It never moves, so it suits screens that
/// must not (Find support, §2.2). [lines]: each line's share of the width,
/// the first drawn a little taller, as a title.
class PlaceholderCard extends StatelessWidget {
  const PlaceholderCard({
    super.key,
    this.lines = const [0.55, 0.8, 0.4],
    this.padding = const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.lg,
    ),
  });

  final List<double> lines;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: Spacing.sm),
        padding: padding,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(BorderRadiusTokens.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, width) in lines.indexed) ...[
              if (i > 0) SizedBox(height: i == 1 ? Spacing.md : Spacing.sm),
              FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: width,
                child: Container(
                  height: i == 0 ? 14 : 12,
                  decoration: BoxDecoration(
                    color: scheme.onSurface.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(BorderRadiusTokens.sm),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
