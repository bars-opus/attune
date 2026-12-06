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

/// The name of the hub's route in the app's router (a test holds the two
/// together).
@visibleForTesting
const String gamesHubRouteName = 'gamesHub';

/// "Back to games": the hub. Closes what is open over [context]'s route; when
/// a hub is anywhere under it, goes back to the nearest one (the same hub,
/// with what was between closed); otherwise the hub takes this route's place,
/// so Back from there leads to where the game was opened from. With no
/// GoRouter above: as [leaveGameScreen].
///
/// A page between the game and that hub that holds its own pop (a
/// `PopScope` that cannot pop, a `Form`'s included) is never popped through:
/// `popUntil` would ignore its hold. The hub then takes the game's place
/// instead, as when no hub is under it, and that page stays as it was --
/// replacing touches the game's own route alone, where going back would
/// leave a page that asked not to be left.
///
/// From a route that is not one of the router's pages (a page pushed with
/// the Navigator over a game), the hub cannot take its place without
/// replacing the page under it: it is left as [leaveGameScreen] leaves it.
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
  final matches = router.routerDelegate.currentConfiguration.matches;
  final page = route.settings;
  if (page is! Page<Object?> ||
      matches.isEmpty ||
      matches.last.pageKey != page.key) {
    leaveGameScreen(context);
    return;
  }
  if (_holdsItsPop(route)) return;
  _left[route] = true;
  final hub = gamesHubBelow(router);
  if (hub != null && !route.isFirst) {
    final between = {
      for (final match in matches.sublist(
        matches.indexWhere((match) => match.pageKey == hub) + 1,
        matches.length - 1,
      ))
        match.pageKey,
    };
    if (!_anyHoldsItsPop(Navigator.of(context), between)) {
      Navigator.of(context).popUntil((other) {
        final settings = other.settings;
        return settings is Page<Object?> && settings.key == hub;
      });
      return;
    }
  }
  // Not awaited, and nothing waits on it: a replaced route's future never
  // completes (go_router 10.2.0 completes a push only on a pop).
  router.pushReplacementNamed(gamesHubRouteName);
}

/// The page key of the nearest hub under the router's top page, or null
/// when there is none.
@visibleForTesting
LocalKey? gamesHubBelow(GoRouter router) {
  final matches = router.routerDelegate.currentConfiguration.matches;
  for (var i = matches.length - 2; i >= 0; i--) {
    final route = matches[i].route;
    if (route is GoRoute && route.name == gamesHubRouteName) {
      return matches[i].pageKey;
    }
  }
  return null;
}

/// Whether a page of [navigator] keyed in [pages] holds its own pop. Read
/// from the widget that registers a hold with its route, `PopScope` (a
/// `Form` that cannot pop builds one): it already depends on its route, so
/// asking it for its route adds nothing. Pages kept off stage are still
/// built, and are read.
bool _anyHoldsItsPop(NavigatorState navigator, Set<LocalKey> pages) {
  if (pages.isEmpty) return false;
  var holds = false;
  void visit(Element element) {
    if (holds) return;
    final widget = element.widget;
    if (widget is PopScope) {
      final route = ModalRoute.of(element);
      final settings = route?.settings;
      if (settings is Page<Object?> &&
          pages.contains(settings.key) &&
          route!.popDisposition == RoutePopDisposition.doNotPop) {
        holds = true;
        return;
      }
    }
    element.visitChildElements(visit);
  }

  navigator.context.visitChildElements(visit);
  return holds;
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
