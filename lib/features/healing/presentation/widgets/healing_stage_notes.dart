import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';

/// The kind of note, which sets its colour and icon.
enum HealingNoteKind { info, privacy, warning }

class HealingStageNote {
  const HealingStageNote(this.kind, this.text);

  final HealingNoteKind kind;
  final String text;
}

/// Each stage's icon, for the journey's header row (owner 2026-12-17).
/// Stage 1 matches the reflection screen's own header.
IconData healingStageIcon(int stage) => switch (stage) {
  1 => Icons.psychology,
  2 => Icons.lightbulb_outline,
  3 => Icons.insights_outlined,
  4 => Icons.portrait_outlined,
  _ => Icons.self_improvement,
};

/// The tag the journey's header icon and the stage screen's header icon
/// share, so the icon flies between them (owner 2026-12-17).
String healingStageIconHeroTag(int stage) => 'healing-stage-icon-$stage';

HealingStageNote _privateToYou(AppLocalizations loc) =>
    HealingStageNote(HealingNoteKind.privacy, loc.healing_notePrivateToYou);

HealingStageNote _onlyYours(AppLocalizations loc) =>
    HealingStageNote(HealingNoteKind.privacy, loc.healing_noteOnlyYours);

HealingStageNote _supportFirst(AppLocalizations loc) =>
    HealingStageNote(HealingNoteKind.info, loc.healing_noteSupportFirst);

HealingStageNote _neverDecides(AppLocalizations loc) =>
    HealingStageNote(HealingNoteKind.info, loc.healing_noteNeverDecides);

/// What the current stage involves, under the stage circles (owner
/// 2026-12-17). Every line restates the Healing manual (healing_docs.dart);
/// change both together. Stage 0 is a finished journey. No note says
/// "former partner": someone who never dated on Attune reads these too
/// (owner 2026-12-17).
List<HealingStageNote> healingStageNotes(AppLocalizations loc, int stage) =>
    switch (stage) {
      1 => [
        HealingStageNote(HealingNoteKind.info, loc.healing_noteStage1How),
        _privateToYou(loc),
        HealingStageNote(HealingNoteKind.warning, loc.healing_noteNotTherapy),
      ],
      2 => [
        HealingStageNote(HealingNoteKind.info, loc.healing_noteStage2Observation),
        _onlyYours(loc),
        _supportFirst(loc),
      ],
      3 => [
        HealingStageNote(HealingNoteKind.info, loc.healing_noteStage3Tendencies),
        _onlyYours(loc),
      ],
      4 => [
        HealingStageNote(HealingNoteKind.info, loc.healing_noteStage4Summary),
        _onlyYours(loc),
        _supportFirst(loc),
      ],
      5 => [
        HealingStageNote(
          HealingNoteKind.info,
          loc.healing_noteStage5Readiness(
            HealingJourney.readinessRetakeCooldown.inDays,
          ),
        ),
        HealingStageNote(
          HealingNoteKind.privacy,
          loc.healing_noteReadinessPrivate,
        ),
        _neverDecides(loc),
      ],
      _ => [_neverDecides(loc), _privateToYou(loc)],
    };

/// One note as the app's semantic container: info in blue, privacy in the
/// primary green with a lock, a warning in amber.
class HealingStageNoteView extends StatelessWidget {
  const HealingStageNoteView({super.key, required this.note});

  final HealingStageNote note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (color, icon) = switch (note.kind) {
      HealingNoteKind.info => (scheme.info, Icons.info_outline_rounded),
      HealingNoteKind.privacy => (scheme.primary, Icons.lock_outline_rounded),
      HealingNoteKind.warning => (scheme.warning, Icons.warning_amber_rounded),
    };
    return SizedBox(
      width: double.infinity,
      child: SemanticContainerWidget(
        title: '',
        content: '',
        icon: icon,
        backgroundColor: color.withValues(alpha: 0.1),
        borderColor: color,
        iconColor: color,
        textTheme: theme.textTheme,
        child: Text(
          note.text,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
        ),
      ),
    );
  }
}
