import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:flutter/material.dart';

/// A section title with its rows in one CardInkWell, as in Settings and
/// the notes lists. Rows bring their own dividers.
///
/// [animated] (rows keyed): rows that come and go open and close, and move
/// into place (AnimatedKeyedColumn); under an AnimatedKeyedTravel, a row
/// moving to another section glides there. An animated section given no
/// rows closes as a whole (title and card), then calls [onClosed]; with
/// [appear], a section new to a list on screen grows open (NoteSections).
class NoteSection extends StatelessWidget {
  const NoteSection({
    super.key,
    required this.title,
    required this.children,
    this.animated = false,
    this.appear = false,
    this.onClosed,
  });
  final String title;
  final List<Widget> children;
  final bool animated;
  final bool appear;
  final VoidCallback? onClosed;

  /// A row flying between sections (AnimatedKeyedTravel.decorate): lifted
  /// on a card of its own, as its section's card stays behind.
  static Widget rowInFlight(BuildContext context, Widget row) => Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: ElevationTokens.sm,
        borderRadius: BorderRadiusTokens.lgAll,
        clipBehavior: Clip.antiAlias,
        child: row,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (animated) {
      return AnimatedKeyedColumn(
        appear: appear,
        onEmptied: onClosed,
        children: [
          if (children.isNotEmpty) KeyedSubtree(key: ValueKey('note-section-$title'), child: _section(theme)),
        ],
      );
    }
    return _section(theme);
  }

  Widget _section(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.md, Spacing.lg, 0),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ),
        Padding(
          padding: Spacing.allMd,
          // Full width even when it only holds a short line ("Nothing
          // planned today."), so every section's card lines up.
          child: SizedBox(
            width: double.infinity,
            child: CardInkWell(
              margin: EdgeInsets.zero,
              child: animated
                  ? AnimatedKeyedColumn(crossAxisAlignment: CrossAxisAlignment.start, children: children)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: children,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
