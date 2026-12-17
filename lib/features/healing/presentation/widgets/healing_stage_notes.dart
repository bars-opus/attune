import 'package:attune/app/theme/app_theme.dart';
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

const _privateToYou = HealingStageNote(
  HealingNoteKind.privacy,
  'Only you can see this. No one is told that you started a journey, how '
  'far you have got or what you wrote.',
);

const _onlyYours = HealingStageNote(
  HealingNoteKind.privacy,
  'It uses only what belongs to you: your own answers and your own quiz '
  'results.',
);

const _supportFirst = HealingStageNote(
  HealingNoteKind.info,
  'If your reflection sounds like you are going through something very '
  'hard, Attune shows you a way to reach support instead of writing this.',
);

const _neverDecides = HealingStageNote(
  HealingNoteKind.info,
  'Healing never decides when you can date, and nothing from it is used to '
  'introduce you to anyone.',
);

/// What the current stage involves, under the stage circles (owner
/// 2026-12-17). Every line restates the Healing manual (healing_docs.dart);
/// change both together. Stage 0 is a finished journey. No note says
/// "former partner": someone who never dated on Attune reads these too
/// (owner 2026-12-17).
List<HealingStageNote> healingStageNotes(int stage) => switch (stage) {
  1 => const [
    HealingStageNote(
      HealingNoteKind.info,
      '3 short questions, one at a time, about 5 minutes in all. You can '
      'leave any of them blank, and come back whenever you like.',
    ),
    _privateToYou,
    HealingStageNote(
      HealingNoteKind.warning,
      'Healing is not therapy or a diagnosis. If things feel very hard, '
      '"Need support now?" is at the end of your reflection.',
    ),
  ],
  2 => const [
    HealingStageNote(
      HealingNoteKind.info,
      'One grounded, non-blaming observation drawn from your own answers. '
      'It only appears when there is enough to say something meaningful.',
    ),
    _onlyYours,
    _supportFirst,
  ],
  3 => const [
    HealingStageNote(
      HealingNoteKind.info,
      'A look at your own tendencies from your quiz results, labelled as '
      'self-report. It is never a fixed diagnosis.',
    ),
    _onlyYours,
  ],
  4 => const [
    HealingStageNote(
      HealingNoteKind.info,
      'A short, tentative summary focused entirely on you. You can '
      'disagree with any of it.',
    ),
    _onlyYours,
    _supportFirst,
  ],
  5 => const [
    HealingStageNote(
      HealingNoteKind.info,
      '7 questions about how you feel today, about 2 minutes in all. It is '
      'not a test you can pass or fail, and you can take it again every 7 '
      'days.',
    ),
    HealingStageNote(
      HealingNoteKind.privacy,
      'Your readiness score is yours alone. No one else is shown it.',
    ),
    _neverDecides,
  ],
  _ => const [_neverDecides, _privateToYou],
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
