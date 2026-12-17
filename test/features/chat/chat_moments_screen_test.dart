import 'package:attune/features/ai_assistant/data/services/ai_session_capabilities.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/ai_assistant/presentation/providers/ai_assistant_providers.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart';
import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/presentation/screens/chat_screen.dart';
import 'package:attune/features/conflict_toolkit/data/pause_service.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_scrim.dart';
import 'package:attune/features/chat/presentation/widgets/chat_quick_actions_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/chat_test_harness.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The couple's moments live in the chat's details (owner 2026-12-09), not
/// in the attachment sheet, which keeps only things to send.
void main() {
  // Owner 2026-12-16: the conversation tools, then Quick actions, which
  // opens the calendar's + menu (I noticed… and Share a win are in it).
  const moments = [
    'Ask Attune',
    'Ask for support',
    'In a hard moment',
    'Quick actions',
  ];

  List<Override> allOn() => [
    appreciationEnabledProvider.overrideWith((ref) async => true),
    winsEnabledProvider.overrideWith((ref) async => true),
    quietStatesEnabledProvider.overrideWith((ref) async => true),
    conflictToolkitEnabledProvider.overrideWith((ref) async => true),
    aiSessionCapabilitiesProvider.overrideWith(
      (ref) async => const AiSessionCapabilities(
        assist: true,
        sessionsPrivate: true,
        sessionsShared: false,
        sessionsRecentWindow: false,
        sessionsNearby: false,
      ),
    ),
  ];

  Future<ProviderContainer> pumpChat(
    WidgetTester tester, {
    List<Override> extraOverrides = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    // The pause card (toolkit on) keeps its timer in preferences.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeChatRepository(currentUserId: 'user-a');
    final container = buildChatContainer(
      repository: repo,
      userId: 'user-a',
      extraOverrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...extraOverrides,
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
    return container;
  }

  Future<void> tearDownChat(WidgetTester tester, ProviderContainer c) async {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    c.dispose();
  }

  Future<void> openDetails(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Quick actions'));
    // The flight out of the heart starts on the next frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('the attachment sheet keeps only things to send', (tester) async {
    final c = await pumpChat(tester, extraOverrides: allOn());
    // Ask Attune left the composer too.
    expect(find.byIcon(Icons.auto_awesome), findsNothing);
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Location'), findsOneWidget);
    for (final m in moments) {
      expect(find.text(m), findsNothing, reason: m);
    }
    await tester.tapAt(const Offset(400, 200));
    await tester.pump(const Duration(milliseconds: 400));
    await tearDownChat(tester, c);
  });

  testWidgets('Quick actions opens on the moments, each one there', (
    tester,
  ) async {
    final c = await pumpChat(tester, extraOverrides: allOn());
    await openDetails(tester);
    for (final m in moments) {
      expect(find.text(m), findsOneWidget, reason: m);
    }
    // Pills over the blurred chat (owner 2026-12-10), each with its line,
    // and a round close button under them.
    expect(find.byType(ChatQuickActionsOverlay), findsOneWidget);
    expect(find.byType(ChatMomentPill), findsNWidgets(moments.length));
    expect(find.text('Slow things down together'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('chat-quick-actions-close'))).dy,
      greaterThan(tester.getTopLeft(find.text('In a hard moment')).dy),
    );
    // In this order, Quick actions last.
    final ys = [for (final m in moments) tester.getTopLeft(find.text(m)).dy];
    expect(ys, [...ys]..sort());
    // I noticed… and Share a win are no longer pills of their own.
    expect(find.text('I noticed…'), findsNothing);
    expect(find.text('Share a win'), findsNothing);
    await tearDownChat(tester, c);
  });

  testWidgets('no actions on: the heart still has Quick actions', (
    tester,
  ) async {
    final c = await pumpChat(tester);
    await openDetails(tester);
    expect(find.byType(ChatMomentPill), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-moment-quick_actions')), findsOneWidget);
    for (final m in moments.take(3)) {
      expect(find.text(m), findsNothing, reason: m);
    }
    await tearDownChat(tester, c);
  });

  testWidgets('Quick actions puts the pills away and opens the calendar\'s '
      '+ menu over the same blurred backdrop, with I noticed… and Share a '
      'win in it; closing the menu clears the backdrop', (tester) async {
    final c = await pumpChat(tester, extraOverrides: allOn());
    await openDetails(tester);
    await tester.tap(find.byKey(const ValueKey('chat-moment-quick_actions')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    // Owner 2026-12-16: the backdrop stays, fully, under the menu; the
    // pills are gone.
    expect(find.byType(ChatQuickActionsOverlay), findsOneWidget);
    expect(tester.widget<ChatBlurScrim>(find.byType(ChatBlurScrim)).progress, 1);
    expect(find.byKey(const ValueKey('chat-moment-support')), findsNothing);
    for (final row in [
      'Add to the calendar',
      'Start a plan',
      'Log a moment',
      'Add a reminder',
      'I noticed…',
      'Share a win',
    ]) {
      expect(find.text(row), findsOneWidget, reason: row);
    }
    // Dismissed: the menu and the backdrop both go.
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Add to the calendar'), findsNothing);
    expect(find.byType(ChatQuickActionsOverlay), findsNothing);
    await tearDownChat(tester, c);
  });

  testWidgets('only the safety tool on: the arrow is there for it', (
    tester,
  ) async {
    final c = await pumpChat(
      tester,
      extraOverrides: [
        conflictToolkitEnabledProvider.overrideWith((ref) async => true),
      ],
    );
    await openDetails(tester);
    expect(find.text('In a hard moment'), findsOneWidget);
    expect(find.text('Share a win'), findsNothing);
    await tearDownChat(tester, c);
  });

  testWidgets('a moment closes the details and opens its sheet', (
    tester,
  ) async {
    final c = await pumpChat(tester, extraOverrides: allOn());
    await openDetails(tester);
    await tester.tap(find.byKey(const ValueKey('chat-moment-hard_moment')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ChatQuickActionsOverlay), findsNothing);
    expect(find.text('Take a pause'), findsOneWidget);
    await tearDownChat(tester, c);
  });

  testWidgets('the details button is a heart, in the app colour', (
    tester,
  ) async {
    final c = await pumpChat(tester, extraOverrides: allOn());
    final button = find.byTooltip('Quick actions');
    final heart = find.descendant(
      of: button,
      matching: find.byIcon(Icons.favorite_rounded),
    );
    expect(heart, findsOneWidget);
    final context = tester.element(heart);
    expect(
      tester.widget<Icon>(heart).color,
      Theme.of(context).colorScheme.primary,
    );
    await tearDownChat(tester, c);
  });

  // Information lives in Chat details now; the tray is actions only, even
  // where the insight cards' flag is on.
  testWidgets('Quick actions holds no Pulse or insight cards', (tester) async {
    final c = await pumpChat(
      tester,
      extraOverrides: [
        ...allOn(),
        chatExpandedHeaderDrawerEnabledProvider.overrideWith(
          (ref) async => true,
        ),
      ],
    );
    await openDetails(tester);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Latest insight'), findsNothing);
    expect(find.text('Next reminder'), findsNothing);
    expect(find.textContaining('Pulse'), findsNothing);
    await tearDownChat(tester, c);
  });
}
