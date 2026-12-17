// Subscriptions phase 3, Task 4: the AI starts ask for Couples. A refused
// start (HTTP 402) shows the Plus card, never an error; sessions already
// open are not touched.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/ai_assistant/data/models/ai_session_model.dart';
import 'package:attune/features/ai_assistant/data/repositories/ai_assistant_repository.dart';
import 'package:attune/features/ai_assistant/data/repositories/ai_session_error.dart';
import 'package:attune/features/ai_assistant/data/repositories/assistant_error.dart';
import 'package:attune/features/ai_assistant/data/services/ai_session_capabilities.dart';
import 'package:attune/features/ai_assistant/presentation/providers/ai_assistant_providers.dart';
import 'package:attune/features/ai_assistant/presentation/screens/ai_session_entry.dart';
import 'package:attune/features/ai_assistant/presentation/screens/ai_session_sheet.dart';
import 'package:attune/features/ai_assistant/presentation/screens/ask_attune_mode_sheet.dart';
import 'package:attune/features/ai_assistant/presentation/screens/understand_sheet.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;

import '../chat/support/chat_test_harness.dart';
import 'support/subscription_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

const _paywallTitle = 'Go deeper together';

/// The server's answer to a reading without Couples (after its safety
/// pre-check passed): HTTP 402.
class _RefusingAiGateway implements AiAssistantGateway {
  int calls = 0;

  @override
  Future<dynamic> invokeFunction(
    String functionName, {
    Map<String, dynamic>? body,
  }) async {
    calls++;
    throw const FunctionException(
      status: 402,
      details: {'code': 'PREMIUM_REQUIRED', 'need': 'couples'},
    );
  }

  @override
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) async =>
      throw UnsupportedError('no RPC here');

  @override
  Future<Map<String, dynamic>?> selectPlanningLink(String messageId) async =>
      null;
}

