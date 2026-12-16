import 'dart:math' as math;

import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:flutter/material.dart';

import 'pool_viewport.dart';

/// What the aim draws over the table (Spec §8.2): the cue ball's path to
/// the first contact, the ghost ball, the struck ball's start and the cue
/// ball's path after, all from the engine's own preview; the cue behind
/// the cue ball, drawn back with the pull; and, while a finger aims on a
/// small table, the loupe.
class PoolAimOverlay extends StatelessWidget {
  const PoolAimOverlay({
    required this.viewport,
    required this.cue,
    required this.aim,
    required this.preview,
    required this.lines,
    required this.problem,
    this.finger,
    super.key,
  });

  final PoolViewport viewport;

  /// The cue ball, in table metres.
  final (double, double) cue;
  final PoolAim aim;
  final PoolPreview? preview;

  /// "Show the aim line": false draws the ghost ball only.
  final bool lines;

  /// A [PoolRefusal] name when the first ball may not be hit: the ghost is
  /// crossed (whether or not the lines are shown).
  final String? problem;

  /// Where the aiming finger is, in this widget's space.
  final Offset? finger;

  /// The loupe shows while a finger aims and the ball is under this many
  /// dp across.
  static const double loupeBelow = 14;
  static const double loupeSize = 96;
  static const Key loupeKey = ValueKey('pool-loupe');

  @override
  Widget build(BuildContext context) {
    final ghost = preview?.ghost;
    final f = finger;
    final showLoupe =
        f != null && ghost != null && viewport.ballRadius * 2 < loupeBelow;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: PoolAimPainter(
                viewport: viewport,
                cue: cue,
                aim: aim,
                preview: preview,
                lines: lines,
                crossed: problem != null,
              ),
            ),
          ),
          if (showLoupe) _loupe(f, viewport.toScreen(ghost.$1, ghost.$2)),
        ],
      ),
    );
  }

  /// A 2× round inset in the corner farthest from the finger, centred on
  /// the contact. It appears and goes at once (nothing to reduce).
  Widget _loupe(Offset finger, Offset focus) {
    const inset = 8.0;
    const s = loupeSize;
    final size = viewport.size;
    final corners = [
      const Offset(inset, inset),
      Offset(size.width - inset - s, inset),
      Offset(inset, size.height - inset - s),
      Offset(size.width - inset - s, size.height - inset - s),
    ];
    var best = corners.first;
    var far = -1.0;
    for (final c in corners) {
      final d = (c + const Offset(s / 2, s / 2) - finger).distanceSquared;
      if (d > far) {
        far = d;
        best = c;
      }
    }
    final centre = best + const Offset(s / 2, s / 2);
    return Positioned(
      key: loupeKey,
      left: best.dx,
      top: best.dy,
      width: s,
      height: s,
      child: RawMagnifier(
        size: const Size(s, s),
        magnificationScale: 2,
        focalPointOffset: focus - centre,
        decoration: const MagnifierDecoration(
          shape: CircleBorder(
            side: BorderSide(color: Color(0xE6FFFFFF), width: 2),
          ),
          shadows: [BoxShadow(color: Color(0x66000000), blurRadius: 8)],
        ),
      ),
    );
  }
}

/// The aim's drawing. Public so tests can read what it was asked to draw.
class PoolAimPainter extends CustomPainter {
  PoolAimPainter({
    required this.viewport,
    required this.cue,
    required this.aim,
    required this.preview,
    required this.lines,
    required this.crossed,
  });

  final PoolViewport viewport;
  final (double, double) cue;
  final PoolAim aim;
  final PoolPreview? preview;
  final bool lines;
  final bool crossed;

  /// White with a dark casing: 6.4:1 on the cloth (Spec §10).
  static const Color line = Color(0xFFFFFFFF);
  static const Color casing = Color(0x99000000);

  /// The crossed ghost's mark.
  static const Color refused = Color(0xFFFF6B5E);

