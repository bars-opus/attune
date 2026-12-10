// The garland strung across the top of Conversations on a special day
// (owner 2026-12-10): fairy lights at Christmas, lanterns in Ramadan,
// bunting on a milestone... It drops in when the screen opens, sways when
// you scroll, swings where you tap and twinkles a while; then it rests, so
// nothing runs while it hangs still. Reduce motion: it just hangs there.
import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// A scrollable with the day's garland over its top: it keeps [space] free
/// above the content (the builder puts it there), and the garland scrolls
/// away with the content and sways with it.
class DayGarlandFrame extends StatefulWidget {
  const DayGarlandFrame({
    super.key,
    required this.look,
    required this.builder,
    this.onTap,
  });

  /// The day's look; none, and the scrollable is built as it was.
  final DayLook? look;

  /// A tap on the garland (it swings too): Conversations plays the day's
  /// moment again (owner 2026-12-10).
  final VoidCallback? onTap;

  final Widget Function(BuildContext context, double space) builder;

  @override
  State<DayGarlandFrame> createState() => _DayGarlandFrameState();
}

class _DayGarlandFrameState extends State<DayGarlandFrame> {
  final _offset = ValueNotifier<double>(0);
  final _garland = GlobalKey<DayGarlandState>();

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    _offset.value = n.metrics.pixels;
    if (n is ScrollUpdateNotification) {
      _garland.currentState?.nudge(n.scrollDelta ?? 0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    if (look == null) return widget.builder(context, 0);
    final height = garlandHeight(look.garland);
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.builder(context, height - 12),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: height,
          child: ValueListenableBuilder<double>(
            valueListenable: _offset,
            builder:
                (context, offset, child) => Transform.translate(
                  offset: Offset(0, -offset),
                  child: child,
                ),
            child: DayGarland(key: _garland, look: look, onPluck: widget.onTap),
          ),
        ),
      ],
    );
  }
}

/// The garland in a chat (owner 2026-12-10): the same as on Conversations
/// (the size the preview shows), hung under the header over the top of
/// the messages, taking no room from them. It
/// drops in on opening, sways as the messages scroll and swings where
/// you tap; nothing else (the day's moment plays once, from the greeting).
class DayChatGarland extends StatefulWidget {
  const DayChatGarland({
    super.key,
    required this.look,
    required this.controller,
  });

  /// Its size against Conversations': the same (owner 2026-12-10).
  static const scale = 1.0;

  /// The height it takes over the messages.
  static double heightFor(DayLook look) => garlandHeight(look.garland) * scale;

  final DayLook look;

  /// The message list: its scrolling sways the garland.
  final ScrollController controller;

  @override
  State<DayChatGarland> createState() => _DayChatGarlandState();
}

class _DayChatGarlandState extends State<DayChatGarland> {
  final _garland = GlobalKey<DayGarlandState>();
  double? _last;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    // Where the messages start, so the first scroll sways it too.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = widget.controller;
      if (mounted && _last == null && controller.positions.length == 1) {
        _last = controller.position.pixels;
      }
    });
  }

  @override
  void didUpdateWidget(DayChatGarland oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
      _last = null;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final controller = widget.controller;
    if (controller.positions.length != 1) return;
    final pixels = controller.position.pixels;
    final last = _last;
    _last = pixels;
    if (last != null) _garland.currentState?.nudge(pixels - last);
  }

  @override
  Widget build(BuildContext context) {
    const s = DayChatGarland.scale;
    final full = garlandHeight(widget.look.garland);
    return SizedBox(
      height: full * s,
      child: LayoutBuilder(
        builder:
            (context, constraints) => OverflowBox(
              alignment: Alignment.topCenter,
              minWidth: constraints.maxWidth / s,
              maxWidth: constraints.maxWidth / s,
              minHeight: full,
              maxHeight: full,
              child: Transform.scale(
                scale: s,
                alignment: Alignment.topCenter,
                child: DayGarland(key: _garland, look: widget.look),
              ),
            ),
      ),
    );
  }
}

/// How tall the garland hangs.
double garlandHeight(GarlandStyle style) => switch (style) {
  GarlandStyle.lanterns => 84,
  GarlandStyle.streamers => 62,
  GarlandStyle.hearts || GarlandStyle.eggs => 58,
  _ => 54,
};

