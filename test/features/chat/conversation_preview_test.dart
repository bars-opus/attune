import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/utils/conversation_preview.dart';
import 'package:attune/features/chat/utils/chat_text.dart';
import 'package:flutter_test/flutter_test.dart';

Conversation _withLast(Message? message) => Conversation(
  id: 'c1',
  relationshipId: 'rel-1',
  partnerId: 'user-b',
  name: 'Ama',
  availability: ConversationAvailability.active,
  unreadCount: 0,
  updatedAt: DateTime.utc(2026, 1, 1),
  relationshipStatus: 'active',
  lastMessage: message,
);

Message _message({
  String content = '',
  String? mediaType,
  DateTime? deletedAt,
  Map<String, dynamic>? planCard,
}) => Message(
  id: 'm1',
  clientMessageId: 'cm1',
  relationshipId: 'rel-1',
  senderId: 'user-a',
  content: content,
  createdAt: DateTime.utc(2026, 1, 1),
  status: MessageStatus.sent,
  isMine: true,
  mediaType: mediaType,
  deletedAt: deletedAt,
  planCard: planCard,
);

void main() {
  test('a voice note reads as a voice message, not a blank row', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'audio'))),
      'Voice message',
    );
  });

  test('photo and video keep their existing labels', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'image'))),
      'Photo',
    );
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'video'))),
      'Video',
    );
  });

  test('a caption is appended after the label', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'image', content: 'at the beach')),
      ),
      'Photo: at the beach',
    );
  });

  test('plain text passes through', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(content: 'hello'))),
      'hello',
    );
  });

  test('deleted and empty states', () {
    expect(conversationPreviewText(
        chatEnglish(),
        _withLast(null)), 'No messages yet');
    // The fixture is isMine: true, so the preview says who deleted it.
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(deletedAt: DateTime.utc(2026, 1, 2))),
      ),
      'You deleted this message',
    );
    // The partner's deletion stays impersonal — the copy branches on
    // isMine, and only the mine case was covered before.
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(
          _message(deletedAt: DateTime.utc(2026, 1, 2)).copyWith(isMine: false),
        ),
      ),
      'This message was deleted',
    );
  });

  test('a game card previews as a game, with its name', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'game', content: 'Snakes and Ladders')),
      ),
      'Game: Snakes and Ladders',
    );
  });

  test('a trail previews the same way, never as bare text', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(
          _message(mediaType: 'game_trail', content: 'Snakes and Ladders'),
        ),
      ),
      'Game: Snakes and Ladders',
    );
  });

  test('a place previews as a location, never its name', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'place', content: 'Checked in at Osu')),
      ),
      'Location',
    );
  });

  test('a live share previews as live location, never where', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(
          _message(mediaType: 'live_location', content: 'Osu 5.6037,-0.1870'),
        ),
      ),
      'Live location',
    );
  });

  test('a location request reads from each side, never its text', () {
    final mine = _message(
      mediaType: 'location_request',
      content: 'Where are you? Osu',
    );
    expect(conversationPreviewText(
        chatEnglish(),
        _withLast(mine)), 'You asked where they are');
    final theirs = mine.copyWith(isMine: false, senderId: 'user-b');
    expect(conversationPreviewText(
        chatEnglish(),
        _withLast(theirs)), 'Asked where you are');
  });

  // Owner 2026-12-12: "Files" is now "Documents".
  test('a shared document reads as its name (owner 2026-12-11)', () {
    final file = _message(mediaType: 'file').copyWith(fileName: 'Lease.pdf');
    expect(conversationPreviewText(
        chatEnglish(),
        _withLast(file)), 'Document: Lease.pdf');
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'file'))),
      'Document',
    );
  });

  // 20270110101200: the title is the card's, the text the caption.
  test('a shared plan reads as its title with no caption', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(
          _message(mediaType: 'plan', planCard: {'title': 'Trip to Accra'}),
        ),
      ),
      'Plan: Trip to Accra',
    );
  });

  test('a shared plan with a caption reads as the caption, like a photo', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(
          _message(
            mediaType: 'plan',
            content: 'Shall we book this?',
            planCard: {'title': 'Trip to Accra'},
          ),
        ),
      ),
      'Plan: Shall we book this?',
    );
  });

  test('a shared contact reads as its name, never a number', () {
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'contact', content: 'Kofi Mensah')),
      ),
      'Contact: Kofi Mensah',
    );
    expect(
      conversationPreviewText(
        chatEnglish(),
        _withLast(_message(mediaType: 'contact'))),
      'Contact',
    );
  });
}
