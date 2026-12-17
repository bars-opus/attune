import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This or That's end, on the shell's completion screen.
///
/// The verdict over COMPLETE in tiles, the two players' names, the score
/// said in words and the round most worth talking about. It is a shared
/// result: nothing on it says who "got it wrong". The win sound and buzz
/// are the completion screen's, once, as it arrives.
class EndScreen extends ConsumerWidget {
  const EndScreen({
    super.key,
    required this.matchCount,
    required this.totalRounds,
    required this.mostInterestingPick,
    required this.onPlayAgain,
    required this.onTryAnotherGame,
    this.busy = false,
    this.witness,
    this.sessionId,
  });

  final int matchCount;
  final int totalRounds;
  final Map<String, dynamic> mostInterestingPick;
  final VoidCallback onPlayAgain;
  final VoidCallback onTryAnotherGame;

  /// Play again is starting a game: the completion screen shows it is
  /// working and takes no other tap.
  final bool busy;

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  /// Handed on to [GameCompleteScreen.sessionId]: the finished game whose
  /// result is on screen.
  final String? sessionId;

  double get matchRatio => totalRounds == 0 ? 0 : matchCount / totalRounds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final partner = thisOrThatPartnerLabel(
      l,
      ref.watch(gamePartnerNameProvider).valueOrNull?.trim(),
    );

    return GameCompleteScreen(
      theme: thisOrThatTheme,
      headline: _headline(l),
      word: l.games_thisOrThat_endWord.toUpperCase(),
      names: [l.games_thisOrThat_you, partner],
      onPlayAgain: onPlayAgain,
      onBackToGames: onTryAnotherGame,
      busy: busy,
      witness: witness,
      sessionId: sessionId,
      summary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // On the backdrop, which is still the game's orange on a short
          // screen: white, where nothing else reads.
          Text(
            l.games_thisOrThat_matchedOn(matchCount, totalRounds),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _subtitle(l),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          if (mostInterestingPick.isNotEmpty) ...[
            const SizedBox(height: 24),
            _PickTile(l: l, pick: mostInterestingPick, partner: partner),
          ],
        ],
      ),
    );
  }

  String _headline(AppLocalizations l) {
    if (matchRatio >= 0.8) return l.games_thisOrThat_endHeadlineSync;
    if (matchRatio >= 0.5) return l.games_thisOrThat_endHeadlineAlike;
    return l.games_thisOrThat_endHeadlineSurprises;
  }

  String _subtitle(AppLocalizations l) {
    if (matchRatio >= 0.8) {
      return l.games_thisOrThat_endSubSync(matchCount);
    }
    if (matchRatio >= 0.5) {
      return l.games_thisOrThat_endSubAlike;
    }
    return l.games_thisOrThat_endSubSurprises;
  }
}

/// The round worth talking about: a white tile with the question, and the
/// two picks on their options' colours, as the reveal showed them.
class _PickTile extends StatelessWidget {
  const _PickTile({
    required this.l,
    required this.pick,
    required this.partner,
  });

  final AppLocalizations l;

  final Map<String, dynamic> pick;
  final String partner;

  String _text(String key) => pick[key] as String? ?? '';

  @override
  Widget build(BuildContext context) {
    // The side each picked, where the router says; otherwise yours is
    // THIS and theirs THAT, as they always were here.
    String side(String key, String fallback) =>
        pick[key] as String? ?? fallback;

    return GameTile(
      key: const ValueKey('this-or-that-end-pick'),
      radius: 20,
      depth: 6,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThisOrThatStageLabel(
            text: l.games_thisOrThat_talkAboutThis,
            icon: Icons.chat_bubble_outline_rounded,
            color: GameTheme.tileInk,
          ),
          const SizedBox(height: 10),
          Text(
            _text('question_text'),
            style: const TextStyle(
              color: GameTheme.tileInk,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          // Each pick on the game's playing card, on the side its player
          // chose (owner 2026-12-13).
          ThisOrThatCardRow(
            gap: 10,
            maxCardHeight: 170,
            captionColor: GameTheme.tileInk,
            left: ThisOrThatCardPick(
              key: const ValueKey('this-or-that-end-pick-you'),
              owner: l.games_thisOrThat_you,
              side: side('answer_a', 'a'),
              answer: _text('answer_a_text'),
              emoji: _text('answer_a_emoji'),
            ),
            right: ThisOrThatCardPick(
              key: const ValueKey('this-or-that-end-pick-partner'),
              owner: partner,
              side: side('answer_b', 'b'),
              answer: _text('answer_b_text'),
              emoji: _text('answer_b_emoji'),
            ),
          ),
        ],
      ),
    );
  }
}