double _spacing(GarlandStyle style) => switch (style) {
  GarlandStyle.fairyLights => 30,
  GarlandStyle.streamers => 22,
  GarlandStyle.hearts => 34,
  GarlandStyle.heartsAndPennants => 26,
  GarlandStyle.bunting => 26,
  GarlandStyle.eggs => 30,
  GarlandStyle.lanterns => 50,
  GarlandStyle.crescentBunting => 28,
};

class DayGarland extends StatefulWidget {
  const DayGarland({super.key, required this.look, this.onPluck});

  final DayLook look;

  /// After a tap on it (it swings, if motion is on).
  final VoidCallback? onPluck;

  @override
  State<DayGarland> createState() => DayGarlandState();
}

class DayGarlandState extends State<DayGarland>
    with SingleTickerProviderStateMixin {
  final _GarlandSim _sim = _GarlandSim();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _still = false;
  bool _appeared = false;

  /// Whether it is moving (tests).
  bool get moving => _ticker.isActive;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotionOf(context);
    if (_still) _stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _sim.dispose();
    super.dispose();
  }

  void _start() {
    if (_still || _ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _stop() {
    if (_ticker.isActive) _ticker.stop();
    _sim.rest();
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 1 / 20);
    _last = elapsed;
    _sim.step(dt);
    if (_sim.calm) _stop();
  }

  /// The content scrolled by [delta] pixels.
  void nudge(double delta) {
    if (_still || delta == 0) return;
    _sim.push(delta);
    _start();
  }

  void _pluck(Offset at) {
    HapticFeedback.selectionClick();
    widget.onPluck?.call();
    if (_still) return;
    _sim.pluck(at.dx);
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        _sim.width = width;
        final count = math.max(
          3,
          (width / _spacing(widget.look.garland)).floor(),
        );
        _sim.ensure(count);
        if (!_appeared) {
          _appeared = true;
          if (!_still) {
            _sim.appear();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _start();
            });
          }
        }
        final painter = _GarlandPainter(
          sim: _sim,
          look: widget.look,
          dark: dark,
        );
        // Decorative: a tap on it swings it; a tap anywhere else goes on to
        // what's under it (the painter only claims its own pieces).
        return ExcludeSemantics(
          child: GestureDetector(
            key: const ValueKey('day-garland'),
            behavior: HitTestBehavior.deferToChild,
            excludeFromSemantics: true,
            onTapDown: (d) => _pluck(d.localPosition),
            child: CustomPaint(size: Size.infinite, painter: painter),
          ),
        );
      },
    );
  }
}

/// The garland's motion: each piece a damped pendulum, the string a spring
/// that dips and bounces back; the lights' twinkle runs a few seconds.
class _GarlandSim extends ChangeNotifier {
  List<double> theta = [];
  List<double> omega = [];
  double sag = 0;
  double sagV = 0;
  double time = 0;
  double twinkleUntil = 0;

  /// The width it hangs across (a tap maps to pieces by it).
  double width = 0;

  static const _k = 55.0;
  static const _c = 2.6;
  static const _sagK = 70.0;
  static const _sagC = 6.0;

  double _wobble(int i) => 0.7 + 0.6 * ((i * 0.618034) % 1);

  void ensure(int n) {
    if (theta.length == n) return;
    theta = List.filled(n, 0);
    omega = List.filled(n, 0);
  }

  void appear() {
    final random = math.Random(7);
    for (var i = 0; i < omega.length; i++) {
      omega[i] = (random.nextDouble() - 0.5) * 1.6;
    }
    sag = -14;
    sagV = 0;
    twinkleUntil = time + 6;
  }

  void push(double delta) {
    final d = delta.clamp(-60.0, 60.0);
    for (var i = 0; i < omega.length; i++) {
      omega[i] = (omega[i] + d * 0.012 * _wobble(i)).clamp(-4.0, 4.0);
    }
    sagV -= d * 0.6;
    twinkleUntil = math.max(twinkleUntil, time + 2);
  }

