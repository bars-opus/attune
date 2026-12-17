import 'package:attune/app/routing/app_router.dart';
import 'live_message_motion.dart';
import 'emoji_message_content.dart';
import 'package:attune/features/chat/presentation/widgets/chat_file_tile.dart';
import 'package:attune/features/chat/presentation/widgets/chat_contact_card.dart';
import 'package:attune/features/chat/presentation/widgets/chat_plan_card.dart';
import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/icon_crossfade.dart';
import 'package:attune/core/utils/animations/animated_scale_fade.dart';
import 'package:attune/core/widgets/focused_action_menu.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/core/widgets/universal_bubble.dart';
import 'package:attune/features/chat/presentation/day_look/day_hat.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:attune/features/chat/presentation/state/voice_playback_controller.dart';
import 'package:attune/features/stories/data/story_read_repository.dart';
import 'package:attune/features/stories/presentation/providers/story_providers.dart';
import 'package:attune/features/stories/presentation/screens/story_reel_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/utils/streak_replay_window.dart';
import 'package:attune/features/chat/presentation/widgets/message_actions_sheet.dart';
import 'package:attune/features/chat/presentation/widgets/linkified_message_text.dart';
import 'package:attune/features/chat/presentation/widgets/chat_media_group.dart';
import 'package:attune/features/chat/presentation/widgets/message_status_rule.dart';
import 'package:attune/features/chat/presentation/widgets/resolved_media_url.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_placeholder.dart';
import 'package:attune/features/chat/presentation/widgets/chat_cached_picture.dart';
import 'package:attune/features/chat/presentation/screens/message_info_screen.dart';
import 'package:attune/features/ai_assistant/presentation/screens/ask_attune_mode_sheet.dart';
import 'package:attune/features/chat/presentation/widgets/video_message_thumbnail.dart';
import 'package:attune/features/chat/presentation/widgets/voice_message_player.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxHitTestEntry, BoxHitTestResult, RenderProxyBox;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:io';
import 'package:attune/features/chat/presentation/widgets/streak_bubble.dart';
import 'package:attune/features/chat/presentation/screens/streak_viewer_screen.dart';
import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:attune/features/location/presentation/widgets/live_location_bubble.dart';
import 'package:attune/features/location/presentation/widgets/location_request_bubble.dart';
import 'package:attune/features/location/presentation/widgets/place_update_bubble.dart';
import 'package:attune/features/games/presentation/widgets/game_trail_line.dart';
import 'package:attune/features/ai_assistant/presentation/widgets/attune_assist_bubble.dart';
import 'package:attune/features/chat/utils/chat_log.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A local media path only if the file is still there.
///
/// localMediaPath points at a CACHE file: the OS reclaims app caches under
/// storage pressure, and a recording is cleaned up once uploaded. Callers
/// preferred it unconditionally over the signed URL, so once the file went
/// away the player was handed a path to nothing — DeviceFileSource then
/// fails with
///
///   PlatformException(DarwinAudioError, ... AVPlayerItem.Status.failed on
///   setSourceUrl: error("Failed to set playerItem"))
///
/// while a perfectly good uploaded copy sat beside it. Returning null lets
/// the caller fall through to that copy.
///
/// Synchronous on purpose: build() cannot await, and an async probe would
/// flash the wrong source for a frame.
String? _playableLocalPath(String? path) {
  if (path == null) return null;
  return File(path).existsSync() ? path : null;
}

