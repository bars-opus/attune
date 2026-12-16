import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('voice message fields', () {
    test(
      'hasAudio is true only when mediaType is audio and media is available',
      () {
        final withLocal = Message(
          id: 'm1',
          clientMessageId: 'c1',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sending,
          isMine: true,
          mediaType: 'audio',
          localMediaPath: '/tmp/voice.m4a',
          mediaDurationMs: 4200,
          waveform: List.filled(100, 10),
        );
        expect(withLocal.hasAudio, isTrue);

        // copyWith's `?? this.x` pattern can't null out a field — verify via a
        // fresh construction instead, matching how hasImage's own tests (if
        // any) would need to be checked for the same copyWith limitation.
        final noMedia = Message(
          id: 'm2',
          clientMessageId: 'c2',
          relationshipId: 'r1',
          senderId: 's1',
          content: 'text only',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sent,
          isMine: true,
        );
        expect(noMedia.hasAudio, isFalse);

        final imageMessage = Message(
          id: 'm3',
          clientMessageId: 'c3',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sent,
          isMine: true,
          mediaType: 'image',
          signedMediaUrl: 'https://example.com/img.jpg',
        );
        expect(imageMessage.hasAudio, isFalse);
      },
    );

    test('toJson/fromJson round-trips mediaDurationMs and waveform', () {
      final original = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 15, 9),
        status: MessageStatus.sent,
        isMine: true,
        mediaType: 'audio',
        mediaKey: 'chat-media/abc.m4a',
        mediaDurationMs: 12345,
        waveform: [1, 2, 3, 250, 0],
      );

      final restored = Message.fromJson(original.toJson());
      expect(restored.mediaDurationMs, 12345);
      expect(restored.waveform, [1, 2, 3, 250, 0]);
    });

    test('fromJson defaults mediaDurationMs/waveform to null when absent', () {
      final textOnly = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: 'hello',
        createdAt: DateTime(2026, 8, 15),
        status: MessageStatus.sent,
        isMine: true,
      );
      final restored = Message.fromJson(textOnly.toJson());
      expect(restored.mediaDurationMs, isNull);
      expect(restored.waveform, isNull);
    });

    test(
      'copyWith preserves mediaDurationMs and waveform when not overridden',
      () {
        final original = Message(
          id: 'm1',
          clientMessageId: 'c1',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sending,
          isMine: true,
          mediaType: 'audio',
          mediaDurationMs: 5000,
          waveform: [5, 10, 15],
        );
        final copied = original.copyWith(status: MessageStatus.sent);
        expect(copied.mediaDurationMs, 5000);
        expect(copied.waveform, [5, 10, 15]);
      },
    );
  });

  group('video message fields', () {
    test('normal media cache paths survive encrypted-cache serialization', () {
      final original = Message(
        id: 'm-cache',
        clientMessageId: 'c-cache',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 15),
        status: MessageStatus.sent,
        isMine: true,
        mediaType: 'video',
        mediaKey: 'chat-media/video.mp4',
        mediaThumbnailKey: 'chat-media/poster.jpg',
        localMediaPath: '/cache/video.mp4',
        localThumbnailPath: '/cache/poster.jpg',
      );

      final restored = Message.fromJson(original.toJson());
      expect(restored.localMediaPath, '/cache/video.mp4');
      expect(restored.localThumbnailPath, '/cache/poster.jpg');
    });

    test('ephemeral and streak cache paths are never serialized', () {
      Message privateMessage(String type, {bool viewOnce = false}) => Message(
        id: 'm-$type',
        clientMessageId: 'c-$type',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 15),
        status: MessageStatus.sent,
        isMine: true,
        mediaType: type,
        mediaKey: 'chat-media/private',
        localMediaPath: '/cache/private',
        localThumbnailPath: '/cache/private-poster',
        isViewOnce: viewOnce,
      );

      final viewOnce = Message.fromJson(
        privateMessage('video', viewOnce: true).toJson(),
      );
      final streak = Message.fromJson(privateMessage('streak').toJson());
      expect(viewOnce.localMediaPath, isNull);
      expect(viewOnce.localThumbnailPath, isNull);
      expect(streak.localMediaPath, isNull);
      expect(streak.localThumbnailPath, isNull);
    });

    test(
      'hasVideo is true only when mediaType is video and media is available',
      () {
        final withLocal = Message(
          id: 'm1',
          clientMessageId: 'c1',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sending,
          isMine: true,
          mediaType: 'video',
          localMediaPath: '/tmp/clip.mp4',
        );
        expect(withLocal.hasVideo, isTrue);

        final noMedia = Message(
          id: 'm2',
          clientMessageId: 'c2',
          relationshipId: 'r1',
          senderId: 's1',
          content: 'text only',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sent,
          isMine: true,
        );
        expect(noMedia.hasVideo, isFalse);

        final audioMessage = Message(
          id: 'm3',
          clientMessageId: 'c3',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 15),
          status: MessageStatus.sent,
          isMine: true,
          mediaType: 'audio',
          signedMediaUrl: 'https://example.com/voice.m4a',
        );
        expect(audioMessage.hasVideo, isFalse);
      },
    );

    test('signedThumbnailUrl is NOT persisted via toJson/fromJson', () {
      final original = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 15, 9),
        status: MessageStatus.sent,
        isMine: true,
        mediaType: 'video',
        mediaKey: 'chat-media/abc.mp4',
        signedMediaUrl: 'https://example.com/abc.mp4',
        signedThumbnailUrl: 'https://example.com/abc.jpg',
      );

      final json = original.toJson();
      expect(json.containsKey('signedThumbnailUrl'), isFalse);

      final restored = Message.fromJson(json);
      expect(restored.signedThumbnailUrl, isNull);
    });

    test('copyWith preserves signedThumbnailUrl when not overridden', () {
      final original = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 15),
        status: MessageStatus.sending,
        isMine: true,
        mediaType: 'video',
        signedThumbnailUrl: 'https://example.com/poster.jpg',
      );
      final copied = original.copyWith(status: MessageStatus.sent);
      expect(copied.signedThumbnailUrl, 'https://example.com/poster.jpg');
    });
  });

  group('ephemeral video fields', () {
    test('isViewOnce defaults to false and viewedAt defaults to null', () {
      final message = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 16),
        status: MessageStatus.sent,
        isMine: true,
        mediaType: 'video',
      );
      expect(message.isViewOnce, isFalse);
      expect(message.viewedAt, isNull);
    });

    test(
      'isEphemeralVideoAvailable is true only when view-once, unviewed, and media is present',
      () {
        final available = Message(
          id: 'm1',
          clientMessageId: 'c1',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 16),
          status: MessageStatus.sending,
          isMine: true,
          mediaType: 'video',
          isViewOnce: true,
          localMediaPath: '/tmp/clip.mp4',
        );
        expect(available.isEphemeralVideoAvailable, isTrue);
        expect(available.isEphemeralVideoExpired, isFalse);

        final notViewOnce = available.copyWith(isViewOnce: false);
        expect(notViewOnce.isEphemeralVideoAvailable, isFalse);

        final noMediaYet = Message(
          id: 'm2',
          clientMessageId: 'c2',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 16),
          status: MessageStatus.sending,
          isMine: true,
          mediaType: 'video',
          isViewOnce: true,
        );
        expect(noMediaYet.isEphemeralVideoAvailable, isFalse);
        expect(noMediaYet.isEphemeralVideoExpired, isFalse);
      },
    );

    test(
      'isEphemeralVideoExpired is true once viewedAt is set, regardless of media presence',
      () {
        final expired = Message(
          id: 'm1',
          clientMessageId: 'c1',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 16),
          status: MessageStatus.sent,
          isMine: true,
          mediaType: 'video',
          isViewOnce: true,
          viewedAt: DateTime(2026, 8, 16, 12),
        );
        expect(expired.isEphemeralVideoExpired, isTrue);
        expect(expired.isEphemeralVideoAvailable, isFalse);
      },
    );

    test(
      'a non-view-once video message is never ephemeral-available or -expired',
      () {
        final ordinary = Message(
          id: 'm1',
          clientMessageId: 'c1',
          relationshipId: 'r1',
          senderId: 's1',
          content: '',
          createdAt: DateTime(2026, 8, 16),
          status: MessageStatus.sent,
          isMine: true,
          mediaType: 'video',
          signedMediaUrl: 'https://example.com/clip.mp4',
        );
        expect(ordinary.isEphemeralVideoAvailable, isFalse);
        expect(ordinary.isEphemeralVideoExpired, isFalse);
        expect(
          ordinary.hasVideo,
          isTrue,
        ); // unaffected — this is Part 1's gallery-video path
      },
    );

    test('isViewOnce and viewedAt persist through toJson/fromJson', () {
      final original = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 16, 9),
        status: MessageStatus.sent,
        isMine: true,
        mediaType: 'video',
        isViewOnce: true,
        viewedAt: DateTime(2026, 8, 16, 10),
      );
      final restored = Message.fromJson(original.toJson());
      expect(restored.isViewOnce, isTrue);
      expect(restored.viewedAt, DateTime(2026, 8, 16, 10));
    });

    test('copyWith preserves isViewOnce/viewedAt when not overridden', () {
      final original = Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 's1',
        content: '',
        createdAt: DateTime(2026, 8, 16),
        status: MessageStatus.sending,
        isMine: true,
        mediaType: 'video',
        isViewOnce: true,
      );
      final copied = original.copyWith(status: MessageStatus.sent);
      expect(copied.isViewOnce, isTrue);
      expect(copied.viewedAt, isNull);
    });
  });

  group('isEligibleForAskAttune (AI Assistant spec §3)', () {
    Message ordinaryMessage({
      String content = 'a perfectly ordinary message',
      DateTime? deletedAt,
      bool isSystemNotice = false,
      String? mediaType,
      String messageOrigin = 'user',
    }) {
      return Message(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: 'r1',
        senderId: 'partner',
        content: content,
        createdAt: DateTime(2026, 9, 18),
        status: MessageStatus.sent,
        isMine: false,
        deletedAt: deletedAt,
        isSystemNotice: isSystemNotice,
        mediaType: mediaType,
        messageOrigin: messageOrigin,
      );
    }

    test('true for an ordinary, non-deleted, in-range text message', () {
      expect(ordinaryMessage().isEligibleForAskAttune, isTrue);
    });

    test('false when the message is deleted', () {
      expect(
        ordinaryMessage(deletedAt: DateTime(2026, 9, 18)).isEligibleForAskAttune,
        isFalse,
      );
    });

    test('false when content is blank/whitespace-only', () {
      expect(ordinaryMessage(content: '   ').isEligibleForAskAttune, isFalse);
    });

    test('false when content exceeds 4,000 characters', () {
      expect(
        ordinaryMessage(content: 'a' * 4001).isEligibleForAskAttune,
        isFalse,
      );
    });

    test('true at exactly the 4,000 character boundary', () {
      expect(
        ordinaryMessage(content: 'a' * 4000).isEligibleForAskAttune,
        isTrue,
      );
    });

    test('false for a media-only card (game/place/image/etc)', () {
      expect(
        ordinaryMessage(mediaType: 'image').isEligibleForAskAttune,
        isFalse,
      );
    });

    test('false for a system notice', () {
      expect(
        ordinaryMessage(isSystemNotice: true).isEligibleForAskAttune,
        isFalse,
      );
    });

    test('false for an existing Attune Assist output message', () {
      expect(
        ordinaryMessage(messageOrigin: 'attune_assist').isEligibleForAskAttune,
        isFalse,
      );
      expect(
        ordinaryMessage(
          messageOrigin: 'attune_assist',
        ).isAttuneAssistOutput,
        isTrue,
      );
    });
  });

  group('read receipts (Spec 1a)', () {
    Map<String, dynamic> row({String? readAt, String? receiptAt}) => {
      'id': 'm1',
      'relationship_id': 'r1',
      'sender_id': 'me',
      'client_message_id': 'c1',
      'content': 'hi',
      'created_at': '2026-10-17T10:00:00Z',
      'delivered_at': '2026-10-17T10:01:00Z',
      'read_at': readAt,
      'read_receipt_at': receiptAt,
      'media_url': null,
      'media_thumbnail_url': null,
      'media_type': null,
      'source': 'native',
    };

    test('the tick comes from read_receipt_at only', () {
      final m = Message.fromRow(
        row(receiptAt: '2026-10-17T10:05:00Z'),
        currentUserId: 'me',
      );
      expect(m.status, MessageStatus.read);
      expect(m.readAt, DateTime.utc(2026, 10, 17, 10, 5).toLocal());
    });

    test('a private read_at alone never becomes a tick', () {
      // read_at is not selectable by clients any more; if a stale cache or a
      // misconfigured grant ever hands it over, it still must not render.
      final m = Message.fromRow(
        row(readAt: '2026-10-17T10:05:00Z'),
        currentUserId: 'me',
      );
      expect(m.readAt, isNull);
      expect(m.status, MessageStatus.delivered);
    });
  });

  group('notice targets (owner 2026-12-11)', () {
    Map<String, dynamic> row({
      bool notice = true,
      Map<String, dynamic>? target,
    }) => {
      'id': 'm1',
      'relationship_id': 'r1',
      'sender_id': 'me',
      'client_message_id': 'c1',
      'content': '🎉 Goal reached: Trip to Accra',
      'created_at': '2026-12-11T10:00:00Z',
      'source': 'native',
      'is_system_notice': notice,
      'notice_target': target,
    };

    test('a goal notice names the plan it opens, and keeps it when cached', () {
      final m = Message.fromRow(
        row(target: {'kind': 'planning_entry', 'entry_id': 'e1'}),
        currentUserId: 'me',
      );
      expect(m.noticeEntryId, 'e1');
      expect(Message.fromJson(m.toJson()).noticeEntryId, 'e1');
    });

    test('a notice about nothing, or of another kind, opens nothing', () {
      expect(
        Message.fromRow(row(), currentUserId: 'me').noticeEntryId,
        isNull,
      );
      expect(
        Message.fromRow(
          row(target: {'kind': 'something_else', 'entry_id': 'e1'}),
          currentUserId: 'me',
        ).noticeEntryId,
        isNull,
      );
    });

    test('only a system notice opens a plan', () {
      final m = Message.fromRow(
        row(notice: false, target: {'kind': 'planning_entry', 'entry_id': 'e1'}),
        currentUserId: 'me',
      );
      expect(m.noticeEntryId, isNull);
    });

    test('a cache written before targets existed reads as no target', () {
      final json = Message.fromRow(row(), currentUserId: 'me').toJson()
        ..remove('noticeTarget');
      expect(Message.fromJson(json).noticeTarget, isNull);
    });
  });

  group('shared files (owner 2026-12-11)', () {
    test('a file row reads its name and size, and keeps them when cached', () {
      final m = Message.fromRow({
        'id': 'm1',
        'relationship_id': 'r1',
        'sender_id': 'me',
        'client_message_id': 'c1',
        'content': '',
        'created_at': '2026-12-11T10:00:00Z',
        'source': 'native',
        'media_url': 'chat-media/abc.pdf',
        'media_type': 'file',
        'file_name': 'Lease agreement.pdf',
        'file_size_bytes': 1258291,
      }, currentUserId: 'me');

      expect(m.hasFile, isTrue);
      expect(m.hasImage, isFalse);
      expect(m.fileName, 'Lease agreement.pdf');
      expect(m.fileSizeBytes, 1258291);
      final cached = Message.fromJson(m.toJson());
      expect(cached.fileName, 'Lease agreement.pdf');
      expect(cached.fileSizeBytes, 1258291);
      expect(cached.hasFile, isTrue);
    });
  });

  group('shared plans (owner 2026-12-11)', () {
    test('a plan row reads its link and card, and keeps them when cached', () {
      final m = Message.fromRow({
        'id': 'm1',
        'relationship_id': 'r1',
        'sender_id': 'me',
        'client_message_id': 'c1',
        'content': 'Shall we book this?',
        'created_at': '2026-12-11T10:00:00Z',
        'source': 'native',
        'media_type': 'plan',
        'planning_entry_id': 'e1',
        'plan_card': {
          'title': 'Trip to Accra',
          'category_name': 'Trips',
          'category_icon': 'plane',
        },
      }, currentUserId: 'me');

      expect(m.isPlanShare, isTrue);
      expect(m.planTitle, 'Trip to Accra');
      expect(m.content, 'Shall we book this?');
      expect(m.planningEntryId, 'e1');
      expect(m.planCard?['category_name'], 'Trips');
      final cached = Message.fromJson(m.toJson());
      expect(cached.planningEntryId, 'e1');
      expect(cached.planCard?['category_icon'], 'plane');
    });

    // 20270110101200: the caption edits like a photo's; with none there
    // is nothing to edit (edit_message refuses NULL text).
    test('a caption edits; a plan with no caption does not', () {
      Message plan(String content) => Message.fromRow({
        'id': 'm1',
        'relationship_id': 'r1',
        'sender_id': 'me',
        'client_message_id': 'c1',
        'content': content,
        'created_at': '2026-12-11T10:00:00Z',
        'source': 'native',
        'media_type': 'plan',
        'planning_entry_id': 'e1',
        'plan_card': {'title': 'Trip to Accra'},
      }, currentUserId: 'me');
      final now = DateTime.parse('2026-12-11T10:01:00Z');
      expect(
        plan('Shall we book this?').canEdit(currentUserId: 'me', now: now),
        isTrue,
      );
      expect(plan('').canEdit(currentUserId: 'me', now: now), isFalse);
    });
  });

  group('shared contacts (Contacts phase 1)', () {
    Map<String, dynamic> row({Object? card}) => {
      'id': 'm2',
      'relationship_id': 'r1',
      'sender_id': 'me',
      'client_message_id': 'c2',
      'content': 'Kofi Mensah',
      'created_at': '2026-12-11T10:00:00Z',
      'source': 'native',
      'media_type': 'contact',
      'contact_card': card,
    };

    test('a contact row reads its card, and keeps it when cached', () {
      final m = Message.fromRow(
        row(
          card: {
            'name': 'Kofi Mensah',
            'role': 'Caterer',
            'phones': ['+233 24 123 4567'],
            'emails': ['kofi@example.com'],
          },
        ),
        currentUserId: 'me',
      );

      expect(m.isContactShare, isTrue);
      expect(m.contactCard?.name, 'Kofi Mensah');
      expect(m.contactCard?.role, 'Caterer');
      expect(m.contactCard?.emails, ['kofi@example.com']);
      final cached = Message.fromJson(m.toJson());
      expect(cached.contactCard, m.contactCard);
      expect(cached.isContactShare, isTrue);
    });

    test('a row without a card reads as none', () {
      final m = Message.fromRow(row(), currentUserId: 'me');
      expect(m.isContactShare, isTrue);
      expect(m.contactCard, isNull);
      expect(Message.fromJson(m.toJson()).contactCard, isNull);
    });

    test('a contact is never edited in place', () {
      final m = Message.fromRow(
        row(card: {'name': 'Kofi', 'phones': ['123']}),
        currentUserId: 'me',
      );
      expect(
        m.canEdit(
          currentUserId: 'me',
          now: DateTime.parse('2026-12-11T10:01:00Z'),
        ),
        isFalse,
      );
      expect(
        m.canDelete(
          currentUserId: 'me',
          now: DateTime.parse('2026-12-11T10:01:00Z'),
        ),
        isTrue,
      );
    });
  });
}
