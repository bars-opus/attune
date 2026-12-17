// The day's garland in a chat (owner 2026-12-10): hung under the header,
// it swings when touched and sways with the messages; only the welcome
// plays the day's moment, never a touch on the garland.
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/day_look/day_effect.dart';
import 'package:attune/features/chat/presentation/day_look/day_garland.dart';
import 'package:attune/features/chat/presentation/providers/chat_pattern_providers.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  Future<ProviderContainer> pumpChat(
    WidgetTester tester,
    ChatPatternChoice day,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = FakeChatRepository(currentUserId: 'user-a');
    final convo = activeConversation('rel-1');
    repo.conversationOverride = convo;
    final container = buildChatContainer(
      repository: repo,
      userId: 'user-a',
      extraOverrides: [
        chatPatternChoiceProvider.overrideWith((ref, id) => day),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withScreenUtil(
          MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: ChatScreen(conversation: convo)),
        ),
      ),
    );
    // Long enough for the welcome moment to play out.
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return container;
  }

  Future<void> close(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    container.dispose();
  }

  testWidgets('an ordinary day: no garland in the chat', (tester) async {
    final container = await pumpChat(tester, ChatPatternChoice.standard);
    expect(find.byType(DayChatGarland), findsNothing);
    await close(tester, container);
  });

  testWidgets('a special day: the garland hangs under the header; a touch '
      'swings it but does not replay the moment', (tester) async {
    final container = await pumpChat(
      tester,
      const ChatPatternChoice(
        ChatPatternKey.christmas,
        greeting: 'Merry Christmas',
        windowId: 'christmas-2026',
      ),
    );
    final garland = find.byKey(const ValueKey('chat-day-garland'));
    expect(garland, findsOneWidget);
    // Under the 72-high header.
    expect(tester.getTopLeft(garland).dy, greaterThanOrEqualTo(60));
    final layer = tester.state<DayEffectLayerState>(find.byType(DayEffectLayer));
    expect(layer.playing, isNull);
    final rect = tester.getRect(garland);
    await tester.tapAt(Offset(rect.center.dx, rect.top + 16));
    await tester.pump();
    expect(
      tester.state<DayGarlandState>(find.byType(DayGarland)).moving,
      isTrue,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(layer.playing, isNull);
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await close(tester, container);
  });
}
