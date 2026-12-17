import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:attune/features/chat/presentation/widgets/chat_media_group.dart';
import 'package:attune/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/media_counter.dart';
import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  group('ChatMediaRunLayout', () {
    test('groups separately sent consecutive images from the same sender', () {
      final messages = [
        _media('newest', type: 'image', minute: 20),
        _media('middle', type: 'image', minute: 8),
        _media('oldest', type: 'image', minute: 1),
      ];

      final layout = ChatMediaRunLayout.fromMessages(messages);

      expect(layout.runs[0], messages);
      expect(layout.hiddenIndices, {1, 2});
    });

    test('photos and videos share one album (owner 2026-12-11)', () {
      final messages = [
        _media('video-new', type: 'video', minute: 4),
        _media('video-old', type: 'video', minute: 3),
        _media('image-new', type: 'image', minute: 2),
        _media('image-old', type: 'image', minute: 1),
      ];

      final layout = ChatMediaRunLayout.fromMessages(messages);

      expect(layout.runs[0]!.map((message) => message.id), [
        'video-new',
        'video-old',
        'image-new',
        'image-old',
      ]);
      expect(layout.hiddenIndices, {1, 2, 3});
    });

    test('a pick sent with a caption stays one album (owner 2026-12-11)', () {
      final messages = [
        _media('captioned', type: 'image', minute: 4, content: 'For you'),
        _media('three', type: 'image', minute: 3),
        _media('two', type: 'image', minute: 3),
        _media('one', type: 'image', minute: 2),
      ];

      final layout = ChatMediaRunLayout.fromMessages(messages);

      expect(layout.runs[0]!.map((message) => message.id), [
        'captioned',
        'three',
        'two',
        'one',
      ]);
      expect(mediaRunCaption(layout.runs[0]!)?.id, 'captioned');
      expect(layout.hiddenIndices, {1, 2, 3});
    });

    test('a caption does not pull in photos sent long before it', () {
      final messages = [
        _media('captioned', type: 'image', minute: 40, content: 'Later'),
        _media('earlier', type: 'image', minute: 10),
        _media('earliest', type: 'image', minute: 9),
      ];

      final layout = ChatMediaRunLayout.fromMessages(messages);

      // The earlier pair keeps its own album; the captioned photo stands
      // alone.
      expect(layout.runs.keys, [1]);
      expect(layout.runs[1]!.map((message) => message.id), [
        'earlier',
        'earliest',
      ]);
      expect(mediaRunCaption(layout.runs[1]!), isNull);
    });

    test('two captioned photos are two messages, never one album', () {
      final messages = [
        _media('second', type: 'image', minute: 2, content: 'Two'),
        _media('first', type: 'image', minute: 2, content: 'One'),
      ];

      final layout = ChatMediaRunLayout.fromMessages(messages);

      expect(layout.runs, isEmpty);
    });

    test(
      'sender changes, captions, replies, and day boundaries split runs',
      () {
        final messages = [
          _media('mine', type: 'image', minute: 5),
          _media('theirs', type: 'image', minute: 4, isMine: false),
          _media('caption', type: 'image', minute: 3, content: 'Look at this'),
          _media('reply', type: 'image', minute: 2, replyToMessageId: 'parent'),
          _media('yesterday', type: 'image', minute: 1, day: 23),
        ];

        final layout = ChatMediaRunLayout.fromMessages(messages);

        expect(layout.runs, isEmpty);
        expect(layout.hiddenIndices, isEmpty);
      },
    );
  });

  group('album caption (owner 2026-12-11)', () {
    Future<void> pumpAlbum(WidgetTester tester, List<Message> run) async {
      final repo = FakeChatRepository(currentUserId: 'me');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [chatRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MessageBubble(
                message: run.first,
                mediaGroup: run,
                onTimestampRevealChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    bool isCaptionKey(Widget widget) =>
        widget.key is ValueKey<String> &&
        (widget.key! as ValueKey<String>).value.startsWith('album-caption-');

    testWidgets('a captioned album shows the caption under it', (
      tester,
    ) async {
      await pumpAlbum(tester, [
        _media('p3', type: 'image', minute: 4, content: 'For your Sunday'),
        _media('p2', type: 'image', minute: 3),
        _media('p1', type: 'image', minute: 3),
      ]);

      expect(find.text('For your Sunday'), findsOneWidget);
      expect(find.byKey(const ValueKey('album-caption-client-p3')), findsOne);
    });

    testWidgets('an album without a caption draws no caption bubble', (
      tester,
    ) async {
      await pumpAlbum(tester, [
        _media('p2', type: 'image', minute: 2),
        _media('p1', type: 'image', minute: 1),
      ]);

      expect(find.byWidgetPredicate(isCaptionKey), findsNothing);
    });
  });

  testWidgets(
    'horizontal media swipe changes the front item inside a swipeable bubble',
    (tester) async {
      final messages = [
        _media('newest', type: 'image', minute: 2),
        _media('oldest', type: 'image', minute: 1),
      ];
      Message? opened;
      // The photos must resolve: a tile whose URL cannot be signed is a
      // tap-to-retry target (chat review #22), which would take this tap.
      final repo = FakeChatRepository(currentUserId: 'me')
        ..signMediaUrls = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [chatRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: MessageBubble(
                message: messages.first,
                mediaGroup: messages,
                onReply: () {},
                onTimestampRevealChanged: (_) {},
                onImageTap: (message) => opened = message,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(mediaCounter('1 / 2'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-230, 0));
      // Bounded pumps, not pumpAndSettle: the resolved photos' loading
      // shimmer repeats until the (test-binding) network load fails, so it
      // never settles.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(mediaCounter('2 / 2'), findsOneWidget);

      await tester.tap(find.byType(PageView));
      await tester.pump();

      expect(opened?.id, 'oldest');
    },
  );
}

Message _media(
  String id, {
  required String type,
  required int minute,
  int day = 24,
  bool isMine = true,
  String content = '',
  String? replyToMessageId,
}) {
  return Message(
    id: id,
    clientMessageId: 'client-$id',
    relationshipId: 'relationship',
    senderId: isMine ? 'me' : 'partner',
    content: content,
    createdAt: DateTime(2026, 8, day, 12, minute),
    status: MessageStatus.sent,
    isMine: isMine,
    mediaKey: '$id.${type == 'image' ? 'jpg' : 'mp4'}',
    mediaType: type,
    localMediaPath: '/tmp/attune-test-missing-$id',
    replyToMessageId: replyToMessageId,
  );
}
