// The one surface every floating control is built from: the tab bar, the
// menus, the floating buttons. Plain and only a little see-through (owner
// 2026-12-01: the liquid-glass look, its bend, rim and gradients, is gone;
// its motion stays): the surface colour, what is behind it softly blurred,
// a hairline edge and a soft shadow.
//
// With the system's high-contrast setting nothing shows through it.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

/// How solid a glass surface is; the blur behind keeps its words readable.
enum GlassVariant {
  /// Floating buttons over content.
  clear(0.62, 24),

  /// The default: bars, capsules.
  regular(0.70, 24),

  /// Menus: rows of text to read.
  thick(0.45, 6),

  /// A menu with a second line on every row (the calendar's +, owner
  /// 2026-12-08): a little more solid and more softly blurred, so the
  /// small lines read over a busy screen.
  dense(0.58, 10);

  const GlassVariant(this.opacity, this.blur);

  final double opacity;

  /// How softly what is behind shows: a heavy blur turns words to plain
  /// colour, a light one leaves their shapes.
  final double blur;
}

/// A glass surface in the shape of [borderRadius] (a capsule by default).
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.variant = GlassVariant.regular,
    this.borderRadius,
    this.tint,
    this.shadow = true,
    this.padding,
  });

  final Widget child;
  final GlassVariant variant;

  /// The shape; null is a capsule (half the shorter side).
  final BorderRadius? borderRadius;

  /// Mixed over the surface colour (for a coloured or selected glass).
  final Color? tint;
  final bool shadow;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A null radius is a capsule: RRect clamps a very large radius.
    final radius = borderRadius ?? const BorderRadius.all(Radius.circular(999));
    final content =
        padding == null ? child : Padding(padding: padding!, child: child);

    if (MediaQuery.highContrastOf(context)) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: tint ?? scheme.surfaceContainerHighest,
          borderRadius: radius,
          border: Border.all(color: scheme.outline, width: 1),
        ),
        child: content,
      );
    }

    final surface = scheme.surface.withValues(alpha: variant.opacity);
    final glass = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: variant.blur, sigmaY: variant.blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint == null ? surface : Color.alphaBlend(tint!, surface),
            borderRadius: radius,
          ),
          // Over the content, so the edge never changes its size.
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: 0.06),
                width: 0.5,
              ),
            ),
            child: content,
          ),
        ),
      ),
    );

    if (!shadow) return glass;
    return CustomPaint(
      foregroundPainter: _OutsideShadowPainter(
        radius: radius,
        shadows: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            spreadRadius: -2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: glass,
    );
  }
}

/// Box shadows drawn only outside the glass's shape, so nothing dark
/// shows through it.
class _OutsideShadowPainter extends CustomPainter {
  _OutsideShadowPainter({required this.radius, required this.shadows});

  final BorderRadius radius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect);
    var reach = 0.0;
    for (final s in shadows) {
      reach = [reach, s.blurRadius * 2 + s.spreadRadius.abs() + s.offset.distance].reduce((a, b) => a > b ? a : b);
    }
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(reach)),
      Path()..addRRect(shape),
    );
    canvas.save();
    canvas.clipPath(outside);
    for (final s in shadows) {
      canvas.drawRRect(shape.shift(s.offset).inflate(s.spreadRadius), s.toPaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OutsideShadowPainter old) =>
      old.radius != radius || !listEquals(old.shadows, shadows);
}
