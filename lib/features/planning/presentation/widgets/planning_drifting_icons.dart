import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A few large, faint copies of an icon, scattered and slowly drifting
/// ([t] 0..1 is one loop): an Events plan's cover, a date's banner.
class PlanningDriftingIcons extends CustomPainter {
  PlanningDriftingIcons({
    required this.icon,
    required this.color,
    required this.t,
  });

  final IconData icon;
  final Color color;
  final double t;

  // Where each sits (share of width, height), its size and its turn.
  static const _spots = [
    (0.10, 0.30, 64.0, -0.35),
    (0.86, 0.22, 84.0, 0.30),
    (0.20, 0.82, 72.0, 0.20),
    (0.92, 0.78, 56.0, -0.25),
    (0.55, 0.10, 44.0, 0.15),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, (x, y, s, turn)) in _spots.indexed) {
      final phase = t * 2 * math.pi + i;
      final dx = 6 * math.sin(phase);
      final dy = 8 * math.cos(phase * 0.8);
      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: s,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas
        ..save()
        ..translate(x * size.width + dx, y * size.height + dy)
        ..rotate(turn + 0.05 * math.sin(phase))
        ..translate(-tp.width / 2, -tp.height / 2);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PlanningDriftingIcons old) =>
      old.t != t || old.icon != icon || old.color != color;
}
