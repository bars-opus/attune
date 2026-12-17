// Share a win as a chat bubble (owner 2026-12-16): the server posts a 'win'
// message; the bubble shows a trophy over the title; under the partner's,
// "What was the best part?" fills the reply; the list reads "Win: …".
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/domain/utils/conversation_preview.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:attune/features/chat/presentation/widgets/message_bubble.dart';
import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../chat/support/chat_test_harness.dart';

Message _win({required bool mine, String id = 'w1'}) => Message(
  id: id,
  clientMessageId: 'c-$id',
  relationshipId: 'rel-1',
  senderId: mine ? 'user-a' : 'user-b',
  content: 'Got the grant!',
  createdAt: DateTime.now().subtract(const Duration(minutes: 1)),
  status: MessageStatus.sent,
  isMine: mine,
  mediaType: 'win',
);

void main() {
  test('a win is a win, and never edited (its words are the calendar\'s)', () {
    final w = _win(mine: true);
    expect(w.isWin, isTrue);
    expect(w.canEdit(currentUserId: 'user-a', now: DateTime.now()), isFalse);
  });

  test('the chat list reads "Win: …"', () {
    final c = Conversation(
      id: 'c1',
      relationshipId: 'rel-1',
      partnerId: 'user-b',
      name: 'Harold',
      availability: ConversationAvailability.active,
      unreadCount: 0,
      updatedAt: DateTime.utc(2026, 1, 1),
      relationshipStatus: 'active',
      lastMessage: _win(mine: false),
    );
    expect(
      conversationPreviewText(lookupAppLocalizations(const Locale('en')), c),
      'Win: Got the grant!',
    );
  });

  testWidgets('the bubble: a trophy over the title, read as a win', (t) async {
    await t.pumpWidget(
      withScreenUtil(
        MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: MessageBubble(message: _win(mine: false)))),
      ),
    );
    expect(find.text('Got the grant!'), findsOneWidget);
    expect(find.byKey(const ValueKey('win-trophy')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('A win')), findsWidgets);
  });

  Future<(ProviderContainer, FakeChatRepository)> pumpChat(
    WidgetTester tester,
    List<Message> messages,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeChatRepository(currentUserId: 'user-a');
    for (final m in messages) {
      repo.serverMessages[m.id] = m;
    }
    final container = buildChatContainer(
      repository: repo,
      userId: 'user-a',
      extraOverrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        winsEnabledProvider.overrideWith((ref) async => true),
      ],
    );
    final Conversation convo = activeConversation('rel-1');
    repo.conversationOverride = convo;
    await tester.pumpWidget(
      withScreenUtil(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => ChatScreen(conversation: convo),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    return (container, repo);
  }

  Future<void> tearDownChat(WidgetTester tester, ProviderContainer c) async {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    c.dispose();
  }

  testWidgets('under the partner\'s win, "What was the best part?" fills the '
      'reply; under mine, nothing', (tester) async {
    final (c, _) = await pumpChat(tester, [_win(mine: false)]);
    expect(find.text('Got the grant!'), findsOneWidget);
    final chip = find.byKey(const ValueKey('win-ask-w1'));
    expect(chip, findsOneWidget);
    expect(find.text('What was the best part?'), findsOneWidget);
    await tester.tap(chip);
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.controller!.text, 'Got the grant! What was the best part?');
    await tearDownChat(tester, c);

    final (c2, _) = await pumpChat(tester, [_win(mine: true, id: 'w2')]);
    expect(find.text('Got the grant!'), findsOneWidget);
    expect(find.text('What was the best part?'), findsNothing);
    await tearDownChat(tester, c2);
  });
}
