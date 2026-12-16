import 'dart:math' as math;
import 'dart:typed_data';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_ball_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_viewport.dart';
import 'package:flutter/material.dart';

/// Pool's sample: the table, racked, with the cue ball waiting behind the
/// head string. A picture only: no words, no taps.
class PoolSample extends StatelessWidget {
  const PoolSample({super.key, required this.side});

  /// The box's longer side: the table stands upright, head at the bottom.
  final double side;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          width: side * 0.62,
          height: side,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              if (size.isEmpty) return const SizedBox.shrink();
              final viewport = PoolViewport(size, PoolTable.sevenFoot);
              return RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: PoolTablePainter(viewport),
                  foregroundPainter: _SampleBalls(viewport),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SampleBalls extends CustomPainter {
  _SampleBalls(this.viewport);

  final PoolViewport viewport;

  static final Float64List _still = Float64List.fromList(const [
    1, 0, 0, //
    0, 1, 0, //
    0, 0, 1, //
  ]);

  static final List<PoolBallAt> _balls = [
    const PoolBallAt(poolCue, 0, -14000),
    ...PoolTable.sevenFoot.rack(),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in _balls) {
      paintPoolBall(
        canvas,
        viewport.toScreen(b.x / poolUnitsPerMetre, b.y / poolUnitsPerMetre),
        viewport.ballRadius,
        b.id,
        turn: _still,
      );
    }
  }

  @override
  bool shouldRepaint(_SampleBalls old) => old.viewport != viewport;
}

/// Pool's scene (Task 28), in the games' printed style: the game's brass
/// laid with a faint diamond lattice (the rail's sights), and in the middle
/// a table seen from above, upright, flat: the walnut rail, the six
/// pockets, the cloth, the rack on the foot spot and the cue ball behind
/// the head string with the cue's tip at it, the stick running out past
/// the corner. No words.
///
/// With [animate], the cue ball's highlight drifts round it once a turn of
/// the scene's clock. Still, the clock's first frame.
Widget poolArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  return GameArtScene(
    animate: animate,
    painter: (time) => _PoolScenePainter(theme: theme, time: time),
  );
}

class _PoolScenePainter extends GameArtPainter {
  _PoolScenePainter({required super.theme, required super.time});

  /// The rail: the table's walnut, a shade darker so it stands off the
  /// brass.
  static final Color _rail = gameArtDarken(PoolLook.rail, 0.22);
  static final Color _railTop = PoolLook.railBevel;
  static const Color _ivory = Color(0xFFFBF1DC);

  /// The table in a 100 x 100 box: the rail's outside, the cloth inside.
  static final RRect _outer = RRect.fromLTRBR(
    19,
    2,
    81,
    98,
    const Radius.circular(9),
  );
  static final RRect _cloth = RRect.fromLTRBR(
    26,
    9,
    74,
    91,
    const Radius.circular(2.5),
  );

  /// The pockets' middles: four corners and the middle of each long side.
  static const List<Offset> _pockets = [
    Offset(26.5, 9.5),
    Offset(73.5, 9.5),
    Offset(25.5, 50),
    Offset(74.5, 50),
    Offset(26.5, 90.5),
    Offset(73.5, 90.5),
  ];

  /// The rack, apex down towards the head (Spec: the head at the bottom),
  /// in the order PoolTable.rack() lays it.
  static const List<List<int>> _rows = [
    [1],
    [10, 2],
    [3, 8, 11],
    [12, 4, 13, 5],
    [6, 14, 7, 15, 9],
  ];

  static const double _ball = 2.5;
  static const Offset _cueBall = Offset(50, 72);

  @override
  void paintScene(Canvas canvas, GameArtFrame frame) {
    final small = frame.small;
    if (!small) _lattice(canvas, frame);

    // The table, [side] tall, on the focus; lower on a page wider than
    // tall, as the other games.
    final u = frame.unit;
    final side = u * (small ? 1.12 : 1.1);
    final page = ((frame.size.width / frame.size.height - 1.02) / 0.08).clamp(
      0.0,
      1.0,
    );
    final low = small ? 0.0 : 0.04 + 0.2 * page;
    final box = Rect.fromCenter(
      center: frame.at(0, low),
      width: side,
      height: side,
    );
    canvas
      ..save()
      ..translate(box.left, box.top)
      ..scale(side / 100);
    _table(canvas, small: small);
    canvas.restore();
  }

