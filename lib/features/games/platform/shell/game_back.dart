import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Where a game opened with nothing behind it leads. Equal to RouteNames.home;
/// Games does not import the router (a test holds the two together).
const String gamesHomeLocation = '/home';

/// The routes already left by [leaveGameScreen] or [backToGames]: a second
/// tap in the same frame finds its route here and does nothing, never a
/// second pop (of the page under) or a replace after the pop.
final Expando<bool> _left = Expando<bool>('left by a back control');

/// The header's arrow, and every "leave this screen" that is not Back to games.
/// Closes what is open over [context]'s route, then pops that route. When it is
/// the first route, the app's home takes its place instead. Decided from the
/// route, with nothing awaited: a sheet closing is never taken for "went back".
/// With no GoRouter above (a plain test host) and nothing to pop: nothing.
///
/// A route that holds its own pop (a `PopScope` that cannot pop: Word
/// Hunt's hunt, whose leaving is Stop looking's question) is told it was
/// asked, as `maybePop` told it, and is not left.
void leaveGameScreen(BuildContext context) {
  final route = _routeToLeave(context);
  if (route == null) return;
  final router = GoRouter.maybeOf(context);
  if (route.isFirst && router == null) return;
  closeRoutesAbove(context);
  if (_holdsItsPop(route)) return;
  _left[route] = true;
  if (route.isFirst) {
    router!.go(gamesHomeLocation);
    return;
  }
  Navigator.of(context).pop();
}

/// "Back to games": the hub. Closes what is open over [context]'s route; when
/// the hub is the page directly under it, pops to it; otherwise the hub takes
/// this route's place, so Back from there leads to where the game was opened
/// from. With no GoRouter above: as [leaveGameScreen].
void backToGames(BuildContext context) {
  final router = context.mounted ? GoRouter.maybeOf(context) : null;
  if (router == null) {
    leaveGameScreen(context);
    return;
  }
  final route = _routeToLeave(context);
  if (route == null) return;
  // Closed first: a page pushed over the game is popped from the router's
  // pages at once, so the router's top page is the game's own.
  closeRoutesAbove(context);
  if (_holdsItsPop(route)) return;
  _left[route] = true;
  if (!route.isFirst && gamesHubIsUnder(router)) {
    Navigator.of(context).pop();
    return;
  }
  // Not awaited, and nothing waits on it: a replaced route's future never
  // completes (go_router 10.2.0 completes a push only on a pop).
  router.pushReplacementNamed('gamesHub');
}

/// Whether the page directly under the router's top page is the hub.
@visibleForTesting
bool gamesHubIsUnder(GoRouter router) {
  final matches = router.routerDelegate.currentConfiguration.matches;
  if (matches.length < 2) return false;
  final under = matches[matches.length - 2].route;
  return under is GoRoute && under.name == 'gamesHub';
}

/// [context]'s route, while it is there to leave: null when the context
/// has gone, it has no route, or a back control has already left it.
ModalRoute<Object?>? _routeToLeave(BuildContext context) {
  if (!context.mounted) return null;
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive || _left[route] == true) return null;
  return route;
}

/// The route holds its own pop: told it was asked, as `maybePop` tells it.
bool _holdsItsPop(ModalRoute<Object?> route) {
  if (route.popDisposition != RoutePopDisposition.doNotPop) return false;
  route.onPopInvokedWithResult(false, null);
  return true;
}
