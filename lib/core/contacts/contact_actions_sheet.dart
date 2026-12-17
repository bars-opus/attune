import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/contacts/contact_avatar.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_card_files.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// One more thing a place can do with a contact, below the shared actions
/// (Planning's "Send in chat", later phases). [onTap] runs after the sheet
/// is put away.
class ContactExtraAction {
  const ContactExtraAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Key? key;
}

/// The links behind each action, kept apart so they can be tested.
abstract final class ContactLinks {
  /// [phone] without the spaces and brackets before its first digit or
  /// "+" (a pasted "(+233) 24 …" or " +233 …").
  static String _lead(String phone) =>
      phone.replaceFirst(RegExp(r'^[\s(]+'), '');

  /// The digits and a leading + only: what a dialler takes. A "+" after
  /// leading spaces or "(" is kept.
  static String dialable(String phone) {
    final digits = ContactCard.digitsOf(phone);
    return _lead(phone).startsWith('+') ? '+$digits' : digits;
  }

  static Uri call(String phone) => Uri(scheme: 'tel', path: dialable(phone));
  static Uri text(String phone) => Uri(scheme: 'sms', path: dialable(phone));

  /// wa.me takes the full international number as digits only, so only a
  /// number written that way ("+233 …" or "00233 …") has a link; a leading
  /// 00 is dropped. A local number ("024 …") has none (null): wa.me would
  /// call it invalid.
  static Uri? whatsApp(String phone) {
    final lead = _lead(phone);
    final digits = ContactCard.digitsOf(phone);
    if (lead.startsWith('+')) return Uri.parse('https://wa.me/$digits');
    if (lead.startsWith('00') && digits.length > 2) {
      return Uri.parse('https://wa.me/${digits.substring(2)}');
    }
    return null;
  }

  static Uri email(String address) =>
      Uri(scheme: 'mailto', path: address.trim());

  /// What a failed launch says, the same wherever a contact is (the sheet,
  /// a Planning row's quick buttons).
  static const callFailed = ContactFailure.call;
  static const textFailed = ContactFailure.text;
}

/// Which launch failed; the snackbar words come from the language files.
enum ContactFailure {
  call,
  text,
  whatsApp,
  email;

  String message(AppLocalizations l) => switch (this) {
    ContactFailure.call => l.core_contactCallFailed,
    ContactFailure.text => l.core_contactTextFailed,
    ContactFailure.whatsApp => l.core_contactWhatsAppFailed,
    ContactFailure.email => l.core_contactEmailFailed,
  };
}

/// Opens [uri] (a call, a text, WhatsApp, an email) in the app that takes
/// it; says [failure] in a snackbar when none can. Shared by the actions
/// sheet and Planning's contact rows.
Future<void> openContactLink(
  BuildContext context,
  Uri uri,
  ContactFailure failure,
) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    _say(context, failure.message(AppLocalizations.of(context)!));
  }
}

/// Opens what can be done with [card] (Contacts design 2026-12-11): call,
/// text or WhatsApp each number, email each address, copy any of them, and
/// save the person to the phone's contacts (a .vcf through the share sheet,
/// so no Contacts permission). Only what applies is shown: no number, no
/// Call. [extraActions] come last. Shared by chat and Planning.
Future<void> showContactActionsSheet(
  BuildContext context, {
  required ContactCard card,
  List<ContactExtraAction> extraActions = const [],
}) async {
  final rows =
      card.phones.length + card.emails.length + 1 + extraActions.length;
  final picked =
      await BottomSheetUtils.showDocumentationBottomSheet<ContactExtraAction>(
        context: context,
        backgroundColor: Theme.of(context).colorScheme.neutral,
        padding: Spacing.md,
        maxHeight: 220.0 + rows * 84.0,
        widget: ContactActionsView(card: card, extraActions: extraActions),
      );
  picked?.onTap();
}

/// The content of [showContactActionsSheet]: a header with the person, a
/// row per number and per address, Save to my contacts, then the extras
/// (a tap on one pops the sheet with it).
class ContactActionsView extends StatelessWidget {
  const ContactActionsView({
    super.key,
    required this.card,
    this.extraActions = const [],
  });