/// Tap-through for a story reply's quote block (Task 6, spec §5.4).
///
/// Resolves [storyItemId] through [StoryReadGateway.getReplyTarget],
/// which is a direct RLS-gated read of `story_items` — the SAME
/// deleted/cross-relationship filter (`story_items_read_members`,
/// 20260938020000) that already hides the row this quote's durable
/// `quoted_text` snapshot survived (spec: "the FK is ON DELETE SET
/// NULL... quoted_text survives"). A null result is therefore not a
/// distinguishable error to interpret here — it IS "no longer
/// available," matching the insert trigger's own one-generic-message
/// anti-enumeration posture (20260939010000's header) rather than a
/// second, looser story-availability check invented client-side.
///
/// Opens [StoryReelScreen.forDay] rather than the author-scoped
/// constructor: an expired-but-undeleted story still opens from its
/// calendar day (spec §5.4, "expiry alone does not break the link"),
/// and day mode is the ONLY constructor that includes expired items
/// (`storyDayItemsProvider`'s own contract) — the author-scoped reel
/// would silently show nothing for exactly the case this exists to
/// handle. Starts at the quoted story itself (`initialStoryItemId`), not
/// the day's first item.
///
/// Reads the provider container directly (`ProviderScope.containerOf`,
/// the same one-shot-read-from-a-tap-callback pattern already used by
/// `delete_account_action.dart`/`logout_action.dart`) rather than
/// converting [MessageBubble] to a ConsumerWidget: this is the single
/// interactive spot in an otherwise stateless bubble, mirroring how
/// this same file already scopes a `Consumer` narrowly around
/// VoiceMessagePlayer rather than widening the whole class.
Future<void> _openStoryQuote(BuildContext context, String storyItemId) async {
  final container = ProviderScope.containerOf(context, listen: false);
  StoryReplyTarget? target;
  try {
    target = await container
        .read(storyReadGatewayProvider)
        .getReplyTarget(storyItemId: storyItemId);
  } catch (_) {
    target = null;
  }
  if (!context.mounted) return;

  if (target == null) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.chat_storyGone)));
    return;
  }

  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder:
          (_) => StoryReelScreen.forDay(
            relationshipId: target!.relationshipId,
            occurredOn: target.occurredOn,
            initialStoryItemId: storyItemId,
          ),
    ),
  );
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.conversation,
    this.onGameTap,
    this.onShareLocation,
    this.onRetry,
    this.onRemove,
    this.showStatus = true,
    this.showLatestTimestamp = false,
    this.showTimestamp = true,
    this.timestampRevealOffset = 0,
    this.timestampRevealListenable,
    this.onTimestampRevealChanged,
    this.onReply,
    this.onJumpToParent,
    this.isHighlighted = false,
    this.parentDeleted = false,
    this.parentIsMine,
    this.currentUserId,
    this.viewerUserId,
    this.isStarred = false,
    this.isPinned = false,
    this.isInJar = false,
    this.onOpenJar,
    this.onSaveToJar,
    this.onRemoveFromJar,
    this.onCopy,
    this.onCopyLink,
    this.onStar,
    this.onUnstar,
    this.onPin,
    this.onUnpin,
    this.onEdit,
    this.onDelete,
    this.onShowEditHistory,
    this.onReact,
    this.onReactionFlight,
    this.onRemoveReaction,
    this.onImageTap,
    this.onVideoTap,
    this.onCancelSend,
    this.onStreakViewSpent,
    this.isGrouped = false,
    this.isGroupedWithPrevious = false,
    this.mediaGroup = const [],
    this.bubbleFillKey,
    this.reactionImpactToken = 0,
    this.animateEmojiArrival = false,
    this.emojiPlaybackEnabled = true,
    this.assistEnabled = true,
  });

  final Message message;
  final bool animateEmojiArrival;
  final bool emojiPlaybackEnabled;

  /// Spec §12's `ai_assist_enabled` (Plan D RULING 23): whether the
  /// long-press menu may offer "Ask Attune" at all.
  ///
  /// Resolved by the CALLER, not here, and that follows this file's own
  /// established division rather than inventing one: [MessageBubble] is
  /// a deliberate `StatelessWidget` (see `_openStoryQuote`'s note on
  /// not converting it to a `ConsumerWidget`), and `ChatScreen` already
  /// resolves every other capability this way — `showAttachImage`,
  /// `showTranslator`, `showVoiceMessage` and the composer's own AI
  /// button all come from `ref.watch` at that one site. The capability
  /// is read there through Task 5's `aiSessionCapabilitiesProvider`,
  /// never from `feature_flags` (whose SELECT policy hides every
  /// `ai_%` key from clients — PF2).
  ///
  /// **Defaults true, which is today's behaviour exactly.** Every
  /// existing call site and test keeps the menu it has; only
  /// `ChatScreen` passes a resolved value.
  ///
  /// Not a gate. §12: "A client flag alone is insufficient." The
  /// ai-assist edge function enforces the same flag server-side, so
  /// this only decides whether to offer a door.
  final bool assistEnabled;

  /// True when this message immediately follows another from the SAME
  /// sender with no reply from the other side (or day boundary) in
  /// between — ChatScreen's _MessageList computes this by comparing
  /// against the next-older message in state.messages. Collapses the
  /// bubble's own built-in vertical padding to 0 so a consecutive run of
  /// same-sender bubbles sits flush together, WhatsApp/iMessage-style; the
  /// list's own per-item spacing (chat_screen.dart) handles the normal gap
  /// that returns once the sender switches. Defaults to false so every
  /// other MessageBubble call site (tests, anywhere not doing grouping)
  /// keeps the original fixed spacing unchanged.
  final bool isGrouped;

  /// True when this message has a same-sender neighbor below it on screen.
  /// ChatScreen passes this from the next-newer message in its newest-first
  /// list so grouped runs can square the touching bottom-side corner too.
  final bool isGroupedWithPrevious;

  /// Consecutive ordinary photo/video messages represented by this bubble.
  /// The first item is [message] and remains the action/reply/status target.
  final List<Message> mediaGroup;

  /// Needed to push EphemeralVideoViewerScreen, which requires the full
  /// Conversation (not just relationshipId) to build its own
  /// provider-backed state. Nullable rather than required so this task's
  /// change doesn't force every pre-existing MessageBubble test/call site
  /// (none of which exercise ephemeral video) to start passing one — every
  /// REAL call site (ChatScreen's _MessageList) already has the
  /// conversation in scope and passes it. A null conversation simply
  /// means an isEphemeralVideoAvailable bubble renders its sealed tile as
  /// non-interactive (see _BubbleBody's canView derivation) rather than
  /// crashing — the tombstone branch never needs it at all.
  final Conversation? conversation;

  /// Opens a game card's session. Given the game_type so the caller owns
  /// routing -- the chat should not know how each game is reached.
  final void Function(String gameType, String sessionId, bool autoAccept)?
  onGameTap;

  /// Opens the location picker from a location request's "Share my
  /// location" (send location phase 3). Null: the card has no button.
  final VoidCallback? onShareLocation;

  final VoidCallback? onRetry;
  final VoidCallback? onRemove;
  final bool showStatus;
  final bool showLatestTimestamp;
  final bool showTimestamp;
  final double timestampRevealOffset;

  /// Live reveal offset for the iMessage-style left swipe. When set, it
  /// replaces [timestampRevealOffset] and only the bubble SHELL rebuilds on
  /// each tick — content, footer and adornments are built once per list
  /// build (05 M-6).
  final ValueListenable<double>? timestampRevealListenable;
  final ValueChanged<double>? onTimestampRevealChanged;

  /// Swipe-to-reply target. Null (the default) disables the swipe gesture
  /// entirely — e.g. a read-only/archived conversation has nothing
  /// sensible to reply into.
  final VoidCallback? onReply;

  /// Tapping this message's quoted-parent preview (only rendered when
  /// message.quotedText is non-null) calls this to scroll to and flash the
  /// parent. Null means no tap affordance on the quote block.
  final VoidCallback? onJumpToParent;

  /// True while this is the current jump-to target — see UniversalBubble.
  final bool isHighlighted;

  /// True when this message's replied-to parent has been deleted (Task 8
  /// looks this up from ChatScreen's loaded message list by
  /// message.replyToMessageId). Only meaningful when message.quotedText
  /// is non-null. Defaults to false — an off-screen/unloaded parent is
  /// assumed not deleted rather than guessed at.
  final bool parentDeleted;

  /// True when this message's replied-to parent was sent by the CURRENT
  /// user (the same currentUserId-based .isMine check every message
  /// already has, looked up the same way parentDeleted is — by scanning
  /// the loaded message list for message.replyToMessageId). Drives the
  /// "You" / partner-name label above the quoted preview. Null (not just
  /// false) means "unknown, parent not in the loaded window" — distinct
  /// from "known to be the partner's" — so the label is omitted entirely
  /// rather than guessed at, matching parentDeleted's own
  /// only-say-what-you-know convention.
  final bool? parentIsMine;

  /// Needed to compute Message.canEdit/Message.canDelete inside the long-press
  /// sheet. Null disables the long-press menu entirely (e.g. a read-only
  /// archived conversation has nothing sensible to act on) — matches the
  /// existing null-disables-gesture convention onReply already uses.
  final String? currentUserId;

  /// Who is reading. Unlike [currentUserId] it is NOT nulled for read-only
  /// conversations or optimistic rows: those gate actions, not perspective
  /// (a game card must still say "You won" in Previous Relationships).
  final String? viewerUserId;
  final bool isStarred;
  final bool isPinned;

  /// Spec 7 (B1): a received "I noticed…" note this person kept, and the
  /// actions to keep or let it go (null: not offered).
  final bool isInJar;

  /// Opens the jar, for an "I noticed" note kept in it: a tap on the note
  /// opens where it lives (owner 2026-12-11). Null: not tappable (the jar
  /// is off, or the note isn't kept; Save to jar is on its long-press).
  final VoidCallback? onOpenJar;

  /// [body] as a button that opens the jar, for a kept "I noticed" note.
  Widget _withJarTap(BuildContext context, Widget body) {
    final open = onOpenJar;
    if (!message.isAppreciation || !isInJar || open == null) return body;
    return Semantics(
      button: true,
      hint: AppLocalizations.of(context)!.chat_jarOpensHint,
      child: GestureDetector(
        key: const ValueKey('appreciation-open-jar'),
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: body,
      ),
    );
  }
  final VoidCallback? onSaveToJar;
  final VoidCallback? onRemoveFromJar;
  final VoidCallback? onCopy;

  /// Copies the first web link in the message; null when the text has none.
  final VoidCallback? onCopyLink;
  final VoidCallback? onStar;
  final VoidCallback? onUnstar;
  final VoidCallback? onPin;
  final VoidCallback? onUnpin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Tapping the "edited" label calls this with the message, to open a
  /// history view. Null disables the tap affordance (label still renders,
  /// just not interactive) — matches this file's existing null-disables
  /// convention.
  final void Function(Message)? onShowEditHistory;

  /// Called with the selected emoji when the user picks a quick reaction or
  /// an emoji from the full picker. Null disables the reaction affordance
  /// entirely — matches this file's existing null-disables-gesture
  /// convention (`onReply`/`onLongPress`).
  final void Function(String emoji)? onReact;

  /// Starts the visual trip from a quick-reaction cell to this bubble. The
  /// actual mutation remains [onReact], so animation never becomes part of
  /// the data contract and a failed network request can still be reported.
  final void Function(String emoji, Rect sourceRect)? onReactionFlight;

  /// Called when the current user taps their own visible reaction pill.
  /// Partner-only reaction pills stay display-only.
  final VoidCallback? onRemoveReaction;

  /// Tapping this message's image thumbnail calls this with the tapped
  /// message — the caller (ChatScreen's _MessageList) owns the full,
  /// ordered message list and opens ImageViewerScreen with the filtered
  /// image-only subset + this message's position in it. Null disables the
  /// tap affordance (matches this file's existing null-disables-gesture
  /// convention) — only meaningful when message.hasImage.
  final void Function(Message message)? onImageTap;

  /// Mirrors [onImageTap] exactly, for a non-ephemeral video bubble — the
  /// caller opens VideoViewerScreen with the filtered video-only subset +
  /// this message's position in it. Null disables the tap affordance. Only
  /// meaningful when message.hasVideo (an ephemeral/view-once video keeps
  /// its own separate tap-to-EphemeralVideoViewerScreen gesture, already
  /// wired independently in _BubbleBody's isEphemeralVideoAvailable
  /// branch — this callback is never consulted there).
  final void Function(Message message)? onVideoTap;

  /// Stops an in-flight upload of one of my media messages.
  final void Function(Message message)? onCancelSend;

  /// Reports the budget the server returned after a streak view, so the
  /// list can apply it. Without this the bubble keeps the count it was
  /// built with and reopens past its budget.
  final void Function(String messageId, int viewsRemaining)? onStreakViewSpent;

  /// Exposes the exact painted surface to ChatScreen's payload-flight target.
  final GlobalKey? bubbleFillKey;

  /// Visual-only revision incremented when a reaction flight lands.
  final int reactionImpactToken;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final colorScheme = Theme.of(context).colorScheme;
    final chatColors = Theme.of(context).chatColors;
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final bubbleColor = _bubbleFill(context, isMine: isMine);
    final bubbleGradient = _bubbleGradient(context, isMine: isMine);
    final bubbleRadius = _groupedBubbleRadius(
      isMine: isMine,
      groupedAbove: isGrouped,
      groupedBelow: isGroupedWithPrevious,
    );
    final isMediaGroup = mediaGroup.length > 1;
    // A game card paints its own surface, so the bubble must not paint
    // one behind it. On the receiver side the two happened to stack as
    // neutral-on-neutral and looked fine; on the sender side the card's
    // grey sat on the accent-coloured sender bubble and read as a panel
    // floating inside a coloured frame.
    final isSelfSurfaced = message.isGame && message.gameSessionId != null;
    final emojiGlyphs = emojiMessageGlyphs(message);
    final isEmojiOnly = emojiGlyphs.isNotEmpty;
    final isBare = isMediaGroup || isSelfSurfaced || isEmojiOnly;
    final onBubbleColor =
        isMine ? chatColors.onSenderBubble : chatColors.onReceiverBubble;
    // The footer sits on the chat wallpaper now rather than inside a
    // bubble, so the on-bubble metadata colours no longer apply: they were
    // chosen to read against a filled sender/receiver bubble.
    //
    // Follows the theme rather than being fixed white — white vanished
    // against the light wallpaper. _StatusIcon still overrides this to
    // primary for a read receipt, which is what makes the receipt legible
    // as a state change in either mode.
    final metadataColor = isLightMode ? Colors.black : Colors.white;
    final replySurface =
        isLightMode
            ? (isMine
                ? chatColors.senderReplySurface
                : chatColors.receiverReplySurface)
            : (isMine
                ? Colors.black.withValues(alpha: 0.18)
                : chatColors.onReceiverBubble.withValues(alpha: 0.08));
    final replyAccent =
        isMine ? chatColors.senderReplyAccent : chatColors.receiverReplyAccent;
    final replyBubbleTextColor = onBubbleColor;
    final canOpenActions =
        currentUserId != null && !message.isDeleted && !message.isPreparing;
    // Spec "Edited label + history view": an edited message always carries
    // its label, whatever else the footer would have shown. Deleted rows
    // are tombstones and never say "edited"; neither does a row that is not
    // on the server yet (no history to show) or a system notice.
    final isEdited =
        message.editedAt != null &&
        !message.isDeleted &&
        !message.id.startsWith('_local_') &&
        !message.isSystemNotice;
    final hasVisibleFooter =
        showLatestTimestamp ||
        (showStatus && isMine && !message.isLocationRequest) ||
        isEdited ||
        (message.isFailed && (onRetry != null || onRemove != null));

    final reactionAdornments = _buildReactionAdornments(
      message,
      currentUserId,
      onRemoveReaction: onRemoveReaction,
    );
    final starAdornment = isStarred ? const _StarAdornment() : null;

    // Match UniversalBubble's reveal limit. Keeping a wider hidden column here
    // reintroduces the visual gap even though the bubble itself now stops at
    // 70 logical pixels.
    const timestampRevealColumnWidth = 70.0;
    final timestampRevealBottomInset = hasVisibleFooter ? 24.0 : 0.0;

    // Built once per MessageBubble.build, outside the reveal listener: a
    // drag tick hands UniversalBubble these SAME instances, so the framework
    // skips their subtrees (_BubbleBody, images, voice players) and only the
    // shell below follows the finger (05 M-6).
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.isImported)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              AppLocalizations.of(context)!.chat_importedFromWhatsApp,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        if (isEmojiOnly)
          EmojiMessageContent(
            key: ValueKey(
              'emoji-message-${message.clientMessageId}',
            ),
            glyphs: emojiGlyphs,
            animate: animateEmojiArrival,
            playbackEnabled: emojiPlaybackEnabled,
          )
        else
          _withJarTap(
            context,
          _BubbleBody(
            message: message,
            mediaGroup: mediaGroup,
            isMine: isMine,
            bubbleColor: bubbleColor,
            conversation: conversation,
            onImageTap: onImageTap,
            onVideoTap: onVideoTap,
            onCancelSend: onCancelSend,
            onStreakViewSpent: onStreakViewSpent,
            onGameTap: onGameTap,
            onShareLocation: onShareLocation,
            viewerId: viewerUserId ?? currentUserId,
            onRetry: onRetry,
            onBubbleColor: onBubbleColor,
          )),
      ],
    );
    final footer =
        hasVisibleFooter
            ? _MessageMeta(
              message: message,
              isMine: isMine,
              isStarred: false,
              showStatus: showStatus,
              showTime: showLatestTimestamp || isEdited,
              showEdited: isEdited,
              onBubbleColor: metadataColor,
              onRetry: onRetry,
              onRemove: onRemove,
              onShowEditHistory: onShowEditHistory,
              colorScheme: colorScheme,
              inline: false,
            )
            : const SizedBox.shrink();

    // The timestamp reveal belongs to the full message row, not the bubble's
    // shrink-wrapped width. Keeping it row-level gives every visible message
    // the same right-side timestamp column during an iMessage-style left
    // swipe, including short incoming bubbles.
    Widget shell(double revealOffset) => SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(top: 0, bottom: 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // This sits in the same visual plane as the wallpaper. As every
            // bubble translates left, the clock is progressively uncovered
            // rather than painted on an opaque panel above the conversation.
            if (showTimestamp && revealOffset > 0)
              Positioned(
                right: 0,
                top: 0,
                bottom: timestampRevealBottomInset,
                width: timestampRevealColumnWidth,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: _revealProgress(revealOffset),
                    child: Transform.translate(
                      offset: Offset(
                        10 * (1 - _revealProgress(revealOffset)),
                        0,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _RevealTimestamp(
                          message: message,
                          footerShowsStatus: showStatus,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Align(
              alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
              child: IntrinsicWidth(
                child: LiveMessageMotion(
                  message: message,
                  viewerId: currentUserId,
                  // Emoji messages now animate their artwork, not the row.
                  animateArrival: false,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      UniversalBubble(
                        isMine: isMine,
                        bubbleColor: isBare ? Colors.transparent : bubbleColor,
                        bubbleGradient: isBare ? null : bubbleGradient,
                        onBubbleColor: onBubbleColor,
                        leading: null,
                        showCardBorder: false,
                        showShadow: !isBare,
                        bubbleBorderRadius: 24,
                        bubbleBorderRadiusOverride: bubbleRadius,
                        contentPadding:
                            isBare
                                ? EdgeInsets.zero
                                : const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                        // A shadow cast by a Container extends past its own
                        // box, so at true 0 spacing the bubble below always
                        // painted over its predecessor's shadow — the shadow
                        // was only ever visible on a bubble with the FULL
                        // 4px gap after it (a group's last bubble, or a
                        // standalone message), never on one immediately
                        // followed by another grouped bubble. 1.5px is
                        // enough to clear the shadow's own reach while
                        // staying close enough to still read as the same
                        // flush, WhatsApp/iMessage-style grouped run this
                        // value was originally 0 for.
                        verticalPadding:
                            isGrouped || isGroupedWithPrevious ? 1.5 : 4,
                        footerSpacing: hasVisibleFooter ? 4 : 0,
                        showFooter: hasVisibleFooter,
                        // Under the bubble for every message type. The
                        // metadata describes the message rather than being
                        // part of it, and inside the lower edge it crowded
                        // the text on a short message. Media groups already
                        // put it outside, so this also settles a
                        // disagreement between the two treatments.
                        footerInsideBubble: false,
                        dragOffsetOverride:
                            revealOffset > 0 ? -revealOffset : null,
                        startReveal: null,
                        replyIconColor: colorScheme.primary,
                        onEndRevealDragChanged: onTimestampRevealChanged,
                        quotedText:
                            parentDeleted
                                ? AppLocalizations.of(context)!.chat_originalDeleted
                                : message.quotedText,
                        // isStoryQuote tells this WHICH quote it renders —
                        // story replies and message replies share this one
                        // quotedText/onJumpToParent rendering path, but
                        // never both at once (Message.storyItemId's doc
                        // comment: replyToMessageId is null whenever
                        // storyItemId is set, by construction). See below.
                        // A step below the message content's own size (bodyLarge) — a
                        // little smaller reads as a preview/citation rather than a
                        // second full-size message, while UniversalBubble's own 12px
                        // fallback read too small next to the bumped-up content text.
                        quoteBackgroundColor: replySurface,
                        quoteForegroundColor: replyBubbleTextColor,
                        quoteTextStyle: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(
                          color: replyBubbleTextColor,
                          fontSize: 14,
                          height: 1.18,
                        ),
                        // "You" when replying to your own message; the partner's real
                        // chat name otherwise (falls back to "Partner" if conversation
                        // wasn't passed — matches this file's existing nullable-
                        // conversation convention). Omitted (no label row) when
                        // parentIsMine is null — the parent message isn't in the loaded
                        // window, so who sent it genuinely isn't known here, same
                        // "don't guess" principle as parentDeleted.
                        //
                        // A story quote has no per-message "who sent the parent"
                        // question the way a message reply does — it labels the
                        // TYPE of thing quoted ("Photo story"/"Video story" is
                        // already the quotedText itself), so no author label row
                        // is added on top of it.
                        quoteAuthorLabel:
                            message.quotedText == null ||
                                    message.storyItemId != null ||
                                    parentIsMine == null
                                ? null
                                : parentIsMine!
                                ? AppLocalizations.of(context)!.chat_you
                                // partnerName, not name: name is the
                                // COUPLE's chat name, and labelling a quoted
                                // message with it credits one person's words
                                // to the pair.
                                : (conversation?.partnerName ??
                                    AppLocalizations.of(context)!
                                        .chat_partnerFallback),
                        // WhatsApp-style colored side border on the quote block. Same
                        // null-means-unknown gate as quoteAuthorLabel.
                        quoteAuthorIsMine:
                            message.quotedText == null ||
                                    message.storyItemId != null
                                ? null
                                : parentIsMine,
                        quoteMineBorderColor:
                            isLightMode
                                ? replyAccent
                                : chatColors.relationshipAccent,
                        quotePartnerBorderColor:
                            isLightMode ? replyAccent : chatColors.pattern,
                        quoteBarOnLeft: isLightMode,
                        quoteAuthorAlignLeft: isLightMode,
                        showQuoteIcon: !isLightMode,
                        // A story quote's tap target is resolved live (Task 6,
                        // spec §5.4: "the quote may render its live thumbnail
                        // after the normal story authorization check," and a
                        // deleted story must say "Story no longer available"
                        // rather than opening an empty reel) — never the
                        // ordinary message-jump callback, which has no idea
                        // what a story_item_id even is.
                        onJumpToParent:
                            message.quotedText == null
                                ? null
                                : message.storyItemId != null
                                ? () => unawaited(
                                  _openStoryQuote(
                                    context,
                                    message.storyItemId!,
                                  ),
                                )
                                : onJumpToParent,
                        isHighlighted: isHighlighted,
                        bubbleKey: ValueKey(message.clientMessageId),
                        bubbleFillKey: bubbleFillKey,
                        reactionImpactToken: reactionImpactToken,
                        onLongPress:
                            canOpenActions
                                ? (
                                  bubbleRect,
                                  bubbleSnapshot,
                                ) => showFocusedActionMenu(
                                  context: context,
                                  anchorRect: bubbleRect,
                                  anchorSnapshot: bubbleSnapshot,
                                  // On a special day its emoji comes first
                                  // (owner 2026-12-10).
                                  quickReactions: [
                                    for (final emoji in dayReactionEmojis(
                                      DayLookScope.read(context),
                                    ))
                                      ReactionQuickOption(emoji: emoji),
                                  ],
                                  onReact: (emoji) => onReact?.call(emoji),
                                  onReactionFlight: onReactionFlight,
                                  // Resolve the Navigator NOW, while this bubble's element
                                  // is definitely still mounted (we are inside its
                                  // long-press handler). Looking it up later, after the
                                  // menu route pops, can fail because the list may have
                                  // recycled this element away by then.
                                  onOpenFullPicker: _buildFullPickerOpener(
                                    context,
                                    onReact,
                                    onReactionFlight,
                                  ),
                                  horizontalAlignment:
                                      isMine
                                          ? FocusedActionMenuHorizontalAlignment
                                              .right
                                          : FocusedActionMenuHorizontalAlignment
                                              .left,
                                  actions: buildMessageActionItems(
                                    context: context,
                                    message: message,
                                    currentUserId: currentUserId!,
                                    isStarred: isStarred,
                                    isPinned: isPinned,
                                    onReply: onReply ?? () {},
                                    onCopy: onCopy ?? () {},
                                    onCopyLink: onCopyLink,
                                    onShowEditHistory:
                                        onShowEditHistory == null
                                            ? null
                                            : () => onShowEditHistory!(
                                              message,
                                            ),
                                    onStar: onStar ?? () {},
                                    onUnstar: onUnstar ?? () {},
                                    onPin: onPin ?? () {},
                                    onUnpin: onUnpin ?? () {},
                                    onInfo: _buildInfoOpener(context, message),
                                    onAskAttune: _buildAskAttuneOpener(
                                      context,
                                      message,
                                    ),
                                    // Only under a ProviderScope (the
                                    // app always has one).
                                    askAttuneMark:
                                        context.getElementForInheritedWidgetOfExactType<
                                                  UncontrolledProviderScope
                                                >() ==
                                                null
                                            ? null
                                            : PlusMark(
                                              feature:
                                                  AppLocalizations.of(context)!
                                                      .chat_askAttune,
                                            ),
                                    onEdit: onEdit ?? () {},
                                    onDelete: onDelete ?? () {},
                                    // RULING 23: §12's
                                    // `ai_assist_enabled`, which
                                    // NOTHING gated before this.
                                    assistEnabled: assistEnabled,
                                    isInJar: isInJar,
                                    onSaveToJar: onSaveToJar,
                                    onRemoveFromJar: onRemoveFromJar,
                                  ),
                                )
                                : null,
                        onReply: onReply,
                        content: content,
                        footer: footer,
                      ),
                      if (reactionAdornments != null)
                        Positioned(
                          top: 0,
                          // Keep the reaction inside the row's paint bounds so
                          // virtualized list rows do not clip it, while still
                          // overlapping the bubble instead of reserving extra
                          // inter-message spacing.
                          left: isMine ? -22 : null,
                          right: isMine ? null : -22,
                          child: reactionAdornments,
                        ),
                      if (starAdornment != null)
                        Positioned(
                          bottom: 4,
                          left: isMine ? 0 : null,
                          right: isMine ? null : 0,
                          child: starAdornment,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final listenable = timestampRevealListenable;
    if (listenable == null) return shell(timestampRevealOffset);
    return ValueListenableBuilder<double>(
      valueListenable: listenable,
      builder: (context, offset, _) => shell(offset),
    );
  }

  /// How far the reveal column has faded/slid in for a drag [offset].
  static double _revealProgress(double offset) =>
      ((offset - 12) / 60).clamp(0.0, 1.0);

  static BorderRadius _groupedBubbleRadius({
    required bool isMine,
    required bool groupedAbove,
    required bool groupedBelow,
  }) {
    const outer = Radius.circular(24);
    const inner = Radius.circular(6);

    if (isMine) {
      return BorderRadius.only(
        topLeft: outer,
        bottomLeft: outer,
        topRight: groupedAbove ? inner : outer,
        bottomRight: groupedBelow ? inner : outer,
      );
    }

    return BorderRadius.only(
      topLeft: groupedAbove ? inner : outer,
      bottomLeft: groupedBelow ? inner : outer,
      topRight: outer,
      bottomRight: outer,
    );
  }

  /// Short, locale-aware clock label shown visually (e.g. "3:04 PM").
  static String _timeLabel(BuildContext context, DateTime time) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.jm(locale).format(time);
  }

  /// Full absolute date+time announced to screen readers so relative/short
  /// visual times remain accessible (Spec 11.4). Visual semantics are excluded
  /// so the reader announces this label instead of the terse clock string.
  static String _absoluteTimeLabel(BuildContext context, DateTime time) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMMEEEEd(locale).add_jm().format(time);
  }
}

class _RevealTimestamp extends StatelessWidget {
  const _RevealTimestamp({
    required this.message,
    required this.footerShowsStatus,
  });

  final Message message;

  /// The footer already announces the status (a group end): the revealed
  /// chip is then visual only, so a swipe adds no second status node.
  final bool footerShowsStatus;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: MessageBubble._absoluteTimeLabel(context, message.createdAt),
            excludeSemantics: true,
            child: Text(
              MessageBubble._timeLabel(context, message.createdAt),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: primary,
                fontWeight:
                    Theme.of(context).brightness == Brightness.light
                        ? FontWeight.w600
                        : FontWeight.w500,
              ),
            ),
          ),
          if (message.isMine && !message.isLocationRequest) ...[
            const SizedBox(width: 4),
            ExcludeSemantics(
              excluding: footerShowsStatus,
              child: _StatusChip(
                message: message,
                iconColor: primary,
                readColor: primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Color _bubbleFill(BuildContext context, {required bool isMine}) {
  final chatColors = Theme.of(context).chatColors;
  if (isMine) return chatColors.senderBubble;
  return chatColors.receiverBubble;
}

Gradient? _bubbleGradient(BuildContext context, {required bool isMine}) {
  return null;
}

/// One iMessage-style tapback bubble per distinct emoji on [message], or null
/// if there are none. Same emoji from multiple reactors collapses into one
/// bubble with a count. Tapping your own reaction removes it; partner-only
/// reactions remain display-only.
///
/// [currentUserId] decides the reaction color: each reaction uses the same
/// sender/receiver surface as the person who made it.
Widget? _buildReactionAdornments(
  Message message,
  String? currentUserId, {
  VoidCallback? onRemoveReaction,
}) {
  if (message.reactions.isEmpty) return null;

  return Wrap(
    spacing: 2,
    runSpacing: 2,
    children: [
      for (final entry in message.reactions.entries)
        if (entry.value.isNotEmpty)
          Builder(
            builder: (context) {
              final containsMine =
                  currentUserId != null && entry.value.contains(currentUserId);
              final reactors = entry.value.toList()..sort();
              return AnimatedScaleFade(
                key: ValueKey(
                  'reaction-${message.clientMessageId}-${entry.key}-${reactors.join(',')}',
                ),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                beginScale: 0.45,
                child: _ReactionAdornment(
                  emoji: entry.key,
                  count: entry.value.length,
                  isMine: containsMine,
                  tailOnRight: !message.isMine,
                  onTap:
                      containsMine && onRemoveReaction != null
                          ? onRemoveReaction
                          : null,
                ),
              );
            },
          ),
    ],
  );
}

class _ReactionAdornment extends StatelessWidget {
  const _ReactionAdornment({
    required this.emoji,
    required this.count,
    required this.isMine,
    required this.tailOnRight,
    this.onTap,
  });

  final String emoji;
  final int count;
  final bool isMine;
  final bool tailOnRight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chatColors = Theme.of(context).chatColors;
    final fill = isMine ? chatColors.senderBubble : chatColors.receiverBubble;
    final foreground =
        isMine ? chatColors.onSenderBubble : chatColors.onReceiverBubble;

    return Semantics(
      button: onTap != null,
      label:
          isMine
              ? AppLocalizations.of(context)!.chat_reactionMine(emoji)
              : AppLocalizations.of(context)!.chat_reactionPartner(emoji),
      child: SizedBox(
        width: count > 1 ? 54 : 46,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: tailOnRight ? 0 : null,
              right: tailOnRight ? null : 0,
              child: Material(
                key: ValueKey('reaction-${isMine ? 'mine' : 'partner'}-$emoji'),
                color: fill,
                borderRadius: BorderRadius.circular(BorderRadiusTokens.full),
                elevation: 1,
                shadowColor: Colors.black.withValues(alpha: 0.18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: MediaQuery.withClampedTextScaling(
                    // Spec 1 W10a: the pill's box is fixed; past 1.3 the
                    // emoji outgrows it and taps fall through.
                    maxScaleFactor: 1.3,
                    child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 36),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: count > 1 ? 7 : 6,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 20)),
                          if (count > 1) ...[
                            const SizedBox(width: 3),
                            Text(
                              '$count',
                              style: Theme.of(
                                context,
                              ).textTheme.labelSmall?.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              left: tailOnRight ? null : 8,
              right: tailOnRight ? 8 : null,
              child: _ReactionTailDot(size: 9, fill: fill),
            ),
            Positioned(
              bottom: 0,
              left: tailOnRight ? null : 2,
              right: tailOnRight ? 2 : null,
              child: _ReactionTailDot(size: 6, fill: fill),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionTailDot extends StatelessWidget {
  const _ReactionTailDot({required this.size, required this.fill});

  final double size;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        shape: BoxShape.circle,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      ),
    );
  }
}

class _StarAdornment extends StatelessWidget {
  const _StarAdornment();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context)!.chat_starred,
      excludeSemantics: true,
      child: const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFB020)),
    );
  }
}

/// Opens the full `emoji_picker_flutter` sheet so the user can react with
/// any emoji, not just the 6 quick-reaction options. Free function (not a
/// method on MessageBubble) since it needs no widget state — mirrors
/// `_showEditDialog`'s free-function shape in chat_screen.dart.
///
/// Resolves the [NavigatorState] eagerly — while [context] is guaranteed
/// mounted, inside the long-press handler — and returns a callback that opens
/// the picker through it. The lookup must not be deferred into the returned
/// closure: by the time that closure runs, the menu route has popped and this
/// bubble's element may have been recycled, which is exactly what broke the
/// "+" button (see [_openFullEmojiPicker]).
VoidCallback _buildFullPickerOpener(
  BuildContext context,
  void Function(String emoji)? onReact,
  void Function(String emoji, Rect sourceRect)? onReactionFlight,
) {
  final navigator = Navigator.of(context, rootNavigator: true);
  // Resolved eagerly for the same reason as the navigator. Null when no
  // ProviderScope is above (bare widget tests): the pick is then silent.
  Haptics? haptics;
  try {
    haptics = ProviderScope.containerOf(context, listen: false).read(
      hapticsProvider,
    );
  } catch (error) {
    ChatLog.diagnostic('reaction picker haptics unavailable', error);
  }
  return () =>
      _openFullEmojiPicker(navigator, onReact, onReactionFlight, haptics);
}

/// Same reasoning as [_buildFullPickerOpener]: resolved at long-press
/// time, not inside the closure the menu invokes after it has already
/// popped, so a recycled list element cannot silently swallow the tap.
VoidCallback _buildInfoOpener(BuildContext context, Message message) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return () => _openMessageInfo(navigator, message);
}

void _openMessageInfo(NavigatorState navigator, Message message) {
  if (!navigator.mounted) return;
  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => MessageInfoScreen(message: message),
    ),
  );
}

/// Same reasoning as [_buildInfoOpener]/[_buildFullPickerOpener]: the
/// [NavigatorState] is resolved at long-press time, not inside the
/// closure the menu invokes after its own route has already popped and
/// this bubble's list element may have been recycled.
VoidCallback _buildAskAttuneOpener(BuildContext context, Message message) {
  final navigator = Navigator.of(context, rootNavigator: true);
  // Subscriptions phase 3: the sheet always opens. "Get ideas" asks for
  // Couples inside it; "Possible ways to read this" goes to the server,
  // whose safety check runs before its premium check.
  return () => _openAskAttuneModeSheet(navigator, message);
}

void _openAskAttuneModeSheet(NavigatorState navigator, Message message) {
  if (!navigator.mounted) return;
  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => AskAttuneModeSheet(message: message),
    ),
  );
}

