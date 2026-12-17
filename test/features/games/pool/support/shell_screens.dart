import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_game_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import 'pool_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Pool's screens as a test pumps them. Begun in Task 22 with the step
/// host (one step screen under the real session gate), as Chess's file of
/// the same name began; Task 25 adds the real router ([pumpPoolRouter]).

/// What the host draws while the game is being read.
const String poolHostLoading = 'loading';

/// What the host draws when the read failed.
const String poolHostError = 'error';

/// A step screen under the gate, as the router will hold it: a real
/// [GameSessionGate] over the real `poolReadingProvider(sessionId)`, keyed
/// by the session, in a GoRouter route named `poolGame` at
/// `/games/pool/:relationshipId?session=…`. As Chess's `pumpChessStep`.
///
/// - [referee]: the fake server; the phone's storage holds [stored].
/// - [live]: the session's live events, for the test to fire.
/// - [step]: draws the screen for the reading, as the router will.
/// - [reduceMotion]: true by default.
/// - [settle]: false returns as soon as the step is drawn, so a test can
///   watch what it does frame by frame.
///
/// Returns after `pumpAndSettle` (the opening read has landed), or, with
/// [settle] false, once the step's first frame is drawn.
Future<void> pumpPoolStep(
  WidgetTester tester, {
  required FakePoolReferee referee,
  required Widget Function(PoolReading reading) step,
  ControlledLive? live,
  String sessionId = 's1',
  Size size = phone,
  Map<String, Object> stored = const {},
  bool reduceMotion = true,
  String? partnerName = 'Ama',
  bool settle = true,
}) async {
  final events = live ?? ControlledLive();
  useSurface(tester, size);
  addTearDown(events.close);
  addTearDown(referee.verifyAllUsed);
  final prefs = await testPrefs({GameCoachStore.key('pool'): true, ...stored});

  const path = '/games/pool/:relationshipId';
  final game = '/games/pool/$poolRelationship?session=$sessionId';
  final router = GoRouter(
    initialLocation: game,
    routes: [
      GoRoute(
        path: path,
        name: 'poolGame',
        builder: (context, state) {
          final session = state.uri.queryParameters['session'];
          if (session == null) return const Text('no session');
          return _StepHost(
            key: ValueKey(session),
            sessionId: session,
            step: step,
          );
        },
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...poolOverrides(
          referee: referee,
          prefs: prefs,
          partnerName: partnerName,
        ),
        events.override,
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
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  if (settle) {
    await tester.pumpAndSettle();
    return;
  }
  for (
    var i = 0;
    i < 10 && find.text(poolHostLoading).evaluate().isNotEmpty;
    i++
  ) {
    await tester.pump();
  }
}

/// The scope the host's screens read through.
ProviderContainer poolHostContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// The play screen as the router draws it on [reading]: the shot simulated
/// on the test's own isolate ([poolSimulateHere]); [onEndingShown] when the
/// game is over and shown; [onWhy] for a foul's Why?.
Widget poolPlayStep(
  PoolReading reading, {
  String? partnerName = 'Ama',
  VoidCallback? onEndingShown,
  ValueChanged<String>? onWhy,
}) => PoolPlayScreen(
  reading: reading,
  partnerName: partnerName,
  simulate: poolSimulateHere,
  onEndingShown: onEndingShown,
  onWhy: onWhy,
);

/// The engine on the test's isolate: `Isolate.run` cannot be awaited in a
/// widget test's fake time (Task 12's ruling).
Future<PoolShot> poolSimulateHere(
  List<PoolBallAt> balls,
  PoolShotInput input,
) async => poolSimulate(balls: balls, input: input);

/// The gate, as the router holds it.
class _StepHost extends ConsumerWidget {
  const _StepHost({super.key, required this.sessionId, required this.step});

  final String sessionId;
  final Widget Function(PoolReading reading) step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = poolReadingProvider(sessionId);
    return GameSessionGate(
      sessionId: sessionId,
      reads: [read],
      signedIn: true,
      loading:
          (_) => const Scaffold(body: Center(child: Text(poolHostLoading))),
      signIn: (_) => const Scaffold(body: Center(child: Text('sign in'))),
      error:
          (_, retry, busy) =>
              const Scaffold(body: Center(child: Text(poolHostError))),
      builder: (context, gate) => gate.when(read, data: step),
    );
  }
}

// ---------------------------------------------------------------------------
// The real session router (Task 25).

/// The page under the game: its one button opens the game again.
const String poolRouterOpener = 'open the game';

/// What the stand-in for the landing page shows when it takes the game's
/// place.
const String poolLandingStandIn = 'opened:gameLanding:pool';

/// Where the game is opened: the app's own route, `poolGame` at
/// `/games/pool/:relationshipId`, the session in the query.
String poolRouteLocation(String? sessionId) =>
    '/games/pool/$poolRelationship'
    '${sessionId == null ? '' : '?session=$sessionId'}';

/// The real session router, [PoolGameScreen], on the app's route shape:
/// `poolGame` built exactly as `app_router.dart` builds it, a stand-in
/// `gameLanding` ([poolLandingStandIn]) and the hub's stand-in. As Chess's
/// `pumpChessRouter`. The game is pushed over a page whose one button
/// ([poolRouterOpener]) opens it; with [fromAPage] false it is the first
/// route. Returns after the opening read.
Future<void> pumpPoolRouter(
  WidgetTester tester, {
  required FakePoolReferee referee,
  required ControlledLive live,
  String? sessionId = 's1',
  bool fromAPage = true,
  Size size = phone,
  String? signedIn = poolMe,
  String? partnerName = 'Ama',
  Map<String, Object> stored = const {},
  bool accessibleNavigation = false,
  bool reduceMotion = true,
  double textScale = 1,
}) async {
  useSurface(tester, size);
  addTearDown(referee.verifyAllUsed);
  final prefs = await testPrefs({
    GameCoachStore.key('pool'): true,
    ...stored,
  });
  final game = poolRouteLocation(sessionId);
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
                  child: const Text(poolRouterOpener),
                ),
              ),
            ),
      ),
      GoRoute(
        path: '/games/pool/:relationshipId',
        name: 'poolGame',
        // As app_router.dart builds it.
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return PoolGameScreen(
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
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...poolOverrides(
          referee: referee,
          prefs: prefs,
          signedIn: signedIn,
          partnerName: partnerName,
        ),
        live.override,
      ],
      child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Roboto'),
        routerConfig: router,
        builder:
            (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: reduceMotion,
                accessibleNavigation: accessibleNavigation,
                textScaler: TextScaler.linear(textScale),
              ),
              child: app!,
            ),
      ),
    ),
  );
  if (fromAPage) {
    await tester.pumpAndSettle();
    await openPoolAgain(tester);
    return;
  }
  await tester.pump();
  await tester.pumpAndSettle();
}

