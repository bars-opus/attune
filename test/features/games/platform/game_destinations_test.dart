import 'dart:async';
import 'dart:io';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/features/games/paint_ball/models/paint_ball_models.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// What a pushed page received, channel by channel: the route's name, its
/// path parameters, its query parameters and its `extra`.
typedef _Opened =
    ({
      String name,
      Map<String, String> path,
      Map<String, String> query,
      Object? extra,
    });

/// What each destination opens, with a session (`s1`) and without, as the
/// chat's cards opened it before the routes moved into Games (written from
/// chat_screen.dart at 4656161e): the route, and which of the path, the query
/// and `extra` carries the relationship (`r1`) and the session. Every channel
/// is given whole, so a value in the wrong one fails. Null: nothing opens
/// (the page under is still in front).
const Map<ChatGameDestination, ({_Opened? withSession, _Opened? without})>
_opens = {
  ChatGameDestination.thisOrThat: (
    withSession: (
      name: 'thisOrThatSessionRouter',
      path: {},
      query: {},
      extra: 's1',
    ),
    without: (
      name: 'gameLanding',
      path: {'gameType': 'this_or_that'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.truthOrDare: (
    withSession: (
      name: 'truthOrDareSessionRouter',
      path: {},
      query: {},
      extra: 's1',
    ),
    without: (
      name: 'gameLanding',
      path: {'gameType': 'truth_or_dare'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.thirtySixQuestions: (
    withSession: (name: 'thirtySixSession', path: {}, query: {}, extra: 's1'),
    without: (
      name: 'gameLanding',
      path: {'gameType': '36_questions'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.snakesAndLadders: (
    withSession: (
      name: 'snakesGame',
      path: {'relationshipId': 'r1'},
      query: {'session': 's1'},
      extra: null,
    ),
    without: (
      name: 'gameLanding',
      path: {'gameType': 'snakes_and_ladders'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.wordHunt: (
    withSession: (
      name: 'wordHuntGame',
      path: {'relationshipId': 'r1'},
      query: {'session': 's1'},
      extra: null,
    ),
    without: (
      name: 'gameLanding',
      path: {'gameType': 'word_hunt'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.chess: (
    withSession: (
      name: 'chessGame',
      path: {'relationshipId': 'r1'},
      query: {'session': 's1'},
      extra: null,
    ),
    without: (
      name: 'gameLanding',
      path: {'gameType': 'chess'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.pool: (
    withSession: (
      name: 'poolGame',
      path: {'relationshipId': 'r1'},
      query: {'session': 's1'},
      extra: null,
    ),
    without: (
      name: 'gameLanding',
      path: {'gameType': 'pool'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.mirror: (
    withSession: (name: 'mirrorGame', path: {}, query: {}, extra: null),
    without: (name: 'mirrorGame', path: {}, query: {}, extra: null),
  ),
  ChatGameDestination.slidingScale: (
    withSession: (name: 'slidingScaleGame', path: {}, query: {}, extra: null),
    without: (name: 'slidingScaleGame', path: {}, query: {}, extra: null),
  ),
  ChatGameDestination.scenario: (
    withSession: (name: 'scenarioGame', path: {}, query: {}, extra: null),
    without: (name: 'scenarioGame', path: {}, query: {}, extra: null),
  ),
  ChatGameDestination.loveMap: (
    withSession: (name: 'loveMap', path: {}, query: {}, extra: null),
    without: (name: 'loveMap', path: {}, query: {}, extra: null),
  ),
  ChatGameDestination.paintBall: (
    withSession: (
      name: 'paintBallLobby',
      path: {'relationshipId': 'r1'},
      query: {},
      extra: null,
    ),
    without: (
      name: 'paintBallLobby',
      path: {'relationshipId': 'r1'},
      query: {},
      extra: null,
    ),
  ),
  ChatGameDestination.dotsAndBoxesPrototype: (
    withSession: (name: 'dotsBoxesPrototype', path: {}, query: {}, extra: null),
    without: (name: 'dotsBoxesPrototype', path: {}, query: {}, extra: null),
  ),
  ChatGameDestination.constellationPrototype: (
    withSession: (
      name: 'constellationPrototype',
      path: {},
      query: {},
      extra: null,
    ),
    without: (name: 'constellationPrototype', path: {}, query: {}, extra: null),
  ),
  ChatGameDestination.neverHaveIEver: (withSession: null, without: null),
};

/// The icon each game type had, recorded from the old picker sheet's
/// catalogue before the sheet was removed (phase 5, task 17).
const Map<String, IconData> _iconByType = {
  'this_or_that': Icons.compare_arrows_rounded,
  'truth_or_dare': Icons.casino_outlined,
  '36_questions': Icons.favorite_border_rounded,
  'mirror': Icons.psychology_outlined,
  'sliding_scale': Icons.tune_rounded,
  'scenario': Icons.alt_route_rounded,
  'love_map': Icons.explore_outlined,
  'paint_ball': Icons.sports_esports_outlined,
  'snakes_and_ladders': Icons.casino_outlined,
  'word_hunt': Icons.grid_on_outlined,
  'chess': Icons.castle_outlined,
  'pool': Icons.circle_outlined,
};

/// [opened]'s channels, each named: how a stand-in shows what it received.
String _channels(_Opened opened) =>
    'path=${opened.path};query=${opened.query};extra=${opened.extra}';

/// A stand-in for a route [openGameRoute] pushes: `opened:<name>:` and what
/// it received, by channel (see [_channels]).
GoRoute _standIn(String name, String path) => GoRoute(
  path: path,
  name: name,
  builder: (context, state) {
    final received = _channels((
      name: name,
      path: state.pathParameters,
      query: state.uri.queryParameters,
      extra: state.extra,
    ));
    return Scaffold(body: Center(child: Text('opened:$name:$received')));
  },
);

/// The page in front, as the router holds it: its route's name and what it
/// was pushed with, by channel. Read for every route, the shared stand-ins of
/// route_recorder.dart (which merge their details into one string) included.
_Opened? _front(BuildContext context) {
  final top = GoRouter.of(context).routerDelegate.currentConfiguration.last;
  if (top is! ImperativeRouteMatch) return null;
  final pushed = top.matches;
  return (
    name: (top.route as GoRoute).name!,
    path: pushed.pathParameters,
    query: pushed.uri.queryParameters,
    extra: pushed.extra,
  );
}

/// What the Paint Ball lobby's stand-in shows, opened for `r1`.
const String _lobbyForR1 =
    'opened:paintBallLobby:path={relationshipId: r1};query={};extra=null';

/// Paint Ball's lobby, stood in: it shows what it received, by channel, and
/// closes with the exit it is told.
GoRoute _paintBallLobby() => GoRoute(
  path: '/stand-in/paint-ball/lobby/:relationshipId',
  name: 'paintBallLobby',
  builder:
      (context, state) => Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'opened:paintBallLobby:${_channels((name: 'paintBallLobby', path: state.pathParameters, query: state.uri.queryParameters, extra: state.extra))}',
            ),
            TextButton(
              onPressed: () => context.pop(PaintBallExitAction.openGames),
              child: const Text('exit:games'),
            ),
            TextButton(
              onPressed: () => context.pop(PaintBallExitAction.playAgain),
              child: const Text('exit:again'),
            ),
            TextButton(
              onPressed: () => context.pop(PaintBallExitAction.backToChat),
              child: const Text('exit:chat'),
            ),
          ],
        ),
      ),
);

final List<RouteBase> _routes = [
  _standIn('truthOrDareSessionRouter', '/stand-in/truth-or-dare-session'),
  _standIn('thirtySixSession', '/stand-in/thirty-six-session'),
  _standIn('snakesGame', '/stand-in/snakes/:relationshipId'),
  _standIn('wordHuntGame', '/stand-in/word-hunt/:relationshipId'),
  _standIn('chessGame', '/stand-in/chess/:relationshipId'),
  _standIn('poolGame', '/stand-in/pool/:relationshipId'),
  _standIn('mirrorGame', '/stand-in/mirror'),
  _standIn('slidingScaleGame', '/stand-in/sliding-scale'),
  _standIn('scenarioGame', '/stand-in/scenario'),
  _standIn('loveMap', '/stand-in/love-map'),
  _standIn('dotsBoxesPrototype', '/stand-in/dots-and-boxes'),
  _standIn('constellationPrototype', '/stand-in/constellation'),
  _paintBallLobby(),
];

/// Hosts a home page with every route [openGameRoute] pushes stood in, and
/// answers the home page's context.
Future<BuildContext> _pumpHome(WidgetTester tester) async {
  useSurface(tester, phone);
  late BuildContext home;
  await tester.pumpWidget(
    gameRouterHost(
      home: Builder(
        builder: (context) {
          home = context;
          return const Scaffold(body: Center(child: Text('home')));
        },
      ),
      prefs: await testPrefs(),
      routes: _routes,
    ),
  );
  await tester.pump();
  return home;
}

/// The route names of the router's pages, bottom first.
List<String?> _pages(BuildContext context) => [
  for (final match
      in GoRouter.of(context).routerDelegate.currentConfiguration.matches)
    switch (match.route) {
      GoRoute(:final name) => name,
      _ => null,
    },
];

void main() {
  test('every destination is in the table below', () {
    expect(ChatGameDestination.values, isNotEmpty);
    expect(_opens.keys.toSet(), ChatGameDestination.values.toSet());
  });

  testWidgets('every destination opens what it opened before, with a '
      'session and without', (tester) async {
    expect(ChatGameDestination.values, isNotEmpty);
    for (final destination in ChatGameDestination.values) {
      final row = _opens[destination]!;
      for (final sessionId in <String?>['s1', null]) {
        for (final autoAccept in [false, true]) {
          final home = await _pumpHome(tester);
          unawaited(
            openGameRoute(
              home,
              destination,
              relationshipId: 'r1',
              sessionId: sessionId,
              autoAccept: autoAccept,
            ),
          );
          await tester.pumpAndSettle();

          final why =
              '$destination, session $sessionId, autoAccept $autoAccept';
          expect(tester.takeException(), isNull, reason: why);
          final expected = sessionId == null ? row.without : row.withSession;
          if (expected == null) {
            expect(find.textContaining('opened:'), findsNothing, reason: why);
            expect(_front(home), isNull, reason: why);
            // Positive control: the page under is still in front.
            expect(find.text('home'), findsOneWidget, reason: why);
          } else {
            final front = _front(home);
            expect(front?.name, expected.name, reason: why);
            expect(front?.path, expected.path, reason: why);
            expect(front?.query, expected.query, reason: why);
            expect(front?.extra, expected.extra, reason: why);
            // The page was built: one stand-in, the expected one.
            expect(
              find.textContaining('opened:${expected.name}:'),
              findsOneWidget,
              reason: why,
            );
            expect(find.textContaining('opened:'), findsOneWidget, reason: why);
            // A stand-in of this file shows what it received, by channel.
            if (_routes.any(
              (route) => route is GoRoute && route.name == expected.name,
            )) {
              expect(
                find.text('opened:${expected.name}:${_channels(expected)}'),
                findsOneWidget,
                reason: why,
              );
            }
          }
          // A fresh router for the next row.
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
  });

  test('chess goes to its destination and back', () {
    expect(chatGameDestinationForType('chess'), ChatGameDestination.chess);
    expect(chatGameTypeForDestination(ChatGameDestination.chess), 'chess');
  });

  test('pool goes to its destination and back', () {
    expect(chatGameDestinationForType('pool'), ChatGameDestination.pool);
    expect(chatGameTypeForDestination(ChatGameDestination.pool), 'pool');
  });

  test('every game type has the icon it had', () {

    final types = [
      for (final destination in ChatGameDestination.values)
        if (chatGameTypeForDestination(destination) case final type?) type,
    ];
    expect(types, isNotEmpty);
    expect(types.toSet(), _iconByType.keys.toSet());
    for (final type in types) {
      expect(chatGameIconForType(type), _iconByType[type], reason: type);
    }
    expect(chatGameIconForType('never_have_i_ever'), isNull);
    expect(chatGameIconForType('unknown_game'), isNull);
  });

  group('Paint Ball\'s exits', () {
    testWidgets('Paint Ball\'s "games" exit opens the hub', (tester) async {
      final home = await _pumpHome(tester);
      unawaited(
        openGameRoute(
          home,
          ChatGameDestination.paintBall,
          relationshipId: 'r1',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_lobbyForR1), findsOneWidget);

      await tester.tap(find.text('exit:games'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      expect(_pages(home), [null, 'gamesHub']);
      // Positive control above: the hub is in front. The old picker sheet
      // is not opened over it.
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('Paint Ball\'s "games" exit, opened from the hub, stays on '
        'the hub: one hub, not two', (tester) async {
      final home = await _pumpHome(tester);
      unawaited(home.pushNamed('gamesHub'));
      await tester.pumpAndSettle();
      final hub = tester.element(find.text('opened:gamesHub:'));
      unawaited(
        openGameRoute(hub, ChatGameDestination.paintBall, relationshipId: 'r1'),
      );
      await tester.pumpAndSettle();
      expect(_pages(home), [null, 'gamesHub', 'paintBallLobby']);

      await tester.tap(find.text('exit:games'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      expect(_pages(home), [null, 'gamesHub']);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('Paint Ball\'s "play again" exit opens the lobby again', (
      tester,
    ) async {
      final home = await _pumpHome(tester);
      unawaited(
        openGameRoute(
          home,
          ChatGameDestination.paintBall,
          relationshipId: 'r1',
        ),
      );
      await tester.pumpAndSettle();
      expect(_pages(home), [null, 'paintBallLobby']);

      await tester.tap(find.text('exit:again'));
      await tester.pumpAndSettle();

      // The lobby closed and opened again: one lobby, over home.
      expect(tester.takeException(), isNull);
      expect(find.text(_lobbyForR1), findsOneWidget);
      expect(_pages(home), [null, 'paintBallLobby']);

      // Back to the chat from the second lobby: home, and nothing else opens.
      await tester.tap(find.text('exit:chat'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(_pages(home), [null]);
    });
  });

  test('Games does not import the chat screen', () {
    final files =
        Directory('lib/features/games')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .toList();
    expect(files, isNotEmpty);
    final importers = [
      for (final file in files)
        if (file.readAsStringSync().contains(
          'features/chat/presentation/screens/chat_screen.dart',
        ))
          file.path,
    ];
    expect(importers, isEmpty);

    // Control: the scan reads the import it is meant to find.
    final opener = files.singleWhere(
      (file) => file.path.endsWith('legacy/legacy_game_opener.dart'),
    );
    expect(
      opener.readAsStringSync(),
      contains(
        "import 'package:attune/features/games/platform/game_destinations.dart';",
      ),
    );

    // The routes' own file reaches neither the old sheet nor the invites.
    final destinations =
        File(
          'lib/features/games/platform/game_destinations.dart',
        ).readAsStringSync();
    expect(destinations, contains('Future<void> openGameRoute('));
    expect(destinations, isNot(contains('chat_games_sheet.dart')));
    expect(destinations, isNot(contains('features/games/invites/')));
  });

  test('the chat screen ends at its month list and opens no sheet', () {
    final chat =
        File(
          'lib/features/chat/presentation/screens/chat_screen.dart',
        ).readAsStringSync();
    // (The file used to end at its month list; that went with the header
    // drawer, owner 2026-12-09. The checks below are what matter.)
    expect(chat, isNot(contains('showChatGamesPicker')));
    expect(chat, isNot(contains('ChatGamesSheet')));
    expect(chat, isNot(contains('Future<void> openGameRoute')));
    // Positive control: the card's tap still routes by the moved names.
    expect(chat, contains('openGameRoute('));
    expect(chat, contains('chatGameDestinationForType('));
    expect(
      chat,
      contains(
        "import 'package:attune/features/games/platform/game_destinations.dart';",
      ),
    );
  });
  group('the old hubs and lobbies are gone (Task 18)', () {
    /// The six routes removed, and the strings a pusher would name each by.
    const removed = [
      'thisOrThatGamesHub',
      'thisOrThatToneSelector',
      'customQuestionList',
      'customQuestionCreate',
      'truthOrDareGame',
      'truthOrDareToneSelector',
      'truthReveal',
      'dareReveal',
    ];

    Map<String, String> registered() {
      final router = createAppRouter(RoutingNotifier());
      addTearDown(router.dispose);
      return _namedPaths(router.configuration.routes);
    }

    List<File> dartFilesUnder(String root) {
      final files =
          Directory(root)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))
              .toList();
      expect(files, isNotEmpty, reason: root);
      return files;
    }

    test('onboarding\'s way into This or That is its landing page', () {
      // Review Focus 9.
      final source =
          File(
            'lib/features/onboarding/presentation/screens/ask2_flow.dart',
          ).readAsStringSync();
      final line = source
          .split('\n')
          .where((line) => line.contains('onThisOrThat:'))
          .toList();
      expect(line, hasLength(1));
      expect(line.single, contains("pushNamed('gameLanding'"));
      expect(line.single, contains("'gameType': 'this_or_that'"));
      expect(source, isNot(contains('thisOrThatGamesHub')));
      // The control: the Love Map line beside it is the line it was.
      expect(
        source,
        contains('onLoveMap: () => context.push(RouteNames.loveMap),'),
      );
    });

    test('no pusher is left for a removed route', () {
      // Review Focus 10. A route name quoted, a RouteNames member, or the
      // route's path quoted. (The GameDefinition variable truthOrDareGame
      // is not a route name, so the bare word is not looked for.)
      final files = dartFilesUnder('lib');
      final found = <String>[];
      var sawALiveRoute = false;
      for (final file in files) {
        final source = file.readAsStringSync();
        if (source.contains("'thisOrThatSessionRouter'")) {
          sawALiveRoute = true;
        }
        for (final name in removed) {
          for (final needle in [
            "'$name'",
            'RouteNames.$name',
            "'/$name'",
          ]) {
            if (source.contains(needle)) found.add('${file.path}: $needle');
          }
        }
      }
      // The control: the scan finds a route that stays, quoted.
      expect(sawALiveRoute, isTrue);
      expect(found, isEmpty);
      // And the router registers none of them.
      final routes = registered();
      expect(routes, isNotEmpty);
      for (final name in removed) {
        expect(routes.containsKey(name), isFalse, reason: name);
      }
    });

    test('the doors that stay are still registered', () {
      final routes = registered();
      for (final name in [
        // The six older 36 Questions doors, its entry and This or That's
        // own question lists. (Truth or Dare's two reveals went with the
        // envelope game, 2026-12-13.)
        'thirtySixChapterInvitation',
        'thirtySixChapterIntroduction',
        'thirtySixQuestion',
        'thirtySixChapterCompletion',
        'thirtySixWaiting',
        'thirtySixReveal',
        'thirtySixQuestions',
        'thisOrThatCustomList',
        'thisOrThatCustomCreate',
      ]) {
        expect(routes.containsKey(name), isTrue, reason: name);
      }
    });

    test('every route openGameRoute pushes is still registered', () {
      final source =
          File(
            'lib/features/games/platform/game_destinations.dart',
          ).readAsStringSync();
      final pushed = {
        for (final match in RegExp(
          r"pushNamed(?:<\w+>)?\(\s*'([A-Za-z]+)'",
        ).allMatches(source))
          match.group(1)!,
      };
      expect(
        pushed,
        containsAll([
          'gamesHub',
          'gameLanding',
          'thisOrThatSessionRouter',
          'truthOrDareSessionRouter',
          'thirtySixSession',
          'snakesGame',
          'wordHuntGame',
          'chessGame',
          'poolGame',
          'mirrorGame',

          'slidingScaleGame',
          'scenarioGame',
          'loveMap',
          'dotsBoxesPrototype',
          'constellationPrototype',
          'paintBallLobby',
        ]),
      );
      final routes = registered();
      for (final name in pushed) {
        expect(routes.containsKey(name), isTrue, reason: name);
      }
    });

    test('the old 36 Questions push still has its door', () {
      // Review Focus 10: a push sent before this release still opens.
      final source =
          File(
            'lib/core/notifications/config/notification_config.dart',
          ).readAsStringSync();
      final start = source.indexOf("case 'thirty_six_question_invite':");
      expect(start, isNonNegative);
      final end = source.indexOf('return;', start);
      expect(end, greaterThan(start));
      expect(
        source.substring(start, end),
        contains('RouteNames.thirtySixChapterInvitation'),
      );
      final routes = registered();
      expect(
        routes['thirtySixChapterInvitation'],
        RouteNames.thirtySixChapterInvitation,
      );
    });

    test('no This or That or Truth or Dare screen replaces a page '
        'imperatively', () {
      // An imperative replace on a GoRouter page throws ("A page-based route
      // cannot be completed using imperative api") after the game was
      // created. The session routers are reached by name instead.
      final replace = RegExp(
        r'Navigator\s*\.\s*(?:of\([^)]*\)\s*\.\s*)?pushReplacement\(|'
        r'navigator\s*\.\s*pushReplacement\(',
      );
      // No replace stays: This or That's round recaps, the one pageless
      // route a router replaced, went with all at once (2026-12-13).
      const allowed = <String, String>{};
      final found = <String>[];
      final used = <String>{};
      var byName = 0;
      for (final root in [
        'lib/features/games/this_or_that',
        'lib/features/games/truth_or_dare',
      ]) {
        for (final file in dartFilesUnder(root)) {
          final name = file.uri.pathSegments.last;
          final lines = file.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            final line = lines[i].trim();
            if (line.contains("pushReplacementNamed('thisOrThatSession") ||
                line.contains("pushReplacementNamed('truthOrDareSession")) {
              byName++;
            }
            if (!replace.hasMatch(line)) continue;
            if (allowed[name] == line) {
              used.add(name);
            } else {
              found.add('${file.path}:${i + 1}: $line');
            }
          }
        }
      }
      // The control: the routers' own replaces, by name, are read.
      expect(byName, greaterThanOrEqualTo(2));
      expect(found, isEmpty);
      // The allowance still stands for a line.
      expect(used, allowed.keys.toSet());
    });
  });
}

Map<String, String> _namedPaths(List<RouteBase> routes) => {
  for (final route in routes) ...{
    if (route is GoRoute && route.name != null) route.name!: route.path,
    ..._namedPaths(route.routes),
  },
};
