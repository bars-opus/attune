// A tapped game push, and the banner of one (platform phase 5, task 8).
//
// The push's data carries `type: 'game_turn'` (or an invitation's type),
// `session_id` and `relationship_id`, never the game's type: the tap reads
// it from the server, for whoever is signed in now.
import 'dart:async';

import 'package:attune/features/auth/providers/auth_provider.dart'
    show currentUserProvider;
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:attune/features/safety/presentation/safety_lock_controller.dart'
    show safetyLockProvider, shouldSuppressForegroundPush;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// What a tapped push needs to know of its game.
typedef GamePushSession = ({String gameType, String relationshipId});

/// Reads one session for whoever is signed in now. Null: no such game for this
/// account. Throws when the read fails. Overridden in tests.
final gamePushSessionReadProvider =
    Provider<Future<GamePushSession?> Function(String sessionId)>((ref) {
      return (sessionId) async {
        final row =
            await ref
                .read(supabaseClientProvider)
                .from('game_sessions')
                .select('game_type, relationship_id')
                .eq('id', sessionId)
                .maybeSingle();
        if (row == null) return null;
        final gameType = row['game_type'];
        final relationshipId = row['relationship_id'];
        if (gameType is! String || relationshipId is! String) return null;
        return (gameType: gameType, relationshipId: relationshipId);
      };
    });

/// Tells the server that the signed-in account has this finished game's
/// result on screen, so its pending "Your game has finished" push is
/// cancelled (`game_result_seen`, 20261201100070). The server does nothing
/// for a game that is not completed or not this account's. Throws when the
/// call fails: the caller ignores it, and the push is sent. Overridden in
/// tests.
final gameResultSeenProvider =
    Provider<Future<void> Function(String sessionId)>((ref) {
      return (sessionId) async {
        await ref
            .read(supabaseClientProvider)
            .rpc('game_result_seen', params: {'p_session_id': sessionId});
      };
    });

/// The session routes that carry their session in `extra`.
const Set<String> _sessionInExtra = {
  'thisOrThatSessionRouter',
  'truthOrDareSessionRouter',
  'thirtySixSession',
};

/// The session routes that carry their session in `?session=`.
const Set<String> _sessionInQuery = {
  'snakesGame',
  'wordHuntGame',
  'chessGame',
  'poolGame',
};

/// The name of the hub's route in the app's router.
const String _gamesHub = 'gamesHub';

/// The session of the game page on top of [router], or null when the top page
/// is not a game's session route (or was opened with no session).
///
/// Read from the router's TOP page: a pushed page is an
/// [ImperativeRouteMatch] whose own match list carries its `extra` and `uri`.
/// GoRouter 10 leaves the outer `uri` on the last `go`, so it is never read
/// for a pushed page.
String? gameSessionInFront(GoRouter router) {
  final configuration = router.routerDelegate.currentConfiguration;
  if (configuration.isEmpty) return null;
  final top = configuration.last;
  final route = top.route;
  if (route is! GoRoute) return null;
  final page = top is ImperativeRouteMatch ? top.matches : configuration;
  if (_sessionInExtra.contains(route.name)) {
    final extra = page.extra;
    return extra is String && extra.isNotEmpty ? extra : null;
  }
  if (_sessionInQuery.contains(route.name)) {
    final session = page.uri.queryParameters['session'];
    return session == null || session.isEmpty ? null : session;
  }
  return null;
}

/// A "Your move" push about the game on screen: its banner is not shown.
bool gamePushIsForGameInFront(Map<String, dynamic>? data, GoRouter router) {
  if (data?['type'] != 'game_turn') return false;
  final sessionId = data!['session_id'];
  if (sessionId is! String || sessionId.isEmpty) return false;
  return gameSessionInFront(router) == sessionId;
}

/// A tapped game push. Opens that game, once; the hub when the game cannot be
/// told. Never throws.
///
/// The game is pushed over whatever is open, as a chat push is. It is opened
/// with the router's own navigator context (mounted as long as the router
/// is), so the page the tap came from may close while the game is open.
///
/// Nothing opens, the hub included, while the Safety lock's rule says nothing
/// may be shown (quick exit's decoy in front, the lock not open) or nobody is
/// signed in: asked before the read and again after it, since quick exit or a
/// sign-out can arrive while the read is in flight.
Future<void> openGameFromPush(
  BuildContext context,
  Map<String, dynamic>? data,
) async {
  try {
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    if (_nothingMayShow(container, router)) return;
    final sessionId = data?['session_id'];
    if (sessionId is! String || sessionId.isEmpty) {
      _openHub(container, router);
      return;
    }
    if (gameSessionInFront(router) == sessionId) return;

    final read = container.read(gamePushSessionReadProvider);
    GamePushSession? session;
    try {
      session = await read(sessionId);
    } catch (error) {
      debugPrint('[games] push tap read: ${error.runtimeType}');
      session = null;
    }
    if (!context.mounted) return;
    if (_nothingMayShow(container, router)) return;

    final destination =
        session == null ? null : chatGameDestinationForType(session.gameType);
    if (session == null || destination == null) {
      _openHub(container, router);
      return;
    }
    // Opened while the read was in flight: not a second copy.
    if (gameSessionInFront(router) == sessionId) return;

    final navigatorContext =
        router.routerDelegate.navigatorKey.currentContext ?? context;
    unawaited(
      openGameRoute(
        navigatorContext,
        destination,
        relationshipId: session.relationshipId,
        sessionId: sessionId,
      ).catchError((Object error) {
        debugPrint('[games] push tap open: ${error.runtimeType}');
        _openHub(container, router);
      }),
    );
  } catch (error) {
    debugPrint('[games] push tap: ${error.runtimeType}');
  }
}

/// True when a tap may open nothing: nobody is signed in, or the Safety
/// lock's own banner rule says no content may be shown -- the lock is not
/// open, or quick exit's decoy is in front. The decoy is reached by `go`, so
/// it is the outer location; the top page's location is asked too, so a page
/// over the decoy cannot hide it. Fails closed: an error answers true.
bool _nothingMayShow(ProviderContainer container, GoRouter router) {
  try {
    if (container.read(currentUserProvider) == null) return true;
    final lock = container.read(safetyLockProvider);
    final configuration = router.routerDelegate.currentConfiguration;
    final top = configuration.isEmpty ? null : configuration.last;
    final topPath =
        top is ImperativeRouteMatch
            ? top.matches.uri.path
            : configuration.uri.path;
    return shouldSuppressForegroundPush(lock, configuration.uri.path) ||
        shouldSuppressForegroundPush(lock, topPath);
  } catch (error) {
    debugPrint('[games] push tap guard: ${error.runtimeType}');
    return true;
  }
}

/// The hub, pushed over what is open; nothing when it is in front already, or
/// when nothing may be shown ([_nothingMayShow]).
void _openHub(ProviderContainer container, GoRouter router) {
  try {
    if (_nothingMayShow(container, router)) return;
    final configuration = router.routerDelegate.currentConfiguration;
    if (configuration.isNotEmpty) {
      if (configuration.last.route case GoRoute(name: _gamesHub)) return;
    }
    unawaited(
      router.pushNamed<Object?>(_gamesHub).catchError((Object error) {
        debugPrint('[games] push tap hub: ${error.runtimeType}');
        return null;
      }),
    );
  } catch (error) {
    debugPrint('[games] push tap hub: ${error.runtimeType}');
  }
}
