import 'package:attune/core/contacts/contact_card.dart';

enum MessageStatus { queued, sending, sent, delivered, read, failed }

/// Sentinel distinguishing "argument omitted" from "argument explicitly
/// passed as null" for [Message.copyWith]'s `assistantPayload` parameter
/// — every other nullable field on this entity only ever transitions
/// non-null -> non-null or is never cleared via copyWith, but a delete of
/// an Assist message must be able to clear this field back to null (spec
/// §5.3's tombstone), which the usual `newValue ?? this.value` pattern
/// cannot express.
const Object _unset = Object();

class Message {
  static const int maxContentRunes = 10000;
  final String id;
  final String clientMessageId;
  final String relationshipId;
  final String senderId;
  final String content;
  final DateTime createdAt;
  final String? mediaKey;
  final String? mediaType;

  /// Ordering position in the chat, distinct from [createdAt].
  ///
  /// Equal to createdAt for every ordinary message. A game card moves to
  /// the bottom when the turn passes, which bumps sort_at only -- so the
  /// date separator still shows when the game was actually sent.
  ///
  /// Defaulted from createdAt rather than required: the two are equal for
  /// every message except a resurfaced game card, so forcing every caller
  /// to pass it would be ceremony that buys nothing.
  final DateTime sortAt;

  /// Session-only ordering used to keep an optimistic bubble in the slot the
  /// user saw when they sent it. The authoritative [sortAt] remains untouched
  /// for pagination/cursors and is restored on the next cold open. Ordinary
  /// realtime hydration carries this value forward; game cards intentionally
  /// do not, because changing server sort_at is how an active game resurfaces.
  final DateTime presentationSortAt;

  /// Set on a game card; the session whose live status the bubble renders.
  final String? gameSessionId;

  bool get isGame => mediaType == 'game';

  /// A place a partner CHOSE to share -- never something the app
  /// revealed. The distinction is the whole feature.
  bool get isPlace => mediaType == 'place';

  /// A place sent with a photo (owner 2026-12-12): the photo is this
  /// message's media, shown beside the place and in the photo viewer.
  bool get hasPlacePhoto => isPlace && mediaKey != null;

  /// A live location share's card (send location phase 2): its times and
  /// latest point live in live_location_shares, never in the message.
  bool get isLiveLocation => mediaType == 'live_location';

  /// A location request's card (send location phase 3): a soft ask, with
  /// fixed words; no seen tick, never edited.
  bool get isLocationRequest => mediaType == 'location_request';

  /// An "I noticed…" note (Spec 7, research 06 B1): an ordinary message in a
  /// fixed form, shown with a leaf; never edited.
  bool get isAppreciation => mediaType == 'appreciation';

  /// A shared win (owner 2026-12-16): share_a_win posts its title with a
  /// trophy; the words are the calendar's, so never edited.
  bool get isWin => mediaType == 'win';

  /// "Take a pause" (Spec 8, research 06 B3 (a)): one of three fixed
  /// messages, and the partner's one fixed reply; never edited.
  bool get isPause => mediaType == 'pause';
  bool get isPauseReply => mediaType == 'pause_reply';

  /// The marker a game card leaves behind when it moves to the other
  /// side. Not a card: it carries no session and never opens a game.
  bool get isGameTrail => mediaType == 'game_trail';
  final String? mediaThumbnailKey;

  /// A photo's or video's BlurHash (owner 2026-12-12): the soft colour
  /// preview drawn while the picture loads. Null for anything else.
  final String? mediaBlurhash;
  final String? signedMediaUrl;
  final String? localMediaPath;
  final int? mediaDurationMs;
  final List<int>? waveform;
  final String? signedThumbnailUrl;
  final int? mediaWidth;
  final int? mediaHeight;

  /// A shared file's name as it was sent, and its size in bytes (the
  /// server's, from the stored object). Null for every other type.
  final String? fileName;
  final int? fileSizeBytes;

