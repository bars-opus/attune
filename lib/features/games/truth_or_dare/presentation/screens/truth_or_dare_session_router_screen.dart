import 'dart:async';

import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/domain/services/truth_or_dare_scoring_service.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_turns.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/start_truth_or_dare.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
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

  /// Dares of this player's this route saw open: only those get the
  /// "confirmed your dare" moment when the partner's Yes arrives. A game
  /// opened later shows no moment for a dare confirmed while away.
  final Set<String> _openDaresSeen = {};

  /// The confirmed dares whose moment has been shown.
  final Set<String> _confirmedShown = {};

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
    final l = AppLocalizations.of(context)!;
    final result = await _leave.run(
      context,
      theme: truthOrDareTheme,
      title: l.games_truthOrDare_leaveTitle,
      message: l.games_truthOrDare_leaveBody(
        GameText.partnerLabel(l, partnerName),
      ),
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
            SnackBar(content: Text(GameText.notThrough(l))),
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
          (_) => _StatusScreen(
            icon: Icons.lock_outline_rounded,
            title: GameText.signInToContinue(AppLocalizations.of(context)!),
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
          return _StatusScreen(
            icon: Icons.search_off_rounded,
            title: AppLocalizations.of(context)!.games_truthOrDare_sessionNotFound,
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
                      tone: session.tone,
                      totalRounds: session.totalRounds,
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
                    totalRounds: session.totalRounds,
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
                    title:
                        AppLocalizations.of(
                          context,
                        )!.games_truthOrDare_sessionExpired,
                    message:
                        AppLocalizations.of(
                          context,
                        )!.games_truthOrDare_sessionExpiredBody,
                    actionLabel: GameText.backToGames(
                      AppLocalizations.of(context)!,
                    ),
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
    // A dare counts once the partner confirmed it.
    final daresForA =
        rounds
            .where(
              (round) =>
                  round.questionType == 'dare' &&
                  round.activePartnerId == members.userA &&
                  round.dareConfirmedAt != null,
            )
            .length;
    // A dare counts once the partner confirmed it.
    final daresForB =
        rounds
            .where(
              (round) =>
                  round.questionType == 'dare' &&
                  round.activePartnerId == members.userB &&
                  round.dareConfirmedAt != null,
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
        mostInterestingPick: _buildMostInterestingPick(
          rounds,
          userId: currentUserId,
          partnerName: partnerName,
        ),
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

    // A saved round names its player, and the server checks that name:
    // it wins over the order (a round saved before the order changed).
    // Unsaved, the turn is the other partner's from the round before
    // (20270113100200), as the server reads it.
    final activeTurnUserId =
        currentRound?.activePartnerId ??
        _resolveActiveTurnUserId(
          session: session,
          members: members,
          rounds: rounds,
        );

    // The partner just confirmed this player's dare: a short moment, then
    // the next turn. Its full time even when the partner's next envelope is
    // already in: that turn then opens with its paper out.
    TruthOrDareRound? previous;
    for (final round in rounds) {
      if (round.roundNumber == session.currentRound - 1) previous = round;
    }
    if (previous != null &&
        previous.activePartnerId == currentUserId &&
        previous.dareConfirmedAt != null &&
        _openDaresSeen.contains(previous.id) &&
        !_confirmedShown.contains(previous.id)) {
      final id = previous.id;
      return _DareConfirmedMoment(
        key: ValueKey('tod-dare-confirmed-$id'),
        partnerName: partnerName,
        session: session,
        onDone: () {
          if (mounted) setState(() => _confirmedShown.add(id));
        },
      );
    }

    // A truth answered: the reader reads it and moves the game on. Only a
    // truth: a confirmed dare is closed too, and read a moment before the
    // move to the next round it showed here, then crumpled its paper a
    // second time as the game moved on (owner 2026-12-14).
    if (currentRound != null &&
        currentRound.bothAnswered &&
        currentRound.questionType != 'dare') {
      final answerText =
          currentRound.activePartnerId == members.userA
              ? (currentRound.answerA == kTruthOrDareRevealed
                  ? currentRound.answerB
                  : currentRound.answerA)
              : (currentRound.answerB == kTruthOrDareRevealed
                  ? currentRound.answerA
                  : currentRound.answerB);

      // Named for whoever answered: the player looking, or their partner.
      final byYou = currentRound.activePartnerId == currentUserId;
      final roundId = currentRound.id;
      return TruthOrDareRoundResultScreen(
        key: ValueKey('truth-or-dare-result-$roundId'),
        questionType: currentRound.questionType,
        questionText: currentRound.questionText,
        partnerName: partnerName,
        byYou: byYou,
        sessionId: session.id,
        answerText: answerText,
        roundNumber: currentRound.roundNumber,
        totalRounds: session.totalRounds,
        tone: session.tone,
        onNext: () async {
          final advance = advanceTruthOrDareSessionProvider(roundId);
          // Cached for the app run: dropped first, so an advance that failed
          // once is asked again, not replayed. On a failure nothing here is
          // refreshed, and the result says so in place.
          final container = ProviderScope.containerOf(context, listen: false);
          ref.invalidate(advance);
          await ref.read(advance.future);
          markTruthOrDareWriteLanded(container, session.id);
          container
            ..invalidate(truthOrDareSessionProvider(session.id))
            ..invalidate(truthOrDareSessionRoundsProvider(session.id));
        },
      );
    }

    // The turn: the same screen from no round to the round saved, so its
    // envelope opens in place (keyed by the round number).
    final turnKey = ValueKey('tod-turn-${session.currentRound}');
    if (currentUserId == activeTurnUserId) {
      if (currentRound != null && currentRound.questionType == 'dare') {
        _openDaresSeen.add(currentRound.id);
      }
      return TruthOrDarePlayerTurnScreen(
        key: turnKey,
        session: session,
        round: currentRound,
        partnerName: partnerName,
      );
    }
    return TruthOrDareWatcherTurnScreen(
      key: turnKey,
      session: session,
      round: currentRound,
      partnerName: partnerName,
    );
  }

  String _resolveActiveTurnUserId({
    required GameSession session,
    required ({String userA, String userB}) members,
    required List<TruthOrDareRound> rounds,
  }) {
    String? previousPlayer;
    for (final round in rounds) {
      if (round.roundNumber == session.currentRound - 1) {
        previousPlayer = round.activePartnerId;
        break;
      }
    }
    return truthOrDareTurnPlayer(
      initiatorId: session.initiatorId,
      userA: members.userA,
      userB: members.userB,
      round: session.currentRound,
      previousPlayer: previousPlayer,
    );
  }

  // Delegated so the end screen and its tests share one implementation.
  // A confirmed dare's doer becomes "You" or the partner's name.
  Map<String, dynamic> _buildMostInterestingPick(
    List<TruthOrDareRound> rounds, {
    required String? userId,
    required String? partnerName,
  }) {
    final pick = const TruthOrDareScoringService().mostInterestingPick(rounds);
    final doer = pick['doer'];
    if (doer == null) return pick;
    final l = AppLocalizations.of(context)!;
    return {
      ...pick,
      'dareBy':
          doer == userId
              ? l.games_truthOrDare_you
              : GameText.partnerLabel(l, partnerName, sentenceStart: true),
    };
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
    required this.tone,
    required this.totalRounds,
    required this.onCancel,
  });

  final String sessionId;
  final String partnerName;
  final String tone;
  final int totalRounds;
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
    final l = AppLocalizations.of(context)!;
    final quiet = _cancel.quiet;
    return _InviteFrame(
      tone: widget.tone,
      status: l.games_truthOrDare_notJoinedYet,
      heading: l.games_truthOrDare_invitationSentTo(
        GameText.partnerLabel(l, partnerName),
      ),
      totalRounds: widget.totalRounds,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(working: quiet, failed: _cancel.failed),
          GameSecondaryButton(
            label: l.games_truthOrDare_cancelInvitation,
            onTap: quiet ? null : () => _cancel.run(widget.onCancel),
          ),
        ],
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
    required this.totalRounds,
    required this.onAccept,
    required this.onDecline,
  });

  final String sessionId;
  final String partnerName;
  final String tone;
  final int totalRounds;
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
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(
      l,
      widget.partnerName,
      sentenceStart: true,
    );
    final idle = !_answer.quiet;
    return _InviteFrame(
      tone: tone,
      status: l.games_truthOrDare_waitingForYou,
      heading: l.games_truthOrDare_invitedYou(partner),
      totalRounds: widget.totalRounds,
      note: isIntimate ? l.games_truthOrDare_intimateNote : null,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: _answer.busy == _InvitationAction.decline,
            failed: _answer.failed,
          ),
          TruthOrDarePrimaryAction(
            label:
                isIntimate
                    ? l.games_truthOrDare_yesImIn
                    : l.games_truthOrDare_letsPlay,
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
                isIntimate
                    ? l.games_truthOrDare_declineSpicy
                    : l.games_truthOrDare_maybeLater,
            onTap:
                idle
                    ? () => _run(_InvitationAction.decline, widget.onDecline)
                    : null,
          ),
        ],
      ),
    );
  }
}

