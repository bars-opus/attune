import 'package:attune/features/chat/data/repositories/chat_media_uploader.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';

/// A signed media URL and the moment its issuer stops trusting it
/// ([ChatRepository.createSignedMediaGrant]).
typedef SignedMediaGrant = ({String url, DateTime expiresAt});

abstract class ChatRepository {
  /// At most this many internal pages of `limit` rows per
  /// [getMessagesChangedSince] call. Shared so a caller can tell a result
  /// cut at the cap (exactly `limit * changedSinceMaxPages` rows) from an
  /// exhausted change set (anything shorter) without a probing extra read.
  static const changedSinceMaxPages = 4;

  Future<List<Conversation>> getConversations();
  Future<Conversation?> getPrimaryConversation();
  Future<Conversation?> getConversation(String relationshipId);
  Future<String?> getRelationshipIdForPartner(String partnerUserId);
  Future<List<Message>> getMessages(
    String relationshipId, {
    ChatMessageCursor? before,
    int limit = 50,
  });

  /// Forward keyset catch-up: canonical rows strictly newer than [after],
  /// oldest-first, for reconnect/missed-event recovery (Spec 6.1). When [after]
  /// is null, returns the newest [limit] rows. Pages until fewer than [limit]
  /// remain so a large gap is fully restored — or, with [maxPages], until
  /// that many pages arrived, so a caller can page (and bound) the read
  /// itself.
  Future<List<Message>> getMessagesAfter(
    String relationshipId, {
    ChatMessageCursor? after,
    int limit = 50,
    int? maxPages,
  });

  /// The current server rows for [ids] (hydrated with reactions), in no
  /// particular order. Ids the server no longer returns are hard-deleted or
  /// no longer visible; callers drop them locally.
  Future<List<Message>> getMessagesByIds(String relationshipId, List<String> ids);

  /// Rows whose server `updated_at` is at or after [since], oldest change
  /// first, paged until exhausted or [changedSinceMaxPages] pages. Edits,
  /// deletions, receipts and reactions all move `updated_at` (migration
  /// 20261019100000), so this is the "what changed while I was away" read
  /// used on resume and reconnect.
  ///
  /// With [afterId] the read is a keyset continuation instead: rows strictly
  /// after (`since`, `afterId`) in (updated_at, id) order. One transaction
  /// (a bulk read receipt) stamps hundreds of rows with the SAME updated_at,
  /// so a caller resuming past a capped result must name the exact last row
  /// it got, not just its timestamp.
  Future<List<Message>> getMessagesChangedSince(
    String relationshipId, {
    required DateTime since,
    String? afterId,
    int limit = 50,
  });

  /// Asks the realtime socket to connect now if it is not. Called when the
  /// device reports connectivity back, so the per-chat channel rejoins in
  /// seconds instead of waiting for the heartbeat to notice. Best-effort.
  Future<void> ensureRealtimeConnected();
  Future<Message> sendTextMessage({
    required String relationshipId,
    required String senderId,
    required String clientMessageId,
    required String content,
    String? mediaKey,
    String? mediaType,
    int? mediaDurationMs,
    List<int>? waveform,
    String? mediaThumbnailKey,
    String? mediaBlurhash,
    int? mediaWidth,
    int? mediaHeight,
    String? fileName,
    String? planningEntryId,
    Map<String, dynamic>? contactCard,
    String? replyToMessageId,
    String? quotedText,
    bool isViewOnce = false,
    int? streakViewsRemaining,
    String? storyItemId,
  });
  Future<Message?> findMessageByClientId({
    required String senderId,
    required String clientMessageId,
  });

  /// "<name> took a screenshot" while a view-once video was open (design
  /// §7.5). Server-authored: the server names the caller and marks the row
  /// a system notice (chat review #19 — clients cannot write notices).
  /// Idempotent per [clientMessageId].
  Future<void> sendScreenshotNotice({
    required String relationshipId,
    required String clientMessageId,
  });

