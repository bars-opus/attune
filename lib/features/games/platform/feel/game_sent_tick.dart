import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A tick that says something went through (owner 2026-12-13, first in
/// Truth or Dare; shared 2026-12-14 for This or That's lock-in): a badge
/// in the game's colour pops up, its tick draws itself, a few rays burst
/// from it, and [label] shows under it; then all of it fades.
///
/// On the app's top overlay, because the screen under it often changes as
/// soon as the game is read again. Never under Reduce Motion: the screen
/// moving on says it then. Does not take taps.
void showGameSentTick(
  BuildContext context, {
  required Rect over,
  required Color accent,
  required String label,
  Color rim = const Color(0xFFFBF8F3),
  Key key = const Key('game-sent-tick'),
}) {
  if (MediaQuery.disableAnimationsOf(context)) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  insertGameSentTick(
    overlay,
    over: over,
    accent: accent,
    label: label,
    rim: rim,
    key: key,
  );
}

/// [showGameSentTick] on an overlay taken earlier, for a screen that may be
/// gone by the time the tick is due. The caller checks Reduce Motion.
void insertGameSentTick(
  OverlayState overlay, {
  required Rect over,
  required Color accent,
  required String label,
  Color rim = const Color(0xFFFBF8F3),
  Key key = const Key('game-sent-tick'),
}) {
  if (!overlay.mounted) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder:
        (context) => _Sent(
          tickKey: key,
          over: over,
          accent: accent,
          rim: rim,
          label: label,
          onDone: () {
            entry.remove();
            entry.dispose();
          },
        ),
  );
  overlay.insert(entry);
}

/// How long the tick is on screen, start to gone: a screen that waits for
/// it before moving on waits this long.
const Duration gameSentTickLength = Duration(milliseconds: 1150);

/// Where the widget under [key] lies on the app's top overlay; null when it
/// is not laid out. Taken before it changes, for a tick that comes later.
Rect? gameOverlayRectOf(BuildContext context, GlobalKey key) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final box = key.currentContext?.findRenderObject();
  final stage = overlay?.context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || stage is! RenderBox) return null;
  return box.localToGlobal(Offset.zero, ancestor: stage) & box.size;
}

class _Sent extends StatefulWidget {
  const _Sent({
    required this.tickKey,
    required this.over,
    required this.accent,
    required this.rim,
    required this.label,
    required this.onDone,
  });

  final Key tickKey;

  /// On the overlay: the tick sits on its middle.
  final Rect over;
  final Color accent;
  final Color rim;
  final String label;
  final VoidCallback onDone;

  @override
  State<_Sent> createState() => _SentState();
}

class _SentState extends State<_Sent> with SingleTickerProviderStateMixin {
  static const Duration _length = gameSentTickLength;

  late final AnimationController _clock = AnimationController(
      vsync: this,
      duration: _length,
    )
    ..forward().whenComplete(() {
      if (mounted) widget.onDone();
    });

  // Its parts, on the one clock.
  late final Animation<double> _pop = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0, 0.3, curve: Curves.easeOutBack),
  );
  late final Animation<double> _tick = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0.18, 0.48, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _burst = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0.22, 0.75),
  );
  late final Animation<double> _word = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0.3, 0.5, curve: Curves.easeOut),
  );
  late final Animation<double> _away = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0.78, 1, curve: Curves.easeIn),
  );

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const badge = 76.0;
    const burst = badge * 2.1;
    const labelGap = 12.0;
    final accent = widget.accent;
    final label = widget.label;
    final centre = widget.over.center;
    // The word goes under the badge, or over it when a button at the foot
    // of the screen leaves no room below (owner 2026-12-14: the tick sits
    // where the button is).
    final screen = MediaQuery.sizeOf(context);
    final foot = MediaQuery.paddingOf(context).bottom;
    final wordBelow =
        centre.dy + badge / 2 + labelGap + 40 <= screen.height - foot;

    return Positioned(
      left: centre.dx - burst / 2,
      top: centre.dy - burst / 2,
      width: burst,
      // Room under the burst for the word.
      height: burst + 48,
      child: IgnorePointer(
        child: Semantics(
          key: widget.tickKey,
          liveRegion: true,
          label: label,
          child: ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _clock,
              builder:
                  (context, _) => Opacity(
                    opacity: 1 - _away.value,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          bottom: 48,
                          child: CustomPaint(
                            painter: GameBurstPainter(
                              progress: _burst.value,
                              color: accent,
                              rays: 10,
                              strokeWidth: 3,
                            ),
                          ),
                        ),
                        Positioned(
                          key: const ValueKey('game-sent-badge'),
                          left: (burst - badge) / 2,
                          top: (burst - badge) / 2,
                          width: badge,
                          height: badge,
                          child: Transform.scale(
                            scale: _pop.value,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                                border: Border.all(color: widget.rim, width: 3),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x59000000),
                                    blurRadius: 14,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: CustomPaint(
                                painter: _TickPainter(
                                  progress: _tick.value,
                                  color: GameTheme.onGround,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: wordBelow ? (burst + badge) / 2 + labelGap : null,
                          bottom:
                              wordBelow
                                  ? null
                                  : burst + 48 - (burst - badge) / 2 + labelGap,
                          child: Center(
                            child: Opacity(
                              opacity: _word.value,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall?.copyWith(
                                      color: GameTheme.onGround,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A tick drawn [progress] of the way along: down the short stroke, then up
/// the long one.
class _TickPainter extends CustomPainter {
  const _TickPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final s = size.shortestSide;
    final a = Offset(s * 0.28, s * 0.52);
    final b = Offset(s * 0.44, s * 0.67);
    final c = Offset(s * 0.73, s * 0.36);
    final first = (b - a).distance;
    final second = (c - b).distance;
    final along = (first + second) * progress.clamp(0.0, 1.0);

    final path = Path()..moveTo(a.dx, a.dy);
    if (along <= first) {
      final p = Offset.lerp(a, b, along / first)!;
      path.lineTo(p.dx, p.dy);
    } else {
      path.lineTo(b.dx, b.dy);
      final p = Offset.lerp(b, c, math.min(1, (along - first) / second))!;
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.085
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.progress != progress || old.color != color;
}
