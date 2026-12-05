import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/domain/services/truth_or_dare_scoring_service.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/dare_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/partner_watching_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/start_truth_or_dare.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TruthOrDareSessionRouterScreen extends ConsumerStatefulWidget {
  const TruthOrDareSessionRouterScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<TruthOrDareSessionRouterScreen> createState() =>
      _TruthOrDareSessionRouterScreenState();
}

class _TruthOrDareSessionRouterScreenState
    extends ConsumerState<TruthOrDareSessionRouterScreen> {
  String get sessionId => widget.sessionId;

  /// Asks once and ends once: a second tap on the sheet's row asks
  /// nothing more, and a second confirm cannot end the game twice.
  final GameLeaveGate _leave = GameLeaveGate();

  /// Whether this route saw the game before it finished: the end celebrates
  /// once, and only then. One per session and account.
  GameEndWitness _witness = GameEndWitness();
  String? _witnessFor;

  GameEndWitness _witnessOf(String userId) {
    final key = '$sessionId:$userId';
    if (_witnessFor != key) {
      _witnessFor = key;
      _witness = GameEndWitness();
    }
    return _witness;
  }

  /// Leave game, from the gear of a screen of the game in play: the sheet
  /// closes, the player is asked, and the game ends for both. The partner's
  /// router shows the game has ended on its live update.
  ///
  /// Asked from this router's own context, never the screen's: the partner
  /// may have moved while the sheet was open, and the screen it was opened
  /// from replaced by the next one.
  Future<void> _leaveGame(String partnerName) async {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final result = await _leave.run(
      context,
      theme: truthOrDareTheme,
      title: 'Leave this game?',
      message:
          'The game ends for you and '
          '${GameStrings.partnerLabel(partnerName)}.',
      end: () async {
        final end = abandonTruthOrDareSessionProvider(sessionId);
        // Cached for the app run: dropped first, so a leave that failed
        // once is asked again, not replayed.
        container.invalidate(end);
        await container.read(end.future);
      },
    );
    switch (result) {
      case GameLeaveResult.stayed:
        return;
      case GameLeaveResult.failed:
        // Nothing here is read again: the game stays as it is on screen.
        if (mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(content: Text(GameStrings.notThrough)),
          );
        }
      case GameLeaveResult.left:
        if (!mounted) return;
        // Back to where the player came from, by this router's own route;
        // the game is not read again on the way out. With nowhere to go
        // back to, it is read again here, and shows that it has ended.
        leaveGameByItsRoute(
          context,
          reread:
              () => gameWriteLanded(container, sessionId, [
                truthOrDareSessionProvider(sessionId),
              ]),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);

    // The gate holds the rules of the reads: read again when this screen
    // opens, on every live update of the game, and by Try again; the last
    // screen kept over a refresh the player did not cause; and after a
    // write of the player's, a re-read that fails is the error screen.
    return GameSessionGate(
      sessionId: sessionId,
      reads: [
        truthOrDareSessionProvider(sessionId),
        truthOrDareSessionRoundsProvider(sessionId),
      ],
      // A failed read is kept for the rest of the app run: none of these is
      // dropped when the screen goes. Try again drops every read the screen
      // stands on, and the relationship the partner's name is read through.
      retryAlso: [
        currentRelationshipIdProvider,
        partnerNameProvider,
        relationshipMembersProvider,
      ],
      signedIn: userId != null,
      loading: (_) => const _LoadingScreen(),
      signIn:
          (_) => const _StatusScreen(
            icon: Icons.lock_outline_rounded,
            title: GameStrings.signInToContinue,
          ),
      error: (_, retry, busy) => _ErrorScreen(onRetry: retry, busy: busy),
      builder: (_, gate) => _game(gate, userId!),
    );
  }

  Widget _game(GameGate gate, String userId) {
    return gate.when(
      truthOrDareSessionProvider(sessionId),
      data: (session) {
        _witnessOf(
          userId,
        ).note(finished: session != null && _truthOrDareOver(session));
        if (session == null) {
          return const _StatusScreen(
            icon: Icons.search_off_rounded,
            title: 'Session not found.',
          );
        }

        // Watched by the gate, which builds this: a change builds it again.
        final partnerNameAsync = gate.watch(partnerNameProvider);
        final membersAsync = gate.watch(
          relationshipMembersProvider(session.relationshipId),
        );

        return gate.plain(
          partnerNameAsync,
          data: (partnerName) {
            return gate.plain(
              membersAsync,
              data: (members) {
                final isPartnerA = userId == members.userA;
                final isInitiator = userId == session.initiatorId;
                // The name as found, or nothing: every screen below says it
                // through GameStrings.partnerLabel, which makes no name
                // "your partner". The embedded screens take a String.
                final resolvedPartnerName = partnerName ?? '';

                if (session.status == 'invited') {
                  if (isInitiator) {
                    return _InviteSentScreen(
                      sessionId: session.id,
                      partnerName: resolvedPartnerName,
                      onCancel: () async {
                        // Read before the await: the session is read again
                        // after a cancel that went through, even if this
                        // screen has gone by then.
                        final container = ProviderScope.containerOf(
                          context,
                          listen: false,
                        );
                        final cancel = abandonTruthOrDareSessionProvider(
                          session.id,
                        );
                        // Cached for the app run: dropped first, so a cancel
                        // that failed once is asked again, not replayed.
                        container.invalidate(cancel);
                        await container.read(cancel.future);
                        final sessionRead = truthOrDareSessionProvider(
                          session.id,
                        );
                        if (!mounted) {
                          container.invalidate(sessionRead);
                          return;
                        }
                        // Back by the game's own route; nowhere to go back
                        // to: the ended invitation shows here instead.
                        leaveGameByItsRoute(
                          context,
                          reread: () {
                            markTruthOrDareWriteLanded(container, session.id);
                            container.invalidate(sessionRead);
                          },
                        );
                      },
                    );
                  }

                  return _InvitationDecisionScreen(
                    sessionId: session.id,
                    partnerName: resolvedPartnerName,
                    tone: session.tone,
                    onAccept: () async {
                      // Read before the await: the session is read again
                      // after an accept that went through, even if this
                      // screen has gone by then.
                      final container = ProviderScope.containerOf(
                        context,
                        listen: false,
                      );
                      final accept = acceptTruthOrDareSessionProvider((
                        sessionId: session.id,
                        intimateConsent: session.tone == 'intimate',
                        fallbackTone: null,
                      ));
                      container.invalidate(accept);
                      await container.read(accept.future);
                      // Only after a write that went through. A re-read of it
                      // that fails is the error screen with Try again, not
                      // this invitation with its buttons given back.
                      markTruthOrDareWriteLanded(container, session.id);
                      container.invalidate(
                        truthOrDareSessionProvider(session.id),
                      );
                    },
                    onDecline: () async {
                      final container = ProviderScope.containerOf(
                        context,
                        listen: false,
                      );
                      if (session.tone == 'intimate') {
                        final accept = acceptTruthOrDareSessionProvider((
                          sessionId: session.id,
                          intimateConsent: false,
                          fallbackTone: 'spicy',
                        ));
                        container.invalidate(accept);
                        await container.read(accept.future);
                      } else {
                        final decline = abandonTruthOrDareSessionProvider(
                          session.id,
                        );
                        container.invalidate(decline);
                        await container.read(decline.future);
                      }
                      markTruthOrDareWriteLanded(container, session.id);
                      container.invalidate(
                        truthOrDareSessionProvider(session.id),
                      );
                    },
                  );
                }

                if (session.status == 'abandoned') {
                  return _StatusScreen(
                    icon: Icons.hourglass_disabled_outlined,
                    title: 'Session expired',
                    message:
                        'This session is no longer active. Start a new game whenever you like.',
                    actionLabel: 'Back to games',
                    onAction: () => backToGames(context),
                  );
                }

                return gate.when(
                  truthOrDareSessionRoundsProvider(session.id),
                  data: (rounds) {
                    final flow = _buildActiveFlow(
                      context: context,
                      ref: ref,
                      session: session,
                      rounds: rounds,
                      members: members,
                      currentUserId: userId,
                      isPartnerA: isPartnerA,
                      partnerName: resolvedPartnerName,
                    );
                    // Leave game, in the gear's settings, while the game is
                    // in play: not at its end.
                    final inPlay =
                        session.status == 'active' &&
                        session.currentRound <= session.totalRounds;
                    if (!inPlay) return flow;
                    return TruthOrDareLeaveGame(
                      onLeave: () => _leaveGame(resolvedPartnerName),
                      child: flow,
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildActiveFlow({
    required BuildContext context,
    required WidgetRef ref,
    required GameSession session,
    required List<TruthOrDareRound> rounds,
    required ({String userA, String userB}) members,
    required String currentUserId,
    required bool isPartnerA,
    required String partnerName,
  }) {
    final truthsForA =
        rounds
            .where(
              (round) =>
                  round.questionType == 'truth' &&
                  round.activePartnerId == members.userA &&
                  (round.answerA?.isNotEmpty ?? false) &&
                  round.answerA != kTruthOrDareRevealed,
            )
            .length;
    final truthsForB =
        rounds
            .where(
              (round) =>
                  round.questionType == 'truth' &&
                  round.activePartnerId == members.userB &&
                  (round.answerB?.isNotEmpty ?? false) &&
                  round.answerB != kTruthOrDareRevealed,
            )
            .length;
    final daresForA =
        rounds
            .where(
              (round) =>
                  round.questionType == 'dare' &&
                  round.activePartnerId == members.userA &&
                  (round.answerA?.isNotEmpty ?? false) &&
                  round.answerA != kTruthOrDareRevealed,
            )
            .length;
    final daresForB =
        rounds
            .where(
              (round) =>
                  round.questionType == 'dare' &&
                  round.activePartnerId == members.userB &&
                  (round.answerB?.isNotEmpty ?? false) &&
                  round.answerB != kTruthOrDareRevealed,
            )
            .length;

    if (_truthOrDareOver(session)) {
      return _FinishedGame(
        // A session always has a tone; an empty one starts in the game's
        // default rather than in no tone at all.
        tone: session.tone.isEmpty ? 'connecting' : session.tone,
        userTruths: isPartnerA ? truthsForA : truthsForB,
        userDares: isPartnerA ? daresForA : daresForB,
        partnerTruths: isPartnerA ? truthsForB : truthsForA,
        partnerDares: isPartnerA ? daresForB : daresForA,
        mostInterestingPick: _buildMostInterestingPick(rounds),
        partnerName: partnerName,
        witness: _witness,
        // Drawn from the round count too: only a game the server reads
        // completed is reported seen.
        sessionId: session.status == 'completed' ? session.id : null,
      );
    }

    TruthOrDareRound? currentRound;
    for (final round in rounds) {
      if (round.roundNumber == session.currentRound) {
        currentRound = round;
        break;
      }
    }

    final activeTurnUserId = _resolveActiveTurnUserId(
      session: session,
      members: members,
    );

    if (currentRound == null) {
      if (currentUserId == activeTurnUserId) {
        return CardFlipScreen(
          sessionId: session.id,
          roundNumber: session.currentRound,
          totalRounds: session.totalRounds,
          tone: session.tone,
          isPartnerA: isPartnerA,
          partnerName: partnerName,
          activePartnerId: currentUserId,
        );
      }

      return _WaitingForRevealScreen(
        partnerName: partnerName,
        roundNumber: session.currentRound,
        totalRounds: session.totalRounds,
      );
    }

    if (currentRound.bothAnswered) {
      final answerText =
          currentRound.activePartnerId == members.userA
              ? (currentRound.answerA == kTruthOrDareRevealed
                  ? currentRound.answerB
                  : currentRound.answerA)
              : (currentRound.answerB == kTruthOrDareRevealed
                  ? currentRound.answerA
                  : currentRound.answerB);

      // Named for whoever answered: the player looking, or their partner.
      // Whoever answered waits while the partner reads; a round with no
      // turn player is nobody's, and both can move on.
      final byYou = currentRound.activePartnerId == currentUserId;
      return TruthOrDareRoundResultScreen(
        key: ValueKey('truth-or-dare-result-${currentRound.id}'),
        questionType: currentRound.questionType,
        questionText: currentRound.questionText,
        partnerName: partnerName,
        byYou: byYou,
        sessionId: session.id,
        // Passed for both kinds now: a dare stores 'completed', which the
        // result screen renders as "They did it." Nulling it here meant a
        // finished dare read as "they kept this one to themselves".
        answerText: answerText,
        roundNumber: currentRound.roundNumber,
        totalRounds: session.totalRounds,
        tone: session.tone,
        onNext: () async {
          final nextRound = currentRound!.roundNumber + 1;
          final advance = advanceTruthOrDareSessionProvider((
            sessionId: session.id,
            nextRound:
                nextRound > session.totalRounds
                    ? session.totalRounds + 1
                    : nextRound,
            isCompleted: currentRound.roundNumber >= session.totalRounds,
          ));
          // Cached for the app run: dropped first, so an advance that failed
          // once is asked again, not replayed. On success it refreshes the
          // session and rounds itself (and the router is told the re-read is
          // the player's own); on a failure nothing here is refreshed, and
          // the result says so in place.
          final container = ProviderScope.containerOf(context, listen: false);
          ref.invalidate(advance);
          await ref.read(advance.future);
          markTruthOrDareWriteLanded(container, session.id);
        },
      );
    }

    if (currentUserId == currentRound.activePartnerId) {
      if (currentRound.questionType == 'truth') {
        return TruthRevealScreen(
          sessionId: session.id,
          roundId: currentRound.id,
          roundNumber: currentRound.roundNumber,
          totalRounds: session.totalRounds,
          tone: session.tone,
          isPartnerA: isPartnerA,
          partnerName: partnerName,
          questionText: currentRound.questionText,
          isCustom: currentRound.isCustom,
          customQuestionId: currentRound.customQuestionId,
        );
      }

      return DareRevealScreen(
        sessionId: session.id,
        roundId: currentRound.id,
        roundNumber: currentRound.roundNumber,
        totalRounds: session.totalRounds,
        tone: session.tone,
        isPartnerA: isPartnerA,
        partnerName: partnerName,
        dareText: currentRound.questionText,
        isCustom: currentRound.isCustom,
        customQuestionId: currentRound.customQuestionId,
      );
    }

    return PartnerWatchingScreen(
      sessionId: session.id,
      roundId: currentRound.id,
      roundNumber: currentRound.roundNumber,
      totalRounds: session.totalRounds,
      tone: session.tone,
      isPartnerA: isPartnerA,
      partnerName: partnerName,
      questionType: currentRound.questionType,
      content: currentRound.questionText,
      hasAnswered: false,
    );
  }

  String _resolveActiveTurnUserId({
    required GameSession session,
    required ({String userA, String userB}) members,
  }) {
    if (session.currentRound <= 1) {
      return session.initiatorId;
    }

    final otherUserId =
        session.initiatorId == members.userA ? members.userB : members.userA;
    return session.currentRound.isOdd ? session.initiatorId : otherUserId;
  }

  // Delegated so the end screen and its tests share one implementation.
  Map<String, dynamic> _buildMostInterestingPick(
    List<TruthOrDareRound> rounds,
  ) => const TruthOrDareScoringService().mostInterestingPick(rounds);
}

class _WaitingForRevealScreen extends StatelessWidget {
  const _WaitingForRevealScreen({
    required this.partnerName,
    required this.roundNumber,
    required this.totalRounds,
  });

  final String partnerName;
  final int roundNumber;
  final int totalRounds;

  @override
  Widget build(BuildContext context) {
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    return TruthOrDareScaffold(
      roundNumber: roundNumber,
      totalRounds: totalRounds,
      child: GameMessage(
        icon: Icons.visibility_outlined,
        title: '$partner is up',
        message:
            '$partner is about to flip the card and see '
            'whether they got a truth or a dare.',
        // White: with no tone handed down, the mark would take Playful's.
        below: TruthOrDareWaitingMark(
          color: TruthOrDarePalette.of(context).ink,
        ),
      ),
    );
  }
}

/// The end of a finished game, and Play again: a new game in the same
/// tone, in this screen's place.
class _FinishedGame extends ConsumerStatefulWidget {
  const _FinishedGame({
    required this.tone,
    required this.userTruths,
    required this.userDares,
    required this.partnerTruths,
    required this.partnerDares,
    required this.mostInterestingPick,
    required this.partnerName,
    required this.witness,
    required this.sessionId,
  });

  final String tone;
  final int userTruths;
  final int userDares;
  final int partnerTruths;
  final int partnerDares;
  final Map<String, dynamic> mostInterestingPick;
  final String partnerName;
  final GameEndWitness witness;

  /// The finished game, once the server reads it completed; null before.
  final String? sessionId;

  @override
  ConsumerState<_FinishedGame> createState() => _FinishedGameState();
}

class _FinishedGameState extends ConsumerState<_FinishedGame> {
  /// Held from the first tap until the start has finished, so a second
  /// tap cannot open a second game. Drawn: Play again shows it is working
  /// and Back to games waits.
  bool _starting = false;

  Future<void> _playAgain() async {
    if (_starting) return;
    // Set before the frame, so a second tap in this one is refused too.
    _starting = true;
    setState(() {});
    var opened = false;
    try {
      final id = await startTruthOrDare(context, ref, tone: widget.tone);
      if (id == null || !mounted) return;
      opened = true;
      context.pushReplacementNamed('truthOrDareSessionRouter', extra: id);
    } finally {
      // Kept once the new game is opening: this screen is on its way out.
      if (!opened && mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TruthOrDareEndScreen(
      userTruths: widget.userTruths,
      userDares: widget.userDares,
      partnerTruths: widget.partnerTruths,
      partnerDares: widget.partnerDares,
      mostInterestingPick: widget.mostInterestingPick,
      tone: widget.tone,
      partnerName: widget.partnerName,
      onPlayAgain: _playAgain,
      onTryAnotherGame: () => backToGames(context),
      busy: _starting,
      witness: widget.witness,
      sessionId: widget.sessionId,
    );
  }
}

/// Whether [session] has reached its end: its end screen is drawn.
bool _truthOrDareOver(GameSession session) =>
    session.status == 'completed' || session.currentRound > session.totalRounds;

/// Whether the game is still being read again after a write: the router's
/// own screens keep their controls quiet until it is not. A re-read that
/// failed has not settled: only one that brought the game back opens them.
bool _sessionRereading(BuildContext context, String sessionId) {
  return gameRereading(
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(truthOrDareSessionProvider(sessionId)),
  );
}

class _InviteSentScreen extends StatefulWidget {
  const _InviteSentScreen({
    required this.sessionId,
    required this.partnerName,
    required this.onCancel,
  });

  final String sessionId;
  final String partnerName;
  final Future<void> Function() onCancel;

  @override
  State<_InviteSentScreen> createState() => _InviteSentScreenState();
}

class _InviteSentScreenState extends State<_InviteSentScreen>
    with GameWriteGates<_InviteSentScreen> {
  /// The cancel. Once one went through, until the game has been read again,
  /// Cancel invitation takes no tap: the invitation is already ended. Drawn
  /// again once it has, and still this screen, the cancel did not take, so
  /// the button is the player's again.
  late final GameWriteGate _cancel = writeGate(
    rereading: () => _sessionRereading(context, widget.sessionId),
  );

  @override
  Widget build(BuildContext context) {
    final partnerName = widget.partnerName;
    final quiet = _cancel.quiet;
    return TruthOrDareScaffold(
      title: 'Invitation sent',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(working: quiet, failed: _cancel.failed),
          GameSecondaryButton(
            label: 'Cancel invitation',
            onTap: quiet ? null : () => _cancel.run(widget.onCancel),
          ),
        ],
      ),
      child: GameMessage(
        icon: Icons.send_rounded,
        title: 'Invitation sent to ${GameStrings.partnerLabel(partnerName)}',
        // White: with no tone handed down, the mark would take Playful's.
        below: TruthOrDareWaitingMark(
          color: TruthOrDarePalette.of(context).ink,
        ),
      ),
    );
  }
}

enum _InvitationAction { accept, decline }

class _InvitationDecisionScreen extends StatefulWidget {
  const _InvitationDecisionScreen({
    required this.sessionId,
    required this.partnerName,
    required this.tone,
    required this.onAccept,
    required this.onDecline,
  });

  final String sessionId;
  final String partnerName;
  final String tone;
  final Future<void> Function() onAccept;
  final Future<void> Function() onDecline;

  @override
  State<_InvitationDecisionScreen> createState() =>
      _InvitationDecisionScreenState();
}

class _InvitationDecisionScreenState extends State<_InvitationDecisionScreen>
    with GameWriteGates<_InvitationDecisionScreen> {
  /// The answer being sent, one at a time ([GameWriteGate.busy] is which).
  /// Once one went through, until the game has been read again, nothing
  /// here takes a tap: Maybe later would end the game just started, and a
  /// second accept would start it over. Drawn again once it has, and still
  /// the invitation, the buttons are the player's again.
  late final GameWriteGate _answer = writeGate(
    rereading: () => _sessionRereading(context, widget.sessionId),
  );

  void _run(_InvitationAction action, Future<void> Function() write) {
    _answer.run(write, control: action);
  }

  @override
  Widget build(BuildContext context) {
    final tone = widget.tone;
    final isIntimate = tone == 'intimate';
    final partner = GameStrings.partnerLabel(
      widget.partnerName,
      sentenceStart: true,
    );
    final idle = !_answer.quiet;
    return TruthOrDareScaffold(
      title: 'Game invite',
      tone: tone,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: _answer.busy == _InvitationAction.decline,
            failed: _answer.failed,
          ),
          TruthOrDarePrimaryAction(
            label: isIntimate ? 'Yes, I’m in' : 'Let’s play!',
            icon: Icons.play_arrow_rounded,
            // After an answer went through, whichever it was, the primary
            // shows the game is on its way.
            busy: _answer.busy == _InvitationAction.accept || _answer.written,
            onPressed:
                idle
                    ? () => _run(_InvitationAction.accept, widget.onAccept)
                    : null,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label:
                isIntimate ? 'Decline — play at Spicy instead' : 'Maybe later',
            onTap:
                idle
                    ? () => _run(_InvitationAction.decline, widget.onDecline)
                    : null,
          ),
        ],
      ),
      child: GameMessage(
        icon:
            isIntimate
                ? Icons.nights_stay_rounded
                : Icons.local_fire_department_rounded,
        title: '$partner invited you to play',
        message:
            isIntimate
                ? 'This tone contains adult content. Do you want to play at this level?'
                : 'Truth or Dare • ${truthOrDareToneLabel(tone)} tone • ~15 minutes',
      ),
    );
  }
}

/// While the game is being read.
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    // The breathing mark, not a spinner: it holds still under reduced
    // motion, as everything else in the games does.
    return TruthOrDareScaffold(
      child: Center(
        // White: with no tone handed down, the mark would take Playful's.
        child: TruthOrDareWaitingMark(
          color: TruthOrDarePalette.of(context).ink,
        ),
      ),
    );
  }
}

/// A read that failed, in plain words, never the exception: Try again reads
/// it once more, and Back still leaves.
class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.onRetry, required this.busy});

  final VoidCallback onRetry;

  /// What failed is being read again.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return TruthOrDareScaffold(
      bottom: TruthOrDarePrimaryAction(
        label: GameStrings.tryAgain,
        icon: Icons.refresh_rounded,
        busy: busy,
        onPressed: onRetry,
      ),
      child: const GameMessage(
        icon: Icons.cloud_off_rounded,
        title: GameStrings.somethingWentWrong,
      ),
    );
  }
}

/// A screen with nothing to play: why, and where to go from here.
class _StatusScreen extends StatelessWidget {
  const _StatusScreen({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return TruthOrDareScaffold(
      bottom:
          actionLabel == null || onAction == null
              ? null
              : TruthOrDarePrimaryAction(
                label: actionLabel!,
                onPressed: onAction,
              ),
      child: GameMessage(icon: icon, title: title, message: message),
    );
  }
}
