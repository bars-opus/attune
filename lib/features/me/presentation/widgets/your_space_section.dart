import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/utils/exports/export_screens.dart' show RouteNames;
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/healing/presentation/providers/healing_providers.dart';
import 'package:attune/features/healing/presentation/widgets/healing_self_report_sheet.dart';
import 'package:attune/features/me/presentation/widgets/healing_choice_sheet.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart'
    show planningCategoryFill;
import 'package:attune/features/profile/widgets/know_yourself_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The space's heading with a way to Settings (Spec 1 §3.10, §3.8 R3).
class SpaceHeader extends StatelessWidget {
  const SpaceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              loc.flow_spaceTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: loc.flow_settingsTooltip,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.pushNamed('settings'),
        ),
      ],
    );
  }
}

/// "Your space" (Spec 1 §3.10 rows; §3.8 R3): Journal, Quizzes, Healing,
/// on Me and on the Relationship space alike. [extraRows] go last.
class YourSpaceSection extends ConsumerWidget {
  const YourSpaceSection({
    super.key,
    this.extraRows = const [],
    this.showJournal = true,
    this.showQuizzes = true,
  });

  final List<Widget> extraRows;

  /// Me has its own Know yourself card above (owner 2026-12-17): no
  /// Quizzes tile, and Healing spans the top of the grid.
  final bool showQuizzes;

  /// Me has its own Personal journal card above (owner 2026-12-15).
  final bool showJournal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    // A grid of cards, one per item (owner 2026-12-15): each the tinted
    // circle the calendar and the kinds of day use, its name, its line.
    return SpaceGrid(
      wideFirst: !showJournal && !showQuizzes,
      children: [
        if (showJournal)
          SpaceRow(
          title: loc.flow_spaceJournal,
          subtitle: loc.flow_spaceJournalLine,
          icon: Icons.menu_book_outlined,
          tone: 'green',
          onTap: () => context.pushNamed('reflectionJournal'),
        ),
        if (showQuizzes)
          SpaceRow(
            title: loc.flow_spaceQuizzes,
            subtitle: loc.flow_spaceQuizzesLine,
            icon: Icons.psychology_outlined,
            tone: 'violet',
            onTap: () => openQuizzes(context),
          ),
        SpaceRow(
          title: loc.flow_spaceHealing,
          subtitle: loc.flow_spaceHealingLine,
          icon: Icons.healing_outlined,
          tone: 'rose',
          // Spec 1 W7a: a breakup or a loss, asked first (flag on).
          onTap: () => openHealingOrGrief(context, ref),
        ),
        ...extraRows,
      ],
    );
  }
}

/// [children] as a grid of their own cards: two across, one with large
/// text or on a narrow screen; a row's cards share its height. A
/// [SpaceRow] inside draws itself as a card.
class SpaceGrid extends StatelessWidget {
  const SpaceGrid({super.key, required this.children, this.wideFirst = false});

  final List<Widget> children;

  /// The first card spans the whole top row (owner 2026-12-17: Healing on
  /// Me); the rest follow two across.
  final bool wideFirst;

