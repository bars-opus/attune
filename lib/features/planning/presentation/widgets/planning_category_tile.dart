import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';

import '../../data/planning_models.dart';
import '../planning_ui.dart';

enum _TileAction { open, up, down, hide, unhide }

/// A category as Planning lists it: its icon in its colour, its name, how
/// many plans, a new-dot, and (on Planning) the ••• menu. Shared with the
/// calendar's "Start a plan" (owner 2026-12-08: look exactly the same).
class PlanningCategoryTile extends StatelessWidget {
  const PlanningCategoryTile({
    super.key,
    required this.category,
    required this.onOpen,
    this.onMoveUp,
    this.onMoveDown,
    this.onHide,
    this.onUnhide,
    this.showMenu = true,
  });

  final PlanningCategory category;
  final VoidCallback onOpen;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onHide;
  final VoidCallback? onUnhide;

  /// The ••• menu (Open, Move, Hide). Off where a tap is the only choice,
  /// like the calendar's "Start a plan".
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final n = category.entryCount;
    return CardInkWell(
      padding: const EdgeInsets.all(Spacing.sm),
      margin: EdgeInsets.only(bottom: .5.h),
      elevation: ElevationTokens.xs,
      child: InfoRowWidget(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        icon: planningIcon(category.icon),
        iconColor: colorScheme.background,
        backgroundColor: planningCategoryFill(context, category.color),
        // No Hero here (owner, 2026-10-16): with Recent at the top, the name
        // flying into the category screen looked wrong.
        title: category.name,
        subtitle: n == 1 ? '1 plan' : '$n plans',
        showDivider: false,
        onTap: onOpen,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (category.hasNew) const PlanningNewDot(),
            if (showMenu)
              GlassMenuButton<_TileAction>(
                tooltip: 'More for ${category.name}',
                // PopupMenuButton's own icon and colour.
                icon: Icon(
                  Icons.adaptive.more,
                  color: IconTheme.of(context).color,
                ),
                onSelected:
                    (a) => switch (a) {
                      _TileAction.open => onOpen(),
                      _TileAction.up => onMoveUp?.call(),
                      _TileAction.down => onMoveDown?.call(),
                      _TileAction.hide => onHide?.call(),
                      _TileAction.unhide => onUnhide?.call(),
                    },
                itemBuilder:
                    (_) => [
                      const GlassMenuItem(
                        value: _TileAction.open,
                        label: 'Open',
                      ),
                      if (onMoveUp != null)
                        const GlassMenuItem(
                          value: _TileAction.up,
                          label: 'Move up',
                        ),
                      if (onMoveDown != null)
                        const GlassMenuItem(
                          value: _TileAction.down,
                          label: 'Move down',
                        ),
                      if (onHide != null)
                        const GlassMenuItem(
                          value: _TileAction.hide,
                          label: 'Hide',
                        ),
                      if (onUnhide != null)
                        const GlassMenuItem(
                          value: _TileAction.unhide,
                          label: 'Show again',
                        ),
                    ],
              ),
          ],
        ),
      ),
    );
  }
}
