import 'package:attune/features/games/this_or_that/domain/this_or_that_tones.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionProvider(sessionId));
    final l = AppLocalizations.of(context)!;

    return sessionAsync.when(
      loading: () => const _RecapLoadingScreen(),
      error:
          (_, __) => _RecapStatusScreen(
            title: l.games_thisOrThat_recapUnavailable,
            message: l.games_thisOrThat_recapLoadBody,
            onRetry: () => ref.invalidate(sessionProvider(sessionId)),
          ),
      data: (session) {
        if (session == null) {
          return _RecapStatusScreen(
            title: l.games_thisOrThat_gameNotFound,
            message: l.games_thisOrThat_gameNotFoundBody,
          );
        }

        final roundsAsync = ref.watch(sessionRoundsProvider(sessionId));
        final membersAsync = ref.watch(
          relationshipMembersProvider(session.relationshipId),
        );
        final userId = ref.watch(currentUserIdProvider);

        return membersAsync.when(
          loading: () => const _RecapLoadingScreen(),
          error:
              (_, __) => _RecapStatusScreen(
                title: l.games_thisOrThat_recapUnavailable,
                message: l.games_thisOrThat_recapPlayersBody,
                onRetry:
                    () => ref.invalidate(
                      relationshipMembersProvider(session.relationshipId),
                    ),
              ),
          data: (members) {
            final isPartnerA = userId == members.userA;
            return roundsAsync.when(
              loading: () => const _RecapLoadingScreen(),
              error:
                  (_, __) => _RecapStatusScreen(
                    title: l.games_thisOrThat_roundsUnavailable,
                    message: l.games_thisOrThat_roundsUnavailableBody,
                    onRetry:
                        () => ref.invalidate(sessionRoundsProvider(sessionId)),
                  ),
              data:
                  (rounds) => _SessionRecap(
                    session: session,
                    rounds: rounds,
                    isPartnerA: isPartnerA,
                  ),
            );
          },
        );
      },
    );
  }
}

class _SessionRecap extends StatelessWidget {
  const _SessionRecap({
    required this.session,
    required this.rounds,
    required this.isPartnerA,
  });

  final ThisOrThatSession session;
  final List<GameRound> rounds;
  final bool isPartnerA;

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    final l = AppLocalizations.of(context)!;
    final completed = rounds.where((round) => round.bothAnswered).toList();
    final showPercentage = session.matchPercentage >= 60;

    return ThisOrThatGameScaffold(
      title: l.games_thisOrThat_recapTitle,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.panel.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.line),
            ),
            child: Column(
              children: [
                ThisOrThatStageLabel(
                  text: _toneLabel(l, session.tone),
                  icon: Icons.auto_awesome_rounded,
                  color: palette.thisColor,
                ),
                const SizedBox(height: 12),
                Text(
                  showPercentage
                      ? l.games_thisOrThat_sharedPicks(session.matchCount)
                      : l.games_thisOrThat_gameWorthTalking,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  showPercentage
                      ? l.games_thisOrThat_matchedAcross(
                        session.matchPercentage.round(),
                        completed.length,
                      )
                      : l.games_thisOrThat_roundsDifferences(completed.length),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: palette.mutedInk,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child:
                completed.isEmpty
                    ? Center(
                      child: Text(
                        l.games_thisOrThat_noCompletedRounds,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.mutedInk,
                        ),
                      ),
                    )
                    : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: completed.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder:
                          (context, index) => _RoundRecapCard(
                            round: completed[index],
                            isPartnerA: isPartnerA,
                          ),
                    ),
          ),
        ],
      ),
    );
  }

  static String _toneLabel(AppLocalizations l, String tone) {
    if (tone.isEmpty) return l.games_thisOrThat_game;
    return l.games_thisOrThat_toneGame(thisOrThatToneName(l, tone));
  }
}

class _RoundRecapCard extends StatelessWidget {
  const _RoundRecapCard({required this.round, required this.isPartnerA});

  final GameRound round;
  final bool isPartnerA;

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    final l = AppLocalizations.of(context)!;
    final yourAnswer = isPartnerA ? round.answerA : round.answerB;
    final partnerAnswer = isPartnerA ? round.answerB : round.answerA;
    final yourText = isPartnerA ? round.answerAText : round.answerBText;
    final partnerText = isPartnerA ? round.answerBText : round.answerAText;
    final matched = yourAnswer != null && yourAnswer == partnerAnswer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.panel.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l.games_thisOrThat_roundNumber(round.roundNumber).toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.mutedInk,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
              const Spacer(),
              Icon(
                matched ? Icons.favorite_rounded : Icons.compare_arrows_rounded,
                size: 18,
                color: matched ? palette.thisColor : palette.thatColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            round.displayQuestionTextIn(l),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 14),
          // Each pick on the game's playing card, on its own side
          // (owner 2026-12-13). No answer is a plain card.
          ThisOrThatCardRow(
            gap: 10,
            maxCardHeight: 150,
            captionColor: palette.mutedInk,
            left: ThisOrThatCardPick(
              owner: l.games_thisOrThat_ownerYou,
              side: _sideOf(yourAnswer),
              answer: yourText ?? l.games_thisOrThat_noAnswer,
              emoji: _emojiFor(round, yourAnswer),
            ),
            right: ThisOrThatCardPick(
              owner: l.games_thisOrThat_ownerPartner,
              side: _sideOf(partnerAnswer),
              answer: partnerText ?? l.games_thisOrThat_noAnswer,
              emoji: _emojiFor(round, partnerAnswer),
            ),
          ),
        ],
      ),
    );
  }

  static String? _sideOf(String? answer) =>
      answer == 'a' || answer == 'b' ? answer : null;

  static String _emojiFor(GameRound round, String? answer) {
    if (answer == 'a') return round.emojiA ?? '';
    if (answer == 'b') return round.emojiB ?? '';
    return '';
  }
}

class _RecapLoadingScreen extends StatelessWidget {
  const _RecapLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return ThisOrThatGameScaffold(
      title: AppLocalizations.of(context)!.games_thisOrThat_recapTitle,
      child: const Center(child: ThisOrThatWaitingMark(size: 104)),
    );
  }
}

class _RecapStatusScreen extends StatelessWidget {
  const _RecapStatusScreen({
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    return ThisOrThatGameScaffold(
      title: AppLocalizations.of(context)!.games_thisOrThat_recapTitle,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.style_rounded, size: 48, color: palette.thatColor),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: palette.mutedInk),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(AppLocalizations.of(context)!.games_thisOrThat_tryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
