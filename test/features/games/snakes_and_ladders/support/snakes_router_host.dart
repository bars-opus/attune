import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import 'snakes_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The page under the game: its one button opens the game again.
const String snakesRouterOpener = 'open the game';

/// What the stand-in for the landing page shows when it takes the game's
/// place.
const String snakesLandingStandIn = 'opened:gameLanding:snakes_and_ladders';

/// The tutorial seen, as for a player who has played.
final Map<String, Object> snakesCoachSeen = {
  GameCoachStore.key('snakes_and_ladders'): true,
};

/// Where the game is opened: the app's own route, `snakesGame` at
/// `/games/snakes/:relationshipId`, the session in the query.
String snakesRouteLocation(String? sessionId) =>
    '/games/snakes/$snakesRelationship'
    '${sessionId == null ? '' : '?session=$sessionId'}';

/// The real session router, [SnakesGameScreen], on the app's route shape:
/// `snakesGame` built exactly as `app_router.dart` builds it, and a
/// stand-in `gameLanding` ([snakesLandingStandIn]).
///
/// - [overrides]: the game's, from `snakesOverrides(gateway: …, live: …)`
///   -- the live stream INCLUDED (the host adds none of its own).
/// - The game is pushed over a page whose one button
///   ([snakesRouterOpener]) opens it; with [fromAPage] false it is the
///   first route.
/// - [stored]: the phone's preferences; the tutorial seen by default.
/// - [settle]: true by default. A screen that animates for ever (any
///   `GameWaitingMark`) never settles once motion is on: with false the
///   host pumps a few frames by duration instead.
///
/// Returns after the gate's first frame and the opening read: landed (or
/// failed), unless the test holds it.
Future<void> pumpSnakesRouter(
  WidgetTester tester, {
  required List<Override> overrides,
  String? sessionId = 's1',
  bool fromAPage = true,
  Size size = phone,
  bool reduceMotion = true,
  bool settle = true,
  ThemeData? theme,
  Map<String, Object>? stored,
}) async {
  useSurface(tester, size);
  final prefs = await testPrefs(stored ?? snakesCoachSeen);
  final game = snakesRouteLocation(sessionId);
  final router = GoRouter(
    initialLocation: fromAPage ? '/' : game,
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push(game),
                  child: const Text(snakesRouterOpener),
                ),
              ),
            ),
      ),
      GoRoute(
        path: '/games/snakes/:relationshipId',
        name: 'snakesGame',
        // As app_router.dart builds it.
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return SnakesGameScreen(
            relationshipId: relationshipId,
            sessionId: state.uri.queryParameters['session'],
          );
        },
      ),
      gamesHubStandIn(),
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
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(FakeSoundService()),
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
    await openSnakesAgain(tester, settle: settle);
    return;
  }
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  await _rest(tester, settle);
}

/// Taps [snakesRouterOpener]: the game opened (again) over the page, its
/// opening read landed.
Future<void> openSnakesAgain(WidgetTester tester, {bool settle = true}) async {
  await tester.tap(find.text(snakesRouterOpener));
  await tester.pump();
  await tester.pump();
  await _rest(tester, settle);
}

Future<void> _rest(WidgetTester tester, bool settle) async {
  if (settle) {
    await tester.pumpAndSettle();
    return;
  }
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The scope the router reads through: reachable after its route has gone.
ProviderContainer snakesRouterContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// What [pumpSnakesRouterHandedOver] hands the router: a session (null:
/// none), and a count that only builds it again.
typedef SnakesHandOver = ({String? sessionId, int build});

/// The real router as ONE element handed one session after another: under
/// a builder whose value the test changes, so the router's State and its
/// element are kept and only its widget changes. No route opens it: the
/// app never does this today (every opener pushes or replaces the route),
/// and this is how a test sees the router reset with its session.
Future<ValueNotifier<SnakesHandOver>> pumpSnakesRouterHandedOver(
  WidgetTester tester, {
  required List<Override> overrides,
  required String? first,
}) async {
  useSurface(tester, phone);
  final prefs = await testPrefs(snakesCoachSeen);
  final handed = ValueNotifier<SnakesHandOver>((sessionId: first, build: 0));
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
        home: ValueListenableBuilder<SnakesHandOver>(
          valueListenable: handed,
          builder:
              (context, value, _) => SnakesGameScreen(
                relationshipId: snakesRelationship,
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
