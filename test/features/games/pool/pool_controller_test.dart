import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_registry.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_landing_screen.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_artwork.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/quietly.dart';
import '../platform/support/route_recorder.dart';
import 'support/pool_fakes.dart';
import '../support/en.dart';

/// What the stand-in for the session route shows.
String poolOpened(String sessionId) =>
    'opened:poolGame:$poolRelationship:$sessionId';

/// The route Pool's landing page pushes (`poolGame`, the relationship in
/// the path, the session in the query), as a stand-in; the real route
/// comes with Task 25.
List<RouteBase> poolStandIns() => [
  GoRoute(
    path: '/stand-in/pool/:relationshipId',
    name: 'poolGame',
    builder:
        (context, state) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text(
              'opened:poolGame:${state.pathParameters['relationshipId']}:'
              '${state.uri.queryParameters['session'] ?? ''}',
            ),
          ),
        ),
  ),
];

PoolFakeGame _theirInvitation() => PoolFakeGame(
  sessionId: 's1',
  status: 'invited',
  initiatorId: poolPartner,
  breakerId: poolMe,
);

PoolFakeGame _myInvitation() => PoolFakeGame(
  sessionId: 's1',
  status: 'invited',
  initiatorId: poolMe,
  breakerId: poolPartner,
);

PoolFakeGame _myShot() => PoolFakeGame(sessionId: 's1');

PoolFakeGame _theirShot() =>
    PoolFakeGame(sessionId: 's1', breakerId: poolPartner, turnId: poolPartner);

PoolFakeGame _completed() => PoolFakeGame(
  sessionId: 's1',
  status: 'completed',
  phase: 'groups',
  shotNo: 9,
  resultReason: 'eight_ball',
  winnerId: poolPartner,
);

