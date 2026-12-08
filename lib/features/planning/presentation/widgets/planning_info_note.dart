import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';

/// A block's quiet "what goes here" note while it is empty (Memories, a
/// date's Idea link): the app's info SemanticContainerWidget.
class PlanningInfoNote extends StatelessWidget {
  const PlanningInfoNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
          text,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
        ),
      ),
    );
  }
}

/// What a date's Memories hold (owner 2026-12-07).
const planningMemoriesNote =
    'Keep the moments from this date here: the photos and videos you took '
    'together. Already shared them online? Just add the link. You can find '
    'this date again on your calendar and map.';

/// What a date's Idea link is for (owner 2026-12-07).
const planningIdeaLinkNote =
    'Saw a date like this online? Add the link to the post, video or photo '
    'that gave you the idea, so you can both look back at it while you plan.';

/// The label a Date nights plan gives its inspiration link.
const planningIdeaLinkLabel = 'Idea link';
