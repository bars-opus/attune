import 'dart:async';

import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/games/invites/services/game_invite_service.dart';
import 'package:attune/features/games/invites/state/game_invite_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/mirror/presentation/screens/mirror_judge_screen.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/session_games/data/repositories/session_game_repository.dart';
import 'package:attune/features/games/session_games/domain/session_game_flow_state.dart';
import 'package:attune/features/games/session_games/presentation/providers/session_game_flow_provider.dart';
import 'package:attune/features/games/session_games/presentation/screens/session_game_end_screen.dart';
import 'package:attune/features/games/session_games/presentation/screens/session_game_reveal_screen.dart';
import 'package:attune/features/games/session_games/presentation/screens/session_game_router_screen.dart';
import 'package:attune/features/games/session_games/presentation/screens/session_game_waiting_screen.dart';
import 'package:attune/features/relationships/data/relationship_lifecycle_service.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/session_games/presentation/widgets/session_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Renders whichever stage the flow controller is in, starting the
/// session on first build.
///
/// One scaffold for all three games: they share waiting, reveal and end,
/// and differ only in how an answer is captured (handled by
/// SessionGameRouterScreen) and whether a judge step exists (Mirror
/// only).
///
/// A ConsumerStatefulWidget rather than a ConsumerWidget: start() must
/// run exactly once per session, and nothing else in this widget's
/// build() is a safe place to trigger it — build() reruns on every
/// provider change, and calling start() from within it would re-create
/// the session on every rebuild.
class SessionGameFlowScaffold extends ConsumerStatefulWidget {
  const SessionGameFlowScaffold({super.key, required this.gameType});

  final String gameType;

  @override
  ConsumerState<SessionGameFlowScaffold> createState() =>
      _SessionGameFlowScaffoldState();
}

