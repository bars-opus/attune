import 'dart:async';

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The payoff: the prompt, and what was said to it.
///
/// The one screen in the game where you learn something, so the answer
/// arrives rather than simply being present: its tile rises and fades in a
/// beat after the prompt, once, and the reveal sounds as it lands.
///
/// [partnerName] is the partner's name (or nothing, for "your partner"):
/// the answer is theirs, unless the player looking answered ([byYou]) --
/// then it is "You"'s, and the partner is the one reading it. Moving on is
/// the reader's: whoever answered has no button.
class TruthOrDareRoundResultScreen extends ConsumerStatefulWidget {
  const TruthOrDareRoundResultScreen({
    super.key,
    required this.questionType,
    required this.questionText,
    required this.partnerName,
    required this.answerText,
    required this.roundNumber,
    required this.totalRounds,
    required this.onNext,
    this.tone,
    this.byYou = false,
    this.sessionId,
  });

  final String questionType;
  final String questionText;
  final String partnerName;
  final String? answerText;
  final int roundNumber;
  final int totalRounds;

  /// Moves the game on. Awaited when it returns a future: the button shows
  /// it is working meanwhile, and a failure is said here.
  final FutureOr<void> Function() onNext;
  final String? tone;

  /// The player looking answered: the sentences speak to them ("You kept
  /// this one to yourself").
  final bool byYou;

  /// The game this round is in. After an advance that went through, the
  /// button stays quiet until the game has been read again; without it,
  /// until the screen is next drawn from above.
  final String? sessionId;

  @override
  ConsumerState<TruthOrDareRoundResultScreen> createState() =>
      _TruthOrDareRoundResultScreenState();
}

class _TruthOrDareRoundResultScreenState
    extends ConsumerState<TruthOrDareRoundResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
  );

  bool _advancing = false;
  bool _failed = false;

  /// The advance went through. Until the game has been read again and the
  /// router shows what is next, the button takes no tap: this round is
  /// already behind.
  bool _written = false;

  @override
  void initState() {
    super.initState();
    // The answer landing is the beat worth marking. Once: a refresh of the
    // round from above keeps this state, so it does not sound again.
    ref.read(gameFeedbackProvider).fire(GameEvent.reveal);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A beat longer than the prompt's own entrance, so the answer comes
    // after it rather than with it.
    final duration = GameMotion.of(context, GameMotion.enter * 2);
    _controller.duration = duration;
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(TruthOrDareRoundResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drawn again from above once the game has been read again, and still
    // this round: it did not move on, so the button is the player's again.
    if (_written && !_rereading()) _written = false;
  }

  /// Whether the session or its rounds are still being read again. A
  /// re-read that failed has not settled: only one that brought the game
  /// back gives the button back.
  bool _rereading() {
    final sessionId = widget.sessionId;
    if (sessionId == null) return false;
    final session = ref.read(truthOrDareSessionProvider(sessionId));
    return session.isLoading ||
        session.hasError ||
        truthOrDareRoundRereading(
          ProviderScope.containerOf(context, listen: false),
          sessionId,
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _advance() async {
    if (_advancing || _written) return;
    // Set before the frame, so a second tap in this one is refused too.
    _advancing = true;
    setState(() => _failed = false);
    try {
      await Future<void>.sync(widget.onNext);
    } catch (_) {
      // Never the exception: what happened, and that the button still works.
      _advancing = false;
      if (mounted) setState(() => _failed = true);
      return;
    }
    // In. The button shows busy until the router shows what is next.
    _advancing = false;
    _written = true;
    if (mounted) setState(() {});
  }

  /// Next round, or See how it went on the last; a failure said above it.
  Widget _next({required bool isLast}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_failed) ...[
          const TruthOrDareRoundFailure(
            text: 'That did not go through. Try again.',
          ),
          const SizedBox(height: 10),
        ],
        TruthOrDarePrimaryAction(
          label: isLast ? 'See how it went' : 'Next round',
          icon: Icons.arrow_forward_rounded,
          busy: _advancing || _written,
          onPressed: _advance,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = widget.roundNumber >= widget.totalRounds;

    return TruthOrDareScaffold(
      roundNumber: widget.roundNumber,
      totalRounds: widget.totalRounds,
      tone: widget.tone,
      scrollable: true,
      // Moving on is the reader's: the player who answered waits for them
      // to read it, or they could be past it before it was seen. A round
      // with no turn player (older games) is nobody's answer, so both have
      // the button.
      bottom:
          widget.byYou
              ? _Reading(partnerName: widget.partnerName)
              : _next(isLast: isLast),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TruthOrDarePromptCard(
            kind: widget.questionType,
            prompt: widget.questionText,
            compact: true,
          ),
          const SizedBox(height: 20),
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.4, 1, curve: Curves.easeOut),
            ),
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0.4, 1, curve: GameMotion.enterCurve),
                ),
              ),
              child: _AnswerTile(
                questionType: widget.questionType,
                who: widget.byYou ? 'You' : widget.partnerName,
                byYou: widget.byYou,
                answerText: widget.answerText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The answerer's wait while the partner reads: the waiting mark and who
/// is reading. White, as the watching screen's wait: it sits on the ground.
class _Reading extends StatelessWidget {
  const _Reading({required this.partnerName});

  /// The partner's name, or nothing for "your partner".
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const TruthOrDareWaitingMark(color: GameTheme.onGround),
        const SizedBox(height: 12),
        Text(
          '$partner is reading it.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: GameTheme.onGround,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Whoever answered, and what they said or did, on a white tile.
class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.questionType,
    required this.who,
    required this.byYou,
    required this.answerText,
  });

  final String questionType;

  /// "You", a name, or nothing for "your partner".
  final String who;
  final bool byYou;
  final String? answerText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name = GameStrings.partnerLabel(who, sentenceStart: true);
    final answer = answerText?.trim();
    final hasAnswer = answer != null && answer.isNotEmpty;

    // A dare stores the literal string 'completed', which is bookkeeping
    // rather than something anyone said. Showing it as their answer would
    // be a lie about what happened.
    final didDare = questionType == 'dare' && answer == 'completed';

    final said =
        didDare
            ? '$name did it.'
            : hasAnswer
            ? answer
            : '$name kept this one to ${byYou ? 'yourself' : 'themselves'}.';

    return GameTile(
      radius: 22,
      depth: 6,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TruthOrDareStageLabel(
              text: name,
              icon:
                  didDare
                      ? Icons.check_circle_rounded
                      : Icons.format_quote_rounded,
              color: GameTheme.tileInk,
            ),
            const SizedBox(height: 12),
            Text(
              said,
              style: textTheme.titleLarge?.copyWith(
                color: GameTheme.tileInk,
                fontWeight: FontWeight.w600,
                height: 1.35,
                fontStyle:
                    hasAnswer || didDare ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
