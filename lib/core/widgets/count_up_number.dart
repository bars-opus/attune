import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:flutter/material.dart';

/// A number that counts up through every value on its way — 0, 1, 2, 3 …
/// 24 — each step rolling in like [AnimatedRollingCounter]'s digits
/// (owner 2026-12-09). [AnimatedRollingCounter.fromZero] rolls each digit
/// straight to its value once; this one ticks through the numbers.
///
/// The count eases out, so it runs fast first and settles slowly on the
/// number; a big number takes the same [duration] as a small one. When
/// [count] changes later it counts on from the number shown, not from 0.
/// With Reduce Motion the number shows at once. Screen readers hear only
/// the final number, never the steps.
class CountUpNumber extends StatefulWidget {
  const CountUpNumber({
    super.key,
    required this.count,
    this.style,
    this.format,
    this.duration = const Duration(milliseconds: 1400),
    this.curve = Curves.easeOutCubic,
    this.textAlign = TextAlign.start,
  });

  final int count;
  final TextStyle? style;

  /// How the number reads ("1,626"); only its digits roll.
  final String Function(int count)? format;

  /// The whole count, from the first number to the last.
  final Duration duration;
  final Curve curve;
  final TextAlign textAlign;

  @override
  State<CountUpNumber> createState() => _CountUpNumberState();
}

class _CountUpNumberState extends State<CountUpNumber>
    with SingleTickerProviderStateMixin {
  /// Each step's roll: short, so a step lands before the next one starts.
  static const _step = Duration(milliseconds: 140);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late CurvedAnimation _eased = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );
  int _from = 0;

  int get _shown => (_from + (widget.count - _from) * _eased.value).round();

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) _controller.value = 1;
  }

  @override
  void didUpdateWidget(CountUpNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.curve != widget.curve) {
      _eased.dispose();
      _eased = CurvedAnimation(parent: _controller, curve: widget.curve);
    }
    if (oldWidget.count != widget.count) {
      _from = (_from + (oldWidget.count - _from) * _eased.value).round();
      _controller.duration = widget.duration;
      if (reduceMotionOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _controller.dispose();
    super.dispose();
  }

  String _read(int n) => widget.format?.call(n) ?? '$n';

  @override
  Widget build(BuildContext context) => Semantics(
    label: _read(widget.count),
    excludeSemantics: true,
    child: AnimatedBuilder(
      animation: _controller,
      builder:
          (context, _) => AnimatedRollingCounter(
            count: _shown,
            style: widget.style,
            format: widget.format,
            settleAsText: true,
            duration: _step,
            curve: Curves.easeOut,
            textAlign: widget.textAlign,
          ),
    ),
  );
}
