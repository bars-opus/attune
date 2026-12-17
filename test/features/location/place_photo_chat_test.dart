// A place sent with a photo (owner 2026-12-12): one bubble, the photo a
// small square beside the place's name; tapping it opens the photo viewer
// (the chat's onImageTap), never Maps.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:attune/features/chat/presentation/widgets/message_bubble.dart';
import 'package:attune/features/location/data/place_update_reader.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _Reader implements PlaceUpdateReader {
  @override
  Future<PlaceUpdateDetails?> forMessage(String messageId) async =>
      const PlaceUpdateDetails(
        label: 'Osu Castle',
        note: 'We met here',
        latitude: 5.5476,
        longitude: -0.1925,
      );
}

Message _place({String? photo}) => Message(
  id: 'place-1',
  clientMessageId: 'client-place-1',
  relationshipId: 'relationship',
  senderId: 'partner',
  content: 'Osu Castle',
  createdAt: DateTime(2026, 12, 12, 13),
  status: MessageStatus.sent,
  isMine: false,
  mediaType: 'place',
  mediaKey: photo,
);

Future<List<Message>> _pump(WidgetTester tester, Message message) async {
  final tapped = <Message>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatRepositoryProvider.overrideWithValue(
          FakeChatRepository(currentUserId: 'me'),
        ),
        chatConnectivityProvider.overrideWith((ref) => Stream.value(true)),
        placeUpdateReaderProvider.overrideWithValue(_Reader()),
        placeMapTokenProvider.overrideWithValue(''),
      ],
      child: withScreenUtil(
        MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: Scaffold(
            body: MessageBubble(
              message: message,
              onReply: () {},
              onTimestampRevealChanged: (_) {},
              onImageTap: tapped.add,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return tapped;
}

void main() {
  test(
    'a place with media is a place photo; an image or a bare place is not',
    () {
      expect(_place(photo: 'chat-media/p.jpg').hasPlacePhoto, isTrue);
      expect(_place().hasPlacePhoto, isFalse);
      expect(_place(photo: 'chat-media/p.jpg').hasImage, isFalse);
    },
  );

  testWidgets('the photo sits beside the place and opens the viewer', (
    tester,
  ) async {
    final tapped = await _pump(tester, _place(photo: 'chat-media/p.jpg'));
    expect(find.text('Osu Castle'), findsOneWidget);
    final photo = find.byKey(const ValueKey('place-photo-button'));
    expect(photo, findsOneWidget);
    await tester.tap(photo);
    expect(tapped.single.id, 'place-1');
  });

  testWidgets('a place without a photo has no photo', (tester) async {
    await _pump(tester, _place());
    expect(find.byKey(const ValueKey('place-photo-button')), findsNothing);
  });
}
