import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Asks the subject whether their partner read them accurately (§8.4).
///
/// Deliberately shows ONE round and nothing else: no counter, no
/// progress bar, no running tally. The subject produces every mark that
/// composes their partner's score, so a running total would hand them
/// that score outright — precisely what §11.1 forbids ("never shown as a
/// judgment of the partner"). RLS hides the stored score from them; this
/// screen must not give it back.
class MirrorJudgeScreen extends StatelessWidget {
  const MirrorJudgeScreen({
    this.partnerName,
    super.key,
    required this.yourTruth,
    required this.theirGuess,
    required this.onJudge,
  });

  /// What to call the other player. Passed in rather than read from a
  /// provider so this stays a plain widget: it is rendered inside a
  /// Consumer that already has the name. Null reads as "Your partner".
  final String? partnerName;

  /// What the subject said about themselves.
  final String yourTruth;

  /// What their partner guessed.
  final String theirGuess;

  /// true = read accurately.
  final ValueChanged<bool> onJudge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;
    final name = partnerName ?? l.games_platform_partnerLabelStart;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(l.games_mirror_youSaid, style: textTheme.labelLarge),
          const SizedBox(height: 8),
          Text(yourTruth, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          Text(l.games_mirror_partnerGuessed(name), style: textTheme.labelLarge),
          const SizedBox(height: 8),
          Text(theirGuess, textAlign: TextAlign.center),
          const SizedBox(height: 40),
          Text(l.games_mirror_readRight, style: textTheme.titleMedium),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Both options are OutlinedButton, deliberately matching
              // widget types: a FilledButton on "Yes" visually nudges the
              // subject toward the affirmative in the very judgement that
              // determines the score.
              OutlinedButton(
                onPressed: () => onJudge(false),
                child: Text(l.games_mirror_notQuite),
              ),
              const SizedBox(width: 16),
              OutlinedButton(
                onPressed: () => onJudge(true),
                child: Text(l.games_mirror_yes),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
