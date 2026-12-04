import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/planning_todos.dart';
import '../planning_providers.dart';
import '../screens/planning_todos_screen.dart';
import 'planning_todo_row.dart';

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
    if (todos == null || todos.todos.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final coupleName = coupleLabel(
      ref.watch(coupleNameProvider(relationshipId)).valueOrNull,
    );
    final today = ref.watch(planningTodayProvider);
    var list = planningTodosFor(
      todos.todos,
      PlanningTodoFilter.mine,
      me: me,
      today: today,
    );
    if (list.isEmpty) {
      list = planningTodosFor(
        todos.todos,
        PlanningTodoFilter.couple,
        me: me,
        today: today,
      );
    }
    final shown = list.take(planningTodosCardShown).toList();
    final theme = Theme.of(context);
    final card = CardInkWell(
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
                        relationshipId,
                        shown[i],
                        origin: origin,
                        quiet: quiet,
                      ),
              onOpen: () => openPlanningTodo(context, relationshipId, shown[i]),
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
          // A ticked row folds the card shut, unless motion is reduced.
          if (MediaQuery.disableAnimationsOf(context))
            card
          else
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: card,
            ),
        ],
      ),
    );
  }
}
