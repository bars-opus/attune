import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A line under a screen saying something did not work, in plain words.
/// Announced when it appears.
class GameFailureLine extends StatelessWidget {
  const GameFailureLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: GameTheme.onGround,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
    );
  }
}

/// Above a screen's buttons: the failure in plain words, or a still ring
/// announced once as the shared Working words, or nothing.
///
/// The ring is for a quieter button's write: the primary shows its own.
class GameWriteStatus extends StatelessWidget {
  const GameWriteStatus({
    super.key,
    required this.working,
    required this.failed,
    this.failureText,
  });

  final bool working;
  final bool failed;

  /// What [failed] says. Null: the shared "did not go through" words.
  final String? failureText;

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GameFailureLine(
          text:
              failureText ?? GameText.notThrough(AppLocalizations.of(context)!),
        ),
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
        label: GameText.working(AppLocalizations.of(context)!),
        child: ExcludeSemantics(
          child: Center(
            child: SizedBox.square(
              dimension: 22,
              // Holds still under reduced motion, as the primary's ring does.
              child: CircularProgressIndicator(
                value: reduceMotionOf(context) ? 0.75 : null,
                strokeWidth: 2.5,
                color: GameTheme.onGround,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