/// Taps [poolRouterOpener]: the game opened (again) over the page, its
/// opening read landed.
Future<void> openPoolAgain(WidgetTester tester) async {
  await tester.tap(find.text(poolRouterOpener));
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

// ---------------------------------------------------------------------
// Every pool screen a player can reach, by name, through the real router
// (Task 29).
// ---------------------------------------------------------------------

/// One pool screen: the game the fake server holds (null: none), what the
/// phone keeps, what the server does before the screen reads, and what the
/// test does once it rests.
typedef PoolScreen =
    ({
      PoolFakeGame? Function() game,
      Map<String, Object> stored,
      void Function(FakePoolReferee referee)? arrange,
      Future<void> Function(WidgetTester tester, FakePoolReferee referee)?
      then,
    });

PoolScreen _screen(
  PoolFakeGame? Function() game, {
  Map<String, Object> stored = const {},
  void Function(FakePoolReferee referee)? arrange,
  Future<void> Function(WidgetTester tester, FakePoolReferee referee)? then,
}) => (game: game, stored: stored, arrange: arrange, then: then);

/// Groups at shot 4, solids mine, stripes Ama's, [turn]'s shot.
PoolFakeGame poolGroupsGame({String turn = poolMe}) => PoolFakeGame(
  sessionId: 's1',
  phase: 'groups',
  solidsId: poolMe,
  ballInHand: false,
  balls: const [
    PoolBallAt(poolCue, 0, -12000),
    PoolBallAt(1, -8000, 6000),
    PoolBallAt(3, -9000, 14000),
    PoolBallAt(9, 0, 0),
    PoolBallAt(10, 6000, 8000),
    PoolBallAt(8, 6000, 13000),
  ],
  shotNo: 4,
  turnId: turn,
);

/// My solids are all gone: I am on the 8.
PoolFakeGame poolOnEightGame() => PoolFakeGame(
  sessionId: 's1',
  phase: 'groups',
  solidsId: poolMe,
  ballInHand: false,
  balls: const [
    PoolBallAt(poolCue, 0, -12000),
    PoolBallAt(9, 6000, 0),
    PoolBallAt(8, -6000, 9000),
  ],
  shotNo: 20,
);

/// The table open, the 8 straight up the aim line from the cue ball.
PoolFakeGame poolEightAheadGame() => PoolFakeGame(
  sessionId: 's1',
  phase: 'open',
  ballInHand: false,
  balls: const [
    PoolBallAt(poolCue, 0, -12000),
    PoolBallAt(8, 0, 0),
    PoolBallAt(3, 8000, 8000),
  ],
  shotNo: 3,
);

PoolFakeGame _over(String reason, String? winner) => PoolFakeGame(
  sessionId: 's1',
  status: 'completed',
  phase: 'groups',
  solidsId: poolMe,
  ballInHand: false,
  balls: const [
    PoolBallAt(poolCue, 1500, -9000),
    PoolBallAt(10, -4000, 6000),
    PoolBallAt(13, 3000, 12000),
  ],
  shotNo: reason == 'shot_limit' ? 200 : 23,
  resultReason: reason,
  winnerId: winner,
);

/// A gentle shot straight up the table.
const PoolShotInput poolGentle = PoolShotInput(
  place: null,
  aimX: 0,
  aimY: 1000,
  power: 300,
  spinA: 0,
  spinB: 0,
);

/// Every pool screen a player can reach through the real router, by name.
/// One list, so a check meant for every screen cannot miss one.
Map<String, PoolScreen> poolScreens() => {
  'invitation': _screen(
    () => PoolFakeGame(sessionId: 's1', status: 'invited', turnId: null),
  ),
  'invitation_sent': _screen(
    () => PoolFakeGame(
      sessionId: 's1',
      status: 'invited',
      initiatorId: poolMe,
      breakerId: poolPartner,
      turnId: null,
    ),
  ),
  'play_break': _screen(() => PoolFakeGame(sessionId: 's1')),
  'play_my_shot': _screen(poolGroupsGame),
  'play_their_shot': _screen(() => poolGroupsGame(turn: poolPartner)),
  'play_crossed': _screen(poolEightAheadGame),
  'play_on_eight': _screen(poolOnEightGame),
  'play_on_eight_called': _screen(
    poolOnEightGame,
    stored: const {PoolPlayScreen.eightExplainedKey: true},
    then: (tester, referee) async {
      final view = find.byType(PoolTableView);
      tester.widget<PoolTableView>(view).onPocketTap!(4);
      await tester.pumpAndSettle();
    },
  ),
  'play_foul': _screen(
    () => poolGroupsGame(turn: poolPartner),
    arrange:
        (referee) => referee.partnerShoots(
          poolGentle,
          verdict: const PoolVerdict(
            fouls: ['scratch'],
            firstContact: 9,
            pocketed: [(0, 5)],
          ),
        ),
  ),
  'play_step_controls': _screen(
    poolGroupsGame,
    stored: const {'games.pool.step_controls': true},
  ),
  'result_won': _screen(() => _over('eight_ball', poolMe)),
  'result_lost': _screen(() => _over('eight_wrong_pocket', poolPartner)),
  'result_draw': _screen(() => _over('shot_limit', null)),
  'ended': _screen(
    () => PoolFakeGame(
      sessionId: 's1',
      status: 'abandoned',
      abandonReason: 'inactivity',
      phase: 'open',
      ballInHand: false,
      shotNo: 9,
    ),
  ),
  'ended_unplayed': _screen(
    () => PoolFakeGame(
      sessionId: 's1',
      status: 'abandoned',
      abandonReason: 'user_initiated',
      turnId: null,
    ),
  ),
  'not_found': _screen(() => null),
};

/// Pumps [screen] through the real router, as the first route, settled.
Future<FakePoolReferee> pumpPoolScreen(
  WidgetTester tester,
  PoolScreen screen, {
  Size size = phone,
  double textScale = 1,
  bool accessibleNavigation = false,
  bool reduceMotion = true,
}) async {
  final game = screen.game();
  final referee = FakePoolReferee(game: game);
  screen.arrange?.call(referee);
  final live = ControlledLive();
  addTearDown(live.close);
  await pumpPoolRouter(
    tester,
    referee: referee,
    live: live,
    fromAPage: false,
    size: size,
    stored: screen.stored,
    accessibleNavigation: accessibleNavigation,
    reduceMotion: reduceMotion,
    textScale: textScale,
  );
  await screen.then?.call(tester, referee);
  return referee;
}
