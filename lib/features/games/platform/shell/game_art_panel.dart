import 'dart:ui' as ui;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// The panel that comes up over the foot of a game's artwork: rounded top
/// corners, frosted, the game's colour on its way down fading to the
/// ground. The landing page and the invite both stand on it.
class GameArtPanel extends StatelessWidget {
  const GameArtPanel({super.key, required this.theme, required this.children});

  /// How far the panel comes up over the artwork, and its corners.
  static const double overlap = 28;

  final GameTheme theme;
  final List<Widget> children;

  /// The panel's colour at its top edge, the lightest it gets: near-solid,
  /// over the blurred artwork. It darkens to the ground further down.
  static Color topFill(GameTheme theme) => Color.lerp(
    theme.primary,
    GameTheme.ground,
    0.72,
  )!.withValues(alpha: 0.92);

  @override
  Widget build(BuildContext context) {
    const corners = BorderRadius.vertical(top: Radius.circular(overlap));
    // Frosted: the artwork under the panel's top edge is blurred, and the
    // colour over it is near-solid and darker than the backdrop's.
    return ClipRRect(
      borderRadius: corners,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: corners,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topFill(theme), GameTheme.ground],
              // Ground by the button, wherever the page ends.
              stops: const [0, 0.5],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}
