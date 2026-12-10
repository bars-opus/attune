// The day's moment over the chat (owner 2026-12-10): snow at Christmas,
// fireworks for New Year, gifts on Valentine's... about three and a half
// seconds, played once when the occasion arrives (the welcome) and when a
// greeting for the day is sent or arrives. It never takes a touch; a touch
// fades it early. Reduce motion: it doesn't play.
import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DayEffectLayer extends StatefulWidget {
  const DayEffectLayer({super.key});

  /// How long one effect plays.
  static const duration = Duration(milliseconds: 3600);

  @override
  State<DayEffectLayer> createState() => DayEffectLayerState();
}

class DayEffectLayerState extends State<DayEffectLayer>
    with TickerProviderStateMixin {
  late final AnimationController _run;
  late final AnimationController _fade;

  @override
  void initState() {
    super.initState();
    _run = AnimationController(vsync: this, duration: DayEffectLayer.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _end();
      });
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    )..addStatusListener((status) {
      if (status == AnimationStatus.dismissed) _end();
    });
  }

  DayLook? _look;
  int _seed = 0;

  /// The effect playing, if any (tests).
  DayEffect? get playing => _look?.effect;

  @override
  void dispose() {
    _run.dispose();
    _fade.dispose();
    super.dispose();
  }

  /// Plays [look]'s effect from the start (one at a time: a new one
  /// replaces the one playing).
  void play(DayLook look) {
    if (!mounted || reduceMotionOf(context)) return;
    if (look.effect == DayEffect.fireworks) HapticFeedback.lightImpact();
    setState(() {
      _look = look;
      _seed++;
    });
    _fade.value = 1;
    _run.forward(from: 0);
  }

  /// A touch: fade out now.
  void skip() {
    if (_look == null || _fade.isAnimating) return;
    _fade.reverse();
  }

  void _end() {
    if (_look == null) return;
    _run.stop();
    setState(() => _look = null);
  }

  @override
  Widget build(BuildContext context) {
    final look = _look;
    if (look == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          key: const ValueKey('day-effect'),
          size: Size.infinite,
          painter: _EffectPainter(
            look: look,
            run: _run,
            fade: _fade,
            seed: _seed,
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      ),
    );
  }
}

/// A screen with the day's moment over it, for a screen that has no
/// state of its own to hold the layer (Conversations): [builder] gets
/// `play`. A touch anywhere fades a moment early, as in the chat.
class DayMomentStage extends StatefulWidget {
  const DayMomentStage({super.key, required this.builder});

  final Widget Function(BuildContext context, void Function(DayLook) play)
  builder;

  @override
  State<DayMomentStage> createState() => _DayMomentStageState();
}

class _DayMomentStageState extends State<DayMomentStage> {
  final _layer = GlobalKey<DayEffectLayerState>();

  void _play(DayLook look) => _layer.currentState?.play(look);

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _layer.currentState?.skip(),
      child: Stack(
        children: [
          widget.builder(context, _play),
          Positioned.fill(child: DayEffectLayer(key: _layer)),
        ],
      ),
    );
  }
}

class _EffectPainter extends CustomPainter {
  _EffectPainter({
    required this.look,
    required this.run,
    required this.fade,
    required this.seed,
    required this.dark,
  }) : super(repaint: Listenable.merge([run, fade]));

  final DayLook look;
  final AnimationController run;
  final AnimationController fade;
  final int seed;
  final bool dark;

  static const _seconds = 3.6;

  Color _pick(math.Random r) => look.palette[r.nextInt(look.palette.length)];

