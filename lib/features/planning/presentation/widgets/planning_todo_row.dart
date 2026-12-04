import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_todos.dart';
import '../planning_ui.dart';
import '../screens/planning_entry_screen.dart';

/// Opens the plan a to-do lives in, scrolled to the item and tinted.
void openPlanningTodo(
  BuildContext context,
  String relationshipId,
  PlanningTodo t,
) => Navigator.of(context).push(
  planningRoute(
    PlanningEntryScreen(
      relationshipId: relationshipId,
      entryId: t.entryId,
      categoryId: t.categoryId,
      categoryName: t.categoryName,
      highlightItemId: t.id,
    ),
  ),
);

/// The row's info line: the due date (and "Overdue" after it when it's
/// past), [billLabel] for a bill, and who it's for, joined as every dated
/// line in the app.
String planningTodoInfoLine(
  PlanningTodo t, {
  required String assignee,
  required DateTime today,
  required String overdueLabel,
  String? billLabel,
}) {
  final due = t.dueDate;
  return MyDateFormat.join([
    // The short date this year; the full date (with its year) otherwise.
    if (due != null)
      due.year == today.year
          ? MyDateFormat.toDateShort(due)
          : MyDateFormat.toDate(due),
    if (planningTodoOverdue(t, today)) overdueLabel,
    if (t.isBill && billLabel != null) billLabel,
    assignee,
  ]);
}

/// One open to-do: a tick box, then its text, its plan and category, and
/// its date and owner. The tick box ticks it off; the rest opens the plan.
/// A bill has the Expenses icon where the tick box would be (it can't be
/// ticked here) and says "Bill"; the whole row opens its plan.
class PlanningTodoRow extends StatelessWidget {
  const PlanningTodoRow({
    super.key,
    required this.todo,
    required this.assignee,
    required this.today,
    required this.last,
    required this.onTick,
    required this.onOpen,
  });

  final PlanningTodo todo;

  /// Who it's for, already worded (planningTodoAssignee).
  final String assignee;

  /// The device's today, for "Overdue".
  final DateTime today;

  /// The last row in its card: no divider under it.
  final bool last;

  /// Ticks it off, with where the tick box is as a share of the screen
  /// (the petals start there); unused for a bill (callers pass null). The
  /// caller gives the touch (tickPlanningTodo).
  final ValueChanged<Offset>? onTick;
  final VoidCallback onOpen;

  /// What a screen reader hears for a bill: what it is, when it's due (or
  /// since when it's overdue) and its plan.
  String _billLabel(AppLocalizations l) {
    final due = todo.dueDate;
    if (due == null) return MyDateFormat.join([todo.text, l.todos_bill]);
    final date = MyDateFormat.toDate(due);
    return planningTodoOverdue(todo, today)
        ? l.todos_billOverdueSemantics(todo.text, date, todo.entryTitle)
        : l.todos_billSemantics(todo.text, date, todo.entryTitle);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    // Where the petals start: the tick box, as a share of the screen.
    void tick(BuildContext box) {
      final r = box.findRenderObject() as RenderBox?;
      final size = MediaQuery.sizeOf(box);
      if (r == null || !r.hasSize || size.isEmpty) {
        return onTick?.call(const Offset(0.5, 0.35));
      }
      final c = r.localToGlobal(r.size.center(Offset.zero));
      onTick?.call(Offset(c.dx / size.width, c.dy / size.height));
    }

    final bill = todo.isBill;
    final open = InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          top: Spacing.smMd,
          bottom: Spacing.smMd,
          end: Spacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              todo.text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: planningCategoryFill(context, todo.categoryColor),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      planningIcon(todo.categoryIcon),
                      size: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.xs),
                Expanded(
                  child: Text(
                    MyDateFormat.join([todo.entryTitle, todo.categoryName]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.xs / 2),
            Text(
              planningTodoInfoLine(
                todo,
                assignee: assignee,
                today: today,
                overdueLabel: l.todos_overdue,
                billLabel: l.todos_bill,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (bill)
              // Where the tick box sits on a to-do, the same 48dp square.
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: kMinInteractiveDimension,
                  child: Icon(
                    Icons.receipt_long_outlined,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Builder(
                builder:
                    (box) => Semantics(
                      container: true,
                      label: l.todos_notDone(todo.text),
                      checked: false,
                      excludeSemantics: true,
                      onTap: () => tick(box),
                      child: Checkbox(
                        value: false,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onChanged: (_) => tick(box),
                      ),
                    ),
              ),
            Expanded(
              child:
                  bill
                      ? Semantics(
                        container: true,
                        button: true,
                        label: _billLabel(l),
                        excludeSemantics: true,
                        onTap: onOpen,
                        child: open,
                      )
                      : open,
            ),
          ],
        ),
        if (!last)
          const AppDivider(
            padding: EdgeInsetsDirectional.only(start: Spacing.md),
          ),
      ],
    );
  }
}
