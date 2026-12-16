import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';

/// The intro's welcome (owner 2026-12-11): it comes in as the chat's
/// Valentine's moment does. Big hearts and flowers float up from below
/// the bottom edge, swaying, all the way up the screen; partway up each
/// one bursts and a few small hearts spill out, with small hearts rising
/// behind them. About three and a half seconds, played once. It never
/// takes a touch. Nothing with reduce motion.
///
/// Fills its parent.
class LoveRise extends StatefulWidget {
  const LoveRise({
    super.key,
    this.fromTop = false,
    this.onDone,
    this.colours = const [
      Color(0xFFE5485F),
      Color(0xFFF59AAE),
      Color(0xFFD9304D),
      Color(0xFFF8C1CF),
    ],
  });

  /// Falls from above the top edge instead of rising from below.
  final bool fromTop;

  /// Called once it has finished playing.
  final VoidCallback? onDone;

  /// The hearts' and flowers' colours.
  final List<Color> colours;

  /// How long it plays (the chat's day moments run the same).
  static const duration = Duration(milliseconds: 3600);

  @override
  State<LoveRise> createState() => _LoveRiseState();
}

class _LoveRiseState extends State<LoveRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: LoveRise.duration,
  )..addStatusListener((status) {
    if (status == AnimationStatus.completed) widget.onDone?.call();
  });
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!reduceMotionOf(context)) _play.forward();
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotionOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox.expand(
          child: AnimatedBuilder(
            animation: _play,
            builder:
                (context, _) =>
                    _play.isCompleted
                        ? const SizedBox.shrink()
                        : CustomPaint(
                          key: const ValueKey('love-rise'),
                          painter: _RisePainter(
                            s: _play.value * _RisePainter.seconds,
                            colours: widget.colours,
                            down: widget.fromTop,
                          ),
                        ),
          ),
        ),
      ),
    );
  }
}

class _RisePainter extends CustomPainter {
  _RisePainter({required this.s, required this.colours, required this.down});

  /// Seconds into the play.
  final double s;
  final List<Color> colours;

  /// Falling from the top rather than rising from the bottom.
  final bool down;

  /// Where something [travelled] along its way sits, starting [lead]
  /// beyond the edge it comes in from.
  double _y(Size size, double lead, double travelled) =>
      down ? -lead + travelled : size.height + lead - travelled;

  static const seconds = 3.6;
  static const _gold = Color(0xFFF2C14E);

  Color _pick(math.Random r) => colours[r.nextInt(colours.length)];

