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
  });

  final String title;
  final IconData? icon;

  /// How this part works, in plain words: what choosing something here does.
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return CardInkWell(
      elevation: 0,
      // Each field its own screen-reader node.
      semanticContainer: false,
      margin: const EdgeInsets.only(bottom: Spacing.md),
      padding: const EdgeInsets.fromLTRB(
        Spacing.md,
        Spacing.md,
        Spacing.md,
        Spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The icon, the title (a heading screen readers can jump to)
          // and how this part works: the app's row.
          Semantics(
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
          ),
          const SizedBox(height: Spacing.sm),
          // Each field its own screen-reader node, as outside a card.
          for (final c in children) Semantics(container: true, child: c),
        ],
      ),
    );
  }
}
