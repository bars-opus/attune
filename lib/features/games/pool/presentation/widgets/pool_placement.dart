import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:typed_data';

import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/material.dart';

import 'pool_ball_painter.dart';
import 'pool_cue_strip.dart';
import 'pool_viewport.dart';

/// Ball in hand (Spec §8.2): the cue ball sits in a ring; drag it and it is
/// drawn lifted, a finger's width above the touch. Over another ball or a
/// pocket (or, on the break, outside the head area) the ring turns red and
/// crossed, and it will not drop there: letting go puts it back where it
/// last stood legally. [onMoved] hears only legal places.
class PoolPlacement extends StatefulWidget {
  const PoolPlacement({
    required this.viewport,
    required this.at,
    required this.balls,
    required this.headOnly,
    required this.words,
    required this.onMoved,
    this.onProblem,
    super.key,
  });

  final PoolViewport viewport;

  /// Where the cue ball stands, in u.
  final (int, int) at;

  /// The other balls on the table.
  final List<PoolBallAt> balls;

  /// On the break: behind the head string only.
  final bool headOnly;
  final PoolControlWords words;
  final ValueChanged<(int, int)> onMoved;

  /// The place's problem while it is dragged (`PoolTable.placementProblem`'s
  /// word, or null), for the status row's sentence.
  final ValueChanged<String?>? onProblem;

  /// How far above the finger the ball is drawn while it is dragged.
  static const double lift = 44;

  /// The touch target round the ball.
  static const double target = 64;

  static const Key ballKey = ValueKey('pool-placement-ball');

  @override
  State<PoolPlacement> createState() => PoolPlacementState();
}

class PoolPlacementState extends State<PoolPlacement> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Where the ball is drawn while dragged, in u, and whether it may drop
  /// there.
  (int, int)? dragging;
  String? problem;

  (int, int) _toU(Offset local) {
    final (x, y) = widget.viewport.toTable(
      local - const Offset(0, PoolPlacement.lift),
    );
    return ((x * poolUnitsPerMetre).round(), (y * poolUnitsPerMetre).round());
  }

  void _move(Offset localInTable) {
    final at = _toU(localInTable);
    final p = widget.viewport.table.placementProblem(
      at,
      widget.balls,
      headOnly: widget.headOnly,
    );
    if (p != problem) widget.onProblem?.call(p);
    setState(() {
      dragging = at;
      problem = p;
    });
  }

  void _drop() {
    final at = dragging;
    final legal = problem == null;
    setState(() {
      dragging = null;
      problem = null;
    });
    widget.onProblem?.call(null);
    if (at != null && legal) widget.onMoved(at);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.viewport;
    final shown = dragging ?? widget.at;
    final centre = v.toScreenU(shown.$1, shown.$2);
    const t = PoolPlacement.target;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: PoolPlacementPainter(
                centre: centre,
                radius: v.ballRadius,
                lifted: dragging != null,
                illegal: problem != null,
              ),
            ),
          ),
        ),
        Positioned(
          left: centre.dx - t / 2,
          top: centre.dy - t / 2,
          width: t,
          height: t,
          child: Semantics(
            key: PoolPlacement.ballKey,
            label: widget.words.cueBallInHand,
            container: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // The finger's place in the table's space.
              onPanUpdate:
                  (d) => _move(
                    d.globalPosition -
                        (context.findRenderObject()! as RenderBox)
                            .localToGlobal(Offset.zero),
                  ),
              onPanEnd: (_) => _drop(),
              onPanCancel: _drop,
            ),
          ),
        ),
      ],
    );
  }
}

/// The cue ball in its ring; red and crossed where it may not drop.
class PoolPlacementPainter extends CustomPainter {
  PoolPlacementPainter({
    required this.centre,
    required this.radius,
    required this.lifted,
    required this.illegal,
  });

  final Offset centre;
  final double radius;
  final bool lifted;
  final bool illegal;

  static const Color ring = Color(0xFFFFFFFF);
  static const Color refused = Color(0xFFFF6B5E);

  static final Float64List _still = Float64List.fromList(const [
    1, 0, 0, 0, 1, 0, 0, 0, 1, //
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final r = radius * (lifted ? 1.15 : 1);
    paintPoolBall(canvas, centre, r, poolCue, turn: _still);
    final colour = illegal ? refused : ring;
    final ringR = r + 5;
    canvas.drawCircle(
      centre,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = const Color(0x99000000),
    );
    canvas.drawCircle(
      centre,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colour,
    );
    if (illegal) {
      final k = ringR * 0.75;
      final x =
          Paint()
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = refused;
      canvas.drawLine(centre + Offset(-k, -k), centre + Offset(k, k), x);
      canvas.drawLine(centre + Offset(-k, k), centre + Offset(k, -k), x);
    }
  }

  @override
  bool shouldRepaint(PoolPlacementPainter old) =>
      old.centre != centre ||
      old.radius != radius ||
      old.lifted != lifted ||
      old.illegal != illegal;
}
