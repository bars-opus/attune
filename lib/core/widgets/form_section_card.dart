import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';

/// Related fields of a form or sheet together on one flat card (owner
/// 2026-12-06): an icon and a title (a heading screen readers can jump to),
/// a line on how this part works, then the fields. No elevation: the card
/// groups, it doesn't float. Use it wherever a sheet would otherwise be one
/// long run of fields.
class FormSectionCard extends StatelessWidget {
  const FormSectionCard({
    super.key,
    required this.title,
    required this.children,
    this.icon,
    this.hint,
    this.headingBelow = false,
  });

  final String title;
  final IconData? icon;

  /// How this part works, in plain words: what choosing something here does.
  final String? hint;
  final List<Widget> children;

  /// Only the hint, as plain text under the fields (owner 2026-12-08, the
  /// reminder sheet); [title] is then not shown. Default: icon, title and
  /// hint above the fields.
  final bool headingBelow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The icon, the title (a heading screen readers can jump to) and how
    // this part works: the app's row.
    final heading = Semantics(
            container: true,
            child: InfoRowWidget(
              icon: icon,
              // No icon: no leading space (as Recent's rows).
              leadingWidget: icon == null ? const SizedBox.shrink() : null,
              avatarRadius: icon == null ? 0 : null,
              iconSize: icon == null ? 0 : null,
              iconColor: scheme.primary,
              backgroundColor: scheme.primary.withValues(alpha: 0.1),
              title: title,
              titleBuilder:
                  (t) => Semantics(container: true, header: true, child: t),
              titleStyle: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
              subtitle: hint ?? '',
              subtitleStyle: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              subTitleMaxLines: 4,
              padding: EdgeInsets.zero,
              showDivider: false,
              disableTrailing: true,
            ),
          );
    return CardInkWell(
      elevation: 0,
      // Each field its own screen-reader node.
      semanticContainer: false,
      margin: const EdgeInsets.only(bottom: Spacing.md),
      padding: EdgeInsets.fromLTRB(
        Spacing.md,
        // Hint below: the sheet cards' usual Spacing.lg top and bottom.
        headingBelow ? Spacing.lg : Spacing.md,
        Spacing.md,
        headingBelow ? Spacing.lg : Spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!headingBelow) ...[heading, const SizedBox(height: Spacing.sm)],
          // Each field its own screen-reader node, as outside a card.
          for (final c in children) Semantics(container: true, child: c),
          // Below the fields it's just the line on how it works, as plain
          // text: no title (owner 2026-12-08).
          if (headingBelow && hint != null) ...[
            const SizedBox(height: Spacing.sm),
            Text(
              hint!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
