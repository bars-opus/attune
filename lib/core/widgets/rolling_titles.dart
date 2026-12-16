// The title that rolls over to the next as a flow's pages move (owner
// 2026-12-08, the stepped sheet's; shared 2026-12-16 with the feature
// intros).
import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';

/// [titles], one a page, at [position] (a page controller's page: 0, 1,
/// 2…, and everything in between while a page moves). The one leaving
/// rises out and fades as the next rises in behind it, 18 a step, in the
/// same frame as the page. Reduce motion: no movement, the nearer title
/// only.
class RollingTitles extends StatelessWidget {
  const RollingTitles({
    super.key,
    required this.titles,
    required this.position,
    this.style,
    this.textAlign = TextAlign.center,
    this.alignment = Alignment.center,
    this.height = 44,
  });

  final List<String> titles;
  final double position;

  /// Null: titleMedium, semibold.
  final TextStyle? style;
  final TextAlign textAlign;
  final AlignmentGeometry alignment;
  final double height;

  /// How far one title moves for a whole step.
  static const double rise = 18;

  @override
  Widget build(BuildContext context) {
    if (titles.isEmpty) return SizedBox(height: height);
    final last = titles.length - 1;
    final p = position.clamp(0.0, last.toDouble());
    final i = p.floor().clamp(0, last);
    final j = math.min(i + 1, last);
    final reduce = reduceMotionOf(context);
    final style =
        this.style ??
        Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);
    Widget one(String title, double d) {
      final a = d.abs().clamp(0.0, 1.0);
      if (a >= 1) return const SizedBox.shrink();
      return Opacity(
        opacity: reduce ? (a < 0.5 ? 1 : 0) : 1 - a,
        child: Transform.translate(
          offset: Offset(0, reduce ? 0 : d * rise),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: style,
          ),
        ),
      );
    }

    return ClipRect(
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: alignment,
          children: [
            for (final k in {i, j}) one(titles[k], k - p),
          ],
        ),
      ),
    );
  }
}
