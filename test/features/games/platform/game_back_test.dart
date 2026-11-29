import 'dart:async';
import 'dart:io';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_screen.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/demo_game.dart';
import 'support/game_alone_host.dart';
import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// The page under the game on [gameRouterHost]: its buttons open what is
/// pushed over it.
const String _under = 'the page under';
const String _openGame = 'open the game';
const String _openHub = 'open the hub';
const String _openLanding = 'open a landing page';
const String _gameTitle = 'The game';

/// The game's screen: the shell's header, and Back to games in the body.
class _Game extends StatelessWidget {
  const _Game();

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      theme: demoGame().theme,
      title: _gameTitle,
      body: Center(
        child: GamePrimaryButton(
          label: GameStrings.backToGames,
          onTap: () => backToGames(context),
        ),
      ),
    );
  }
}

final GoRoute _gameRoute = GoRoute(
  path: '/game',
  builder: (context, state) => const _Game(),
);

const String _holder = 'a page that holds its pop';

/// A page that cannot be popped: its PopScope holds, and counts each ask.
int _holderAsked = 0;
final GoRoute _holderRoute = GoRoute(
  path: '/holder',
  builder:
      (context, state) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) => _holderAsked++,
        child: const Scaffold(body: Center(child: Text(_holder))),
      ),
);

