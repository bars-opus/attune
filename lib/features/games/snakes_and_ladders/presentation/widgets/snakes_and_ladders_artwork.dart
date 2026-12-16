import 'dart:math' as math;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';

/// Snakes and Ladders' scene (owner 2026-12-11, after a photo of a printed
/// board): a small board of bright numbered squares in a dark green frame,
/// a spotted snake winding down it and a ladder up the other side. Placed
/// and sized as the other games' scenes, a little lower on the game's own
/// page, on 36 Questions' faint grid. No light beam.
Widget snakesAndLaddersArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  // The app's own font for the numbers.
  final font = Theme.of(context).textTheme.titleLarge?.fontFamily;
  return GameArtScene(
    animate: animate,
    painter: (time) => _BoardPainter(theme: theme, time: time, font: font),
  );
}

class _BoardPainter extends GameArtPainter {
  _BoardPainter({
    required super.theme,
    required super.time,
    required this.font,
  });

  final String? font;

  /// Squares on a side.
  static const _n = 5;

  static const _frame = Color(0xFF1E5631);
  static const _ink = Color(0xFF15151A);
  static const _squares = [
    Color(0xFFE53935), // red
    Color(0xFFFFFFFF), // white
    Color(0xFFFFC928), // yellow
    Color(0xFF29B6F6), // blue
    Color(0xFF43A047), // green
  ];

  /// Which colour each square is, bottom row first: mixed by hand so no
  /// two neighbours match and no stripes run across.
  static const _layout = [
    [0, 1, 2, 3, 4],
    [3, 4, 0, 1, 2],
    [1, 2, 4, 0, 3],
    [4, 3, 2, 1, 0],
    [0, 1, 3, 4, 2],
  ];

  static const _snake = Color(0xFFF57C00);
  static const _snakeSpots = Color(0xFFB53A0C);
  static const _snakeEdge = Color(0xFF3B1F14);
  static const _ladder = Color(0xFF1E5631);
  static const _ladderLight = Color(0xFF3F8A58);

