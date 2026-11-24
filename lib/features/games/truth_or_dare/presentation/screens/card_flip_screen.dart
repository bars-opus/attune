// lib/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart

import 'dart:async';
import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The turn player's card: face down until they tap it, then it turns and
/// says whether they got a truth or a dare.
///
/// The card turns first and the round is saved once it has landed. Saving
/// sends a live event, and the session router above this screen answers a
/// saved round by showing its prompt in this screen's place -- so a save
/// before the turn would swap the card out mid-turn. This screen never
/// navigates: after the save it reads the rounds again and the router does
/// the rest.
class CardFlipScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final int roundNumber;
  final int totalRounds;
  final String tone;
  final bool isPartnerA;
  final String partnerName;
  final String activePartnerId;

  const CardFlipScreen({
    super.key,
    required this.sessionId,
    required this.roundNumber,
    required this.totalRounds,
    required this.tone,
    required this.isPartnerA,
    required this.partnerName,
    required this.activePartnerId,
  });

  @override
  ConsumerState<CardFlipScreen> createState() => _CardFlipScreenState();
}

class _CardFlipScreenState extends ConsumerState<CardFlipScreen>
    with SingleTickerProviderStateMixin {
  /// The card at its largest. It shrinks, keeping its shape, where the
  /// body is smaller.
  static const Size _cardSize = Size(220, 300);

  /// 0 is face down, 1 face up. The card narrows to its edge over the
  /// first half and widens again, the other face showing, over the second.
  late final AnimationController _turn = AnimationController(vsync: this);

  /// What the tutorial points at.
  final GlobalKey _cardKey = GlobalKey();

  /// Raised by How to play, to show the tutorial again.
  int _coachReplay = 0;

  /// Set before the first await of a tap, so a second tap turns nothing.
  bool _busy = false;
  bool _failed = false;

  /// 'truth' or 'dare' once drawn; null while face down.
  String? _kind;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Two halves of a landing: narrowing, then widening.
    _turn.duration = GameMotion.of(context, GameMotion.settle) * 2;
    if (reduceMotionOf(context) && _turn.isAnimating) _turn.value = 1;
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Future<void> _turnCard() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    // Doing what the tutorial says counts as having seen it. Skip and Got
    // it are not the only ways out: a player who taps the card is on the
    // prompt half a second later, and would otherwise be shown the
    // tutorial again on every turn.
    unawaited(ref.read(gameCoachStoreProvider).markSeen('truth_or_dare'));

    // Decide: the kind, and a prompt of that kind. The prompt provider is
    // cached by tone, kind and session, so without the invalidate a second
    // truth in one game would be the first one again.
    final String kind;
    final Map<String, dynamic> prompt;
    try {
      kind = ref.read(truthOrDareRepositoryProvider).selectRandomType();
      final draw = (
        tone: widget.tone,
        questionType: kind,
        sessionId: widget.sessionId,
      );
      ref.invalidate(selectQuestionForRoundProvider(draw));
      prompt = await ref.read(selectQuestionForRoundProvider(draw).future);
    } catch (_) {
      _fail();
      return;
    }
    if (!mounted) return;

    // Turn.
    setState(() => _kind = kind);
    ref.read(gameFeedbackProvider).fire(GameEvent.flip);
    if (reduceMotionOf(context)) {
      _turn.value = 1;
    } else {
      try {
        await _turn.forward(from: 0).orCancel;
      } on TickerCanceled {
        // Stopped by leaving (unmounted: nothing more to do) or by reduce
        // motion switched on mid-turn, which put the card face up at
        // once: that turn has landed.
      }
    }
    if (!mounted) return;

    // Landed: the verdict, then the save.
    ref
        .read(gameFeedbackProvider)
        .fire(kind == 'dare' ? GameEvent.dare : GameEvent.truth);
    try {
      // One key object for both calls: it holds a Map, which is equal only
      // to itself, so each turn's key is new and the member never cached.
      // The invalidate guards against the key ever becoming stable -- a
      // cached failure would then answer every retry without asking.
      final round = (
        sessionId: widget.sessionId,
        roundNumber: widget.roundNumber,
        activePartnerId: widget.activePartnerId,
        questionData: prompt,
      );
      ref.invalidate(createTruthOrDareRoundProvider(round));
      await ref.read(createTruthOrDareRoundProvider(round).future);
    } catch (_) {
      // The insert may have reached the server and only its answer been
      // lost. If this round's row is there, the save did land: the router
      // re-reads the rounds and shows its prompt, rather than a retry
      // saving the same round a second time. Asked of the repository, not
      // by invalidating the router's rounds: offline that read fails too,
      // and the router would swap this card for its own error screen.
      if (!mounted) return;
      var landed = false;
      try {
        final rounds = await ref
            .read(truthOrDareRepositoryProvider)
            .getSessionRounds(widget.sessionId);
        landed = rounds.any((row) => row.roundNumber == widget.roundNumber);
      } catch (_) {
        // Unknown: treat it as not saved. A retry the server refuses as a
        // duplicate fails in place too.
      }
      if (!mounted) return;
      if (landed) {
        _rereadAfterSave();
        return;
      }
      _fail();
      return;
    }
    if (!mounted) return;
    _rereadAfterSave();
  }

  /// The round is saved: the router reads the rounds again and shows its
  /// prompt. Told first that the re-read is the player's own, so one that
  /// fails is its error with Try again, not this card left face up.
  void _rereadAfterSave() {
    markTruthOrDareWriteLanded(
      ProviderScope.containerOf(context, listen: false),
      widget.sessionId,
    );
    ref.invalidate(truthOrDareSessionRoundsProvider(widget.sessionId));
  }

  /// Back face down, with a line saying so; the next tap is a new turn.
  void _fail() {
    if (!mounted) return;
    _turn.stop();
    _turn.value = 0;
    setState(() {
      _busy = false;
      _failed = true;
      _kind = null;
    });
  }

  /// How to play, on this screen, is the tutorial again rather than the
  /// rules. The settings sheet calls this while it is still open, so it is
  /// closed first: a tutorial replayed under the sheet would not be seen.
  void _replayCoach() {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      Navigator.of(context).popUntil((other) => other == route);
    }
    setState(() => _coachReplay++);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final partner = GameStrings.partnerLabel(
      widget.partnerName,
      sentenceStart: true,
    );

    return TruthOrDareScaffold(
      roundNumber: widget.roundNumber,
      totalRounds: widget.totalRounds,
      tone: widget.tone,
      onHowToPlay: _replayCoach,
      // Around the body, not the screen: the bubble sits under the header.
      child: GameCoach(
        gameType: 'truth_or_dare',
        replay: _coachReplay,
        steps: [
          GameCoachStep(
            text: 'Tap the card. It gives you a truth or a dare.',
            target: _cardKey,
          ),
          // At the card again: a step that pointed at nothing would put its
          // bubble at the top, over the card on a small phone.
          GameCoachStep(
            text: 'Answer it, or do it. $partner sees how it went.',
            target: _cardKey,
          ),
        ],
        child: SizedBox.expand(
          child: Column(
            children: [
              // White: this sits on the game's red.
              Text(
                'Your turn',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  color: GameTheme.onGround,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              // The card and the line under it, together in the middle of
              // what is left; the card takes what the line does not need.
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final scale = math.min(
                            1.0,
                            math.min(
                              constraints.maxWidth / _cardSize.width,
                              constraints.maxHeight / _cardSize.height,
                            ),
                          );
                          return SizedBox(
                            key: _cardKey,
                            width: _cardSize.width * scale,
                            height: _cardSize.height * scale,
                            child: _buildCard(),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildStatus(textTheme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard() {
    return AnimatedBuilder(
      animation: _turn,
      builder: (context, _) {
        final value = _turn.value;
        final faceUp = _kind != null && value >= 0.5;
        // Never below zero: a negative scale would draw the face mirrored.
        final width =
            value < 0.5
                ? 1 - Curves.easeIn.transform(value * 2)
                : Curves.easeOut.transform(value * 2 - 1);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(width, 1, 1),
          child:
              faceUp
                  ? _CardFace(kind: _kind!)
                  : _CardBack(onTap: _busy ? null : _turnCard),
        );
      },
    );
  }

  Widget _buildStatus(TextTheme textTheme) {
    final style = textTheme.bodyLarge?.copyWith(
      color: GameTheme.onGround,
      fontWeight: FontWeight.w600,
      height: 1.35,
    );
    // The same room whatever it says, so the card does not move when the
    // line changes.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        child:
            _failed
                ? Semantics(
                  liveRegion: true,
                  child: Text(
                    'The card could not be turned. Try again.',
                    textAlign: TextAlign.center,
                    style: style,
                  ),
                )
                : _busy
                ? const SizedBox.shrink()
                : Text('Tap the card', textAlign: TextAlign.center, style: style),
      ),
    );
  }
}

/// The card face down: a white tile with a red frame and a question mark.
class _CardBack extends StatelessWidget {
  const _CardBack({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GameTile(
      onTap: onTap,
      radius: 22,
      depth: 8,
      // A card that cannot be tapped (while one is turning) does not offer
      // to be.
      semanticLabel:
          onTap == null
              ? 'The card, face down.'
              : 'The card, face down. Tap to turn it.',
      padding: const EdgeInsets.all(12),
      child: _CardFrame(
        color: GameColors.truthOrDare,
        child: const Text(
          '?',
          style: TextStyle(
            color: GameColors.truthOrDare,
            fontSize: 120,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// The card face up: TRUTH or DARE, in that kind's colour, on its dark
/// face.
class _CardFace extends StatelessWidget {
  const _CardFace({required this.kind});

  /// 'truth' or 'dare'.
  final String kind;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final accent = palette.accentFor(kind);
    final isDare = kind == 'dare';
    // A live region, so a screen reader announces the verdict as the card
    // lands; the tile's own semantics are replaced by it.
    return Semantics(
      container: true,
      liveRegion: true,
      label: isDare ? 'A dare' : 'A truth',
      excludeSemantics: true,
      child: GameTile(
        color: palette.surfaceFor(kind),
        // The shadow in the kind's colour: a dark shadow under a dark face
        // would not show on the ground.
        shadowColor: accent,
        radius: 22,
        depth: 8,
        padding: const EdgeInsets.all(12),
        child: _CardFrame(
          color: accent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDare
                    ? Icons.local_fire_department_rounded
                    : Icons.psychology_alt_rounded,
                size: 64,
                color: accent,
              ),
              const SizedBox(height: 12),
              Text(
                isDare ? 'DARE' : 'TRUTH',
                style: TextStyle(
                  color: accent,
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A thin frame inset from the card's edge, so a face reads as a card;
/// its content scaled down to fit when the card is small.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 2),
      ),
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: child)),
        ),
      ),
    );
  }
}
