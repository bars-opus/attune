import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/app_filer_chip.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/planning_todos.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../widgets/planning_skeletons.dart';
import '../widgets/planning_todo_row.dart';

/// Ticks [t] off from a To-dos list (the screen or the Planning home's
/// card), then offers Undo. Failures say so calmly through
/// showPlanningError; a deleted item simply stays gone.
///
/// A firm tap and the app's petals from [origin] (owner 2026-12-03), at
/// once; no petals while [quiet] (Quiet for a while, which the caller
/// watches) or with reduce motion.
Future<void> tickPlanningTodo(
  BuildContext context,
  WidgetRef ref,
  String relationshipId,
  PlanningTodo t, {
  Offset origin = const Offset(0.5, 0.35),
  bool quiet = true,
}) async {
  if (t.isBill) return; // a bill is never ticked from a To-dos list
  ref.read(hapticsProvider).medium();
  if (!quiet) showPetalBloom(context, origin: origin);
  final l = AppLocalizations.of(context)!;
  final notifier = ref.read(planningTodosProvider(relationshipId).notifier);
  try {
    await notifier.tick(t);
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
    return;
  }
  if (!context.mounted) return;
  context.showInfoSnackbar(
    l.todos_ticked,
    actionLabel: l.todos_undo,
    onAction: () async {
      try {
        await notifier.undo(t);
      } catch (e) {
        if (context.mounted) showPlanningError(context, e);
      }
    },
  );
}

/// Every open to-do across the couple's plans: Mine (yours and unassigned
/// ones), Both of us, or Overdue. Tick one off in place; tap one to open
/// its plan. Dated Home & bills lines (bills) show too, without a tick box.
class PlanningTodosScreen extends ConsumerStatefulWidget {
  const PlanningTodosScreen({
    super.key,
    required this.relationshipId,
    this.initialFilter = PlanningTodoFilter.mine,
  });

  final String relationshipId;
  final PlanningTodoFilter initialFilter;

  @override
  ConsumerState<PlanningTodosScreen> createState() =>
      _PlanningTodosScreenState();
}

class _PlanningTodosScreenState extends ConsumerState<PlanningTodosScreen> {
  late PlanningTodoFilter _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final provider = planningTodosProvider(widget.relationshipId);
    // Watched, not read: an unwatched read is always "loading", so quiet.
    final quiet = ref.watch(isQuietProvider);
    ref.listen(provider, (prev, next) {
      if (next.hasError && next.hasValue && !(prev?.hasError ?? false)) {
        context.showInfoSnackbar(
          planningErrorMessage(mapPlanningError(next.error!)),
        );
      }
    });
    return Scaffold(
      backgroundColor: colorScheme.neutral,
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          l.todos_title,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ),
      body: ref
          .watch(provider)
          .when(
            skipLoadingOnReload: true,
            // A refetch that fails while the list is showing keeps the list
            // (a calm snackbar says so, below); only a first load shows
            // the error state.
            skipError: true,
            loading: () => PlanningEntriesSkeleton(label: l.todos_loading),
            error:
                (e, _) => PlanningErrorState(
                  error: e,
                  onRetry: () => ref.invalidate(provider),
                ),
            data:
                (todos) => RefreshIndicator(
                  onRefresh: () async {
                    try {
                      ref.invalidate(provider);
                      await ref.read(provider.future);
                    } on Object {
                      // Said by the listener in build; the list stays.
                    }
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: _padding(context),
                    children: [
                      _chips(l),
                      const SizedBox(height: Spacing.sm),
                      _list(context, l, todos, quiet: quiet),
                      if (todos.truncated)
                        Padding(
                          padding: const EdgeInsets.all(Spacing.md),
                          child: Text(
                            l.todos_truncated,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          ),
    );
  }

  EdgeInsets _padding(BuildContext context) => AppContentWidth.padded(
    context,
    const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.xl),
  );

  Widget _chips(AppLocalizations l) {
    Widget chip(PlanningTodoFilter f, String label) => AppFilterChip(
      label: label,
      selected: _filter == f,
      onSelected: (_) => setState(() => _filter = f),
      // A 48dp target around the usual compact pill.
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.xs,
      children: [
        chip(PlanningTodoFilter.mine, l.todos_filterMine),
        chip(PlanningTodoFilter.couple, l.todos_filterCouple),
        chip(PlanningTodoFilter.overdue, l.todos_filterOverdue),
      ],
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l,
    PlanningTodos todos, {
    required bool quiet,
  }) {
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final coupleName = coupleLabel(
      ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
    );
    final today = ref.watch(planningTodayProvider);
    final shown = planningTodosFor(todos.todos, _filter, me: me, today: today);
    if (shown.isEmpty) {
      return PlanningEmptyState(
        icon: Icons.checklist_rounded,
        message: switch (_filter) {
          PlanningTodoFilter.mine => l.todos_emptyMine,
          PlanningTodoFilter.couple => l.todos_emptyCouple,
          PlanningTodoFilter.overdue => l.todos_emptyOverdue,
        },
        detail: l.todos_emptyDetail,
      );
    }
    final card = CardInkWell(
      key: const ValueKey('planning-todos-list'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Column(
        children: [
          for (var i = 0; i < shown.length; i++)
            PlanningTodoRow(
              key: ValueKey('todo-${shown[i].id}'),
              todo: shown[i],
              assignee: planningTodoAssignee(
                shown[i],
                me: me,
                members: todos.members,
                coupleName: coupleName,
                you: l.todos_assigneeYou,
                partner: l.todos_assigneePartner,
              ),
              today: today,
              last: i == shown.length - 1,
              // A bill can't be ticked from the list; it opens its plan.
              onTick:
                  shown[i].isBill
                      ? null
                      : (origin) => tickPlanningTodo(
                        context,
                        ref,
                        widget.relationshipId,
                        shown[i],
                        origin: origin,
                        quiet: quiet,
                      ),
              onOpen:
                  () => openPlanningTodo(
                    context,
                    widget.relationshipId,
                    shown[i],
                  ),
            ),
        ],
      ),
    );
    // Reduce motion: a ticked row simply goes; otherwise the card eases shut.
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: card,
    );
  }
}
