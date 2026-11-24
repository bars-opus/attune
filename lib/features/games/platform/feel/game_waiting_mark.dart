import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A slow breathing mark for the waiting states.
///
/// Three dots that pulse in sequence. Deliberately unhurried: the player
/// is waiting on a person, not a server, and a fast spinner would imply
/// something is loading and stuck. Under reduced motion it is a still
/// ellipsis.
class GameWaitingMark extends StatefulWidget {
  const GameWaitingMark({super.key, this.color = GameTheme.onGround});

  final Color color;

  @override
  State<GameWaitingMark> createState() => _GameWaitingMarkState();
}

class _GameWaitingMarkState extends State<GameWaitingMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  // didChangeDependencies, not initState: reduceMotionOf reads MediaQuery,
  // and an inherited widget cannot be read before initState completes.
  // Reading it here also means the mark stops if the setting changes
  // mid-session rather than staying stuck however it started.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      // One breath: never zero here, as reduced motion never gets this far.
      _controller.repeat(period: GameMotion.of(context, GameMotion.breath));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = widget.color;

    if (reduceMotionOf(context)) {
      return Icon(Icons.more_horiz_rounded, color: tint, size: 28);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, _) => CustomPaint(
            size: const Size(56, 14),
            painter: _WaitingDotsPainter(_controller.value, tint),
          ),
    );
  }
}

class _WaitingDotsPainter extends CustomPainter {
  const _WaitingDotsPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 3;
    final gap = size.width / (count + 1);
    for (var i = 0; i < count; i++) {
      // Offset per dot so they breathe in sequence rather than together.
      final phase = (progress + (i / count)) % 1;
      final swell = 0.5 + 0.5 * math.sin(phase * 2 * math.pi);
      canvas.drawCircle(
        Offset(gap * (i + 1), size.height / 2),
        3 + swell * 2.4,
        Paint()..color = color.withValues(alpha: 0.35 + swell * 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(_WaitingDotsPainter old) =>
      old.progress != progress || old.color != color;
}