  final ContactCard card;
  final List<ContactExtraAction> extraActions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: AppLocalizations.of(context)!.core_contactSheetTitle, close: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.xl),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.md),
                child: Row(
                  children: [
                    ContactAvatar(card: card, size: 48),
                    const SizedBox(width: Spacing.smMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (card.displayRole != null)
                            Text(
                              card.displayRole!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < card.phones.length; i++)
                _ValueRow(
                  key: ValueKey('contact-phone-$i'),
                  icon: Icons.phone_outlined,
                  value: card.phones[i],
                  actions: [
                    _RowAction(
                      key: ValueKey('contact-call-$i'),
                      icon: Icons.call_outlined,
                      tooltip: AppLocalizations.of(context)!.core_contactCallTooltip(card.phones[i]),
                      onPressed:
                          () => _open(
                            context,
                            ContactLinks.call(card.phones[i]),
                            ContactLinks.callFailed,
                          ),
                    ),
                    _RowAction(
                      key: ValueKey('contact-text-$i'),
                      icon: Icons.sms_outlined,
                      tooltip: AppLocalizations.of(context)!.core_contactTextTooltip(card.phones[i]),
                      onPressed:
                          () => _open(
                            context,
                            ContactLinks.text(card.phones[i]),
                            ContactLinks.textFailed,
                          ),
                    ),
                    // Only for a number in international form (M-1).
                    if (ContactLinks.whatsApp(card.phones[i]) case final wa?)
                      _RowAction(
                        key: ValueKey('contact-whatsapp-$i'),
                        icon: Icons.chat_outlined,
                        tooltip: AppLocalizations.of(context)!.core_contactWhatsAppTooltip(card.phones[i]),
                        onPressed:
                            () => _open(
                              context,
                              wa,
                              ContactFailure.whatsApp,
                            ),
                      ),
                    _RowAction(
                      key: ValueKey('contact-copy-phone-$i'),
                      icon: Icons.copy_rounded,
                      tooltip: AppLocalizations.of(context)!.core_contactCopyTooltip(card.phones[i]),
                      onPressed:
                          () => _copy(
                            context,
                            card.phones[i],
                            AppLocalizations.of(context)!.core_contactNumberCopied,
                          ),
                    ),
                  ],
                ),
              for (var i = 0; i < card.emails.length; i++)
                _ValueRow(
                  key: ValueKey('contact-email-$i'),
                  icon: Icons.mail_outline_rounded,
                  value: card.emails[i],
                  actions: [
                    _RowAction(
                      key: ValueKey('contact-send-email-$i'),
                      icon: Icons.send_outlined,
                      tooltip: AppLocalizations.of(context)!.core_contactEmailTooltip(card.emails[i]),
                      onPressed:
                          () => _open(
                            context,
                            ContactLinks.email(card.emails[i]),
                            ContactFailure.email,
                          ),
                    ),
                    _RowAction(
                      key: ValueKey('contact-copy-email-$i'),
                      icon: Icons.copy_rounded,
                      tooltip: AppLocalizations.of(context)!.core_contactCopyTooltip(card.emails[i]),
                      onPressed:
                          () => _copy(
                            context,
                            card.emails[i],
                            AppLocalizations.of(context)!.core_contactEmailCopied,
                          ),
                    ),
                  ],
                ),
              _ActionRow(
                key: const ValueKey('contact-save'),
                icon: Icons.person_add_alt_outlined,
                label: AppLocalizations.of(context)!.core_contactSaveToPhone,
                onTap: () => saveContactToPhone(context, card),
              ),
              for (final extra in extraActions)
                _ActionRow(
                  key: extra.key,
                  icon: extra.icon,
                  label: extra.label,
                  onTap: () => Navigator.of(context).pop(extra),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static Future<void> _open(
    BuildContext context,
    Uri uri,
    ContactFailure failure,
  ) =>
      openContactLink(context, uri, failure);

  static Future<void> _copy(
    BuildContext context,
    String value,
    String done,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) _say(context, done);
  }
}

void _say(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// "Save to my contacts": writes [card] as a vCard into a fresh temp
/// folder (removed again afterwards) and opens the share sheet, where the phone offers its Contacts
/// app. No Contacts permission is involved.
Future<void> saveContactToPhone(BuildContext context, ContactCard card) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin =
      box == null || !box.hasSize
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
  try {
    // The folder is deleted once the share sheet returns (the phone has
    // copied the file by then); sign-out clears any left behind.
    await ContactCardFiles.shareVCard(
      card,
      root: await ContactCardFiles.tempRoot(),
      share:
          (file) => Share.shareXFiles([file], sharePositionOrigin: origin),
    );
  } catch (_) {
    if (context.mounted) {
      _say(context, AppLocalizations.of(context)!.core_contactSaveFailed);
    }
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    super.key,
    required this.icon,
    required this.value,
    required this.actions,
  });

  final IconData icon;
  final String value;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return CardInkWell(
      enableFeedback: false,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.onSurfaceVariant, size: 20),
          const SizedBox(width: Spacing.smMd),
          Expanded(
            child: SelectableText(
              value,
              maxLines: 1,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          Wrap(spacing: Spacing.xs, children: actions),
        ],
      ),
    );
  }
}

class _RowAction extends StatelessWidget {
  const _RowAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CircleIconButton(
    icon: icon,
    tooltip: tooltip,
    size: 44,
    onPressed: onPressed,
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: CardInkWell(
        onTap: onTap,
        padding: const EdgeInsets.all(Spacing.md),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: Spacing.smMd),
            Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          ],
        ),
      ),
    );
  }
}
