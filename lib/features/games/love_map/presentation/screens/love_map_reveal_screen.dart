import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The comparison: what was guessed against what is true.
///
/// Shows no score, tally or percentage. Love Map accumulates rather than
/// grades (§11.1) — a running "you know them 62%" would turn an intimacy
/// tool into a scoreboard, and would show one partner a number the other
/// produced.
class LoveMapRevealScreen extends StatelessWidget {
  const LoveMapRevealScreen({
    this.partnerName,
    super.key,
    required this.yourAnswer,
    required this.theirAnswer,
    required this.isSubject,
    this.previousAnswer,
    this.onNext,
  });

  final String yourAnswer;
  final String theirAnswer;
  final bool isSubject;

  /// What to call the other player, passed in by the Consumer that
  /// renders this. Null reads as "Your partner".
  final String? partnerName;

  /// The subject's own answer from a previous round of this question, when
  /// it has come round again after six months.
  final String? previousAnswer;

  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;
    final name = partnerName ?? l.games_platform_partnerLabelStart;
    final previous = previousAnswer;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l.games_loveMap_youSaid, style: textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(yourAnswer, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Text(l.games_loveMap_partnerSaid(name), style: textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(theirAnswer, textAlign: TextAlign.center),

              // Self-facing only: §11.1 permits showing someone their own
              // past answer. Showing it to the guesser would turn recall
              // into a lookup and defeat the §8.4 hidden reveal.
              if (isSubject && previous != null) ...[
                const SizedBox(height: 24),
                Text(
                  l.games_loveMap_sixMonthsAgo,
                  style: textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(previous, textAlign: TextAlign.center),
              ],

              if (onNext != null) ...[
                const SizedBox(height: 32),
                FilledButton(onPressed: onNext, child: Text(GameText.next(l))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
