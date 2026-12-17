// Send location, phase 3: a location request inside the chat. The message
// is never edited; its bubble draws the card (never its stored words) with
// no seen or delivery tick for the one asking; and the one asked opens the
// location picker from the card, with live location and without a
// request row of their own.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/location/models/parsed_address.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:attune/features/chat/presentation/screens/message_info_screen.dart';
import 'package:attune/features/chat/presentation/widgets/message_bubble.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/features/location/data/place_update_reader.dart';
import 'package:attune/features/location/data/send_location_services.dart';
import 'package:attune/features/location/domain/location_access.dart';
import 'package:attune/features/location/domain/send_location.dart';
import 'package:attune/features/location/presentation/map/send_location_map.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/location_safety_providers.dart';
import 'package:attune/features/location/presentation/providers/send_location_providers.dart';
import 'package:attune/features/location/presentation/widgets/location_request_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart';
import 'location_request_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Message _request({
  required bool mine,
  MessageStatus status = MessageStatus.sent,
  String id = 'req-1',
}) => Message(
  id: id,
  clientMessageId: 'c-$id',
  relationshipId: 'rel-1',
  senderId: mine ? 'user-a' : 'partner',
  content: 'Location request',
  createdAt: DateTime.now().subtract(const Duration(minutes: 1)),
  status: status,
  isMine: mine,
  mediaType: 'location_request',
);

class _Services implements SendLocationServices {
  @override
  Future<LocationAccess> access() async => LocationAccess.granted;
  @override
  Future<LocationAccess> requestAccess() async => LocationAccess.granted;
  @override
  Future<LocationFix?> currentFix() async =>
      const LocationFix(lat: 5.6037, lng: -0.1870, accuracyM: 12);
  @override
  Future<List<NearbyPlace>> nearby(MapPoint at) async => const [];
  @override
  Future<List<ParsedAddress>> search(String query, {MapPoint? near}) async =>
      const [];
  @override
  Future<ParsedAddress?> resolve(ParsedAddress suggestion) async => null;
  @override
  Future<ParsedAddress?> describe(MapPoint at) async => null;
  @override
  Future<void> openSettings() async {}
  @override
  Future<String?> pickPhoto() async => null;
}

class _NoPlaceDetails implements PlaceUpdateReader {
  @override
  Future<PlaceUpdateDetails?> forMessage(String messageId) async => null;
}

Widget _fakeMap({
  required bool dark,
  required bool showMyPosition,
  required ValueChanged<SendLocationMapController> onReady,
  required ValueChanged<MapPoint> onCentreSettled,
  required VoidCallback onUserMove,
  required double ornamentBottom,
}) => const ColoredBox(key: ValueKey('fake-map'), color: Colors.green);