  /// The corners inside the group, and the gap between its cards.
  static const double _inner = 6;
  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(10) / 10 > 1.3;
    return LayoutBuilder(
      builder: (context, box) {
        final across = big || box.maxWidth < 320 ? 1 : 2;
        // Each row's children, by index: the wide one alone first.
        final layout = <List<int>>[
          if (wideFirst && children.isNotEmpty) [0],
          for (
            var i = wideFirst && children.isNotEmpty ? 1 : 0;
            i < children.length;
            i += across
          )
            [for (var j = i; j < i + across && j < children.length; j++) j],
        ];
        final count = layout.length;
        const outer = Radius.circular(BorderRadiusTokens.xl);
        const inner = Radius.circular(_inner);
        // Only the group's own corners are round (owner 2026-12-15): it
        // reads as one card cut into pieces.
        BorderRadius cornersOf(int row, int col, int width) {
          final top = row == 0;
          final bottom = row == count - 1;
          final start = col == 0;
          final end = col == width - 1;
          return BorderRadius.only(
            topLeft: top && start ? outer : inner,
            topRight: top && end ? outer : inner,
            bottomLeft: bottom && start ? outer : inner,
            bottomRight: bottom && end ? outer : inner,
          );
        }

        final rows = <Widget>[];
        for (var r = 0; r < count; r++) {
          final wide = wideFirst && r == 0;
          final width = wide ? 1 : across;
          final cells = layout[r];
          rows.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: r == count - 1 ? Spacing.md.h : _gap,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < width; c++) ...[
                      if (c > 0) const SizedBox(width: _gap),
                      Expanded(
                        child:
                            c < cells.length
                                ? _SpaceTiles(
                                  corners: cornersOf(r, c, width),
                                  child: children[cells[c]],
                                )
                                : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

/// Marks a [SpaceRow] as a grid card, with its corners in the group.
class _SpaceTiles extends InheritedWidget {
  const _SpaceTiles({required this.corners, required super.child});

  final BorderRadius corners;

  static BorderRadius? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SpaceTiles>()?.corners;

  @override
  bool updateShouldNotify(_SpaceTiles oldWidget) =>
      oldWidget.corners != corners;
}


/// One row of the space: InfoRowWidget, labelled as one button, lines that
/// wrap at large text.
class SpaceRow extends StatelessWidget {
  const SpaceRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.divider = false,
    this.padding = EdgeInsets.zero,
    this.tone = 'slate',
    this.subtitleMaxLines = 4,
  });

  /// The line under the title wraps to at most this many lines.
  final int subtitleMaxLines;

  /// Its colour in a [SpaceGrid]: a Planning colour token (planningCategoryFill).
  final String tone;

  /// Around the row. None in a card, as the couples journal card's rows;
  /// a sheet's list gives its rows some.
  final EdgeInsetsGeometry padding;

  /// A line under the row, before the next one in its card (owner
  /// 2026-12-15); the last row of a card has none.
  final bool divider;

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final corners = _SpaceTiles.of(context);
    if (corners != null) return _tile(context, corners);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: InfoRowWidget(
        title: title,
        subtitle: subtitle,
        icon: icon,
        // Couples' rows: the icon plain and quiet, no circle behind it.
        iconColor: Theme.of(context).colorScheme.onSurfaceVariant.withValues(
          alpha: 0.4,
        ),
        showAvatar: false,
        onTap: onTap,
        showDivider: divider,
        showTrailingArrow: true,
        titleMaxLines: 3,
        subTitleMaxLines: subtitleMaxLines,
        padding: padding,
      ),
    );
  }

  /// Its own card in a [SpaceGrid]: the icon in its colour, the name, the
  /// line. No circle behind the icon (owner 2026-12-16).
  Widget _tile(BuildContext context, BorderRadius corners) {
    final theme = Theme.of(context);
    return CardInkWell(
      margin: EdgeInsets.zero,
      borderRadius: corners,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        // Taller tiles (owner 2026-12-15).
        vertical: Spacing.xl,
      ),
      onTap: onTap,
      child: Semantics(
        button: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The tone's bright colour, deepened only as far as a bare icon
            // needs to stay readable (3:1) on the card.
            Icon(icon, size: 36, color: planningCategoryFill(context, tone)),
            const SizedBox(height: Spacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              // Larger, with the larger icon (owner 2026-12-16).
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: Spacing.xs),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The quizzes, in a sheet: "Know yourself" (today's list, same gates).
/// The quiz sheet's height (16 more for the gap over its title): four
/// pills, or one (86) fewer without the
/// attachment row (owner 2026-12-17).
double quizzesSheetMaxHeight({required bool showAttachment}) =>
    showAttachment ? 536 : 450;

/// [showAttachment] off from Me's Know yourself card (owner 2026-12-17).
Future<void> openQuizzes(
  BuildContext context, {
  bool showAttachment = true,
}) =>
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      // Shorter, its pills' height (owner 2026-12-16); it grows with large
      // text and scrolls past that.
      maxHeight: quizzesSheetMaxHeight(showAttachment: showAttachment),
      // 16 at the sides, not the sheet's 24 (owner 2026-12-16).
      padding: Spacing.md,
      widget: SingleChildScrollView(
        child: KnowYourselfSection(
          inSheet: true,
          showAttachment: showAttachment,
        ),
      ),
    );

/// Healing, as today's personal-mode entry does it (ChatCouplesLockedScreen):
/// the journey if one is under way, else the self-report sheet first.
Future<void> openHealing(BuildContext context, WidgetRef ref) async {
  final colorScheme = Theme.of(context).colorScheme;
  final active = await ref.read(hasActiveSoloHealingJourneyProvider.future);
  if (!context.mounted) return;
  if (active) {
    await context.push(RouteNames.healingJourney);
    return;
  }
  final started = await BottomSheetUtils.showDocumentationBottomSheet<bool>(
    context: context,
    backgroundColor: colorScheme.surface,
    widget: const HealingSelfReportSheet(),
  );
  if (started == true && context.mounted) {
    await context.push(RouteNames.healingJourney);
  }
}

/// A [SpaceGrid] card while the screen loads: the tile's icon and its two
/// lines in grey, at the real tile's padding, in its corners of the group.
class SpaceTileSkeleton extends StatelessWidget {
  const SpaceTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => CardInkWell(
    margin: EdgeInsets.zero,
    borderRadius:
        _SpaceTiles.of(context) ??
        BorderRadius.circular(BorderRadiusTokens.xl),
    enableFeedback: false,
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.xl,
    ),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SchimmerSkeleton(width: 36, height: 36, raduis: 8),
        SizedBox(height: Spacing.sm),
        FractionallySizedBox(
          widthFactor: 0.5,
          child: SchimmerSkeleton(height: 14, raduis: 6),
        ),
        SizedBox(height: Spacing.xs),
        FractionallySizedBox(
          widthFactor: 0.75,
          child: SchimmerSkeleton(height: 10, raduis: 6),
        ),
      ],
    ),
  );
}
