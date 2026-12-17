import 'dart:ui' show FontFeature;

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';

/// Where you are in a quiz, as a plain "1/18" at the right of the header
/// (owner 2026-12-16). The number rolls to the next one when the card
/// changes; screen readers hear "Question 1 of 18".
class QuizCount extends StatelessWidget {
  const QuizCount({
    super.key,
    required this.current,
    required this.total,
    this.stage = false,
  });

  /// What screen readers count: "Question 1 of 18", or "Stage 1 of 5"
  /// when [stage] is true (Healing's journey).
  final bool stage;

  /// 1-based.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Semantics(
      label: stage
          ? loc.quiz_countStage(current, total)
          : loc.quiz_countQuestion(current, total),
      excludeSemantics: true,
      child: AnimatedRollingCounter(
        count: current,
        suffix: '/$total',
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurfaceVariant,
          // Same width for every digit, so the count does not jitter.
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
