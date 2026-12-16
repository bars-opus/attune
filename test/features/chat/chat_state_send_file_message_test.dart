import 'dart:io';

import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/features/chat/data/cache/pending_send.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'support/chat_test_harness.dart';

class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform(this.tempDir);
  final Directory tempDir;

  @override
  Future<String?> getTemporaryPath() async => tempDir.path;

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;
}

void main() {
  const userId = 'user-a';
  const relId = 'rel-1';

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('file_msg_test');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<(ChatController, ChatState Function())> boot(
    FakeChatRepository repo,
  ) async {
    final container = buildChatContainer(repository: repo, userId: userId);
    addTearDown(container.dispose);
    final Conversation convo = activeConversation(relId);
    repo.conversationOverride = convo;
    final controller = container.read(chatControllerProvider(convo).notifier);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return (controller, () => container.read(chatControllerProvider(convo)));
  }

  Future<String> writeFile(String name) async {
    final path = p.join(tempDir.path, name);
    await File(path).writeAsBytes(List.filled(2048, 7));
    return path;
  }

  group('sendFileMessage (owner 2026-12-11)', () {
    test('a missing file says so and queues nothing', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);

      await controller.sendFileMessage(
        localPath: p.join(tempDir.path, 'gone.pdf'),
        fileName: 'Lease.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 2048,
      );

      expect(state().messages, isEmpty);
      expect(state().error, 'That file is no longer available.');
      expect(repo.sendCallCount, 0);
    });

    test('the bubble shows the name and size at once', () async {
      final repo = FakeChatRepository(currentUserId: userId)
        ..sendDelay = const Duration(milliseconds: 200);
      final (controller, state) = await boot(repo);
      final path = await writeFile('doc_1.pdf');

      final future = controller.sendFileMessage(
        localPath: path,
        fileName: 'Lease agreement.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 2048,
      );

      final message = state().messages.single;
      expect(message.mediaType, 'file');
      expect(message.hasFile, isTrue);
      expect(message.fileName, 'Lease agreement.pdf');
      expect(message.fileSizeBytes, 2048);
      expect(message.status, MessageStatus.sending);

      await future;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });

    test('it uploads once and inserts a file row with its name', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);
      final path = await writeFile('doc_2.docx');

      await controller.sendFileMessage(
        localPath: path,
        fileName: 'Budget.docx',
        mimeType:
            'application/vnd.openxmlformats-officedocument.'
            'wordprocessingml.document',
        sizeBytes: 2048,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.mediaCallCount, 2, reason: 'one intent and one upload');
      expect(repo.sendCallCount, 1);
      expect(repo.lastSendArgs?.mediaType, 'file');
      expect(repo.lastSendArgs?.fileName, 'Budget.docx');
      final sent = state().messages.single;
      expect(sent.status, MessageStatus.sent);
      expect(sent.fileName, 'Budget.docx');
    });

    // Owner 2026-12-12: documents take a caption, as photos do.
    test('a caption shows under the document and is sent with it', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);
      final path = await writeFile('doc_3.pdf');

      final future = controller.sendFileMessage(
        localPath: path,
        fileName: 'Lease.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 2048,
        caption: 'Signed copy',
      );
      expect(state().messages.single.content, 'Signed copy');
      await future;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.sentContents.last, 'Signed copy');
      expect(state().messages.single.content, 'Signed copy');
    });
  });

  test('an outbox row keeps the file name and size across a restart', () {
    final row = PendingSend(
      clientMessageId: 'c1',
      relationshipId: relId,
      senderId: userId,
      text: '',
      localMediaPath: '/x/doc_1.pdf',
      mediaMimeType: 'application/pdf',
      mediaType: 'file',
      fileName: 'Lease.pdf',
      fileSizeBytes: 2048,
      createdAt: DateTime(2026, 12, 11),
    );

    final back = PendingSend.fromJson(row.toJson());

    expect(back.fileName, 'Lease.pdf');
    expect(back.fileSizeBytes, 2048);
    expect(back.copyWith(attempts: 2).fileName, 'Lease.pdf');
  });

  group('sendPlanMessage (owner 2026-12-11)', () {
    test('a plan goes as a card at once, then as a plan row', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);

      await controller.sendPlanMessage(
        planningEntryId: 'entry-1',
        title: 'Trip to Accra',
        categoryName: 'Trips',
        categoryIcon: 'plane',
        categoryColor: 'blue',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.mediaCallCount, 0, reason: 'nothing to upload');
      expect(repo.sendCallCount, 1);
      expect(repo.lastSendArgs?.mediaType, 'plan');
      expect(repo.lastSendArgs?.planningEntryId, 'entry-1');
      final sent = state().messages.single;
      expect(sent.isPlanShare, isTrue);
      expect(sent.planningEntryId, 'entry-1');
      // The title is the card's; with no caption the text is empty.
      expect(sent.planTitle, 'Trip to Accra');
      expect(sent.content, '');
      expect(sent.status, MessageStatus.sent);
    });

    test('a caption goes as the text, under the card (20270110101200)', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);

      await controller.sendPlanMessage(
        planningEntryId: 'entry-1',
        title: 'Trip to Accra',
        categoryName: 'Trips',
        categoryIcon: 'plane',
        categoryColor: 'blue',
        caption: '  Shall we book this?  ',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.lastSendArgs?.content, 'Shall we book this?');
      final sent = state().messages.single;
      expect(sent.content, 'Shall we book this?');
      expect(sent.planTitle, 'Trip to Accra');
    });

    test('the bubble shows the title before the server row lands', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);
      Message? optimistic;

      await controller.sendPlanMessage(
        planningEntryId: 'entry-1',
        title: 'Weekend in Cape Coast',
        categoryName: 'Trips',
        categoryIcon: 'plane',
        categoryColor: 'blue',
        caption: 'Look',
        onOptimisticMessage: (m) => optimistic = m,
      );

      expect(optimistic?.planTitle, 'Weekend in Cape Coast');
      expect(optimistic?.content, 'Look');
    });

    test('an outbox row keeps the plan across a restart', () {
      final row = PendingSend(
        clientMessageId: 'c2',
        relationshipId: relId,
        senderId: userId,
        text: 'Shall we book this?',
        mediaType: 'plan',
        planningEntryId: 'entry-1',
        planCard: const {'title': 'Trip to Accra', 'category_name': 'Trips'},
        createdAt: DateTime(2026, 12, 11),
      );
      final back = PendingSend.fromJson(row.toJson());
      expect(back.planningEntryId, 'entry-1');
      expect(back.copyWith(attempts: 1).planningEntryId, 'entry-1');
      // The card redraws the bubble after a restart (never sent).
      expect(back.planCard?['title'], 'Trip to Accra');
      expect(back.copyWith(attempts: 1).planCard?['title'], 'Trip to Accra');
    });
  });

  group('sendContactMessage (Contacts phase 1)', () {
    test('a contact goes as a card at once, then as a contact row', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);

      await controller.sendContactMessage(
        const ContactCard(
          name: '  Kofi Mensah ',
          role: ' Caterer ',
          phones: ['+233 24 123 4567', '  '],
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.mediaCallCount, 0, reason: 'nothing to upload');
      expect(repo.sendCallCount, 1);
      expect(repo.lastSendArgs?.mediaType, 'contact');
      // Trimmed, blank rows dropped: what the server checks.
      expect(repo.lastSendArgs?.contactCard, {
        'name': 'Kofi Mensah',
        'role': 'Caterer',
        'phones': ['+233 24 123 4567'],
      });
      expect(repo.lastSendArgs?.content, 'Kofi Mensah');
      final sent = state().messages.single;
      expect(sent.isContactShare, isTrue);
      expect(sent.contactCard?.name, 'Kofi Mensah');
      expect(sent.contactCard?.firstPhone, '+233 24 123 4567');
      expect(sent.content, 'Kofi Mensah');
      expect(sent.status, MessageStatus.sent);
    });

    test('an invalid card is never queued', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);

      await controller.sendContactMessage(
        const ContactCard(name: 'Kofi'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.sendCallCount, 0);
      expect(state().messages, isEmpty);
    });

    // Final review M-6: the caller learns whether anything was queued, so
    // Planning's "Send in chat" never reports a send that did not happen.
    test('says whether the contact was queued', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, _) = await boot(repo);

      final queued = await controller.sendContactMessage(
        const ContactCard(name: 'Kofi', phones: ['024 123 4567']),
      );
      final refused = await controller.sendContactMessage(
        const ContactCard(name: 'Kofi'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(queued, isTrue);
      expect(refused, isFalse);
    });

    // Final review M-5: a deleted contact or plan keeps no card in memory
    // (or in the cache persisted from it) until the server row arrives.
    test('a deleted contact or plan drops its card at once', () async {
      final repo = FakeChatRepository(currentUserId: userId);
      final (controller, state) = await boot(repo);

      await controller.sendContactMessage(
        const ContactCard(name: 'Kofi', phones: ['024 123 4567']),
      );
      await controller.sendPlanMessage(
        planningEntryId: 'entry-1',
        title: 'Trip to Accra',
        categoryName: 'Trips',
        categoryIcon: 'plane',
        categoryColor: 'blue',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      for (final m in List.of(state().messages)) {
        await controller.deleteMessage(m);
      }

      final contact = state().messages.firstWhere(
        (m) => m.mediaType == 'contact',
      );
      final plan = state().messages.firstWhere((m) => m.mediaType == 'plan');
      expect(contact.deletedAt, isNotNull);
      expect(contact.contactCard, isNull);
      expect(plan.deletedAt, isNotNull);
      expect(plan.planCard, isNull);
    });

    test('copyWith clears a card only when asked', () {
      final m = Message.optimistic(
        id: 'm1',
        clientMessageId: 'c1',
        relationshipId: relId,
        senderId: userId,
        content: 'Kofi',
        createdAt: DateTime(2026, 12, 11),
        mediaType: 'contact',
        contactCard: const ContactCard(name: 'Kofi', phones: ['024']),
      );
      expect(m.copyWith(content: 'x').contactCard?.name, 'Kofi');
      expect(m.copyWith(contactCard: null).contactCard, isNull);
      expect(
        m.copyWith(planCard: const {'category_name': 'Trips'}).planCard,
        {'category_name': 'Trips'},
      );
      expect(
        m.copyWith(planCard: const {'a': 1}).copyWith(planCard: null).planCard,
        isNull,
      );
    });

    test('an outbox row keeps the card across a restart', () {
      final row = PendingSend(
        clientMessageId: 'c3',
        relationshipId: relId,
        senderId: userId,
        text: 'Kofi Mensah',
        mediaType: 'contact',
        contactCard: const {
          'name': 'Kofi Mensah',
          'phones': ['+233 24 123 4567'],
        },
        createdAt: DateTime(2026, 12, 11),
      );
      final back = PendingSend.fromJson(row.toJson());
      expect(back.contactCard?['name'], 'Kofi Mensah');
      expect(back.copyWith(attempts: 1).contactCard?['phones'], [
        '+233 24 123 4567',
      ]);
    });
  });
}