  /// A tap at [x]: the pieces near it swing away from it.
  void pluck(double x) {
    final n = omega.length;
    for (var i = 0; i < n; i++) {
      final xi = width * (i + 0.5) / n;
      final d = (xi - x) / 70;
      final f = math.exp(-d * d);
      omega[i] = (omega[i] + 3.2 * f * (xi >= x ? 1 : -1)).clamp(-5.0, 5.0);
    }
    sagV += 70;
    twinkleUntil = math.max(twinkleUntil, time + 3);
  }

  void step(double dt) {
    time += dt;
    for (var i = 0; i < theta.length; i++) {
      final a = -_k * theta[i] - _c * omega[i];
      omega[i] += a * dt;
      theta[i] = (theta[i] + omega[i] * dt).clamp(-0.7, 0.7);
    }
    final sa = -_sagK * sag - _sagC * sagV;
    sagV += sa * dt;
    sag += sagV * dt;
    notifyListeners();
  }

  bool get calm {
    if (time < twinkleUntil) return false;
    if (sag.abs() > 0.05 || sagV.abs() > 0.1) return false;
    for (var i = 0; i < theta.length; i++) {
      if (theta[i].abs() > 0.002 || omega[i].abs() > 0.004) return false;
    }
    return true;
  }

  /// Hanging still (reduce motion, or come to rest).
  void rest() {
    for (var i = 0; i < theta.length; i++) {
      theta[i] = 0;
      omega[i] = 0;
    }
    sag = 0;
    sagV = 0;
    twinkleUntil = time;
    notifyListeners();
  }

  /// How bright light [i] is now (0 to 1).
  double glow(int i) {
    const still = 0.72;
    final left = twinkleUntil - time;
    if (left <= 0) return still;
    final amount = left.clamp(0.0, 1.0);
    final wave = 0.55 + 0.45 * math.sin(time * 2.6 + i * 1.7);
    return still + (wave - still) * amount;
  }
}

class _GarlandPainter extends CustomPainter {
  _GarlandPainter({required this.sim, required this.look, required this.dark})
    : super(repaint: sim);

  final _GarlandSim sim;
  final DayLook look;
  final bool dark;

  static const _top = 4.0;

  double get _sagDepth =>
      (look.garland == GarlandStyle.lanterns ? 12.0 : 16.0) + sim.sag;

  Offset _point(Size size, double t) {
    final a = Offset(-6, _top);
    final b = Offset(size.width + 6, _top);
    final c = Offset(size.width / 2, _top + 2 * _sagDepth);
    final u = 1 - t;
    return a * (u * u) + c * (2 * u * t) + b * (t * t);
  }

  double _tangent(Size size, double t) {
    final p = _point(size, math.max(0, t - 0.01));
    final q = _point(size, math.min(1, t + 0.01));
    return math.atan2(q.dy - p.dy, q.dx - p.dx);
  }

  Color _colour(int i) {
    final c = look.palette[i % look.palette.length];
    return dark ? Color.lerp(c, const Color(0xFF000000), 0.14)! : c;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = sim.theta.length;
    if (n == 0) return;

    final string = Path()..moveTo(_point(size, 0).dx, _point(size, 0).dy);
    for (var s = 1; s <= 40; s++) {
      final p = _point(size, s / 40);
      string.lineTo(p.dx, p.dy);
    }
    final stringColour = switch (look.garland) {
      GarlandStyle.fairyLights =>
        dark ? const Color(0xFF3D5444) : const Color(0xFF55705C),
      GarlandStyle.lanterns || GarlandStyle.crescentBunting =>
        dark ? const Color(0xFF8A7444) : const Color(0xFFB0965A),
      _ => dark ? const Color(0xFF5E5E5E) : const Color(0xFFA8A8A8),
    };
    canvas.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = stringColour,
    );