  /// A heart centred on the origin, [s] tall.
  static Path _heart(double s) {
    final w = s / 2;
    return Path()
      ..moveTo(0, -s * 0.2)
      ..cubicTo(-w * 0.1, -s * 0.45, -w, -s * 0.55, -w, -s * 0.2)
      ..cubicTo(-w, s * 0.12, -w * 0.3, s * 0.28, 0, s * 0.48)
      ..cubicTo(w * 0.3, s * 0.28, w, s * 0.12, w, -s * 0.2)
      ..cubicTo(w, -s * 0.55, w * 0.1, -s * 0.45, 0, -s * 0.2)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // In over a quarter second, out over the last 0.8 (as the chat's).
    final alpha = math
        .min(math.min(s / 0.25, (seconds - s) / 0.8), 1.0)
        .clamp(0.0, 1.0);
    if (alpha <= 0) return;
    // Fixed seed: the same welcome every time (and in tests).
    final r = math.Random(14);

    // Small hearts behind the big ones.
    for (var i = 0; i < 16; i++) {
      final x0 = r.nextDouble() * size.width;
      final delay = r.nextDouble() * 1.6;
      final v = 120 + r.nextDouble() * 90;
      final ph = r.nextDouble() * math.pi * 2;
      final heart = 10 + r.nextDouble() * 8;
      final colour = _pick(r);
      final t = s - delay;
      if (t < 0) continue;
      final y = _y(size, 16, v * t);
      canvas
        ..save()
        ..translate(x0 + 10 * math.sin(2 * t + ph), y)
        ..drawPath(
          _heart(heart),
          Paint()..color = colour.withValues(alpha: alpha * 0.55),
        )
        ..restore();
    }

    // The big ones: hearts and flowers in turn, spread across the width,
    // all the way up the screen.
    const count = 9;
    for (var i = 0; i < count; i++) {
      final x0 =
          size.width * (0.07 + 0.86 * (i + 0.2 + r.nextDouble() * 0.6) / count);
      final delay = r.nextDouble() * 0.9;
      final v = 200 + r.nextDouble() * 90;
      final scale = 1.3 + r.nextDouble() * 0.8;
      final popAt = 0.9 + r.nextDouble() * 0.8;
      final ph = r.nextDouble() * math.pi * 2;
      final colour = colours[i % colours.length];
      final t = s - delay;
      if (t < 0) continue;
      final y = _y(size, 50, v * t);
      if (y < -80 || y > size.height + 80) continue;
      final popped = ((t - popAt) / 0.5).clamp(0.0, 1.0);
      final eased = 1 - (1 - popped) * (1 - popped);
      canvas
        ..save()
        ..translate(x0 + 10 * math.sin(1.3 * t + ph), y)
        ..rotate(0.12 * math.sin(1.7 * t + ph))
        ..scale(scale);
      if (i.isEven) {
        _bigHeart(canvas, colour, alpha, eased);
      } else {
        _flower(canvas, colour, alpha, eased);
      }
      // Small hearts spilling out once it bursts.
      final out = t - popAt;
      if (out > 0) {
        for (var k = 0; k < 5; k++) {
          // Spilling the way it travels.
          final a = (down ? 1 : -1) * math.pi / 2 + (k - 2) * 0.42;
          final d = 18 + 46 * out;
          final p = Offset(
            math.cos(a) * d * 0.8,
            (down ? 6 : -6) + math.sin(a) * d,
          );
          final fadeOut = (1 - out / 1.4).clamp(0.0, 1.0);
          canvas
            ..save()
            ..translate(p.dx, p.dy)
            ..drawPath(
              _heart(8 + 4 * (k % 2)),
              Paint()
                ..color = (k.isEven
                        ? const Color(0xFFE5485F)
                        : const Color(0xFFF59AAE))
                    .withValues(alpha: alpha * fadeOut),
            )
            ..restore();
        }
      }
      canvas.restore();
    }
  }

  /// A big heart with a soft glow and a shine; it swells a little as it
  /// bursts.
  void _bigHeart(Canvas canvas, Color colour, double alpha, double burst) {
    final heart = _heart(28 * (1 + 0.12 * math.sin(burst * math.pi)));
    canvas
      ..drawPath(
        heart,
        Paint()
          ..color = colour.withValues(alpha: 0.4 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(heart, Paint()..color = colour.withValues(alpha: alpha))
      ..drawOval(
        const Rect.fromLTWH(-9, -8, 6, 4),
        Paint()..color = Colors.white.withValues(alpha: 0.45 * alpha),
      );
  }

  /// A five-petal flower: a bud on the way up that opens as it bursts.
  void _flower(Canvas canvas, Color colour, double alpha, double open) {
    final spread = 0.55 + 0.45 * open;
    final petal = Paint()..color = colour.withValues(alpha: alpha);
    final inner = Paint()..color = Colors.white.withValues(alpha: 0.35 * alpha);
    for (var k = 0; k < 5; k++) {
      final a = -math.pi / 2 + k * 2 * math.pi / 5;
      canvas
        ..save()
        ..rotate(a)
        ..drawOval(
          Rect.fromCenter(
            center: Offset(8 * spread, 0),
            width: 15 * spread + 3,
            height: 11,
          ),
          petal,
        )
        ..drawOval(
          Rect.fromCenter(
            center: Offset(6 * spread, 0),
            width: 6 * spread + 2,
            height: 4,
          ),
          inner,
        )
        ..restore();
    }
    canvas.drawCircle(
      Offset.zero,
      3.6,
      Paint()..color = _gold.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_RisePainter old) => old.s != s;
}