/// Both ends of an invite, on the games' shared invite screen: Truth or
/// Dare's art and name, who is waiting, and the game on offer (its tone,
/// how long, how many rounds) as chips. The gear opens the game's
/// settings, as on every other Truth or Dare screen.
class _InviteFrame extends StatelessWidget {
  const _InviteFrame({
    required this.tone,
    required this.status,
    required this.heading,
    required this.totalRounds,
    required this.actions,
    this.note,
  });

  final String tone;
  final String status;
  final String heading;
  final int totalRounds;
  final Widget actions;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final intimate = tone == 'intimate';
    final l = AppLocalizations.of(context)!;
    return TruthOrDareToneScope(
      tone: tone,
      child: Builder(
        builder:
            (context) => GameInviteScreen(
              definition: truthOrDareGame,
              status: status,
              heading: heading,
              facts: [
                (
                  icon:
                      intimate
                          ? Icons.nights_stay_rounded
                          : Icons.local_fire_department_rounded,
                  label: l.games_truthOrDare_toneFact(
                    truthOrDareToneLabel(l, tone),
                  ),
                ),
                (
                  icon: Icons.schedule_rounded,
                  label: l.games_truthOrDare_minutesFact,
                ),
                (
                  icon: Icons.layers_rounded,
                  label: l.games_truthOrDare_roundsFact(totalRounds),
                ),
              ],
              note: note,
              actions: actions,
              onSettings:
                  () => openGameSettings(
                    context,
                    definition: truthOrDareGame,
                    onLeaveGame: TruthOrDareLeaveGame.maybeOf(context)?.onLeave,
                  ),
            ),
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
    final l = AppLocalizations.of(context)!;
    return TruthOrDareScaffold(
      bottom: TruthOrDarePrimaryAction(
        label: GameText.tryAgain(l),
        icon: Icons.refresh_rounded,
        busy: busy,
        onPressed: onRetry,
      ),
      child: GameMessage(
        icon: Icons.cloud_off_rounded,
        title: GameText.somethingWentWrong(l),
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

/// "Ama confirmed your dare": the doer's short moment after the partner's
/// Yes, about 1.5 s or until tapped, then the next turn.
class _DareConfirmedMoment extends StatefulWidget {
  const _DareConfirmedMoment({
    super.key,
    required this.partnerName,
    required this.session,
    required this.onDone,
  });

  final String partnerName;
  final GameSession session;
  final VoidCallback onDone;

  @override
  State<_DareConfirmedMoment> createState() => _DareConfirmedMomentState();
}

class _DareConfirmedMomentState extends State<_DareConfirmedMoment> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final partner = GameText.partnerLabel(
      l,
      widget.partnerName,
      sentenceStart: true,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _timer?.cancel();
        widget.onDone();
      },
      child: TruthOrDareScaffold(
        roundNumber: widget.session.currentRound - 1,
        totalRounds: widget.session.totalRounds,
        tone: widget.session.tone,
        child: GameMessage(
          key: const Key('tod-dare-confirmed'),
          icon: Icons.check_circle_rounded,
          title: l.games_truthOrDare_confirmedDare(partner),
          message: l.games_truthOrDare_nextRoundNote,
        ),
      ),
    );
  }
}
