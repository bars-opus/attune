import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/routing/app_router.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A plan shared in the chat (owner 2026-12-11): its category's icon on
/// the category colour, the plan's title and its category. The title comes
/// from the card; the message text is the caption, drawn under the card by
/// the bubble (20270110101200). Tap to open the
/// plan, as a goal notice opens its plan. A plan removed for good says so
/// and opens nothing.
class ChatPlanCard extends StatelessWidget {
  const ChatPlanCard({
    super.key,
    required this.message,
    required this.color,
    this.onClose,
  });

  final Message message;

  /// The card about to be sent, in the caption sheet (owner 2026-12-11):
  /// a close in the chevron's place, which puts the sheet away; the card
  /// itself opens nothing there.
  final VoidCallback? onClose;

  /// The bubble's text colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final card = message.planCard ?? const <String, dynamic>{};
    final entryId = message.planningEntryId;
    final title = message.planTitle ?? AppLocalizations.of(context)!.chat_plan;
    // Blank reads as missing: a plan sent from its own menu before the
    // category list has loaded draws the plain card until the server's
    // row lands.
    String? field(String key) {
      final v = card[key];
      return v is String && v.isNotEmpty ? v : null;
    }

    final category = field('category_name');
    final icon = field('category_icon');
    final token = field('category_color');
    final removed = entryId == null && !message.isSending;
    final subtitle =
        removed
            ? AppLocalizations.of(context)!.chat_planRemoved
            : (category == null ? AppLocalizations.of(context)!.chat_plan : AppLocalizations.of(context)!.chat_planIn(category));
    final theme = Theme.of(context);

    // Fills the width it is given (the bubble's, the caption sheet's), so
    // the chevron always sits on the right edge however long the title or
    // caption is (owner 2026-12-11).
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 200),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color:
                  token == null
                      ? theme.colorScheme.primary
                      : planningCategoryFill(context, token),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon == null ? Icons.event_note_rounded : planningIcon(icon),
              size: 22,
              color: theme.colorScheme.surface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          if (onClose case final close?) ...[
            const SizedBox(width: 8),
            IconButton(
              key: const ValueKey('chat-plan-close'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: close,
              // On a neutral circle, as the reply's close (owner
              // 2026-12-12); the tap target stays 44 dp.
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.neutral,
                fixedSize: const Size.square(32),
                minimumSize: const Size.square(32),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: color.withValues(alpha: 0.7),
              ),
            ),
          ] else if (!removed) ...[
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

    // About to be sent: read as it shows, the close its own button.
    if (onClose != null) return body;
    if (removed || entryId == null) {
      return Semantics(
        label: '$title. $subtitle',
        excludeSemantics: true,
        child: body,
      );
    }
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      hint: AppLocalizations.of(context)!.chat_planOpensHint,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('chat-plan-${message.clientMessageId}'),
        behavior: HitTestBehavior.opaque,
        onTap:
            () => GoRouter.of(context).push(
              RouteNames.planningEntry,
              extra: (relationshipId: message.relationshipId, entryId: entryId),
            ),
        child: body,
      ),
    );
  }
}

/// A shared plan's category icon on its colour, at a reply's size (owner
/// 2026-12-11): the reply bar and its flight show what was replied to, as
/// a photo's reply shows the photo.
class ReplyPlanIcon extends StatelessWidget {
  const ReplyPlanIcon({super.key, required this.card});

  /// The plan message's card (category_icon, category_color).
  final Map<String, dynamic> card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = card['category_icon'];
    final token = card['category_color'];
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color:
            token is String && token.isNotEmpty
                ? planningCategoryFill(context, token)
                : theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon is String && icon.isNotEmpty
            ? planningIcon(icon)
            : Icons.event_note_rounded,
        size: 18,
        color: theme.colorScheme.surface,
      ),
    );
  }
}