  @override
  void paint(Canvas canvas, Size size) {
    // The cue reaches far behind the cue ball: keep it on the table's box,
    // off the control band.
    canvas.clipRect(Offset.zero & size);
    final v = viewport;
    final r = v.ballRadius;
    final p = preview;
    if (lines && p != null) {
      for (final run in [p.cuePath, p.objectPath, p.cueAfter]) {
        if (run.length < 2) continue;
        final path = Path();
        for (var i = 0; i < run.length; i++) {
          final at = v.toScreen(run[i].$1, run[i].$2);
          i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = casing,
        );
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = line,
        );
      }
    }

    final ghost = p?.ghost;
    if (ghost != null) {
      final g = v.toScreen(ghost.$1, ghost.$2);
      canvas.drawCircle(
        g,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = casing,
      );
      canvas.drawCircle(
        g,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = crossed ? refused : line,
      );
      if (crossed) {
        // A cross as well as the colour: never said by colour alone.
        final k = r * 1.25;
        final x =
            Paint()
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round
              ..color = refused;
        canvas.drawLine(g + Offset(-k, -k), g + Offset(k, k), x);
        canvas.drawLine(g + Offset(-k, k), g + Offset(k, -k), x);
      }
    }

    _cueStick(canvas);
  }

  /// The cue behind the cue ball, drawn back by the pull.
  void _cueStick(Canvas canvas) {
    final v = viewport;
    final c = v.toScreen(cue.$1, cue.$2);
    // On the screen the table's y runs up.
    final angle = math.atan2(-aim.dirY, aim.dirX);
    final gap = v.ballRadius + (0.012 + 0.16 * aim.power) * v.scale;
    final length = 1.1 * v.scale;
    final tip = (0.0065 * v.scale).clamp(1.5, 5.0);
    final butt = tip * 2.2;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle + math.pi);
    // Shaft: ash, then the wrap; the tip at the cue ball's side.
    final shaft = RRect.fromLTRBAndCorners(
      gap,
      -tip,
      gap + length,
      tip,
      topLeft: Radius.circular(tip),
      bottomLeft: Radius.circular(tip),
    );
    canvas.drawRRect(
      shaft.inflate(1),
      Paint()..color = const Color(0x8C000000),
    );
    canvas.drawRRect(shaft, Paint()..color = const Color(0xFFE9D7B0));
    canvas.drawRect(
      Rect.fromLTRB(gap + length * 0.55, -butt / 1.6, gap + length, butt / 1.6),
      Paint()..color = const Color(0xFF3B2414),
    );
    canvas.drawRect(
      Rect.fromLTRB(gap, -tip, gap + tip * 1.2, tip),
      Paint()..color = const Color(0xFF3E6FA8),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PoolAimPainter old) =>
      old.viewport != viewport ||
      old.cue != cue ||
      old.aim != aim ||
      old.preview != preview ||
      old.lines != lines ||
      old.crossed != crossed;
}

/// The drag on the table that aims: the aim turns with the finger around
/// the cue ball. Reports the finger (in this widget's space) for the loupe,
/// and null when it lifts.
class PoolAimSurface extends StatelessWidget {
  const PoolAimSurface({
    required this.viewport,
    required this.cue,
    required this.aim,
    required this.onAim,
    this.onFinger,
    this.enabled = true,
    super.key,
  });

  final PoolViewport viewport;

  /// The cue ball, in table metres.
  final (double, double) cue;
  final PoolAim aim;
  final ValueChanged<PoolAim> onAim;
  final ValueChanged<Offset?>? onFinger;
  final bool enabled;

  void _at(Offset local) {
    onFinger?.call(local);
    final next = aim.turnedTo(cue, viewport.toTable(local));
    if (next != aim) onAim(next);
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.expand();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanDown: (d) => _at(d.localPosition),
      onPanUpdate: (d) => _at(d.localPosition),
      onPanEnd: (_) => onFinger?.call(null),
      onPanCancel: () => onFinger?.call(null),
      child: const SizedBox.expand(),
    );
  }
}
