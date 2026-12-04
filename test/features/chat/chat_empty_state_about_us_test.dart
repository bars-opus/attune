// Journal onboarding Spec 1: an empty couple chat offers "About us" first,
// before the manual-topic cards, while the flag and About us are on, the
// couple is linked and a core question is still unanswered. A gentle card,
// never a gate: the message bar stays.
import 'dart:async';

import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/auth/intro/widgets/intro_guide_widget.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/widgets/about_us_chat_card.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:attune/features/chat/presentation/widgets/chat_empty_state.dart';
import 'package:attune/features/chat/presentation/widgets/chat_text_field.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    show togetherChangeSignalProvider;
import 'package:attune/home/home_seams.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_couple_profile.dart';
import '../../helpers/home_harness.dart' show FakeHomeAuth;
import 'support/chat_test_harness.dart';

void main() {
  setUp(AboutUsChatCardMemory.clear);

  Future<ProviderContainer> pumpChat(
    WidgetTester tester, {
    bool flag = true,
    bool aboutUs = true,
    Map<String, dynamic>? profile,
    Conversation? conversation,
    double textScale = 1.0,
    FakeCoupleProfileServer? server,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    server ??= FakeCoupleProfileServer(
      profiles: {if (profile != null) 'rel-1': profile},
    );
    final repo = FakeChatRepository(currentUserId: 'user-a');
    final container = buildChatContainer(
      repository: repo,
      userId: 'user-a',
      extraOverrides: [
        documentationFlagsProvider.overrideWith((ref) async => const {}),
        gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
        sharedPreferencesProvider.overrideWithValue(prefs),
        journalOnboardingEnabledProvider.overrideWith((ref) => flag),
        coupleProfileEnabledProvider.overrideWithValue(aboutUs),
        coupleProfileRpcProvider.overrideWithValue(server.rpc),
        homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser('user-a'))),
        togetherChangeSignalProvider.overrideWith(
          (ref, id) => const Stream.empty(),
        ),
        coupleNameProvider.overrideWith((ref, id) async => 'The Harolds'),
      ],
    );
    final convo = conversation ?? activeConversation('rel-1');
    repo.conversationOverride = convo;
    if (textScale != 1.0) {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withScreenUtil(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ChatScreen(conversation: convo),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump();
    return container;
  }

  Future<void> tearDownChat(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    c.dispose();
  }

  testWidgets('flag and About us on, nothing answered: About us is the first '
      'card, and the message bar stays', (tester) async {
    final c = await pumpChat(tester);
    expect(find.byType(ChatEmptyState), findsOneWidget);
    expect(find.byType(AboutUsChatCard), findsOneWidget);
    final card = tester.getRect(find.byType(AboutUsChatCard));
    final first = tester.getRect(find.byType(IntroGuideWidget).first);
    expect(card.left, lessThan(first.left), reason: 'About us first');
    expect((card.top - first.top).abs(), lessThan(1), reason: 'same row');
    expect(find.byType(ChatTextField), findsOneWidget, reason: 'never a gate');
    expect(
      card.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(ChatTextField)).top),
    );
    await tearDownChat(tester, c);
  });

  testWidgets('flag off: today\'s cards only', (tester) async {
    final c = await pumpChat(tester, flag: false);
    expect(find.byType(AboutUsChatCard), findsNothing);
    expect(
      find.byType(IntroGuideWidget, skipOffstage: false),
      findsNWidgets(2),
    );
    await tearDownChat(tester, c);
  });

  testWidgets('About us off: no card', (tester) async {
    final c = await pumpChat(tester, aboutUs: false);
    expect(find.byType(AboutUsChatCard), findsNothing);
    await tearDownChat(tester, c);
  });

  testWidgets('not linked (the chat is read-only): no card', (tester) async {
    final c = await pumpChat(
      tester,
      conversation: readOnlyConversation('rel-1'),
    );
    expect(find.byType(AboutUsChatCard), findsNothing);
    await tearDownChat(tester, c);
  });

  testWidgets('every core question answered (partner included): no card', (
    tester,
  ) async {
    final c = await pumpChat(
      tester,
      profile: aboutUsJson(
        stage: 'married',
        living: 'together',
        children: 'expecting',
      ),
    );
    expect(find.byType(AboutUsChatCard), findsNothing);
    await tearDownChat(tester, c);
  });

  testWidgets('fits a small phone at 200% text, no overflow', (tester) async {
    final c = await pumpChat(tester, textScale: 2.0);
    expect(tester.takeException(), isNull);
    expect(find.byType(AboutUsChatCard), findsOneWidget);
    await tearDownChat(tester, c);
  });

  testWidgets('the row waits for About us, so the topic cards never shift '
      'when the About us card arrives', (tester) async {
    final server = FakeCoupleProfileServer()..hold = Completer<void>();
    final c = await pumpChat(tester, server: server);
    expect(find.byType(ChatEmptyState), findsOneWidget);
    expect(find.byType(ChatTextField), findsOneWidget, reason: 'never a gate');
    expect(find.byType(IntroGuideWidget), findsNothing, reason: 'held');
    expect(find.byType(AboutUsChatCard), findsNothing);
    server.hold!.complete();
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byType(AboutUsChatCard), findsOneWidget);
    final first = tester.getRect(find.byType(IntroGuideWidget).first);
    expect(
      tester.getRect(find.byType(AboutUsChatCard)).left,
      lessThan(first.left),
    );
    await tearDownChat(tester, c);
  });

  testWidgets('About us slow past the hold: the topic cards show without it, '
      'and nothing is inserted before them later', (tester) async {
    final server = FakeCoupleProfileServer()..hold = Completer<void>();
    final c = await pumpChat(tester, server: server);
    expect(find.byType(IntroGuideWidget), findsNothing);
    await tester.pump(aboutUsChatCardHoldBound);
    await tester.pump();
    expect(find.byType(IntroGuideWidget), findsWidgets);
    expect(find.byType(AboutUsChatCard), findsNothing);
    final before = tester.getRect(find.byType(IntroGuideWidget).first);
    server.hold!.complete();
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byType(AboutUsChatCard), findsNothing);
    expect(tester.getRect(find.byType(IntroGuideWidget).first), before);
    await tearDownChat(tester, c);
  });

  testWidgets('About us can\'t be read (offline): the topic cards at once, '
      'no About us', (tester) async {
    final server = FakeCoupleProfileServer()..failAlways = Exception('x');
    final c = await pumpChat(tester, server: server);
    expect(find.byType(IntroGuideWidget), findsWidgets);
    expect(find.byType(AboutUsChatCard), findsNothing);
    await tearDownChat(tester, c);
  });
}
