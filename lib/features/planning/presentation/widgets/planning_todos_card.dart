import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_todos.dart';
import '../planning_providers.dart';
import '../planning_todo_holds.dart';
import '../screens/planning_todos_screen.dart';
import 'planning_todo_row.dart';
import '../planning_workspace_flag.dart';

/// How many to-dos the Planning home's card shows.
const planningTodosCardShown = 3;

/// The Planning home's To-dos: up to three of yours (overdue first), or
/// the couple's when none are yours, in one card, with See all. Like
/// Recent, nothing at all while it loads, if it fails, or when there's
/// nothing to do — the categories below never wait on it.
class PlanningTodosCard extends ConsumerWidget {
  const PlanningTodosCard({
    super.key,
    required this.relationshipId,
    required this.onSeeAll,
  });

  final String relationshipId;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(planningTodosProvider(relationshipId)).valueOrNull;
    // Watched, not read: an unwatched read is always "loading", so quiet.
    final quiet = ref.watch(isQuietProvider);
    // A ticked row stays, ticked, until its moment is over (tickPlanningTodo).
    final holds = ref.watch(
      planningTodoHoldsProvider((relationshipId: relationshipId, done: false)),
    );
    final all =
        todos == null ? const <PlanningTodo>[] : planningTodosWithHolds(todos.todos, holds);
    if (todos == null || all.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final workspaceOn = ref.watch(planningWorkspaceOnProvider);
    final r4 = ref.watch(planningWorkspaceR4OnProvider);
    final coupleName = coupleLabel(
      ref.watch(coupleNameProvider(relationshipId)).valueOrNull,
    );
    final today = ref.watch(planningTodayProvider);
    var list = planningTodosFor(
      all,
      PlanningTodoFilter.mine,
      me: me,
      today: today,
    );
    if (list.isEmpty) {
      list = planningTodosFor(
        all,
        PlanningTodoFilter.couple,
        me: me,
        today: today,
      );
    }
    final shown = list.take(planningTodosCardShown).toList();
    final theme = Theme.of(context);
    final card = CardInkWell(
      margin: EdgeInsets.zero,
      // Room above and below the rows, as the New category ideas card
      // (owner 2026-12-04).
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      // Rows leave (and come back) as the notes and checklists do.
      child: AnimatedKeyedColumn(
        children: [
          for (var i = 0; i < shown.length; i++)
            PlanningTodoRow(
              key: ValueKey('todo-${shown[i].id}'),
              todo: shown[i],
              ticked: holds.containsKey(shown[i].id),
              assignee: planningTodoAssignee(
                shown[i],
                me: me,
                members: todos.members,
                coupleName: coupleName,
                you: l.todos_assigneeYou,
                partner: l.todos_assigneePartner,
                yourTurn: r4 ? l.todos_yourTurn : null,
                partnerTurn: r4 ? l.todos_partnerTurn : null,
              ),
              today: today,
              last: i == shown.length - 1,
              // A bill can't be ticked from the list; it opens its plan. A
              // row on its way out can't be ticked again.
              onTick:
                  shown[i].isBill || holds.containsKey(shown[i].id)
                      ? null
                      : (origin) => tickPlanningTodo(
                        context,
                        ref,
                        relationshipId,
                        shown[i],
                        origin: origin,
                        quiet: quiet,
                      ),
              onOpen: () => openPlanningTodo(context, relationshipId, shown[i]),
              // Long-press: a new date or owner, or the details sheet (never
              // on a bill, nor on a row on its way out).
              members: todos.members,
              me: me,
              details: workspaceOn,
              onAnswer:
                  (accept, note) => answerPlanningTodoAsk(
                    context,
                    ref,
                    relationshipId,
                    shown[i],
                    accept: accept,
                    note: note,
                  ),
              onEditDetails:
                  holds.containsKey(shown[i].id) || !workspaceOn
                      ? null
                      : () => editPlanningTodoDetails(
                        context,
                        ref,
                        relationshipId,
                        shown[i],
                        members: todos.members,
                        me: me,
                      ),
              onEdit:
                  holds.containsKey(shown[i].id)
                      ? null
                      : ({required assignedTo, required dueDate}) =>
                          editPlanningTodo(
                            context,
                            ref,
                            relationshipId,
                            shown[i],
                            assignedTo: assignedTo,
                            dueDate: dueDate,
                          ),
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                  child: Text(
                    l.todos_title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
              TextButton(onPressed: onSeeAll, child: Text(l.todos_seeAll)),
            ],
          ),
          // AnimatedKeyedColumn folds a leaving row away (at once with
          // reduce motion).
          card,
        ],
      ),
    );
  }
}