  /// A faint diamond lattice over the game's gradient, lined up on the
  /// focus.
  void _lattice(Canvas canvas, GameArtFrame frame) {
    final step = frame.unit * 0.16;
    final paint =
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.07)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;
    final size = frame.size;
    final reach = size.width + size.height;
    final f = frame.focus;
    for (var k = -(reach / step).ceil(); k <= (reach / step).ceil(); k++) {
      final c = f.dx + k * step;
      // Two families of lines at 45 degrees through the focus's lattice.
      canvas
        ..drawLine(
          Offset(c - f.dy, 0),
          Offset(c - f.dy + size.height, size.height),
          paint,
        )
        ..drawLine(
          Offset(c + f.dy, 0),
          Offset(c + f.dy - size.height, size.height),
          paint,
        );
    }
    // A small diamond at every crossing, as the rail's sights.
    final mark =
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.1);
    final half = step / 2;
    final cols = (size.width / step).ceil() + 2;
    final rows = (size.height / half).ceil() + 2;
    final x0 = f.dx - (f.dx / step).ceil() * step;
    final y0 = f.dy - (f.dy / half).ceil() * half;
    for (var r = 0; r < rows; r++) {
      final shift = r.isEven ? 0.0 : half;
      for (var c = 0; c < cols; c++) {
        final at = Offset(x0 + c * step + shift, y0 + r * half);
        canvas.drawPath(_diamond(at, step * 0.06), mark);
      }
    }
  }

  static Path _diamond(Offset at, double r) =>
      Path()
        ..moveTo(at.dx, at.dy - r)
        ..lineTo(at.dx + r, at.dy)
        ..lineTo(at.dx, at.dy + r)
        ..lineTo(at.dx - r, at.dy)
        ..close();

  void _table(Canvas canvas, {required bool small}) {
    final outline = Path()..addRRect(_outer);
    gameArtShadow(
      canvas,
      outline.shift(const Offset(1.5, 3)),
      const Color(0xFF000000).withValues(alpha: 0.32),
      small ? 2 : 3,
    );
    canvas
      ..drawPath(outline, Paint()..color = _rail)
      // The rail's lit top edge, inside its outline.
      ..drawRRect(
        _outer.deflate(1.4),
        Paint()
          ..color = _railTop.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawRRect(_cloth, Paint()..color = PoolLook.cloth)
      // The cloth lighter in the middle, under the lamp.
      ..drawRRect(
        _cloth,
        Paint()
          ..shader = const RadialGradient(
            colors: [PoolLook.clothLight, Color(0x002A7A5E)],
          ).createShader(_cloth.outerRect),
      );
    if (!small) {
      // The sights on the rail: three a side between the pockets.
      final sight = Paint()..color = _ivory.withValues(alpha: 0.85);
      for (final y in [19.6, 29.8, 40.0, 60.0, 70.2, 80.4]) {
        canvas
          ..drawPath(_diamond(Offset(22.5, y), 0.9), sight)
          ..drawPath(_diamond(Offset(77.5, y), 0.9), sight);
      }
      for (final x in [38.0, 50.0, 62.0]) {
        canvas
          ..drawPath(_diamond(Offset(x, 5.5), 0.9), sight)
          ..drawPath(_diamond(Offset(x, 94.5), 0.9), sight);
      }
      // The head string, faint, across the bottom quarter.
      canvas.drawLine(
        const Offset(26, 70.5),
        const Offset(74, 70.5),
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.12)
          ..strokeWidth = 0.6,
      );
    }
    final hole = Paint()..color = PoolLook.pocket;
    for (final p in _pockets) {
      canvas.drawCircle(p, 3.6, hole);
    }

    // The rack, on the foot spot.
    const apex = Offset(50, 33.5);
    const rowStep = _ball * 1.75;
    for (var k = 0; k < _rows.length; k++) {
      final row = _rows[k];
      for (var i = 0; i < row.length; i++) {
        final at = apex + Offset((2 * i - k) * _ball, -k * rowStep);
        _paintBall(canvas, at, row[i], small: small);
      }
    }

    if (!small) _cue(canvas);
    _paintCueBall(canvas);
  }

  /// A ball, flat and printed: its colour, a stripe's white caps, the
  /// number's white spot, a soft shadow and one highlight.
  void _paintBall(Canvas canvas, Offset at, int id, {required bool small}) {
    canvas.drawCircle(
      at + const Offset(0.35, 0.6),
      _ball,
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.3),
    );
    final colour = PoolLook.ball(id);
    canvas.drawCircle(at, _ball, Paint()..color = colour);
    if (id > 8) {
      // A stripe: white above and below a band of its colour.
      canvas
        ..save()
        ..clipPath(Path()..addOval(Rect.fromCircle(center: at, radius: _ball)))
        ..drawRect(
          Rect.fromLTRB(
            at.dx - _ball,
            at.dy - _ball,
            at.dx + _ball,
            at.dy - _ball * 0.5,
          ),
          Paint()..color = _ivory,
        )
        ..drawRect(
          Rect.fromLTRB(
            at.dx - _ball,
            at.dy + _ball * 0.5,
            at.dx + _ball,
            at.dy + _ball,
          ),
          Paint()..color = _ivory,
        )
        ..restore();
    }
    if (!small) {
      canvas.drawCircle(at, _ball * 0.42, Paint()..color = _ivory);
    }
    canvas.drawCircle(
      at + const Offset(-0.9, -0.9),
      _ball * 0.28,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55),
    );
  }

  /// The cue ball, its highlight drifting round it as the clock turns.
  void _paintCueBall(Canvas canvas) {
    canvas
      ..drawCircle(
        _cueBall + const Offset(0.35, 0.6),
        _ball,
        Paint()..color = const Color(0xFF000000).withValues(alpha: 0.3),
      )
      ..drawCircle(_cueBall, _ball, Paint()..color = _ivory);
    final turn = time.value * 2 * math.pi;
    final glint =
        _cueBall +
        Offset(math.cos(turn - 2.4), math.sin(turn - 2.4)) * _ball * 0.42;
    canvas.drawCircle(
      glint,
      _ball * 0.32,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  }

  /// The cue, its tip just behind the cue ball, running out past the
  /// bottom right corner.
  void _cue(Canvas canvas) {
    const dir = Offset(0.48, 0.877);
    const tip = Offset(51.9, 75.6);
    const butt = Offset(51.9 + 0.48 * 46, 75.6 + 0.877 * 46);
    const n = Offset(-0.877, 0.48);
    Path stick(Offset a, Offset b, double wa, double wb) =>
        Path()
          ..moveTo((a + n * wa).dx, (a + n * wa).dy)
          ..lineTo((b + n * wb).dx, (b + n * wb).dy)
          ..lineTo((b - n * wb).dx, (b - n * wb).dy)
          ..lineTo((a - n * wa).dx, (a - n * wa).dy)
          ..close();
    final whole = stick(tip, butt, 0.75, 1.6);
    gameArtShadow(
      canvas,
      whole.shift(const Offset(1.2, 2.2)),
      const Color(0xFF000000).withValues(alpha: 0.3),
      2,
    );
    // The shaft in maple, the butt in walnut, the tip's ferrule ivory.
    const wrap = Offset(51.9 + 0.48 * 30, 75.6 + 0.877 * 30);
    canvas
      ..drawPath(whole, Paint()..color = const Color(0xFFE9CF9A))
      ..drawPath(stick(wrap, butt, 1.29, 1.6), Paint()..color = _rail)
      ..drawPath(
        stick(tip, tip + dir * 1.6, 0.75, 0.78),
        Paint()..color = const Color(0xFF3B6E9E),
      )
      ..drawPath(
        stick(tip + dir * 1.6, tip + dir * 3.2, 0.78, 0.81),
        Paint()..color = _ivory,
      );
  }
}