void main() {
  group('server_402_opens_paywall', () {
    test('both AI error types read PREMIUM_REQUIRED and its need', () {
      final session = AiSessionError.fromCode(
        'PREMIUM_REQUIRED',
        need: 'couples',
      );
      expect(session, isA<AiSessionPremiumRequiredError>());
      expect(premiumNeedOf(session), PremiumNeed.couples);
      final assist = AssistantError.fromCode('PREMIUM_REQUIRED', need: 'solo');
      expect(assist, isA<AssistantPremiumRequiredError>());
      expect(premiumNeedOf(assist), PremiumNeed.solo);
      // A missing need is Couples (the AI starts all need Couples).
      expect(
        premiumNeedOf(AiSessionError.fromCode('PREMIUM_REQUIRED')),
        PremiumNeed.couples,
      );
      expect(
        premiumNeedOf(
          const FunctionException(
            status: 402,
            details: {'code': 'PREMIUM_REQUIRED', 'need': 'couples'},
          ),
        ),
        PremiumNeed.couples,
      );
    });

    testWidgets(
      'the session error notice is the Plus card and opens the paywall',
      (tester) async {
        await tester.pumpWidget(
          SubsHarness().app(
            const Scaffold(
              body: AiSessionErrorNotice(
                error: AiSessionPremiumRequiredError(PremiumNeed.couples),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('This is part of Plus.'), findsOneWidget);
        expect(find.text('Something went wrong — try again.'), findsNothing);
        await tester.tap(find.text('See plans'));
        await tester.pumpAndSettle();
        expect(find.text(_paywallTitle), findsOneWidget);
      },
    );
  });

  group('ai_session_entry_locked', () {
    Future<(ProviderContainer, NavigatorState)> pump(
      WidgetTester tester,
      SubsHarness h,
    ) async {
      late ProviderContainer container;
      late NavigatorState navigator;
      await tester.pumpWidget(
        h.app(
          Consumer(
            builder: (context, ref, _) {
              // As the app's refresher keeps it warm.
              ref.watch(subscriptionStateProvider);
              container = ProviderScope.containerOf(context, listen: false);
              navigator = Navigator.of(context, rootNavigator: true);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (container, navigator);
    }

    bool open(ProviderContainer c, NavigatorState n) => openAiSessionSheet(
      container: c,
      navigator: n,
      relationshipId: relId,
      initialKind: AiSessionKind.ideas,
      utcOffsetMinutes: 0,
      onShared: (_) {},
    );

    testWidgets('without Couples: no session, the paywall', (tester) async {
      final (c, n) = await pump(
        tester,
        SubsHarness(state: stateJson(tier: 'solo')),
      );
      expect(open(c, n), isFalse);
      await tester.pumpAndSettle();
      expect(find.byType(AiSessionSheet), findsNothing);
      expect(find.text(_paywallTitle), findsOneWidget);
    });

    testWidgets('flag off: the session opens as today', (tester) async {
      final (c, n) = await pump(
        tester,
        SubsHarness(state: stateJson(enabled: false)),
      );
      expect(premiumKnownLocked(c, PremiumNeed.couples), isFalse);
      // Not opened here: the sheet itself is covered by its own suite.
    });
  });

  group('long_press_ask_attune_locked', () {
    Future<ProviderContainer> pumpChat(
      WidgetTester tester,
      SubsHarness h,
      FakeChatRepository repo,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final container = buildChatContainer(
        repository: repo,
        userId: 'user-a',
        extraOverrides: [
          ...h.overrides(withUser: false),
          aiAssistantRepositoryProvider.overrideWithValue(
            AiAssistantRepository(_RefusingAiGateway()),
          ),
          aiSessionCapabilitiesProvider.overrideWith(
            (ref) async => const AiSessionCapabilities(
              assist: true,
              sessionsPrivate: false,
              sessionsShared: false,
              sessionsRecentWindow: false,
              sessionsNearby: false,
            ),
          ),
          currentRelationshipIdProvider.overrideWith((ref) async => 'rel-1'),
          aiConsentStatusProvider('rel-1').overrideWith(
            (ref) async => const AiConsentStatus(
              callerGranted: true,
              bothGranted: true,
              policyVersion: 'v1',
            ),
          ),
        ],
      );
      final convo = activeConversation('rel-1');
      repo.conversationOverride = convo;
      await tester.pumpWidget(
        withScreenUtil(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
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
      return container;
    }

    Future<void> tearDownChat(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
      container.dispose();
    }

    Future<void> longPressAskAttune(
      WidgetTester tester,
      FakeChatRepository repo,
    ) async {
      repo.seedIncoming(
        id: 'm-1',
        relationshipId: 'rel-1',
        senderId: 'partner',
        content: 'dinner on friday?',
        createdAt: DateTime.now(),
      );
    }

    testWidgets(
      'locked: the menu marks it; the mode sheet opens, Get ideas opens the '
      'paywall and starts nothing',
      (tester) async {
        final repo = FakeChatRepository(currentUserId: 'user-a');
        await longPressAskAttune(tester, repo);
        final container = await pumpChat(tester, SubsHarness(), repo);
        await tester.longPress(find.text('dinner on friday?'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Plus'), findsOneWidget);
        await tester.tap(find.text('Ask Attune'));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        // Review I-2: the sheet opens, so "Possible ways to read this"
        // (and its safety pre-check) is never behind the paywall.
        expect(find.byType(AskAttuneModeSheet), findsOneWidget);
        expect(find.text(_paywallTitle), findsNothing);
        await tester.tap(find.text('Get ideas'));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.text(_paywallTitle), findsOneWidget);
        Navigator.of(tester.element(find.text(_paywallTitle))).pop();
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        // Closed without buying: no Ideas / Nearby picker.
        expect(find.text(_paywallTitle), findsNothing);
        expect(find.text('Nearby'), findsNothing);
        await tearDownChat(tester, container);
      },
    );

    testWidgets(
      'understand_reachable_when_locked: Possible ways to read this opens '
      'without the paywall (the server decides, after its safety check)',
      (tester) async {
        final repo = FakeChatRepository(currentUserId: 'user-a');
        await longPressAskAttune(tester, repo);
        final container = await pumpChat(tester, SubsHarness(), repo);
        await tester.longPress(find.text('dinner on friday?'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('Ask Attune'));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        await tester.tap(find.text('Possible ways to read this'));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.text(_paywallTitle), findsNothing);
        expect(find.byType(UnderstandSheet), findsOneWidget);
        // The server asked first, then refused: the Plus card, not an error.
        expect(find.text('This is part of Plus.'), findsOneWidget);
        await tearDownChat(tester, container);
      },
    );

    testWidgets(
      'ask_attune_allowed_opens_sheet: with Couples, no mark, the mode sheet',
      (tester) async {
        final repo = FakeChatRepository(currentUserId: 'user-a');
        await longPressAskAttune(tester, repo);
        final container = await pumpChat(
          tester,
          SubsHarness(state: stateJson(tier: 'couples')),
          repo,
        );
        await tester.longPress(find.text('dinner on friday?'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Plus'), findsNothing);
        await tester.tap(find.text('Ask Attune'));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.byType(AskAttuneModeSheet), findsOneWidget);
        await tearDownChat(tester, container);
      },
    );
  });
}
