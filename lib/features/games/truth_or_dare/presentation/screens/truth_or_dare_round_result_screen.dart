import 'dart:async';

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_crumple.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The payoff: the prompt, and what was said to it.
///
/// The one screen in the game where you learn something, so the answer
/// arrives rather than simply being present: it is written on the prompt's
/// own paper, its ink coming up a beat after the paper, once, and the
/// reveal sounds as it lands.
///
/// For its reader a written answer is written out (owner 2026-12-13):
/// letter by letter in at most a second and a half, the pen heard as it
/// goes, and a tap on the paper finishes it. Whoever wrote it knows it
/// already, and a dare done or a truth kept back is not anyone's words:
/// those come up at once. Under Reduce Motion nothing is written out.
///
/// Next round balls the paper up and throws it out (owner 2026-12-13):
/// the game moves on as it is thrown, and the next turn's envelopes come
/// in under it. A move that fails puts the paper back. Under Reduce
/// Motion the game simply moves on. The partner who answered sees the
/// same: when the game is read moved on from the other phone, the paper
/// here is balled up and thrown out too.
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
    with
        TickerProviderStateMixin,
        GameWriteGates<TruthOrDareRoundResultScreen> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
  );

  /// The answer written out for its reader.
  late final AnimationController _write = AnimationController(vsync: this)
    ..addListener(_pen)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) setState(() {});
    });

  /// A letter's time; the whole answer is never more than [_longest].
  static const Duration _letter = Duration(milliseconds: 45);
  static const Duration _shortest = Duration(milliseconds: 500);
  static const Duration _longest = Duration(milliseconds: 1500);

  /// From one burst of pen strokes to the next: the clip's own length.
  static const Duration _penEvery = Duration(milliseconds: 340);

  /// The paper, as one picture the crumple can take.
  final GlobalKey _paper = GlobalKey();

  /// The paper is balled up and out of its place.
  bool _crumpled = false;

  /// The game moved on from the other phone, and the paper went with it:
  /// it does not come back.
  bool _thrownOut = false;

  /// Pen bursts heard so far.
  int _pens = 0;

  /// The answer is being written out, or is about to be.
  bool _writing = false;

  String? get _answer {
    final answer = widget.answerText?.trim();
    return answer == null || answer.isEmpty ? null : answer;
  }

  /// A dare stores the literal string 'completed', which is bookkeeping
  /// rather than something anyone said. Showing it as their answer would
  /// be a lie about what happened.
  bool get _didDare =>
      widget.questionType == 'dare' && _answer == 'completed';

  late final Animation<double> _reveal = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.4, 1, curve: Curves.easeOut),
  );

  /// The advance. Once it went through, until the game has been read again
  /// and the router shows what is next, the button takes no tap: this round
  /// is already behind. Drawn again from above once it has, and still this
  /// round, it did not move on: the button is the player's again.
  late final GameWriteGate _advancing = writeGate(rereading: _rereading);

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
      _write.value = 1;
      _writing = false;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      final answer = _answer;
      if (!widget.byYou && answer != null && !_didDare) {
        _writing = true;
        final time = _letter * answer.characters.length;
        _write.duration =
            time < _shortest
                ? _shortest
                : time > _longest
                ? _longest
                : time;
        // Once the paper is in: the pen starts on a sheet that is there.
        _controller.addListener(_startWriting);
      }
      _controller.forward();
    }
  }

  void _startWriting() {
    if (_controller.value < 0.5) return;
    _controller.removeListener(_startWriting);
    if (_write.value == 0 && !_write.isAnimating) _write.forward();
  }

  /// The pen is heard for as long as it writes: a burst of strokes as it
  /// starts and another each [_penEvery], none once the answer is down.
  void _pen() {
    if (!_write.isAnimating || _write.value >= 1) return;
    final at = _write.duration! * _write.value;
    if (at < _penEvery * _pens) return;
    _pens++;
    ref.read(gameFeedbackProvider).fire(GameEvent.write);
  }

  /// A tap on the paper while the answer is written out: all of it, now.
  void _finishWriting() {
    _controller.removeListener(_startWriting);
    _write.value = 1;
  }

  /// Whether the session or its rounds are still being read again. A
  /// re-read that failed has not settled: only one that brought the game
  /// back gives the button back.
  bool _rereading() {
    final sessionId = widget.sessionId;
    if (sessionId == null) return false;
    return gameRereading(ref.read(truthOrDareSessionProvider(sessionId))) ||
        truthOrDareRoundRereading(
          ProviderScope.containerOf(context, listen: false),
          sessionId,
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    _write.dispose();
    super.dispose();
  }

  /// A failure is said above the button, which still works; once in, the
  /// button shows busy until the router shows what is next.
  Future<void> _advance() async {
    if (_advancing.quiet) return;
    final crumple = !MediaQuery.disableAnimationsOf(context);
    final feedback = ref.read(gameFeedbackProvider);
    await _advancing.run(() async {
      if (crumple) {
        final balled = crumpleTruthOrDarePaper(context, _paper);
        if (balled != null) {
          feedback.fire(GameEvent.crumple);
          setState(() => _crumpled = true);
          // Balled up first: the paper is in the hand, not half gone,
          // when the next turn comes in under it.
          await balled;
        }
      }
      await Future<void>.sync(widget.onNext);
    });
  }

  /// Next round, or See how it went on the last; a failure said above it.
  Widget _next({required bool isLast}) {
    final l = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_advancing.failed) ...[
          GameFailureLine(text: GameText.notThrough(l)),
          const SizedBox(height: 10),
        ],
        TruthOrDarePrimaryAction(
          label:
              isLast
                  ? l.games_truthOrDare_seeHowItWent
                  : l.games_truthOrDare_nextRound,
          icon: Icons.arrow_forward_rounded,
          busy: _advancing.quiet,
          onPressed: _advance,
        ),
      ],
    );
  }

  /// The game was read again and is past this round: the partner moved
  /// it on. The paper goes as it does for whoever tapped, before the
  /// router puts the next turn in this screen's place.
  void _movedOn() {
    if (!mounted || _crumpled || _thrownOut) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    // Mid-frame there is no adding to the screen: the game just moves on.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      return;
    }
    if (crumpleTruthOrDarePaper(context, _paper) == null) return;
    ref.read(gameFeedbackProvider).fire(GameEvent.crumple);
    setState(() => _thrownOut = true);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = widget.roundNumber >= widget.totalRounds;
    final sessionId = widget.sessionId;
    if (sessionId != null) {
      ref.listen(truthOrDareSessionProvider(sessionId), (_, next) {
        final session = next.valueOrNull;
        if (session == null) return;
        if (session.currentRound > widget.roundNumber ||
            session.status == 'completed') {
          _movedOn();
        }
      });
    }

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
          // The same paper the turn was played on, with what was said
          // written where the answer went (owner 2026-12-13).
          Visibility(
            key: const Key('tod-result-paper'),
            // Out of its place while it is balled up and the game moves
            // on; back if the move failed, or left the game on this round.
            visible: !(_thrownOut || (_crumpled && _advancing.quiet)),
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: RepaintBoundary(
              key: _paper,
              child: GestureDetector(
                // Not an action to read out: a screen reader has the
                // whole answer already.
                excludeFromSemantics: true,
                behavior: HitTestBehavior.opaque,
                onTap: _writing && !_write.isCompleted ? _finishWriting : null,
                child: TruthOrDarePromptCard(
                  kind: widget.questionType,
                  prompt: widget.questionText,
                  said: _said(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Whoever answered, and what they said or did. Its ink comes up a beat
  /// after the paper.
  TruthOrDarePaperSaid _said() {
    final l = AppLocalizations.of(context)!;
    final name =
        widget.byYou
            ? l.games_truthOrDare_you
            : GameText.partnerLabel(
              l,
              widget.partnerName,
              sentenceStart: true,
            );
    final answer = _answer;
    final hasAnswer = answer != null;
    final didDare = _didDare;

    return TruthOrDarePaperSaid(
      who: name,
      text:
          didDare
              ? l.games_truthOrDare_didIt(name)
              : hasAnswer
              ? answer
              : widget.byYou
              ? l.games_truthOrDare_keptYours
              : l.games_truthOrDare_keptTheirs(name),
      aside: !hasAnswer && !didDare,
      reveal: _reveal,
      written: _writing && !_write.isCompleted ? _write : null,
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
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, partnerName, sentenceStart: true);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const TruthOrDareWaitingMark(color: GameTheme.onGround),
        const SizedBox(height: 12),
        Text(
          l.games_truthOrDare_isReading(partner),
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
