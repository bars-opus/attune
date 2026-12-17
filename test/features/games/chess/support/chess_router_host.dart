import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_game_screen.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import 'chess_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The page under the game: its one button opens the game again.
const String chessRouterOpener = 'open the game';

/// What the stand-in for the landing page shows when it takes the game's
/// place.
const String chessLandingStandIn = 'opened:gameLanding:chess';

/// Where the game is opened: the app's own route, `chessGame` at
/// `/games/chess/:relationshipId`, the session in the query.
String chessRouteLocation(String? sessionId) =>
    '/games/chess/$chessRelationship'
    '${sessionId == null ? '' : '?session=$sessionId'}';

/// The real session router, [ChessGameScreen], on the app's route shape:
/// `chessGame` built exactly as `app_router.dart` builds it, a stand-in
/// `gameLanding` ([chessLandingStandIn]), and the hub's stand-in. As
/// Snakes' `pumpSnakesRouter`.
///
/// - [overrides]: the game's, from `chessOverrides(gateway: …)`.
/// - [live]: the session's live events (lesson 4): the test fires them.
/// - The game is pushed over a page whose one button ([chessRouterOpener])
///   opens it; with [fromAPage] false it is the first route.
/// - [landing]: the real landing page (`GameLandingPage`) in the
///   `gameLanding` route, opened first; the game is opened from it. The
///   overrides must then answer its reads (`chessLandingOverrides` less the
///   live stream).
///
/// Returns after the gate's first frame and the opening read.
Future<void> pumpChessRouter(
  WidgetTester tester, {
  required List<Override> overrides,
  required ControlledLive live,
  String? sessionId = 's1',
  bool fromAPage = true,
  Size size = phone,
  bool reduceMotion = true,
  bool landing = false,
}) async {
  useSurface(tester, size);
  // The first game's tutorial already seen: it sits over the body.
  final prefs = await testPrefs({GameCoachStore.key('chess'): true});
  final game = chessRouteLocation(sessionId);
  final router = GoRouter(
    initialLocation: landing ? '/games/play/chess' : (fromAPage ? '/' : game),
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push(game),
                  child: const Text(chessRouterOpener),
                ),
              ),
            ),
      ),
      GoRoute(
        path: '/games/chess/:relationshipId',
        name: 'chessGame',
        // As app_router.dart builds it.
        builder: (context, state) {
          final relationshipId = state.pathParameters['relationshipId']!;
          return ChessGameScreen(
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
            (context, state) =>
                landing
                    ? GameLandingPage(
                      gameType: state.pathParameters['gameType']!,
                    )
                    : Scaffold(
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
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...overrides,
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
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: reduceMotion),
              child: app!,
            ),
      ),
    ),
  );
  if (fromAPage && !landing) {
    await tester.pumpAndSettle();
    await openChessAgain(tester);
    return;
  }
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  await tester.pumpAndSettle();
}

/// Taps [chessRouterOpener]: the game opened (again) over the page, its
/// opening read landed.
Future<void> openChessAgain(WidgetTester tester) async {
  await tester.tap(find.text(chessRouterOpener));
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

/// The scope the router reads through: reachable after its route has gone.
ProviderContainer chessRouterContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// Passes every call through to the fake. The next getState can be held
/// ([state]) or failed ([stateFails]) on its own, whatever other calls come
/// first; [onCall] runs before each call reaches the fake (the partner
/// acting on the server just before it).
class ChessPassThrough implements ChessGateway {
  ChessPassThrough(this.inner);

  final FakeChessGateway inner;

  /// The next getState is acted on, and answered when this completes.
  Completer<void>? state;

  /// The next getState throws this, and the server reads nothing.
  Object? stateFails;

  /// Runs before each call, with its name.
  void Function(String name)? onCall;

  @override
  Future<ChessSession> getState(String sessionId) async {
    onCall?.call('getState');
    final failure = stateFails;
    stateFails = null;
    if (failure != null) {
      // Counted as a read, as the fake's own failNext would be.
      inner.failNext(failure);
    }
    final held = state;
    state = null;
    final reply = inner.getState(sessionId);
    if (held != null) await held.future;
    return reply;
  }

  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) {
    onCall?.call('sendMove');
    return inner.sendMove(sessionId: sessionId, ply: ply, uci: uci);
  }

  @override
  Future<void> acceptSession(String sessionId) {
    onCall?.call('acceptSession');
    return inner.acceptSession(sessionId);
  }

  @override
  Future<void> answerDraw(String sessionId, {required bool accept}) {
    onCall?.call('answerDraw');
    return inner.answerDraw(sessionId, accept: accept);
  }

  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) {
    onCall?.call('createSession');
    return inner.createSession(
      relationshipId: relationshipId,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<void> endSession(String sessionId, {required String whileStatus}) {
    onCall?.call('endSession');
    return inner.endSession(sessionId, whileStatus: whileStatus);
  }

  @override
  Future<ChessSession?> getActiveSession(String relationshipId) {
    onCall?.call('getActiveSession');
    return inner.getActiveSession(relationshipId);
  }

  @override
  Future<void> offerDraw(String sessionId, {required int ply}) {
    onCall?.call('offerDraw');
    return inner.offerDraw(sessionId, ply: ply);
  }

  @override
  Future<void> resign(String sessionId) {
    onCall?.call('resign');
    return inner.resign(sessionId);
  }
}