  /// A plan shared in the chat (owner 2026-12-11): the plan it opens, and
  /// the server's card (category_name, category_icon, category_color);
  /// its title is [content]. The link is null once the plan is gone.
  final String? planningEntryId;
  final Map<String, dynamic>? planCard;

  /// A contact shared in the chat (Contacts phase 1, 2026-12-11); its
  /// name is [content] (server-set). Null for every other type and once
  /// the message is deleted.
  final ContactCard? contactCard;
  final bool isViewOnce;

  /// Views the recipient has left on a streak. Null for every other
  /// message type.
  final int? streakViewsRemaining;

  bool get isStreak => mediaType == 'streak';
  final DateTime? viewedAt;
  final bool isSystemNotice;
  final String source;

  /// Server-owned AI Assistant provenance (AI Assistant spec §7.2):
  /// `'user'` for every ordinary message, `'attune_assist'` only for a
  /// durable Assist share. Never client-settable — this is a read of
  /// whatever the server already wrote, the same trust boundary
  /// `isSystemNotice`/`source` already model for this entity. Defaults
  /// to `'user'` so every pre-existing row/call site (which predates
  /// this column) is unaffected.
  final String messageOrigin;

  /// Server-owned, versioned payload for a durable Assist share (AI
  /// Assistant spec §5.3/§7.2): `{ schema_version, suggested_planning_item,
  /// sources }`. Null for every ordinary message — the
  /// `messages_assistant_payload_shape` CHECK constraint (spec §7.2's
  /// migration) guarantees the server never sets this unless
  /// [messageOrigin] is `'attune_assist'`, and never leaves it null when it
  /// is. Kept as the raw decoded JSON map rather than a typed model here:
  /// this entity is the shared, feature-agnostic Message read by every
  /// chat surface, while the typed decode of its two branches
  /// (task/event proposal vs. Nearby sources) belongs to the
  /// `ai_assistant` feature that actually renders it
  /// (`AttuneAssistBubble`), matching how `AssistDraftModel` already
  /// keeps that typed shape out of this entity.
  final Map<String, dynamic>? assistantPayload;

  /// What a system notice is about, so tapping it in the chat opens that
  /// (migration 20270110100500): `{"kind": "planning_entry", "entry_id":
  /// …}` for "🎉 Goal reached". Written only by the server; null for every
  /// other message and for notices about nothing to open.
  final Map<String, dynamic>? noticeTarget;

  /// The plan a notice opens, when it is about one.
  String? get noticeEntryId {
    final target = noticeTarget;
    if (!isSystemNotice || target == null) return null;
    final id = target['entry_id'];
    return target['kind'] == 'planning_entry' && id is String && id.isNotEmpty
        ? id
        : null;
  }

  final DateTime? deliveredAt;
  final DateTime? readAt;
  final MessageStatus status;
  final bool isMine;
  final String? replyToMessageId;
  final String? quotedText;

  /// Non-null only for a story reply (Task 6, spec §5.4) — the live link
  /// to `story_items.id`. Distinguishes a story quote from an ordinary
  /// message quote when both share the same [quotedText]/preview
  /// rendering path in MessageBubble: [replyToMessageId] is null for a
  /// story reply (there is no parent MESSAGE), so the two are mutually
  /// exclusive by construction, never by inference. Nullable and not
  /// reset by a hard story cascade client-side — the server's own
  /// `ON DELETE SET NULL` is what actually clears this column; a
  /// hydrated row simply reflects whatever the server currently has.
  final String? storyItemId;
  final DateTime? deletedAt;
  final DateTime? editedAt;

  /// The row's server `updated_at`, present only on rows read with that
  /// column (the changes-since read). Server-owned: the changes-since sync
  /// cursor advances from this and nothing else, never from a device-stamped
  /// [editedAt]/[deletedAt]/[viewedAt]. Not persisted in [toJson] — the
  /// cursor has its own cache slot.
  final DateTime? serverUpdatedAt;
  final Map<String, Set<String>> reactions;

