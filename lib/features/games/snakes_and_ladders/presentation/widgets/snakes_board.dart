import 'dart:math' as math;

import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:flutter/material.dart';

export 'snakes_geometry.dart';

/// The board's palette. Fixed, like Paint Ball's, and for the same
/// reason: this is a schematic on a dark ground, and a light theme would
/// leave the thin strokes invisible.
class SnakesPalette {
  const SnakesPalette._();

  static const field = Color(0xFF000000);
  static const grid = Color(0xFF2A2A2A);
  static const numeral = Color(0xFF6E6E6E);

  /// Yours is the mint Paint Ball uses; theirs the same red. A player who
  /// knows one game already knows which token is theirs.
  static const you = Color(0xFF5EEAD4);
  static const them = Color(0xFFFF4D6A);

  static const ladder = Color(0xFF7BD88F);
  static const snake = Color(0xFFFF9E6B);
}

/// The board: grid, features, tokens.
class SnakesBoardView extends StatelessWidget {
  const SnakesBoardView({
    super.key,
    required this.board,
    required this.yourCell,
    required this.theirCell,
    this.highlightCell,
    this.partnerName,
    this.featureMotion,
    this.movingYourToken = false,
  });

  final SnakesBoard board;
  final int yourCell;
  final int theirCell;

  /// A cell to lift while a move animates through it.
  final int? highlightCell;

  final String? partnerName;
  final SnakesFeatureMotion? featureMotion;
  final bool movingYourToken;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Below this width a full set of numerals is noise rather than
          // information: the player reads the SHAPE of the board and
          // looks up their own cell in the readout underneath.
          // 400dp, per the spec. 340 was wrong: a typical 375-393dp
          // phone would have fallen on the dense side and rendered all
          // one hundred numerals, which is the exact noise the rule
          // exists to prevent.
          final sparseNumerals = constraints.maxWidth < 400;

