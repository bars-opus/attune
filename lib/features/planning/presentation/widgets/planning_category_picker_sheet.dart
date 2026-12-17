// "Start a plan" from the calendar's + (owner 2026-12-08): which kind of
// plan, as Planning lists them (each category's icon in its colour, hidden
// ones left out). Picking one opens that category with its New plan sheet,
// so the plan is made exactly as it would be from Planning.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../screens/planning_category_screen.dart';
import 'planning_category_tile.dart';
import 'planning_skeletons.dart';

/// Asks which kind of plan, then opens that category straight into its New
/// plan sheet. Dismissed: nothing happens.
Future<void> startPlanningPlan(
  BuildContext context, {
  required String relationshipId,
}) async {
  final category = await showModalBottomSheet<PlanningCategory>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    builder:
        (sheetContext) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: PlanningCategoryPickerSheet(relationshipId: relationshipId),
        ),
  );
  if (category == null || !context.mounted) return;
  await Navigator.of(context).push(
    planningRoute(
      PlanningCategoryScreen(
        relationshipId: relationshipId,
        category: category,
        startNew: true,
      ),
    ),
  );
}

class PlanningCategoryPickerSheet extends ConsumerWidget {
  const PlanningCategoryPickerSheet({super.key, required this.relationshipId});

  final String relationshipId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final async = ref.watch(planningHomeProvider(relationshipId));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: l.planning_startPlanTitle, showAction: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.sm,
          ),
          child: Text(
            l.planning_startPlanIntro,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Flexible(
          child: async.when(
            skipLoadingOnReload: true,
            loading:
                // Planning's skeleton, never a spinner.
                () => SizedBox(
                  height: 240,
                  child: PlanningEntriesSkeleton(label: l.planning_homeLoadingCategories),
                ),
            error:
                (e, _) => Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.planning_startPlanLoadError),
                      TextButton(
                        onPressed:
                            () => ref.invalidate(
                              planningHomeProvider(relationshipId),
                            ),
                        child: Text(l.errorRetry),
                      ),
                    ],
                  ),
                ),
            data: (cats) {
              final shown = [
                for (final c in cats)
                  if (!c.hidden) c,
              ];
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  Spacing.md,
                  Spacing.xs,
                  Spacing.md,
                  Spacing.xl,
                ),
                children: [
                  for (final c in shown)
                    // Exactly Planning's own category card (owner
                    // 2026-12-08), without its ••• menu.
                    PlanningCategoryTile(
                      key: ValueKey('start-plan-${c.id}'),
                      category: c,
                      showMenu: false,
                      onOpen: () => Navigator.of(context).pop(c),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