  /// Requests a one-time upload slot in the shared message-media bucket for
  /// either an image or an audio (voice message) attachment. [mediaType]
  /// must be 'image' or 'audio' — the server independently enforces both
  /// the MIME allowlist and the per-type feature flag regardless of what
  /// the client sends (see create_chat_media_upload_intent RPC).
  Future<ChatMediaUploadIntent> createMediaUploadIntent({
    required String relationshipId,
    required String mimeType,
    required String mediaType,
  });
  /// Uploads the prepared file for [intent]. [onProgress] receives 0..1;
  /// [cancelToken] aborts the request ([ChatUploadCancelled]).
  Future<void> uploadChatMedia({
    required ChatMediaUploadIntent intent,
    required String localPath,
    required String mimeType,
    void Function(double fraction)? onProgress,
    ChatUploadCancelToken? cancelToken,
  });

  /// Resolves a signed URL for [mediaKey], reusing the in-memory cache when
  /// the cached entry is still comfortably inside its TTL.
  ///
  /// Pass [forceRefresh] to bypass and REPLACE that cache entry — needed
  /// when a consumer has proven the current URL no longer works (e.g.
  /// VideoPlayerController.initialize() failing on a link whose ~10-minute
  /// signature expired while the chat sat open). Without it, a retry would
  /// keep being handed the same dead URL from cache.
  Future<String?> createSignedMediaUrl(
    String mediaKey, {
    bool forceRefresh = false,
  });

  /// [createSignedMediaUrl] plus the moment the repository stops trusting
  /// the URL (its token expiry less the repository's safety margin), so a
  /// caller that holds the URL can re-sign before it dies instead of
  /// guessing. Same cache, same [forceRefresh] semantics; null when every
  /// candidate failed.
  Future<SignedMediaGrant?> createSignedMediaGrant(
    String mediaKey, {
    bool forceRefresh = false,
  });

  /// Marks a view-once (ephemeral) video message as viewed, atomically
  /// deleting its media server-side (see mark_video_viewed RPC, Task 2).
  /// Called on playback completion or explicit dismissal of
  /// EphemeralVideoViewerScreen — both count as "viewed."
  Future<void> markVideoViewed({required String messageId});

  /// Sets this relationship's chat name (either partner may call this at
  /// any time the relationship is active). Validated server-side (1-30
  /// trimmed characters); see set_relationship_chat_name RPC.
  Future<void> setRelationshipChatName({
    required String relationshipId,
    required String chatName,
  });

  /// Soft-deletes a message (server enforces sender-only, 5-minute window
  /// — see delete_message RPC). Throws on any rejection (not found, not
  /// yours, already deleted, window expired — the server intentionally
  /// does not distinguish which).
  Future<void> deleteMessage(String messageId);

  /// Edits a message's content, appending the prior content to
  /// message_edit_history (server enforces sender-only, 5-minute window —
  /// see edit_message RPC). Throws on any rejection.
  Future<void> editMessage({
    required String messageId,
    required String newContent,
  });

  /// Prior versions of this message's content, oldest first. Does not
  /// include the current (latest) content — callers already have that via
  /// Message.content.
  Future<List<MessageEditHistoryEntry>> getMessageEditHistory(String messageId);

  Future<void> starMessage(String messageId);
  Future<void> unstarMessage(String messageId);

  /// This user's starred messages across all their relationships,
  /// newest-starred first.
  Future<List<Message>> getStarredMessages();

  /// Every non-deleted, non-view-once message in [relationshipId] whose
  /// media_type matches [mediaType] ('image', 'audio', or 'video'), newest
  /// first — feeds the media/docs/links tab screen reached from Chat
  /// settings. Ephemeral (view-once) videos are excluded regardless of
  /// their viewed_at state — that content must never resurface in this
  /// persistent, replayable gallery, only through its own
  /// EphemeralVideoViewerScreen flow off the chat bubble. Does not resolve
  /// signed URLs eagerly (same as getMessages) — callers resolve on demand
  /// via ResolvedMediaUrl, same as the chat bubble/image viewer.
  Future<List<Message>> getMediaMessages(
    String relationshipId, {
    required String mediaType,
  });

  /// Non-deleted text messages in [relationshipId] whose content contains
  /// [query] (case-insensitive), newest first — feeds the in-chat search
  /// screen reached from Chat settings. An empty/whitespace-only [query]
  /// returns an empty list rather than every message, so callers don't
  /// need their own empty-query guard.
  Future<List<Message>> searchMessages(
    String relationshipId, {
    required String query,
  });