/// Takes the [NavigatorState] captured at long-press time rather than
/// MessageBubble's own build context.
///
/// This is what actually broke the "+" button. MessageBubble is a
/// StatelessWidget built lazily inside ChatScreen's ListView.builder, so its
/// element is recyclable: by the time the focused menu's route has popped and
/// this runs, that element may already have been deactivated (the list
/// rebuilding under the menu — a realtime merge, a reaction patch, a scroll
/// past the cache extent — is enough). Routing the sheet through that context
/// meant `context.mounted` was false and the call returned early, so tapping
/// "+" silently did nothing, with no exception to surface the failure.
///
/// A NavigatorState is owned by the Navigator far above the list, so it
/// outlives any individual bubble element and stays valid regardless of
/// recycling.
void _openFullEmojiPicker(
  NavigatorState navigator,
  void Function(String emoji)? onReact,
  void Function(String emoji, Rect sourceRect)? onReactionFlight, [
  Haptics? haptics,
]) {
  if (!navigator.mounted) return;
  showModalBottomSheet<void>(
    context: navigator.context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.34),
    builder:
        (sheetContext) => _ReactionPickerSheet(
          onSelected: (emoji, sourceRect) {
            // Start before dismissing so the emoji visibly lifts out of the
            // picker instead of appearing only after the sheet has vanished.
            haptics?.selection();
            onReactionFlight?.call(emoji, sourceRect);
            onReact?.call(emoji);
            Navigator.of(sheetContext).pop();
          },
        ),
  );
}

