// lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Truth or Dare's end, on the shell's completion screen.
///
/// COMPLETE in tiles, the two players' names, what each of them told and
/// did said in words, and the one that stayed with us on a tile. Counts,
/// not scores: nobody wins Truth or Dare, and a winner would turn a game
/// about being open into one about points. The win sound and buzz are the
/// completion screen's, once, as it arrives.
class TruthOrDareEndScreen extends StatelessWidget {
  final int userTruths;
  final int userDares;
  final int partnerTruths;
  final int partnerDares;
  final Map<String, dynamic> mostInterestingPick;
  final VoidCallback onPlayAgain;
  final VoidCallback onTryAnotherGame;

  /// Session tone. The completion screen is in the game's own colour, so
  /// it no longer tints anything here; kept so callers still compile.
  final String? tone;

  /// The partner's name; null or empty is "your partner".
  final String? partnerName;

  /// Play again is starting a game: the completion screen shows it is
  /// working and takes no other tap.
  final bool busy;

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  /// Handed on to [GameCompleteScreen.sessionId]: the finished game whose
  /// result is on screen, once the server has said it is completed.
  final String? sessionId;

  const TruthOrDareEndScreen({
    super.key,
    required this.userTruths,
    required this.userDares,
    required this.partnerTruths,
    required this.partnerDares,
    required this.mostInterestingPick,
    required this.onPlayAgain,
    required this.onTryAnotherGame,
    this.tone,
    this.partnerName,
    this.busy = false,
    this.witness,
    this.sessionId,
  });

  static String _tally(AppLocalizations l, String who, int truths, int dares) =>
      l.games_truthOrDare_tally(
        who,
        l.games_truthOrDare_truthsCount(truths),
        l.games_truthOrDare_daresCount(dares),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final pickText = mostInterestingPick['text']?.toString().trim();
    final pickAnswer = mostInterestingPick['answer']?.toString().trim();
    // A confirmed dare: who did it ("You" or the partner's name).
    final dareBy = mostInterestingPick['dareBy']?.toString().trim();
    // On the backdrop, which is still the game's red on a short screen:
    // white, where nothing else reads.
    const tallyStyle = TextStyle(
      color: GameTheme.onGround,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.3,
    );

    return GameCompleteScreen(
      theme: truthOrDareTheme,
      headline: l.games_truthOrDare_endHeadline,
      word: l.games_truthOrDare_endWord.toUpperCase(),
      names: [l.games_truthOrDare_you, GameText.partnerLabel(l, partnerName)],
      onPlayAgain: onPlayAgain,
      onBackToGames: onTryAnotherGame,
      busy: busy,
      witness: witness,
      sessionId: sessionId,
      summary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _tally(l, l.games_truthOrDare_you, userTruths, userDares),
            textAlign: TextAlign.center,
            style: tallyStyle,
          ),
          const SizedBox(height: 4),
          Text(
            _tally(
              l,
              GameText.partnerLabel(l, partnerName, sentenceStart: true),
              partnerTruths,
              partnerDares,
            ),
            textAlign: TextAlign.center,
            style: tallyStyle,
          ),
          if (pickText != null && pickText.isNotEmpty) ...[
            const SizedBox(height: 24),
            _PickTile(
              text: pickText,
              answer:
                  dareBy != null && dareBy.isNotEmpty
                      ? l.games_truthOrDare_dareDoneBy(dareBy)
                      : pickAnswer,
            ),
          ],
        ],
      ),
    );
  }
}

/// The round most worth coming back to: its prompt, and the answer when
/// there was one, on a white tile.
class _PickTile extends StatelessWidget {
  const _PickTile({required this.text, required this.answer});

  final String text;
  final String? answer;

  @override
  Widget build(BuildContext context) {
    final answer = this.answer;
    final l = AppLocalizations.of(context)!;
    return GameTile(
      key: const ValueKey('truth-or-dare-end-pick'),
      radius: 20,
      depth: 6,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TruthOrDareStageLabel(
              text: l.games_truthOrDare_stayedWithUs,
              icon: Icons.favorite_rounded,
              color: GameTheme.tileInk,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              color: GameTheme.tileInk,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          if (answer != null && answer.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              answer,
              style: const TextStyle(
                color: GameTheme.tileInk,
                fontSize: 16,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