  @override
  void paintScene(Canvas canvas, GameArtFrame frame) {
    final u = frame.unit;
    final small = frame.small;
    // As the other games: lower on the page (wider than tall), not on cards.
    final page = ((frame.size.width / frame.size.height - 1.02) / 0.08).clamp(
      0.0,
      1.0,
    );
    final low = small ? 0.0 : 0.26 * page;

    if (!small) gameArtGrid(canvas, frame);

    final w = (small ? 0.8 : 0.74) * u;
    final centre =
        frame.at(0, (small ? 0.0 : 0.04) + low) +
        Offset(0, wave(1) * u * 0.015);

    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(-0.05 + wave(1, 0.25) * 0.012);

    // The board: a dark green frame, softly shadowed.
    final rect = Rect.fromCenter(center: Offset.zero, width: w, height: w);
    final board = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.03));
    gameArtShadow(
      canvas,
      Path()..addRRect(board.shift(Offset(w * 0.015, w * 0.045))),
      const Color(0xFF000000).withValues(alpha: 0.32),
      w * 0.05,
    );
    canvas.drawRRect(
      board,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gameArtLighten(_frame, 0.12), gameArtDarken(_frame, 0.15)],
        ).createShader(rect),
    );

    // The squares, on white so a hairline shows between them.
    final field = rect.deflate(w * 0.05);
    canvas.drawRect(field, Paint()..color = const Color(0xFFFFFFFF));
    final cs = field.width / _n;
    _squaresOn(canvas, field, cs, small: small);

    // A point [x] squares across and [y] up from the board's bottom left.
    Offset p(double x, double y) =>
        Offset(field.left + x * cs, field.bottom - y * cs);

    _ladderUp(canvas, p(0.75, 0.3), p(1.25, 3.65), cs);
    _snakeDown(
      canvas,
      [
        p(3.45, 4.4),
        p(2.1, 4.15),
        p(1.95, 3.1),
        p(2.9, 2.6),
        p(4.25, 1.9),
        p(4.3, 1.1),
        p(3.0, 0.55),
      ],
      cs,
      tongue: !small && wave(4) > 0.2,
    );

    canvas.restore();
  }

  /// Squares numbered 1 to 25 from the bottom left, each row turning back
  /// on the last, as a real board is.
  void _squaresOn(Canvas canvas, Rect field, double cs, {required bool small}) {
    final gap = cs * 0.03;
    for (var row = 0; row < _n; row++) {
      for (var col = 0; col < _n; col++) {
        final square = Rect.fromLTWH(
          field.left + col * cs,
          field.bottom - (row + 1) * cs,
          cs,
          cs,
        ).deflate(gap / 2);
        canvas.drawRect(square, Paint()..color = _squares[_layout[row][col]]);
        final number = row * _n + (row.isEven ? col : _n - 1 - col) + 1;
        final text = TextPainter(
          text: TextSpan(
            text: '$number',
            style: TextStyle(
              fontFamily: font,
              fontSize: cs * (small ? 0.42 : 0.36),
              fontWeight: FontWeight.w800,
              color: _ink,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(
          canvas,
          square.center - Offset(text.width / 2, text.height / 2),
        );
        text.dispose();
      }
    }
  }

  /// A ladder from [foot] to [top], rails and rungs in dark green.
  void _ladderUp(Canvas canvas, Offset foot, Offset top, double cs) {
    final along = top - foot;
    final length = along.distance;
    final half = cs * 0.2;
    final rail = cs * 0.075;

    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..rotate(math.atan2(along.dy, along.dx) + math.pi / 2);
    // Drawn upright: the foot at 0, the top at -length.
    final shape =
        Path()
          ..addRect(
            Rect.fromLTRB(-half - rail / 2, -length, -half + rail / 2, 0),
          )
          ..addRect(
            Rect.fromLTRB(half - rail / 2, -length, half + rail / 2, 0),
          );
    final rungs = (length / (cs * 0.3)).floor();
    for (var i = 1; i < rungs; i++) {
      final y = -length * i / rungs;
      shape.addRect(
        Rect.fromLTRB(-half, y - rail * 0.35, half, y + rail * 0.35),
      );
    }
    gameArtShadow(
      canvas,
      shape.shift(Offset(cs * 0.04, cs * 0.06)),
      const Color(0xFF000000).withValues(alpha: 0.35),
      cs * 0.05,
    );
    canvas.drawPath(shape, Paint()..color = _ladder);
    // A light line down each rail.
    final shine =
        Paint()
          ..color = _ladderLight
          ..strokeWidth = rail * 0.3;
    for (final x in [-half - rail * 0.15, half - rail * 0.15]) {
      canvas.drawLine(Offset(x, -length + rail), Offset(x, -rail), shine);
    }
    canvas.restore();
  }

  /// A snake along the curve [points] makes (head first, then three
  /// points for each bend, as a cubic curve takes them): an orange
  /// body narrowing to its tail, dark-edged and spotted, a round head with
  /// two eyes, and its tongue out when [tongue].
  void _snakeDown(
    Canvas canvas,
    List<Offset> points,
    double cs, {
    required bool tongue,
  }) {
    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (var i = 1; i + 2 < points.length; i += 3) {
      path.cubicTo(
        points[i].dx,
        points[i].dy,
        points[i + 1].dx,
        points[i + 1].dy,
        points[i + 2].dx,
        points[i + 2].dy,
      );
    }
    final metric = path.computeMetrics().first;
    const steps = 220;
    double radius(double t) => cs * 0.17 * (1 - 0.8 * math.pow(t, 1.5));
    Offset at(double t) =>
        metric.getTangentForOffset(metric.length * t)!.position;

    // The shadow: the body blurred, a little below.
    final shadow =
        Paint()
          ..color = const Color(0xFF000000).withValues(alpha: 0.3)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, cs * 0.05);
    for (var i = steps; i >= 0; i -= 4) {
      final t = i / steps;
      canvas.drawCircle(
        at(t) + Offset(cs * 0.04, cs * 0.07),
        radius(t),
        shadow,
      );
    }
    // The edge, then the body over it, tail first so the head is on top.
    final edge = Paint()..color = _snakeEdge;
    final body = Paint()..color = _snake;
    for (var i = steps; i >= 0; i--) {
      final t = i / steps;
      canvas.drawCircle(at(t), radius(t) + cs * 0.025, edge);
    }
    for (var i = steps; i >= 0; i--) {
      final t = i / steps;
      canvas.drawCircle(at(t), radius(t), body);
    }
    // Spots down its back.
    final spot = Paint()..color = _snakeSpots;
    for (var i = 12; i < steps - 16; i += 15) {
      final t = i / steps;
      canvas.drawCircle(at(t), radius(t) * 0.42, spot);
    }

    // The head, facing away from the body.
    final start = metric.getTangentForOffset(0)!;
    final facing = -start.vector;
    final head = start.position + facing * cs * 0.12;
    canvas
      ..save()
      ..translate(head.dx, head.dy)
      ..rotate(math.atan2(facing.dy, facing.dx));
    final skull = Rect.fromCenter(
      center: Offset.zero,
      width: cs * 0.46,
      height: cs * 0.36,
    );
    if (tongue) {
      final lick =
          Paint()
            ..color = const Color(0xFFD7263D)
            ..style = PaintingStyle.stroke
            ..strokeWidth = cs * 0.025
            ..strokeCap = StrokeCap.round;
      final tip = Offset(skull.right + cs * 0.14, 0);
      canvas
        ..drawLine(Offset(skull.right - cs * 0.02, 0), tip, lick)
        ..drawLine(tip, tip + Offset(cs * 0.05, -cs * 0.04), lick)
        ..drawLine(tip, tip + Offset(cs * 0.05, cs * 0.04), lick);
    }
    canvas
      ..drawOval(skull.inflate(cs * 0.025), edge)
      ..drawOval(skull, body);
    // Two eyes, a little forward on the head.
    for (final side in [-1.0, 1.0]) {
      final eye = Offset(cs * 0.06, side * cs * 0.09);
      canvas
        ..drawCircle(eye, cs * 0.065, Paint()..color = const Color(0xFFFFFFFF))
        ..drawCircle(eye + Offset(cs * 0.015, 0), cs * 0.035, edge);
    }
    canvas.restore();
  }
}