class _ReactionPickerSheet extends StatefulWidget {
  const _ReactionPickerSheet({required this.onSelected});

  final void Function(String emoji, Rect sourceRect) onSelected;

  @override
  State<_ReactionPickerSheet> createState() => _ReactionPickerSheetState();
}

class _ReactionPickerSheetState extends State<_ReactionPickerSheet> {
  Offset? _lastPointerPosition;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final media = MediaQuery.of(context);
    final desiredHeight = media.size.height * 0.58;
    final availableHeight =
        media.size.height - media.viewInsets.bottom - media.padding.top - 16;
    final cappedHeight = desiredHeight > 500 ? 500.0 : desiredHeight;
    final sheetHeight =
        cappedHeight > availableHeight ? availableHeight : cappedHeight;

    final config = Config(
      height: null,
      // checkPlatformCompatibility (default true) makes the package invoke
      // an Android platform channel whose result it force-unwraps. It crashes
      // when no native handler responds, so reactions deliberately skip that
      // optional glyph filter.
      checkPlatformCompatibility: false,
      locale: Localizations.localeOf(context),
      emojiViewConfig: EmojiViewConfig(
        columns: 8,
        emojiSizeMax: 28,
        backgroundColor: colors.surface,
        verticalSpacing: 4,
        horizontalSpacing: 2,
        gridPadding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
        buttonMode: ButtonMode.MATERIAL,
      ),
      categoryViewConfig: CategoryViewConfig(
        // RECENT is empty on first use. SMILEYS guarantees useful content.
        initCategory: Category.SMILEYS,
        tabBarHeight: 48,
        backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        indicatorColor: colors.primary,
        iconColor: colors.onSurfaceVariant.withValues(alpha: 0.72),
        iconColorSelected: colors.primary,
        dividerColor: Colors.transparent,
      ),
      bottomActionBarConfig: BottomActionBarConfig(enabled: false),
      searchViewConfig: SearchViewConfig(
        backgroundColor: colors.surface,
        buttonIconColor: colors.primary,
        inputTextStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurface,
        ),
        hintText: AppLocalizations.of(context)!.chat_reactionsSearch,
        hintTextStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        customSearchView:
            (config, state, showEmojiView) =>
                _ReactionSearchView(config, state, showEmojiView),
      ),
    );

    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: sheetHeight,
        child: Material(
          color: colors.surface,
          elevation: 12,
          shadowColor: Colors.black.withValues(alpha: 0.22),
          clipBehavior: Clip.antiAlias,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.onSurface.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown:
                      (event) => _lastPointerPosition = event.position,
                  child: EmojiPicker(
                    config: config,
                    customWidget:
                        (config, state, showSearchBar) => Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _ReactionSearchOpener(
                                      onTap: showSearchBar,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: AppLocalizations.of(context)!.chat_close,
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    icon: const Icon(Icons.close_rounded),
                                    color: colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: DefaultEmojiPickerView(
                                config,
                                state,
                                showSearchBar,
                              ),
                            ),
                          ],
                        ),
                    onEmojiSelected: (category, emoji) {
                      final origin =
                          _lastPointerPosition ??
                          Offset(media.size.width / 2, media.size.height * 0.7);
                      widget.onSelected(
                        emoji.emoji,
                        Rect.fromCenter(center: origin, width: 44, height: 44),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReactionSearchOpener extends StatelessWidget {
  const _ReactionSearchOpener({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.chat_reactionsSearch,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AbsorbPointer(
          child: SearchFormField(
            hintText: AppLocalizations.of(context)!.chat_reactionsSearch,
            showClearButton: false,
            backgroundColor: colors.surfaceContainerHighest.withValues(
              alpha: 0.72,
            ),
            iconColor: colors.onBackground,
          ),
        ),
      ),
    );
  }
}

class _ReactionSearchView extends SearchView {
  const _ReactionSearchView(super.config, super.state, super.showEmojiView);

  @override
  State<_ReactionSearchView> createState() => _ReactionSearchViewState();
}

class _ReactionSearchViewState extends SearchViewState<_ReactionSearchView> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final emojiSize = widget.config.emojiViewConfig.getEmojiSize(
          constraints.maxWidth,
        );
        final emojiBoxSize = widget.config.emojiViewConfig.getEmojiBoxSize(
          constraints.maxWidth,
        );

        return ColoredBox(
          color: colors.surface,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 20, 12),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: AppLocalizations.of(context)!.chat_back,
                      onPressed: widget.showEmojiView,
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: colors.onSurfaceVariant,
                    ),
                    Expanded(
                      child: SearchFormField(
                        autofocus: true,
                        focusNode: focusNode,
                        hintText: AppLocalizations.of(context)!.chat_reactionsSearch,
                        backgroundColor: colors.surfaceContainerHighest
                            .withValues(alpha: 0.72),
                        iconColor: colors.primary,
                        onChanged: onTextInputChanged,
                        onClearPressed: () => onTextInputChanged(''),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child:
                    results.isEmpty
                        ? Center(
                          child: Text(
                            AppLocalizations.of(context)!.chat_reactionsNone,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        )
                        : GridView.builder(
                          key: const Key('reactionSearchResultsGrid'),
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    widget.config.emojiViewConfig.columns,
                                mainAxisSpacing:
                                    widget
                                        .config
                                        .emojiViewConfig
                                        .verticalSpacing,
                                crossAxisSpacing:
                                    widget
                                        .config
                                        .emojiViewConfig
                                        .horizontalSpacing,
                              ),
                          itemCount: results.length,
                          itemBuilder:
                              (context, index) => buildEmoji(
                                results[index],
                                emojiSize,
                                emojiBoxSize,
                              ),
                        ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Streak rows whose viewer is opening or open, by message id, each with
/// the token of the open that holds it (see _BubbleBody's streak onTap): a
/// second activation of the same row is ignored until that viewer returns
/// or is torn down.
final Map<String, Object> _streakViewersOpen = <String, Object>{};

/// Frees every streak row's one-viewer guard. The chat screen calls it on
/// dispose: whatever a lost route left behind, leaving the chat never keeps
/// a row locked until the app restarts.
void releaseStreakViewerGuards() => _streakViewersOpen.clear();

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({
    required this.message,
    required this.isMine,
    required this.bubbleColor,
    required this.conversation,
    required this.onBubbleColor,
    this.mediaGroup = const [],
    this.onImageTap,
    this.onVideoTap,
    this.onCancelSend,
    this.onStreakViewSpent,
    this.onGameTap,
    this.onShareLocation,
    this.viewerId,
    this.onRetry,
  });

  final Message message;
  final List<Message> mediaGroup;
  final bool isMine;
  final Color bubbleColor;
  final Conversation? conversation;
  final void Function(Message message)? onImageTap;
  final void Function(Message message)? onVideoTap;

  /// Stops an in-flight upload of one of my media messages.
  final void Function(Message message)? onCancelSend;

  /// Reports the budget the server returned after a streak view, so the
  /// list can apply it. Without this the bubble keeps the count it was
  /// built with and reopens past its budget.
  final void Function(String messageId, int viewsRemaining)? onStreakViewSpent;

  /// Opens a game card's session, by game_type.
  final void Function(String gameType, String sessionId, bool autoAccept)?
  onGameTap;

  /// A location request's "Share my location" (send location phase 3).
  final VoidCallback? onShareLocation;

  /// The viewer, used to phrase a game card as "Your move" vs "Their
  /// move". Nullable so an unauthenticated preview still renders.
  final String? viewerId;

  /// Retries a failed send. Not offered by the streak body: the footer
  /// owns Retry/Remove for every failed row, so one row announces one
  /// retry action.
  final VoidCallback? onRetry;

  final Color onBubbleColor;

  /// The ring centre stops the send only while it can be stopped: an upload
  /// under way (the controller marks its start with progress 0). Not while
  /// compressing, and not once the bytes are up (only the insert is left,
  /// which a cancel no longer stops) — a button that does nothing is a lie.
  VoidCallback? _cancelFor(Message message) {
    final onCancel = onCancelSend;
    final progress = message.uploadProgress;
    if (onCancel == null ||
        !message.isSending ||
        message.isPreparing ||
        progress == null ||
        progress >= 1.0) {
      return null;
    }
    return () => onCancel(message);
  }

  @override
  Widget build(BuildContext context) {
    final color = onBubbleColor;

    // message_origin, not content — never inferred from what the text
    // says (AI Assistant spec §0's own P0 finding). AttuneAssistBubble
    // supplies its own complete visual container (spec §5.3: attributed
    // to the requester, not folded into the ordinary bubble chrome),
    // the same way isSystemNotice below opts out of it.
    if (message.isAttuneAssistOutput) {
      return AttuneAssistBubble(message: message);
    }

    if (message.isSystemNotice) {
      final notice = Text(
        message.content,
        style: TextStyle(
          color: color,
          fontSize: 13,
        ),
      );
      final entryId = message.noticeEntryId;
      if (entryId == null) return notice;
      // A notice about a plan ("🎉 Goal reached: …") opens it (owner
      // 2026-12-11), the way a Planning push does.
      return Semantics(
        button: true,
        hint: AppLocalizations.of(context)!.chat_planOpensHint,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap:
              () => GoRouter.of(context).push(
                RouteNames.planningEntry,
                extra: (
                  relationshipId: message.relationshipId,
                  entryId: entryId,
                ),
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: notice),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 16, color: color),
            ],
          ),
        ),
      );
    }

    if (message.isDeleted) {
      final deletedColor = color.withValues(alpha: 0.7);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block_outlined, size: 18, color: deletedColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              message.isMine
                  ? AppLocalizations.of(context)!.chat_youDeletedMessage
                  : AppLocalizations.of(context)!.chat_messageDeleted,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: deletedColor,
              ),
            ),
          ),
        ],
      );
    }

    if (mediaGroup.length > 1) {
      final album = ChatMediaGroup(
        messages: mediaGroup,
        isMine: isMine,
        bubbleColor: bubbleColor,
        onImageTap: onImageTap,
        onVideoTap: onVideoTap,
      );
      final caption = mediaRunCaption(mediaGroup);
      if (caption == null) return album;
      // The pick's caption under its album, in the bubble's own colour
      // (the album itself is drawn bare).
      return Column(
        crossAxisAlignment:
            isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          album,
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 264),
            child: DecoratedBox(
              key: ValueKey('album-caption-${caption.clientMessageId}'),
              decoration: BoxDecoration(
                color: bubbleColor,
                gradient: _bubbleGradient(context, isMine: isMine),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: LinkifiedMessageText(
                  text: caption.content,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                  linkColor: color,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final children = <Widget>[];
    // The width of a fixed-size photo or video tile, when there is one: a
    // caption wraps to it instead of widening the bubble past the picture
    // and leaving a gap on its right (owner 2026-12-12).
    double? mediaWidth;
    if (message.hasImage) {
      mediaWidth = 220;
      final localImagePath = _playableLocalPath(message.localMediaPath);
      final decode = thumbnailDecodeSize(
        displayPx: (220 * MediaQuery.devicePixelRatioOf(context)).round(),
        mediaWidth: message.mediaWidth,
        mediaHeight: message.mediaHeight,
      );
      final thumbnail = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        // Keyed on clientMessageId — ImageViewerScreen's own _ZoomableImage
        // Hero-wraps its full image with the same tag, so tapping this
        // thumbnail flies it into the full-screen view instead of just
        // cutting to it. clientMessageId is stable and unique per message,
        // unlike mediaKey (null while still preparing/sending) or the
        // message id (only assigned once the server round-trip lands).
        child: Hero(
          tag: message.clientMessageId,
          // From this phone first (the sender's file, then the disk cache
          // under the storage key), so a photo already here paints on its
          // first frame with no link to sign (owner 2026-12-12). A local
          // file can be the full-resolution pick (#20) until preparation
          // swaps in the 1600 px upload: the decode is capped either way.
          child: ChatCachedPicture(
            mediaKey: message.mediaKey,
            localPath: localImagePath,
            signedUrl: message.signedMediaUrl,
            width: 220,
            height: 220,
            decodeWidth: decode.width,
            decodeHeight: decode.height,
            // Its own colours, blurred, until it lands (owner 2026-12-12).
            placeholder: ChatBlurPlaceholder(
              blurHash: message.mediaBlurhash,
              fallback: const _ImagePlaceholder(),
            ),
            error: const _ImageLoadError(),
          ),
        ),
      );
      // Busy overlay while the image is still on its way out, matching the
      // video tile and WhatsApp: the picture is fully visible from the
      // moment you hit send, with a ring drawn over it until it lands.
      // Determinate once the uploader reports bytes; the ring centre
      // cancels.
      final imageTile =
          message.isSending
              ? Stack(
                alignment: Alignment.center,
                children: [
                  thumbnail,
                  _MediaBusyOverlay(
                    progress: message.uploadProgress,
                    onCancel: _cancelFor(message),
                  ),
                ],
              )
              : thumbnail;
      children.add(
        onImageTap == null
            ? imageTile
            : GestureDetector(
              onTap: () => onImageTap!(message),
              child: imageTile,
            ),
      );
    }
    if (message.isPlanShare) {
      // A shared plan (owner 2026-12-11): a card that opens it; the
      // message text is its caption, drawn under it by the text block
      // below like a photo's (20270110101200).
      children.add(ChatPlanCard(message: message, color: color));
    }
    if (message.isContactShare) {
      // A shared contact (Contacts phase 1): a card with the ways to reach
      // them; its name is the message text, so the text block skips it.
      children.add(ChatContactCard(message: message, color: color));
    }
    if (message.hasFile) {
      // A shared document (owner 2026-12-11): opens on tap; its upload
      // ring stops the send like a photo's.
      children.add(
        ChatFileTile(
          message: message,
          color: color,
          onCancel: _cancelFor(message),
        ),
      );
    }
    if (message.hasAudio) {
      final playableLocalAudioPath = _playableLocalPath(message.localMediaPath);
      final mediaKey = message.mediaKey;
      final signedUrl = message.signedMediaUrl;

      // Drawn immediately: durationMs and waveform are both on the message
      // row, so there is nothing to wait for. This used to sit inside
      // ResolvedMediaUrl, whose shimmer hid the whole player behind a
      // round-trip to sign a URL — on every cold open, and again after the
      // 10-minute signed-URL TTL lapsed. The URL is now fetched on play,
      // which is the only thing that needs it.
      children.add(
        Consumer(
          builder:
              (context, ref, _) => VoiceMessagePlayer(
                // clientMessageId (not message.id) — it's the one identifier
                // that's stable across the optimistic-to-canonical swap. The
                // optimistic (pre-upload) message has a synthetic id like
                // '_local_<clientMessageId>'; once the server confirms the
                // send, ChatController replaces it with the canonical row,
                // which has a real UUID as `id` but the SAME clientMessageId.
                // Using message.id here would change out from under this
                // widget mid-playback, tripping the one-at-a-time-enforcement
                // ref.listen and pausing/tearing down the player for the
                // single most common case: listening to what you just sent.
                key: ValueKey(message.clientMessageId),
                messageId: message.clientMessageId,
                // Leaving a DIFFERENT chat must not stop this note.
                ownerId: message.relationshipId,
                serverMessageId: message.id,
                // Cached on disk under the key after the first play, so a
                // replay needs no network (#28).
                mediaKey: mediaKey,
                durationMs: message.mediaDurationMs ?? 0,
                waveform: message.waveform ?? const [],
                foregroundColor: onBubbleColor,
                accentColor: Theme.of(context).chatColors.voiceAccent,
                metadataColor:
                    isMine
                        ? Theme.of(context).chatColors.senderMetadata
                        : Theme.of(context).chatColors.receiverMetadata,
                resolveAudioUrl: () async {
                  // A local file that still exists plays straight from disk,
                  // no signing needed.
                  if (playableLocalAudioPath != null) {
                    return playableLocalAudioPath;
                  }
                  // Re-signed from the key rather than reusing
                  // message.signedMediaUrl. That URL is baked on at row
                  // FETCH time and its token lives 10 minutes, so opening
                  // a chat, waiting, then pressing play handed AVPlayer an
                  // expired URL — and a cached row's stored URL can be
                  // arbitrarily old. createSignedMediaUrl caches with a
                  // 60s safety margin, so this is a memory hit in the
                  // common case, not a round-trip.
                  //
                  // The stored URL stays as the fallback for a row that
                  // somehow carries one without a key.
                  if (mediaKey != null) {
                    // Through signedMediaUrlProvider, kept listened by the
                    // playback controller for the read so its retries apply
                    // (an unlistened `.future` read got one attempt). Null
                    // when it cannot sign: the stored URL remains the
                    // fallback for a row that carries one.
                    final resolved = await ref
                        .read(voicePlaybackControllerProvider.notifier)
                        .signedUrlFor(mediaKey);
                    return resolved ?? signedUrl;
                  }
                  return signedUrl;
                },
              ),
        ),
      );
    }
    if (message.isGameTrail) {
      // In the ordinary bubble, so the trail shows which side moved.
      children.add(
        GameTrailLine(
          label: message.content,
          isMine: isMine,
          foregroundColor: onBubbleColor,
        ),
      );
    } else if (message.isAppreciation) {
      // Spec 7 (B1): an "I noticed…" note is ordinary text with a subtle
      // leaf above it; the text block below draws the words.
      children.add(
        Semantics(
          label: AppLocalizations.of(context)!.chat_noticedNoteLabel,
          child: Icon(
            Icons.eco_outlined,
            key: const ValueKey('appreciation-leaf'),
            size: 16,
            color: onBubbleColor.withValues(alpha: 0.75),
          ),
        ),
      );
    } else if (message.isWin) {
      // A shared win (owner 2026-12-16): a small trophy above the title,
      // like the noticed leaf; the text block below draws the words.
      children.add(
        Semantics(
          label: AppLocalizations.of(context)!.chat_winLabel,
          child: Icon(
            Icons.emoji_events_outlined,
            key: const ValueKey('win-trophy'),
            size: 16,
            color: onBubbleColor.withValues(alpha: 0.75),
          ),
        ),
      );
    } else if (message.isPlace) {
      // The label lives on the message content, so the name shows from the
      // row alone; the map picture and note come from its place_updates row
      // (send location 2026-12-11), and the name still shows without them.
      children.add(
        PlaceMessageBubble(
          messageId: message.id,
          label: message.content,
          foregroundColor: onBubbleColor,
          // A photo sent with the place (owner 2026-12-12): a small square
          // beside its name that opens in the photo viewer.
          photo: message.hasPlacePhoto ? _placePhoto(context, message) : null,
          onPhotoTap:
              message.hasPlacePhoto && onImageTap != null
                  ? () => onImageTap!(message)
                  : null,
        ),
      );
    } else if (message.isLiveLocation) {
      // A live share (send location phase 2): the card reads its share
      // (times, and the latest point only while live) through
      // get_live_location; the message's own text is fixed words.
      children.add(
        LiveLocationMessageBubble(
          messageId: message.id,
          relationshipId: message.relationshipId,
          isMine: isMine,
          senderName: conversation?.partnerName ?? AppLocalizations.of(context)!.chat_yourPartner,
          foregroundColor: onBubbleColor,
        ),
      );
    } else if (message.isLocationRequest) {
      // A location request (send location phase 3): the card's words come
      // from the side reading it, never from the message's fixed text; no
      // status of any kind.
      children.add(
        LocationRequestMessageBubble(
          isMine: isMine,
          partnerName: conversation?.partnerName,
          onShareLocation: onShareLocation,
          foregroundColor: onBubbleColor,
        ),
      );
    } else if (message.isGame && message.gameSessionId != null) {
      children.add(
        GameMessageBubble(
          sessionId: message.gameSessionId!,
          viewerId: viewerId ?? '',
          viewerIsSender: message.isMine,
          // content holds the game's display name, written by the trigger
          // -- it keeps the card from flashing empty while the session
          // stream delivers its first row.
          fallbackLabel: message.content.isEmpty ? null : message.content,
          onTap:
              (gameType, sessionId, autoAccept) =>
                  onGameTap?.call(gameType, sessionId, autoAccept),
        ),
      );
    } else if (message.isStreak) {
      // Past the 30-minute replay window the row reads Opened on its own;
      // the server refuses the read anyway, this just stops offering it.
      final remaining = streakViewsAvailable(message, DateTime.now());
      // Swept before anyone saw it (read, never presented, window closed):
      // the budget is gone but viewed_at — the presentation receipt — was
      // never set. The same for both parties; an optimistic row has no
      // server budget yet. Only a known zero counts: the column is NOT NULL
      // DEFAULT 1, so a null budget means "not loaded yet", never "swept".
      final expiredUnseen =
          message.streakViewsRemaining == 0 &&
          message.viewedAt == null &&
          !message.id.startsWith('_local_');
      children.add(
        StreakBubble(
          viewsRemaining: remaining,
          hasBeenPlayed: !message.isMine && message.viewedAt != null,
          isMine: message.isMine,
          // An optimistic row has no server id yet; the upload is still
          // in flight behind this bubble — unless it has given up.
          isSending: message.id.startsWith('_local_') && !message.isFailed,
          isFailed: message.isFailed,
          isExpired: expiredUnseen,
          // No onRetry: a failed streak retries from the footer's
          // Retry/Remove, like a failed photo or video. Offering it here
          // too gave one row two retry buttons (final review M-1).
          // viewed_at is set only by a RECIPIENT view — a sender replay
          // deliberately leaves it null — so this is exactly "has the
          // recipient opened it".
          openedByRecipient: message.viewedAt != null,
          foregroundColor: onBubbleColor,
          accentColor: Theme.of(context).chatColors.voiceAccent,
          metadataColor:
              isMine
                  ? Theme.of(context).chatColors.senderMetadata
                  : Theme.of(context).chatColors.receiverMetadata,
          onTap: () async {
            if (expiredUnseen) return;
            if (message.isMine && message.viewedAt != null) return;
            if (!message.isMine && remaining <= 0) return;
            // One viewer per row at a time: each viewer is its own open
            // (own open id), so a second one pushed by a double activation
            // would present and spend a second view. Keyed by message id,
            // not held in this (stateless, rebuilt) widget.
            if (_streakViewersOpen.containsKey(message.id)) return;
            final open = Object();
            _streakViewersOpen[message.id] = open;
            // Released by whichever comes first, the pop or the viewer's
            // dispose; only this open's own entry, never a later one's.
            void release() {
              if (identical(_streakViewersOpen[message.id], open)) {
                _streakViewersOpen.remove(message.id);
              }
            }
            // The viewer returns the budget the server reported after
            // spending a view; null means the decrement failed and the
            // local count should stay as it is rather than guess.
            final route = MaterialPageRoute<int>(
              builder:
                  (_) => StreakViewerScreen(
                    messageId: message.id,
                    // A torn-down route may never complete the push.
                    onDisposed: release,
                  ),
            );
            // And when the route itself goes: `completed` resolves on its
            // disposal too, so a Navigator torn down before the viewer was
            // ever built (no State, no onDisposed, a push future that never
            // completes) still frees the row.
            unawaited(route.popped.whenComplete(release));
            unawaited(route.completed.whenComplete(release));
            final int? left;
            try {
              left = await Navigator.of(context).push<int>(route);
            } finally {
              release();
            }
            if (left != null) onStreakViewSpent?.call(message.id, left);
          },
        ),
      );
    } else if (message.isEphemeralVideoExpired) {
      children.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off_outlined, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
              AppLocalizations.of(context)!.chat_videoExpired,
              style: TextStyle(color: color),
            ),
            ),
          ],
        ),
      );
    } else if (message.isEphemeralVideoAvailable) {
      final videoUrl =
          _playableLocalPath(message.localMediaPath) ?? message.signedMediaUrl;
      // Gate the tap on the send having actually completed: an optimistic,
      // still-uploading ephemeral video has only a localMediaPath (no
      // signedMediaUrl yet) and a synthetic '_local_<clientMessageId>' id
      // (see the hasAudio/hasVideo branches' comments above on the
      // optimistic-to-canonical id swap). Tapping it would push
      // EphemeralVideoViewerScreen with that synthetic id, and its
      // markVideoViewed RPC call would safely no-op against a
      // non-existent row — but the UI would look broken (the viewer
      // opening over a clip that isn't actually server-backed yet, for no
      // visible reason). Disabling the tap until MessageStatus.sending
      // clears avoids that confusing state without relying on the RPC's
      // no-op-on-no-match behavior as the only safety net.
      final conv = conversation;
      final canView =
          videoUrl != null &&
          conv != null &&
          message.status != MessageStatus.sending;
      if (videoUrl != null) {
        mediaWidth = 220;
        children.add(
          GestureDetector(
            onTap:
                canView
                    ? () {
                      context.pushNamed(
                        'ephemeralVideoViewer',
                        extra: EphemeralVideoViewerRouteArgs(
                          messageId: message.id,
                          videoUrl: videoUrl,
                          conversation: conv,
                        ),
                      );
                    }
                    : null,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 48,
                  color: canView ? null : color.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        );
      }
    } else if (message.isPreparing || message.hasVideo) {
      // ONE branch for both the still-preparing and the finished states, so
      // the same VideoMessageThumbnail element stays mounted across the
      // transition. Two separate branches would swap widget types mid-send,
      // remounting the tile and re-running its poster measurement — a
      // visible flicker and a possible shape jump at the exact moment the
      // user is watching the upload finish.
      //
      // Poster only — never an inline player. Tapping opens the full-screen
      // viewer, matching WhatsApp/iMessage. Beyond being the expected
      // interaction, this is what makes the tile's aspect ratio STABLE: the
      // old inline player derived its shape from the persisted
      // (rotation-blind) media_width/media_height before playback and from
      // the decoder's true ratio after, so the bubble visibly jumped shape
      // mid-tap. VideoMessageThumbnail has one source of truth instead —
      // the decoded poster, which has rotation baked in by construction.
      final isBusy = message.isPreparing || message.isSending;
      // Local poster first (the just-sent case), then any signed URL we
      // already hold. On a COLD OPEN both are null: neither is persisted
      // (localThumbnailPath is client-only; signed URLs expire, so caching
      // one would be caching a dead link). All the restored row carries is
      // mediaThumbnailKey — so when there's no URL in hand, resolve one
      // from that key rather than rendering a blank tile and waiting for
      // ChatController's hydration pass to eventually supply it. This is
      // the same resolve-or-fetch treatment the image branch above already
      // gets via ResolvedMediaUrl, and it's what actually makes posters
      // appear on open rather than filling in later.
      final directPosterUrl =
          _playableLocalPath(message.localThumbnailPath) ??
          message.signedThumbnailUrl;
      final posterCacheKey = message.mediaThumbnailKey;

      Widget buildTile(String? posterUrl) => VideoMessageThumbnail(
        key: ValueKey(message.clientMessageId),
        thumbnailUrl: posterUrl,
        // Stable storage path, so a poster survives app restarts on disk
        // instead of being re-fetched behind a blank box every open, and a
        // re-signed URL still hits the same cache entry.
        cacheKey: posterCacheKey,
        blurHash: message.mediaBlurhash,
        durationMs: message.mediaDurationMs ?? 0,
        width: message.mediaWidth ?? 0,
        height: message.mediaHeight ?? 0,
        // Progress ring over the poster while compressing and while
        // uploading — WhatsApp shows one continuous busy state across
        // both, not two different-looking phases. Null once the send
        // completes, which removes the ring and restores the play glyph.
        uploadProgress:
            isBusy
                ? (message.isPreparing
                    ? message.compressProgress
                    : message.uploadProgress)
                : null,
        showBusyOverlay: isBusy,
        onCancel: _cancelFor(message),
        // The 220 pt tile below, in memory only.
        decodeWidthPx: (220 * MediaQuery.devicePixelRatioOf(context)).round(),
        // Not tappable until there's something to play.
        onTap:
            (message.isPreparing || onVideoTap == null)
                ? null
                : () => onVideoTap!(message),
      );

      mediaWidth = 220;
      children.add(
        SizedBox(
          width: 220,
          child:
              (directPosterUrl != null || posterCacheKey == null)
                  ? buildTile(directPosterUrl)
                  : ResolvedMediaUrl(
                    // No URL in hand (the cold-open case) — resolve one
                    // from the persisted key. signedMediaUrl is passed as
                    // null deliberately: that's the VIDEO's url, not the
                    // poster's, and handing it over would paint the video
                    // file into an Image widget.
                    signedMediaUrl: null,
                    mediaKey: posterCacheKey,
                    // Keep showing the tile (with its placeholder shape and
                    // play glyph) while resolving, rather than swapping in
                    // a differently-shaped spinner box that would make the
                    // bubble jump once the poster lands.
                    loading: buildTile(null),
                    error: buildTile(null),
                    // The broken-poster tile still plays the video on tap;
                    // the poster heals on reconnect or remount instead.
                    retryOnTap: false,
                    builder: (context, url) => buildTile(url),
                  ),
        ),
      );
    }
    // A game card's content IS its title -- the trigger writes the game's
    // display name there so the card has something to show before the
    // session stream delivers its first row. GameMessageBubble renders it
    // as the row's title, so letting the generic text block below run too
    // printed the game's name twice: once in the card, once under it.
    //
    // A trail is the same: GameTrailLine already draws the name beside
    // its icon.
    final hasText =
        message.content.trim().isNotEmpty &&
        !message.isGame &&
        !message.isGameTrail &&
        !message.isContactShare &&
        // Send location fix pass (M-1): PlaceMessageBubble draws the name.
        !message.isPlace &&
        !message.isLiveLocation &&
        !message.isLocationRequest;
    if (hasText) {
      if (children.isNotEmpty) {
        children.add(const SizedBox(height: 8));
      }
      children.add(
        LinkifiedMessageText(
          text: message.content,
          // Was an unstyled Text (no fontSize at all), which fell back to
          // Flutter's raw default rather than this app's own type scale —
          // bodyLarge (17px) matches how WhatsApp/iMessage actually size
          // message text; bodyMedium (14px, AppTextTheme's paragraph
          // default) reads small for a chat bubble specifically.
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.2,
          ),
          // The link keeps the bubble's text colour and is underlined —
          // legible on both the sender gradient and the receiver surface,
          // which a fixed blue is not.
          linkColor: color,
        ),
      );
    }

    if (children.isEmpty) {
      // A message that declares a media type but hasn't resolved a source
      // yet is PENDING, not unsupported. This window is real and routinely
      // hit: right after a video's compression finishes, the optimistic row
      // flips isPreparing false and is swapped for the canonical server row
      // a moment before mediaKey/signedMediaUrl land — hasVideo needs one
      // of mediaKey/signedMediaUrl/localMediaPath, so for those few frames
      // every branch above misses and the bubble used to read "Unsupported
      // message". Show the media placeholder instead; "Unsupported" is
      // reserved for a message that genuinely has no renderable type.
      final isPendingMedia =
          message.mediaType == 'image' ||
          message.mediaType == 'audio' ||
          message.mediaType == 'video' ||
          message.mediaType == 'file';
      children.add(
        isPendingMedia
            ? const _ImagePlaceholder()
            : Text(AppLocalizations.of(context)!.chat_unsupportedMessage, style: TextStyle(color: color)),
      );
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
    return mediaWidth == null
        ? IntrinsicWidth(child: column)
        : SizedBox(width: mediaWidth, child: column);
  }
}