  /// Pins a message to the top of the relationship's chat (server enforces
  /// the 3-pin cap — see pin_message RPC). Throws 'pin_limit_reached' when
  /// full.
  Future<void> pinMessage({
    required String relationshipId,
    required String messageId,
  });
  Future<void> unpinMessage({
    required String relationshipId,
    required String messageId,
  });

  /// Currently pinned messages for this relationship, newest-pinned first
  /// (max 3, enforced server-side). Live pin updates arrive via
  /// [watchConversationEvents] — message_pins changes are subscribed on the
  /// same shared per-relationship channel, so callers refetch this method
  /// on that stream's events rather than a dedicated pin-only stream.
  Future<List<Message>> getPinnedMessages(String relationshipId);

  /// Reacts to [messageId] with [emoji] (server enforces active
  /// relationship + message-not-deleted — see react_to_message RPC).
  /// Reacting again with a different emoji overwrites the caller's prior
  /// reaction on this message; it never adds a second row. Throws on any
  /// rejection.
  Future<void> addReaction({
    required String relationshipId,
    required String messageId,
    required String emoji,
  });

  /// Removes the caller's own reaction from [messageId], if any. A no-op
  /// (does not throw) if the caller had no reaction on this message.
  Future<void> removeReaction(String messageId);

  /// Requests a one-time upload slot for a new relationship avatar photo —
  /// mirrors [createMediaUploadIntent]'s shape but scoped to the
  /// relationship-avatars bucket via a separate RPC/table pipeline (see
  /// docs/superpowers/specs/2026-08-11-couple-chat-identity-design.md).
  Future<RelationshipAvatarUploadIntent> createRelationshipAvatarUploadIntent({
    required String relationshipId,
    required String mimeType,
  });

  Future<void> uploadRelationshipAvatarImage({
    required RelationshipAvatarUploadIntent intent,
    required String localPath,
    required String mimeType,
  });

  /// Validates the uploaded object against [intentId] and applies it as the
  /// relationship's chat_avatar_url, enqueuing async thumbnail generation.
  Future<void> applyRelationshipAvatar({
    required String relationshipId,
    required String intentId,
  });

  /// Everything the per-relationship channel delivers, as typed events: a
  /// message insert/update/delete (with its id), a relationship row change,
  /// a pin or reaction change (with the message id), or a `resync` — emitted
  /// on every successful (re)subscribe, which is the moment the socket may
  /// have missed anything (Spec 6.1).
  Stream<ChatRealtimeEvent> watchConversationEvents(String relationshipId);

  /// Fires when anything that changes the CONVERSATION LIST happens in any
  /// of the user's relationships: a new message (preview and unread
  /// count), a read receipt (unread count), or a relationship row change
  /// (name, avatar, archive).
  ///
  /// Separate from [watchConversationEvents], which is scoped to one open
  /// chat: the list needs every relationship at once, and is watched while
  /// no chat is open at all.
  Stream<void> watchInboxEvents(List<String> relationshipIds);
  Future<void> markDelivered(List<String> messageIds);

  /// Marks every undelivered partner message in a relationship delivered.
  ///
  /// Called from the conversation LIST: delivery means the recipient's
  /// device has the message, and that is true as soon as the list has
  /// fetched it -- not only when they open the chat, which is also when
  /// read is recorded.
  Future<void> markRelationshipDelivered(String relationshipId);
  Future<void> markConversationRead(String relationshipId);
  Future<bool> canAccessRelationship(String relationshipId);

  /// Reports the conversation the user is actively viewing so the backend can
  /// suppress a redundant push (Spec 9.2). Pass null to clear presence when the
  /// view is backgrounded or left. Best-effort; failures never block chat.
  Future<void> setPresence(String? relationshipId);

  /// Whether the partner is looking at this conversation right now.
  ///
  /// Deliberately a boolean and not a timestamp: Attune shows "Active in
  /// this chat", never a last-seen time. See partner_is_active_in_chat.
  Future<bool> partnerIsActiveInChat(String relationshipId);

  /// Broadcasts an ephemeral typing signal to the other member over Realtime
  /// (no DB write). Best-effort; failures never block messaging.
  void sendTyping(String relationshipId, {required bool typing});

  /// Ephemeral typing events from the partner on this relationship's channel.
  Stream<TypingEvent> watchTyping(String relationshipId);