/// The landing page of Pool: its button, its caption, its rows, where the
/// couple stands and how it is read again (as chess_controller_test).
void main() {
  setUpAll(loadGameTestFonts);

  late FakePoolReferee referee;
  late ControlledLive live;
  late StreamController<void> events;

  void only(PoolFakeGame? game) {
    referee.games.clear();
    if (game != null) referee.games[game.sessionId] = game;
  }

  setUp(() {
    referee = FakePoolReferee();
    only(null);
    live = ControlledLive();
    events = StreamController<void>.broadcast();
  });
  tearDown(() async {
    referee.verifyAllUsed();
    await live.close();
    await events.close();
  });

  int standingReads() => referee.count('getActiveSession');

  Future<void> pumpPage(
    WidgetTester tester, {
    String? partnerName = 'Ama',
  }) async {
    useSurface(tester, phone);
    final prefs = await testPrefs();
    await tester.pumpWidget(
      gameRouterHost(
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'pool'),
        prefs: prefs,
        overrides: [
          ...poolOverrides(
            referee: referee,
            prefs: prefs,
            partnerName: partnerName,
          ),
          live.override,
          hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
        ],
        routes: poolStandIns(),
      ),
    );
    await tester.pumpAndSettle();
  }

  GamePrimaryButton primary(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton));

  GameLandingScreen screen(WidgetTester tester) =>
      tester.widget<GameLandingScreen>(find.byType(GameLandingScreen));

  List<String> rowTitles(WidgetTester tester) => [
    for (final entry in screen(tester).entries) entry.title,
  ];

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> tapPrimary(WidgetTester tester) async {
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  testWidgets('nothing open and nothing finished: Play, and no rows', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    expect(screen(tester).state.captionFor(en), isNull);
    expect(screen(tester).entries, isEmpty);
    expect(find.text(PoolStrings.tagline(en)), findsOneWidget);
    expect(standingReads(), 1);
  });

  testWidgets('their invitation: Join, and the caption names them', (
    tester,
  ) async {
    only(_theirInvitation());
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(screen(tester).state.captionFor(en), PoolStrings.captionInvited(en, 'Ama'));
    expect(screen(tester).entries, isEmpty);
  });

  testWidgets('my invitation: Waiting for Ama, Invitation sent, and Open '
      'game', (tester) async {
    only(_myInvitation());
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(primary(tester).onTap, isNull);
    expect(screen(tester).state.captionFor(en), PoolStrings.captionInvitationSent(en));
    expect(rowTitles(tester), [GameStrings.openGame]);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(poolOpened('s1')), findsOneWidget);
    expect(referee.count('acceptSession'), 0);
    expect(referee.count('createSession'), 0);
  });

  testWidgets('my shot: Your turn opens the game', (tester) async {
    only(_myShot());
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(screen(tester).state.captionFor(en), PoolStrings.yourShot(en));

    await tapPrimary(tester);
    expect(find.text(poolOpened('s1')), findsOneWidget);
    expect(referee.count('createSession'), 0);
  });

  testWidgets('their shot: Waiting for Ama, whose shot it is, and Open game', (
    tester,
  ) async {
    only(_theirShot());
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(screen(tester).state.captionFor(en), PoolStrings.theirShot(en, 'Ama'));
    expect(rowTitles(tester), [GameStrings.openGame]);
  });

  testWidgets('the last game finished: Play again, with See the last game '
      'first and Past games after', (tester) async {
    only(_completed());
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Play again'),
      findsOneWidget,
    );
    expect(rowTitles(tester), [PoolStrings.seeLastGame(en), PoolStrings.pastGames(en)]);
    expect(find.text('1. ${PoolStrings.seeLastGame(en)}'), findsNothing);

    await tester.tap(find.text(PoolStrings.seeLastGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(poolOpened('s1')), findsOneWidget);
    expect(referee.count('createSession'), 0);
  });

  testWidgets('Play creates a game and pushes poolGame with the session in '
      'the query', (tester) async {
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(referee.count('createSession'), 1);
    expect(referee.game.sessionId, 's2');
    expect(referee.game.status, 'invited');
    expect(find.text(poolOpened('s2')), findsOneWidget);
  });

  testWidgets('two taps on Play create one game', (tester) async {
    await pumpPage(tester);
    final onPrimary = screen(tester).onPrimary!;

    onPrimary();
    onPrimary();
    await tester.pumpAndSettle();

    expect(referee.count('createSession'), 1);
    expect(find.text(poolOpened('s2'), skipOffstage: false), findsOneWidget);
  });

  testWidgets('Play at the hourly limit says so in the game\'s words', (
    tester,
  ) async {
    await pumpPage(tester);
    referee.failNext(poolRefusal('RATE_LIMITED'));

    await quietly(() => tapPrimary(tester));

    expect(find.text(PoolStrings.tooManyGames(en)), findsOneWidget);
    expect(find.textContaining('opened:'), findsNothing);
  });

  testWidgets('with no relationship, Play says so and creates nothing', (
    tester,
  ) async {
    referee.relationships.clear();
    await pumpPage(tester);

    await quietly(() => tapPrimary(tester));

    expect(find.text(GameStrings.needsRelationship), findsOneWidget);
    expect(referee.count('createSession'), 0);
  });

  testWidgets('Join accepts, then opens', (tester) async {
    only(_theirInvitation());
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(referee.count('acceptSession'), 1);
    expect(referee.game.status, 'active');
    expect(find.text(poolOpened('s1')), findsOneWidget);
    expect(container(tester).read(poolJoinFailedProvider('s1')), isFalse);
  });

  testWidgets('a Join that fails opens the invitation flagged; one that then '
      'works clears it', (tester) async {
    only(_theirInvitation());
    await pumpPage(tester);
    referee.failNext(Exception('offline'));

    await quietly(() => tapPrimary(tester));

    expect(find.text(poolOpened('s1')), findsOneWidget);
    expect(container(tester).read(poolJoinFailedProvider('s1')), isTrue);

    await back(tester);
    await tapPrimary(tester);
    expect(referee.count('acceptSession'), 2);
    expect(container(tester).read(poolJoinFailedProvider('s1')), isFalse);
  });

  testWidgets('onResume reads where the couple stands again', (tester) async {
    only(_myInvitation());
    await pumpPage(tester);
    expect(standingReads(), 1);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    referee.game
      ..status = 'active'
      ..turnId = poolPartner;
    await back(tester);

    expect(standingReads(), 2);
    expect(screen(tester).state.captionFor(en), PoolStrings.theirShot(en, 'Ama'));
  });

  testWidgets('a session event and a live event read again', (tester) async {
    only(_theirShot());
    await pumpPage(tester);
    expect(standingReads(), 1);

    referee.game.turnId = poolMe;
    events.add(null);
    await tester.pumpAndSettle();
    expect(standingReads(), 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);

    referee.game.turnId = poolPartner;
    live.fire();
    await tester.pumpAndSettle();
    expect(standingReads(), 3);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
  });

  testWidgets('Play again creates a new game, never opens the finished one', (
    tester,
  ) async {
    only(_completed());
    await pumpPage(tester);
    expect(screen(tester).state.status, GameLandingStatus.finished);

    await tapPrimary(tester);

    expect(referee.count('createSession'), 1);
    expect(find.text(poolOpened('s2')), findsOneWidget);
  });

  test('the definition: the tagline, the rules, no row numbers, Pool\'s '
      'colour, the seventh launch game', () {
    expect(poolGame.gameType, 'pool');
    expect(poolGame.title, 'Pool');
    expect(poolGame.collectionLabel, PoolStrings.collection(en));
    expect(PoolStrings.collection(en), 'Arcade');
    expect(poolGame.tagline, PoolStrings.tagline(en));
    expect(poolGame.howToPlayIn(en), PoolStrings.howToPlay(en));
    expect(poolGame.numberedRows, isFalse);
    expect(poolGame.controller, isA<PoolController>());
    expect(poolGame.availability, GameAvailability.launch);
    expect(poolGame.theme, PoolLook.theme);
    expect(poolGame.theme.primary, GameColors.pool);
    final registry = GameRegistry(gameCatalogue);
    expect(registry.byType('pool'), same(poolGame));
    final launch = registry.launch.map((g) => g.gameType).toList();
    expect(launch, hasLength(7));
    expect(launch.last, 'pool');
  });

  testWidgets('the top of the page is the drawn scene, still and silent', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester);
    // The top of the page, and More games' tiles: every one a drawn scene
    // (Task 28); the sample table is the hero only where no scene is drawn.
    expect(find.byType(GameArtScene), findsWidgets);
    expect(find.byType(PoolSample), findsNothing);
    expect(
      tester
          .widgetList<GameArtScene>(find.byType(GameArtScene))
          .map((scene) => scene.animate),
      everyElement(isFalse),
    );
    expect(
      find.ancestor(
        of: find.byType(GameArtScene),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  test('no pool log line carries an error\'s text', () {
    final interpolated = RegExp(r'debugPrint\([^;]*\$\{?error(?![.\w])');
    final offenders = <String>[];
    for (final file in Directory('lib/features/games/pool')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))) {
      for (final match in interpolated.allMatches(file.readAsStringSync())) {
        offenders.add('${file.path}: ${match.group(0)}');
      }
    }
    expect(offenders, isEmpty);
  });
}
