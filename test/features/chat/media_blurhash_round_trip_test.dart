// Owner 2026-12-12: the picture preview code is read from the server row
// and survives the phone's own chat store, so a reopened chat (drawn from
// that store first) still has it.
import 'package:attune/features/chat/data/cache/pending_send.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:flutter_test/flutter_test.dart';

const _hash = 'LEHV6nWB2yk8pyo0adR*.7kCMdnj';

void main() {
  test('a message row carries its preview code into the local store', () {
    final message = Message.fromRow(
      {
        'id': 'm1',
        'relationship_id': 'r1',
        'sender_id': 'other',
        'client_message_id': 'c1',
        'content': '',
        'created_at': '2026-12-12T10:00:00Z',
        'media_type': 'image',
        'media_url': 'chat-media/r1/p.jpg',
        'media_blurhash': _hash,
      },
      currentUserId: 'me',
    );

    expect(message.mediaBlurhash, _hash);
    expect(Message.fromJson(message.toJson()).mediaBlurhash, _hash);
  });

  test('a queued send keeps its code across a restart', () {
    final pending = PendingSend(
      clientMessageId: 'c1',
      relationshipId: 'r1',
      senderId: 'me',
      text: '',
      mediaType: 'image',
      mediaBlurhash: _hash,
      createdAt: DateTime(2026, 12, 12),
    );

    expect(PendingSend.fromJson(pending.toJson()).mediaBlurhash, _hash);
  });
}
