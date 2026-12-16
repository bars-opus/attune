import 'package:flutter/material.dart';

/// Grows [child] while its page is pulled down past the top (the elastic
/// pull), by the pull itself: it grows from its foot by exactly the room
/// the pull opens above it, so its top stays put and never reaches the app
/// bar. On letting go it settles back with the page (owner 2026-12-08:
/// the Together hearts, a date plan's circle).
///
/// The page's list needs an elastic top on every phone:
/// `BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())`.
class PullToGrow extends StatelessWidget {
  const PullToGrow({
    super.key,
    required this.scroll,
    required this.child,
    this.alignment = Alignment.bottomCenter,
  });

  /// The point it grows from. Its foot by default; [Alignment.center] for
  /// a child centred in a box that itself grows with the pull (the games'
  /// artwork), whose top then stays put the same way.
  final Alignment alignment;

  /// The page's scroll; nothing grows while it has no list.
  final ScrollController? scroll;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scroll = this.scroll;
    if (scroll == null) return child;
    return AnimatedBuilder(
      animation: scroll,
      child: child,
      builder: (context, child) {
        final pull =
            scroll.hasClients && scroll.offset < 0 ? -scroll.offset : 0.0;
        // Its own height, from the last layout (a pull comes after one).
        final box = context.findRenderObject();
        final height = box is RenderBox && box.hasSize ? box.size.height : 0.0;
        return Transform.scale(
          scale: pull > 0 && height > 0 ? 1 + pull / height : 1,
          alignment: alignment,
          child: child,
        );
      },
    );
  }
}
