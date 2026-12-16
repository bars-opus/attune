// Contacts final review M-6: Planning's "Send in chat" reports a send only
// when the chat really queued the contact.
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart'
    show ConversationsNotifier, conversationsProvider;
import 'package:attune/features/planning/presentation/planning_contact_share.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart';

class _Conversations extends ConversationsNotifier {
  @override
  Future<List<Conversation>> build() async => [activeConversation('rel-1')];
}

void main() {
  const userId = 'user-a';
  const relId = 'rel-1';

  Future<WidgetRef> pumpRef(WidgetTester tester) async {
    final repo = FakeChatRepository(currentUserId: userId)
      ..conversationOverride = activeConversation(relId);
    final container = buildChatContainer(
      repository: repo,
      userId: userId,
      extraOverrides: [conversationsProvider.overrideWith(_Conversations.new)],
    );
    addTearDown(container.dispose);
    late WidgetRef captured;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            captured = ref;
            return const SizedBox();
          },
        ),
      ),
    );
    return captured;
  }

  testWidgets('a contact the chat queued is reported as sent', (tester) async {
    final ref = await pumpRef(tester);
    final sent = await tester.runAsync(
      () => sendPlanningContactToChat(
        ref,
        relId,
        const ContactCard(name: 'Kofi', phones: ['024 123 4567']),
      ),
    );
    expect(sent, isTrue);
  });

  testWidgets('a contact the chat did not queue is not reported as sent', (
    tester,
  ) async {
    final ref = await pumpRef(tester);
    final sent = await tester.runAsync(
      () => sendPlanningContactToChat(
        ref,
        relId,
        // No number or address: the chat never queues it.
        const ContactCard(name: 'Kofi'),
      ),
    );
    expect(sent, isFalse);
  });
}
