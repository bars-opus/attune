// What the partner's avatar in the chat header wears on a special day
// (owner 2026-12-10): a Santa hat, a party hat, bunny ears, or a small
// crescent or heart badge (no hat for the faith days). It drops on with a
// little bounce; with reduce motion it is just there.
import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:flutter/material.dart';

/// The day's look for everything under the chat (the header's hat, the
/// reactions), so no widget between needs to pass it on.
class DayLookScope extends InheritedWidget {
  const DayLookScope({super.key, required this.look, required super.child});

  final DayLook? look;

  static DayLook? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DayLookScope>()?.look;

  /// Without depending on it (a long-press reading it once).
  static DayLook? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DayLookScope>()?.look;

  @override
  bool updateShouldNotify(DayLookScope old) => old.look != look;
}

/// [avatar] wearing the day's hat, if it is a special day.
class DayHatted extends StatelessWidget {
  const DayHatted({super.key, required this.size, required this.child});

  /// The avatar's size.
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = DayLookScope.of(context);
    if (look == null) return child;
    final hat = look.hat;
    final badge = hat == DayHat.crescent || hat == DayHat.heart;
    final width = badge ? size * 0.42 : size * 0.7;
    final height = badge ? size * 0.42 : size * 0.6;
    final painted = CustomPaint(
      key: ValueKey('day-hat-${hat.name}'),
      size: Size(width, height),
      painter: _HatPainter(hat, look.palette),
    );
    final still = reduceMotionOf(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          // Within the header pill's padding (it clips).
          top: badge ? -size * 0.05 : -size * 0.1,
          right: badge ? -size * 0.08 : null,
          left: badge ? null : size * (hat == DayHat.bunnyEars ? 0.15 : 0.22),
          child: ExcludeSemantics(
            child: IgnorePointer(
              child:
                  still
                      ? painted
                      : TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.elasticOut,
                        builder:
                            (context, t, child) => Transform.translate(
                              offset: Offset(0, -size * 0.35 * (1 - t)),
                              child: Opacity(
                                opacity: t.clamp(0.0, 1.0),
                                child: child,
                              ),
                            ),
                        child: painted,
                      ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HatPainter extends CustomPainter {
  const _HatPainter(this.hat, this.palette);

  final DayHat hat;
  final List<Color> palette;

  static const _white = Color(0xFFFFFDF8);
  static const _edge = Color(0x22000000);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    switch (hat) {
      case DayHat.santa:
        canvas.save();
        canvas.translate(w * 0.5, h * 0.62);
        canvas.rotate(0.28);
        // The red cone, its tip flopping to the right.
        final cone =
            Path()
              ..moveTo(-w * 0.42, h * 0.18)
              ..quadraticBezierTo(-w * 0.2, -h * 0.55, w * 0.18, -h * 0.5)
              ..quadraticBezierTo(w * 0.42, -h * 0.42, w * 0.46, -h * 0.12)
              ..quadraticBezierTo(w * 0.3, -h * 0.25, w * 0.2, -h * 0.2)
              ..quadraticBezierTo(w * 0.38, -h * 0.05, w * 0.42, h * 0.18)
              ..close();
        canvas.drawPath(cone, Paint()..color = const Color(0xFFD93A3A));
        canvas.drawPath(
          cone,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = _edge,
        );
        // The white fur band and the pom-pom.
        final band = RRect.fromRectAndRadius(
          Rect.fromLTRB(-w * 0.48, h * 0.08, w * 0.48, h * 0.34),
          Radius.circular(h * 0.13),
        );
        canvas.drawRRect(band, Paint()..color = _white);
        canvas.drawRRect(
          band,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = _edge,
        );
        canvas.drawCircle(
          Offset(w * 0.47, -h * 0.1),
          h * 0.13,
          Paint()..color = _white,
        );
        canvas.restore();
      case DayHat.party:
        canvas.save();
        canvas.translate(w * 0.5, h * 0.95);
        canvas.rotate(-0.22);
        final cone =
            Path()
              ..moveTo(-w * 0.3, 0)
              ..lineTo(w * 0.3, 0)
              ..lineTo(0, -h * 0.82)
              ..close();
        canvas.drawPath(cone, Paint()..color = palette.first);
        canvas.save();
        canvas.clipPath(cone);
        final stripe = Paint()..color = palette[1 % palette.length];
        for (var k = 0; k < 4; k++) {
          final y = -h * (0.12 + k * 0.2);
          canvas.drawPath(
            Path()
              ..moveTo(-w * 0.4, y)
              ..lineTo(w * 0.4, y - h * 0.12)
              ..lineTo(w * 0.4, y - h * 0.05)
              ..lineTo(-w * 0.4, y + h * 0.07)
              ..close(),
            stripe,
          );
        }
        canvas.restore();
        canvas.drawPath(
          cone,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = _edge,
        );
        canvas.drawCircle(
          Offset(0, -h * 0.84),
          h * 0.1,
          Paint()..color = palette[2 % palette.length],
        );
        canvas.restore();
      case DayHat.bunnyEars:
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(w * (0.5 + side * 0.18), h);
          canvas.rotate(side * 0.2);
          final ear = Rect.fromCenter(
            center: Offset(0, -h * 0.5),
            width: w * 0.24,
            height: h * 0.95,
          );
          canvas.drawOval(ear, Paint()..color = _white);
          canvas.drawOval(
            ear,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8
              ..color = _edge,
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(0, -h * 0.48),
              width: w * 0.11,
              height: h * 0.64,
            ),
            Paint()..color = const Color(0xFFF6B6C8),
          );
          canvas.restore();
        }
      case DayHat.crescent:
        _badge(canvas, size, const Color(0xFF2E6B5E));
        final r = w * 0.27;
        final c = Offset(w * 0.46, h * 0.5);
        final moon = Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: c, radius: r)),
          Path()..addOval(
            Rect.fromCircle(
              center: c + Offset(r * 0.5, -r * 0.2),
              radius: r * 0.82,
            ),
          ),
        );
        canvas.drawPath(moon, Paint()..color = const Color(0xFFF2CD6B));
        _star(canvas, c + Offset(r * 0.75, -r * 0.35), r * 0.38);
      case DayHat.heart:
        _badge(canvas, size, const Color(0xFFFFFFFF));
        final s = w * 0.56;
        final half = s / 2;
        canvas.save();
        canvas.translate(w / 2, h / 2 - s * 0.48);
        canvas.drawPath(
          Path()
            ..moveTo(0, s * 0.3)
            ..cubicTo(-half * 0.1, s * 0.05, -half, -s * 0.05, -half, s * 0.3)
            ..cubicTo(-half, s * 0.62, -half * 0.3, s * 0.78, 0, s * 0.98)
            ..cubicTo(half * 0.3, s * 0.78, half, s * 0.62, half, s * 0.3)
            ..cubicTo(half, -s * 0.05, half * 0.1, s * 0.05, 0, s * 0.3)
            ..close(),
          Paint()..color = palette.first,
        );
        canvas.restore();
    }
  }

  void _badge(Canvas canvas, Size size, Color fill) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = fill);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFFFFFFF),
    );
  }

  void _star(Canvas canvas, Offset c, double r) {
    final path = Path();
    for (var k = 0; k < 10; k++) {
      final rr = k.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + k * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * rr;
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFF2CD6B));
  }

  @override
  bool shouldRepaint(_HatPainter old) => old.hat != hat;
}
