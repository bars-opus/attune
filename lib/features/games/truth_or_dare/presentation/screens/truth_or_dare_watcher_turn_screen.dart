import 'dart:async';

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_sent_tick.dart'
    show gameOverlayRectOf;
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_kind.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_crumple.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope_scene.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_sent.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The partner's turn, watched live (the envelope game, 2026-12-13): the
/// two envelopes while they choose; the same envelope coming forward and
/// opening when their round arrives; then the wait for their answer, or,
/// once they say a dare is done, "Yes, they did it" and "Not yet".
///
/// [round] is the round of the session's current number as the router last
/// read it. The scene animates a round that arrives while this screen is
/// up; a round already there when it opens is drawn open.
class TruthOrDareWatcherTurnScreen extends ConsumerStatefulWidget {
  const TruthOrDareWatcherTurnScreen({
    super.key,
    required this.session,
    required this.round,
    required this.partnerName,
  });

  final GameSession session;
  final TruthOrDareRound? round;
  final String partnerName;

  @override
  ConsumerState<TruthOrDareWatcherTurnScreen> createState() =>
      _TruthOrDareWatcherTurnScreenState();
}

class _TruthOrDareWatcherTurnScreenState
    extends ConsumerState<TruthOrDareWatcherTurnScreen>
    with
        GameWriteGates<TruthOrDareWatcherTurnScreen>,
        TruthOrDarePaperOpening<TruthOrDareWatcherTurnScreen> {
  /// Opened on a turn not yet chosen: its envelopes come in.
  late final bool _arrive = widget.round == null;

  @override
  void initState() {
    super.initState();
    if (widget.round != null) paperAlreadyOpen();
  }

  late final GameWriteGate _confirm = writeGate(
    rereading:
        () => truthOrDareRoundRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.session.id,
        ),
  );

  /// A tap on the partner's envelopes: the line saying whose turn it is.
  bool _looked = false;

  /// The open paper, as one picture the crumple can take.
  final GlobalKey _paper = GlobalKey();

  /// Yes, they did it: the tick shows where it is (owner 2026-12-14).
  final GlobalKey _yesButton = GlobalKey();

  /// The dare's paper is balled up and out of its place (owner
  /// 2026-12-13: confirming a dare throws its paper out, as Next round
  /// does a truth's).
  bool _crumpled = false;

  @override
  void didUpdateWidget(TruthOrDareWatcherTurnScreen old) {
    super.didUpdateWidget(old);
    if (old.round == null && widget.round != null) paperComing();
    // The partner's pick arriving is shown as the envelope coming forward;
    // a screen reader is told in words.
    final kind = widget.round?.kind;
    if (old.round == null && kind != null) {
      final l = AppLocalizations.of(context)!;
      final who = GameText.partnerLabel(
        l,
        widget.partnerName,
        sentenceStart: true,
      );
      final what = kind == TruthOrDareKind.truth ? 'truth' : 'dare';
      unawaited(
        SemanticsService.announce(
          l.games_truthOrDare_announceChose(who, what),
          Directionality.of(context),
        ),
      );
    }
  }

  Future<void> _answer(bool didIt) async {
    final round = widget.round;
    if (round == null || _confirm.quiet) return;
    final container = ProviderScope.containerOf(context, listen: false);
    ref
        .read(gameFeedbackProvider)
        .fire(didIt ? GameEvent.match : GameEvent.tap);
    var refused = false;
    final crumple = didIt && !MediaQuery.disableAnimationsOf(context);
    // Where Yes is now: the tick shows there once the dare is confirmed,
    // after the paper has been thrown and the screen may have moved on.
    final yesAt = didIt ? gameOverlayRectOf(context, _yesButton) : null;
    final sent = await _confirm.run(() async {
      if (crumple) {
        final balled = crumpleTruthOrDarePaper(context, _paper);
        if (balled != null) {
          ref.read(gameFeedbackProvider).fire(GameEvent.crumple);
          setState(() => _crumpled = true);
          // Balled up first, then confirmed as it is thrown: the next
          // turn's envelopes come in under the throw.
          await balled;
        }
      }
      final data = await container.read(truthOrDareConfirmDareProvider)(
        roundId: round.id,
        didIt: didIt,
      );
      if (data['error'] == true) {
        refused = true;
        throw StateError(data['code']?.toString() ?? 'unknown');
      }
    });
    // A refusal means this screen is behind the game (the partner left, or
    // the round moved on): read it again so the screen follows. A network
    // failure keeps the buttons for Try again.
    // Approved: the same tick a sent answer gets (owner 2026-12-14).
    if (sent && yesAt != null && mounted) {
      showTruthOrDareSentAt(context, over: yesAt, kind: 'dare');
    }
    if (sent || refused) refreshTruthOrDareRound(container, widget.session.id);
  }

  /// Leaves a wait that may last hours. Confirmed rather than immediate:
  /// the player is mid-game, and a mis-tap should not drop them out.
  void _confirmExit() {
    // Taken now: the partner may move while the dialog is open, and this
    // screen be replaced behind it. The route's context outlives it.
    final routeContext = ModalRoute.of(context)?.subtreeContext;
    showDialog<void>(
      context: context,
      // In the game's dark theme: this context is above the backdrop.
      builder: (dialogContext) {
        final dialogL = AppLocalizations.of(dialogContext)!;
        return truthOrDareDarkTheme(
            dialogContext,
            child: AlertDialog(
              title: Text(dialogL.games_truthOrDare_leaveForNowTitle),
              content: Text(dialogL.games_truthOrDare_leaveForNowBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(GameText.stay(dialogL)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    final from = mounted ? context : routeContext;
                    if (from != null) leaveGameScreen(from);
                  },
                  child: Text(dialogL.games_truthOrDare_leave),
                ),
              ],
            ),
          );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.round;
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(l, widget.partnerName);
    final partnerFirst = GameText.partnerLabel(
      l,
      widget.partnerName,
      sentenceStart: true,
    );
    final textTheme = Theme.of(context).textTheme;

    Widget? bottom;
    String? waitingFor;
    if (round == null) {
      waitingFor = null;
    } else if (round.kind == TruthOrDareKind.truth) {
      waitingFor = l.games_truthOrDare_waitingAnswer(partner);
    } else if (round.dareAwaitingConfirm) {
      final quiet = _confirm.quiet;
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The question, large, just above the answers (owner
          // 2026-12-14).
          Text(
            l.games_truthOrDare_saysDareDone(partnerFirst),
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              color: GameTheme.onGround,
              fontSize: 24,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 16),
          if (_confirm.failed) ...[
            GameFailureLine(text: l.games_truthOrDare_answerNotSent),
            const SizedBox(height: 10),
          ],
          GamePrimaryButton(
            key: _yesButton,
            label: l.games_truthOrDare_yesTheyDidIt,
            icon: Icons.check_rounded,
            busy: quiet,
            onTap: quiet ? null : () => _answer(true),
          ),
          const SizedBox(height: 10),
          GameSecondaryButton(
            label: l.games_truthOrDare_notYet,
            onTap: quiet ? null : () => _answer(false),
          ),
        ],
      );
    } else if (round.dareConfirmedAt == null) {
      waitingFor = l.games_truthOrDare_waitingDoDare(partner);
    }
    // Confirmed, the game a moment from the next round: nothing to ask or
    // wait for (owner 2026-12-14).

    return TruthOrDareScaffold(
      roundNumber: widget.session.currentRound,
      totalRounds: widget.session.totalRounds,
      tone: widget.session.tone,
      scrollable: true,
      // A wait on a partner has no timeout: Back asks first.
      onBack: _confirmExit,
      // What goes with the paper comes when it lies open.
      bottom:
          bottom == null
              ? null
              : TruthOrDareWithPaper(
                shown: paperOpen,
                enter: _arrive,
                child: bottom,
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TruthOrDareTurnLine(
            text: l.games_truthOrDare_isChoosing(partnerFirst),
            shown: round == null,
          ),
          Visibility(
            key: const Key('tod-turn-paper'),
            // Out of its place while it is balled up and the dare is
            // confirmed; back if that failed.
            visible: !(_crumpled && _confirm.quiet),
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: RepaintBoundary(
              key: _paper,
              child: TruthOrDareEnvelopeScene(
                  picked: round?.kind,
                  arrive: _arrive,
                  onLook:
                      round == null && !_looked
                          ? () => setState(() => _looked = true)
                          : null,
                  onOpened: paperOpened,
                  paper:
                      round == null
                          ? null
                          : TruthOrDarePaper(
                            kind: round.questionType,
                            prompt: round.questionText,
                            // A prompt of the partner's own is written by the
                            // watcher: no credit to name.
                          ),
                ),
            ),
          ),
          if (round == null && _looked)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration:
                  MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
              builder:
                  (context, fade, child) =>
                      Opacity(opacity: fade, child: child),
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  l.games_truthOrDare_theirTurnToChoose(partner),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: GameTheme.onGround,
                  ),
                ),
              ),
            ),
          if (round != null)
            TruthOrDareWithPaper(
              shown: paperOpen,
              enter: _arrive,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (waitingFor != null) ...[
                    const SizedBox(height: 24),
                    const TruthOrDareWaitingMark(),
                    const SizedBox(height: 12),
                    Text(
                      waitingFor,
                      textAlign: TextAlign.center,
                      style: textTheme.titleSmall?.copyWith(
                        color: GameTheme.onGround,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
