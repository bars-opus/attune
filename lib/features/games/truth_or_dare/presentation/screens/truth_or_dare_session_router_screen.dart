import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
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

  /// The session, and the rounds, have been read since this screen opened:
  /// until then a read in flight is the loading screen, not the last read.
  bool _sessionSettled = false;
  bool _roundsSettled = false;

  /// A read since this screen opened has put the game on screen: a refresh
  /// that fails after that keeps it there, with whatever was typed into it.
  bool _sessionShown = false;
  bool _roundsShown = false;

  @override
  void initState() {
    super.initState();
    // Both reads are kept for the app run, and the live update only reaches
    // a screen that is there: opened again, the game is read again, or the
    // player meets where it stood when they left. Through the container:
    // the screen's own ref cannot be used before initState has finished.
    final container = ProviderScope.containerOf(context, listen: false);
    container.invalidate(truthOrDareSessionProvider(sessionId));
    container.invalidate(truthOrDareSessionRoundsProvider(sessionId));
  }

  /// Held from the leave being confirmed until it has gone through or
  /// failed: a second confirm cannot end the game twice.
  bool _leaving = false;

  /// The question is open: a second tap on the sheet's row asks nothing
  /// more.
  bool _asking = false;

  /// Leave game, from the gear of a screen of the game in play: the sheet
  /// closes, the player is asked, and the game ends for both. The partner's
  /// router shows the game has ended on its live update.
  ///
  /// Asked from this router's own context, never the screen's: the partner
  /// may have moved while the sheet was open, and the screen it was opened
  /// from replaced by the next one.
  Future<void> _leaveGame(String partnerName) async {
    if (_leaving || _asking || !mounted) return;
    _asking = true;
    final bool? leave;
    try {
      leave = await _askToLeave(partnerName);
    } finally {
      _asking = false;
    }
    if (leave != true || _leaving || !mounted) return;

    _leaving = true;
    final container = ProviderScope.containerOf(context, listen: false);
    final end = abandonTruthOrDareSessionProvider(sessionId);
    // Cached for the app run: dropped first, so a leave that failed once is
    // asked again, not replayed.
    container.invalidate(end);
    try {
      await container.read(end.future);
    } catch (_) {
      _leaving = false;
      // Nothing here is read again: the game stays as it is on screen.
      if (mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(const SnackBar(content: Text(_notThrough)));
      }
      return;
    }
    if (!mounted) return;
    // Back to where the player came from; the game is not read again on
    // the way out. With nowhere to go back to, it is read again here, and
    // shows that it has ended.
    final left = await Navigator.of(context).maybePop();
    if (!left) {
      markTruthOrDareWriteLanded(container, sessionId);
      container.invalidate(truthOrDareSessionProvider(sessionId));
    }
  }

  /// The sheet closed, then the question, over the game: true to leave.
  Future<bool?> _askToLeave(String partnerName) {
    // The sheet is still open over the game: closed first, so the question
    // is asked over the game, not under the sheet.
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      Navigator.of(context).popUntil((other) => other == route);
    }
    // One answer: a second tap in the same frame would pop this screen.
    var answered = false;
    void answer(BuildContext dialogContext, bool leave) {
      if (answered) return;
      answered = true;
      Navigator.pop(dialogContext, leave);
    }

    return showDialog<bool>(
      context: context,
      // In the game's dark theme: this context is above the backdrop, so the
      // dialog would otherwise be light in a light app.
      builder:
          (dialogContext) => truthOrDareDarkTheme(
            dialogContext,
            child: AlertDialog(
              title: const Text('Leave this game?'),
              content: Text(
                'The game ends for you and '
                '${GameStrings.partnerLabel(partnerName)}.',
              ),
              actions: [
                TextButton(
                  onPressed: () => answer(dialogContext, false),
                  child: const Text('Stay'),
                ),
                TextButton(
                  onPressed: () => answer(dialogContext, true),
                  child: const Text(GameStrings.leaveGame),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Refreshes what this screen reads whenever the partner acts. Without
    // it, a player waiting on their turn saw nothing until they tapped
    // something — which in a turn-based game is most of the time.
    ref.listen(gameSessionLiveProvider(sessionId), (_, _) {
      ref.invalidate(truthOrDareSessionProvider(sessionId));
      ref.invalidate(truthOrDareSessionRoundsProvider(sessionId));
    });
    ref.watch(gameSessionLiveProvider(sessionId));
    // A write of the player's worked and the game is being read again
    // because of it: until that read has landed, a failure of it is the
    // error screen with Try again, not the screen the write was made from
    // with its controls given back (they would act on a game that has moved
    // on). The last screen is kept only over refreshes the player did not
    // cause.
    ref.listen(truthOrDareWriteLandedProvider(sessionId), (_, _) {
      _sessionShown = false;
      _roundsShown = false;
    });

    final sessionAsync = ref.watch(truthOrDareSessionProvider(sessionId));
    if (!sessionAsync.isLoading) {
      _sessionSettled = true;
      if (!sessionAsync.hasError) _sessionShown = true;
    }
    final userId = ref.watch(currentUserIdProvider);

    if (userId == null) {
      return const _StatusScreen(
        icon: Icons.lock_outline_rounded,
        title: 'Please sign in to continue.',
      );
    }

    // A failed read is kept for the rest of the app run: none of these is
    // dropped when the screen goes. Try again drops every read the screen
    // stands on, and the relationship the partner's name is read through.
    void retry() {
      ref.invalidate(truthOrDareSessionProvider(sessionId));
      ref.invalidate(truthOrDareSessionRoundsProvider(sessionId));
      ref.invalidate(currentRelationshipIdProvider);
      ref.invalidate(partnerNameProvider);
      ref.invalidate(relationshipMembersProvider);
    }

    // Busy while the read that failed is being read again: `when` stays on
    // the error until it settles, and a second failure would otherwise look
    // like a button that did nothing.
    Widget error(AsyncValue<Object?> read) =>
        _ErrorScreen(onRetry: retry, busy: read.isLoading);

    return sessionAsync.when(
      // Riverpod keeps the last value while a read is redone: until this
      // screen's first read is in, that is the last visit's game.
      skipLoadingOnRefresh: _sessionSettled,
      skipError: _sessionShown,
      loading: () => const _LoadingScreen(),
      error: (_, __) => error(sessionAsync),
      data: (session) {
        if (session == null) {
          return const _StatusScreen(
            icon: Icons.search_off_rounded,
            title: 'Session not found.',
          );
        }

        final partnerNameAsync = ref.watch(partnerNameProvider);
        final membersAsync = ref.watch(
          relationshipMembersProvider(session.relationshipId),
        );

        return partnerNameAsync.when(
          loading: () => const _LoadingScreen(),
          error: (_, __) => error(partnerNameAsync),
          data: (partnerName) {
            return membersAsync.when(
              loading: () => const _LoadingScreen(),
              error: (_, __) => error(membersAsync),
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
                        if (!context.mounted) {
                          container.invalidate(sessionRead);
                          return;
                        }
                        final left = await Navigator.of(context).maybePop();
                        // Nowhere to go back to: the ended invitation shows
                        // here instead.
                        if (!left) {
                          markTruthOrDareWriteLanded(container, session.id);
                          container.invalidate(sessionRead);
                        }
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
                    onAction: () => Navigator.of(context).maybePop(),
                  );
                }

                final roundsAsync = ref.watch(
                  truthOrDareSessionRoundsProvider(session.id),
                );
                if (!roundsAsync.isLoading) {
                  _roundsSettled = true;
                  if (!roundsAsync.hasError) _roundsShown = true;
                }
                return roundsAsync.when(
                  skipLoadingOnRefresh: _roundsSettled,
                  skipError: _roundsShown,
                  loading: () => const _LoadingScreen(),
                  error: (_, __) => error(roundsAsync),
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

    if (session.status == 'completed' ||
        session.currentRound > session.totalRounds) {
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

  String? _roundAnswer(TruthOrDareRound round) =>
      const TruthOrDareScoringService().roundAnswer(round);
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
      child: _Message(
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
  });

  final String tone;
  final int userTruths;
  final int userDares;
  final int partnerTruths;
  final int partnerDares;
  final Map<String, dynamic> mostInterestingPick;
  final String partnerName;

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
      onTryAnotherGame: () => Navigator.of(context).maybePop(),
      busy: _starting,
    );
  }
}

/// A write from one of the router's own screens failed: what happened, and
/// that the button still works.
const String _notThrough = 'That did not go through. Try again.';

/// Whether the game is still being read again after a write: the router's
/// own screens keep their controls quiet until it is not. A re-read that
/// failed has not settled: only one that brought the game back opens them.
bool _sessionRereading(BuildContext context, String sessionId) {
  final read = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(truthOrDareSessionProvider(sessionId));
  return read.isLoading || read.hasError;
}

/// Above the buttons while a write runs or after one failed: a still ring
/// for a quieter button's write (the primary shows its own), or the
/// failure in plain words.
class _WriteState extends StatelessWidget {
  const _WriteState({required this.working, required this.failed});

  final bool working;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: TruthOrDareRoundFailure(text: _notThrough),
      );
    }
    if (!working) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      // Said once as "Working" when it appears. The ring itself is kept
      // from a screen reader: held still, it would be read as "75%".
      child: Semantics(
        container: true,
        liveRegion: true,
        label: 'Working',
        child: ExcludeSemantics(
          child: Center(
            child: SizedBox.square(
              dimension: 22,
              // Holds still under reduced motion, as the primary's ring does.
              child: CircularProgressIndicator(
                value: reduceMotionOf(context) ? 0.75 : null,
                strokeWidth: 2.5,
                color: TruthOrDarePalette.of(context).ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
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

class _InviteSentScreenState extends State<_InviteSentScreen> {
  bool _busy = false;
  bool _failed = false;

  /// The cancel went through. Until the game has been read again, Cancel
  /// invitation takes no tap: the invitation is already ended.
  bool _written = false;

  @override
  void didUpdateWidget(_InviteSentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drawn again once the game has been read again, and still this
    // screen: the cancel did not take, so the button is the player's again.
    if (_written && !_sessionRereading(context, widget.sessionId)) {
      _written = false;
    }
  }

  Future<void> _cancel() async {
    if (_busy || _written) return;
    // Set before the frame, so a second tap in this one is refused too.
    _busy = true;
    setState(() => _failed = false);
    try {
      await widget.onCancel();
    } catch (_) {
      _busy = false;
      if (mounted) setState(() => _failed = true);
      return;
    }
    _busy = false;
    _written = true;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final partnerName = widget.partnerName;
    final quiet = _busy || _written;
    return TruthOrDareScaffold(
      title: 'Invitation sent',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WriteState(working: quiet, failed: _failed),
          GameSecondaryButton(
            label: 'Cancel invitation',
            onTap: quiet ? null : _cancel,
          ),
        ],
      ),
      child: _Message(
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

class _InvitationDecisionScreenState extends State<_InvitationDecisionScreen> {
  /// The answer being sent; one at a time.
  _InvitationAction? _busy;
  bool _failed = false;

  /// An answer went through. Until the game has been read again, nothing
  /// here takes a tap: Maybe later would end the game just started, and a
  /// second accept would start it over.
  bool _written = false;

  @override
  void didUpdateWidget(_InvitationDecisionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drawn again once the game has been read again, and still the
    // invitation: the buttons are the player's again.
    if (_written && !_sessionRereading(context, widget.sessionId)) {
      _written = false;
    }
  }

  Future<void> _run(
    _InvitationAction action,
    Future<void> Function() write,
  ) async {
    if (_busy != null || _written) return;
    // Set before the frame, so a second tap in this one is refused too.
    _busy = action;
    setState(() => _failed = false);
    try {
      await write();
    } catch (_) {
      _busy = null;
      if (mounted) setState(() => _failed = true);
      return;
    }
    _busy = null;
    _written = true;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tone = widget.tone;
    final isIntimate = tone == 'intimate';
    final partner = GameStrings.partnerLabel(
      widget.partnerName,
      sentenceStart: true,
    );
    final idle = _busy == null && !_written;
    return TruthOrDareScaffold(
      title: 'Game invite',
      tone: tone,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WriteState(
            working: _busy == _InvitationAction.decline,
            failed: _failed,
          ),
          TruthOrDarePrimaryAction(
            label: isIntimate ? 'Yes, I’m in' : 'Let’s play!',
            icon: Icons.play_arrow_rounded,
            // After an answer went through, whichever it was, the primary
            // shows the game is on its way.
            busy: _busy == _InvitationAction.accept || _written,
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
      child: _Message(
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
        label: 'Try again',
        icon: Icons.refresh_rounded,
        busy: busy,
        onPressed: onRetry,
      ),
      child: const _Message(
        icon: Icons.cloud_off_rounded,
        title: 'Something went wrong.',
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
      child: _Message(icon: icon, title: title, message: message),
    );
  }
}

/// An icon on a dark disc, a heading and a line under it, centred in the
/// body. White throughout: the upper body is on the game's red, where the
/// muted ink would not read.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.message,
    this.below,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: palette.panel,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 34, color: palette.ink),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(
            color: palette.ink,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 10),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: palette.ink,
              height: 1.4,
            ),
          ),
        ],
        if (below != null) ...[const SizedBox(height: 28), below!],
      ],
    );
  }
}
