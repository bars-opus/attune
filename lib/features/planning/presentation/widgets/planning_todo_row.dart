import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/wheel_picker_sheet.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_todos.dart';
import '../planning_ui.dart';
import '../screens/planning_entry_screen.dart';
import 'planning_contact_widgets.dart';
import 'planning_entry_actions.dart';
import 'planning_item_meta.dart';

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

enum _TodoAction { open, details, due, noDue, assign }

/// One open to-do: a tick box, then its text, its plan and category, and
/// its date and owner. The tick box ticks it off; the rest opens the plan.
/// A bill has the Expenses icon where the tick box would be (it can't be
/// ticked here) and says "Bill"; the whole row opens its plan.
///
/// Long-press (and the same screen-reader actions) offers Open plan,
/// Change due date, No due date (when it has one) and Assign to; a bill,
/// only Open plan. No swipe and no delete here.
class PlanningTodoRow extends StatelessWidget {
  const PlanningTodoRow({
    super.key,
    required this.todo,
    required this.assignee,
    required this.today,
    required this.last,
    required this.onTick,
    required this.onOpen,
    this.onEdit,
    this.onEditDetails,
    this.details = false,
    this.onAnswer,
    this.members = const [],
    this.me = '',
    this.ticked = false,
    this.infoLine,
  });

  /// Shows ticked off: the box ticked and the text struck through, as the
  /// checklist does (a tick on its way out, and every Done row). Its box
  /// then says "done" to a screen reader, and [onTick] unticks.
  final bool ticked;

  /// The line under the plan, in place of the date and who it's for (a Done
  /// row: who ticked it and when).
  final String? infoLine;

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

  /// Saves a new owner (null: no one) and due date (null: none); the
  /// caller gives the save (editPlanningTodo). Null: no Change due date,
  /// No due date or Assign to (a bill).
  final void Function({required String? assignedTo, required DateTime? dueDate})?
  onEdit;

  /// Opens the item details sheet (Round 1; the caller loads the item and
  /// saves). Null: no Edit details (a bill, a row on its way out, or the
  /// round's flag off).
  final VoidCallback? onEditDetails;

  /// Round 1 (flag planning_workspace_r1): the quantity before the text and
  /// the shared meta line (repeat, notes, steps, the Ask) under the row.
  final bool details;

  /// Answers an ask put to me (Accept, or Hand back with a note).
  final Future<void> Function(bool accept, String? note)? onAnswer;

  /// The couple, for Assign to: the partner by first name, then Me.
  final List<PlanningMember> members;

  /// The signed-in user's id.
  final String me;

  bool get _editable => onEdit != null && !todo.isBill;

  /// Assign to's choices, in order: the partner by first name, Me, No one.
  /// '' is no one (a sheet can't return null as a choice).
  List<({String id, String label})> _assignChoices(AppLocalizations l) {
    final partner = members.where((m) => m.id != me).firstOrNull;
    final first = partner?.displayName.trim().split(RegExp(r'\s+')).first ?? '';
    return [
      if (partner != null)
        (id: partner.id, label: first.isEmpty ? l.todos_assigneePartner : first),
      (id: me, label: l.todos_assignMe),
      (id: '', label: l.todos_assignNoOne),
    ];
  }

  /// The app's wheel in its own sheet, with Done (owner 2026-12-04): only
  /// Done saves; putting the sheet away saves nothing, dated or not. The
  /// same day again saves nothing either.
  Future<void> _changeDue(BuildContext context, AppLocalizations l) async {
    final now = DateTime.now();
    final was = todo.dueDate;
    final initial = DateUtils.dateOnly(was ?? now);
    final min = DateTime(now.year - 5);
    final max = DateTime(now.year + 10, 12, 31);
    final d = await showWheelPickerSheet(
      context,
      title: l.todos_changeDue,
      mode: WheelPickerMode.date,
      initial: initial,
      // A saved date outside the usual window still opens on itself.
      minimum: initial.isBefore(min) ? initial : min,
      maximum: initial.isAfter(max) ? initial : max,
    );
    if (d == null) return;
    final day = DateUtils.dateOnly(d);
    if (was != null && DateUtils.isSameDay(day, was)) return;
    onEdit?.call(assignedTo: todo.assignedTo, dueDate: day);
  }

  Future<void> _assign(BuildContext context, AppLocalizations l) async {
    final current = todo.assignedTo ?? '';
    final id = await showPlanningRowMenu<String>(context, [
      for (final c in _assignChoices(l))
        PlanningRowMenuItem(
          value: c.id,
          icon:
              c.id.isEmpty
                  ? Icons.people_outline_rounded
                  : Icons.person_outline_rounded,
          label: c.label,
          selected: c.id == current,
        ),
    ]);
    if (id == null || id == current) return;
    onEdit?.call(assignedTo: id.isEmpty ? null : id, dueDate: todo.dueDate);
  }

