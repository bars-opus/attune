// The manual's drawer: a heading that opens a section below it, the rows
// cascading in. Used by the guide list's sections and by each FAQ.
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A section that opens like a drawer (owner 2026-11-26; shared with the
/// FAQs 2026-11-28): the height
/// unrolls from the heading, and the guides cascade in after it, each one
/// a beat behind the one above, dropping a few points into place as it
/// fades up. Closing runs it back, faster: the rows lift away first, then
/// the drawer folds shut. The heading's chevron turns with a small spring
/// and its count fills in. With reduce motion it simply opens and closes.
class DrawerSection extends StatefulWidget {
  const DrawerSection({
    super.key,
    required this.open,
    required this.header,
    required this.rows,
  });

  final bool open;

  /// The heading, given how open the section is (0 closed .. 1 open).
  final Widget Function(Animation<double> progress) header;
  final List<Widget> rows;

  @override
  State<DrawerSection> createState() => _DrawerSectionState();
}

class _DrawerSectionState extends State<DrawerSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    reverseDuration: const Duration(milliseconds: 320),
    value: widget.open ? 1 : 0,
  );

  @override
  void didUpdateWidget(DrawerSection old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = widget.open ? 1 : 0;
    } else if (widget.open) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    // Opening: the drawer unrolls over the first 70%; closing (reverse) it
    // folds over the last 70% of the way back, after the rows have lifted.
    final height = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
      reverseCurve: const Interval(0, 0.75, curve: Curves.easeInCubic),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.header(_c),
        // Fully closed: no rows at all, so a screen reader never reads the
        // guides of a closed section.
        AnimatedBuilder(
          animation: _c,
          builder:
              (context, child) =>
                  _c.isDismissed ? const SizedBox.shrink() : child!,
          child: ClipRect(
            child: SizeTransition(
              sizeFactor: height,
              axisAlignment: -1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rows.length; i++)
                    _cascade(i, rows.length, rows[i]),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Row [i] of [n]: in a beat after the one above (the whole cascade fits
  /// in the animation however many rows), dropping 10 points as it fades.
  Widget _cascade(int i, int n, Widget row) {
    final step = n <= 1 ? 0.0 : math.min(0.07, 0.45 / (n - 1));
    final start = 0.12 + step * i;
    final anim = CurvedAnimation(
      parent: _c,
      curve: Interval(
        start,
        math.min(1, start + 0.5),
        curve: Curves.easeOutCubic,
      ),
      reverseCurve: const Interval(0.35, 1, curve: Curves.easeIn),
    );
    return AnimatedBuilder(
      animation: anim,
      child: row,
      builder:
          (context, child) => Opacity(
            opacity: anim.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -10 * (1 - anim.value)),
              child: child,
            ),
          ),
    );
  }
}

/// A "v" chevron turned by [angle] about the centre of its box.
class DrawerChevronPainter extends CustomPainter {
  DrawerChevronPainter({required this.angle, required this.color});

  final double angle;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final w = size.width * 0.25, h = size.height * 0.125;
    final cosA = math.cos(angle), sinA = math.sin(angle);
    Offset at(double x, double y) =>
        c + Offset(x * cosA - y * sinA, x * sinA + y * cosA);
    final path =
        Path()
          ..moveTo(at(-w, -h).dx, at(-w, -h).dy)
          ..lineTo(at(0, h).dx, at(0, h).dy)
          ..lineTo(at(w, -h).dx, at(w, -h).dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(DrawerChevronPainter old) =>
      old.angle != angle || old.color != color;
}
