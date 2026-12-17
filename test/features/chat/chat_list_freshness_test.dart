import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'package:attune/i10n/generated/app_localizations_en.dart';

import 'package:attune/core/notifications/chat_push_signal.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart';
import 'package:attune/features/appreciation/presentation/appreciation_sheet.dart';
import 'package:attune/features/chat/config/chat_config.dart';
import 'package:attune/features/chat/data/cache/chat_cache_service.dart';
import 'package:attune/features/chat/data/repositories/chat_repository.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/utils/conversation_preview.dart';
import 'package:attune/features/chat/presentation/state/chat_outbox_drainer.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _SentNote extends AppreciationService {
  @override
  Future<String> send({
    required String relationshipId,
    required String clientMessageId,
    required String text,
  }) async => 'note-1';
}

/// The conversations list and the chat it opens must agree, at once, on the
/// newest message (owner 2026-12-15): a note sent from inside the chat was
/// missing from the list until a restart, a partner's message sometimes had
/// no preview or unread count, and a message the list already showed
/// appeared in the chat a moment after it opened.
void main() {
  // The app-scope triggers listen to the app lifecycle.
  TestWidgetsFlutterBinding.ensureInitialized();

  const userId = 'user-a';
  const relId = 'rel-1';

  Conversation convo(Message? last, {int unread = 0}) => Conversation(
    id: relId,
    relationshipId: relId,
    partnerId: 'partner',
    name: 'Partner',
    updatedAt: last?.createdAt ?? DateTime.now(),
    relationshipStatus: 'active',
    availability: ConversationAvailability.active,
    lastMessage: last,
    unreadCount: unread,
  );

  final t0 = DateTime.utc(2026, 12, 15, 9);

  Message gameCard(FakeChatRepository repo) => repo.seedIncoming(
    id: 'card-1',
    relationshipId: relId,
    senderId: 'partner',
    content: 'Snakes and Ladders',
    mediaType: 'game',
    gameSessionId: 'session-1',
    createdAt: t0,
  );

  /// A row a server function wrote (send_appreciation, a game move): no
  /// client send path ran for it.
  Message serverWrites(
    FakeChatRepository repo,
    String id,
    String content, {
    String senderId = userId,
    String? mediaType,
    Duration after = const Duration(minutes: 1),
  }) => repo.seedIncoming(
    id: id,
    relationshipId: relId,
    senderId: senderId,
    content: content,
    mediaType: mediaType,
    createdAt: t0.add(after),
  );

  ProviderContainer build(
    FakeChatRepository repo, {
    ChatCacheService? cache,
    ChatConfig? config,
    Stream<bool>? connectivity,
    List<Override> extra = const [],
  }) {
    ConversationsNotifier.debugServedCache = true;
    final container = buildChatContainer(
      repository: repo,
      userId: userId,
      cache: cache,
      connectivity: connectivity,
      extraOverrides: [
        if (config != null) chatConfigProvider.overrideWithValue(config),
        ...extra,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Message? listLast(ProviderContainer container) =>
      container.read(conversationsProvider).valueOrNull?.single.lastMessage;

  Future<void> settle([int ms = 450]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  group('the list follows the chat', () {
    test('a note a server function wrote shows in the list with no inbox '
        'frame', () async {
      // The owner's report: "I noticed…" sent from the chat's heart action
      // showed in the chat, and the list still read "Game: Snakes and
      // Ladders" until the app was restarted. send_appreciation writes the
      // row on the server; the list's only cue was its own realtime
      // channel.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);

      await container.read(conversationsProvider.future);
      expect(
        conversationPreviewText(
        AppLocalizationsEn(),
          container.read(conversationsProvider).value!.single,
        ),
        'Game: Snakes and Ladders',
      );
      final open = container.listen(
        chatControllerProvider(convo(card)),
        (_, __) {},
      );
      addTearDown(open.close);
      await settle(60);

      final note = serverWrites(
        repo,
        'note-1',
        'I noticed you made the morning easy. Thank you.',
        mediaType: 'appreciation',
      );
      repo.conversations = [convo(note)];
      // The chat's own channel delivers it; the inbox channel says nothing.
      repo.emitRealtime(
        const ChatRealtimeEvent(
          ChatRealtimeKind.messageInsert,
          messageId: 'note-1',
        ),
      );
      await settle(350);

      expect(
        open.read().messages.map((m) => m.id),
        contains('note-1'),
        reason: 'the chat shows the note',
      );
      expect(
        listLast(container)?.id,
        'note-1',
        reason: 'the list must show what the chat shows, at once',
      );
      await settle(1200);
      expect(
        conversationPreviewText(
        AppLocalizationsEn(),
          container.read(conversationsProvider).value!.single,
        ),
        'I noticed you made the morning easy. Thank you.',
      );
    });

    test('my own sent message shows in the list with no inbox frame', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);
      await container.read(conversationsProvider.future);
      final open = container.listen(
        chatControllerProvider(convo(card)),
        (_, __) {},
      );
      addTearDown(open.close);
      await settle(60);
      final fetchesBefore = repo.getConversationsCalls;

      await container
          .read(chatControllerProvider(convo(card)).notifier)
          .sendMessage('on my way');
      await settle(100);

      expect(listLast(container)?.content, 'on my way');
      await settle(1200);
      expect(
        repo.getConversationsCalls,
        greaterThan(fetchesBefore),
        reason: 'the unread count and order come from the server after it',
      );
    });

    test(
      'an older row landing in the chat never replaces the list preview',
      () async {
        final repo = FakeChatRepository(currentUserId: userId);
        gameCard(repo);
        final newest = serverWrites(repo, 'm-9', 'newest', senderId: 'partner');
        repo.conversations = [convo(newest)];
        // The chat will hold only the older card (its page lacks the row).
        repo.hiddenFromPages.add('m-9');
        final container = build(repo);
        await container.read(conversationsProvider.future);
        final open = container.listen(
          chatControllerProvider(convo(null)),
          (_, __) {},
        );
        addTearDown(open.close);
        await settle(120);

        expect(open.read().messages.map((m) => m.id), ['card-1']);
        expect(listLast(container)?.id, 'm-9');
      },
    );
  });

  testWidgets('sending an "I noticed…" note asks the list to refetch', (
    t,
  ) async {
    // The sheet is also opened from the timeline, with no chat running to
    // tell the list; and the reply from send_appreciation is proof the row
    // exists, whatever the sockets heard.
    final repo = FakeChatRepository(currentUserId: userId);
    repo.conversations = [convo(null)];
    final container = build(
      repo,
      extra: [appreciationServiceProvider.overrideWithValue(_SentNote())],
    );
    container.read(conversationsProvider);
    await t.pump();
    await t.pump();
    expect(container.read(conversationsProvider).hasValue, isTrue);
    final fetchesBefore = repo.getConversationsCalls;

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
                home: Scaffold(
                  body: AppreciationSheet(
                    relationshipId: relId,
                    offerThankful: false,
                  ),
                ),
              ),
        ),
      ),
    );
    await t.enterText(find.byType(TextField), 'made the morning easy');
    await t.pump();
    await t.tap(find.text('Send'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump();

    expect(repo.getConversationsCalls, fetchesBefore + 1);
  });

  group('a list refresh is never lost', () {
    test('a refresh that never answers does not hold the next one', () async {
      // A request the network black-holes never completes. It used to stay
      // "the refresh running now" for the rest of the session, and every
      // later refresh queued behind it: the list was stale until restart.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(
        repo,
        config: const ChatConfig(networkTimeout: Duration(milliseconds: 150)),
      );
      await container.read(conversationsProvider.future);

      repo.getConversationsGates.add(Completer<void>()); // never completes
      repo.inboxEvents.add(null);
      await settle(400);

      final note = serverWrites(repo, 'm-2', 'are you there?');
      repo.conversations = [convo(note, unread: 1)];
      repo.inboxEvents.add(null);
      await settle(900);

      expect(listLast(container)?.id, 'm-2');
      expect(
        container.read(conversationsProvider).value!.single.unreadCount,
        1,
      );
    });

    test('a refresh that fails is tried again without another frame', () async {
      // The partner's phone, just unlocked: the frame arrives, the fetch
      // fails on a network that is still waking, and nothing asked again.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);
      await container.read(conversationsProvider.future);
      // The chat the list woke has finished reading.
      await settle(120);

      final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      repo.conversations = [convo(message, unread: 1)];
      repo.getConversationsError = Exception('network is unreachable');
      repo.inboxEvents.add(null);
      await settle(450);
      expect(listLast(container)?.id, 'card-1');

      repo.getConversationsError = null;
      await settle(1500);

      expect(listLast(container)?.id, 'm-2');
      expect(
        container.read(conversationsProvider).value!.single.unreadCount,
        1,
        reason: 'the unread count comes with the same fetch',
      );
    });

    test(
      'an answer that arrives late still lands when nothing newer has',
      () async {
        // A slow link is not a dead one: the bound frees the queue, it does
        // not throw the answer away.
        final repo = FakeChatRepository(currentUserId: userId);
        final card = gameCard(repo);
        repo.conversations = [convo(card)];
        final container = build(
          repo,
          config: const ChatConfig(networkTimeout: Duration(milliseconds: 100)),
        );
        await container.read(conversationsProvider.future);

        final slow = Completer<void>();
        repo.getConversationsGates.add(slow);
        // Every retry behind it fails, so only the slow answer can land.
        repo.inboxEvents.add(null);
        await settle(450);
        repo.getConversationsError = Exception('offline');
        final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
        repo.conversations = [convo(message, unread: 1)];
        await settle(50);
        repo.getConversationsError = null;
        slow.complete();
        await settle(50);

        expect(listLast(container)?.id, 'm-2');
      },
    );

    test('connectivity returning refreshes the list', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final connectivity = StreamController<bool>.broadcast();
      addTearDown(connectivity.close);
      final container = build(repo, connectivity: connectivity.stream);
      await container.read(conversationsProvider.future);
      // The app-scope triggers (App.initState warms them).
      container.read(chatOutboxDrainerProvider);
      connectivity.add(false);
      await settle(30);

      final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      repo.conversations = [convo(message, unread: 1)];
      connectivity.add(true);
      await settle(500);

      expect(listLast(container)?.id, 'm-2');
    });

    test('coming back to the foreground refreshes the list', () async {
      // A socket that died in the background is noticed by its heartbeat
      // 25 to 45 seconds after the app returns. The chat already reads on
      // resume; the list waited for the socket.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);
      await container.read(conversationsProvider.future);
      container.read(chatOutboxDrainerProvider);
      await settle(30);

      final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      repo.conversations = [convo(message, unread: 1)];
      final binding = TestWidgetsFlutterBinding.instance;
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      await settle(500);

      expect(listLast(container)?.id, 'm-2');
      expect(
        container.read(conversationsProvider).value!.single.unreadCount,
        1,
      );
    });

    test('a chat push reaching the phone refreshes the list', () async {
      // The partner sits on the list; the socket missed the frame. The
      // push still arrived, and the row must show what it announced.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);
      await container.read(conversationsProvider.future);

      final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      repo.conversations = [convo(message, unread: 1)];
      container.read(chatPushReceivedProvider.notifier).state++;
      await settle(500);

      expect(listLast(container)?.id, 'm-2');
      expect(
        container.read(conversationsProvider).value!.single.unreadCount,
        1,
      );
    });
  });

  group('the chat opens with what the list showed', () {
    ChatCacheService emptyCache() =>
        ChatCacheService.forTesting(backend: memBackend());

    test('the newest bubble is in the first paint, before the network '
        'answers', () async {
      // The list fetched the row; the chat's cache was written before it
      // existed. The chat used to paint the cache and add the bubble when
      // its own page read came back.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      final cache = emptyCache();
      await cache.writeMessages(userId, relId, [card]);
      final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      repo.getMessagesGate = Completer<void>(); // the page read is slow
      final container = build(repo, cache: cache);

      final open = container.listen(
        chatControllerProvider(convo(message, unread: 1)),
        (_, __) {},
      );
      addTearDown(open.close);
      await settle(60);

      expect(
        open.read().messages.map((m) => m.id),
        ['m-2', 'card-1'],
        reason: 'the row the list showed is on screen with the cached rows',
      );
      expect(open.read().isLoading, isFalse);
      repo.getMessagesGate!.complete();
      await settle(60);
      expect(open.read().messages.map((m) => m.id), ['m-2', 'card-1']);
    });

    test('a card the list showed moved is painted where it now sits', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      final text = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      final cache = emptyCache();
      await cache.writeMessages(userId, relId, [text, card]);
      // The partner moved: same id, later sort_at.
      final moved = repo.seedIncoming(
        id: 'card-1',
        relationshipId: relId,
        senderId: 'partner',
        content: 'Snakes and Ladders',
        mediaType: 'game',
        gameSessionId: 'session-1',
        createdAt: t0,
        sortAt: t0.add(const Duration(minutes: 5)),
      );
      repo.getMessagesGate = Completer<void>();
      final container = build(repo, cache: cache);

      final open = container.listen(
        chatControllerProvider(convo(moved)),
        (_, __) {},
      );
      addTearDown(open.close);
      await settle(60);

      expect(open.read().messages.map((m) => m.id), ['card-1', 'm-2']);
      repo.getMessagesGate!.complete();
    });

    test('a row the server no longer has leaves with the first page', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      final cache = emptyCache();
      await cache.writeMessages(userId, relId, [card]);
      final gone = serverWrites(repo, 'm-2', 'oops', senderId: 'partner');
      repo.serverMessages.remove('m-2');
      final container = build(repo, cache: cache);

      final open = container.listen(
        chatControllerProvider(convo(gone)),
        (_, __) {},
      );
      addTearDown(open.close);
      await settle(120);

      expect(open.read().messages.map((m) => m.id), ['card-1']);
    });

    test('the list wakes the chat when it fetches a newer message', () async {
      // Nobody has the chat open. The list learns of the message; the
      // chat's history must be read then, not when the person taps.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      final cache = emptyCache();
      await cache.writeMessages(userId, relId, [card]);
      repo.conversations = [convo(card)];
      final container = build(repo, cache: cache);
      await container.read(conversationsProvider.future);
      await settle(120);

      final first = serverWrites(repo, 'm-2', 'one', senderId: 'partner');
      final second = serverWrites(
        repo,
        'm-3',
        'two',
        senderId: 'partner',
        after: const Duration(minutes: 2),
      );
      repo.conversations = [convo(second, unread: 2)];
      repo.inboxEvents.add(null);
      await settle(700);

      expect(first.id, 'm-2');
      // The person taps now, and the network is slow from here on.
      repo.getMessagesGate = Completer<void>();
      repo.getMessagesAfterGate = Completer<void>();
      final open = container.listen(
        chatControllerProvider(convo(second, unread: 2)),
        (_, __) {},
      );
      addTearDown(open.close);

      expect(
        open.read().messages.map((m) => m.id),
        ['m-3', 'm-2', 'card-1'],
        reason: 'every unread row is there on the first frame',
      );
      expect(
        (await cache.readMessages(userId, relId)).map((m) => m.id),
        ['m-3', 'm-2', 'card-1'],
        reason: 'and on disk, for an open after the chat was let go',
      );
    });

    test('a chat already let go is woken again for a newer message', () async {
      // More than the keep-alive after the last open: nothing runs for the
      // chat. The list's in-place refresh wakes it (outside a build).
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      final cache = emptyCache();
      repo.conversations = [convo(card)];
      final container = build(
        repo,
        cache: cache,
        config: const ChatConfig(
          controllerKeepAlive: Duration(milliseconds: 80),
        ),
      );
      await container.read(conversationsProvider.future);
      await settle(400);
      expect(
        container.exists(chatControllerProvider(convo(card))),
        isFalse,
        reason: 'the woken chat was let go on its keep-alive',
      );

      final message = serverWrites(repo, 'm-2', 'hello', senderId: 'partner');
      repo.conversations = [convo(message, unread: 1)];
      repo.inboxEvents.add(null);
      await settle(600);

      expect((await cache.readMessages(userId, relId)).map((m) => m.id), [
        'm-2',
        'card-1',
      ]);
    });

    test('a chat kept alive reads a row its own channel missed', () async {
      // The chat is in its keep-alive, its channel deaf. The list fetches a
      // newer message: the chat must read it now, gap and all.
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);
      await container.read(conversationsProvider.future);
      final open = container.listen(
        chatControllerProvider(convo(card)),
        (_, __) {},
      );
      addTearDown(open.close);
      await settle(120);

      serverWrites(repo, 'm-2', 'one', senderId: 'partner');
      final second = serverWrites(
        repo,
        'm-3',
        'two',
        senderId: 'partner',
        after: const Duration(minutes: 2),
      );
      repo.conversations = [convo(second, unread: 2)];
      repo.inboxEvents.add(null); // the list hears; the chat does not
      await settle(900);

      expect(open.read().messages.map((m) => m.id), ['m-3', 'm-2', 'card-1']);
    });

    test('a list refresh with nothing new costs the chat no request', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [convo(card)];
      final container = build(repo);
      await container.read(conversationsProvider.future);
      await settle(200);
      final pages = repo.getMessagesCalls;
      final forward = repo.getMessagesAfterCalls;
      final byId = repo.getMessagesByIdsCalls;

      for (var i = 0; i < 3; i++) {
        repo.inboxEvents.add(null);
        await settle(400);
      }

      expect(repo.getMessagesCalls, pages);
      expect(repo.getMessagesAfterCalls, forward);
      expect(repo.getMessagesByIdsCalls, byId);
    });

    test('an ended relationship is not woken', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final card = gameCard(repo);
      repo.conversations = [
        Conversation(
          id: relId,
          relationshipId: relId,
          partnerId: 'partner',
          name: 'Partner',
          updatedAt: t0,
          relationshipStatus: 'ended',
          availability: ConversationAvailability.readOnly,
          lastMessage: card,
        ),
      ];
      final container = build(repo);
      await container.read(conversationsProvider.future);
      await settle(200);

      expect(repo.getMessagesCalls, 0);
    });
  });
}
