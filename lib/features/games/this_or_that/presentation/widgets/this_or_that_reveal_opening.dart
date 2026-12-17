import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_artwork.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The moment before the reveal, once both have locked in (owner
/// 2026-12-14): the game's two cards come in, two padlocks pop up and
/// spring open, and "You're both locked in" and "Here comes the reveal"
/// show under them. It moves on to the first answer by itself
/// ([onDone]); a tap anywhere moves on at once.
///
/// The reel shows it only when celebrating and never under reduced motion.
class ThisOrThatRevealOpening extends ConsumerStatefulWidget {
  const ThisOrThatRevealOpening({super.key, required this.onDone});

  final VoidCallback onDone;

  /// How long it plays before moving on.
  static const Duration length = Duration(milliseconds: 2300);

  @override
  ConsumerState<ThisOrThatRevealOpening> createState() =>
      _ThisOrThatRevealOpeningState();
}

class _ThisOrThatRevealOpeningState
    extends ConsumerState<ThisOrThatRevealOpening>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: ThisOrThatRevealOpening.length,
  );

  /// The share of the clock at which the padlocks spring open.
  static const double _unlockAt = 0.25;

  late final Animation<double> _cards = _part(0, 0.24, GameMotion.settleCurve);
  late final Animation<double> _lockA = _part(
    0.04,
    0.2,
    GameMotion.settleCurve,
  );
  late final Animation<double> _lockB = _part(
    0.1,
    0.26,
    GameMotion.settleCurve,
  );
  late final Animation<double> _spring = _part(
    _unlockAt,
    _unlockAt + 0.12,
    Curves.easeOut,
  );
  late final Animation<double> _title = _part(0.12, 0.3, GameMotion.enterCurve);
  late final Animation<double> _line = _part(0.3, 0.46, GameMotion.enterCurve);

  bool _open = false;
  bool _done = false;

  Animation<double> _part(double from, double to, Curve curve) =>
      CurvedAnimation(parent: _clock, curve: Interval(from, to, curve: curve));

  @override
  void initState() {
    super.initState();
    _clock
      ..addListener(_watchUnlock)
      ..forward().whenComplete(_finish);
  }

  void _watchUnlock() {
    if (_open || _clock.value < _unlockAt) return;
    _clock.removeListener(_watchUnlock);
    setState(() => _open = true);
    ref.read(gameFeedbackProvider).fire(GameEvent.reveal);
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;

    Widget rise(Animation<double> part, Widget child) => AnimatedBuilder(
      animation: part,
      builder:
          (context, child) => Opacity(
            opacity: part.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 14 * (1 - part.value)),
              child: child,
            ),
          ),
      child: child,
    );

    Widget lock(Animation<double> pop) => AnimatedBuilder(
      animation: Listenable.merge([pop, _spring]),
      builder: (context, _) {
        // Pops up, then gives a little jump as it springs open.
        final jump = _open ? 1 + 0.16 * (1 - (2 * _spring.value - 1).abs()) : 1;
        return Transform.scale(
          scale: pop.value.clamp(0.0, 1.2) * jump,
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: GameTheme.tile,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _open ? Icons.lock_open_rounded : Icons.lock_rounded,
              size: 26,
              color: GameTheme.tileInk,
            ),
          ),
        );
      },
    );

    return ThisOrThatGameScaffold(
      child: GestureDetector(
        key: const ValueKey('tot-reveal-opening'),
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: Semantics(
          onTapHint: l.games_thisOrThat_showReveal,
          child: ThisOrThatCentredBody(
            builder:
                (context, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _cards,
                      builder:
                          (context, child) => Transform.scale(
                            scale: 0.6 + 0.4 * _cards.value,
                            child: Opacity(
                              opacity: _cards.value.clamp(0.0, 1.0),
                              child: child,
                            ),
                          ),
                      child: ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: 140,
                          child: thisOrThatArtwork(
                            context,
                            thisOrThatTheme,
                            animate: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ExcludeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          lock(_lockA),
                          const SizedBox(width: 18),
                          lock(_lockB),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    rise(
                      _title,
                      Text(
                        l.games_thisOrThat_bothLockedIn,
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    rise(
                      _line,
                      Text(
                        l.games_thisOrThat_hereComesReveal,
                        textAlign: TextAlign.center,
                        style: text.titleMedium?.copyWith(
                          color: GameTheme.onGround,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