/// Compact message metadata. Chat uses this in two different places:
/// behind the bubble during a rightward drag for time/status, and below the
/// bubble only for the few visible footer markers that should remain.
class _MessageMeta extends StatelessWidget {
  const _MessageMeta({
    required this.message,
    required this.isMine,
    required this.isStarred,
    required this.showStatus,
    required this.showTime,
    required this.showEdited,
    required this.onBubbleColor,
    required this.onRetry,
    required this.onRemove,
    required this.onShowEditHistory,
    required this.colorScheme,
    required this.inline,
  });

  final Message message;
  final bool isMine;
  final bool isStarred;
  final bool showStatus;
  final bool showTime;
  final bool showEdited;
  final Color onBubbleColor;
  final VoidCallback? onRetry;
  final VoidCallback? onRemove;
  final void Function(Message)? onShowEditHistory;
  final ColorScheme colorScheme;

  /// True when _BubbleBody is inlining this as a Text.rich WidgetSpan
  /// (rides the last line of plain text). False for the trailing-block
  /// placement below non-text content. Governs Row vs Wrap below — NOT
  /// cosmetic:
  /// - Row (inline: true): when nested inside a WidgetSpan, the enclosing
  ///   RenderParagraph's max-intrinsic-width pass (driven by
  ///   MessageBubble's/UniversalBubble's own IntrinsicWidth wrappers)
  ///   undersizes a Wrap child's contribution — confirmed by an isolated
  ///   repro where swapping this exact content from Wrap to Row was the
  ///   only change needed to stop a short message like "Yeah" wrapping
  ///   onto two lines. Safe here because _BubbleBody only takes the inline
  ///   path for non-failed messages, so Retry/Remove (the two items wide
  ///   enough to actually need wrapping) never appear in this case.
  /// - Wrap (inline: false): the block placement DOES need a wrap
  ///   fallback — a failed message's Retry/Remove buttons overflowed a
  ///   Row here in exactly this position (confirmed by a real test
  ///   failure) once failed messages were routed to the block path.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final showEditedLabel =
        showEdited && message.editedAt != null && !message.isDeleted;
    final opensHistory = onShowEditHistory != null;
    final editedLabel =
        showEditedLabel ? _editedLabel(context, opensHistory) : null;
    final items = <Widget>[
      if (isStarred)
        Semantics(
          label: AppLocalizations.of(context)!.chat_starred,
          excludeSemantics: true,
          child: Icon(Icons.star, size: 12, color: onBubbleColor),
        ),
      if (showTime)
        Semantics(
          label: MessageBubble._absoluteTimeLabel(context, message.createdAt),
          excludeSemantics: true,
          child: Text(
            MessageBubble._timeLabel(context, message.createdAt),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: onBubbleColor),
          ),
        ),
      if (editedLabel != null) editedLabel,
      // Send location phase 3: a location request never shows a delivery or
      // seen tick (the server never writes its read receipt either), so not
      // answering looks the same as not seeing it.
      if (showStatus && isMine && !message.isLocationRequest)
        _StatusChip(
          message: message,
          onRetry: onRetry,
          iconColor: onBubbleColor,
          readColor: colorScheme.primary,
        ),
      if (message.isFailed && onRetry != null)
        TextButton(onPressed: onRetry, child: Text(AppLocalizations.of(context)!.chat_retry)),
      if (message.isFailed && onRemove != null)
        TextButton(onPressed: onRemove, child: Text(AppLocalizations.of(context)!.chat_remove)),
    ];

    if (inline) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            items[i],
          ],
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: items,
    );
  }
  Widget _editedLabel(BuildContext context, bool opensHistory) {
    // The tap reaches past the glyphs with no layout at all (the label is
    // exactly as tall as the time beside it, so an edited row is as tall
    // as any other); the full-size target is "Edit history" in the
    // long-press menu. Outermost: every box below it checks its own size.
    return _WiderHitTarget(
      horizontalSlop: 6,
      verticalSlop: 4,
      child: Semantics(
        button: opensHistory,
        label: opensHistory ? AppLocalizations.of(context)!.chat_editedOpensHistory : AppLocalizations.of(context)!.chat_infoEdited,
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('message_edited_label'),
          behavior: HitTestBehavior.opaque,
          onTap: opensHistory ? () => onShowEditHistory!(message) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              'edited',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: onBubbleColor,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }


}

/// WhatsApp-style status indicator: icon + color only, no "Sent"/
/// "Delivered"/"Read" text label — the checkmark shape and its color (grey
/// vs primary-tinted for read) carry the meaning on their own.
class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.message,
    this.onRetry,
    this.iconColor,
    this.readColor,
  });

  final Message message;
  final VoidCallback? onRetry;

  /// Icon color for every status except read. Falls back to
  /// colorScheme.onSurfaceVariant when null — the pre-move default, still
  /// correct for a footer painted on a neutral background (e.g. tests that
  /// construct this directly). MessageBubble's own footer, painted inside
  /// the colored bubble fill, passes onBubbleColor instead.
  final Color? iconColor;

  /// Icon color specifically for the read status. Falls back to
  /// colorScheme.primary when null, same reasoning as [iconColor].
  final Color? readColor;

  @override
  Widget build(BuildContext context) {
    final label = switch (message.status) {
      MessageStatus.queued => AppLocalizations.of(context)!.chat_statusQueued,
      MessageStatus.sending => AppLocalizations.of(context)!.chat_statusSending,
      MessageStatus.sent => AppLocalizations.of(context)!.chat_infoSent,
      MessageStatus.delivered => AppLocalizations.of(context)!.chat_infoDelivered,
      MessageStatus.read => AppLocalizations.of(context)!.chat_infoRead,
      MessageStatus.failed => AppLocalizations.of(context)!.chat_statusFailed,
    };

    final icon = switch (message.status) {
      MessageStatus.queued => Icons.schedule_rounded,
      MessageStatus.sending => Icons.sync_rounded,
      MessageStatus.sent => Icons.check_rounded,
      MessageStatus.delivered => Icons.done_all_rounded,
      MessageStatus.read => Icons.done_all_rounded,
      MessageStatus.failed => Icons.error_outline_rounded,
    };

    final color = switch (message.status) {
      MessageStatus.failed => Theme.of(context).colorScheme.error,
      MessageStatus.read => readColor ?? Theme.of(context).colorScheme.primary,
      _ => iconColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
    };

    final child = Semantics(
      label: AppLocalizations.of(context)!.chat_messageStatus(label),
      child: IconCrossfade(
        child: Icon(
          icon,
          key: ValueKey(message.status),
          size: 14,
          color: color,
        ),
      ),
    );

    if (message.status != MessageStatus.failed || onRetry == null) {
      return child;
    }

    return InkWell(onTap: onRetry, child: child);
  }
}

