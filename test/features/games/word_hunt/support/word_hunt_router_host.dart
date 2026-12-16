import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import 'word_hunt_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The page under the hunt: its one button opens the hunt again.
const String wordHuntRouterOpener = 'open the hunt';

/// What the stand-in for the landing page shows when it takes the hunt's
/// place.
const String wordHuntLandingStandIn = 'opened:gameLanding:word_hunt';

/// The tutorial seen, as for a player who has played.
final Map<String, Object> wordHuntCoachSeen = {
  GameCoachStore.key('word_hunt'): true,
};

/// Where the hunt is opened: the app's own route, `wordHuntGame` at
/// `/games/word-hunt/:relationshipId`, the session in the query.
String wordHuntRouteLocation(String? sessionId) =>
    '/games/word-hunt/$wordHuntRelationship'
    '${sessionId == null ? '' : '?session=$sessionId'}';

/// The real session router, [WordHuntGameScreen], on the app's route shape:
/// `wordHuntGame` built exactly as `app_router.dart` builds it, and a
/// stand-in `gameLanding` ([wordHuntLandingStandIn]).
///
/// - [overrides]: the game's, from `wordHuntOverrides(gateway: …, live: …)`
///   -- the live stream INCLUDED (the host adds none of its own), so the
///   landing page as [under] can listen to the same one.
/// - [under]: what the hunt is opened over; by default a page whose one
///   button ([wordHuntRouterOpener]) pushes the hunt, and is tapped
///   unless [open] is false. Given, nothing is opened over it: the test
///   opens the hunt from it. With [fromAPage] false the hunt is the first
///   route.
/// - [stored]: the phone's preferences; the tutorial seen by default.
///
/// Opened, it returns after the gate's first frame and a settle: the
/// opening read has landed (or failed), unless the test holds it.
Future<void> pumpWordHuntRouter(
  WidgetTester tester, {
  required List<Override> overrides,
  String? sessionId = 's1',
  bool fromAPage = true,
  Widget? under,
  Size size = phone,
  bool reduceMotion = true,
  ThemeData? theme,
  Map<String, Object>? stored,
  FakeSoundService? sound,
  bool open = true,
}) async {
  useSurface(tester, size);
  final prefs = await testPrefs(stored ?? wordHuntCoachSeen);
  final hunt = wordHuntRouteLocation(sessionId);
  final router = GoRouter(
    initialLocation: fromAPage ? '/' : hunt,
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, state) =>
                under ??
                Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => context.push(hunt),
                      child: const Text(wordHuntRouterOpener),
                    ),
                  ),
                ),
      ),
      GoRoute(
        path: '/games/word-hunt/:relationshipId',
        name: 'wordHuntGame',
        // As app_router.dart builds it.
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return WordHuntGameScreen(
            relationshipId: relationshipId,
            sessionId: state.uri.queryParameters['session'],
          );
        },
      ),
      GoRoute(
        path: '/games/play/:gameType',
        name: 'gameLanding',
        builder:
            (context, state) => Scaffold(
              appBar: AppBar(),
              body: Center(
                child: Text(
                  'opened:gameLanding:${state.pathParameters['gameType']}',
                ),
              ),
            ),
      ),
      gamesHubStandIn(),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(sound ?? FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...overrides,
      ],
      child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: theme ?? ThemeData(fontFamily: 'Roboto'),
        routerConfig: router,
        builder:
            (context, app) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: reduceMotion),
              child: app!,
            ),
      ),
    ),
  );
  if (fromAPage) {
    await tester.pumpAndSettle();
    if (!open || under != null) return;
    await openWordHuntAgain(tester);
    return;
  }
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  await tester.pumpAndSettle();
}

/// Taps [wordHuntRouterOpener] and settles: the hunt opened (again) over
/// the page.
Future<void> openWordHuntAgain(WidgetTester tester) async {
  await tester.tap(find.text(wordHuntRouterOpener));
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

/// The scope the router reads through: reachable after its route has gone.
ProviderContainer wordHuntRouterContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// What [pumpWordHuntRouterHandedOver] hands the router: a session (null:
/// none), and a count that only builds it again.
typedef WordHuntHandOver = ({String? sessionId, int build});

/// The real router as ONE element handed one session after another: under
/// a builder whose value the test changes, so the router's State and its
/// element are kept and only its widget changes. No route opens it: the
/// app never does this today (every opener pushes or replaces the route),
/// and this is how a test sees the router reset with its session.
///
/// [overrides] as for [pumpWordHuntRouter]. Returns the value to change;
/// `(sessionId: same, build: n + 1)` builds it again with nothing changed.
Future<ValueNotifier<WordHuntHandOver>> pumpWordHuntRouterHandedOver(
  WidgetTester tester, {
  required List<Override> overrides,
  required String? first,
}) async {
  useSurface(tester, phone);
  final prefs = await testPrefs(wordHuntCoachSeen);
  final handed = ValueNotifier<WordHuntHandOver>((sessionId: first, build: 0));
  addTearDown(handed.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...overrides,
      ],
      child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Roboto'),
        builder:
            (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: app!,
            ),
        home: ValueListenableBuilder<WordHuntHandOver>(
          valueListenable: handed,
          builder:
              (context, value, _) => WordHuntGameScreen(
                relationshipId: wordHuntRelationship,
                sessionId: value.sessionId,
              ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
  return handed;
}
