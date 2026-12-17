import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_sent_tick.dart'
    show gameOverlayRectOf;
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_kind.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_crumple.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_sent.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope_scene.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The turn player's round (the envelope game, 2026-12-13): two sealed
/// envelopes; the one chosen comes forward and opens to its paper; then
/// the answer to type (a truth) or Done (a dare, which the partner then
/// confirms).
///
/// [round] is the round of the session's current number as the router last
/// read it: null until the envelope is chosen and saved. The screen keeps
/// its own pick while the question is drawn and the round saved, so the
/// envelope moves on the tap; the router's re-read then hands the saved
/// round in.
class TruthOrDarePlayerTurnScreen extends ConsumerStatefulWidget {
  const TruthOrDarePlayerTurnScreen({
    super.key,
    required this.session,
    required this.round,
    required this.partnerName,
  });

  final GameSession session;
  final TruthOrDareRound? round;
  final String partnerName;

  @override
  ConsumerState<TruthOrDarePlayerTurnScreen> createState() =>
      _TruthOrDarePlayerTurnScreenState();
}

class _TruthOrDarePlayerTurnScreenState
    extends ConsumerState<TruthOrDarePlayerTurnScreen>
    with
        GameWriteGates<TruthOrDarePlayerTurnScreen>,
        TruthOrDarePaperOpening<TruthOrDarePlayerTurnScreen> {
  final TextEditingController _answer = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.round != null) paperAlreadyOpen();
  }

  @override
  void didUpdateWidget(TruthOrDarePlayerTurnScreen old) {
    super.didUpdateWidget(old);
    if (old.round == null && widget.round != null) paperComing();
  }

  /// The envelope tapped, before the round is saved.
  TruthOrDareKind? _picked;

  /// The saved prompt, shown on the paper until the router hands the round
  /// in: (text, whether it is the partner's own).
  ({String text, bool custom})? _saved;

  /// The save of the chosen envelope did not go through.
  bool _pickFailed = false;

  /// A pick is drawing and saving; a second does nothing.
  bool _picking = false;

  /// Opened on a turn not yet chosen: its envelopes come in.
  late final bool _arrive = widget.round == null;

  /// The open paper, as one picture the crumple can take.
  final GlobalKey _paper = GlobalKey();

  /// Send it and Done: the tick shows where the tapped one is.
  final GlobalKey _sendButton = GlobalKey();
  final GlobalKey _doneButton = GlobalKey();

  /// The game moved on with this turn's paper still out (the partner
  /// confirmed the dare): it was balled up and thrown, and stays gone.
  bool _thrownOut = false;

  /// The game was read again and is past this round. Only a dare gets
  /// here with its paper out: a truth answered goes to its result first.
  /// The paper goes as it does on the partner's phone (owner 2026-12-13),
  /// before the router puts what is next in this screen's place.
  void _movedOn() {
    if (!mounted || _thrownOut || widget.round == null) return;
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

  String get _sessionId => widget.session.id;

  bool _rereading() => truthOrDareRoundRereading(
    ProviderScope.containerOf(context, listen: false),
    _sessionId,
  );

  late final GameWriteGate _send = writeGate(rereading: _rereading);
  late final GameWriteGate _done = writeGate(rereading: _rereading);

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _pick(TruthOrDareKind kind) async {
    if (_picking || widget.round != null) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    setState(() {
      _picking = true;
      _picked = kind;
      _pickFailed = false;
    });
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);

    TruthOrDareRound? saved;
    Map<String, dynamic>? prompt;
    try {
      // Cached by tone, kind and session: dropped first, so a second truth
      // in one game is not the first one again.
      final draw = (
        tone: widget.session.tone,
        questionType: kind.wire,
        sessionId: _sessionId,
      );
      container.invalidate(selectQuestionForRoundProvider(draw));
      final drawn = await container.read(
        selectQuestionForRoundProvider(draw).future,
      );
      prompt = drawn;
      final round = (
        sessionId: _sessionId,
        roundNumber: widget.session.currentRound,
        activePartnerId: userId,
        questionData: drawn,
      );
      container.invalidate(createTruthOrDareRoundProvider(round));
      saved = await container.read(
        createTruthOrDareRoundProvider(round).future,
      );
    } catch (_) {
      // The insert may have reached the server and only its answer been
      // lost: if the round is there, the save landed and the router's
      // re-read shows it. Otherwise the envelope settles back.
      var landed = false;
      try {
        final rounds = await container
            .read(truthOrDareRepositoryProvider)
            .getSessionRounds(_sessionId);
        landed = rounds.any(
          (row) => row.roundNumber == widget.session.currentRound,
        );
      } catch (_) {
        // Unknown: treated as not saved. A retry the server refuses as a
        // duplicate (ROUND_EXISTS) fails here too, and its re-read shows
        // the round.
      }
      if (!landed) {
        if (mounted) {
          setState(() {
            _picking = false;
            _pickFailed = true;
          });
        }
        return;
      }
    }

    if (mounted && prompt != null && saved != null) {
      setState(
        () =>
            _saved = (
              text: '${prompt!['question_text'] ?? saved!.questionText}',
              custom: prompt['is_custom'] == true,
            ),
      );
    }
    markTruthOrDareWriteLanded(container, _sessionId);
    container.invalidate(truthOrDareSessionRoundsProvider(_sessionId));
    if (saved != null) {
      await markTruthOrDarePromptSeen(
        container,
        roundId: saved.id,
        isCustom: saved.isCustom,
      );
    }
  }

  void _tryAgain() {
    final kind = _picked;
    if (kind == null) return;
    _pick(kind);
  }

  Future<void> _sendAnswer() async {
    final round = widget.round;
    final answer = _answer.text.trim();
    if (round == null || answer.isEmpty || _send.quiet) return;
    final container = ProviderScope.containerOf(context, listen: false);
    ref.read(gameFeedbackProvider).fire(GameEvent.place);
    final buttonAt = gameOverlayRectOf(context, _sendButton);
    final sent = await _send.run(() async {
      final data = await container.read(truthOrDareSubmitAnswerProvider)(
        roundId: round.id,
        answer: answer,
      );
      if (data['error'] == true) {
        throw StateError(data['code']?.toString() ?? 'unknown');
      }
    });
    if (sent) {
      // Gone through: a tick where Send it was says so (owner 2026-12-13,
      // on the button 2026-12-14).
      _showSent(TruthOrDareKind.truth, buttonAt);
      refreshTruthOrDareRound(container, _sessionId);
    }
  }

  void _showSent(TruthOrDareKind kind, Rect? at) {
    if (!mounted) return;
    ref.read(gameFeedbackProvider).fire(GameEvent.match);
    if (at != null) showTruthOrDareSentAt(context, over: at, kind: kind.wire);
  }

  Future<void> _markDone() async {
    final round = widget.round;
    if (round == null || _done.quiet) return;
    final container = ProviderScope.containerOf(context, listen: false);
    ref.read(gameFeedbackProvider).fire(GameEvent.place);
    var refused = false;
    final buttonAt = gameOverlayRectOf(context, _doneButton);
    final done = await _done.run(() async {
      final data = await container.read(truthOrDareMarkDareDoneProvider)(
        roundId: round.id,
      );
      if (data['error'] == true) {
        refused = true;
        throw StateError(data['code']?.toString() ?? 'unknown');
      }
    });
    // A refusal means this screen is behind the game: read it again. A
    // network failure keeps Done for Try again.
    if (done) _showSent(TruthOrDareKind.dare, buttonAt);
    if (done || refused) refreshTruthOrDareRound(container, _sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.round;
    ref.listen(truthOrDareSessionProvider(_sessionId), (_, next) {
      final session = next.valueOrNull;
      if (session == null) return;
      if (session.currentRound > widget.session.currentRound ||
          session.status == 'completed') {
        _movedOn();
      }
    });
    final kind = round?.kind ?? (_pickFailed ? null : _picked);
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, widget.partnerName);
    final partnerFirst = GameText.partnerLabel(
      l,
      widget.partnerName,
      sentenceStart: true,
    );
    final text = round?.questionText ?? _saved?.text;
    final custom = round?.isCustom ?? _saved?.custom ?? false;

    final Widget? bottom;
    final List<Widget> below;
    if (round == null) {
      bottom =
          _pickFailed
              ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GameFailureLine(text: l.games_truthOrDare_envelopeNotOpened),
                  const SizedBox(height: 10),
                  GameSecondaryButton(
                    label: GameText.tryAgain(l),
                    onTap: _tryAgain,
                  ),
                ],
              )
              : null;
      below = const [];
    } else if (round.kind == TruthOrDareKind.truth) {
      final quiet = _send.quiet;
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_send.failed) ...[
            GameFailureLine(text: l.games_truthOrDare_answerNotSent),
            const SizedBox(height: 10),
          ],
          TruthOrDarePrimaryAction(
            key: _sendButton,
            label: l.games_truthOrDare_sendIt,
            icon: Icons.send_rounded,
            busy: quiet,
            onPressed:
                _answer.text.trim().isNotEmpty && !quiet ? _sendAnswer : null,
          ),
        ],
      );
      // The answer is written on the paper itself.
      below = [
        const SizedBox(height: 16),
        _Line(
          icon: Icons.lock_outline_rounded,
          text: l.games_truthOrDare_seesOnceSent(partnerFirst),
        ),
      ];
    } else if (round.dareDoneAt != null) {
      bottom = null;
      below = [
        const SizedBox(height: 24),
        _Waiting(text: l.games_truthOrDare_waitingConfirm(partner)),
      ];
    } else {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_done.failed) ...[
            GameFailureLine(text: l.games_truthOrDare_doneNotSent),
            const SizedBox(height: 10),
          ],
          TruthOrDarePrimaryAction(
            key: _doneButton,
            label: l.games_truthOrDare_done,
            icon: Icons.check_rounded,
            kind: 'dare',
            busy: _done.quiet,
            onPressed: _done.quiet ? null : _markDone,
          ),
        ],
      );
      below = [
        const SizedBox(height: 20),
        _Line(
          icon:
              round.dareNotYetAt != null
                  ? Icons.hourglass_bottom_rounded
                  : Icons.visibility_outlined,
          text:
              round.dareNotYetAt != null
                  ? l.games_truthOrDare_notConfirmedYet(partnerFirst)
                  : l.games_truthOrDare_confirmsOnDone(partnerFirst),
        ),
      ];
    }

    return TruthOrDareScaffold(
      roundNumber: widget.session.currentRound,
      totalRounds: widget.session.totalRounds,
      tone: widget.session.tone,
      scrollable: true,
      // What goes with the paper comes when it lies open.
      bottom:
          bottom == null || round == null
              ? bottom
              : TruthOrDareWithPaper(
                shown: paperOpen,
                enter: _arrive,
                child: bottom,
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TruthOrDareTurnLine(
            text: l.games_truthOrDare_chooseEnvelope,
            shown: kind == null,
          ),
          Visibility(
            key: const Key('tod-turn-paper'),
            visible: !_thrownOut,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: RepaintBoundary(
              key: _paper,
              child: TruthOrDareEnvelopeScene(
                  picked: kind,
                  failed: _pickFailed,
                  arrive: _arrive,
                  paper:
                      kind == null || text == null
                          ? null
                          : TruthOrDarePaper(
                            kind: kind.wire,
                            prompt: text,
                            author: custom ? partner : null,
                            // A truth is answered on its paper; a dare is done,
                            // not written. The lines are there from the moment
                            // the paper unfolds, so it does not grow under the
                            // player once the round is in.
                            answer:
                                kind == TruthOrDareKind.truth
                                    ? TruthOrDarePaperAnswer(
                                      controller: _answer,
                                      readOnly: _send.quiet,
                                      hint: l.games_truthOrDare_answerHint,
                                      maxLength: 1000,
                                      onChanged: (_) => setState(() {}),
                                    )
                                    : null,
                          ),
                  onPick: round == null && !_picking ? _pick : null,
                  onOpened: paperOpened,
                ),
            ),
          ),
          if (below.isNotEmpty)
            TruthOrDareWithPaper(
              shown: paperOpen,
              enter: _arrive,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: below,
              ),
            ),
        ],
      ),
    );
  }
}

/// A short line in white with an icon, on the game's ground.
class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    // Centred under the paper (owner 2026-12-13).
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: GameTheme.onGround),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: GameTheme.onGround,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

/// Waiting on the partner: the game's waiting mark and a line saying for
/// what.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TruthOrDareWaitingMark(),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: GameTheme.onGround,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