  @override
  void paint(Canvas canvas, Size size) {
    final s = run.value * _seconds;
    // In over a quarter second, out over the last 0.8.
    final alpha =
        math
            .min(math.min(s / 0.25, (_seconds - s) / 0.8), 1.0)
            .clamp(0.0, 1.0) *
        fade.value;
    if (alpha <= 0) return;
    final r = math.Random(seed * 7919 + look.effect.index);
    switch (look.effect) {
      case DayEffect.snow:
        _snow(canvas, size, s, alpha, r);
      case DayEffect.fireworks:
        _fireworks(canvas, size, s, alpha, r);
      case DayEffect.gifts:
        _gifts(canvas, size, s, alpha, r);
      case DayEffect.blossoms:
        _falling(canvas, size, s, alpha, r, _blossom, count: 28);
      case DayEffect.hearts:
        _risingHearts(canvas, size, s, alpha, r);
      case DayEffect.confetti:
        _confetti(canvas, size, s, alpha, r);
      case DayEffect.birthdayCake:
        _cake(canvas, size, s, alpha);
        _confetti(canvas, size, s, alpha, r);
      case DayEffect.lanterns:
        _lanterns(canvas, size, s, alpha, r);
      case DayEffect.stars:
        _stars(canvas, size, s, alpha, r);
    }
  }

  void _snow(Canvas canvas, Size size, double s, double alpha, math.Random r) {
    final colour = dark ? const Color(0xFFFFFFFF) : const Color(0xFFAFC4DB);
    for (var i = 0; i < 70; i++) {
      final x0 = r.nextDouble() * size.width;
      final y0 = -r.nextDouble() * size.height * 0.7;
      final v = 90 + r.nextDouble() * 110;
      final amp = 10 + r.nextDouble() * 18;
      final f = 0.8 + r.nextDouble() * 1.4;
      final ph = r.nextDouble() * math.pi * 2;
      final radius = 1.6 + r.nextDouble() * 2.8;
      final p = Offset(x0 + amp * math.sin(f * s + ph), y0 + v * s);
      final paint = Paint()..color = colour.withValues(alpha: 0.9 * alpha);
      if (radius > 3.6) {
        // The bigger ones as six-armed flakes.
        paint
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round;
        for (var k = 0; k < 3; k++) {
          final a = k * math.pi / 3 + s * 0.8;
          final d = Offset(math.cos(a), math.sin(a)) * (radius * 1.5);
          canvas.drawLine(p - d, p + d, paint);
        }
      } else {
        canvas.drawCircle(p, radius, paint);
      }
    }
  }

  void _fireworks(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    math.Random r,
  ) {
    const starts = [0.05, 0.55, 1.05, 1.5, 2.0];
    for (final t0 in starts) {
      final centre = Offset(
        size.width * (0.18 + r.nextDouble() * 0.64),
        size.height * (0.14 + r.nextDouble() * 0.34),
      );
      final colour = _pick(r);
      final second = _pick(r);
      final sparks = 28 + r.nextInt(8);
      final speeds = [
        for (var k = 0; k < sparks; k++) 120 + r.nextDouble() * 110,
      ];
      final tau = s - t0;
      if (tau < 0 || tau > 1.5) continue;
      final life = (1 - tau / 1.5).clamp(0.0, 1.0);
      Offset at(int k, double t) {
        final a = k * 2 * math.pi / sparks;
        final v = speeds[k];
        return centre +
            Offset(math.cos(a), math.sin(a)) * (v * t * (1 - 0.32 * t)) +
            Offset(0, 55 * t * t);
      }

      // The flash at the start.
      if (tau < 0.18) {
        canvas.drawCircle(
          centre,
          18 * (1 - tau / 0.18) + 4,
          Paint()..color = colour.withValues(alpha: 0.35 * alpha),
        );
      }
      for (var k = 0; k < sparks; k++) {
        final head = at(k, tau);
        final tail = at(k, math.max(0, tau - 0.09));
        canvas.drawLine(
          tail,
          head,
          Paint()
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = (k.isEven ? colour : second).withValues(
              alpha: alpha * life,
            ),
        );
        // A glint at the tip.
        canvas.drawCircle(
          head,
          1.4,
          Paint()
            ..color = const Color(
              0xFFFFFFFF,
            ).withValues(alpha: alpha * life * (dark ? 0.9 : 0.6)),
        );
      }
    }
  }

