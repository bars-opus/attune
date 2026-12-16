// The line under an item's text (plan
// docs/superpowers/plans/2026-12-04-planning-workspace-round1.md, Task 9),
// shared by the checklist row and the To-dos row: only what is set, in
// order: due (with ↻ when repeating), a notes glyph, sub-steps done/total,
// who ticked it and when, the Ask (answer it, or who was asked, or a
// hand-back), and hearts (never a number).
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/relative_time.dart';
import 'package:flutter/material.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_groceries.dart' show planningItemEstimate;
import '../../domain/planning_item_details.dart';
import '../../domain/planning_money.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../planning_ui.dart';

/// An item's estimated price ("GH₵3.00" for 2 × 1.50), or null when it has
/// no price or no [currency] is given (not a shopping list).
String? planningItemPriceLabel(PlanningItem item, String? currency) =>
    currency == null || item.details.priceMinor == null
        ? null
        : formatPlanningMoney(planningItemEstimate(item), currency);

/// One item's line, shared by the checklist row and the shop view (Round 3
/// final review I5): an optional [leading] (the Important star), the
/// quantity and text, struck through once ticked, an optional [chip] ("New")
/// and, with a [currency], its estimated price, at most half the width.
/// [large] is the shop view's glanceable size. The line reads nothing to a
/// screen reader on its own: each row gives its one label.
class PlanningItemLine extends StatelessWidget {
  const PlanningItemLine({
    super.key,
    required this.item,
    this.showQuantity = true,
    this.currency,
    this.large = false,
    this.leading,
    this.chip,
  });

  final PlanningItem item;
  final bool showQuantity;
  final String? currency;
  final bool large;
  final Widget? leading;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = large ? theme.textTheme.titleMedium : null;
    final price = planningItemPriceLabel(item, currency);
    return Row(
      children: [
        if (leading != null) leading!,
        Expanded(
          child: Text(
            showQuantity ? '${planningQuantityPrefix(item.details)}${item.text}' : item.text,
            style: item.isChecked
                ? (base ?? const TextStyle()).copyWith(decoration: TextDecoration.lineThrough, color: scheme.outline)
                : base,
          ),
        ),
        if (chip != null) chip!,
        if (price != null)
          Flexible(
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: Spacing.sm, end: large ? 0 : Spacing.sm),
              child: ExcludeSemantics(
                child: Text(
                  price,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: (large ? theme.textTheme.bodyMedium : theme.textTheme.bodySmall)
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "2 kg " / "6 × " before an item's text; empty with no quantity.
String planningQuantityPrefix(PlanningItemDetails d) {
  final q = d.quantity;
  if (q == null) return '';
  final n = q == q.roundToDouble() ? q.toInt().toString() : q.toString();
  final unit = d.unit;
  return unit == null ? '$n × ' : '$n $unit ';
}

/// [items] with the Important ones first within each run of one section,
/// each part keeping its order.
List<PlanningItem> planningImportantFirst(List<PlanningItem> items) {
  final out = <PlanningItem>[];
  var run = <PlanningItem>[];
  void flush() {
    out
      ..addAll(run.where((i) => i.details.important))
      ..addAll(run.where((i) => !i.details.important));
    run = [];
  }

  for (final i in items) {
    if (run.isNotEmpty && run.first.section != i.section) flush();
    run.add(i);
  }
  flush();
  return out;
}

class PlanningItemMeta extends StatelessWidget {
  const PlanningItemMeta({
    super.key,
    required this.item,
    required this.members,
    required this.meId,
    this.showDue = true,
    this.showTurns = false,
    this.onAnswer,
    this.onCheer,
  });

  final PlanningItem item;
  final List<PlanningMember> members;
  final String meId;

  /// The due date in the line (the To-dos row shows its own).
  final bool showDue;

  /// Round 4 (flag on): a take-turns item says whose turn it is, with a
  /// swap glyph instead of the repeat one. Never a count.
  final bool showTurns;

  /// Answers an ask put to me: accept, or hand back with an optional note.
  final Future<void> Function(bool accept, String? note)? onAnswer;

  /// Sends (true) or takes back (false) a heart on the partner's tick.
  final ValueChanged<bool>? onCheer;

  /// Whether [item] has anything to show; a row without leaves the line out.
  static bool shows(PlanningItem item, String meId, {bool showDue = true}) {
    final d = item.details;
    return (showDue && item.dueDate != null) ||
        d.repeat != null ||
        d.contact != null ||
        (d.notes?.isNotEmpty ?? false) ||
        d.subitems.isNotEmpty ||
        (item.isChecked && item.checkedBy != null) ||
        _askLine(item, meId) != null;
  }

  static _Ask? _askLine(PlanningItem item, String meId) {
    final state = item.askState;
    if (state == null || item.askedBy == null) return null;
    if (state == PlanningAskState.pending) {
      if (item.askedBy == meId) return _Ask.asked;
      if (item.assignedTo == meId) return _Ask.toMe;
      return null;
    }
    return item.askedBy == meId ? _Ask.returned : null;
  }

  String _first(String? id) {
    if (id == meId) return 'You';
    final m = members.where((m) => m.id == id).firstOrNull;
    return planningFirstName(m?.displayName) ?? 'Your partner';
  }

  /// "Your turn" / "Kofi's turn".
  String _turnOf(String? id) => id == meId ? 'Your turn' : "${_first(id)}'s turn";

  String? get _partnerId => members.where((m) => m.id != meId).firstOrNull?.id;

  Future<void> _handBack(BuildContext context) async {
    final note = await askPlanningText(
      context,
      title: 'Hand it back',
      label: 'A note (optional)',
      hint: 'Busy this week',
      maxLength: 120,
      allowEmpty: true,
    );
    if (note == null) return;
    await onAnswer?.call(false, note.trim().isEmpty ? null : note.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final muted = small?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final glyph = 14.0 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6);
    final d = item.details;
    final done = d.subitems.where((s) => s.done).length;
    final ask = _askLine(item, meId);
    final partner = _partnerId;
    final parts = <Widget>[
      if (showDue && item.dueDate != null)
        Text(
          'Due ${formatPlanningRange(item.dueDate, null)}',
          style: small?.copyWith(color: theme.colorScheme.primary),
        ),
      if (d.repeat != null && showTurns && d.takeTurns && item.assignedTo != null)
        Semantics(
          container: true,
          label: 'Repeats, taking turns, ${_turnOf(item.assignedTo)}',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.swap_horiz_rounded, size: glyph, color: theme.colorScheme.primary),
              const SizedBox(width: 2),
              Flexible(
                child: Text(_turnOf(item.assignedTo), style: small?.copyWith(color: theme.colorScheme.primary)),
              ),
            ],
          ),
        )
      else if (d.repeat != null)
        Semantics(
          label: 'Repeats',
          child: Icon(Icons.repeat_rounded, size: glyph, color: theme.colorScheme.primary),
        ),
      if (d.notes?.isNotEmpty ?? false)
        Semantics(
          label: 'Has notes',
          child: Icon(Icons.notes_rounded, size: glyph, color: theme.colorScheme.onSurfaceVariant),
        ),
      // Contacts phase 3: who to call, by name (never a number).
      if (d.contact case final contact?)
        Semantics(
          container: true,
          label: 'Contact: ${contact.name}',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.person_outline_rounded, size: glyph, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 2),
              Flexible(child: Text(contact.name, style: muted, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      if (d.subitems.isNotEmpty)
        Semantics(
          container: true,
          label: '$done of ${d.subitems.length} steps done',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.checklist_rounded, size: glyph, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 2),
              Text('$done/${d.subitems.length}', style: muted),
            ],
          ),
        ),
      if (item.isChecked && item.checkedBy != null)
        Text(
          MyDateFormat.join([
            '${_first(item.checkedBy)} ticked this',
            if (item.checkedAt != null) formatTimeAgo(item.checkedAt!),
          ]),
          style: muted,
        ),
      if (item.isChecked && item.checkedBy == meId && partner != null && item.cheeredBy.contains(partner))
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_rounded, size: glyph, color: theme.colorScheme.error),
            const SizedBox(width: 4),
            Text('${_first(partner)} sent a heart', style: muted),
          ],
        ),
      if (ask == _Ask.asked) Text('Asked ${_first(item.assignedTo)}', style: muted),
      if (ask == _Ask.returned)
        Text(
          item.askNote == null
              ? '${_first(partner)} handed this back'
              : '${_first(partner)} handed this back: ${item.askNote}',
          style: muted,
        ),
      if (ask == _Ask.toMe) ...[
        Text('${_first(item.askedBy)} asked you', style: small),
        TextButton(
          onPressed: onAnswer == null ? null : () => onAnswer!(true, null),
          child: const Text('Accept'),
        ),
        TextButton(
          onPressed: onAnswer == null ? null : () => _handBack(context),
          child: const Text('Hand back'),
        ),
      ],
    ];
    return Wrap(
      spacing: Spacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts,
    );
  }
}