void main() {
  BuildContext gameContext(WidgetTester tester) =>
      tester.element(find.byType(GameScaffold));

  Finder header() => find.bySemanticsLabel(GameStrings.back);
  Finder backToGamesButton() =>
      find.widgetWithText(GamePrimaryButton, GameStrings.backToGames);

  /// A page under the game: gameRouterHost's '/', whose buttons push the
  /// game, the hub's stand-in and a landing page's stand-in.
  Future<void> pumpUnder(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: Builder(
          builder:
              (context) => Scaffold(
                body: Column(
                  children: [
                    const Text(_under),
                    TextButton(
                      onPressed: () => unawaited(context.push('/game')),
                      child: const Text(_openGame),
                    ),
                    TextButton(
                      onPressed: () => unawaited(context.pushNamed('gamesHub')),
                      child: const Text(_openHub),
                    ),
                    TextButton(
                      onPressed:
                          () => unawaited(
                            context.pushNamed(
                              'gameLanding',
                              pathParameters: {'gameType': 'demo'},
                            ),
                          ),
                      child: const Text(_openLanding),
                    ),
                  ],
                ),
              ),
        ),
        prefs: await testPrefs(),
        routes: [_gameRoute, _holderRoute],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pushGameOver(WidgetTester tester, BuildContext from) async {
    unawaited(from.push('/game'));
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsOneWidget);
  }

  Future<GoRouter> pumpAlone(WidgetTester tester) async {
    useSurface(tester, phone);
    final router = await pumpGameAlone(
      tester,
      game: _gameRoute,
      location: '/game',
      prefs: await testPrefs(),
    );
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsOneWidget);
    // Nothing under it.
    expect(routerPages(router), 1);
    expect(ModalRoute.of(gameContext(tester))!.isFirst, isTrue);
    return router;
  }

  test('the home location is the router\'s', () {
    expect(gamesHomeLocation, RouteNames.home);
  });

  test('the hub\'s route name is the router\'s', () {
    final router = File('lib/app/routing/app_router.dart').readAsStringSync();
    // The control: the hub's route is where it is looked for.
    expect(router, contains('path: RouteNames.gamesHub,'));
    expect(
      router,
      contains(
        "path: RouteNames.gamesHub,\n        name: '$gamesHubRouteName',",
      ),
    );
  });

  testWidgets('the header\'s back pops to what is under it', (tester) async {
    await pumpUnder(tester);
    await tester.tap(find.text(_openGame));
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsOneWidget);

    await tester.tap(header());
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsNothing);
    expect(find.text(_under), findsOneWidget);
  });

  testWidgets('with nothing under it, the header\'s back opens the app\'s '
      'home', (tester) async {
    final router = await pumpAlone(tester);
    expect(find.text(aloneHome), findsNothing);

    await tester.tap(header());
    await tester.pumpAndSettle();
    expect(find.text(aloneHome), findsOneWidget);
    expect(find.text(_gameTitle), findsNothing);
    expect(routerPages(router), 1);
  });

  testWidgets('with a sheet open over it and nothing under it, back closes '
      'the sheet and opens home', (tester) async {
    await pumpAlone(tester);
    final context = gameContext(tester);
    unawaited(showGameSettingsSheet(context, definition: demoGame()));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.settings), findsOneWidget);

    leaveGameScreen(context);
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.settings), findsNothing);
    expect(find.text(_gameTitle), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);
  });

  testWidgets('with a sheet open over it and a page under it, back goes to '
      'that page, not just the sheet', (tester) async {
    await pumpUnder(tester);
    await tester.tap(find.text(_openGame));
    await tester.pumpAndSettle();
    final context = gameContext(tester);
    unawaited(showGameSettingsSheet(context, definition: demoGame()));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.settings), findsOneWidget);

    leaveGameScreen(context);
    await tester.pumpAndSettle();
    // Closing the sheet alone (what maybePop did) would leave the game.
    expect(find.text(GameStrings.settings), findsNothing);
    expect(find.text(_gameTitle), findsNothing);
    expect(find.text(_under), findsOneWidget);
  });

  testWidgets('Back to games with the hub under it goes back to the hub', (
    tester,
  ) async {
    await pumpUnder(tester);
    await tester.tap(find.text(_openHub));
    await tester.pumpAndSettle();
    final hub = find.text('opened:gamesHub:');
    expect(hub, findsOneWidget);
    final hubElement = tester.element(hub);
    await pushGameOver(tester, hubElement);
    final router = GoRouter.of(gameContext(tester));
    expect(gamesHubBelow(router), isNotNull);
    expect(routerPages(router), 3);

    await tester.tap(backToGamesButton());
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsNothing);
    // Popped to: the same hub, not a new one.
    expect(tester.element(hub), same(hubElement));
    expect(routerPages(router), 2);
  });

  testWidgets('Back to games opened from elsewhere puts the hub in the '
      'game\'s place', (tester) async {
    await pumpUnder(tester);
    await tester.tap(find.text(_openGame));
    await tester.pumpAndSettle();
    final router = GoRouter.of(gameContext(tester));
    expect(gamesHubBelow(router), isNull);

    await tester.tap(backToGamesButton());
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsNothing);
    expect(find.text('opened:gamesHub:'), findsOneWidget);
    // In the game's place: the page that opened the game is under the hub.
    expect(routerPages(router), 2);

    // The system back from the hub: the page that opened the game.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('opened:gamesHub:'), findsNothing);
    expect(find.text(_under), findsOneWidget);
  });

  testWidgets('Back to games with nothing under it puts the hub there, and '
      'back from the hub is home', (tester) async {
    final router = await pumpAlone(tester);

    await tester.tap(backToGamesButton());
    await tester.pumpAndSettle();
    expect(find.text(_gameTitle), findsNothing);
    expect(find.text(aloneHub), findsOneWidget);
    expect(routerPages(router), 1);

    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);
  });

  testWidgets('the landing page\'s and the hub\'s own back, as the only '
      'route, open home', (tester) async {
    useSurface(tester, phone);
    final landing = await pumpGameAlone(
      tester,
      game: GoRoute(
        path: '/landing',
        builder:
            (context, state) => GameLandingScreen(
              definition: demoGame(),
              state: const GameLandingState(status: GameLandingStatus.fresh),
            ),
      ),
      location: '/landing',
      prefs: await testPrefs(),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GameLandingScreen), findsOneWidget);
    expect(routerPages(landing), 1);
    await tester.tap(header());
    await tester.pumpAndSettle();
    expect(find.byType(GameLandingScreen), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final events = StreamController<void>();
    addTearDown(() => unawaited(events.close()));
    final hub = await pumpGameAlone(
      tester,
      // Not at the hub's stand-in's path: the real hub, alone.
      game: GoRoute(
        path: '/real-hub',
        builder: (context, state) => const GamesHubScreen(),
      ),
      location: '/real-hub',
      prefs: await testPrefs(),
      overrides: [
        activeGamesProvider.overrideWith((ref) async => []),
        gameCardProvider.overrideWith((ref, id) => Stream.value(null)),
        gameSessionEventsProvider.overrideWith((ref) => events.stream),
        currentUserIdProvider.overrideWithValue('me'),
        gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.byType(GamesHubScreen), findsOneWidget);
    expect(routerPages(hub), 1);
    await tester.tap(header());
    await tester.pumpAndSettle();
    expect(find.byType(GamesHubScreen), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);
  });

  testWidgets('neither function throws on a context that has gone, or with '
      'no router above', (tester) async {
    // Gone: the game was left, and its context is called on afterwards.
    await pumpUnder(tester);
    await tester.tap(find.text(_openGame));
    await tester.pumpAndSettle();
    final gone = gameContext(tester);
    await tester.tap(header());
    await tester.pumpAndSettle();
    expect(find.text(_under), findsOneWidget);
    expect(gone.mounted, isFalse);
    leaveGameScreen(gone);
    backToGames(gone);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Nothing more was popped or opened.
    expect(find.text(_under), findsOneWidget);
    expect(find.text('opened:gamesHub:'), findsNothing);

    // No router, nothing to pop: nothing.
    await tester.pumpWidget(gameHost(const _Game(), prefs: await testPrefs()));
    await tester.pumpAndSettle();
    final plain = gameContext(tester);
    leaveGameScreen(plain);
    backToGames(plain);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_gameTitle), findsOneWidget);

    // No router, a page under it: each pops the game.
    for (final leave in <void Function(BuildContext)>[
      leaveGameScreen,
      backToGames,
    ]) {
      unawaited(
        Navigator.of(
          plain,
        ).push(MaterialPageRoute<void>(builder: (_) => const _Game())),
      );
      await tester.pumpAndSettle();
      expect(find.text(_gameTitle), findsOneWidget);
      final pushed = tester.element(find.byType(GameScaffold));
      expect(ModalRoute.of(pushed)!.isFirst, isFalse);
      leave(pushed);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(_gameTitle), findsOneWidget);
      expect(ModalRoute.of(gameContext(tester))!.isFirst, isTrue);
    }
  });

  group('Back to games with a hub further down', () {
    /// under -> hub -> landing page -> the game: the hub's element.
    Future<Element> throughALanding(WidgetTester tester) async {
      await pumpUnder(tester);
      await tester.tap(find.text(_openHub));
      await tester.pumpAndSettle();
      final hub = tester.element(find.text('opened:gamesHub:'));
      unawaited(
        hub.pushNamed('gameLanding', pathParameters: {'gameType': 'demo'}),
      );
      await tester.pumpAndSettle();
      await pushGameOver(
        tester,
        tester.element(find.text('opened:gameLanding:demo')),
      );
      final router = GoRouter.of(gameContext(tester));
      expect(routerPages(router), 4);
      expect(gamesHubBelow(router), isNotNull);
      return hub;
    }

    void expectBackOnThatHub(WidgetTester tester, Element hub) {
      final router = GoRouter.of(hub);
      expect(find.text(_gameTitle), findsNothing);
      expect(
        find.text('opened:gameLanding:demo', skipOffstage: false),
        findsNothing,
      );
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      expect(tester.element(find.text('opened:gamesHub:')), same(hub));
      // One hub among the pages: under, and the hub.
      expect(routerPages(router), 2);
    }

    testWidgets('through a landing page it goes back to that same hub', (
      tester,
    ) async {
      final hub = await throughALanding(tester);
      await tester.tap(backToGamesButton());
      await tester.pumpAndSettle();
      expectBackOnThatHub(tester, hub);

      // Back from the hub: the page it was opened from.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_under), findsOneWidget);
    });

    testWidgets('through a landing page, with a sheet open over the game: '
        'the sheet closes, and the same hub', (tester) async {
      final hub = await throughALanding(tester);
      final context = gameContext(tester);
      unawaited(showGameSettingsSheet(context, definition: demoGame()));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.settings), findsOneWidget);

      backToGames(context);
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.settings), findsNothing);
      expectBackOnThatHub(tester, hub);
    });

    testWidgets('through a landing page, twice in one frame: one hub', (
      tester,
    ) async {
      final hub = await throughALanding(tester);
      final context = gameContext(tester);
      backToGames(context);
      backToGames(context);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expectBackOnThatHub(tester, hub);
      expect(find.text(_under, skipOffstage: false), findsOneWidget);
    });

    testWidgets('a page between that holds its pop is not popped through: '
        'the hub takes the game\'s place', (tester) async {
      _holderAsked = 0;
      await pumpUnder(tester);
      await tester.tap(find.text(_openHub));
      await tester.pumpAndSettle();
      final hub = tester.element(find.text('opened:gamesHub:'));
      unawaited(hub.push('/holder'));
      await tester.pumpAndSettle();
      await pushGameOver(tester, tester.element(find.text(_holder)));
      final router = GoRouter.of(gameContext(tester));
      expect(routerPages(router), 4);

      await tester.tap(backToGamesButton());
      await tester.pumpAndSettle();
      expect(find.text(_gameTitle), findsNothing);
      // The hub in the game's place, over the page that holds.
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      expect(tester.element(find.text('opened:gamesHub:')), isNot(same(hub)));
      expect(routerPages(router), 4);
      expect(find.text(_holder, skipOffstage: false), findsOneWidget);
      // Nothing was asked of it, and nothing popped through it.
      expect(_holderAsked, 0);
    });

    testWidgets('from a page pushed over a game, it goes back to the hub '
        'under the game', (tester) async {
      // 36 Questions' chapter history and journey overview are such pages.
      await pumpUnder(tester);
      await tester.tap(find.text(_openHub));
      await tester.pumpAndSettle();
      final hub = tester.element(find.text('opened:gamesHub:'));
      await pushGameOver(tester, hub);
      await pushGameOver(tester, gameContext(tester));
      final router = GoRouter.of(gameContext(tester));
      expect(routerPages(router), 4);

      await tester.tap(backToGamesButton());
      await tester.pumpAndSettle();
      expect(find.text(_gameTitle, skipOffstage: false), findsNothing);
      expect(tester.element(find.text('opened:gamesHub:')), same(hub));
      expect(routerPages(router), 2);
    });

    testWidgets('from a pageless route over a game, the page under it is '
        'not replaced: that route is left', (tester) async {
      await pumpUnder(tester);
      await tester.tap(find.text(_openGame));
      await tester.pumpAndSettle();
      final game = gameContext(tester);
      final router = GoRouter.of(game);
      unawaited(
        Navigator.of(game).push(
          MaterialPageRoute<void>(
            builder:
                (_) => Builder(
                  builder:
                      (context) => Scaffold(
                        body: TextButton(
                          onPressed: () => backToGames(context),
                          child: const Text('pageless'),
                        ),
                      ),
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('pageless'), findsOneWidget);

      await tester.tap(find.text('pageless'));
      await tester.pumpAndSettle();
      expect(find.text('pageless'), findsNothing);
      // The game under it is still there, and no hub replaced it.
      expect(find.text(_gameTitle), findsOneWidget);
      expect(find.text('opened:gamesHub:'), findsNothing);
      expect(routerPages(router), 2);
    });
  });

  group('two taps in one frame act once', () {
    testWidgets('the header\'s back, twice, pops the game alone', (
      tester,
    ) async {
      await pumpUnder(tester);
      // A page under the game, and one under that: a second pop would
      // show the first.
      await tester.tap(find.text(_openLanding));
      await tester.pumpAndSettle();
      final landing = find.text('opened:gameLanding:demo');
      expect(landing, findsOneWidget);
      await pushGameOver(tester, tester.element(landing));
      final context = gameContext(tester);

      leaveGameScreen(context);
      leaveGameScreen(context);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(_gameTitle), findsNothing);
      expect(landing, findsOneWidget);
    });

    testWidgets('Back to games, twice, with the hub under it: back to the '
        'hub alone', (tester) async {
      await pumpUnder(tester);
      await tester.tap(find.text(_openHub));
      await tester.pumpAndSettle();
      final hub = find.text('opened:gamesHub:');
      await pushGameOver(tester, tester.element(hub));
      final context = gameContext(tester);

      backToGames(context);
      backToGames(context);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(_gameTitle), findsNothing);
      expect(hub, findsOneWidget);
      expect(find.text(_under), findsNothing);
    });

    testWidgets('with nothing under it, each twice: one home, one hub', (
      tester,
    ) async {
      var router = await pumpAlone(tester);
      final context = gameContext(tester);
      leaveGameScreen(context);
      leaveGameScreen(context);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(aloneHome), findsOneWidget);
      expect(routerPages(router), 1);

      await tester.pumpWidget(const SizedBox());
      router = await pumpAlone(tester);
      final again = gameContext(tester);
      backToGames(again);
      backToGames(again);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(aloneHub), findsOneWidget);
      expect(routerPages(router), 1);
    });

    testWidgets('with nothing under it, the header\'s back and Back to games '
        'in one frame: the first one alone', (tester) async {
      final router = await pumpAlone(tester);
      final context = gameContext(tester);
      // Home is asked for first: a replace after it would put the hub
      // where home is going.
      leaveGameScreen(context);
      backToGames(context);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(aloneHome), findsOneWidget);
      expect(find.text(aloneHub), findsNothing);
      expect(routerPages(router), 1);
    });
  });

  test('no shell or game screen pops with maybePop but a sheet\'s own '
      'Close', () {
    final found = <String>[];
    var scaffoldLeaves = false;
    for (final (:file, :lines) in _gameSources()) {
      final name = file.uri.pathSegments.last;
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (name == 'game_scaffold.dart' && line.contains('leaveGameScreen(')) {
          scaffoldLeaves = true;
        }
        if (!line.contains('maybePop(')) continue;
        if (_sheetsOwnClose.contains(name)) continue;
        // The doc comment that says why the route decides, not maybePop.
        if (name == 'game_leave.dart' && line.trimLeft().startsWith('///')) {
          continue;
        }
        found.add('${file.path}:${i + 1}: ${line.trim()}');
      }
    }
    // The control: the scan reads the lines it is meant to.
    expect(scaffoldLeaves, isTrue);
    expect(found, isEmpty);
  });

  test('no shell or game screen pops its route by hand, but the pops '
      'listed with their reasons', () {
    final pop = RegExp(
      r'Navigator\.pop\(context|Navigator\.of\(context\)\.pop\(|'
      r'context\.pop\(|navigator\.pop\(',
    );
    final found = <String>[];
    final used = <String>{};
    var sawTheDecidingPop = false;
    for (final (:file, :lines) in _gameSources()) {
      final name = file.uri.pathSegments.last;
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (!pop.hasMatch(line)) continue;
        if (name == 'game_back.dart') sawTheDecidingPop = true;
        final allowed = _allowedPops.where(
          (entry) => entry.file == name && line.contains(entry.line),
        );
        if (allowed.isEmpty) {
          found.add('${file.path}:${i + 1}: $line');
        } else {
          used.addAll(allowed.map((entry) => '${entry.file}: ${entry.line}'));
        }
      }
    }
    // The control: the scan finds the one pop it must, the platform's own.
    expect(sawTheDecidingPop, isTrue);
    expect(found, isEmpty);
    // Each allowance still stands for a line: none is kept for nothing.
    expect(used, {
      for (final entry in _allowedPops) '${entry.file}: ${entry.line}',
    });
  });
}

