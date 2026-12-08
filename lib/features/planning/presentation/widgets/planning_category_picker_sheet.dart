// "Start a plan" from the calendar's + (owner 2026-12-08): which kind of
// plan, as Planning lists them (each category's icon in its colour, hidden
// ones left out). Picking one opens that category with its New plan sheet,
// so the plan is made exactly as it would be from Planning.
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../screens/planning_category_screen.dart';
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
    final theme = Theme.of(context);
    final async = ref.watch(planningHomeProvider(relationshipId));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BottomSheetHeader(title: 'Start a plan', showAction: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.sm,
          ),
          child: Text(
            'Which kind of plan? It opens in Planning, ready for lists, a budget and a countdown.',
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
                () => const SizedBox(
                  height: 240,
                  child: PlanningEntriesSkeleton(label: 'Loading categories'),
                ),
            error:
                (e, _) => Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Couldn't load your plans."),
                      TextButton(
                        onPressed:
                            () => ref.invalidate(
                              planningHomeProvider(relationshipId),
                            ),
                        child: const Text('Try again'),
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
                    CardInkWell(
                      key: ValueKey('start-plan-${c.id}'),
                      padding: const EdgeInsets.all(Spacing.sm),
                      margin: const EdgeInsets.only(bottom: Spacing.xs),
                      child: InfoRowWidget(
                        icon: planningIcon(c.icon),
                        iconColor: theme.colorScheme.surface,
                        backgroundColor: planningCategoryFill(context, c.color),
                        title: c.name,
                        subtitle: '',
                        showDivider: false,
                        onTap: () => Navigator.of(context).pop(c),
                      ),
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
