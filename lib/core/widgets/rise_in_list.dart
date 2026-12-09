// Items that rise in one after another, as the survey's answers do
// (QuestionFlowPage, owner 2026-12-08): each fades in and slides up a
// quarter of its height, from 250 ms, 55 ms apart (the ninth on together),
// 400 ms each. Rebuild with a new key to play it again. Reduce motion or a
// screen reader: all there at once.
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';

class RiseInList extends StatefulWidget {
  const RiseInList({super.key, required this.children, this.gap = 0});

  final List<Widget> children;

  /// Space under each item.
  final double gap;

  static const duration = Duration(milliseconds: 1100);

  @override
  State<RiseInList> createState() => _RiseInListState();
}

class _RiseInListState extends State<RiseInList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: RiseInList.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context) || MediaQuery.accessibleNavigationOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Animation<double> _rise(int i) {
    final start = (250 + (i < 8 ? i : 8) * 55) / 1100;
    return CurvedAnimation(
      parent: _enter,
      curve: Interval(
        start,
        (start + 400 / 1100).clamp(0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in widget.children.indexed)
        FadeTransition(
          opacity: _rise(i),
          alwaysIncludeSemantics: true,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(_rise(i)),
            child: Padding(
              padding: EdgeInsets.only(bottom: widget.gap),
              child: child,
            ),
          ),
        ),
    ],
  );
}
