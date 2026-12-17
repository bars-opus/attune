import 'package:attune/features/games/this_or_that/domain/this_or_that_tones.dart';
import 'dart:async';

import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/domain/services/scoring_service.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/answer_flow_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/end_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_reel.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/waiting_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/start_this_or_that.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ThisOrThatSessionRouterScreen extends ConsumerStatefulWidget {
  const ThisOrThatSessionRouterScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ThisOrThatSessionRouterScreen> createState() =>
      _ThisOrThatSessionRouterScreenState();
}

class _ThisOrThatSessionRouterScreenState
    extends ConsumerState<ThisOrThatSessionRouterScreen> {
  String get sessionId => widget.sessionId;

  /// The session, and the rounds, have been read since this screen opened:
  /// until then a read in flight is the loading screen, not the last read.
  bool _sessionSettled = false;
  bool _roundsSettled = false;

  /// Whether this route saw the game before it finished: the end celebrates
  /// once, and only then. One per session and account.
  GameEndWitness _witness = GameEndWitness();
  String? _witnessFor;

  /// The reveal reel on this route: started (it plays to its end even once
  /// the server has it seen) and finished (the end screen follows).
  bool _reelStarted = false;
  bool _reelFinished = false;
  bool _markedSeen = false;

  /// A lock-in is under way: the answer flow stays until its tick has
  /// played on the review (owner 2026-12-14), even once the read says
  /// locked in or finished. Let go after [_holdLimit] whatever happens, so
  /// the game can never stick on the review.
  bool _holding = false;
  Timer? _holdTimer;
  static const Duration _holdLimit = Duration(seconds: 12);

  void _hold(bool on) {
    _holdTimer?.cancel();
    _holdTimer = null;
    if (!mounted) return;
    if (on) {
      _holding = true;
      _holdTimer = Timer(_holdLimit, () => _hold(false));
    } else if (_holding) {
      setState(() => _holding = false);
    }
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  GameEndWitness _witnessOf(String userId) {
    final key = '$sessionId:$userId';
    if (_witnessFor != key) {
      _witnessFor = key;
      _witness = GameEndWitness();
    }
    return _witness;
  }

  @override
  void initState() {
    super.initState();
    // Both reads are kept for the app run, and the live update only reaches
    // a screen that is there: opened again, the game is read again, or the
    // player meets where it stood when they left. Through the container:
    // the screen's own ref cannot be used before initState has finished.
    final container = ProviderScope.containerOf(context, listen: false);
    container.invalidate(sessionProvider(sessionId));
    container.invalidate(sessionRoundsProvider(sessionId));
    container.invalidate(thisOrThatPlayStateProvider(sessionId));
  }

  @override
  Widget build(BuildContext context) {
    // Refreshes what this screen reads whenever the partner acts. Without
    // it, a player waiting on their turn saw nothing until they tapped
    // something — which in a turn-based game is most of the time.
    ref.listen(gameSessionLiveProvider(sessionId), (_, _) {
      ref.invalidate(sessionProvider(sessionId));
      ref.invalidate(sessionRoundsProvider(sessionId));
      ref.invalidate(thisOrThatPlayStateProvider(sessionId));
    });
    ref.watch(gameSessionLiveProvider(sessionId));

    final sessionAsync = ref.watch(sessionProvider(sessionId));
    if (!sessionAsync.isLoading) _sessionSettled = true;
    final userId = ref.watch(currentUserIdProvider);

    final l = AppLocalizations.of(context)!;
    if (userId == null) {
      return _GameStatusScreen(
        title: l.games_thisOrThat_signInTitle,
        message: l.games_thisOrThat_signInBody,
        icon: Icons.lock_outline_rounded,
      );
    }

    return sessionAsync.when(
      // Riverpod keeps the last value while a read is redone: until this
      // screen's first read is in, that is the last visit's game.
      skipLoadingOnRefresh: _sessionSettled,
      loading: () => const _GameLoadingScreen(),
      error:
          (_, __) => _GameStatusScreen(
            title: l.games_thisOrThat_loadFailedTitle,
            message: l.games_thisOrThat_loadFailedBody,
            icon: Icons.cloud_off_rounded,
            actionLabel: l.games_thisOrThat_tryAgain,
            onAction: () => ref.invalidate(sessionProvider(sessionId)),
          ),
      data: (session) {
        _witnessOf(userId).note(finished: session?.status == 'completed');
        if (session == null) {
          return _GameStatusScreen(
            title: l.games_thisOrThat_endedTitle,
            message: l.games_thisOrThat_endedBody,
            icon: Icons.hourglass_disabled_rounded,
            actionLabel: l.games_thisOrThat_backToGames,
            // The hub: under the game, or in its place.
            onAction: () => backToGames(context),
          );
        }

        final partnerNameAsync = ref.watch(partnerNameProvider);
        final membersAsync = ref.watch(
          relationshipMembersProvider(session.relationshipId),
        );

        return partnerNameAsync.when(
          loading: () => const _GameLoadingScreen(),
          error:
              (_, __) => _GameStatusScreen(
                title: l.games_thisOrThat_partnerNotFoundTitle,
                message: l.games_thisOrThat_partnerNotFoundBody,
                icon: Icons.people_outline_rounded,
                actionLabel: l.games_thisOrThat_tryAgain,
                onAction: () => ref.invalidate(partnerNameProvider),
              ),
          data: (partnerName) {
            return membersAsync.when(
              loading: () => const _GameLoadingScreen(),
              error:
                  (_, __) => _GameStatusScreen(
                    title: l.games_thisOrThat_outOfReachTitle,
                    message: l.games_thisOrThat_outOfReachBody,
                    icon: Icons.link_off_rounded,
                    actionLabel: l.games_thisOrThat_tryAgain,
                    onAction:
                        () => ref.invalidate(
                          relationshipMembersProvider(session.relationshipId),
                        ),
                  ),
              data: (members) {
                final isPartnerA = userId == members.userA;
                final isInitiator = userId == session.initiatorId;
                final resolvedPartnerName = partnerName ?? 'Partner';

                if (session.status == 'invited') {
                  if (isInitiator) {
                    return _InviteSentScreen(
                      partnerName: resolvedPartnerName,
                      onCancel: () async {
                        ref.invalidate(abandonSessionProvider(session.id));
                        await ref.read(
                          abandonSessionProvider(session.id).future,
                        );
                        if (!context.mounted) return;
                        leaveGameScreen(context);
                      },
                    );
                  }

                  return _InvitationDecisionScreen(
                    partnerName: resolvedPartnerName,
                    tone: session.tone,
                    onAccept: () async {
                      final request = (
                        sessionId: session.id,
                        intimateConsent: session.tone == 'intimate',
                        fallbackTone: null as String?,
                      );
                      ref.invalidate(acceptThisOrThatSessionProvider(request));
                      await ref.read(
                        acceptThisOrThatSessionProvider(request).future,
                      );
                      ref.invalidate(sessionProvider(session.id));
                    },
                    onDecline: () async {
                      if (session.tone == 'intimate') {
                        final request = (
                          sessionId: session.id,
                          intimateConsent: false,
                          fallbackTone: 'spicy' as String?,
                        );
                        ref.invalidate(
                          acceptThisOrThatSessionProvider(request),
                        );
                        await ref.read(
                          acceptThisOrThatSessionProvider(request).future,
                        );
                      } else {
                        ref.invalidate(abandonSessionProvider(session.id));
                        await ref.read(
                          abandonSessionProvider(session.id).future,
                        );
                      }
                      ref.invalidate(sessionProvider(session.id));
                    },
                  );
                }

                if (session.status == 'abandoned') {
                  return _GameStatusScreen(
                    title: l.games_thisOrThat_roundEndedTitle,
                    message: l.games_thisOrThat_roundEndedBody,
                    icon: Icons.hourglass_disabled_rounded,
                    actionLabel: l.games_thisOrThat_backToGames,
                    onAction: () => backToGames(context),
                  );
                }

                final roundsAsync = ref.watch(
                  sessionRoundsProvider(session.id),
                );
                if (!roundsAsync.isLoading) _roundsSettled = true;
                return roundsAsync.when(
                  skipLoadingOnRefresh: _roundsSettled,
                  loading: () => const _GameLoadingScreen(),
                  error:
                      (_, __) => _GameStatusScreen(
                        title: l.games_thisOrThat_roundsSyncTitle,
                        message: l.games_thisOrThat_roundsSyncBody,
                        icon: Icons.sync_problem_rounded,
                        actionLabel: l.games_thisOrThat_tryAgain,
                        onAction:
                            () => ref.invalidate(
                              sessionRoundsProvider(session.id),
                            ),
                      ),
                  data: (rounds) {
                    final playAsync = ref.watch(
                      thisOrThatPlayStateProvider(session.id),
                    );
                    return playAsync.when(
                      skipLoadingOnRefresh: true,
                      loading: () => const _GameLoadingScreen(),
                      error:
                          (_, __) => _GameStatusScreen(
                            title: l.games_thisOrThat_roundsSyncTitle,
                            message: l.games_thisOrThat_roundsSyncBody,
                            icon: Icons.sync_problem_rounded,
                            actionLabel: l.games_thisOrThat_tryAgain,
                            onAction:
                                () => ref.invalidate(
                                  thisOrThatPlayStateProvider(session.id),
                                ),
                          ),
                      data:
                          (playState) => _buildActiveFlow(
                            context: context,
                            ref: ref,
                            session: session,
                            rounds: rounds,
                            playState: playState,
                            isPartnerA: isPartnerA,
                            partnerName: resolvedPartnerName,
                          ),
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

  /// All at once (owner 2026-12-13): answering until the player locks in,
  /// then waiting for the partner; once both are in, the reveal reel the
  /// first time it is opened (on any phone), then the end.
  Widget _buildActiveFlow({
    required BuildContext context,
    required WidgetRef ref,
    required ThisOrThatSession session,
    required List<GameRound> rounds,
    required ThisOrThatPlayState? playState,
    required bool isPartnerA,
    required String partnerName,
  }) {
    if (rounds.isEmpty) {
      return const _GameLoadingScreen();
    }

    final answering = ThisOrThatAnswerFlow(
      key: ValueKey('tot-answer-flow-${session.id}'),
      sessionId: session.id,
      rounds: rounds,
      isPartnerA: isPartnerA,
      tone: session.tone,
      partnerName: partnerName,
      playState: playState,
      onHold: _hold,
    );
    if (_holding) return answering;

    if (session.status == 'completed') {
      final showReel =
          !_reelFinished &&
          (_reelStarted || !(playState?.revealSeen ?? false));
      if (showReel) {
        _reelStarted = true;
        _markRevealSeen(ref, session.id);
        return ThisOrThatRevealReel(
          rounds: rounds,
          isPartnerA: isPartnerA,
          partnerName: partnerName,
          celebrate: true,
          onFinished: () {
            // The end celebrates once, after the reel: a witness that has
            // seen the game unfinished, then finished.
            _witness =
                GameEndWitness()
                  ..note(finished: false)
                  ..note(finished: true);
            setState(() => _reelFinished = true);
          },
        );
      }
      final matchCount =
          rounds
              .where(
                (round) =>
                    round.bothAnswered &&
                    round.answerA != null &&
                    round.answerA == round.answerB,
              )
              .length;
      return _FinishedGame(
        tone: session.tone,
        matchCount: matchCount,
        totalRounds: session.totalRounds,
        mostInterestingPick: _buildInterestingPick(
          ref.read(scoringServiceProvider),
          rounds,
          isPartnerA,
        ),
        witness: _witness,
        sessionId: session.id,
      );
    }

    if (playState?.iLockedIn ?? false) {
      return WaitingScreen(
        sessionId: session.id,
        totalRounds: session.totalRounds,
        partnerName: partnerName,
        lockedAt: playState?.myLockedAt,
      );
    }

    return answering;
  }

  /// Once per route; a failure is let go (the reel shows again next time,
  /// without harm).
  void _markRevealSeen(WidgetRef ref, String id) {
    if (_markedSeen) return;
    _markedSeen = true;
    final repository = ref.read(thisOrThatRepositoryProvider);
    // Future.sync: a throw before the call's future exists is let go too,
    // never raised in the middle of a build.
    Future<bool>.sync(
      () => repository.markRevealSeen(id),
    ).then<void>((_) {}, onError: (_) {});
  }

  Map<String, dynamic> _buildInterestingPick(
    ScoringService scoringService,
    List<GameRound> rounds,
    bool isPartnerA,
  ) {
    final l = AppLocalizations.of(context)!;
    final mappedRounds =
        rounds
            .map(
              (round) => {
                'question_text': round.displayQuestionTextIn(l),
                // The viewer's side, then the partner's, like the texts
                // below: the end screen colours each pick by its side.
                // The scoring compares them, which does not mind the order.
                'answer_a': isPartnerA ? round.answerA : round.answerB,
                'answer_b': isPartnerA ? round.answerB : round.answerA,
                'answer_a_text':
                    isPartnerA
                        ? (round.answerAText ?? '')
                        : (round.answerBText ?? ''),
                'answer_b_text':
                    isPartnerA
                        ? (round.answerBText ?? '')
                        : (round.answerAText ?? ''),
                'answer_a_emoji':
                    (isPartnerA ? round.answerA : round.answerB) == 'a'
                        ? (round.emojiA ?? '')
                        : (round.emojiB ?? ''),
                'answer_b_emoji':
                    (isPartnerA ? round.answerB : round.answerA) == 'a'
                        ? (round.emojiA ?? '')
                        : (round.emojiB ?? ''),
                'is_interesting': round.isInteresting,
              },
            )
            .toList();

    return mappedRounds.isEmpty
        ? <String, dynamic>{}
        : scoringService.getMostInterestingPick(mappedRounds);
  }
}

/// The end of a finished game, and Play again: a new game in the same
/// tone, in this screen's place.
class _FinishedGame extends ConsumerStatefulWidget {
  const _FinishedGame({
    required this.tone,
    required this.matchCount,
    required this.totalRounds,
    required this.mostInterestingPick,
    required this.witness,
    required this.sessionId,
  });

  final String tone;
  final int matchCount;
  final int totalRounds;
  final Map<String, dynamic> mostInterestingPick;
  final GameEndWitness witness;

  /// The finished game: its result is on screen.
  final String sessionId;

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
      final id = await startThisOrThat(context, ref, tone: widget.tone);
      if (id == null || !mounted) return;
      opened = true;
      context.pushReplacementNamed('thisOrThatSessionRouter', extra: id);
    } finally {
      // Kept once the new game is opening: this screen is on its way out.
      if (!opened && mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return EndScreen(
      matchCount: widget.matchCount,
      totalRounds: widget.totalRounds,
      mostInterestingPick: widget.mostInterestingPick,
      onPlayAgain: _playAgain,
      onTryAnotherGame: () => backToGames(context),
      busy: _starting,
      witness: widget.witness,
      sessionId: widget.sessionId,
    );
  }
}

class _InviteSentScreen extends StatefulWidget {
  const _InviteSentScreen({required this.partnerName, required this.onCancel});

  final String partnerName;
  final Future<void> Function() onCancel;

  @override
  State<_InviteSentScreen> createState() => _InviteSentScreenState();
}

class _InviteSentScreenState extends State<_InviteSentScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onCancel();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context)!.games_thisOrThat_cancelFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final partner = thisOrThatPartnerLabel(
      l,
      widget.partnerName,
      sentenceStart: true,
    );
    return GameInviteScreen(
      definition: thisOrThatGame,
      status: l.games_thisOrThat_invitationSent,
      heading: l.games_thisOrThat_partnerHasMove(partner),
      message: l.games_thisOrThat_inviteSentBody,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: _busy,
            failed: _error != null,
            failureText: _error ?? '',
          ),
          GameSecondaryButton(
            label: l.games_thisOrThat_cancelInvitation,
            onTap: _busy ? null : _cancel,
          ),
        ],
      ),
    );
  }
}

class _InvitationDecisionScreen extends StatefulWidget {
  const _InvitationDecisionScreen({
    required this.partnerName,
    required this.tone,
    required this.onAccept,
    required this.onDecline,
  });

  final String partnerName;
  final String tone;
  final Future<void> Function() onAccept;
  final Future<void> Function() onDecline;

  @override
  State<_InvitationDecisionScreen> createState() =>
      _InvitationDecisionScreenState();
}

class _InvitationDecisionScreenState extends State<_InvitationDecisionScreen> {
  _InvitationAction? _busyAction;
  String? _error;

  Future<void> _run(
    _InvitationAction actionType,
    Future<void> Function() action,
  ) async {
    if (_busyAction != null) return;
    setState(() {
      _busyAction = actionType;
      _error = null;
    });
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busyAction = null;
        _error = AppLocalizations.of(context)!.games_thisOrThat_notGoneThrough;
      });
    } finally {
      if (mounted && _busyAction != null) {
        setState(() => _busyAction = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final partner = thisOrThatPartnerLabel(
      l,
      widget.partnerName,
      sentenceStart: true,
    );
    final isIntimate = widget.tone == 'intimate';
    final toneLabel = thisOrThatToneName(l, widget.tone);
    final idle = _busyAction == null;
    return GameInviteScreen(
      definition: thisOrThatGame,
      status: l.games_thisOrThat_waitingForYou,
      heading: l.games_thisOrThat_pickedGameForYou(partner),
      message: isIntimate ? null : l.games_thisOrThat_inviteBody,
      facts: [
        (
          icon:
              isIntimate
                  ? Icons.nights_stay_rounded
                  : Icons.local_fire_department_rounded,
          label: l.games_thisOrThat_moodFact(toneLabel),
        ),
        (icon: Icons.schedule_rounded, label: l.games_thisOrThat_minutesFact),
      ],
      note: isIntimate ? l.games_thisOrThat_intimateNote : null,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: _busyAction == _InvitationAction.decline,
            failed: _error != null,
            failureText: _error ?? '',
          ),
          GamePrimaryButton(
            label:
                isIntimate
                    ? l.games_thisOrThat_iAmIn
                    : l.games_thisOrThat_letsPlay,
            icon: Icons.play_arrow_rounded,
            busy: _busyAction == _InvitationAction.accept,
            onTap:
                idle
                    ? () => _run(_InvitationAction.accept, widget.onAccept)
                    : null,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label:
                isIntimate
                    ? l.games_thisOrThat_playAtSpicy
                    : l.games_thisOrThat_maybeLater,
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

enum _InvitationAction { accept, decline }

class _GameLoadingScreen extends StatelessWidget {
  const _GameLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    return ThisOrThatGameScaffold(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ThisOrThatWaitingMark(size: 108),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.games_thisOrThat_settingCards,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameStatusScreen extends StatelessWidget {
  const _GameStatusScreen({
    required this.title,
    required this.message,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    return ThisOrThatGameScaffold(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: palette.thatColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, size: 34, color: palette.thatColor),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: palette.mutedInk,
              height: 1.4,
              letterSpacing: 0,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: 220,
              child: ThisOrThatPrimaryAction(
                label: actionLabel!,
                onPressed: onAction,
                icon: Icons.refresh_rounded,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
