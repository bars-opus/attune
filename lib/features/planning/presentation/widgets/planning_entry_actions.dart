import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:gap/gap.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';

/// One choice in a Planning row's long-press sheet.
class PlanningRowMenuItem<T> {
  const PlanningRowMenuItem({
    required this.value,
    required this.icon,
    required this.label,
    this.destructive = false,
    this.selected = false,
  });

  final T value;
  final IconData icon;
  final String label;

  /// Drawn in the error colour (Delete).
  final bool destructive;

  /// The current choice (a tick at the end), as in Assign to.
  final bool selected;
}

/// The long-press sheet Planning rows share (a category's plans, Recent,
/// To-dos): one row per choice, resolving to the chosen value, or null when
/// it is closed. It scrolls when large text makes it taller than the sheet.
Future<T?> showPlanningRowMenu<T>(
  BuildContext context,
  List<PlanningRowMenuItem<T>> items,
) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  builder:
      (c) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final i in items)
                ListTile(
                  leading: Icon(
                    i.icon,
                    color: i.destructive ? Theme.of(c).colorScheme.error : null,
                  ),
                  title: Text(i.label),
                  trailing: i.selected ? const Icon(Icons.check_rounded) : null,
                  selected: i.selected,
                  onTap: () => Navigator.pop(c, i.value),
                ),
            ],
          ),
        ),
      ),
);

enum _EntryAction { sendInChat, pin, delete }

/// A plan row's hidden actions, shared by a category's plans and Recent.
/// Swipe RIGHT deletes (with Undo); swipe LEFT pins or unpins and leaves the
/// plan on screen. Long-press and screen-reader actions offer the same two
/// choices, since swipes are neither discoverable nor available to
/// assistive technology. Long-press opens the glass menu at the finger
/// (owner 2026-12-12), with Send in chat first when [onSendInChat] is set.
///
/// The caller owns the list: [onTogglePin] and [onDelete] change it (and
/// put it back when the server refuses, rethrowing); [onRestore] is Undo.
class PlanningEntryActions extends StatelessWidget {
  const PlanningEntryActions({
    super.key,
    required this.entry,
    required this.onTogglePin,
    required this.onDelete,
    required this.onRestore,
    required this.child,
    this.swipe = true,
    this.canDelete = true,
    this.onSendInChat,
  });

  /// Sends this plan to the couple chat as a card; null hides the choice
  /// (plan sharing off).
  final Future<void> Function()? onSendInChat;

  /// False for the Date nights ideas bank (Round 7): no delete by swipe,
  /// long-press or screen reader; pinning stays.
  final bool canDelete;

  /// Swipe to delete or pin. Off where the row sits in a swiping tab view
  /// (the Planning home's Recent), whose page swipe it would take over;
  /// long-press and the screen-reader actions stay.
  final bool swipe;

  /// The plan as shown: its id, title and whether it is pinned.
  final PlanningEntrySummary entry;
  final Future<void> Function() onTogglePin;
  final Future<void> Function() onDelete;
  final Future<void> Function() onRestore;
  final Widget child;

  String get _pinLabel => entry.pinned ? 'Unpin' : 'Pin';

  Future<void> _togglePin(BuildContext context) async {
    // The screen's context: this row can leave the list while we wait.
    final host = Navigator.of(context).context;
    try {
      await onTogglePin();
    } catch (e) {
      host.showErrorSnackbar(planningErrorMessage(mapPlanningError(e)));
    }
  }

  Future<void> _delete(BuildContext context) async {
    // The screen's context: this row leaves the list as soon as it's deleted.
    final host = Navigator.of(context).context;
    try {
      await onDelete();
    } catch (e) {
      host.showErrorSnackbar(planningErrorMessage(mapPlanningError(e)));
      return;
    }
    host.showInfoSnackbar(
      'Deleted ${entry.title}',
      actionLabel: 'Undo',
      onAction: () async {
        try {
          await onRestore();
        } catch (e) {
          host.showErrorSnackbar(planningErrorMessage(mapPlanningError(e)));
        }
      },
    );
  }

  Future<void> _menu(BuildContext context, Offset at) async {
    final action = await showGlassMenu<_EntryAction>(
      context: context,
      // Grown from the finger, as a long-press menu should be.
      anchorRect: Rect.fromCenter(center: at, width: 44, height: 44),
      items: [
        if (onSendInChat != null)
          const GlassMenuItem(
            value: _EntryAction.sendInChat,
            icon: Icons.send_rounded,
            label: 'Send in chat',
          ),
        GlassMenuItem(
          value: _EntryAction.pin,
          icon: entry.pinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
          label: _pinLabel,
        ),
        if (canDelete)
          const GlassMenuItem(
            value: _EntryAction.delete,
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            destructive: true,
            dividerAbove: true,
          ),
      ],
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case _EntryAction.sendInChat:
        await onSendInChat?.call();
      case _EntryAction.pin:
        await _togglePin(context);
      case _EntryAction.delete:
        await _delete(context);
    }
  }

  Widget _swipeBackground(BuildContext context, {required bool delete}) {
    final scheme = Theme.of(context).colorScheme;
    final bg = delete ? scheme.errorContainer : scheme.primaryContainer;
    final fg = delete ? scheme.onErrorContainer : scheme.onPrimaryContainer;
    return Container(
      padding: Spacing.horizontalMd,
      color: bg,
      alignment: delete ? Alignment.centerLeft : Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            delete
                ? Icons.delete_outline_rounded
                : (entry.pinned
                    ? Icons.push_pin_outlined
                    : Icons.push_pin_rounded),
            color: fg,
          ),
          const Gap(Spacing.xs),
          Text(delete ? 'Delete' : _pinLabel, style: TextStyle(color: fg)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Merged, so the actions sit on the row a screen reader focuses
    // (the row merges its own title and line), not on the list around it.
    final actions = MergeSemantics(
      child: Semantics(
        customSemanticsActions: {
          if (onSendInChat != null)
            const CustomSemanticsAction(label: 'Send in chat'): () =>
                onSendInChat!(),
          CustomSemanticsAction(label: _pinLabel): () => _togglePin(context),
          if (canDelete)
            const CustomSemanticsAction(label: 'Delete'): () => _delete(context),
        },
        child: GestureDetector(
          onLongPressStart: (d) => _menu(context, d.globalPosition),
          child: child,
        ),
      ),
    );
    if (!swipe) return actions;
    return Dismissible(
      key: ValueKey('entry-${entry.id}'),
      direction:
          canDelete
              ? DismissDirection.horizontal
              : DismissDirection.endToStart,
      background: _swipeBackground(context, delete: true), // swipe right
      secondaryBackground: _swipeBackground(
        context,
        delete: false,
      ), // swipe left
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          await _togglePin(context);
          return false; // pinning keeps the plan on screen
        }
        // The delete takes the plan off the list itself (and puts it back if
        // it fails), so the swipe never leaves a dismissed widget behind.
        await _delete(context);
        return false;
      },
      child: actions,
    );
  }
}