  /// Releases the shared Realtime channel + streams for a relationship when its
  /// chat view is disposed, so channels don't accumulate across a session.
  Future<void> releaseChannel(String relationshipId);

  Future<void> dispose();
}

/// An ephemeral typing signal from a relationship member. Never persisted.
class TypingEvent {
  const TypingEvent(this.senderId, this.typing);
  final String senderId;
  final bool typing;
}

/// A keyset cursor over (sort_at, id).
///
/// sort_at, not created_at: a game card moves to the bottom of the chat
/// when the turn passes, and ordering by created_at would either freeze it
/// at the moment it was sent or -- if created_at were bumped instead --
/// corrupt this cursor, serving rows twice or skipping them mid-scroll.
/// created_at keeps its original meaning and still drives date separators.
class ChatMessageCursor {
  final DateTime sortAt;
  final String id;

  const ChatMessageCursor({required this.sortAt, required this.id});
}

class ChatMediaUploadIntent {
  final String intentId;
  final String storageKey;
  final DateTime expiresAt;
  final String bucket;

  const ChatMediaUploadIntent({
    required this.intentId,
    required this.storageKey,
    required this.expiresAt,
    required this.bucket,
  });
}

class RelationshipAvatarUploadIntent {
  final String intentId;
  final String storageKey;
  final DateTime expiresAt;
  final String bucket;

  const RelationshipAvatarUploadIntent({
    required this.intentId,
    required this.storageKey,
    required this.expiresAt,
    required this.bucket,
  });
}

class MessageEditHistoryEntry {
  final String previousContent;
  final DateTime editedAt;

  const MessageEditHistoryEntry({
    required this.previousContent,
    required this.editedAt,
  });
}

/// What a realtime frame on the conversation channel was about.
enum ChatRealtimeKind {
  /// The channel (re)subscribed: refetch everything that could have moved.
  resync,
  messageInsert,
  messageUpdate,
  messageDelete,
  relationship,
  pin,
  reaction,
}

/// One realtime frame, reduced to what the controller needs: the kind of
/// change and, when the table has one, the message it concerns. Never the
/// row itself — content must come from an authorized read, not a socket.
class ChatRealtimeEvent {
  const ChatRealtimeEvent(this.kind, {this.messageId, this.initial = false});

  /// [initial] marks the channel's FIRST subscribe: the chat that opened the
  /// channel has just read everything itself, so that resync only needs to
  /// cover the moments before the channel was live. Every later subscribe (a
  /// reconnect) is a full resync.
  const ChatRealtimeEvent.resync({bool initial = false})
    : this(ChatRealtimeKind.resync, initial: initial);

  final ChatRealtimeKind kind;
  final String? messageId;

  /// See [ChatRealtimeEvent.resync].
  final bool initial;

  /// Maps a postgres_changes frame. Pure, so it is testable without a socket.
  /// [eventType] is the lower-case realtime event name (`insert`, `update`,
  /// `delete`). A DELETE frame only has the old record (primary key under
  /// REPLICA IDENTITY DEFAULT; the whole row under FULL).
  static ChatRealtimeEvent? fromPostgresChange({
    required String table,
    required String eventType,
    required Map<String, dynamic> newRecord,
    required Map<String, dynamic> oldRecord,
  }) {
    String? idFrom(String column) {
      final value = newRecord[column] ?? oldRecord[column];
      return value is String ? value : null;
    }

    switch (table) {
      case 'messages':
        final kind = switch (eventType.toLowerCase()) {
          'insert' => ChatRealtimeKind.messageInsert,
          'delete' => ChatRealtimeKind.messageDelete,
          _ => ChatRealtimeKind.messageUpdate,
        };
        return ChatRealtimeEvent(kind, messageId: idFrom('id'));
      case 'relationships':
        return const ChatRealtimeEvent(ChatRealtimeKind.relationship);
      case 'message_pins':
        return ChatRealtimeEvent(
          ChatRealtimeKind.pin,
          messageId: idFrom('message_id'),
        );
      case 'message_reactions':
        return ChatRealtimeEvent(
          ChatRealtimeKind.reaction,
          messageId: idFrom('message_id'),
        );
    }
    return null;
  }

  @override
  String toString() {
    final flag = initial ? ', initial' : '';
    return 'ChatRealtimeEvent(${kind.name}, $messageId$flag)';
  }
}
