import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One card: an icon, a title and a line under it.
typedef FlowCardItem = ({IconData icon, String title, String line});

/// The corners of these cards and of the notifications screen's banner.
const double kFlowCardRadius = 22;

/// Cards arriving one by one as notifications do (owner 2026-11-28):
/// the first alone, then each next one drops in from the top and pushes
/// the ones before it down. With reduce motion, or a screen reader on, they
/// are all there at once.
class FlowArrivingCards extends StatefulWidget {
  const FlowArrivingCards({super.key, required this.kinds});

  final List<FlowCardItem> kinds;

  @override
  State<FlowArrivingCards> createState() => _FlowArrivingCardsState();
}

class _FlowArrivingCardsState extends State<FlowArrivingCards>
    with SingleTickerProviderStateMixin {
  /// Each card's arrival within the whole, 0 to 1: the first soon after
  /// the screen settles, the others after a pause each.
  static const _windows = [(0.12, 0.30), (0.45, 0.63), (0.78, 0.96)];

  late final AnimationController _arrivals = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context) || MediaQuery.accessibleNavigationOf(context)) {
      _arrivals.value = 1;
    } else {
      _arrivals.forward();
    }
  }

  @override
  void dispose() {
    _arrivals.dispose();
    super.dispose();
  }

  double _arrived(int i, double t) {
    final (start, end) = _windows[i.clamp(0, _windows.length - 1)];
    return ((t - start) / (end - start)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final kinds = widget.kinds;
    return AnimatedBuilder(
      animation: _arrivals,
      builder: (context, _) {
        final t = _arrivals.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Newest on top: the last kind arrives last, above the others.
            for (var i = kinds.length - 1; i >= 0; i--)
              _Arriving(
                progress: _arrived(i, t),
                child: Padding(
                  padding: EdgeInsets.only(bottom: i > 0 ? Spacing.sm.h : 0),
                  child: _KindCard(kind: kinds[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A card making room for itself from the top and dropping into it.
class _Arriving extends StatelessWidget {
  const _Arriving({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final room = Curves.easeInOutCubic.transform(progress);
    final drop = Curves.easeOutBack.transform(progress);
    return ClipRect(
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: room,
        child: Opacity(
          opacity: Curves.easeOut.transform(progress),
          // Kept for screen readers even before it shows.
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, -28 * (1 - drop)),
            child: Transform.scale(scale: 0.96 + 0.04 * drop, child: child),
          ),
        ),
      ),
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({required this.kind});

  final FlowCardItem kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      // The date of birth field's card: same lift, corners and colour
      // (owner 2026-11-28).
      child: CardInkWell(
        margin: EdgeInsets.zero,
        elevation: 0.5,
        // The banner's corners (owner 2026-11-28).
        borderRadius: BorderRadius.circular(kFlowCardRadius),
        borderColor: Colors.transparent,
        color: scheme.surface,
        enableFeedback: false,
        padding: EdgeInsets.symmetric(
          horizontal: Spacing.md.w,
          vertical: Spacing.smMd.h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(kind.icon, size: 20, color: scheme.primary),
              ),
            ),
            SizedBox(width: Spacing.smMd.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    kind.line,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
