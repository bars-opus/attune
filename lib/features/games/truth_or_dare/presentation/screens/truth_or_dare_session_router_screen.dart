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
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TruthOrDareSessionRouterScreen extends ConsumerWidget {
  const TruthOrDareSessionRouterScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Refreshes what this screen reads whenever the partner acts. Without
    // it, a player waiting on their turn saw nothing until they tapped
    // something — which in a turn-based game is most of the time.
    ref.listen(gameSessionLiveProvider(sessionId), (_, _) {
      ref.invalidate(truthOrDareSessionProvider(sessionId));
      ref.invalidate(truthOrDareSessionRoundsProvider(sessionId));
    });
    ref.watch(gameSessionLiveProvider(sessionId));

    final sessionAsync = ref.watch(truthOrDareSessionProvider(sessionId));
    final userId = ref.watch(currentUserIdProvider);

    if (userId == null) {
      return const _StatusScreen(
        icon: Icons.lock_outline_rounded,
        title: 'Please sign in to continue.',
      );
    }

    return sessionAsync.when(
      loading: () => const _LoadingScreen(),
      error: (_, __) => const _ErrorScreen(),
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
          error: (_, __) => const _ErrorScreen(),
          data: (partnerName) {
            return membersAsync.when(
              loading: () => const _LoadingScreen(),
              error: (_, __) => const _ErrorScreen(),
              data: (members) {
                final isPartnerA = userId == members.userA;
                final isInitiator = userId == session.initiatorId;
                // The stand-in the embedded screens are still handed: they
                // show it as it is until Tasks 5 and 6 move them onto
                // GameStrings.partnerLabel, and the literal goes then. The
                // router's own screens below already show "your partner".
                final resolvedPartnerName = partnerName ?? 'Partner';

                if (session.status == 'invited') {
                  if (isInitiator) {
                    return _InviteSentScreen(
                      partnerName: resolvedPartnerName,
                      onCancel: () async {
                        await ref.read(
                          abandonTruthOrDareSessionProvider(session.id).future,
                        );
                        if (!context.mounted) return;
                        context.pushReplacementNamed('truthOrDareGame');
                      },
                    );
                  }

                  return _InvitationDecisionScreen(
                    partnerName: resolvedPartnerName,
                    tone: session.tone,
                    onAccept: () async {
                      await ref.read(
                        acceptTruthOrDareSessionProvider((
                          sessionId: session.id,
                          intimateConsent: session.tone == 'intimate',
                          fallbackTone: null,
                        )).future,
                      );
                      ref.invalidate(truthOrDareSessionProvider(session.id));
                    },
                    onDecline: () async {
                      if (session.tone == 'intimate') {
                        await ref.read(
                          acceptTruthOrDareSessionProvider((
                            sessionId: session.id,
                            intimateConsent: false,
                            fallbackTone: 'spicy',
                          )).future,
                        );
                      } else {
                        await ref.read(
                          abandonTruthOrDareSessionProvider(session.id).future,
                        );
                      }
                      ref.invalidate(truthOrDareSessionProvider(session.id));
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
                    onAction: () {
                      context.pushReplacementNamed('truthOrDareGame');
                    },
                  );
                }

                final roundsAsync = ref.watch(
                  truthOrDareSessionRoundsProvider(session.id),
                );
                return roundsAsync.when(
                  loading: () => const _LoadingScreen(),
                  error: (_, __) => const _ErrorScreen(),
                  data:
                      (rounds) => _buildActiveFlow(
                        context: context,
                        ref: ref,
                        session: session,
                        rounds: rounds,
                        members: members,
                        currentUserId: userId,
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
      return TruthOrDareEndScreen(
        userTruths: isPartnerA ? truthsForA : truthsForB,
        userDares: isPartnerA ? daresForA : daresForB,
        partnerTruths: isPartnerA ? truthsForB : truthsForA,
        partnerDares: isPartnerA ? daresForB : daresForA,
        mostInterestingPick: _buildMostInterestingPick(rounds),
        tone: session.tone,
        partnerName: partnerName,
        onPlayAgain: () {
          context.pushReplacementNamed('truthOrDareToneSelector');
        },
        onTryAnotherGame: () {
          context.pushReplacementNamed('truthOrDareGame');
        },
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

      return TruthOrDareRoundResultScreen(
        questionType: currentRound.questionType,
        questionText: currentRound.questionText,
        partnerName: partnerName,
        // Passed for both kinds now: a dare stores 'completed', which the
        // result screen renders as "They did it." Nulling it here meant a
        // finished dare read as "they kept this one to themselves".
        answerText: answerText,
        roundNumber: currentRound.roundNumber,
        totalRounds: session.totalRounds,
        tone: session.tone,
        onNext: () async {
          final nextRound = currentRound!.roundNumber + 1;
          await ref.read(
            advanceTruthOrDareSessionProvider((
              sessionId: session.id,
              nextRound:
                  nextRound > session.totalRounds
                      ? session.totalRounds + 1
                      : nextRound,
              isCompleted: currentRound.roundNumber >= session.totalRounds,
            )).future,
          );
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

class _InviteSentScreen extends StatelessWidget {
  const _InviteSentScreen({required this.partnerName, required this.onCancel});

  final String partnerName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return TruthOrDareScaffold(
      title: 'Invitation sent',
      bottom: SizedBox(
        width: double.infinity,
        child: GameSecondaryButton(
          label: 'Cancel invitation',
          onTap: onCancel,
        ),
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

class _InvitationDecisionScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isIntimate = tone == 'intimate';
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    return TruthOrDareScaffold(
      title: 'Game invite',
      tone: tone,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TruthOrDarePrimaryAction(
            label: isIntimate ? 'Yes, I’m in' : 'Let’s play!',
            icon: Icons.play_arrow_rounded,
            onPressed: () async => onAccept(),
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label:
                isIntimate ? 'Decline — play at Spicy instead' : 'Maybe later',
            onTap: () async => onDecline(),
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

/// A read that failed, in plain words: what the player can do, never the
/// exception.
class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen();

  @override
  Widget build(BuildContext context) {
    return const _StatusScreen(
      icon: Icons.cloud_off_rounded,
      title: 'Something went wrong. Go back and try again.',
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
