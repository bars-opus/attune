// "How this plan works" (owner 2026-12-06): after a plan's last block, a
// note per feature it has (planning_feature_notes.dart). Static: nothing
// is saved, nothing dismisses it.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_feature_notes.dart';
import '../planning_workspace_flag.dart';

class PlanningFeatureNotesSection extends ConsumerWidget {
  const PlanningFeatureNotesSection({super.key, required this.blocks});

  final List<PlanningBlock> blocks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A switched-off feature gets no note about what isn't there.
    final notes = planningFeatureNotes(
      blocks,
      unavailable: {
        if (!ref.watch(planningWorkspaceR3OnProvider))
          PlanningFeature.shoppingList,
        if (!ref.watch(planningWorkspaceR2OnProvider)) PlanningFeature.wishlist,
        if (!ref.watch(planningWorkspaceR5OnProvider)) PlanningFeature.habit,
        if (!ref.watch(planningWorkspaceR6OnProvider)) PlanningFeature.pickList,
        // Without R7 the countdown has nothing to tap; without R1 a list
        // item has no reminder, repeat or price (final review I3, I4).
        if (!ref.watch(planningWorkspaceR7OnProvider))
          PlanningFeature.countdown,
        if (!ref.watch(planningWorkspaceOnProvider)) ...[
          PlanningFeature.checklist,
          PlanningFeature.shoppingList,
        ],
      },
    );
    if (notes.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Clear room above, apart from the plan's blocks (owner 2026-12-06).
        // Well clear of the plan's blocks, then a divider (owner 2026-12-06).
        const Padding(
          padding: EdgeInsets.only(top: 150, bottom: 30),
          child: AppDivider(),
        ),
        Semantics(
          header: true,
          child: Text(
            'How this plan works',
            style: theme.textTheme.titleMedium,
          ),
        ),
        const Gap(Spacing.sm),
        for (final (i, n) in notes.indexed) ...[
          if (i > 0) const Gap(Spacing.sm),
          Semantics(
            container: true,
            label: '${n.title}. ${n.body}',
            excludeSemantics: true,
            child: SemanticContainerWidget(
              title: n.title,
              content: n.body,
              icon: _icon(n.feature),
              // Grey, as the poll composer's note (owner 2026-12-06).
              // The text takes this colour too: the theme's deeper grey, so
              // it reads clearly in light and dark (owner 2026-12-06).
              iconColor: theme.colorScheme.onSurfaceVariant,
              backgroundColor: Colors.grey.withValues(alpha: 0.1),
              borderColor: Colors.grey,
              textTheme: theme.textTheme,
            ),
          ),
        ],
      ],
    );
  }
}

/// The add-block picker's icon for each (block_tool_tray.dart); the shopping
/// list wears the shop button's cart.
IconData _icon(PlanningFeature f) => switch (f) {
  PlanningFeature.shoppingList => Icons.shopping_cart_outlined,
  PlanningFeature.checklist => Icons.checklist_rounded,
  PlanningFeature.goal => Icons.trending_up_rounded,
  PlanningFeature.steps => Icons.checklist_rtl_rounded,
  PlanningFeature.habit => Icons.repeat_rounded,
  PlanningFeature.budget => Icons.savings_outlined,
  PlanningFeature.expenses => Icons.receipt_long_outlined,
  PlanningFeature.datePoll => Icons.how_to_vote_outlined,
  PlanningFeature.countdown => Icons.hourglass_bottom_rounded,
  PlanningFeature.dualClock => Icons.schedule_rounded,
  PlanningFeature.wishlist => Icons.card_giftcard_rounded,
  PlanningFeature.pickList => Icons.favorite_border_rounded,
  PlanningFeature.table => Icons.table_chart_outlined,
  PlanningFeature.place => Icons.place_outlined,
  PlanningFeature.date => Icons.event_rounded,
  PlanningFeature.link => Icons.link_rounded,
  PlanningFeature.photo => Icons.photo_library_outlined,
  PlanningFeature.text => Icons.notes_rounded,
};
