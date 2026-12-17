import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';

/// An icon that flies between two screens showing the same thing (owner
/// 2026-12-16: a quiz intro's big icon into the quiz header's small one).
/// In flight the glyph scales to the moving box, so it shrinks or grows
/// smoothly rather than jumping size at the end. Reduce motion: no flight,
/// the icon simply arrives with its page.
class IconHero extends StatelessWidget {
  const IconHero({
    super.key,
    required this.tag,
    required this.icon,
    required this.color,
    required this.child,
  });

  final Object tag;
  final IconData icon;
  final Color color;

  /// The icon as it rests on this screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotionOf(context)) return child;
    return Hero(
      tag: tag,
      flightShuttleBuilder:
          (_, __, ___, ____, _____) =>
              FittedBox(child: Icon(icon, color: color)),
      child: child,
    );
  }
}
