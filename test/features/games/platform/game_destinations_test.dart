import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/paint_ball/models/paint_ball_models.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// What each destination opens, with a session (`s1`) and without, as the
/// chat's cards opened it before the routes moved into Games. Null: nothing
/// opens (the page under is still in front).
const Map<ChatGameDestination, ({String? withSession, String? without})>
_opens = {
  ChatGameDestination.thisOrThat: (
    withSession: 'opened:thisOrThatSessionRouter:s1',
    without: 'opened:gameLanding:this_or_that',
  ),
  ChatGameDestination.truthOrDare: (
    withSession: 'opened:truthOrDareSessionRouter:s1',
    without: 'opened:gameLanding:truth_or_dare',
  ),
  ChatGameDestination.thirtySixQuestions: (
    withSession: 'opened:thirtySixSession:s1',
    without: 'opened:gameLanding:36_questions',
  ),
  ChatGameDestination.snakesAndLadders: (
    withSession: 'opened:snakesGame:r1:s1',
    without: 'opened:gameLanding:snakes_and_ladders',
  ),
  ChatGameDestination.wordHunt: (
    withSession: 'opened:wordHuntGame:r1:s1',
    without: 'opened:gameLanding:word_hunt',
  ),
  ChatGameDestination.mirror: (
    withSession: 'opened:mirrorGame:',
    without: 'opened:mirrorGame:',
  ),
  ChatGameDestination.slidingScale: (
    withSession: 'opened:slidingScaleGame:',
    without: 'opened:slidingScaleGame:',
  ),
  ChatGameDestination.scenario: (
    withSession: 'opened:scenarioGame:',
    without: 'opened:scenarioGame:',
  ),
  ChatGameDestination.loveMap: (
    withSession: 'opened:loveMap:',
    without: 'opened:loveMap:',
  ),
  ChatGameDestination.paintBall: (
    withSession: 'opened:paintBallLobby:r1',
    without: 'opened:paintBallLobby:r1',
  ),
  ChatGameDestination.dotsAndBoxesPrototype: (
    withSession: 'opened:dotsBoxesPrototype:',
    without: 'opened:dotsBoxesPrototype:',
  ),
  ChatGameDestination.constellationPrototype: (
    withSession: 'opened:constellationPrototype:',
    without: 'opened:constellationPrototype:',
  ),
  ChatGameDestination.neverHaveIEver: (withSession: null, without: null),
};

/// The icon each game type had, recorded from the old picker sheet's
/// catalogue (chat_games_sheet.dart's `_chatGameCategories`).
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
};

/// A stand-in for a route [openGameRoute] pushes: `opened:<name>:<detail>`,
/// the detail being the relationship, the `session` query and the extra,
/// those present, joined by `:`.
GoRoute _standIn(String name, String path) => GoRoute(
  path: path,
  name: name,
  builder: (context, state) {
    final detail = [
      state.pathParameters['relationshipId'],
      state.uri.queryParameters['session'],
      state.extra?.toString(),
    ].whereType<String>().where((part) => part.isNotEmpty).join(':');
    return Scaffold(body: Center(child: Text('opened:$name:$detail')));
  },
);

/// Paint Ball's lobby, stood in: it closes with the exit it is told.
GoRoute _paintBallLobby() => GoRoute(
  path: '/stand-in/paint-ball/lobby/:relationshipId',
  name: 'paintBallLobby',
  builder:
      (context, state) => Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'opened:paintBallLobby:${state.pathParameters['relationshipId']}',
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
            // Positive control: the page under is still in front.
            expect(find.text('home'), findsOneWidget, reason: why);
          } else {
            expect(find.text(expected), findsOneWidget, reason: why);
            expect(find.textContaining('opened:'), findsOneWidget, reason: why);
          }
          // A fresh router for the next row.
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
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
      expect(find.text('opened:paintBallLobby:r1'), findsOneWidget);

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
      expect(find.text('opened:paintBallLobby:r1'), findsOneWidget);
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
    expect(chat.trimRight(), endsWith("  'Dec',\n];"));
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
}
