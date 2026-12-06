import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/painting.dart';

/// A GameTile's two flat shapes, on a canvas: for a board of many tiles
/// drawn by one painter. [face] is where the face sits unpressed; the shadow
/// is [face] moved right by depth * GameTile.lean and down by depth.
/// [pressed] from 0 to 1 moves the face that share of the way onto its shadow.
///
/// Two rounded rectangles and nothing else: no layer, clip or blur, so a
/// board of a hundred tiles costs a phone two hundred cheap fills.
void paintGameTile(
  Canvas canvas,
  Rect face, {
  Color color = GameTheme.tile,
  Color shadowColor = GameTheme.tileShadow,
  double radius = 12,
  double depth = 5,
  double pressed = 0,
}) {
  final shadowOffset = Offset(depth * GameTile.lean, depth);
  final share = pressed.clamp(0.0, 1.0);
  final corner = Radius.circular(radius);

  canvas.drawRRect(
    RRect.fromRectAndRadius(face.shift(shadowOffset), corner),
    Paint()..color = shadowColor,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(face.shift(shadowOffset * share), corner),
    Paint()..color = color,
  );
}