    for (var i = 0; i < n; i++) {
      final t = (i + 0.5) / n;
      final at = _point(size, t);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      switch (look.garland) {
        case GarlandStyle.fairyLights:
          canvas.rotate(sim.theta[i]);
          _bulb(canvas, _colour(i), sim.glow(i));
        case GarlandStyle.streamers:
          if (i % 3 == 1) {
            canvas.rotate(sim.theta[i]);
            _cord(canvas, 10);
            canvas.translate(0, 16);
            _star(canvas, 7, _colour(0));
          } else {
            canvas.rotate(_tangent(size, t) + sim.theta[i] * 0.7);
            _flag(canvas, _colour(i), 10, 32);
          }
        case GarlandStyle.hearts:
          canvas.rotate(sim.theta[i]);
          final cord = i.isEven ? 8.0 : 16.0;
          _cord(canvas, cord);
          canvas.translate(0, cord);
          _heart(canvas, _colour(i), 18);
        case GarlandStyle.heartsAndPennants:
          if (i.isOdd) {
            canvas.rotate(sim.theta[i]);
            _cord(canvas, 6);
            canvas.translate(0, 6);
            _heart(canvas, _colour(0), 15);
          } else {
            canvas.rotate(_tangent(size, t) + sim.theta[i] * 0.6);
            _flag(canvas, _colour(i ~/ 2 + 1), 18, 22);
          }
        case GarlandStyle.bunting:
          canvas.rotate(_tangent(size, t) + sim.theta[i] * 0.6);
          _flag(canvas, _colour(i), 21, 25);
        case GarlandStyle.eggs:
          canvas.rotate(sim.theta[i]);
          _cord(canvas, 7);
          canvas.translate(0, 7);
          _egg(canvas, _colour(i), i);
        case GarlandStyle.lanterns:
          canvas.rotate(sim.theta[i]);
          if (i % 3 == 1) {
            _cord(canvas, 12);
            canvas.translate(0, 12);
            _crescent(canvas, _colour(0), 9);
          } else {
            final cord =
                const [12.0, 26.0, 18.0][i % 3 == 0 ? (i ~/ 3) % 3 : 1];
            _cord(canvas, cord);
            canvas.translate(0, cord);
            _lantern(canvas, _colour(i % 2 == 0 ? 0 : 1), sim.glow(i));
          }
        case GarlandStyle.crescentBunting:
          canvas.rotate(_tangent(size, t) + sim.theta[i] * 0.6);
          final colour = _colour(i);
          _flag(canvas, colour, 22, 26);
          canvas.translate(0, 9);
          final mark = dark ? const Color(0xFFEDE6D6) : const Color(0xFFFFFBF0);
          if (i.isEven) {
            _crescent(canvas, mark, 4.6);
          } else {
            _star(canvas, 4, mark);
          }
      }
      canvas.restore();
    }
  }

  void _cord(Canvas canvas, double length) {
    canvas.drawLine(
      Offset.zero,
      Offset(0, length),
      Paint()
        ..strokeWidth = 1
        ..color = dark ? const Color(0xFF6A6A6A) : const Color(0xFFB4B4B4),
    );
  }

  /// A pennant hanging from the string, its point down.
  void _flag(Canvas canvas, Color colour, double w, double h) {
    final path =
        Path()
          ..moveTo(-w / 2, 0)
          ..lineTo(w / 2, 0)
          ..lineTo(0, h)
          ..close();
    canvas.drawPath(path, Paint()..color = colour);
    // A soft fold down the middle.
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w / 2, 0)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.07),
    );
  }

  void _bulb(Canvas canvas, Color colour, double glow) {
    // Glow behind, then the cap and the glass.
    canvas.drawCircle(
      const Offset(0, 11),
      15,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colour.withValues(alpha: (dark ? 0.55 : 0.4) * glow),
            colour.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: const Offset(0, 11), radius: 15),
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2.6, 0, 5.2, 4.5),
        const Radius.circular(1),
      ),
      Paint()..color = dark ? const Color(0xFF3D5444) : const Color(0xFF4F6B57),
    );
    final glass =
        Color.lerp(
          Color.lerp(colour, const Color(0xFF000000), 0.18),
          colour,
          glow,
        )!;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 11.5), width: 9, height: 14),
      Paint()..color = glass,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-1.6, 9), width: 2.4, height: 4.5),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55 * glow),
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

  void _heart(Canvas canvas, Color colour, double s) {
    canvas.drawPath(_heartPath(s), Paint()..color = colour);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-s * 0.24, s * 0.26),
        width: s * 0.16,
        height: s * 0.24,
      ),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.45),
    );
  }

  void _egg(Canvas canvas, Color colour, int i) {
    final body = Rect.fromCenter(
      center: const Offset(0, 10),
      width: 15,
      height: 20,
    );
    canvas.drawOval(body, Paint()..color = colour);
    canvas.save();
    canvas.clipPath(Path()..addOval(body));
    final mark =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85);
    final zig = Path()..moveTo(-8, 9);
    for (var k = 0; k < 6; k++) {
      zig.lineTo(-8 + (k + 0.5) * 2.8, k.isEven ? 6.5 : 9);
    }
    if (i.isEven) {
      canvas.drawPath(zig, mark);
      canvas.drawLine(const Offset(-8, 13), const Offset(8, 13), mark);
    } else {
      final dots = Paint()..color = mark.color;
      for (final p in const [
        Offset(-3, 7),
        Offset(3, 7),
        Offset(0, 12),
        Offset(-4, 15),
        Offset(4, 15),
      ]) {
        canvas.drawCircle(p, 1.3, dots);
      }
      canvas.drawLine(const Offset(-8, 3.5), const Offset(8, 3.5), mark);
    }
    canvas.restore();
  }

  void _lantern(Canvas canvas, Color colour, double glow) {
    final frame =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeJoin = StrokeJoin.round
          ..color = dark ? const Color(0xFFB08A3E) : const Color(0xFF9C7631);
    // Warm light around it.
    canvas.drawCircle(
      const Offset(0, 15),
      22,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(
              0xFFFFD27A,
            ).withValues(alpha: (dark ? 0.5 : 0.32) * glow),
            const Color(0xFFFFD27A).withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: const Offset(0, 15), radius: 22),
        ),
    );
    // Ring, cap, body (a fanous: narrow, wide, narrow), base, finial.
    canvas.drawCircle(const Offset(0, 1.6), 1.6, frame);
    final cap =
        Path()
          ..moveTo(-3, 3.2)
          ..lineTo(3, 3.2)
          ..lineTo(6, 7)
          ..lineTo(-6, 7)
          ..close();
    canvas.drawPath(cap, Paint()..color = frame.color);
    final body =
        Path()
          ..moveTo(-6, 7)
          ..lineTo(6, 7)
          ..lineTo(8.5, 15)
          ..lineTo(6, 24)
          ..lineTo(-6, 24)
          ..lineTo(-8.5, 15)
          ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(const Color(0xFFFFF1C4), colour, 1 - glow * 0.7)!,
            colour,
          ],
        ).createShader(
          Rect.fromCircle(center: const Offset(0, 15), radius: 10),
        ),
    );
    canvas.drawPath(body, frame);
    canvas.drawLine(const Offset(-8.5, 15), const Offset(8.5, 15), frame);
    canvas.drawLine(const Offset(0, 7), const Offset(0, 24), frame);
    final base =
        Path()
          ..moveTo(-6, 24)
          ..lineTo(6, 24)
          ..lineTo(3.5, 27.5)
          ..lineTo(-3.5, 27.5)
          ..close();
    canvas.drawPath(base, Paint()..color = frame.color);
    canvas.drawLine(const Offset(0, 27.5), const Offset(0, 31), frame);
  }

  void _crescent(Canvas canvas, Color colour, double r) {
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset(0, r), radius: r)),
      Path()..addOval(
        Rect.fromCircle(center: Offset(r * 0.45, r * 0.8), radius: r * 0.82),
      ),
    );
    canvas.drawPath(moon, Paint()..color = colour);
  }

  void _star(Canvas canvas, double r, Color colour) {
    final path = Path();
    for (var k = 0; k < 10; k++) {
      final radius = k.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + k * math.pi / 5;
      final p = Offset(math.cos(a) * radius, math.sin(a) * radius);
      if (k == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = colour);
  }

  /// Only the pieces and the string take a tap.
  @override
  bool? hitTest(Offset position) {
    final size = Size(sim.width, 0);
    final n = sim.theta.length;
    for (var i = 0; i < n; i++) {
      final at = _point(size, (i + 0.5) / n);
      final d = position - at;
      if (d.dx.abs() < 16 && d.dy > -8 && d.dy < 34) return true;
    }
    return false;
  }

  @override
  bool shouldRepaint(_GarlandPainter old) =>
      old.look != look || old.dark != dark;
}
