import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Message deleted/edited state', () {
    test('fromRow parses deleted_at and edited_at when present', () {
      final row = {
        'id': 'm1',
        'client_message_id': 'c1',
        'relationship_id': 'r1',
        'sender_id': 'u1',
        'content': null,
        'created_at': '2026-08-13T10:00:00Z',
        'deleted_at': '2026-08-13T10:02:00Z',
        'edited_at': null,
      };
      final message = Message.fromRow(row, currentUserId: 'u1');
      expect(
        message.deletedAt,
        DateTime.parse('2026-08-13T10:02:00Z').toLocal(),
      );
      expect(message.editedAt, isNull);
      expect(message.isDeleted, isTrue);
    });

    test('fromRow parses edited_at when present, isDeleted false', () {
      final row = {
        'id': 'm2',
        'client_message_id': 'c2',
        'relationship_id': 'r1',
        'sender_id': 'u1',
        'content': 'updated text',
        'created_at': '2026-08-13T10:00:00Z',
        'deleted_at': null,
        'edited_at': '2026-08-13T10:01:00Z',
      };
      final message = Message.fromRow(row, currentUserId: 'u1');
      expect(
        message.editedAt,
        DateTime.parse('2026-08-13T10:01:00Z').toLocal(),
      );
      expect(message.isDeleted, isFalse);
    });

    test('fromRow defaults both to null when absent from the row', () {
      final row = {
        'id': 'm3',
        'client_message_id': 'c3',
        'relationship_id': 'r1',
        'sender_id': 'u1',
        'content': 'hi',
        'created_at': '2026-08-13T10:00:00Z',
      };
      final message = Message.fromRow(row, currentUserId: 'u1');
      expect(message.deletedAt, isNull);
      expect(message.editedAt, isNull);
      expect(message.isDeleted, isFalse);
    });

    // --- Regression-safety net: canEdit/canDelete must match the OLD
    // combined canEditOrDelete's result exactly for every existing case,
    // for an ordinary (non-Assist) message. ---

    test('canEdit and canDelete are both true for own message within 5 minutes', () {
      final message = Message.optimistic(
        id: 'm4',
        clientMessageId: 'c4',
        relationshipId: 'r1',
        senderId: 'u1',
        content: 'hi',
        createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
      );
      final now = DateTime.now();
      expect(message.canEdit(currentUserId: 'u1', now: now), isTrue);
      expect(message.canDelete(currentUserId: 'u1', now: now), isTrue);
    });

    test('canEdit and canDelete are both false past the 5-minute window', () {
      final message = Message.optimistic(
        id: 'm5',
        clientMessageId: 'c5',
        relationshipId: 'r1',
        senderId: 'u1',
        content: 'hi',
        createdAt: DateTime.now().subtract(const Duration(minutes: 6)),
      );
      final now = DateTime.now();
      expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
      expect(message.canDelete(currentUserId: 'u1', now: now), isFalse);
    });

    test('canEdit and canDelete are both false for a message from the other sender', () {
      final message = Message.optimistic(
        id: 'm6',
        clientMessageId: 'c6',
        relationshipId: 'r1',
        senderId: 'partner',
        content: 'hi',
        createdAt: DateTime.now(),
      );
      final now = DateTime.now();
      expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
      expect(message.canDelete(currentUserId: 'u1', now: now), isFalse);
    });

    test('canEdit and canDelete are both false for an already-deleted message', () {
      final row = {
        'id': 'm7',
        'client_message_id': 'c7',
        'relationship_id': 'r1',
        'sender_id': 'u1',
        'content': null,
        'created_at': DateTime.now().toIso8601String(),
        'deleted_at': DateTime.now().toIso8601String(),
      };
      final message = Message.fromRow(row, currentUserId: 'u1');
      final now = DateTime.now();
      expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
      expect(message.canDelete(currentUserId: 'u1', now: now), isFalse);
    });
  });

  group('Message.canEdit/canDelete — Attune Assist split (spec §5.3)', () {
    Message assistMessage({required DateTime createdAt, String senderId = 'u1'}) {
      final row = {
        'id': 'a1',
        'client_message_id': 'ca1',
        'relationship_id': 'r1',
        'sender_id': senderId,
        'content': 'Here are a few ideas...',
        'created_at': createdAt.toIso8601String(),
        'message_origin': 'attune_assist',
        'assistant_payload': {
          'schema_version': 1,
          'suggested_planning_item': null,
          'sources': <dynamic>[],
        },
      };
      return Message.fromRow(row, currentUserId: senderId);
    }

    test(
      'an Assist message within the 5-minute window: canDelete true, canEdit false',
      () {
        final message = assistMessage(
          createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
        );
        final now = DateTime.now();
        expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
        expect(message.canDelete(currentUserId: 'u1', now: now), isTrue);
      },
    );

    test(
      'an Assist message outside the 5-minute window: both canEdit and canDelete false',
      () {
        final message = assistMessage(
          createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        );
        final now = DateTime.now();
        expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
        expect(message.canDelete(currentUserId: 'u1', now: now), isFalse);
      },
    );

    test('isAttuneAssistOutput is true for an Assist message', () {
      final message = assistMessage(createdAt: DateTime.now());
      expect(message.isAttuneAssistOutput, isTrue);
    });
  });

  group('Message.canEdit/canDelete — system notices (chat review #19)', () {
    Message notice({required DateTime createdAt}) {
      return Message.fromRow({
        'id': 'n1',
        'client_message_id': 'cn1',
        'relationship_id': 'r1',
        'sender_id': 'u1',
        'content': 'Ama took a screenshot',
        'created_at': createdAt.toIso8601String(),
        'is_system_notice': true,
      }, currentUserId: 'u1');
    }

    test(
      'a notice attributed to me, inside the 5-minute window: neither editable nor deletable',
      () {
        final message = notice(
          createdAt: DateTime.now().subtract(const Duration(minutes: 1)),
        );
        final now = DateTime.now();
        expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
        expect(message.canDelete(currentUserId: 'u1', now: now), isFalse);
      },
    );
  });

  // Games review M-1 (2026-12-06): a game card is the game's live record
  // and its trail is a move. The long-press menu offered Edit (rewrote the
  // card) and Delete (always failed) on your own card for five minutes.
  group('Message.canEdit/canDelete — game cards and trails', () {
    Message game(String mediaType) {
      return Message.fromRow({
        'id': 'g-$mediaType',
        'client_message_id': 'cg-$mediaType',
        'relationship_id': 'r1',
        'sender_id': 'u1',
        'content': 'Truth or Dare',
        'media_type': mediaType,
        if (mediaType == 'game') 'game_session_id': 's1',
        'created_at':
            DateTime.now()
                .subtract(const Duration(minutes: 1))
                .toIso8601String(),
      }, currentUserId: 'u1');
    }

    for (final mediaType in ['game', 'game_trail']) {
      test('my own $mediaType inside the 5-minute window: neither editable '
          'nor deletable', () {
        final message = game(mediaType);
        final now = DateTime.now();
        expect(message.canEdit(currentUserId: 'u1', now: now), isFalse);
        expect(message.canDelete(currentUserId: 'u1', now: now), isFalse);
      });
    }
  });
}
