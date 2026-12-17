// Contacts phase 2 (docs/superpowers/specs/2026-12-11-contacts-design.md):
// the Contacts block, "who to call" kept with the plan (the caterer, the
// midwife, the hotel). Each contact is an item of the block; its card is
// checked by the server's one rule (public.contact_card_ok).
//
// Built from the shared contact pieces in lib/core/contacts: the avatar, the
// form (choose from the phone or type it in) and the actions sheet. The rows
// move as a checklist's do: they grow in, fold away when removed and glide
// back on Undo, and a handle (or Move up / Move down) reorders them.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/contacts/contact_actions_sheet.dart';
import 'package:attune/core/contacts/contact_avatar.dart';
import 'package:attune/core/contacts/contact_form_sheet.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../planning_contact_share.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'planning_item_meta.dart' show PlanningItemBox;

class ContactsBlockView extends ConsumerStatefulWidget {
  const ContactsBlockView({
    super.key,
    required this.args,
    required this.block,
    this.menu,
  });

  final PlanningEntryArgs args;
  final PlanningBlock block;

  /// The block's options menu, at the end of the heading row.
  final Widget? menu;

  @override
  ConsumerState<ContactsBlockView> createState() => _ContactsBlockViewState();
}

class _ContactsBlockViewState extends ConsumerState<ContactsBlockView> {
  // A drag of one row by its handle, as a checklist's: which row, how far
  // it has been pulled. The move lands on release.
  String? _dragId;
  double _dragDy = 0;

  PlanningEntryController get _ctl =>
      ref.read(planningEntryProvider(widget.args).notifier);

  /// The contacts in order (items without a card, which the server never
  /// writes here, are left out).
  List<PlanningItem> get _rows => [
    for (final i in widget.block.items)
      if (i.contact != null) i,
  ];