/// Every Dart file of the shell and the five launch games, read.
List<({File file, List<String> lines})> _gameSources() {
  const roots = [
    'lib/features/games/platform',
    'lib/features/games/snakes_and_ladders',
    'lib/features/games/word_hunt',
    'lib/features/games/thirty_six_questions',
    'lib/features/games/truth_or_dare',
    'lib/features/games/this_or_that',
  ];
  final files = [
    for (final root in roots)
      ...Directory(root)
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart')),
  ];
  expect(files, isNotEmpty);
  return [
    for (final file in files) (file: file, lines: file.readAsLinesSync()),
  ];
}

/// The sheets whose own Close is a maybePop of the sheet.
const Set<String> _sheetsOwnClose = {
  'game_how_to_play_sheet.dart',
  'game_settings_sheet.dart',
};

/// The pops by hand that are not a screen leaving its game, each with why.
/// A line is matched by its file and what it says, not its number.
const List<({String file, String line, String reason})> _allowedPops = [
  (
    file: 'game_back.dart',
    line: 'Navigator.of(context).pop();',
    reason: 'leaveGameScreen\'s own pop, decided from the route',
  ),
  (
    file: 'game_leave.dart',
    line: 'navigator.pop();',
    reason: 'leaveGameByItsRoute\'s own pop, decided from the route',
  ),
  (
    file: 'thirty_six_chapter_invitation_screen.dart',
    line: 'navigator.pop();',
    reason: 'the Cancel\'s pop, decided from the route as leaveGameByItsRoute',
  ),
  (
    file: 'snakes_past_games_sheet.dart',
    line: 'Navigator.of(context).pop();',
    reason: 'the sheet closes itself',
  ),
  (
    file: 'word_hunt_past_games_sheet.dart',
    line: 'Navigator.of(context).pop();',
    reason: 'the sheet closes itself',
  ),
  (
    file: 'waiting_screen.dart',
    line: 'Navigator.pop(context, false)',
    reason: 'This or That\'s "Leave for now?" answers: the dialog\'s context',
  ),
  (
    file: 'waiting_screen.dart',
    line: 'Navigator.pop(context, true)',
    reason: 'This or That\'s "Leave for now?" answers: the dialog\'s context',
  ),
  (
    file: 'custom_question_card.dart',
    line: 'Navigator.pop(context,',
    reason: 'a dialog\'s own answers',
  ),
  (
    file: 'question_source_screen.dart',
    line: 'Navigator.of(context).pop(',
    reason: 'a pageless chooser over the game returns its answer',
  ),
  (
    file: 'custom_question_create_screen.dart',
    line: 'Navigator.pop(context',
    reason: 'a form page (and its emoji sheet) returns to its opener',
  ),
  (
    file: 'this_or_that_custom_create_screen.dart',
    line: 'Navigator.pop(context, true)',
    reason: 'a form page returns to its list',
  ),
  (
    file: 'custom_truth_or_dare_create_screen.dart',
    line: 'Navigator.pop(context, true)',
    reason: 'a form page returns to its list',
  ),
  (
    file: 'session_history_screen.dart',
    line: 'Navigator.pop(context)',
    reason: 'the history page, pushed from the landing page, goes back to it',
  ),
  (
    file: 'thirty_six_journey_history_screen.dart',
    line: 'Navigator.pop(context)',
    reason: 'an old 36 Questions page no push opens (Task 19 removes it)',
  ),
];