class _SessionGameFlowScaffoldState
    extends ConsumerState<SessionGameFlowScaffold> {
  bool _starting = false;

  /// Set when there is no relationship/user to start a session with — a
  /// signed-out or unpaired user reaching this route. Distinct from
  /// "still starting": that case must keep spinning; this one must
  /// stop and show the generic message, or the user spins forever.
  bool _unavailable = false;

  /// Set when this player has an invitation OUT for this game that the
  /// partner has not answered. Opening it must not start the game --
  /// accepting your own invitation would play both sides of it -- so the
  /// screen says what is actually true and offers to withdraw.
  String? _awaitingReplyToSessionId;

  @override
  void initState() {
    super.initState();
    // Cannot touch a provider synchronously during initState; scheduling
    // via addPostFrameCallback defers it to just after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  Future<void> _maybeStart() async {
    if (_starting || !mounted) return;
    _starting = true; // guards a double-start if the widget rebuilds

    final userId = ref.read(currentUserProvider)?.id;
    final relationshipId = await ref.read(activeRelationshipIdProvider.future);
    if (!mounted) return;

    if (userId == null || relationshipId == null) {
      setState(() => _unavailable = true);
      return;
    }

    final repository = ref.read(sessionGameRepositoryProvider);

    // An invitation this player sent and the partner has not answered.
    // Starting here would accept it on their behalf.
    final pending = await repository.pendingInvite(
      relationshipId: relationshipId,
      gameType: widget.gameType,
    );
    if (!mounted) return;
    if (pending != null && pending.initiatorId == userId) {
      setState(() => _awaitingReplyToSessionId = pending.sessionId);
      return;
    }

    final partnerId = await repository.getPartnerId(relationshipId, userId);
    if (!mounted) return;

    await ref
        .read(sessionGameFlowProvider.notifier)
        .start(
          gameType: widget.gameType,
          relationshipId: relationshipId,
          userId: userId,
          // Sourced from the authenticated relationship row, never from
          // the caller — start()'s own contract requires the real
          // partner, because nothing downstream validates it.
          partnerId: partnerId,
        );
  }

  /// Withdraws an invitation the partner has not answered, and leaves.
  Future<void> _withdrawInvite(String sessionId) async {
    try {
      await ref.read(gameInviteGatewayProvider).decline(sessionId);
    } on GameInviteApiError catch (_) {
      // Nothing useful to say here: the invitation is either gone
      // already or the partner just answered it, and both mean this
      // screen has nothing left to do.
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  /// Confirms, then abandons the session so the couple can start again.
  ///
  /// Confirmed rather than immediate: leaving cannot be undone, and a
  /// mis-tap would end a round they are partway through.
  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.games_session_leaveTitle),
            content: Text(AppLocalizations.of(context)!.games_session_leaveBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(GameText.stay(AppLocalizations.of(context)!)),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(AppLocalizations.of(context)!.games_session_leave),
              ),
            ],
          ),
    );
    if (leave != true || !mounted) return;

    final sessionId = ref.read(sessionGameFlowProvider.notifier).sessionId;
    if (sessionId != null) {
      try {
        await ref.read(sessionGameRepositoryProvider).abandonSession(sessionId);
      } catch (_) {
        // Leaving is best-effort: the seven-day sweep is the backstop, and
        // a failure here must not trap the user on this screen.
      }
    }
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_unavailable) {
      return Scaffold(body: Center(child: Text(l.games_session_startError)));
    }

    // Your own invitation, still unanswered. Says so plainly rather than
    // starting the game: this player has already done their part, and
    // the only thing left to decide here is whether to withdraw it.
    final awaiting = _awaitingReplyToSessionId;
    if (awaiting != null) {
      return _AwaitingReply(
        gameType: widget.gameType,
        onWithdraw: () => unawaited(_withdrawInvite(awaiting)),
      );
    }

    final async = ref.watch(sessionGameFlowProvider);
    final notifier = ref.read(sessionGameFlowProvider.notifier);

    final palette = SessionGamePalette.of(context, gameType: widget.gameType);

    // Provided once at the top so every screen in the flow -- question,
    // waiting, reveal, end -- gets this game's accent without being
    // handed it. A screen that had to forward it would eventually forget
    // and render another game's colour.
    return SessionGameTypeScope(
      gameType: widget.gameType,
      child: Scaffold(
        backgroundColor: palette.canvas,
        appBar: AppBar(
          actions: [
            // The escape hatch. createSession hands back any 'invited' or
            // 'active' session, so a half-finished round made the game
            // unreachable until the seven-day sweep caught it — with no way
            // for the couple to start over.
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: l.games_session_leaveTooltip,
              onPressed: _confirmLeave,
            ),
          ],
        ),
        body: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, _) => Center(
                // Never render the raw error: it can carry row contents.
                child: Text(l.games_session_startError),
              ),
          data: (flow) {
            final question = notifier.currentQuestion;
            if (question == null) {
              // Either the relationship/user is still resolving, or
              // start() is in flight. _unavailable (checked above) is
              // what stops this from spinning forever in the one case
              // where nothing will ever arrive.
              return const Center(child: CircularProgressIndicator());
            }

            switch (flow.stage) {
              case SessionGameStage.question:
                return SessionGameRouterScreen(
                  question: question,
                  onSubmit: (answer) {
                    // Committing an answer is the one irreversible act in
                    // a round, and it happened in silence.
                    ref.read(soundServiceProvider).play(AppSound.gameTap);
                    ref.read(hapticsProvider).selection();
                    notifier.submit(answer);
                  },
                  isSubject: flow.isSubject,
                );
              case SessionGameStage.waiting:
                return SessionGameWaitingScreen(
                  roundId: notifier.currentRoundId!,
                  onRevealed: notifier.onRevealed,
                  // Session games are asynchronous -- a partner may answer
                  // in an hour -- so the player returns to the chat and the
                  // game card carries the state from there. The answer is
                  // already saved; reopening the game resumes at the first
                  // unanswered round.
                  onLeaveToChat: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                  // Same repository the rest of the flow uses, so an
                  // override in tests reaches the poll too rather than
                  // letting it fall back to a live client.
                  repository: ref.read(sessionGameRepositoryProvider),
                );
              case SessionGameStage.reveal:
                return _RevealStage(notifier: notifier);
              case SessionGameStage.judge:
                return _JudgeStage(notifier: notifier);
              case SessionGameStage.end:
                return _EndStage(notifier: notifier, gameType: flow.gameType);
            }
          },
        ),
      ),
    );
  }
}

/// Fetches the revealed round through the gated RPC and hands it to
/// [SessionGameRevealScreen].
///
/// Also resolves which answer slot is the viewer's own: answer_a and
/// answer_b are assigned by `relationships.user_a`/`user_b`, not by who
/// is asking, so that must come from the server rather than being
/// guessed client-side.
class _RevealStage extends ConsumerWidget {
  const _RevealStage({required this.notifier});

  final SessionGameFlowNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roundId = notifier.currentRoundId;
    final relationshipId = notifier.relationshipId;
    if (roundId == null || relationshipId == null) {
      return Center(
        child: Text(AppLocalizations.of(context)!.games_session_startError),
      );
    }

