// Contacts phase 3 (docs/superpowers/specs/2026-12-11-contacts-design.md):
// the small Planning pieces that hold one contact outside a Contacts block,
// a table's Contact column and a to-do / checklist item. All of them are
// built on the shared contact pieces in lib/core/contacts (the avatar, the
// form that chooses from the phone or takes it typed in, the call link).
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/contacts/contact_actions_sheet.dart';
import 'package:attune/core/contacts/contact_avatar.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_form_sheet.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';

/// A form's contact row (an item's details, a table row's Contact column):
/// "Add a contact" when empty; the avatar, name and role once there is one,
/// with a clear button. A tap opens the shared contact form (choose from my
/// contacts, or type it in), filled in to edit.
class PlanningContactField extends StatelessWidget {
  const PlanningContactField({
    super.key,
    required this.contact,
    required this.onChanged,
    this.label,
  });

  final ContactCard? contact;

  /// The new contact, or null when it is taken off.
  final ValueChanged<ContactCard?> onChanged;

  /// A table column's name, shown over an empty field ("Caterer").
  final String? label;

  Future<void> _edit(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final card = await showContactFormSheet(
      context,
      initial: contact,
      title: contact == null ? l.planning_contactFieldAdd : l.planning_contactFieldEdit,
      saveLabel: contact == null ? l.planning_contactFieldAddSave : l.commonSave,
    );
    if (card != null && card != contact) onChanged(card);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final card = contact;
    return InfoRowWidget(
      key: const ValueKey('planning-contact-field'),
      icon: Icons.person_add_alt_outlined,
      leadingWidget: card == null ? null : ContactAvatar(card: card, size: 32),
      avatarRadius: card == null ? null : 32,
      showAvatar: false,
      pinAvatar: false,
      padAvatarTop: false,
      iconSize: 20.h,
      iconColor: scheme.primary,
      title: card?.name ?? (label == null ? l.planning_contactFieldAdd : label!),
      subtitle:
          card == null
              ? (label == null ? '' : l.planning_contactFieldNone)
              : (card.displayRole ?? label ?? ''),
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      showDivider: false,
      showTrailingArrow: card == null,
      trailing:
          card == null
              ? null
              : IconButton(
                key: const ValueKey('planning-contact-field-clear'),
                tooltip: l.planning_contactFieldRemove(card.name),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => onChanged(null),
              ),
      onTap: () => _edit(context),
    );
  }
}

/// A call button for [card] when it has a number: the Contacts block's quick
/// Call (the same tel: link and the same message when calls can't be made).
/// Nothing without a number.
class PlanningContactCallButton extends StatelessWidget {
  const PlanningContactCallButton({super.key, required this.card});

  final ContactCard? card;

  /// Whether [item]'s contact can be called.
  static bool shows(PlanningItem item) =>
      item.details.contact?.firstPhone != null;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = card;
    final phone = c?.firstPhone;
    if (c == null || phone == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: l.planning_contactCall(c.name),
      icon: Icon(
        Icons.call_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      onPressed:
          () => openContactLink(
            context,
            ContactLinks.call(phone),
            ContactLinks.callFailed,
          ),
    );
  }
}

/// A table's contact cell: a small avatar and the name, one line. Never a
/// number or an address. [onTap] opens what can be done with it.
class PlanningContactChip extends StatelessWidget {
  const PlanningContactChip({
    super.key,
    required this.card,
    required this.onTap,
  });

  final ContactCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: card.name,
    hint: AppLocalizations.of(context)!.planning_contactChipHint,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadiusTokens.smAll,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ContactAvatar(card: card, size: 24),
            const Gap(Spacing.xs),
            Flexible(
              child: Text(
                card.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
