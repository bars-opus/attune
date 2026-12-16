import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';

/// A block's quiet "what goes here" note while it is empty (Memories, a
/// date's Idea link): the app's info SemanticContainerWidget.
class PlanningInfoNote extends StatelessWidget {
  const PlanningInfoNote({super.key, required String this.text}) : _kind = null;

  /// What a date's Memories hold (owner 2026-12-07).
  const PlanningInfoNote.memories({super.key})
    : text = null,
      _kind = _InfoNoteKind.memories;

  /// What a date's Idea link is for (owner 2026-12-07).
  const PlanningInfoNote.ideaLink({super.key})
    : text = null,
      _kind = _InfoNoteKind.ideaLink;

  final String? text;
  final _InfoNoteKind? _kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context)!;
    final shown = switch (_kind) {
      _InfoNoteKind.memories => l.planning_infoMemoriesNote,
      _InfoNoteKind.ideaLink => l.planning_infoIdeaLinkNote,
      null => text!,
    };
    // The card's full width, whatever its column aligns to.
    return SizedBox(
      width: double.infinity,
      child: SemanticContainerWidget(
        title: '',
        content: '',
        icon: Icons.info_outline_rounded,
        backgroundColor: scheme.info.withValues(alpha: 0.1),
        borderColor: scheme.info,
        iconColor: scheme.info,
        textTheme: theme.textTheme,
        child: Text(
          shown,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
        ),
      ),
    );
  }
}

enum _InfoNoteKind { memories, ideaLink }

/// The label a Date nights plan gives its inspiration link.
const planningIdeaLinkLabel = 'Idea link';