void main() {
  test('a request is never edited, and is known by its type', () {
    final now = DateTime.now();
    final message = _request(mine: true).copyWith(createdAt: now);
    expect(message.isLocationRequest, isTrue);
    expect(message.canEdit(currentUserId: 'user-a', now: now), isFalse);
  });

  group('the bubble', () {
    Future<void> pumpBubble(WidgetTester tester, Widget bubble) async {
      await tester.pumpWidget(
        ProviderScope(
          child: withScreenUtil(MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: bubble))),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the one asking: the card, and no seen tick even if the '
        'server ever said read', (tester) async {
      await pumpBubble(
        tester,
        MessageBubble(
          message: _request(mine: true, status: MessageStatus.read),
          conversation: activeConversation(
            'rel-1',
          ).copyWith(partnerName: 'Ama'),
        ),
      );
      expect(find.byType(LocationRequestMessageBubble), findsOneWidget);
      expect(find.text('You asked Ama where they are'), findsOneWidget);
      // The stored words are never drawn under the card.
      expect(find.text('Location request'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Message status')), findsNothing);
      expect(find.byIcon(Icons.done_all_rounded), findsNothing);
    });

    testWidgets('a place shows its name once, in the card, not again under '
        'it (send location fix pass, final review M-1)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            placeUpdateReaderProvider.overrideWithValue(_NoPlaceDetails()),
            placeMapTokenProvider.overrideWithValue('pk.test'),
          ],
          child: withScreenUtil(
            MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Scaffold(
                body: MessageBubble(
                  message: Message(
                    id: 'm-place',
                    clientMessageId: 'c-place',
                    relationshipId: 'rel-1',
                    senderId: 'partner',
                    content: 'Osu Castle',
                    createdAt: DateTime.now(),
                    status: MessageStatus.sent,
                    isMine: false,
                    mediaType: 'place',
                  ),
                  conversation: activeConversation('rel-1'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Osu Castle'), findsOneWidget);
    });

    testWidgets('an ordinary message still shows its tick (control)', (
      tester,
    ) async {
      await pumpBubble(
        tester,
        MessageBubble(
          message: Message(
            id: 'm-text',
            clientMessageId: 'c-text',
            relationshipId: 'rel-1',
            senderId: 'user-a',
            content: 'hello',
            createdAt: DateTime.now(),
            status: MessageStatus.read,
            isMine: true,
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('Message status: Read')),
        findsOneWidget,
      );
    });

    testWidgets('the one asked: Share my location calls back', (tester) async {
      var opened = 0;
      await pumpBubble(
        tester,
        MessageBubble(
          message: _request(mine: false),
          conversation: activeConversation(
            'rel-1',
          ).copyWith(partnerName: 'Kofi'),
          onShareLocation: () => opened++,
        ),
      );
      expect(
        find.text('Kofi would like to know where you are'),
        findsOneWidget,
      );
      await tester.tap(find.text('Share my location'));
      await tester.pumpAndSettle();
      expect(opened, 1);
    });
  });

  testWidgets('Message info shows no Delivered or Read for a request', (
    tester,
  ) async {
    final message = Message(
      id: 'req-9',
      clientMessageId: 'c-req-9',
      relationshipId: 'rel-1',
      senderId: 'me',
      content: 'Location request',
      createdAt: DateTime(2026, 12, 11, 9),
      status: MessageStatus.read,
      isMine: true,
      mediaType: 'location_request',
      deliveredAt: DateTime(2026, 12, 11, 9, 1),
      readAt: DateTime(2026, 12, 11, 9, 2),
    );
    await tester.pumpWidget(
      withScreenUtil(MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: MessageInfoScreen(message: message))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Delivered'), findsNothing);
    expect(find.text('Read'), findsNothing);
  });

  testWidgets('in the chat, Share my location opens the picker with live '
      'location and no request row', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = FakeChatRepository(currentUserId: 'user-a');
    repo.serverMessages['req-1'] = _request(mine: false);
    final gateway = FakeRequestGateway();
    final store = FakeLocationSafetyNoteStore();
    final container = buildChatContainer(
      repository: repo,
      userId: 'user-a',
      extraOverrides: [
        liveLocationGatewayProvider.overrideWithValue(gateway),
        locationSafetyNoteStoreProvider.overrideWithValue(store),
        locationNoteUserKeyProvider.overrideWithValue('user-a'),
        sendLocationServicesProvider.overrideWithValue(_Services()),
        sendLocationMapBuilderProvider.overrideWithValue(_fakeMap),
      ],
    );
    final convo = activeConversation('rel-1');
    repo.conversationOverride = convo;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withScreenUtil(
          MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: ChatScreen(conversation: convo)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 400));

    final share = find.text('Share my location');
    expect(share, findsOneWidget);
    await tester.tap(share);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Precise location'), findsOneWidget);
    expect(find.text('Share live location'), findsOneWidget);
    expect(find.text('Request location'), findsNothing);
    // Answering sends nothing by itself.
    expect(gateway.names.where((n) => n == 'send_location_request'), isEmpty);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    container.dispose();
  });
}