  Future<void> _guard(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  Future<void> _add() async {
    final card = await showContactFormSheet(
      context,
      title: AppLocalizations.of(context)!.planning_tableAddContactTitle,
      saveLabel: AppLocalizations.of(context)!.planning_tableAddContactSave,
    );
    if (card == null || !mounted) return;
    // One id for this contact, so a retry can't add it twice.
    final id = const Uuid().v4();
    await _guard(() => _ctl.saveContact(widget.block.id, id: id, card: card));
  }

  Future<void> _edit(PlanningItem item) async {
    final card = await showContactFormSheet(
      context,
      initial: item.contact,
      title: AppLocalizations.of(context)!.planning_tableEditContact,
      saveLabel: AppLocalizations.of(context)!.commonSave,
    );
    if (card == null || !mounted || card == item.contact) return;
    try {
      await _ctl.saveContact(widget.block.id, existing: item, card: card);
    } on PlanningStaleVersion {
      if (mounted) context.showInfoSnackbar(planningItemChangedMessage(context));
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  Future<void> _remove(PlanningItem item) async {
    final index = widget.block.items.indexOf(item);
    await _guard(() => _ctl.deleteItem(widget.block.id, item.id));
    if (!mounted) return;
    context.showInfoSnackbar(
      AppLocalizations.of(context)!.planning_contactsRemoved(item.contact?.name ?? item.text),
      actionLabel: AppLocalizations.of(context)!.planning_entryUndo,
      onAction:
          () => _guard(
            () => _ctl.restoreItem(widget.block.id, item.id, index: index),
          ),
    );
  }

  Future<void> _open(PlanningItem item) async {
    final card = item.contact;
    if (card == null) return;
    await showContactActionsSheet(
      context,
      card: card,
      extraActions: [
        ...planningSendInChatAction(
          context,
          ref,
          widget.args.relationshipId,
          card,
        ),
        ContactExtraAction(
          key: const ValueKey('contact-edit'),
          label: AppLocalizations.of(context)!.planning_tableEditContact,
          icon: Icons.edit_outlined,
          onTap: () => _edit(item),
        ),
        ContactExtraAction(
          key: const ValueKey('contact-remove'),
          label: AppLocalizations.of(context)!.planning_contactsRemoveFromPlan,
          icon: Icons.delete_outline_rounded,
          onTap: () => _remove(item),
        ),
      ],
    );
  }

  /// Moves [item] [steps] places. The item after which it lands is the one
  /// shown just before its new place.
  Future<void> _reorder(PlanningItem item, int steps) async {
    final list = _rows;
    final from = list.indexWhere((i) => i.id == item.id);
    if (from < 0 || steps == 0) return;
    final to = (from + steps).clamp(0, list.length - 1);
    if (to == from) return;
    final rest = [...list]..removeAt(from);
    final afterId = to == 0 ? null : rest[to - 1].id;
    await _guard(() => _ctl.moveItem(widget.block.id, item, afterId));
  }

  void _dragEnd(PlanningItem item, double rowHeight) {
    final steps = rowHeight <= 0 ? 0 : (_dragDy / rowHeight).round();
    setState(() {
      _dragId = null;
      _dragDy = 0;
    });
    _reorder(item, steps);
  }

  Widget _row(PlanningItem item, {required bool up, required bool down}) {
    final card = item.contact!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phone = card.firstPhone;
    final summary = [
      card.name,
      if (card.displayRole != null) card.displayRole!,
    ].join(', ');
    return Dismissible(
      key: ValueKey('contact-item-${item.id}'),
      direction:
          DismissDirection
              .startToEnd, // swipe right = remove, as everywhere in Planning
      background: Container(
        alignment: Alignment.centerLeft,
        padding: Spacing.horizontalMd,
        color: scheme.errorContainer,
        child: Icon(
          Icons.delete_outline_rounded,
          color: scheme.onErrorContainer,
        ),
      ),
      // The remove takes the row away itself (and puts it back if it fails),
      // so the swipe never leaves a dismissed widget in the tree.
      confirmDismiss: (_) async {
        await _remove(item);
        return false;
      },
      child: Builder(
        builder:
            (rowContext) => Transform.translate(
              offset: Offset(0, _dragId == item.id ? _dragDy : 0),
              child: PlanningItemBox(
                boxKey: ValueKey('contact-item-box-${item.id}'),
                children: [
                  Expanded(
                    child: Semantics(
                      container: true,
                      button: true,
                      label: summary,
                      hint: AppLocalizations.of(context)!.planning_contactsOpenHint,
                      excludeSemantics: true,
                      onTap: () => _open(item),
                      customSemanticsActions: {
                        if (up)
                          CustomSemanticsAction(label: AppLocalizations.of(context)!.planning_entScrBlockUp):
                              () => _reorder(item, -1),
                        if (down)
                          CustomSemanticsAction(label: AppLocalizations.of(context)!.planning_entScrBlockDown):
                              () => _reorder(item, 1),
                      },
                      child: InkWell(
                        key: ValueKey('contact-row-${item.id}'),
                        onTap: () => _open(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Spacing.smMd,
                            vertical: Spacing.sm,
                          ),
                          child: Row(
                            children: [
                              ContactAvatar(card: card, size: 40),
                              const Gap(Spacing.smMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      card.name,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    if (card.displayRole != null)
                                      Text(
                                        card.displayRole!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Quick buttons when there's a number: call and text.
                  if (phone != null) ...[
                    IconButton(
                      key: ValueKey('contact-quick-call-${item.id}'),
                      tooltip: AppLocalizations.of(context)!.planning_contactCall(card.name),
                      icon: Icon(Icons.call_outlined, color: scheme.primary),
                      onPressed:
                          () => openContactLink(
                            context,
                            ContactLinks.call(phone),
                            ContactLinks.callFailed,
                          ),
                    ),
                    IconButton(
                      key: ValueKey('contact-quick-text-${item.id}'),
                      tooltip: AppLocalizations.of(context)!.planning_contactsText(card.name),
                      icon: Icon(Icons.sms_outlined, color: scheme.primary),
                      onPressed:
                          () => openContactLink(
                            context,
                            ContactLinks.text(phone),
                            ContactLinks.textFailed,
                          ),
                    ),
                  ],
                  if (up || down)
                    ExcludeSemantics(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart:
                            (_) => setState(() {
                              _dragId = item.id;
                              _dragDy = 0;
                            }),
                        onVerticalDragUpdate:
                            (d) => setState(() => _dragDy += d.delta.dy),
                        onVerticalDragEnd:
                            (_) => _dragEnd(item, rowContext.size?.height ?? 0),
                        onVerticalDragCancel:
                            () => setState(() {
                              _dragId = null;
                              _dragDy = 0;
                            }),
                        child: Tooltip(
                          message: AppLocalizations.of(context)!.planning_checklistReorder,
                          child: Padding(
                            padding: const EdgeInsets.all(Spacing.smMd),
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              color: scheme.outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Watched so Send in chat (and the chat's name) are known before a row
    // is tapped.
    ref.watch(planningContactSendEnabledProvider);
    ref.watch(coupleNameProvider(widget.args.relationshipId));
    final rows = _rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Block headings share one look: the Date block's (smaller, not bold).
        Row(
          children: [
            Expanded(
              child: Text(
                widget.block.title ?? AppLocalizations.of(context)!.planning_toolTrayContacts,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (widget.menu != null) widget.menu!,
          ],
        ),
        const Gap(Spacing.md),
        if (rows.isEmpty)
          Padding(
            key: const ValueKey('contacts-empty'),
            padding: const EdgeInsets.only(bottom: Spacing.sm),
            child: Text(
              AppLocalizations.of(context)!.planning_contactsEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        // Contacts grow in, fold away when removed, and glide back on Undo.
        AnimatedKeyedColumn(
          cascadeIn: true,
          cascadeDelay: const Duration(milliseconds: 150),
          cascadeStep: const Duration(milliseconds: 90),
          children: [
            for (var n = 0; n < rows.length; n++)
              _row(rows[n], up: n > 0, down: n < rows.length - 1),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('contacts-add'),
            icon: const Icon(Icons.person_add_alt_outlined),
            label: Text(AppLocalizations.of(context)!.planning_tableAddContactTitle),
            onPressed: _add,
          ),
        ),
      ],
    );
  }
}