  void _falling(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    math.Random r,
    void Function(Canvas, Color, double) draw, {
    required int count,
  }) {
    for (var i = 0; i < count; i++) {
      final x0 = r.nextDouble() * size.width;
      final y0 = -20 - r.nextDouble() * size.height * 0.6;
      final v = 110 + r.nextDouble() * 120;
      final amp = 14 + r.nextDouble() * 24;
      final f = 0.9 + r.nextDouble() * 1.2;
      final ph = r.nextDouble() * math.pi * 2;
      final spin = (r.nextDouble() - 0.5) * 4;
      final scale = 0.7 + r.nextDouble() * 0.6;
      final colour = _pick(r);
      canvas.save();
      canvas.translate(x0 + amp * math.sin(f * s + ph), y0 + v * s);
      canvas.rotate(ph + spin * s);
      // A slow flip, so they tumble.
      canvas.scale(scale * (0.55 + 0.45 * math.cos(f * 1.7 * s + ph)), scale);
      draw(canvas, colour.withValues(alpha: alpha * 0.92), 1);
      canvas.restore();
    }
  }

  void _blossom(Canvas canvas, Color colour, double _) {
    final paint = Paint()..color = colour;
    for (var k = 0; k < 5; k++) {
      final a = k * 2 * math.pi / 5;
      canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * 4.6, 3.8, paint);
    }
    canvas.drawCircle(
      Offset.zero,
      2.4,
      Paint()..color = const Color(0xFFF2C14E).withValues(alpha: colour.a),
    );
  }

  Path _heartPath(double s) {
    final w = s / 2;
    return Path()
      ..moveTo(0, s * 0.3)
      ..cubicTo(-w * 0.1, s * 0.05, -w, -s * 0.05, -w, s * 0.3)
      ..cubicTo(-w, s * 0.62, -w * 0.3, s * 0.78, 0, s * 0.98)
      ..cubicTo(w * 0.3, s * 0.78, w, s * 0.62, w, s * 0.3)
      ..cubicTo(w, -s * 0.05, w * 0.1, s * 0.05, 0, s * 0.3)
      ..close();
  }

  void _risingHearts(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    math.Random r,
  ) {
    for (var i = 0; i < 24; i++) {
      final x0 = r.nextDouble() * size.width;
      final delay = r.nextDouble() * 1.4;
      final v = 170 + r.nextDouble() * 140;
      final amp = 10 + r.nextDouble() * 18;
      final ph = r.nextDouble() * math.pi * 2;
      final heart = 12 + r.nextDouble() * 12;
      final colour = _pick(r);
      final t = s - delay;
      if (t < 0) continue;
      final y = size.height + 20 - v * t;
      if (y < -30) continue;
      final rise = (1 - (size.height - y) / size.height).clamp(0.2, 1.0);
      canvas.save();
      canvas.translate(x0 + amp * math.sin(2 * t + ph), y);
      canvas.rotate(0.2 * math.sin(3 * t + ph));
      canvas.drawPath(
        _heartPath(heart),
        Paint()..color = colour.withValues(alpha: alpha * rise * 0.9),
      );
      canvas.restore();
    }
  }

  void _confetti(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    math.Random r,
  ) {
    // Two bursts from the top corners, falling through the middle.
    for (var i = 0; i < 90; i++) {
      final left = i.isEven;
      final origin = Offset(left ? 0 : size.width, size.height * 0.08);
      final vx = (left ? 1 : -1) * (120 + r.nextDouble() * 260);
      final vy = -120 + r.nextDouble() * 220;
      final delay = r.nextDouble() * 0.25;
      final spin = 4 + r.nextDouble() * 8;
      final colour = _pick(r);
      final t = s - delay;
      if (t < 0) continue;
      // Air slows them; gravity takes over.
      final drag = (1 - math.exp(-1.6 * t)) / 1.6;
      final p = origin + Offset(vx * drag, vy * drag + 160 * t * t);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(spin * t);
      canvas.scale(1, math.cos(spin * 1.3 * t));
      canvas.drawRect(
        const Rect.fromLTWH(-3, -5, 6, 10),
        Paint()..color = colour.withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  /// Valentine's: gift boxes float up from the bottom, swaying; partway
  /// up each lid pops and a few hearts spill out, with small hearts
  /// rising among them.
  void _gifts(Canvas canvas, Size size, double s, double alpha, math.Random r) {
    // Small hearts behind the boxes.
    for (var i = 0; i < 14; i++) {
      final x0 = r.nextDouble() * size.width;
      final delay = r.nextDouble() * 1.6;
      final v = 120 + r.nextDouble() * 90;
      final ph = r.nextDouble() * math.pi * 2;
      final heart = 8 + r.nextDouble() * 7;
      final colour = _pick(r);
      final t = s - delay;
      if (t < 0) continue;
      final y = size.height + 16 - v * t;
      canvas.save();
      canvas.translate(x0 + 10 * math.sin(2 * t + ph), y);
      canvas.drawPath(
        _heartPath(heart),
        Paint()..color = colour.withValues(alpha: alpha * 0.55),
      );
      canvas.restore();
    }
    const ribbon = Color(0xFFF2C14E);
    const count = 9;
    for (var i = 0; i < count; i++) {
      final x0 =
          size.width * (0.07 + 0.86 * (i + 0.2 + r.nextDouble() * 0.6) / count);
      // Big, and all the way up the screen.
      final delay = r.nextDouble() * 0.9;
      final v = 200 + r.nextDouble() * 90;
      final scale = 1.3 + r.nextDouble() * 0.8;
      final popAt = 0.9 + r.nextDouble() * 0.8;
      final ph = r.nextDouble() * math.pi * 2;
      final box = look.palette[i % look.palette.length];
      final t = s - delay;
      if (t < 0) continue;
      final y = size.height + 50 - v * t;
      if (y < -80) continue;
      canvas.save();
      canvas.translate(x0 + 10 * math.sin(1.3 * t + ph), y);
      canvas.rotate(0.12 * math.sin(1.7 * t + ph));
      canvas.scale(scale);
      final fill = Paint()..color = box.withValues(alpha: alpha);
      final tie = Paint()..color = ribbon.withValues(alpha: alpha);
      final edge =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = const Color(0xFF000000).withValues(alpha: alpha * 0.12);
      // The box and its ribbon.
      final body = RRect.fromLTRBR(-13, -6, 13, 16, const Radius.circular(2));
      canvas.drawRRect(body, fill);
      canvas.drawRRect(body, edge);
      canvas.drawRect(const Rect.fromLTRB(-2.2, -6, 2.2, 16), tie);
      // The lid: on until it pops, then lifts away, tipping over.
      final popped = ((t - popAt) / 0.5).clamp(0.0, 1.0);
      final eased = 1 - (1 - popped) * (1 - popped);
      canvas.save();
      canvas.translate(-6 * eased, -18 * eased);
      canvas.rotate(-0.6 * eased);
      final lid = RRect.fromLTRBR(-15, -11, 15, -5, const Radius.circular(2));
      canvas.drawRRect(lid, fill);
      canvas.drawRRect(lid, edge);
      canvas.drawRect(const Rect.fromLTRB(-2.2, -11, 2.2, -5), tie);
      // The bow on the lid.
      canvas.drawOval(const Rect.fromLTRB(-9, -17, -1, -11), tie);
      canvas.drawOval(const Rect.fromLTRB(1, -17, 9, -11), tie);
      canvas.drawCircle(const Offset(0, -12), 2, tie);
      canvas.restore();
      // Hearts spilling out once it's open.
      final out = t - popAt;
      if (out > 0) {
        for (var k = 0; k < 5; k++) {
          final a = -math.pi / 2 + (k - 2) * 0.42;
          final d = 18 + 46 * out;
          final p = Offset(math.cos(a) * d * 0.8, -6 + math.sin(a) * d);
          final fadeOut = (1 - out / 1.4).clamp(0.0, 1.0);
          canvas.save();
          canvas.translate(p.dx, p.dy);
          canvas.drawPath(
            _heartPath(8 + 4 * (k % 2)),
            Paint()
              ..color = (k.isEven ? const Color(0xFFE5485F) : const Color(0xFFF59AAE))
                  .withValues(alpha: alpha * fadeOut),
          );
          canvas.restore();
        }
      }
      canvas.restore();
    }
  }

  /// One big birthday cake: it rises from below the screen, settles a
  /// little under the middle with a gentle bob, candles flickering.
  void _cake(Canvas canvas, Size size, double s, double alpha) {
    final w = math.min(size.width * 0.58, 240.0);
    final rise = Curves.easeOutBack.transform((s / 1.3).clamp(0.0, 1.0));
    final rest = size.height * 0.62;
    final start = size.height + w * 0.9;
    final y = start + (rest - start) * rise + 3 * math.sin(2.2 * s);
    canvas.save();
    canvas.translate(size.width / 2, y);
    canvas.scale(w / 200);
    Paint paint(Color c) => Paint()..color = c.withValues(alpha: alpha);
    final line =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFF8A5A44).withValues(alpha: alpha * 0.35);
    // The plate.
    canvas.drawOval(
      const Rect.fromLTRB(-104, 58, 104, 78),
      paint(dark ? const Color(0xFFE6E2EC) : const Color(0xFFFFFFFF)),
    );
    canvas.drawOval(const Rect.fromLTRB(-104, 58, 104, 78), line);
    // The bottom tier, its icing dripping over the edge.
    final bottom = RRect.fromLTRBR(-88, 4, 88, 68, const Radius.circular(10));
    canvas.drawRRect(bottom, paint(const Color(0xFFF4A6B8)));
    canvas.drawRRect(bottom, line);
    final drip = Path()..moveTo(-88, 14);
    for (var i = 0; i < 8; i++) {
      final x = -88 + i * 22.0;
      drip
        ..lineTo(x, 22)
        ..quadraticBezierTo(x + 5, 34 + (i % 3) * 6, x + 11, 22)
        ..lineTo(x + 22, 18);
    }
    drip
      ..lineTo(88, 4)
      ..lineTo(-88, 4)
      ..close();
    canvas.drawPath(drip, paint(const Color(0xFFFFF6EE)));
    // Sprinkles on the bottom tier.
    for (var i = 0; i < 9; i++) {
      final c = look.palette[i % look.palette.length];
      canvas.drawCircle(
        Offset(-72 + i * 18.0, 50 + (i.isEven ? 0 : 6)),
        2.6,
        paint(c),
      );
    }
    // The top tier.
    final top = RRect.fromLTRBR(-58, -44, 58, 8, const Radius.circular(9));
    canvas.drawRRect(top, paint(const Color(0xFFFFE3A3)));
    canvas.drawRRect(top, line);
    final topIcing = Path()..moveTo(-58, -34);
    for (var i = 0; i < 6; i++) {
      final x = -58 + i * 19.33;
      topIcing.quadraticBezierTo(x + 9.6, -22 + (i % 2) * 5, x + 19.33, -34);
    }
    topIcing
      ..lineTo(58, -44)
      ..lineTo(-58, -44)
      ..close();
    canvas.drawPath(topIcing, paint(const Color(0xFFFFFFFF)));
    // A ribbon of hearts round the top tier.
    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.translate(-40 + i * 20.0, -12);
      canvas.drawPath(_heartPath(9), paint(const Color(0xFFE5485F)));
      canvas.restore();
    }
    // Three candles, their flames flickering.
    for (var i = 0; i < 3; i++) {
      final x = -28 + i * 28.0;
      final candle = RRect.fromLTRBR(x - 4, -76, x + 4, -44, const Radius.circular(2));
      canvas.drawRRect(candle, paint(look.palette[(i + 1) % look.palette.length]));
      canvas.drawRRect(candle, line);
      final lit = (s - 0.9).clamp(0.0, 0.3) / 0.3;
      if (lit <= 0) continue;
      final flicker = 1 + 0.12 * math.sin(14 * s + i * 2.1);
      canvas.drawCircle(
        Offset(x, -86),
        16,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFD27A).withValues(alpha: alpha * lit * 0.55),
              const Color(0xFFFFD27A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(x, -86), radius: 16)),
      );
      canvas.save();
      canvas.translate(x, -80);
      canvas.scale(lit, lit * flicker);
      final flame =
          Path()
            ..moveTo(0, -16)
            ..quadraticBezierTo(7, -4, 0, 0)
            ..quadraticBezierTo(-7, -4, 0, -16)
            ..close();
      canvas.drawPath(flame, paint(const Color(0xFFFFB238)));
      canvas.scale(0.5);
      canvas.drawPath(flame, paint(const Color(0xFFFFF1B0)));
      canvas.restore();
    }
    canvas.restore();
  }

  void _lanterns(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    math.Random r,
  ) {
    for (var i = 0; i < 8; i++) {
      final x0 = size.width * (0.08 + 0.84 * (i + r.nextDouble() * 0.6) / 8.4);
      final delay = r.nextDouble() * 0.9;
      final v = 70 + r.nextDouble() * 60;
      final scale = 0.8 + r.nextDouble() * 0.5;
      final colour = look.palette[i % 2];
      final t = s - delay;
      if (t < 0) continue;
      final y = size.height * 0.95 - v * t;
      // They light up as they rise.
      final light = (t / 0.8).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(x0 + 6 * math.sin(1.4 * t + i), y);
      canvas.scale(scale);
      canvas.drawCircle(
        Offset.zero,
        34,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(
                0xFFFFD27A,
              ).withValues(alpha: alpha * light * (dark ? 0.55 : 0.4)),
              const Color(0xFFFFD27A).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 34)),
      );
      final body =
          Path()
            ..moveTo(-7, -12)
            ..lineTo(7, -12)
            ..lineTo(10, 0)
            ..lineTo(7, 12)
            ..lineTo(-7, 12)
            ..lineTo(-10, 0)
            ..close();
      canvas.drawPath(
        body,
        Paint()
          ..color = Color.lerp(
            colour,
            const Color(0xFFFFF1C4),
            0.55 * light,
          )!.withValues(alpha: alpha),
      );
      final frame =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeJoin = StrokeJoin.round
            ..color = const Color(0xFF9C7631).withValues(alpha: alpha);
      canvas.drawPath(body, frame);
      canvas.drawLine(const Offset(-10, 0), const Offset(10, 0), frame);
      canvas.drawLine(const Offset(-4, -16), const Offset(4, -16), frame);
      canvas.drawLine(const Offset(-4, -16), const Offset(-7, -12), frame);
      canvas.drawLine(const Offset(4, -16), const Offset(7, -12), frame);
      canvas.drawLine(const Offset(0, 12), const Offset(0, 17), frame);
      canvas.restore();
    }
  }

  void _stars(Canvas canvas, Size size, double s, double alpha, math.Random r) {
    for (var i = 0; i < 46; i++) {
      final p = Offset(
        r.nextDouble() * size.width,
        r.nextDouble() * size.height * 0.8,
      );
      final t0 = r.nextDouble() * 2.3;
      const life = 1.25;
      final radius = 3.5 + r.nextDouble() * 5;
      final colour = i % 3 == 0 ? const Color(0xFFFFF6D8) : _pick(r);
      final t = s - t0;
      if (t < 0 || t > life) continue;
      final glow = math.sin(math.pi * t / life);
      final path = Path();
      for (var k = 0; k < 8; k++) {
        final rr = k.isEven ? radius : radius * 0.32;
        final a = -math.pi / 2 + k * math.pi / 4;
        final q = p + Offset(math.cos(a), math.sin(a)) * rr - Offset(0, 14 * t);
        k == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = colour.withValues(alpha: alpha * glow),
      );
    }
  }

  @override
  bool shouldRepaint(_EffectPainter old) =>
      old.look != look || old.seed != seed || old.dark != dark;
}
