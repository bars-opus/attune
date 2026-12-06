import 'dart:async';

import 'package:attune/features/games/invites/state/game_invite_provider.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_registry.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/legacy/legacy_game_opener.dart';
import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../snakes_and_ladders/support/snakes_fakes.dart';
import '../snakes_and_ladders/support/snakes_landing_support.dart';
import '../thirty_six_questions/support/thirty_six_landing_support.dart';
import '../truth_or_dare/support/truth_or_dare_fakes.dart';
import '../word_hunt/support/word_hunt_fakes.dart';
import '../word_hunt/support/word_hunt_landing_support.dart';
import 'support/auth_switch.dart';
import 'support/demo_game.dart';
import 'support/game_test_support.dart';
import 'support/ink_on_ground.dart';
import 'support/route_recorder.dart';
import 'support/whose_move_rows.dart';

const List<String> _launchTitles = [
  'This or That',
  'Truth or Dare',
  '36 Questions',
  'Word Hunt',
  'Snakes and Ladders',
];

Map<String, dynamic> _row(String id, String gameType) => {
  'id': id,
  'game_type': gameType,
  'initiator_id': 'me',
};

GameCardState _card({
  required String status,
  String? turn,
  bool? viewerAnswered,
  bool? partnerAnswered,
}) {
  return GameCardState(
    gameType: 'truth_or_dare',
    status: status,
    currentTurnUserId: turn,
    winnerUserId: null,
    currentRound: null,
    totalRounds: null,
    viewerAnswered: viewerAnswered,
    partnerAnswered: partnerAnswered,
  );
}

/// The session list a widget outside the hub sees.
class _OutsideReader extends ConsumerWidget {
  const _OutsideReader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(activeGamesProvider).valueOrNull;
    return Text(
      'outside:${rows?.length ?? '-'}',
      textDirection: TextDirection.ltr,
    );
  }
}

/// The account and the session list a widget outside the hub sees.
class _OutsideAccountReader extends ConsumerWidget {
  const _OutsideAccountReader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(currentUserIdProvider);
    final rows = ref.watch(activeGamesProvider).valueOrNull;
    return Text(
      'outside:$account:${rows?.length ?? '-'}',
      textDirection: TextDirection.ltr,
    );
  }
}

/// A redrawn game's controller: records the sessions it is asked to open.
class _RecordingController extends GameController {
  final List<String> openedSessions = [];

  @override
  GameLandingState watchLanding(WidgetRef ref) =>
      const GameLandingState(status: GameLandingStatus.fresh);

  @override
  Future<void> onPrimary(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) async {}

  @override
  Future<void> openSession(
    BuildContext context,
    WidgetRef ref, {
    required String sessionId,
  }) async {
    openedSessions.add(sessionId);
  }
}