/// The heart on a partner's tick: send one, or take it back. No numbers.
class PlanningCheerButton extends StatelessWidget {
  const PlanningCheerButton({super.key, required this.sent, required this.onCheer});
  final bool sent;
  final ValueChanged<bool> onCheer;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: sent ? 'Heart sent' : 'Send a heart',
    isSelected: sent,
    icon: const Icon(Icons.favorite_border_rounded),
    selectedIcon: Icon(Icons.favorite_rounded, color: Theme.of(context).colorScheme.error),
    onPressed: () => onCheer(!sent),
  );
}

enum _Ask { toMe, asked, returned }

/// One item's box (owner 2026-12-06): a soft grey rounded box with a small
/// gap below. The plan's list and the shop view both draw items in it
/// (owner 2026-12-07: exactly alike). [boxKey] keys the box itself; with
/// [onTap] the whole box is one tap target (the shop's tick).
class PlanningItemBox extends StatelessWidget {
  const PlanningItemBox({super.key, this.boxKey, this.onTap, required this.children});

  final Key? boxKey;
  final VoidCallback? onTap;

  /// The row: the checkbox, the item (Expanded), then any trailing buttons.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final row = Row(children: children);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.xs),
      child: Container(
        key: boxKey,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadiusTokens.mdAll,
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? row : Material(type: MaterialType.transparency, child: InkWell(onTap: onTap, child: row)),
      ),
    );
  }
}

/// An item's checkbox (owner 2026-12-06): a little smaller, corners rounded
/// but not a circle; the tap target stays 48 dp.
class PlanningItemCheckbox extends StatelessWidget {
  const PlanningItemCheckbox({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) => Transform.scale(
        scale: 0.85,
        child: Checkbox(
          value: value,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5))),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          onChanged: onChanged,
        ),
      );
}
