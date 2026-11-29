import 'dart:math' as math;

import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The board's numbering and the curve a token follows, moved here from
/// snakes_board.dart word for word so the tiled board and the old one share
/// one geometry. Pure: no canvas, no widget.

const int kSnakesCells = 100;
const int kSnakesPerRow = 10;

@immutable
class SnakesFeatureMotion {
  const SnakesFeatureMotion({
    required this.from,
    required this.to,
    required this.progress,
    required this.movement,
  });

  final int from;
  final int to;
  final double progress;
  final SnakesMovement movement;
}

Offset snakesFeaturePoint(SnakesFeatureMotion motion, Size size) {
  final a = snakesCellCentre(motion.from, size);
  final b = snakesCellCentre(motion.to, size);
  final t = motion.progress.clamp(0.0, 1.0);
  if (motion.movement != SnakesMovement.snake) {
    return Offset.lerp(a, b, t)!;
  }

  final along = b - a;
  final length = along.distance;
  if (length == 0) return a;
  final normal = Offset(-along.dy, along.dx) / length;
  final wave = math.min(length * 0.16, 26.0);
  final c1 = a + along * 0.33 + normal * wave;
  final c2 = a + along * 0.66 - normal * wave;
  final oneMinusT = 1 - t;
  return a * (oneMinusT * oneMinusT * oneMinusT) +
      c1 * (3 * oneMinusT * oneMinusT * t) +
      c2 * (3 * oneMinusT * t * t) +
      b * (t * t * t);
}

/// Where a cell sits, in board coordinates (0,0 top-left).
///
/// Boustrophedon: row 1 runs left to right, row 2 right to left, so the
/// path from 1 to 100 is continuous and a token's walk never teleports
/// across the board at a row end.
Offset snakesCellCentre(int cell, Size size) {
  if (cell < 1) {
    // Off-board tokens sit at the near corner of cell 1, INSIDE the
    // board. They used to sit below it, where the board's clip made both
    // starting tokens invisible -- so a new game opened showing nobody
    // on it.
    final cw = size.width / kSnakesPerRow;
    final ch = size.height / kSnakesPerRow;
    return Offset(cw * 0.30, size.height - ch * 0.28);
  }

  final index = cell - 1;
  final rowFromBottom = index ~/ kSnakesPerRow;
  final withinRow = index % kSnakesPerRow;
  final leftToRight = rowFromBottom.isEven;
  final column = leftToRight ? withinRow : kSnakesPerRow - 1 - withinRow;

  final cw = size.width / kSnakesPerRow;
  final ch = size.height / kSnakesPerRow;
  return Offset(
    cw * column + cw / 2,
    size.height - (ch * rowFromBottom + ch / 2),
  );
}