/// Shown in place of VideoMessagePlayer while ChatController.sendVideoMessage
/// is still running ChatVideoPreparer's compression pass in the background
/// (message.isPreparing) — no real video/thumbnail file exists yet, so this
/// intentionally doesn't try to build a player around one. [progress] is
/// null before the first video_compress progress tick arrives, in which
/// case the indicator just spins indeterminately rather than sitting at 0%.
/// Dim + spinner drawn over a media tile that is still being sent. The
/// media itself stays fully visible underneath — WhatsApp's treatment,
/// where hitting send puts the real picture on screen immediately and only
/// layers a progress affordance on top, rather than hiding it behind a
/// placeholder until the upload finishes.
class _MediaBusyOverlay extends StatelessWidget {
  const _MediaBusyOverlay({this.progress, this.onCancel});

  /// 0..1 upload progress; null = indeterminate.
  final double? progress;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context)!.chat_statusSending,
      child: Container(
        width: 220,
        height: 220,
        color: Colors.black.withValues(alpha: 0.25),
        alignment: Alignment.center,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              if (onCancel != null)
                Semantics(
                  button: true,
                  label: AppLocalizations.of(context)!.chat_stopSending,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onCancel,
                    child: SizedBox.expand(
                      child: Icon(
                        Icons.close_rounded,
                        size: 22,
                        color: Colors.white.withValues(alpha: 0.95),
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
}

/// A place's photo, square beside its name (owner 2026-12-12): the same
/// signed URL, disk cache key and Hero as a photo bubble, so the viewer
/// opens it the same way. Decoded at its small size only.
Widget _placePhoto(BuildContext context, Message message) {
  final side = thumbnailDecodeSize(
    displayPx:
        (PlaceUpdateBubble.photoSize * MediaQuery.devicePixelRatioOf(context))
            .round(),
    mediaWidth: message.mediaWidth,
    mediaHeight: message.mediaHeight,
  );
  return Hero(
    tag: message.clientMessageId,
    child: ChatCachedPicture(
      mediaKey: message.mediaKey,
      localPath: null,
      signedUrl: message.signedMediaUrl,
      decodeWidth: side.width,
      decodeHeight: side.height,
      placeholder: const _ImagePlaceholder(),
      error: const _ImageLoadError(),
    ),
  );
}

/// The calm, solid fill a photo tile shows while its picture loads — no
/// shimmer sweep (owner 2026-12-12). A photo already on this phone never
/// shows it: ChatCachedPicture paints the file on the first frame.
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}

class _ImageLoadError extends StatelessWidget {
  const _ImageLoadError();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      color: Theme.of(context).colorScheme.errorContainer,
      child: Icon(
        Icons.broken_image_outlined,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    );
  }
}

/// Accepts taps up to [horizontalSlop] / [verticalSlop] beyond its edges
/// with no layout change (the `_RenderInputPadding` technique without
/// growing the size): the position is clamped into the child, so the
/// child's own handlers fire. Reach is bounded by the ancestors' boxes — in
/// the footer `Wrap`, its item spacing sideways and the run's height.
class _WiderHitTarget extends SingleChildRenderObjectWidget {
  const _WiderHitTarget({
    required this.horizontalSlop,
    required this.verticalSlop,
    required super.child,
  });

  final double horizontalSlop;
  final double verticalSlop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWiderHitTarget(horizontalSlop, verticalSlop);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWiderHitTarget renderObject,
  ) {
    renderObject
      ..horizontalSlop = horizontalSlop
      ..verticalSlop = verticalSlop;
  }
}

class _RenderWiderHitTarget extends RenderProxyBox {
  _RenderWiderHitTarget(this.horizontalSlop, this.verticalSlop);

  double horizontalSlop;
  double verticalSlop;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final box = child;
    if (box == null) return super.hitTest(result, position: position);
    final reach = Rect.fromLTRB(
      -horizontalSlop,
      -verticalSlop,
      size.width + horizontalSlop,
      size.height + verticalSlop,
    );
    if (!reach.contains(position)) return false;
    double inside(double v, double extent) =>
        v.clamp(0.0, extent > 0.01 ? extent - 0.01 : 0.0);
    final clamped = Offset(
      inside(position.dx, size.width),
      inside(position.dy, size.height),
    );
    final hit = box.hitTest(result, position: clamped);
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}
