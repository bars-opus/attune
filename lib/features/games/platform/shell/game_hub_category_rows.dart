import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:flutter/material.dart';

/// One category of games on the hub ("Arcade", "Coming soon"): its name,
/// then its games as rows, two to a column, the columns scrolling sideways
/// with the next one peeking in.
class GameHubCategoryRows extends StatelessWidget {
  const GameHubCategoryRows({
    super.key,
    required this.title,
    required this.games,
    this.onOpen,
    this.plusFor,
    this.side = 16,
  });

  final String title;
  final List<GameDefinition> games;

  /// Null: the games can't be opened (coming soon), drawn dimmed.
  final void Function(GameDefinition definition)? onOpen;

  final bool Function(GameDefinition definition)? plusFor;

  /// The hub's side margin.
  final double side;

  /// A column's share of the row's width: the next column peeks in.
  static const double columnShare = 0.86;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          // As the hub's own headings (Continue playing).
          padding: EdgeInsets.fromLTRB(side, 32, side, 12),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        GameHubTwoRows(
          side: side,
          children: [
            for (final definition in games)
              _GameListTile(
                key: ValueKey('game-hub-tile-${definition.gameType}'),
                definition: definition,
                plus: plusFor?.call(definition) ?? false,
                onTap: onOpen == null ? null : () => onOpen!(definition),
              ),
          ],
        ),
      ],
    );
  }
}

/// Cards two to a column, the columns scrolling sideways with the next one
/// peeking in: the hub's categories and Continue playing alike. One column
/// fills the row.
class GameHubTwoRows extends StatelessWidget {
  const GameHubTwoRows({super.key, required this.children, this.side = 16});

  final List<Widget> children;

  /// The hub's side margin.
  final double side;

  /// A column's share of the row's width: the next column peeks in.
  static const double columnShare = 0.86;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final columns = <List<Widget>>[
      for (var i = 0; i < children.length; i += 2)
        children.sublist(i, i + 2 > children.length ? children.length : i + 2),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            columns.length == 1
                ? constraints.maxWidth - side * 2
                : (constraints.maxWidth - side * 2) * columnShare;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: side),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < columns.length; c++) ...[
                  if (c > 0) const SizedBox(width: 12),
                  SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        for (var r = 0; r < columns[c].length; r++) ...[
                          if (r > 0) const SizedBox(height: 10),
                          columns[c][r],
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A game as a row: a small piece of its artwork, its name and its line.
class _GameListTile extends StatefulWidget {
  const _GameListTile({
    super.key,
    required this.definition,
    required this.plus,
    this.onTap,
  });

  final GameDefinition definition;
  final bool plus;
  final VoidCallback? onTap;

  @override
  State<_GameListTile> createState() => _GameListTileState();
}

class _GameListTileState extends State<_GameListTile> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final definition = widget.definition;
    final enabled = widget.onTap != null;
    final label =
        !enabled
            ? GameText.comingSoonNamed(
              AppLocalizations.of(context)!,
              definition.titleIn(AppLocalizations.of(context)!),
            )
            : widget.plus
            ? GameText.plusFeature(
              AppLocalizations.of(context)!,
              definition.titleIn(AppLocalizations.of(context)!),
            )
            : definition.titleIn(AppLocalizations.of(context)!);

    // The same card as a game in Continue playing.
    final tile = DecoratedBox(
      decoration: BoxDecoration(
        color: GameTheme.raised,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GameArtwork(
                    definition: definition,
                    animate: false,
                    // Small, its name beside: no fade (owner 2026-12-11).
                    flat: true,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  if (!enabled)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: GameTheme.ground.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    definition.titleIn(AppLocalizations.of(context)!),
                    style: TextStyle(
                      color:
                          enabled
                              ? GameTheme.onGround
                              : GameTheme.mutedOnGround,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    definition.taglineIn(AppLocalizations.of(context)!),
                    style: const TextStyle(
                      color: GameTheme.mutedOnGround,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.plus) ...[const SizedBox(width: 8), const PlusChip()],
            if (enabled) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: GameTheme.mutedOnGround,
              ),
            ],
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: enabled,
      label: label,
      onTap: widget.onTap,
      child:
          enabled
              ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: (_) => _setPressed(true),
                onTapUp: (_) => _setPressed(false),
                onTapCancel: () => _setPressed(false),
                onTap: widget.onTap,
                child: AnimatedScale(
                  scale: _pressed ? 0.97 : 1,
                  duration: GameMotion.of(context, GameMotion.press),
                  curve: Curves.easeOut,
                  child: tile,
                ),
              )
              : tile,
    );
  }
}