    final repository = ref.read(sessionGameRepositoryProvider);

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        repository.fetchRevealedRound(roundId),
        repository.isUserA(relationshipId),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          // Never render the raw error: it can carry row contents.
          return Center(
            child: Text(AppLocalizations.of(context)!.games_session_startError),
          );
        }

        final round = snapshot.data![0] as RevealedRound;
        final yourAnswerIsA = snapshot.data![1] as bool;

        // The reveal gate: this stage must only render once both
        // partners have answered (§8.4). A poll landing here early
        // (or a stale build) waits rather than showing a half-empty
        // comparison.
        if (!round.bothAnswered) {
          return const Center(child: CircularProgressIndicator());
        }

        return SessionGameRevealScreen(
          round: round,
          yourAnswerIsA: yourAnswerIsA,
          // advance() reads stageAfterReveal() itself: Mirror's subject
          // lands on the judge step, everyone else proceeds to the next
          // round or the end.
          onNext: notifier.advance,
        );
      },
    );
  }
}

/// Fetches the subject's truth and the revealed round, then hands them
/// to [MirrorJudgeScreen].
///
/// Mirror-only, and only the round's subject ever reaches this stage
/// (§8.4) — the flow controller enforces that in stageAfterReveal.
class _JudgeStage extends ConsumerWidget {
  const _JudgeStage({required this.notifier});

  final SessionGameFlowNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roundId = notifier.currentRoundId;
    if (roundId == null) {
      return Center(
        child: Text(AppLocalizations.of(context)!.games_session_startError),
      );
    }

    final repository = ref.read(sessionGameRepositoryProvider);

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        repository.fetchMirrorTruth(roundId),
        repository.fetchRevealedRound(roundId),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          // Never render the raw error: it can carry row contents.
          return Center(
            child: Text(AppLocalizations.of(context)!.games_session_startError),
          );
        }

        final truth = snapshot.data![0] as String?;
        final round = snapshot.data![1] as RevealedRound;

        // The subject's own guess-facing slot is always empty (their
        // text went to mirror_round_truth, not answer_a/answer_b), so
        // the partner's guess is whichever slot is non-null.
        final theirGuess = round.answerA ?? round.answerB ?? '';

        return MirrorJudgeScreen(
          partnerName: partnerNameOr(
            ref,
            fallback: AppLocalizations.of(context)!.games_session_partner,
          ),
          yourTruth: truth ?? '',
          theirGuess: theirGuess,
          onJudge: notifier.judge,
        );
      },
    );
  }
}

/// Fetches the viewer's own Mirror score, if any, and hands it to
/// [SessionGameEndScreen].
///
/// Only Mirror has a score to show — Sliding Scale and Scenario pass
/// nulls straight through, matching SessionGameEndScreen's existing
/// "Mirror only" contract. The session id is used, never the round id:
/// finalise_mirror_scores writes one row per (session_id, user_id).
class _EndStage extends ConsumerWidget {
  const _EndStage({required this.notifier, required this.gameType});

  final SessionGameFlowNotifier notifier;
  final String gameType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (gameType != 'mirror') {
      return SessionGameEndScreen(onDone: () => Navigator.of(context).pop());
    }

    final sessionId = notifier.sessionId;
    if (sessionId == null) {
      return SessionGameEndScreen(onDone: () => Navigator.of(context).pop());
    }

    final repository = ref.read(sessionGameRepositoryProvider);

    return FutureBuilder<int?>(
      future: repository.fetchMirrorScore(sessionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        return SessionGameEndScreen(
          onDone: () => Navigator.of(context).pop(),
          yourScore: snapshot.data,
          // Four, not eight: the subject alternates across 8 rounds, so
          // each partner guesses only 4 of them.
          totalRounds: snapshot.data != null ? 4 : null,
        );
      },
    );
  }
}

/// An invitation this player sent, waiting on the partner.
///
/// A screen rather than a spinner: nothing is loading, and there is no
/// clock. The session games are asynchronous, so the honest thing to say
/// is that the ball is in the other court -- and the only useful action
/// is taking the invitation back.
class _AwaitingReply extends StatelessWidget {
  const _AwaitingReply({required this.gameType, required this.onWithdraw});

  final String gameType;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(GameText.gameName(l, gameType))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l.games_session_invitationSent,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.games_session_invitationNoRush,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              OutlinedButton(
                onPressed: onWithdraw,
                child: Text(l.games_session_cancelInvitation),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