          return Semantics(
            // A painted board is invisible to a screen reader. This says
            // what it shows, which with the readout underneath is enough
            // to play by.
            label:
                'Board of 100 squares. '
                'You are on ${yourCell == 0 ? "the start" : "square $yourCell"}. '
                '${partnerName ?? "Your partner"} is on '
                '${theirCell == 0 ? "the start" : "square $theirCell"}.',
            image: true,
            child: Container(
              decoration: BoxDecoration(
                color: SnakesPalette.field,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: _BoardPainter(
                  board: board,
                  yourCell: yourCell,
                  theirCell: theirCell,
                  highlightCell: highlightCell,
                  sparseNumerals: sparseNumerals,
                  textDirection: Directionality.of(context),
                  featureMotion: featureMotion,
                  movingYourToken: movingYourToken,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.yourCell,
    required this.theirCell,
    required this.highlightCell,
    required this.sparseNumerals,
    required this.textDirection,
    required this.featureMotion,
    required this.movingYourToken,
  });

  final SnakesBoard board;
  final int yourCell;
  final int theirCell;
  final int? highlightCell;
  final bool sparseNumerals;
  final TextDirection textDirection;
  final SnakesFeatureMotion? featureMotion;
  final bool movingYourToken;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGrid(canvas, size);
    _paintFeatures(canvas, size);
    _paintTokens(canvas, size);
  }

  void _paintGrid(Canvas canvas, Size size) {
    final cw = size.width / kSnakesPerRow;
    final ch = size.height / kSnakesPerRow;

    // A hairline: the grid orients, the snakes and ladders are what a
    // player actually reads.
    final line =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = SnakesPalette.grid;

    for (var i = 0; i <= kSnakesPerRow; i++) {
      canvas.drawLine(Offset(cw * i, 0), Offset(cw * i, size.height), line);
      canvas.drawLine(Offset(0, ch * i), Offset(size.width, ch * i), line);
    }

    for (var cell = 1; cell <= kSnakesCells; cell++) {
      final show =
          !sparseNumerals ||
          cell == 1 ||
          cell % 10 == 0 ||
          cell == yourCell ||
          cell == theirCell ||
          board.ladders.containsKey(cell) ||
          board.snakes.containsKey(cell);
      if (!show) continue;

      final centre = snakesCellCentre(cell, size);
      final painter = TextPainter(
        text: TextSpan(
          text: '$cell',
          style: TextStyle(
            color: SnakesPalette.numeral,
            fontSize: math.min(cw, ch) * 0.30,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: textDirection,
      )..layout();

      painter.paint(
        canvas,
        Offset(centre.dx - cw / 2 + 3, centre.dy - ch / 2 + 2),
      );
    }
  }

  void _paintFeatures(Canvas canvas, Size size) {
    board.ladders.forEach((from, to) => _paintLadder(canvas, size, from, to));
    board.snakes.forEach((from, to) => _paintSnake(canvas, size, from, to));
  }

  /// Two rails and rungs, so a ladder reads as a ladder rather than a
  /// green line.
  void _paintLadder(Canvas canvas, Size size, int from, int to) {
    final a = snakesCellCentre(from, size);
    final b = snakesCellCentre(to, size);
    final along = b - a;
    final length = along.distance;
    if (length == 0) return;

    final normal = Offset(-along.dy, along.dx) / length;
    final halfWidth = math.min(size.width / kSnakesPerRow, 40) * 0.16;

    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = SnakesPalette.ladder.withValues(alpha: 0.75);

    canvas.drawLine(a + normal * halfWidth, b + normal * halfWidth, paint);
    canvas.drawLine(a - normal * halfWidth, b - normal * halfWidth, paint);

    final rungs = math.max(2, (length / 26).round());
    for (var i = 1; i < rungs; i++) {
      final t = i / rungs;
      final point = Offset.lerp(a, b, t)!;
      canvas.drawLine(
        point + normal * halfWidth,
        point - normal * halfWidth,
        paint,
      );
    }
  }

  /// A tapering curve with a head, so which end bites is unmistakable.
  void _paintSnake(Canvas canvas, Size size, int from, int to) {
    final a = snakesCellCentre(from, size);
    final b = snakesCellCentre(to, size);
    final along = b - a;
    final length = along.distance;
    if (length == 0) return;

    final normal = Offset(-along.dy, along.dx) / length;
    final wave = math.min(length * 0.16, 26.0);

    final path =
        Path()
          ..moveTo(a.dx, a.dy)
          ..cubicTo(
            (a + along * 0.33 + normal * wave).dx,
            (a + along * 0.33 + normal * wave).dy,
            (a + along * 0.66 - normal * wave).dx,
            (a + along * 0.66 - normal * wave).dy,
            b.dx,
            b.dy,
          );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = SnakesPalette.snake.withValues(alpha: 0.8),
    );

    // The head sits at the cell that bites.
    canvas.drawCircle(a, 4.2, Paint()..color = SnakesPalette.snake);
  }

  void _paintTokens(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / kSnakesPerRow * 0.26;
    final movingCentre =
        featureMotion == null ? null : snakesFeaturePoint(featureMotion!, size);

    if (highlightCell != null) {
      canvas.drawCircle(
        snakesCellCentre(highlightCell!, size),
        radius * 1.9,
        Paint()..color = Colors.white.withValues(alpha: 0.07),
      );
    }

    // Drawn with a small offset each so two tokens on one cell are both
    // visible -- they share cells freely, since there is no capture.
    _paintToken(
      canvas,
      movingCentre != null && !movingYourToken
          ? movingCentre
          : snakesCellCentre(theirCell, size) + Offset(radius * 0.5, 0),
      radius,
      SnakesPalette.them,
    );
    _paintToken(
      canvas,
      movingCentre != null && movingYourToken
          ? movingCentre
          : snakesCellCentre(yourCell, size) - Offset(radius * 0.5, 0),
      radius,
      SnakesPalette.you,
    );
  }

  void _paintToken(Canvas canvas, Offset centre, double radius, Color color) {
    canvas.drawCircle(
      centre,
      radius * 1.5,
      Paint()..color = color.withValues(alpha: 0.18),
    );
    canvas.drawCircle(centre, radius, Paint()..color = color);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = SnakesPalette.field,
    );
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.yourCell != yourCell ||
      old.theirCell != theirCell ||
      old.highlightCell != highlightCell ||
      old.sparseNumerals != sparseNumerals ||
      old.featureMotion != featureMotion ||
      old.movingYourToken != movingYourToken ||
      old.board != board;
}