  void _clearDue() =>
      onEdit?.call(assignedTo: todo.assignedTo, dueDate: null);

  Future<void> _menu(BuildContext context, AppLocalizations l) async {
    final action = await showPlanningRowMenu<_TodoAction>(context, [
      PlanningRowMenuItem(
        value: _TodoAction.open,
        icon: Icons.open_in_new_rounded,
        label: l.todos_openPlan,
      ),
      if (_editable && onEditDetails != null)
        PlanningRowMenuItem(
          value: _TodoAction.details,
          icon: Icons.edit_note_rounded,
          label: l.todos_editDetails,
        ),
      if (_editable) ...[
        PlanningRowMenuItem(
          value: _TodoAction.due,
          icon: Icons.event_rounded,
          label: l.todos_changeDue,
        ),
        if (todo.dueDate != null)
          PlanningRowMenuItem(
            value: _TodoAction.noDue,
            icon: Icons.event_busy_rounded,
            label: l.todos_noDue,
          ),
        PlanningRowMenuItem(
          value: _TodoAction.assign,
          icon: Icons.person_outline_rounded,
          label: l.todos_assignTo,
        ),
      ],
    ]);
    if (action == null || !context.mounted) return;
    switch (action) {
      case _TodoAction.open:
        onOpen();
      case _TodoAction.details:
        onEditDetails?.call();
      case _TodoAction.due:
        await _changeDue(context, l);
      case _TodoAction.noDue:
        _clearDue();
      case _TodoAction.assign:
        await _assign(context, l);
    }
  }

  /// The same choices for a screen reader, labelled with the same words.
  Map<CustomSemanticsAction, VoidCallback> _semanticsActions(
    BuildContext context,
    AppLocalizations l,
  ) => {
    CustomSemanticsAction(label: l.todos_openPlan): onOpen,
    if (_editable && onEditDetails != null)
      CustomSemanticsAction(label: l.todos_editDetails): onEditDetails!,
    if (_editable) ...{
      CustomSemanticsAction(label: l.todos_changeDue): () => _changeDue(context, l),
      if (todo.dueDate != null)
        CustomSemanticsAction(label: l.todos_noDue): _clearDue,
      CustomSemanticsAction(label: l.todos_assignTo): () => _assign(context, l),
    },
  };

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
      onLongPress: () => _menu(context, l),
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
              details && todo.item != null
                  ? '${planningQuantityPrefix(todo.item!.details)}${todo.text}'
                  : todo.text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: ticked ? scheme.outline : scheme.onSurface,
                decoration: ticked ? TextDecoration.lineThrough : null,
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
              infoLine ??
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
                      label:
                          ticked
                              ? l.todos_done(todo.text)
                              : l.todos_notDone(todo.text),
                      checked: ticked,
                      excludeSemantics: true,
                      onTap: () => tick(box),
                      child: Checkbox(
                        value: ticked,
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
                        customSemanticsActions: _semanticsActions(context, l),
                        child: open,
                      )
                      // One node for the text, its plan and its line, with
                      // the long-press choices as actions on it.
                      : MergeSemantics(
                        child: Semantics(
                          customSemanticsActions: _semanticsActions(
                            context,
                            l,
                          ),
                          child: open,
                        ),
                      ),
            ),
            // Contacts phase 3: call the to-do's contact in one tap, its
            // own button outside the row's merged node.
            if (!bill &&
                !ticked &&
                todo.item != null &&
                PlanningContactCallButton.shows(todo.item!))
              PlanningContactCallButton(
                key: ValueKey('planning-todo-call-${todo.id}'),
                card: todo.item!.details.contact,
              ),
          ],
        ),
        // Outside the row's one merged node: Accept and Hand back stay
        // buttons of their own for a screen reader.
        if (details &&
            !bill &&
            todo.item != null &&
            PlanningItemMeta.shows(todo.item!, me, showDue: false))
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: kMinInteractiveDimension,
              end: Spacing.md,
              bottom: Spacing.xs,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: PlanningItemMeta(
                item: todo.item!,
                members: members,
                meId: me,
                showDue: false,
                onAnswer: onAnswer,
              ),
            ),
          ),
        if (!last)
          const AppDivider(
            padding: EdgeInsetsDirectional.only(start: Spacing.md),
          ),
      ],
    );
  }
}