  /// True while a video message's optimistic bubble is showing but the
  /// client-side ChatVideoPreparer compression that must finish before
  /// upload is still running. Client-only, like localMediaPath/
  /// signedMediaUrl — never sent to or read from the server and never true
  /// for a hydrated/canonical row.
  /// Lets VideoMessagePlayer render a compressing-progress state instead of
  /// trying to build a player around a video that isn't ready yet.
  final bool isPreparing;

  /// 0.0-1.0 compression progress, only meaningful while [isPreparing] is
  /// true — mirrors VideoPrepareProgressDialog's own normalized
  /// (value/100).clamp(0.0, 1.0) reading of video_compress's progress
  /// channel. Null before the first progress callback fires.
  final double? compressProgress;

  /// 0..1 while an upload attempt is moving bytes; null when no attempt is
  /// in flight (before the first, after each one ends). Non-null and below
  /// 1 is what draws the ring's cancel button. Only the optimistic row
  /// carries it; the canonical row replaces it.
  final double? uploadProgress;

  /// On-device path to a video's poster frame, set on the optimistic row so
  /// a just-sent video shows its real thumbnail immediately instead of a
  /// blank tile while the upload and server round-trip complete. Client-only
  /// like [localMediaPath] — never present on a server-hydrated row. Stable
  /// promoted cache paths are included in the encrypted local message cache
  /// so a reopened chat can paint immediately; view-once and streak paths are
  /// deliberately excluded.
  final String? localThumbnailPath;

  const Message({
    required this.id,
    required this.clientMessageId,
    required this.relationshipId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    required this.status,
    required this.isMine,
    this.mediaKey,
    this.mediaType,
    DateTime? sortAt,
    DateTime? presentationSortAt,
    this.gameSessionId,
    this.mediaThumbnailKey,
    this.mediaBlurhash,
    this.signedMediaUrl,
    this.localMediaPath,
    this.mediaDurationMs,
    this.waveform,
    this.signedThumbnailUrl,
    this.mediaWidth,
    this.mediaHeight,
    this.fileName,
    this.fileSizeBytes,
    this.planningEntryId,
    this.planCard,
    this.contactCard,
    this.isViewOnce = false,
    this.streakViewsRemaining,
    this.viewedAt,
    this.isSystemNotice = false,
    this.source = 'native',
    this.messageOrigin = 'user',
    this.assistantPayload,
    this.noticeTarget,
    this.deliveredAt,
    this.readAt,
    this.replyToMessageId,
    this.quotedText,
    this.storyItemId,
    this.deletedAt,
    this.editedAt,
    this.serverUpdatedAt,
    this.reactions = const {},
    this.isPreparing = false,
    this.compressProgress,
    this.uploadProgress,
    this.localThumbnailPath,
  }) : sortAt = sortAt ?? createdAt,
       presentationSortAt = presentationSortAt ?? sortAt ?? createdAt;

