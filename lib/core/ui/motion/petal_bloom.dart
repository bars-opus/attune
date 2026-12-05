import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';

/// A soft burst of green petals, once: they drift out, turn a little and
/// fade (owner 2026-11-28: calmer than confetti). Nothing with reduce
/// motion. Shared since 2026-12-02 (You're in, Together since). [origin]:
/// where it starts, as a share of the width and height.
class PetalBloom extends StatefulWidget {
  const PetalBloom({
    super.key,
    this.origin = const Offset(0.5, 0.22),
    this.onDone,
  });

  final Offset origin;

  /// Called once the petals have faded (or at once with reduce motion).
  final VoidCallback? onDone;

  @override
  State<PetalBloom> createState() => _PetalBloomState();
}

class _PetalBloomState extends State<PetalBloom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bloom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final List<_Petal> _petals;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // Fixed seed: the same bloom every time (and in tests).
    final random = math.Random(7);
    _petals = List.generate(26, (i) {
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.6;
      return _Petal(
        angle: angle,
        distance: 90 + random.nextDouble() * 170,
        size: 7 + random.nextDouble() * 9,
        spin: (random.nextDouble() - 0.5) * 4,
        shade: random.nextInt(3),
        delay: random.nextDouble() * 0.25,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onDone?.call(),
      );
    } else {
      _bloom.forward().whenComplete(() => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    _bloom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shades = [
      scheme.primary,
      Color.lerp(scheme.primary, Colors.white, 0.35)!,
      Color.lerp(scheme.primary, Colors.white, 0.6)!,
    ];
    return AnimatedBuilder(
      animation: _bloom,
      builder:
          (context, _) =>
              _bloom.value == 0 || _bloom.isCompleted
                  ? const SizedBox.shrink()
                  : CustomPaint(
                    painter: _BloomPainter(
                      t: _bloom.value,
                      origin: widget.origin,
                      petals: _petals,
                      shades: shades,
                    ),
                  ),
    );
  }
}

class _Petal {
  const _Petal({
    required this.angle,
    required this.distance,
    required this.size,
    required this.spin,
    required this.shade,
    required this.delay,
  });

  final double angle;
  final double distance;
  final double size;
  final double spin;
  final int shade;
  final double delay;
}

class _BloomPainter extends CustomPainter {
  _BloomPainter({
    required this.t,
    required this.origin,
    required this.petals,
    required this.shades,
  });

  final double t;
  final Offset origin;
  final List<_Petal> petals;
  final List<Color> shades;

  @override
  void paint(Canvas canvas, Size size) {
    final from = Offset(size.width * origin.dx, size.height * origin.dy);
    for (final petal in petals) {
      final local = ((t - petal.delay) / (1 - petal.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final travel = Curves.easeOutCubic.transform(local);
      // A little fall after the burst.
      final fall = 40 * local * local;
      final at =
          from +
          Offset(math.cos(petal.angle), math.sin(petal.angle)) *
              (petal.distance * travel) +
          Offset(0, fall);
      final fade = local < 0.6 ? 1.0 : 1 - (local - 0.6) / 0.4;
      final paint =
          Paint()..color = shades[petal.shade].withValues(alpha: 0.85 * fade);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(petal.angle + petal.spin * local)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: petal.size,
            height: petal.size * 0.55,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_BloomPainter old) => old.t != t;
}

/// [PetalBloom] once over everything, then gone (owner 2026-12-02): for a
/// moment worth marking. Nothing with reduce motion; taps pass through.
/// The caller decides whether celebrating is welcome (Quiet for a while).
///
/// [onDone] runs once the petals have faded and gone (the To-dos tick waits
/// for it before the row leaves). Returns whether petals were shown: false
/// with reduce motion or no overlay, and then [onDone] never runs.
bool showPetalBloom(
  BuildContext context, {
  Offset origin = const Offset(0.5, 0.35),
  VoidCallback? onDone,
}) {
  if (reduceMotionOf(context)) return false;
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return false;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder:
        (_) => IgnorePointer(
          child: ExcludeSemantics(
            child: PetalBloom(
              key: const ValueKey('petal-bloom'),
              origin: origin,
              onDone: () {
                if (entry.mounted) entry.remove();
                onDone?.call();
              },
            ),
          ),
        ),
  );
  overlay.insert(entry);
  return true;
}
