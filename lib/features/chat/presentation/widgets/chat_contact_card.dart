import 'package:attune/core/contacts/contact_actions_sheet.dart';
import 'package:attune/core/contacts/contact_avatar.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A contact shared in the chat (Contacts phase 1, 2026-12-11): initials,
/// the name, what they do and their first number (or email). Tap to call,
/// text, WhatsApp, email, copy or save them (the shared actions sheet). A
/// card the server no longer has says so and opens nothing.
class ChatContactCard extends StatelessWidget {
  const ChatContactCard({
    super.key,
    required this.message,
    required this.color,
  });

  final Message message;

  /// The bubble's text colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final card = message.contactCard;
    final name =
        card?.name.trim().isNotEmpty == true
            ? card!.name.trim()
            : (message.content.trim().isEmpty
                ? AppLocalizations.of(context)!.chat_contact
                : message.content.trim());
    final missing = card == null;
    final reach = card?.firstPhone ?? card?.firstEmail;
    final lines = <String>[
      if (missing) AppLocalizations.of(context)!.chat_contactGone,
      if (card?.displayRole != null) card!.displayRole!,
      if (reach != null) reach,
    ];
    final theme = Theme.of(context);

    final body = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 240),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ContactAvatar(card: card ?? ContactCard(name: name)),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                for (final line in lines) ...[
                  const SizedBox(height: 2),
                  Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!missing) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: color.withValues(alpha: 0.7),
            ),
          ],
        ],
      ),
    );

    final label = [AppLocalizations.of(context)!.chat_contactCardLabel(name), ...lines].join('. ');
    if (missing) {
      return Semantics(label: label, excludeSemantics: true, child: body);
    }
    return Semantics(
      button: true,
      label: label,
      hint: AppLocalizations.of(context)!.chat_contactCardHint,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('chat-contact-${message.clientMessageId}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => showContactActionsSheet(context, card: card),
        child: body,
      ),
    );
  }
}