void main() {
  // Real letters: whether two cards fit side by side is measured from the
  // names, and the test font's square glyphs are far wider than Roboto's.
  setUpAll(loadGameTestFonts);

  late List<Map<String, dynamic>> activeRows;
  late bool listFails;
  late int listReads;
  late Map<String, GameCardState?> cards;
  late Map<String, Stream<GameCardState?>> cardStreams;
  late List<(String, String?)> opened;
  late StreamController<void> events;

  setUp(() {
    activeRows = [];
    listFails = false;
    listReads = 0;
    cards = {};
    cardStreams = {};
    opened = [];
  });

  Future<void> pumpHub(
    WidgetTester tester, {
    Widget home = const GamesHubScreen(),
    Size surface = phone,
    double textScale = 1,
    bool recordOpens = true,
    String? partnerName = 'Ama',
    String? Function()? partnerNameNow,
    List<Override> overrides = const [],
    ThemeData? theme,
    List<RouteBase> routes = const [],
  }) async {
    useSurface(tester, surface);
    events = StreamController<void>();
    // Not awaited: after a failure the hub may still be listening, and
    // waiting on close would hang the file instead of reporting it.
    addTearDown(() => unawaited(events.close()));
    await tester.pumpWidget(
      gameRouterHost(
        home: home,
        prefs: await testPrefs(),
        textScale: textScale,
        theme: theme,
        routes: routes,
        overrides: [
          activeGamesProvider.overrideWith((ref) async {
            listReads++;
            if (listFails) throw Exception('offline');
            return List.of(activeRows);
          }),
          gameCardProvider.overrideWith(
            (ref, id) => cardStreams[id] ?? Stream.value(cards[id]),
          ),
          gameSessionEventsProvider.overrideWith((ref) => events.stream),
          currentUserIdProvider.overrideWithValue('me'),
          gamePartnerNameProvider.overrideWith(
            (ref) async =>
                partnerNameNow != null ? partnerNameNow() : partnerName,
          ),
          if (recordOpens)
            legacyGameOpenerProvider.overrideWithValue((
              context,
              gameType, {
              sessionId,
            }) async {
              opened.add((gameType, sessionId));
            }),
          ...overrides,
        ],
      ),
    );
    // The list, then each session's card.
    await tester.pump();
    await tester.pump();
  }

  /// Lets a push or pop finish.
  Future<void> settleRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  /// A card's change, then the frame that draws it.
  Future<void> pumpCard(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  /// A pop, then the list read again, then the frame that draws it.
  Future<void> settleBack(WidgetTester tester) async {
    await settleRoute(tester);
    await tester.pump();
  }

  Finder sessionRow(String sessionId) =>
      find.byKey(ValueKey('games-hub-session-$sessionId'));

  for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
    testWidgets('lists the five launch games under Play together'
        '${fitThemeSuffix(themeName, theme)}', (tester) async {
      await pumpHub(tester, theme: theme);

      final heading = tester.getRect(find.text('Play together'));
      for (final title in _launchTitles) {
        expect(find.text(title), findsOneWidget, reason: title);
        expect(
          tester.getRect(find.text(title)).top,
          greaterThan(heading.top),
          reason: '$title is under Play together',
        );
      }

      // This or That's card is the featured one: above the others, and wider.
      Finder cardOf(String title) =>
          find.ancestor(of: find.text(title), matching: find.byType(GameHubCard));
      final featured = tester.getRect(cardOf('This or That'));
      expect(tester.widget<GameHubCard>(cardOf('This or That')).featured, isTrue);
      final others = _launchTitles.skip(1).toList();
      expect(others, isNotEmpty);
      for (final title in others) {
        final rect = tester.getRect(cardOf(title));
        expect(tester.widget<GameHubCard>(cardOf(title)).featured, isFalse);
        expect(rect.top, greaterThan(featured.bottom), reason: title);
        expect(featured.width, greaterThan(rect.width), reason: title);
        expect(featured.height, greaterThan(rect.height), reason: title);
      }
      expect(find.text('Quick choices, shared reveals'), findsOneWidget);

      // Two to a row at the usual text size.
      expect(
        tester.getRect(cardOf('Truth or Dare')).top,
        tester.getRect(cardOf('36 Questions')).top,
      );
      expect(
        tester.getRect(cardOf('Truth or Dare')).height,
        tester.getRect(cardOf('36 Questions')).height,
      );
    });
  }

  testWidgets('a launch game opens its landing page', (tester) async {
    // Stands in for the sheet's "a built game still selects".
    await pumpHub(tester);

    await tester.tap(find.text('Truth or Dare'));
    await settleRoute(tester);

    expect(find.text('opened:gameLanding:truth_or_dare'), findsOneWidget);
  });

  testWidgets('a coming-soon game is labelled and takes no taps', (
    tester,
  ) async {
    // Stands in for the sheet's "a coming-soon row is inert and labelled".
    // Mirror has a controller (a session of it still opens from In play):
    // coming soon comes from its availability, not from that.
    final handle = tester.ensureSemantics();
    await pumpHub(tester);

    // Aimed at the card itself, brought fully on screen: a tap that missed
    // it would pass the check below for the wrong reason.
    final card = find.ancestor(
      of: find.text('Mirror'),
      matching: find.byType(GameHubCard),
    );
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await settleRoute(tester);

    // The control is "a launch game opens its landing page", where the same
    // tap navigates.
    expect(find.textContaining('opened:'), findsNothing);
    expect(find.byType(GamesHubScreen), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Mirror, coming soon')),
      matchesSemantics(label: 'Mirror, coming soon'),
    );
    handle.dispose();
  });

  testWidgets('a game in progress is listed and opens that session', (
    tester,
  ) async {
    // Stands in for the sheet's "an active game is listed and resumes on
    // tap". Paint Ball: a game the shell has not redrawn (and never will in
    // this programme), opened through the chat's routing. Coming soon, but a
    // session already under way must still open.
    activeRows = [_row('s1', 'paint_ball')];
    cards['s1'] = _card(status: 'active', turn: 'me');
    await pumpHub(tester);

    expect(find.text('In play'), findsOneWidget);
    expect(
      find.descendant(of: sessionRow('s1'), matching: find.text('Paint Ball')),
      findsOneWidget,
    );
    await tester.tap(sessionRow('s1'));
    await tester.pump();

    expect(opened, [('paint_ball', 's1')]);
  });

  testWidgets('a Truth or Dare game in progress opens its session router', (
    tester,
  ) async {
    // Redrawn on the shell: its own controller opens the session, and the
    // chat's routing is not asked. The control is the test above.
    activeRows = [_row('s1', 'truth_or_dare')];
    cards['s1'] = _card(status: 'active', turn: 'me');
    await pumpHub(tester, routes: truthOrDareStandIns());

    expect(
      find.descendant(
        of: sessionRow('s1'),
        matching: find.text('Truth or Dare'),
      ),
      findsOneWidget,
    );
    await tester.tap(sessionRow('s1'));
    await settleRoute(tester);

    expect(find.text('opened:truthOrDareSessionRouter:s1'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('a 36 Questions chapter in progress opens its session router', (
    tester,
  ) async {
    // Redrawn on the shell: its own controller opens the chapter, and the
    // chat's routing is not asked. The control is 'a game in progress is
    // listed and opens that session'.
    activeRows = [_row('s1', '36_questions')];
    cards['s1'] = _card(status: 'active', turn: 'me');
    await pumpHub(tester, routes: thirtySixStandIns());

    expect(
      find.descendant(
        of: sessionRow('s1'),
        matching: find.text('36 Questions'),
      ),
      findsOneWidget,
    );
    await tester.tap(sessionRow('s1'));
    await settleRoute(tester);

    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('a Word Hunt hunt in progress opens its session route', (
    tester,
  ) async {
    // Redrawn on the shell: WordHuntController.openSession reads the
    // couple and opens wordHuntGame with the relationship and the session;
    // the chat's routing is not asked. The control is 'a game in progress
    // is listed and opens that session'.
    activeRows = [_row('s1', 'word_hunt')];
    cards['s1'] = _card(status: 'active', turn: 'me');
    final gateway = FakeWordHuntGateway(
      hunt: const WordHuntFacts(started: true),
    );
    await pumpHub(
      tester,
      routes: wordHuntStandIns(),
      overrides: wordHuntOverrides(gateway: gateway),
    );

    expect(
      find.descendant(of: sessionRow('s1'), matching: find.text('Word Hunt')),
      findsOneWidget,
    );
    await tester.tap(sessionRow('s1'));
    await settleRoute(tester);

    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(gateway.coupleReads, [wordHuntMe]);
    expect(opened, isEmpty);
  });

  testWidgets('a coming-soon game already in progress still opens', (
    tester,
  ) async {
    activeRows = [_row('s2', 'mirror')];
    cards['s2'] = _card(status: 'active', turn: 'me');
    await pumpHub(tester);

    expect(
      find.descendant(of: sessionRow('s2'), matching: find.text('Mirror')),
      findsOneWidget,
    );
    await tester.tap(sessionRow('s2'));
    await tester.pump();

    expect(opened, [('mirror', 's2')]);
  });

  testWidgets('names are words, never database values', (tester) async {
    // Stands in for the sheet's "every game_type that can reach
    // game_sessions resumes somewhere", and raw types never rendered. The
    // app's own opener, which has nowhere to send a type it cannot route:
    // the row opens the landing page that says so instead.
    activeRows = [_row('s3', 'brand_new_game')];
    await pumpHub(tester, recordOpens: false);

    expect(find.text('Brand New Game'), findsOneWidget);
    expect(find.text('brand_new_game'), findsNothing);

    await tester.tap(sessionRow('s3'));
    await settleRoute(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('opened:gameLanding:brand_new_game'), findsOneWidget);
  });

  testWidgets('a game this build cannot open at all opens its landing page, '
      'which says so', (tester) async {
    // A row never does nothing. The control is the test below: a type the
    // chat can route still goes through the chat's routing.
    activeRows = [_row('s3', 'brand_new_game')];
    await pumpHub(tester);

    await tester.tap(sessionRow('s3'));
    await settleRoute(tester);

    expect(find.text('opened:gameLanding:brand_new_game'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('a game in progress opens through its own controller', (
    tester,
  ) async {
    // A redrawn game opens its session itself; the chat's old routing is
    // only for games that have no controller.
    final controller = _RecordingController();
    activeRows = [_row('s1', 'demo')];
    cards['s1'] = _card(status: 'active', turn: 'me');
    await pumpHub(
      tester,
      overrides: [
        gameRegistryProvider.overrideWithValue(
          GameRegistry([demoGame(controller: controller), ...gameCatalogue]),
        ),
      ],
    );

    await tester.tap(sessionRow('s1'));
    await tester.pump();

    expect(controller.openedSessions, ['s1']);
    expect(opened, isEmpty);
  });

  testWidgets('a game this build does not know opens through the chat\'s '
      'routing', (tester) async {
    // The control for the test above: with no definition but a place in
    // the chat's routing, the legacy opener is asked. Paint Ball (a game
    // the shell has not redrawn, which the chat's routing still knows) is
    // taken out of the catalogue to stand for such a game.
    final catalogue = [
      for (final definition in gameCatalogue)
        if (definition.gameType != 'paint_ball') definition,
    ];
    expect(catalogue, hasLength(gameCatalogue.length - 1));
    activeRows = [_row('s3', 'paint_ball')];
    await pumpHub(
      tester,
      overrides: [
        gameRegistryProvider.overrideWithValue(GameRegistry(catalogue)),
      ],
    );

    await tester.tap(sessionRow('s3'));
    await tester.pump();

    expect(opened, [('paint_ball', 's3')]);
  });

  testWidgets('every game type the server can make opens from an In play row', (
    tester,
  ) async {
    // Stands in for the old picker sheet's "every game_type that can reach
    // game_sessions resumes somewhere". Every type the invite can create is
    // a row here; its tap opens that game's session route, its controller's,
    // or the chat's routing -- never nothing, and never the landing page's
    // "cannot open" (the control for that is 'a game this build cannot open
    // at all opens its landing page').
    expect(kInvitableGameTypes, isNotEmpty);
    String id(String gameType) => 's-$gameType';
    activeRows = [
      for (final gameType in kInvitableGameTypes) _row(id(gameType), gameType),
    ];
    for (final gameType in kInvitableGameTypes) {
      cards[id(gameType)] = _card(status: 'active', turn: 'me');
    }
    // A session route the game's own controller opens; null: the chat's
    // routing (the legacy opener) is asked.
    final routeFor = <String, String?>{
      'this_or_that': 'opened:thisOrThatSessionRouter:${id('this_or_that')}',
      'truth_or_dare':
          'opened:truthOrDareSessionRouter:${id('truth_or_dare')}',
      '36_questions': 'opened:thirtySixSession:${id('36_questions')}',
      'word_hunt': wordHuntOpened(id('word_hunt')),
      'snakes_and_ladders': snakesOpened(id('snakes_and_ladders')),
      'mirror': null,
      'sliding_scale': null,
      'scenario': null,
      'love_map': null,
      'paint_ball': null,
    };
    // A type the server learns is a type this test learns.
    expect(routeFor.keys.toSet(), kInvitableGameTypes);
    await pumpHub(
      tester,
      routes: [
        ...truthOrDareStandIns(),
        ...thirtySixStandIns(),
        ...wordHuntStandIns(),
        ...snakesStandIns(),
      ],
      overrides: [
        ...wordHuntOverrides(
          gateway: FakeWordHuntGateway(hunt: const WordHuntFacts(started: true)),
        ),
        ...snakesOverrides(gateway: FakeSnakesGateway()),
      ],
    );
    await pumpCard(tester);

    for (final gameType in kInvitableGameTypes) {
      final row = sessionRow(id(gameType));
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final route = routeFor[gameType];
      final legacyBefore = opened.length;
      await tester.tap(row);
      await settleRoute(tester);
      await tester.pump();
      expect(
        find.textContaining('opened:gameLanding:'),
        findsNothing,
        reason: '$gameType fell through to the landing page',
      );
      if (route == null) {
        expect(
          opened.skip(legacyBefore),
          [(gameType, id(gameType))],
          reason: '$gameType\'s row opened nothing',
        );
        expect(find.byType(GamesHubScreen), findsOneWidget);
      } else {
        expect(find.text(route), findsOneWidget, reason: gameType);
        expect(opened, hasLength(legacyBefore), reason: gameType);
        await tester.tap(find.byType(BackButton));
        await settleBack(tester);
        expect(row, findsOneWidget, reason: gameType);
      }
    }
    expect(opened, hasLength(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('says nothing under Games while the name is unknown', (
    tester,
  ) async {
    await pumpHub(tester, partnerName: null);
    // Only the section heading: no subtitle repeating it a few lines above.
    // The control is "says who to play with".
    expect(find.text('Play together'), findsOneWidget);
    expect(find.textContaining('Play with'), findsNothing);
  });

  testWidgets('nothing moves when the partner\'s name arrives', (tester) async {
    // The subtitle's line is held while the name is unknown, so the name
    // arriving does not push the games down under a finger.
    await pumpHub(tester, partnerName: null);
    expect(find.textContaining('Play with'), findsNothing);
    final unknown = tester.getTopLeft(find.text('Play together')).dy;

    await tester.pumpWidget(const SizedBox());
    await pumpHub(tester);
    // The control: the name is drawn this time.
    expect(find.text('Play with Ama'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Play together')).dy, unknown);
  });

  testWidgets('says who to play with', (tester) async {
    await pumpHub(tester);
    expect(find.text('Play with Ama'), findsOneWidget);
    expect(find.text('Play together'), findsOneWidget);
  });

  testWidgets('In play is not shown when nothing is in progress', (
    tester,
  ) async {
    // Stands in for the sheet's "neither section appears when both lists
    // are empty".
    await pumpHub(tester);
    expect(find.text('In play'), findsNothing);
    expect(find.text('Play together'), findsOneWidget);

    // The control: a game the partner starts arrives with its event.
    activeRows = [_row('s1', 'truth_or_dare')];
    events.add(null);
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('In play'), findsOneWidget);
  });

  testWidgets('says whose turn it is, live', (tester) async {
    // Review Focus 2.
    final live = StreamController<GameCardState?>();
    addTearDown(() => unawaited(live.close()));
    activeRows = [_row('s1', 'truth_or_dare')];
    cardStreams['s1'] = live.stream;
    await pumpHub(tester);

    live.add(
      _card(status: 'active', viewerAnswered: false, partnerAnswered: true),
    );
    await pumpCard(tester);
    expect(find.text('Your turn'), findsOneWidget);

    live.add(
      _card(status: 'active', viewerAnswered: true, partnerAnswered: false),
    );
    await pumpCard(tester);
    expect(find.text('Waiting for Ama'), findsOneWidget);
    expect(find.text('Your turn'), findsNothing);
  });

  group('whose move on an In play row', () {
    /// The words drawn inside [row], its name included.
    List<String> wordsIn(WidgetTester tester, Finder row) => [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: row, matching: find.byType(Text)),
      ))
        text.data ?? '',
    ];

    testWidgets('an In play row says Your turn only when the server names the '
        'viewer', (tester) async {
      final live = StreamController<GameCardState?>();
      addTearDown(() => unawaited(live.close()));
      activeRows = [_row('s1', 'truth_or_dare')];
      cardStreams['s1'] = live.stream;
      await pumpHub(tester, routes: truthOrDareStandIns());

      // The server names the viewer: the control, and the proof the card
      // landed.
      live.add(
        _card(status: 'active', viewerAnswered: false, partnerAnswered: true),
      );
      await pumpCard(tester);
      expect(wordsIn(tester, sessionRow('s1')), ['Truth or Dare', 'Your turn']);

      // The same session, a card that names nobody.
      live.add(_card(status: 'active'));
      await pumpCard(tester);
      expect(wordsIn(tester, sessionRow('s1')), ['Truth or Dare']);
      expect(find.text('Your turn'), findsNothing);
      expect(find.textContaining('Waiting'), findsNothing);

      // And the row still opens the game.
      await tester.tap(sessionRow('s1'));
      await settleRoute(tester);
      expect(find.text('opened:truthOrDareSessionRouter:s1'), findsOneWidget);
    });

    testWidgets('between Truth or Dare rounds the waited-on partner reads Your '
        'turn and the other Waiting for Ama', (tester) async {
      final rows = whoseMoveRows.where((r) => r.block == 'tod_answered');
      expect(rows, hasLength(2));
      final reader = rows.singleWhere((r) => r.partner == true);
      final answerer = rows.singleWhere((r) => r.viewer == true);
      GameCardState cardOf(WhoseMoveRow row) => GameCardState(
        gameType: row.gameType,
        status: row.sessionStatus,
        currentTurnUserId: null,
        winnerUserId: null,
        currentRound: 1,
        totalRounds: 10,
        viewerAnswered: row.viewer,
        partnerAnswered: row.partner,
      );

      // The reader's hub.
      activeRows = [_row('s1', 'truth_or_dare')];
      cards['s1'] = cardOf(reader);
      await pumpHub(tester);
      expect(wordsIn(tester, sessionRow('s1')), ['Truth or Dare', 'Your turn']);

      // The answerer's hub, on a phone of its own: nothing kept from the
      // reader's.
      await tester.pumpWidget(const SizedBox());
      cards['s1'] = cardOf(answerer);
      await pumpHub(tester);
      expect(wordsIn(tester, sessionRow('s1')), [
        'Truth or Dare',
        'Waiting for Ama',
      ]);
      expect(find.text('Your turn'), findsNothing);
    });

    testWidgets('when the card names nobody (no row, a failed read, a missing '
        'flag, (true, true)), every In play row is silent and still opens its '
        'game', (tester) async {
      // The control, a row that says Your turn, is the first test of this
      // group.
      activeRows = [
        _row('s-tot', 'this_or_that'),
        _row('s-tod', 'truth_or_dare'),
        _row('s-36', '36_questions'),
        _row('s-wh', 'word_hunt'),
        _row('s-sn', 'snakes_and_ladders'),
      ];
      // The round state's read answered no row or failed: no flags.
      cards['s-tot'] = _card(status: 'active');
      cards['s-tod'] = _card(
        status: 'active',
        viewerAnswered: true,
        partnerAnswered: true,
      );
      cards['s-36'] = _card(status: 'active', viewerAnswered: false);
      // The card itself failed.
      cardStreams['s-wh'] = Stream.error(Exception('offline'));
      // No session row.
      cards['s-sn'] = null;
      final wordHunt = FakeWordHuntGateway(
        hunt: const WordHuntFacts(started: true),
      );
      await pumpHub(
        tester,
        routes: [
          ...truthOrDareStandIns(),
          ...thirtySixStandIns(),
          ...wordHuntStandIns(),
          ...snakesStandIns(),
        ],
        overrides: [
          ...wordHuntOverrides(gateway: wordHunt),
          ...snakesOverrides(gateway: FakeSnakesGateway()),
        ],
      );
      await pumpCard(tester);

      final opens = {
        's-tot': ('This or That', 'opened:thisOrThatSessionRouter:s-tot'),
        's-tod': ('Truth or Dare', 'opened:truthOrDareSessionRouter:s-tod'),
        's-36': ('36 Questions', 'opened:thirtySixSession:s-36'),
        's-wh': ('Word Hunt', wordHuntOpened('s-wh')),
        's-sn': ('Snakes and Ladders', snakesOpened('s-sn')),
      };
      expect(opens, hasLength(5));
      for (final MapEntry(key: id, value: (title, _)) in opens.entries) {
        expect(wordsIn(tester, sessionRow(id)), [title], reason: id);
      }
      expect(find.text('Your turn'), findsNothing);
      expect(find.textContaining('Waiting'), findsNothing);

      for (final MapEntry(key: id, value: (_, opened)) in opens.entries) {
        await tester.tap(sessionRow(id));
        await settleRoute(tester);
        await tester.pump();
        expect(find.text(opened), findsOneWidget, reason: id);
        await tester.tap(find.byType(BackButton));
        await settleBack(tester);
        expect(sessionRow(id), findsOneWidget, reason: id);
      }
      expect(opened, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets("a row with no line is read as the game's name alone", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      activeRows = [_row('s1', 'truth_or_dare'), _row('s2', 'this_or_that')];
      cards['s1'] = _card(status: 'active');
      // The control: a row the server named the viewer on.
      cards['s2'] = GameCardState(
        gameType: 'this_or_that',
        status: 'active',
        currentTurnUserId: null,
        winnerUserId: null,
        currentRound: null,
        totalRounds: null,
        viewerAnswered: false,
        partnerAnswered: true,
      );
      await pumpHub(tester);

      final silent = tester.getSemantics(sessionRow('s1'));
      expect(silent.label, 'Truth or Dare');
      expect(silent.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(silent.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(
        tester.getSemantics(sessionRow('s2')).label,
        'This or That, Your turn',
      );
      handle.dispose();
    });

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final size in const [Size(320, 568), Size(360, 640)]) {
        testWidgets('rows with a line and rows with none fit at '
            '${size.width.toInt()}x${size.height.toInt()}'
            '${fitThemeSuffix(themeName, theme)}', (tester) async {
          activeRows = [
            _row('s1', 'truth_or_dare'),
            _row('s2', 'this_or_that'),
            _row('s3', '36_questions'),
          ];
          // A line, no line, and a waiting line with a long name.
          cards['s1'] = _card(
            status: 'active',
            viewerAnswered: false,
            partnerAnswered: true,
          );
          cards['s2'] = _card(status: 'active');
          cards['s3'] = _card(
            status: 'active',
            viewerAnswered: true,
            partnerAnswered: false,
          );
          await pumpHub(
            tester,
            surface: size,
            theme: theme,
            partnerName: 'Bartholomew-James',
          );
          await pumpCard(tester);
          expect(tester.takeException(), isNull);

          final rows = ['s1', 's2', 's3'];
          expect(rows, isNotEmpty);
          for (final id in rows) {
            final rect = tester.getRect(sessionRow(id));
            expect(rect.left, greaterThanOrEqualTo(0), reason: id);
            expect(rect.right, lessThanOrEqualTo(size.width), reason: id);
            for (final text in find
                .descendant(of: sessionRow(id), matching: find.byType(Text))
                .evaluate()) {
              final words = tester.getRect(
                find.byElementPredicate((e) => e == text),
              );
              expect(
                rect.inflate(0.5).contains(words.topLeft) &&
                    rect.inflate(0.5).contains(words.bottomRight),
                isTrue,
                reason: '$id: a label is cut off',
              );
            }
          }
          expect(find.text('Waiting for Bartholomew-James'), findsOneWidget);

          // A row with no line keeps the height its icon gives every row,
          // its name centred on that icon. A row with a line is that height
          // too, or a few pixels more where the theme's line height makes
          // the two lines taller than the icon (the app's theme: 3 px, as a
          // row whose state is loading is today).
          expect(wordsIn(tester, sessionRow('s2')), ['This or That']);
          final silent = tester.getRect(sessionRow('s2')).height;
          final lined = tester.getRect(sessionRow('s1')).height;
          expect(silent, 44 + 2 * 12);
          expect(lined, greaterThanOrEqualTo(silent));
          expect(lined - silent, lessThanOrEqualTo(4));
          if (theme == null) expect(lined, silent);
          final name = tester.getRect(
            find.descendant(
              of: sessionRow('s2'),
              matching: find.text('This or That'),
            ),
          );
          final icon = tester.getRect(
            find.descendant(of: sessionRow('s2'), matching: find.byType(Icon))
                .first,
          );
          expect((name.center.dy - icon.center.dy).abs(), lessThan(1));
        });
      }
    }
  });

  testWidgets('a game whose state is still loading shows no label', (
    tester,
  ) async {
    // landingAction would say "Play" for loading, on a game already under
    // way.
    final live = StreamController<GameCardState?>();
    addTearDown(() => unawaited(live.close()));
    // Paint Ball: a game the shell has not redrawn, so the opener records
    // the tap.
    activeRows = [_row('s1', 'paint_ball')];
    cardStreams['s1'] = live.stream;
    await pumpHub(tester);

    expect(sessionRow('s1'), findsOneWidget);
    expect(find.text('Play'), findsNothing);
    expect(find.text('Your turn'), findsNothing);

    // The control: the label appears once the state does, and the row
    // opened while loading all along.
    await tester.tap(sessionRow('s1'));
    await tester.pump();
    expect(opened, [('paint_ball', 's1')]);
    live.add(_card(status: 'active', turn: 'me'));
    await pumpCard(tester);
    expect(
      find.descendant(of: sessionRow('s1'), matching: find.text('Your turn')),
      findsOneWidget,
    );
  });

  testWidgets('a failed session list still shows the games', (tester) async {
    listFails = true;
    await pumpHub(tester);

    expect(tester.takeException(), isNull);
    for (final title in _launchTitles) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    // The control for its absence is "a game in progress is listed".
    expect(find.text('In play'), findsNothing);
  });

  for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
    testWidgets('the largest text size scrolls and does not overflow'
        '${fitThemeSuffix(themeName, theme)}', (tester) async {
      // Stands in for the sheet's "the sheet grows with large text", and
      // for its tile's tap-target checks: every card and row on screen, at
      // the top and at the bottom of the list, is a labelled 44 dp target.
      final handle = tester.ensureSemantics();
      activeRows = [_row('s1', 'truth_or_dare'), _row('s2', 'mirror')];
      cards['s1'] = _card(status: 'active', turn: 'me');
      cards['s2'] = _card(status: 'active', turn: 'partner');
      await pumpHub(tester, textScale: 2, theme: theme);
      expect(tester.takeException(), isNull);
      // The control: the guidelines below have targets to measure.
      expect(find.bySemanticsLabel('This or That'), findsOneWidget);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.scrollUntilVisible(
        find.text('Never Have I Ever'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Never Have I Ever'), findsOneWidget);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
    testWidgets('at the largest text size cards go one to a row, so no name '
        'breaks mid-word${fitThemeSuffix(themeName, theme)}', (tester) async {
      Rect cardRect(String title) => tester.getRect(
        find.ancestor(of: find.text(title), matching: find.byType(GameHubCard)),
      );

      // The control, at the usual size two to a row, is in "lists the five
      // launch games under Play together".
      await pumpHub(tester, textScale: 2, theme: theme);
      final featured = cardRect('This or That');
      expect(cardRect('Truth or Dare').width, featured.width);
      expect(
        cardRect('36 Questions').top,
        greaterThan(cardRect('Truth or Dare').bottom),
      );
      await tester.scrollUntilVisible(
        find.text('Scenario'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(cardRect('Scenario').width, featured.width);
    });
  }

  testWidgets('everything written on the ground can be read there', (
    tester,
  ) async {
    activeRows = [_row('s1', 'truth_or_dare'), _row('s2', 'mirror')];
    cards['s1'] = _card(status: 'active', turn: 'me');
    cards['s2'] = _card(status: 'active', turn: 'partner');
    await pumpHub(tester);

    final ink = inkOnGround(tester, of: find.byType(GamesHubScreen));
    expect(ink.length, greaterThanOrEqualTo(8));
    for (final piece in ink) {
      expect(piece.contrast, greaterThanOrEqualTo(4.5), reason: piece.text);
    }
  });

  testWidgets('every card\'s words can be read on its colour', (tester) async {
    // Tall enough that every card is built: the list builds lazily.
    await pumpHub(tester, surface: tablet);

    final blocks = find.byKey(
      const ValueKey('game-hub-card-block'),
      skipOffstage: false,
    );
    expect(blocks, findsNWidgets(11));
    var pieces = 0;
    for (final block in blocks.evaluate()) {
      final colour =
          ((block.widget as DecoratedBox).decoration as BoxDecoration).color!;
      final words = find.descendant(
        of: find.byWidget(block.widget),
        matching: find.byType(RichText),
        skipOffstage: false,
      );
      for (final element in words.evaluate()) {
        var onTile = false;
        element.visitAncestorElements((ancestor) {
          if (ancestor.widget is DecoratedBox &&
              ancestor.widget.key == const ValueKey('game-hub-card-block')) {
            return false;
          }
          if (ancestor.widget is GameTile) {
            onTile = true;
            return false;
          }
          return true;
        });
        if (onTile) continue;
        final rich = element.widget as RichText;
        final text = rich.text.toPlainText();
        final ink = Color.alphaBlend(rich.text.style!.color!, colour);
        pieces++;
        expect(
          contrast(ink, colour),
          greaterThanOrEqualTo(4.5),
          reason: '"$text" on ${colour.toARGB32().toRadixString(16)}',
        );
      }
    }
    // Eleven titles and the featured tagline.
    expect(pieces, 12);
  });

  testWidgets('every card can be activated by a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHub(tester);

    final node = tester.getSemantics(find.bySemanticsLabel('Word Hunt'));
    expect(
      node,
      matchesSemantics(label: 'Word Hunt', isButton: true, hasTapAction: true),
    );
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.tap,
        viewId: tester.view.viewId,
        nodeId: node.id,
      ),
    );
    await settleRoute(tester);

    expect(find.text('opened:gameLanding:word_hunt'), findsOneWidget);
    handle.dispose();
  });

  group('coming back to the hub', () {
    testWidgets('reads the session list again', (tester) async {
      await pumpHub(tester);
      // The control: read once, and covering the hub does not read it.
      expect(listReads, 1);

      await tester.tap(find.text('Truth or Dare'));
      await settleRoute(tester);
      expect(find.text('opened:gameLanding:truth_or_dare'), findsOneWidget);
      expect(listReads, 1, reason: 'covered, not back yet');

      activeRows = [_row('s1', 'truth_or_dare')];
      await tester.tap(find.byType(BackButton));
      await settleBack(tester);

      expect(listReads, 2);
      expect(find.text('In play'), findsOneWidget);
    });

    testWidgets('a relationship read that failed is read again, and the games '
        'in progress appear', (tester) async {
      // Opened once with no network: the relationship read fails, and is
      // kept, error and all, for the rest of the app run unless dropped.
      // The list reads it the way the app's own list does.
      var relationshipReads = 0;
      var relationshipFails = true;
      useSurface(tester, phone);
      events = StreamController<void>();
      addTearDown(() => unawaited(events.close()));
      await tester.pumpWidget(
        gameRouterHost(
          home: const GamesHubScreen(),
          prefs: await testPrefs(),
          overrides: [
            currentRelationshipIdProvider.overrideWith((ref) async {
              relationshipReads++;
              if (relationshipFails) throw Exception('offline');
              return 'rel-1';
            }),
            activeGamesProvider.overrideWith((ref) async {
              listReads++;
              final relationshipId = await ref.read(
                currentRelationshipIdProvider.future,
              );
              if (relationshipId == null) return const [];
              return List.of(activeRows);
            }),
            gameCardProvider.overrideWith(
              (ref, id) => Stream.value(cards[id]),
            ),
            gameSessionEventsProvider.overrideWith((ref) => events.stream),
            currentUserIdProvider.overrideWithValue('me'),
            gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(relationshipReads, 1);
      expect(find.text('In play'), findsNothing);

      // The network is back, and a game is under way.
      relationshipFails = false;
      activeRows = [_row('s1', 'truth_or_dare')];
      cards['s1'] = _card(status: 'active', turn: 'me');
      await tester.tap(find.text('Truth or Dare'));
      await settleRoute(tester);
      expect(find.text('opened:gameLanding:truth_or_dare'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await settleBack(tester);
      await pumpCard(tester);

      expect(tester.takeException(), isNull);
      expect(relationshipReads, 2);
      expect(listReads, 2);
      expect(find.text('In play'), findsOneWidget);
      expect(
        find.descendant(of: sessionRow('s1'), matching: find.text('Your turn')),
        findsOneWidget,
      );
    });

    testWidgets('re-reading does not throw with another reader of the list', (
      tester,
    ) async {
      // Invalidating while the tree builds throws when something else
      // watches the provider; the re-read waits for the frame to end.
      await pumpHub(
        tester,
        home: const Column(
          children: [Expanded(child: GamesHubScreen()), _OutsideReader()],
        ),
      );
      expect(find.text('outside:0'), findsOneWidget);

      await tester.tap(find.text('Truth or Dare'));
      await settleRoute(tester);
      activeRows = [_row('s1', 'truth_or_dare')];
      await tester.tap(find.byType(BackButton));
      await settleBack(tester);

      expect(tester.takeException(), isNull);
      expect(listReads, 2);
      expect(find.text('outside:1'), findsOneWidget);
    });

    testWidgets('a partner renamed while a game was open is named anew when '
        'the hub is in front again', (tester) async {
      var name = 'Ama';
      await pumpHub(tester, partnerNameNow: () => name);
      expect(find.text('Play with Ama'), findsOneWidget);

      await tester.tap(find.text('Truth or Dare'));
      await settleRoute(tester);
      expect(find.text('opened:gameLanding:truth_or_dare'), findsOneWidget);
      name = 'Amara';
      await tester.tap(find.byType(BackButton));
      await settleBack(tester);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Play with Amara'), findsOneWidget);
      expect(find.text('Play with Ama'), findsNothing);
    });

    group('another account on the same phone', () {
      // 'a' (partner Bea) signs out and 'b' (partner Ama) signs in, both
      // on this phone, through the app's sign-in. The games' account id is
      // the one that ships; each read below watches it, as the real ones
      // do (pinned in game_account_test.dart).
      late AuthSwitch auth;
      late ValueNotifier<bool> hubShown;
      late int relationshipReads;
      late int cardReads;
      late Map<String, GameCardState> cardFor;
      late Map<String, StreamController<GameCardState?>> heldCardFor;
      late Map<String, List<Map<String, dynamic>>> gamesOf;

      setUp(() {
        auth = AuthSwitch('a');
        addTearDown(auth.close);
        hubShown = ValueNotifier(true);
        relationshipReads = 0;
        cardReads = 0;
        cardFor = {};
        heldCardFor = {};
        gamesOf = {};
      });

      Future<void> pumpSwitchingHub(
        WidgetTester tester, {
        bool outsideReader = false,
      }) async {
        useSurface(tester, phone);
        await tester.pumpWidget(
          gameRouterHost(
            home: Column(
              children: [
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: hubShown,
                    builder:
                        (context, shown, _) =>
                            shown
                                ? const GamesHubScreen()
                                : const Scaffold(body: Text('signed out')),
                  ),
                ),
                if (outsideReader) const _OutsideAccountReader(),
              ],
            ),
            prefs: await testPrefs(),
            overrides: [
              ...auth.overrides,
              currentRelationshipIdProvider.overrideWith((ref) async {
                relationshipReads++;
                return 'rel-${ref.watch(currentUserIdProvider)}';
              }),
              activeGamesProvider.overrideWith((ref) async {
                listReads++;
                ref.watch(currentUserIdProvider);
                final relationshipId = await ref.read(
                  currentRelationshipIdProvider.future,
                );
                return List.of(gamesOf[relationshipId] ?? const []);
              }),
              gameCardProvider.overrideWith((ref, id) {
                // The real card holds its read for 30 seconds after its
                // last watcher: a sign-out and a sign-in fit inside that.
                ref.keepAlive();
                final account = ref.watch(currentUserIdProvider);
                cardReads++;
                final held = heldCardFor[account];
                if (held != null) return held.stream;
                return Stream.value(cardFor[account]);
              }),
              gameSessionEventsProvider.overrideWith((ref) {
                final channel = StreamController<void>();
                ref.onDispose(channel.close);
                return channel.stream;
              }),
              gamePartnerNameProvider.overrideWith((ref) async {
                final account = ref.watch(currentUserIdProvider);
                return account == null ? null : (account == 'a' ? 'Bea' : 'Ama');
              }),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump();
      }

      /// The first account leaves the hub and signs out; the second signs
      /// in and opens it.
      Future<void> switchAccount(WidgetTester tester) async {
        hubShown.value = false;
        await tester.pump();
        expect(find.text('signed out'), findsOneWidget);
        auth.signOut();
        await tester.pump();
        auth.signIn('b');
        hubShown.value = true;
        // The hub's first frame, its check after it, then the reads for
        // the second account and the frames that draw them.
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }
      }

      testWidgets('a second account sees its own partner\'s name when the '
          'first had no game in progress', (tester) async {
        // Review I1: nothing but the name was ever read for the first
        // account.
        await pumpSwitchingHub(tester);
        // The control: the first account's hub, with no game in progress.
        expect(find.text('Play with Bea'), findsOneWidget);
        expect(find.text('In play'), findsNothing);

        await switchAccount(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('Play with Ama'), findsOneWidget);
        expect(find.text('Play with Bea'), findsNothing);
      });

      testWidgets('a row being read for another account says nothing, then '
          'the new account\'s move', (tester) async {
        gamesOf['rel-a'] = [_row('s1', 'truth_or_dare')];
        gamesOf['rel-b'] = [_row('s1', 'truth_or_dare')];
        cardFor['a'] = _card(
          status: 'active',
          viewerAnswered: true,
          partnerAnswered: false,
        );
        final held = StreamController<GameCardState?>();
        addTearDown(() => unawaited(held.close()));
        heldCardFor['b'] = held;
        await pumpSwitchingHub(tester);
        expect(
          find.descendant(
            of: sessionRow('s1'),
            matching: find.text('Waiting for Bea'),
          ),
          findsOneWidget,
        );

        // Replaced while the hub is on screen: the card reloads for b.
        auth.signIn('b');
        for (var i = 0; i < 4; i++) {
          await tester.pump();
        }
        expect(cardReads, 2, reason: 'the card is being read for b');
        expect(sessionRow('s1'), findsOneWidget);
        expect(find.textContaining('Waiting'), findsNothing);
        expect(find.text('Your turn'), findsNothing);

        held.add(
          _card(status: 'active', viewerAnswered: false, partnerAnswered: true),
        );
        await pumpCard(tester);
        expect(tester.takeException(), isNull);
        expect(
          find.descendant(
            of: sessionRow('s1'),
            matching: find.text('Your turn'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('a second account on the same phone sees its own games '
          'when the hub opens', (tester) async {
        // Review Focus 18.
        gamesOf['rel-a'] = [_row('s-a', 'truth_or_dare')];
        gamesOf['rel-b'] = [_row('s-b', 'this_or_that')];
        cardFor['a'] = _card(status: 'active', turn: 'a');
        cardFor['b'] = _card(status: 'active', turn: 'b');
        await pumpSwitchingHub(tester);
        // The control: the first account's hub.
        expect(find.text('Play with Bea'), findsOneWidget);
        expect(sessionRow('s-a'), findsOneWidget);
        expect(relationshipReads, 1);

        await switchAccount(tester);

        expect(tester.takeException(), isNull);
        expect(relationshipReads, 2);
        expect(find.text('Play with Ama'), findsOneWidget);
        expect(find.text('Play with Bea'), findsNothing);
        expect(sessionRow('s-b'), findsOneWidget);
        expect(sessionRow('s-a'), findsNothing);
      });

      testWidgets("a card read for the first account as waiting does not "
          "shut the second out: its row is read again and says Your turn", (
        tester,
      ) async {
        gamesOf['rel-a'] = [_row('s1', 'truth_or_dare')];
        gamesOf['rel-b'] = [_row('s1', 'truth_or_dare')];
        cardFor['a'] = _card(
          status: 'active',
          viewerAnswered: true,
          partnerAnswered: false,
        );
        cardFor['b'] = _card(
          status: 'active',
          viewerAnswered: false,
          partnerAnswered: true,
        );
        await pumpSwitchingHub(tester);
        // The control: the first account waits on its partner.
        expect(
          find.descendant(
            of: sessionRow('s1'),
            matching: find.text('Waiting for Bea'),
          ),
          findsOneWidget,
        );
        expect(cardReads, 1);

        await switchAccount(tester);

        expect(tester.takeException(), isNull);
        expect(cardReads, 2, reason: 'the card was read again for b');
        expect(
          find.descendant(
            of: sessionRow('s1'),
            matching: find.text('Your turn'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Waiting'), findsNothing);
      });

      testWidgets('an account changed while the hub is on screen throws '
          'nothing and is followed', (tester) async {
        // Something outside the hub watches the account and the list: a
        // provider changed while the tree builds would throw.
        gamesOf['rel-a'] = [_row('s-a', 'truth_or_dare')];
        gamesOf['rel-b'] = [_row('s-b', 'this_or_that')];
        await pumpSwitchingHub(tester, outsideReader: true);
        expect(find.text('outside:a:1'), findsOneWidget);
        expect(find.text('Play with Bea'), findsOneWidget);

        // Replaced with no sign-out, as a sign-in link does.
        auth.signIn('b');
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }

        expect(tester.takeException(), isNull);
        // The positive control: the account was followed.
        expect(find.text('outside:b:1'), findsOneWidget);
        expect(find.text('Play with Ama'), findsOneWidget);
        expect(sessionRow('s-b'), findsOneWidget);
      });
    });
  });

  group('one screen per tap', () {
    testWidgets('two taps on a card in the same frame open one screen', (
      tester,
    ) async {
      await pumpHub(tester);

      await tester.tap(find.text('Truth or Dare'));
      await tester.tap(find.text('Truth or Dare'));
      await settleRoute(tester);

      expect(
        find.text('opened:gameLanding:truth_or_dare', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('a tap one frame later lands on the opened screen', (
      tester,
    ) async {
      // The control for the test above: once the push has landed, the
      // pushed screen takes the tap.
      await pumpHub(tester);

      await tester.tap(find.text('Truth or Dare'));
      await tester.pump();
      await tester.tap(find.text('Truth or Dare'), warnIfMissed: false);
      await settleRoute(tester);

      expect(find.text('opened:gameLanding:truth_or_dare'), findsOneWidget);
      expect(
        find.text('opened:gameLanding:truth_or_dare', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('two taps on a game in play in the same frame open it once', (
      tester,
    ) async {
      // Paint Ball: a game the shell has not redrawn, so the opener records
      // the taps.
      activeRows = [_row('s1', 'paint_ball')];
      cards['s1'] = _card(status: 'active', turn: 'me');
      await pumpHub(tester);

      await tester.tap(sessionRow('s1'));
      await tester.tap(sessionRow('s1'));
      await tester.pump();
      expect(opened, [('paint_ball', 's1')]);

      // The control: the recorder opens nothing, so the hub is still in
      // front a frame later and the same tap opens it again.
      await tester.pump();
      await tester.tap(sessionRow('s1'));
      await tester.pump();
      expect(opened, [('paint_ball', 's1'), ('paint_ball', 's1')]);
    });
  });

  test('a card\'s words are dark where white would not read', () {
    // White is under 4.5:1 on every launch colour; GameTheme.tileInk is not.
    expect(GameColors.all, isNotEmpty);
    for (final colour in GameColors.all) {
      expect(contrast(hubCardInk(colour), colour), greaterThanOrEqualTo(4.5));
    }
    expect(hubCardInk(GameColors.comingSoon), GameTheme.onGround);
  });
}