  factory Message.fromRow(
    Map<String, dynamic> row, {
    required String currentUserId,
  }) {
    final senderId = row['sender_id'] as String;
    final deliveredAt = _parseDateTime(row['delivered_at']);
    // The receipt the viewer may see (Spec 1a): written by the server only
    // while the couple shows seen-state. read_at itself is the recipient's
    // private marker and is not selectable by clients.
    final readAt = _parseDateTime(row['read_receipt_at']);

    return Message(
      id: row['id'] as String,
      clientMessageId: row['client_message_id'] as String,
      relationshipId: row['relationship_id'] as String,
      senderId: senderId,
      content: (row['content'] as String?) ?? '',
      createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
      mediaKey: row['media_url'] as String?,
      mediaType: row['media_type'] as String?,
      // Older rows predate the column; falling back to created_at keeps
      // them ordered exactly as before.
      sortAt:
          _parseDateTime(row['sort_at']) ??
          DateTime.parse(row['created_at'] as String).toLocal(),
      gameSessionId: row['game_session_id'] as String?,
      mediaThumbnailKey: row['media_thumbnail_url'] as String?,
      mediaBlurhash: row['media_blurhash'] as String?,
      mediaDurationMs: (row['media_duration_ms'] as num?)?.toInt(),
      waveform:
          (row['media_waveform'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList(),
      mediaWidth: (row['media_width'] as num?)?.toInt(),
      mediaHeight: (row['media_height'] as num?)?.toInt(),
      fileName: row['file_name'] as String?,
      fileSizeBytes: (row['file_size_bytes'] as num?)?.toInt(),
      planningEntryId: row['planning_entry_id'] as String?,
      planCard:
          row['plan_card'] is Map
              ? Map<String, dynamic>.from(row['plan_card'] as Map)
              : null,
      contactCard: ContactCard.tryParse(row['contact_card']),
      isViewOnce: (row['is_view_once'] as bool?) ?? false,
      streakViewsRemaining: (row['streak_views_remaining'] as num?)?.toInt(),
      viewedAt: _parseDateTime(row['viewed_at']),
      isSystemNotice: (row['is_system_notice'] as bool?) ?? false,
      source: (row['source'] as String?) ?? 'native',
      messageOrigin: (row['message_origin'] as String?) ?? 'user',
      assistantPayload:
          row['assistant_payload'] == null
              ? null
              : Map<String, dynamic>.from(row['assistant_payload'] as Map),
      noticeTarget:
          row['notice_target'] is Map
              ? Map<String, dynamic>.from(row['notice_target'] as Map)
              : null,
      deliveredAt: deliveredAt,
      readAt: readAt,
      isMine: senderId == currentUserId,
      status: _deriveStatus(
        senderId: senderId,
        currentUserId: currentUserId,
        deliveredAt: deliveredAt,
        readAt: readAt,
      ),
      replyToMessageId: row['reply_to_message_id'] as String?,
      quotedText: row['quoted_text'] as String?,
      storyItemId: row['story_item_id'] as String?,
      deletedAt: _parseDateTime(row['deleted_at']),
      editedAt: _parseDateTime(row['edited_at']),
      serverUpdatedAt: _parseDateTime(row['updated_at']),
    );
  }

  factory Message.optimistic({
    required String id,
    required String clientMessageId,
    required String relationshipId,
    required String senderId,
    required String content,
    required DateTime createdAt,
    String? mediaKey,
    String? mediaType,
    String? mediaThumbnailKey,
    String? localMediaPath,
    int? mediaDurationMs,
    List<int>? waveform,
    int? mediaWidth,
    int? mediaHeight,
    String? fileName,
    int? fileSizeBytes,
    String? planningEntryId,
    Map<String, dynamic>? planCard,
    ContactCard? contactCard,
    bool isViewOnce = false,
    int? streakViewsRemaining,
    String? replyToMessageId,
    String? quotedText,
    String? storyItemId,
    bool isPreparing = false,
    double? compressProgress,
    String? localThumbnailPath,
  }) {
    return Message(
      id: id,
      clientMessageId: clientMessageId,
      relationshipId: relationshipId,
      senderId: senderId,
      content: content,
      createdAt: createdAt,
      sortAt: createdAt,
      mediaKey: mediaKey,
      mediaType: mediaType,
      localMediaPath: localMediaPath,
      mediaDurationMs: mediaDurationMs,
      waveform: waveform,
      mediaWidth: mediaWidth,
      mediaHeight: mediaHeight,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      planningEntryId: planningEntryId,
      planCard: planCard,
      contactCard: contactCard,
      isViewOnce: isViewOnce,
      streakViewsRemaining: streakViewsRemaining,
      source: 'native',
      messageOrigin: 'user',
      status: MessageStatus.sending,
      isMine: true,
      replyToMessageId: replyToMessageId,
      quotedText: quotedText,
      storyItemId: storyItemId,
      isPreparing: isPreparing,
      compressProgress: compressProgress,
      localThumbnailPath: localThumbnailPath,
    );
  }

  Message copyWith({
    String? id,
    String? clientMessageId,
    String? relationshipId,
    String? senderId,
    String? content,
    DateTime? createdAt,
    DateTime? sortAt,
    DateTime? presentationSortAt,
    String? gameSessionId,
    String? mediaKey,
    String? mediaType,
    String? mediaThumbnailKey,
    String? mediaBlurhash,
    String? signedMediaUrl,
    String? localMediaPath,
    int? mediaDurationMs,
    List<int>? waveform,
    String? signedThumbnailUrl,
    int? mediaWidth,
    int? mediaHeight,
    String? fileName,
    int? fileSizeBytes,
    String? planningEntryId,
    // Object? so a delete can clear them (Contacts final review M-5): pass
    // null to clear, omit to keep (the same sentinel as [assistantPayload]).
    Object? planCard = _unset,
    Object? contactCard = _unset,
    bool? isViewOnce,
    DateTime? viewedAt,
    int? streakViewsRemaining,
    bool? isSystemNotice,
    String? source,
    String? messageOrigin,
    Object? assistantPayload = _unset,
    DateTime? deliveredAt,
    DateTime? readAt,
    MessageStatus? status,
    bool? isMine,
    String? replyToMessageId,
    String? quotedText,
    String? storyItemId,
    DateTime? deletedAt,
    DateTime? editedAt,
    DateTime? serverUpdatedAt,
    Map<String, Set<String>>? reactions,
    bool? isPreparing,
    double? compressProgress,
    // Object? so an attempt that ended can clear it: pass null to clear,
    // omit to keep (the same sentinel as [assistantPayload]).
    Object? uploadProgress = _unset,
    String? localThumbnailPath,
  }) {
    return Message(
      id: id ?? this.id,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      relationshipId: relationshipId ?? this.relationshipId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      sortAt: sortAt ?? this.sortAt,
      presentationSortAt: presentationSortAt ?? this.presentationSortAt,
      gameSessionId: gameSessionId ?? this.gameSessionId,
      mediaKey: mediaKey ?? this.mediaKey,
      mediaType: mediaType ?? this.mediaType,
      mediaThumbnailKey: mediaThumbnailKey ?? this.mediaThumbnailKey,
      mediaBlurhash: mediaBlurhash ?? this.mediaBlurhash,
      signedMediaUrl: signedMediaUrl ?? this.signedMediaUrl,
      localMediaPath: localMediaPath ?? this.localMediaPath,
      mediaDurationMs: mediaDurationMs ?? this.mediaDurationMs,
      waveform: waveform ?? this.waveform,
      signedThumbnailUrl: signedThumbnailUrl ?? this.signedThumbnailUrl,
      mediaWidth: mediaWidth ?? this.mediaWidth,
      mediaHeight: mediaHeight ?? this.mediaHeight,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      planningEntryId: planningEntryId ?? this.planningEntryId,
      planCard:
          identical(planCard, _unset)
              ? this.planCard
              : planCard as Map<String, dynamic>?,
      contactCard:
          identical(contactCard, _unset)
              ? this.contactCard
              : contactCard as ContactCard?,
      isViewOnce: isViewOnce ?? this.isViewOnce,
      viewedAt: viewedAt ?? this.viewedAt,
      streakViewsRemaining: streakViewsRemaining ?? this.streakViewsRemaining,
      isSystemNotice: isSystemNotice ?? this.isSystemNotice,
      source: source ?? this.source,
      messageOrigin: messageOrigin ?? this.messageOrigin,
      assistantPayload:
          identical(assistantPayload, _unset)
              ? this.assistantPayload
              : assistantPayload as Map<String, dynamic>?,
      noticeTarget: noticeTarget,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
      status: status ?? this.status,
      isMine: isMine ?? this.isMine,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      quotedText: quotedText ?? this.quotedText,
      storyItemId: storyItemId ?? this.storyItemId,
      deletedAt: deletedAt ?? this.deletedAt,
      editedAt: editedAt ?? this.editedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      reactions: reactions ?? this.reactions,
      isPreparing: isPreparing ?? this.isPreparing,
      compressProgress: compressProgress ?? this.compressProgress,
      uploadProgress:
          identical(uploadProgress, _unset)
              ? this.uploadProgress
              : (uploadProgress as num?)?.toDouble(),
      localThumbnailPath: localThumbnailPath ?? this.localThumbnailPath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientMessageId': clientMessageId,
      'relationshipId': relationshipId,
      'senderId': senderId,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'sortAt': sortAt.toIso8601String(),
      'gameSessionId': gameSessionId,
      'mediaKey': mediaKey,
      'mediaType': mediaType,
      'mediaThumbnailKey': mediaThumbnailKey,
      // Deleted for everyone: its colours go with it, as on the server.
      'mediaBlurhash': deletedAt == null ? mediaBlurhash : null,
      'localMediaPath': !isViewOnce && !isStreak ? localMediaPath : null,
      'localThumbnailPath':
          !isViewOnce && !isStreak ? localThumbnailPath : null,
      'mediaDurationMs': mediaDurationMs,
      'waveform': waveform,
      'mediaWidth': mediaWidth,
      'mediaHeight': mediaHeight,
      'fileName': fileName,
      'fileSizeBytes': fileSizeBytes,
      'planningEntryId': planningEntryId,
      'planCard': planCard,
      'contactCard': contactCard?.toJson(),
      'isViewOnce': isViewOnce,
      'viewedAt': viewedAt?.toIso8601String(),
      'streakViewsRemaining': streakViewsRemaining,
      'isSystemNotice': isSystemNotice,
      'source': source,
      'messageOrigin': messageOrigin,
      'assistantPayload': assistantPayload,
      'noticeTarget': noticeTarget,
      'deliveredAt': deliveredAt?.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
      'editedAt': editedAt?.toIso8601String(),
      'status': status.name,
      'isMine': isMine,
      'replyToMessageId': replyToMessageId,
      'quotedText': quotedText,
      'storyItemId': storyItemId,
      'reactions': reactions.map((emoji, ids) => MapEntry(emoji, ids.toList())),
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      clientMessageId: json['clientMessageId'] as String,
      relationshipId: json['relationshipId'] as String,
      senderId: json['senderId'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      sortAt:
          json['sortAt'] == null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.parse(json['sortAt'] as String),
      gameSessionId: json['gameSessionId'] as String?,
      mediaKey: json['mediaKey'] as String?,
      mediaType: json['mediaType'] as String?,
      mediaThumbnailKey: json['mediaThumbnailKey'] as String?,
      mediaBlurhash: json['mediaBlurhash'] as String?,
      localMediaPath: json['localMediaPath'] as String?,
      mediaDurationMs: (json['mediaDurationMs'] as num?)?.toInt(),
      waveform:
          (json['waveform'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList(),
      mediaWidth: (json['mediaWidth'] as num?)?.toInt(),
      mediaHeight: (json['mediaHeight'] as num?)?.toInt(),
      fileName: json['fileName'] as String?,
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt(),
      planningEntryId: json['planningEntryId'] as String?,
      planCard:
          json['planCard'] is Map
              ? Map<String, dynamic>.from(json['planCard'] as Map)
              : null,
      contactCard: ContactCard.tryParse(json['contactCard']),
      localThumbnailPath: json['localThumbnailPath'] as String?,
      isViewOnce: (json['isViewOnce'] as bool?) ?? false,
      viewedAt: _parseDateTime(json['viewedAt']),
      streakViewsRemaining: (json['streakViewsRemaining'] as num?)?.toInt(),
      isSystemNotice: (json['isSystemNotice'] as bool?) ?? false,
      source: (json['source'] as String?) ?? 'native',
      messageOrigin: (json['messageOrigin'] as String?) ?? 'user',
      assistantPayload:
          json['assistantPayload'] == null
              ? null
              : Map<String, dynamic>.from(json['assistantPayload'] as Map),
      noticeTarget:
          json['noticeTarget'] is Map
              ? Map<String, dynamic>.from(json['noticeTarget'] as Map)
              : null,
      deliveredAt: _parseDateTime(json['deliveredAt']),
      readAt: _parseDateTime(json['readAt']),
      deletedAt: _parseDateTime(json['deletedAt']),
      editedAt: _parseDateTime(json['editedAt']),
      status: MessageStatus.values.byName(json['status'] as String),
      isMine: json['isMine'] as bool,
      replyToMessageId: json['replyToMessageId'] as String?,
      quotedText: json['quotedText'] as String?,
      storyItemId: json['storyItemId'] as String?,
      reactions:
          (json['reactions'] as Map<String, dynamic>?)?.map(
            (emoji, ids) => MapEntry(
              emoji,
              (ids as List<dynamic>).map((e) => e as String).toSet(),
            ),
          ) ??
          const {},
    );
  }

  // True whenever we know what this media IS — mediaKey (the stable
  // storage path) alone is sufficient, same as an already-resolved
  // signedMediaUrl or a client-local file. NOT gated on requiring
  // signedMediaUrl/localMediaPath specifically: a locally-restored (cached)
  // message has mediaKey but no signedMediaUrl yet — requiring the URL made
  // every cached media message flash "Unsupported message" before
  // ChatController's hydration pass re-signed it moments later. Resolving a
  // URL from mediaKey is the rendering widget's job (see
  // signedMediaUrlProvider), not a precondition for recognizing the type.
  bool get hasImage =>
      mediaType == 'image' &&
      (mediaKey != null || signedMediaUrl != null || localMediaPath != null);
  bool get hasAudio =>
      mediaType == 'audio' &&
      (mediaKey != null || signedMediaUrl != null || localMediaPath != null);
  bool get hasVideo =>
      mediaType == 'video' &&
      (mediaKey != null || signedMediaUrl != null || localMediaPath != null);

  /// A plan shared in the chat (owner 2026-12-11).
  bool get isPlanShare => mediaType == 'plan';

  /// A shared plan's title, from its card (the server writes it from the
  /// plan; 20270110101200). The message text is the sender's caption.
  String? get planTitle {
    final title = planCard?['title'];
    return title is String && title.trim().isNotEmpty ? title : null;
  }

  /// A contact shared in the chat (Contacts phase 1, 2026-12-11).
  bool get isContactShare => mediaType == 'contact';

  /// A shared document (owner 2026-12-11).
  bool get hasFile =>
      mediaType == 'file' &&
      (mediaKey != null || signedMediaUrl != null || localMediaPath != null);
  bool get isEphemeralVideoAvailable =>
      isViewOnce &&
      viewedAt == null &&
      (localMediaPath != null || signedMediaUrl != null);
  bool get isEphemeralVideoExpired => isViewOnce && viewedAt != null;
  bool get isQueued => status == MessageStatus.queued;
  bool get isSending => status == MessageStatus.sending;
  bool get isFailed => status == MessageStatus.failed;
  bool get isRead => status == MessageStatus.read;
  bool get isDelivered => status == MessageStatus.delivered;
  bool get isImported => source.startsWith('import:');

  bool get isDeleted => deletedAt != null;

  /// True for a durable Assist share — server-owned provenance, never
  /// inferred from content (AI Assistant spec §7.2/§0's own P0 finding
  /// about exactly that mistake). "Ask Attune" must never be offered on
  /// a message that is itself already an Assist output.
  bool get isAttuneAssistOutput => messageOrigin == 'attune_assist';

  /// AI Assistant spec §3's client-side "Ask Attune" eligibility gate:
  /// non-deleted, non-blank, at most 4,000 characters, and an ordinary
  /// user-authored row — never a game/place/media-only card, a system
  /// notice, or an Assist output. Deliberately mirrors
  /// [canEdit]/[canDelete]'s shape (a pure, computed-once predicate on the
  /// message alone) rather than folding into it: the two gates protect
  /// different actions and diverge on sender (Edit/Delete requires
  /// [currentUserId] to match; Ask Attune does not).
  ///
  /// This is a UX gate only — both edge functions independently
  /// enforce the same rules server-side.
  bool get isEligibleForAskAttune {
    if (isDeleted) return false;
    if (isSystemNotice) return false;
    if (isAttuneAssistOutput) return false;
    if (mediaType != null) return false;
    final trimmed = content.trim();
    if (trimmed.isEmpty) return false;
    return content.length <= 4000;
  }

  /// True only for the sender's own message, not yet deleted, sent within
  /// the last 5 minutes, AND not an Attune Assist share. [now] is
  /// injectable for testing; callers pass DateTime.now() in production.
  ///
  /// The Assist exclusion is spec §5.3's "may be deleted under the
  /// existing five-minute sender rule but may not be edited in place" —
  /// an Assist message is immutable-in-place regardless of sender/time
  /// window, matching `edit_message`'s own server-side
  /// `assist_message_immutable` rejection (checked ahead of every other
  /// predicate there too), so this can never drift from what the RPC
  /// actually allows. [canDelete] deliberately has NO such exclusion —
  /// only [canEdit] does.
  bool canEdit({required String currentUserId, required DateTime now}) {
    if (isAttuneAssistOutput) return false;
    // Chat review #19: a system notice is server-authored; edit_message
    // refuses it even though it carries my sender id.
    if (isSystemNotice) return false;
    // Spec 7 (plan review I4): never rewritten under its leaf.
    if (isAppreciation) return false;
    // A win's words live on its calendar item; the guard refuses a rewrite.
    if (isWin) return false;
    // Spec 8 (plan review I4): nor a pause or its reply.
    if (isPause || isPauseReply) return false;
    // Games review M-1: a game card is the game's live record and its
    // trail is a move; edit_message refuses both.
    if (isGame || isGameTrail) return false;
    // Contacts phase 1: a contact's text is its card's name (server-set);
    // editing it would part the two. Send a new card instead.
    if (isContactShare) return false;
    // Send location phase 2: a live card's text is fixed words; the server
    // refuses a rewrite (messages_live_location_guard).
    if (isLiveLocation) return false;
    // Send location phase 3: a request's text is fixed words; the server
    // refuses a rewrite (messages_location_request_guard).
    if (isLocationRequest) return false;
    // Send location fix pass (final review M-2): a place's text is its name,
    // set with its point; the server refuses a rewrite
    // (messages_place_text_guard). Delete and send again instead.
    if (isPlace) return false;
    // A shared plan's caption edits like a photo's (20270110101200); with
    // no caption there is nothing to edit (edit_message refuses it).
    if (isPlanShare && content.trim().isEmpty) return false;
    return _withinEditDeleteWindow(currentUserId: currentUserId, now: now);
  }

  /// True only for the sender's own message, not yet deleted, sent within
  /// the last 5 minutes — unchanged for an Assist message (spec §5.3:
  /// deletable under the ordinary rule even though not editable). Never
  /// for a system notice (chat review #19: the screenshotter cannot hide
  /// "X took a screenshot"; delete_message refuses it too).
  /// [now] is injectable for testing; callers pass DateTime.now() in
  /// production.
  bool canDelete({required String currentUserId, required DateTime now}) {
    if (isSystemNotice) return false;
    // Games review M-1: nor a game card or its trail (delete_message
    // refuses both).
    if (isGame || isGameTrail) return false;
    return _withinEditDeleteWindow(currentUserId: currentUserId, now: now);
  }

  bool _withinEditDeleteWindow({
    required String currentUserId,
    required DateTime now,
  }) {
    if (senderId != currentUserId) return false;
    if (isDeleted) return false;
    return now.difference(createdAt) < const Duration(minutes: 5);
  }

  static bool isValidContent(String value, {bool hasMedia = false}) {
    if (!hasMedia && value.trim().isEmpty) return false;
    return value.runes.length <= maxContentRunes;
  }

  static MessageStatus _deriveStatus({
    required String senderId,
    required String currentUserId,
    required DateTime? deliveredAt,
    required DateTime? readAt,
  }) {
    if (senderId != currentUserId) {
      return MessageStatus.sent;
    }
    if (readAt != null) return MessageStatus.read;
    if (deliveredAt != null) return MessageStatus.delivered;
    return MessageStatus.sent;
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value).toLocal();
    }
    return null;
  }
}
