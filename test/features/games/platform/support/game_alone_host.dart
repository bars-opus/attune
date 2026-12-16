import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// What the stand-in at [gamesHomeLocation] shows.
const String aloneHome = 'HOME';

/// What the hub's stand-in shows.
const String aloneHub = 'opened:gamesHub';

/// The hub's stand-in's own back: as the real hub's ([leaveGameScreen]).
const String aloneHubBack = 'hub back';

/// A stand-in for the hub, named `gamesHub` at `/games/hub` as the app
/// names it: shows [aloneHub], and its one button ([aloneHubBack]) is the
/// real hub's back. For any game host, so "Back to games" has a hub to
/// open in the game's place.
GoRoute gamesHubStandIn() => GoRoute(
  path: '/games/hub',
  name: 'gamesHub',
  builder:
      (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(aloneHub),
              Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () => leaveGameScreen(context),
                      child: const Text(aloneHubBack),
                    ),
              ),
            ],
          ),
        ),
      ),
);

/// The screen under test with NOTHING behind it: a router whose only
/// routes are [game] (where it starts), a stand-in at [gamesHomeLocation]
/// ([aloneHome]) and a stand-in hub named `gamesHub` at `/games/hub`
/// ([aloneHub]; its one button, [aloneHubBack], is the real hub's back).
/// No page is under the game, and none can be: nothing else is routed.
///
/// Returns the router, so a test can read its pages.
Future<GoRouter> pumpGameAlone(
  WidgetTester tester, {
  required GoRoute game,
  required String location,
  required SharedPreferences prefs,
  List<Override> overrides = const [],
  bool reduceMotion = true,
}) async {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      game,
      GoRoute(
        path: gamesHomeLocation,
        builder:
            (context, state) =>
                const Scaffold(body: Center(child: Text(aloneHome))),
      ),
      gamesHubStandIn(),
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
        theme: ThemeData(fontFamily: 'Roboto'),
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
  return router;
}

/// How many pages the router holds now.
int routerPages(GoRouter router) =>
    router.routerDelegate.currentConfiguration.matches.length;
