import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Builds the six-action list (Reply/Copy/Star/Pin/Edit/Delete) for a
/// message's long-press menu — Edit and Delete are each omitted (not
/// shown-disabled) independently once [Message.canEdit]/[Message.canDelete]
/// is false, matching the design spec's "no dead menu item that invites a
/// confused tap" decision. The two are computed separately (not from one
/// shared boolean) because an Attune Assist message can disagree between
/// them — deletable under the ordinary five-minute-sender rule but never
/// editable in place (spec §5.3). Pure UI, no repository/Riverpod
/// dependency, no
/// presentation container of its own — the caller (MessageBubble, via
/// showFocusedActionMenu) owns how/where this list is displayed and all
/// mutation logic/error handling behind each callback.
///
/// [context] is used only for theming (the Delete tile's error color),
/// never to dismiss the menu: each tile pops via its OWN BuildContext,
/// obtained from a Builder placed inside the tile itself. That matters
/// because the context this function is called with belongs to the
/// long-press call site (MessageBubble), which in a real ChatScreen sits
/// inside a ListView that rebuilds while the overlay is open — by the
/// time an action is tapped that element can be deactivated, and
/// Navigator.of on a deactivated context throws "Looking up a
/// deactivated widget's ancestor is unsafe." Resolving from the tile's
/// own context instead always walks the live overlay tree and finds the
/// dialog route's navigator.
List<Widget> buildMessageActionItems({
  required BuildContext context,
  required Message message,
  required String currentUserId,
  required bool isStarred,
  required bool isPinned,
  required VoidCallback onReply,
  required VoidCallback onCopy,
  required VoidCallback onStar,
  required VoidCallback onUnstar,
  required VoidCallback onPin,
  required VoidCallback onUnpin,
  required VoidCallback onInfo,
  required VoidCallback onAskAttune,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
  /// Spec §12's `ai_assist_enabled`, read by the CALLER through Task
  /// 5's capability service (`aiSessionCapabilitiesProvider`, field
  /// `.assist`) — never from `feature_flags`, whose SELECT policy
  /// hides every `ai_%` key from clients.
  ///
  /// **Defaults true: that is today's behaviour, and the default is
  /// load-bearing rather than tidy.** See the RULING 23 note at
  /// `canAskAttune` below.
  bool assistEnabled = true,
  // Spec 7 (B1): a received "I noticed…" note can be kept in the jar.
  bool isInJar = false,
  VoidCallback? onSaveToJar,
  VoidCallback? onRemoveFromJar,
  // #37: copies the message's first web link; null hides the item.
  VoidCallback? onCopyLink,
  // Opens an edited message's history (the full-size path to what the
  // small "edited" label opens); shown only for an edited, server-backed
  // row that is not a system notice. Null hides the item.
  VoidCallback? onShowEditHistory,
  // Subscriptions phase 3: the caller's Plus mark beside "Ask Attune".
  Widget? askAttuneMark,
}) {
  final windowNow = DateTime.now();
  final canEdit = message.canEdit(
    currentUserId: currentUserId,
    now: windowNow,
  );
  final canDelete = message.canDelete(
    currentUserId: currentUserId,
    now: windowNow,
  );
  // AI Assistant spec §3's entry-eligibility gate, computed once here —
  // the same "compute once, pass down" shape canEdit/canDelete already
  // use — rather than an ad hoc check inline in the tile list below.
  //
  // RULING 23 (Plan D): [assistEnabled] is §12's `ai_assist_enabled`,
  // AND-ed with the per-message eligibility that was previously the
  // ONLY condition. Ask Attune was wired live with no feature flag
  // guarding it — the base spec's own recorded finding, confirmed by
  // Task 5 across all 16 `ChatFeatureFlags.` call sites, not something
  // Plan D introduced — and this is its fix.
  //
  // **It defaults TRUE, which is today's behaviour exactly.** This is
  // a pure function with no Riverpod (and must stay that way: its only
  // production caller, `MessageBubble`, is a deliberate
  // `StatelessWidget` — see that file's own note on not converting it
  // to a `ConsumerWidget`). The capability read therefore lands at the
  // caller, which resolves it from the provider container the same
  // one-shot way it already resolves `storyReadGatewayProvider`. A
  // caller that passes nothing — every existing test, and any future
  // non-chat reuse — gets the menu it gets today.
  final canAskAttune = assistEnabled && message.isEligibleForAskAttune;
  final hasEditHistory =
      onShowEditHistory != null &&
      message.editedAt != null &&
      !message.isDeleted &&
      !message.id.startsWith('_local_') &&
      !message.isSystemNotice;
  final errorColor = Theme.of(context).colorScheme.error;

  /// Pops the menu using [tileContext] — the tile's own, always-live
  /// context — then runs the action.
  Widget item({
    required Widget leading,
    required String title,
    required VoidCallback onSelected,
    Widget? trailing,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // The focused action menu design intentionally uses the app's legacy
    // onBackground + withOpacity token pairing here.
    // ignore: deprecated_member_use
    final titleColor = colorScheme.onBackground.withOpacity(
      OpacityTokens.medium,
    );

    return Builder(
      builder:
          (tileContext) => ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            minLeadingWidth: 24,
            horizontalTitleGap: 10,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: leading,
            trailing: trailing,
            title: Text(
              title,
              style: textTheme.bodyMedium?.copyWith(
                color: titleColor,
                fontSize: 14.sp,
              ),
            ),
            onTap: () {
              Navigator.of(tileContext).pop();
              onSelected();
            },
          ),
    );
  }

  final createdAt = message.createdAt;
  final now = DateTime.now();
  final isToday =
      createdAt.year == now.year &&
      createdAt.month == now.month &&
      createdAt.day == now.day;
  final timestampStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    height: 1.15,
  );
  final timestampHeader = Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
    child: Align(
      alignment: Alignment.centerLeft,
      child:
          isToday
              ? Text(
                AppLocalizations.of(context)!.chat_todayAtTime(MyDateFormat.toTime(createdAt)),
                style: timestampStyle,
              )
              : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MyDateFormat.toWeekdayMonth(createdAt),
                    style: timestampStyle,
                  ),
                  const SizedBox(height: 2),
                  Text(MyDateFormat.toTime(createdAt), style: timestampStyle),
                ],
              ),
    ),
  );

  return [
    timestampHeader,
    AppDivider(),
    item(
      leading: const Icon(Icons.reply_outlined),
      title: AppLocalizations.of(context)!.chat_reply,
      onSelected: onReply,
    ),
    item(
      leading: const Icon(Icons.copy_outlined),
      title: AppLocalizations.of(context)!.chat_copy,
      onSelected: onCopy,
    ),
    if (onCopyLink != null)
      item(
        leading: const Icon(Icons.link_rounded),
        title: AppLocalizations.of(context)!.chat_copyLink,
        onSelected: onCopyLink,
      ),
    item(
      leading: const Icon(Icons.star_border),
      title: isStarred ? AppLocalizations.of(context)!.chat_unstar : AppLocalizations.of(context)!.chat_star,
      onSelected: isStarred ? onUnstar : onStar,
    ),
    item(
      leading: const Icon(Icons.push_pin_outlined),
      title: isPinned ? AppLocalizations.of(context)!.chat_unpin : AppLocalizations.of(context)!.chat_pin,
      onSelected: isPinned ? onUnpin : onPin,
    ),
    item(
      leading: const Icon(Icons.info_outline),
      title: AppLocalizations.of(context)!.chat_info,
      onSelected: onInfo,
    ),
    if (hasEditHistory)
      item(
        leading: const Icon(Icons.history_rounded),
        title: AppLocalizations.of(context)!.chat_editHistory,
        onSelected: onShowEditHistory,
      ),
    if (canAskAttune)
      item(
        leading: const Icon(Icons.auto_awesome_outlined),
        title: AppLocalizations.of(context)!.chat_askAttune,
        onSelected: onAskAttune,
        trailing: askAttuneMark,
      ),
    if (message.isAppreciation &&
        message.senderId != currentUserId &&
        !message.isDeleted &&
        (isInJar ? onRemoveFromJar : onSaveToJar) != null)
      item(
        leading: Icon(isInJar ? Icons.eco : Icons.eco_outlined),
        title: isInJar ? AppLocalizations.of(context)!.chat_jarRemove : AppLocalizations.of(context)!.chat_jarSave,
        onSelected: (isInJar ? onRemoveFromJar : onSaveToJar)!,
      ),
    if (canEdit)
      item(
        leading: const Icon(Icons.edit_outlined),
        title: AppLocalizations.of(context)!.chat_edit,
        onSelected: onEdit,
      ),
    if (canDelete)
      item(
        leading: Icon(Icons.delete_outline, color: errorColor),
        title: AppLocalizations.of(context)!.chat_delete,
        onSelected: onDelete,
      ),
  ];
}
