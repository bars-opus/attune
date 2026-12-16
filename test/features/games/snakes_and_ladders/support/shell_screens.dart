import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_game_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_test_support.dart';
import '../../platform/support/shell_screen.dart';
import 'snakes_fakes.dart';
import 'snakes_landing_support.dart';
import '../../support/en.dart';

/// What a screen's [GameShellScreen.then] is handed: the tester, the fake
/// server and the live stream the screen was pumped over (made when it was
/// pumped).
typedef SnakesThen =
    Future<void> Function(
      WidgetTester tester,
      FakeSnakesGateway gateway,
      ControlledLive live,
    );

/// The real session router, [SnakesGameScreen], over [game] (null: no such
/// game), opened on [sessionId] (null: the route with no session) for
/// [signedIn] (null: signed out), with the partner named [partnerName].
///
/// The fake server, its live stream and the clock of a roll's tumble (the
/// test binding's own) are made when the screen is pumped, inside the test,
/// and checked and closed with it (every hold, failure and die must have
/// been used). [arrange] sets the server up before anything is read; [then]
/// acts on the screen once it has come to rest. The tutorial is seen unless
/// [coached].
///
/// Hosted by `pumpGameScreen` (or [pumpSnakesScreen]) as the MaterialApp's
/// home: nothing pumped here navigates by name (no Play again that works, no
/// route with no session that finds nothing, no leave that went through
/// from a page), so no GoRouter is needed.
GameShellScreen snakesRouterScreen(
  SnakesFacts? game, {
  String? partnerName = 'Ama',
  String? signedIn = snakesMe,
  String? sessionId = 's1',
  bool coached = false,
  void Function(FakeSnakesGateway gateway)? arrange,
  SnakesThen? then,
}) {
  late FakeSnakesGateway gateway;
  late ControlledLive live;
  return (
    build:
        () => SnakesGameScreen(
          relationshipId: snakesRelationship,
          sessionId: sessionId,
        ),
    overrides: () {
      gateway = FakeSnakesGateway(game: game);
      arrange?.call(gateway);
      addTearDown(gateway.verifyAllUsed);
      live = ControlledLive();
      addTearDown(live.close);
      final binding = TestWidgetsFlutterBinding.instance;
      return [
        ...snakesOverrides(
          gateway: gateway,
          signedIn: signedIn,
          partnerName: partnerName,
          live: live,
        ),
        // The tumble's 600 ms on the test's own clock: it passes as the
        // test pumps, and only then.
        snakesClockProvider.overrideWithValue(() {
          final start = binding.clock.now();
          return () => binding.clock.now().difference(start);
        }),
        if (!coached) tutorialsSeen(),
      ];
    },
    then: then == null ? null : (tester) => then(tester, gateway, live),
  );
}

/// Snakes and Ladders' landing page over the couple's games as [arrange]
/// sets them (none by default), with the partner named [partnerName]. Its
/// reads, live stream and session events are made when it is pumped, and
/// closed with it.
GameShellScreen snakesLandingScreen({
  String? partnerName = 'Ama',
  void Function(FakeSnakesGateway gateway)? arrange,
  SnakesThen? then,
}) {
  late FakeSnakesGateway gateway;
  late ControlledLive live;
  return (
    build: () => const GameLandingPage(gameType: 'snakes_and_ladders'),
    overrides: () {
      gateway = FakeSnakesGateway(game: null);
      arrange?.call(gateway);
      addTearDown(gateway.verifyAllUsed);
      live = ControlledLive();
      addTearDown(live.close);
      final events = StreamController<void>.broadcast();
      addTearDown(events.close);
      return snakesLandingOverrides(
        gateway: gateway,
        live: live,
        events: events,
        partnerName: partnerName,
      );
    },
    then: then == null ? null : (tester) => then(tester, gateway, live),
  );
}

/// The screens of [snakesPlayScreens] that are judged in motion: pumped
/// with motion on, never settled, each caught part-way through its move.
/// Pumped with reduce motion on, each is its move at its end, said.
const Set<String> snakesMovingScreens = {
  'play_mid_walk',
  'play_mid_slide',
  'play_replay',
};

/// Pumps [name], one of [snakesPlayScreens], on [size]: with reduce motion
/// on and settled (`pumpGameScreen`), unless it is one of
/// [snakesMovingScreens] and [reduceMotion] is not forced on -- then with
/// motion on, a few frames pumped by duration and never settled (a move in
/// play, the partner's waiting mark, breathe for ever).
Future<void> pumpSnakesScreen(
  WidgetTester tester,
  String name,
  GameShellScreen screen, {
  Size size = phone,
  double textScale = 1,
  ThemeData? theme,
  bool? reduceMotion,
}) async {
  final still = reduceMotion ?? !snakesMovingScreens.contains(name);
  if (still) {
    await pumpGameScreen(
      tester,
      screen,
      size: size,
      textScale: textScale,
      theme: theme,
    );
    return;
  }
  useSurface(tester, size);
  await tester.pumpWidget(
    gameHost(
      screen.build(),
      prefs: await testPrefs(),
      textScale: textScale,
      overrides: screen.overrides(),
      theme: theme,
    ),
  );
  // The gate draws loading in its first frame and asks after it; the read
  // lands; the board's first frame. Every moving screen is the board.
  for (
    var i = 0;
    i < 6 && find.byType(SnakesTileBoard).evaluate().isEmpty;
    i++
  ) {
    await tester.pump();
  }
  expect(find.byType(SnakesTileBoard), findsOneWidget);
  await screen.then?.call(tester);
}

/// Whether the screen on show was pumped with reduce motion on.
bool snakesStill(WidgetTester tester) =>
    MediaQuery.of(
      tester.element(find.byType(Navigator).first),
    ).disableAnimations;

/// The board on the play screen.
SnakesTileBoard snakesBoardOf(WidgetTester tester) =>
    tester.widget<SnakesTileBoard>(find.byType(SnakesTileBoard));

/// The token in motion on the board, if any.
SnakesMovingToken? snakesMoving(WidgetTester tester) =>
    snakesBoardOf(tester).moving?.value;

Finder _primary(String label) => find.widgetWithText(GamePrimaryButton, label);
Finder _secondary(String label) =>
    find.widgetWithText(GameSecondaryButton, label);
Finder _inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

/// Taps the die, ready.
Future<void> snakesTapDie(WidgetTester tester) async {
  final die = find.byType(SnakesDieTile);
  expect(tester.widget<SnakesDieTile>(die).look, SnakesDieLook.ready);
  // The shortest throw (the die is pulled and let go: owner 2026-12-14).
  tester.widget<SnakesDieTile>(die).onRoll!(0);
  await tester.pump();
}

/// The gear's Support page, and Leave game on it: the question asked.
Future<void> snakesAskToLeave(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(GameStrings.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(GameStrings.support));
  await tester.pumpAndSettle();
  await tester.tap(find.text(SnakesStrings.endThisGame(en)));
  await tester.pumpAndSettle();
  expect(find.text(SnakesStrings.leaveTitle(en)), findsOneWidget);
}

/// The board in play: my roll, nobody has rolled. Both tokens at the start.
const SnakesFacts snakesFresh = SnakesFacts();

/// I rolled 3 (round 1), Ama rolled 5 (round 2): my roll, round 3.
final SnakesFacts snakesMyTurn = const SnakesFacts().after([3, 5]);

/// I rolled 3 (round 1): Ama's roll, round 2.
final SnakesFacts snakesTheirTurn = const SnakesFacts().after([3]);

/// My roll, me on 94: exactly 6 reaches 100.
const SnakesFacts snakesFrom94 = SnakesFacts(
  positionA: 40,
  positionB: 94,
  currentRound: 9,
);

/// My roll, me on 12: a 4 lands on the snake at 16 and slides to 6.
const SnakesFacts snakesOn12 = SnakesFacts(
  positionA: 30,
  positionB: 12,
  currentRound: 9,
);

/// Ama on 99 rolled 6: 100, 99, 98, 97, 96, 95, and the snake at 95 to 75 --
/// the longest sentence the game says ("{Name} rolled 6, turned back from
/// 100 and slid down to 75."). 99 is reached by the ladder 80 to 99. My
/// roll.
final SnakesFacts snakesLongestMove = const SnakesFacts(
  positionA: 99,
  positionB: 40,
  currentRound: 9,
  currentTurn: snakesPartner,
).after([6]);

const SnakesFacts snakesMyInvitation = SnakesFacts.invited(from: snakesMe);
const SnakesFacts snakesTheirInvitation = SnakesFacts.invited();

/// I reached 100: I was on 97 and rolled 3.
final SnakesFacts snakesIWon = const SnakesFacts(
  positionA: 40,
  positionB: 97,
  currentRound: 9,
).after([3]);

/// Ama reached 100: she was on 97 and rolled 3.
final SnakesFacts snakesTheyWon = const SnakesFacts(
  positionA: 97,
  positionB: 40,
  currentRound: 9,
  currentTurn: snakesPartner,
).after([3]);

/// A completed game whose winner is neither partner: defensive.
final SnakesFacts snakesNobodyWon = snakesMyTurn.copyWith(
  status: 'completed',
  currentTurn: null,
  winner: 'someone-else',
);

/// A game left after its rolls: I was on 3, Ama on 5.
final SnakesFacts snakesEnded = snakesMyTurn.copyWith(
  status: 'abandoned',
  currentTurn: null,
);

/// An invitation that ended before anyone joined.
final SnakesFacts snakesEndedUnplayed = snakesTheirInvitation.copyWith(
  status: 'abandoned',
);

/// When the couple's games in [snakesPastGamesScreen] were completed: at
/// local noon, held in UTC, so a row (which prints the local time) reads the
/// same day and 12:00 PM wherever the test runs.
final List<DateTime> snakesPastDates = [
  DateTime(2026, 11, 27, 12).toUtc(),
  DateTime(2026, 11, 20, 12).toUtc(),
  DateTime(2026, 11, 12, 12).toUtc(),
];

/// [snakesIWon], completed at the first of [snakesPastDates].
final SnakesFacts snakesLastFinished = snakesIWon.copyWith(
  completedAt: snakesPastDates.first.difference(snakesEpoch),
);

/// The invitation, with [write] tapped and failing: the failure line over
/// its buttons.
GameShellScreen snakesInvitationFailed(
  SnakesFacts game, {
  required String write,
  required String failure,
  String? partnerName = 'Ama',
}) => snakesRouterScreen(
  game,
  partnerName: partnerName,
  arrange:
      (gateway) => gateway.failNext(
        write == SnakesStrings.join(en) ? 'acceptSession' : 'declineSession',
        Exception('offline'),
      ),
  then: (tester, gateway, live) async {
    // The control: nothing has failed yet.
    expect(find.text(failure), findsNothing);
    await tester.tap(find.text(write));
    await tester.pumpAndSettle();
    expect(find.text(failure), findsOneWidget);
  },
);

/// The invitation, with [write] tapped and its decline held: the working
/// ring over its buttons. The hold is a Completer made as the screen is
/// pumped, inside the test, and never let go.
GameShellScreen snakesInvitationWorking(
  SnakesFacts game, {
  required String write,
  String? partnerName = 'Ama',
}) => snakesRouterScreen(
  game,
  partnerName: partnerName,
  arrange: (gateway) => gateway.holdNext('declineSession', Completer<void>()),
  then: (tester, gateway, live) async {
    await tester.tap(find.text(write));
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
  },
);

/// The play screen on [game], a roll tried and failing: the failure line
/// under the positions.
GameShellScreen snakesRollFailed({
  SnakesFacts? game,
  String? partnerName = 'Ama',
}) => snakesRouterScreen(
  game ?? snakesMyTurn,
  partnerName: partnerName,
  arrange:
      (gateway) => gateway.failNext('rollDie', snakesRefusal('SERVER_ERROR')),
  then: (tester, gateway, live) async {
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
    await snakesTapDie(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('rollDie'), 1);
    expect(find.text(SnakesStrings.rollFailed(en)), findsOneWidget);
  },
);

/// The play screen with the tutorial over it, the first time the die is
/// mine.
GameShellScreen snakesPlayTutorial({String? partnerName = 'Ama'}) =>
    snakesRouterScreen(
      snakesFresh,
      partnerName: partnerName,
      coached: true,
      then: (tester, gateway, live) async {
        expect(find.text(SnakesStrings.coach(en).first), findsOneWidget);
      },
    );

/// The result, a Play again tapped and failing: the failure line brought
/// into view.
GameShellScreen snakesPlayAgainFailed({String? partnerName = 'Ama'}) =>
    snakesRouterScreen(
      snakesTheyWon,
      partnerName: partnerName,
      then: (tester, gateway, live) async {
        expect(find.text(GameStrings.couldNotStart), findsNothing);
        gateway.failNext('createSession', Exception('offline'));
        await tester.tap(_primary(GameStrings.playAgain));
        await tester.pumpAndSettle();
        expect(gateway.count('createSession'), 1);
        expect(find.text(GameStrings.couldNotStart), findsOneWidget);
      },
    );

/// The screens the router draws itself, settled under reduced motion: the
/// gate's sign-in, error and error retrying (Try again busy), a game not
/// found, ended after rolls, ended before it was played, and the route with
/// no session whose look-up failed.
Map<String, GameShellScreen> snakesRouterScreens({
  String? partnerName = 'Ama',
}) => {
  'sign_in': snakesRouterScreen(
    snakesMyTurn,
    signedIn: null,
    then: (tester, gateway, live) async {
      expect(find.text(GameStrings.signInToContinue), findsOneWidget);
      expect(gateway.count('getState'), 0, reason: 'nothing is read');
    },
  ),
  'error': snakesRouterScreen(
    snakesMyTurn,
    arrange:
        (gateway) => gateway.failNext('getState', snakesRefusal('INTERNAL')),
    then: (tester, gateway, live) async {
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(_primary(GameStrings.tryAgain), findsOneWidget);
    },
  ),
  'error_retrying': snakesRouterScreen(
    snakesMyTurn,
    arrange:
        (gateway) => gateway.failNext('getState', snakesRefusal('INTERNAL')),
    then: (tester, gateway, live) async {
      gateway.holdNext('getState', Completer<void>());
      await tester.tap(_primary(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(gateway.count('getState'), 2);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(
        tester.widget<GamePrimaryButton>(_primary(GameStrings.tryAgain)).busy,
        isTrue,
      );
    },
  ),
  'not_found': snakesRouterScreen(null),
  'ended': snakesRouterScreen(snakesEnded, partnerName: partnerName),
  'ended_unplayed': snakesRouterScreen(snakesEndedUnplayed),
  'no_session_error': snakesRouterScreen(
    snakesMyInvitation,
    sessionId: null,
    arrange:
        (gateway) =>
            gateway.failNext('getActiveSession', snakesRefusal('INTERNAL')),
    then: (tester, gateway, live) async {
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(_primary(GameStrings.tryAgain), findsOneWidget);
    },
  ),
};

/// The invitation's two faces; each with a write that failed; and each with
/// its decline under way (the working ring).
Map<String, GameShellScreen> snakesInvitationScreens({
  String? partnerName = 'Ama',
}) => {
  'invitation': snakesRouterScreen(
    snakesTheirInvitation,
    partnerName: partnerName,
  ),
  'invitation_sent': snakesRouterScreen(
    snakesMyInvitation,
    partnerName: partnerName,
  ),
  'invitation_join_failed': snakesInvitationFailed(
    snakesTheirInvitation,
    write: SnakesStrings.join(en),
    failure: SnakesStrings.joinFailed(en),
    partnerName: partnerName,
  ),
  'invitation_not_now_failed': snakesInvitationFailed(
    snakesTheirInvitation,
    write: SnakesStrings.notNow(en),
    failure: GameStrings.notThrough,
    partnerName: partnerName,
  ),
  'invitation_cancel_failed': snakesInvitationFailed(
    snakesMyInvitation,
    write: SnakesStrings.cancelInvitation(en),
    failure: GameStrings.notThrough,
    partnerName: partnerName,
  ),
  'invitation_working': snakesInvitationWorking(
    snakesTheirInvitation,
    write: SnakesStrings.notNow(en),
    partnerName: partnerName,
  ),
  'invitation_sent_working': snakesInvitationWorking(
    snakesMyInvitation,
    write: SnakesStrings.cancelInvitation(en),
    partnerName: partnerName,
  ),
};

/// The board in play: my roll, their roll, before any roll (both on the
/// start), from 94, the longest sentence, mid-walk, mid-slide, during a
/// replay, a failed roll, a game that cannot move, while leaving, a failed
/// leave, End this game's question, and the tutorial.
Map<String, GameShellScreen> snakesBoardScreens({String? partnerName = 'Ama'}) {
  GameShellScreen play(
    SnakesFacts game, {
    void Function(FakeSnakesGateway gateway)? arrange,
    SnakesThen? then,
  }) => snakesRouterScreen(
    game,
    partnerName: partnerName,
    arrange: arrange,
    then: then,
  );

  return {
    'play_my_roll': play(snakesMyTurn),
    'play_their_roll': play(snakesTheirTurn),
    'play_no_rolls': play(snakesFresh),
    'play_from_94': play(snakesFrom94),
    'play_longest': play(snakesLongestMove),
    // In motion: my 6 from the start, at its second square.
    'play_mid_walk': play(
      snakesFresh,
      arrange: (gateway) => gateway.dice.add(6),
      then: (tester, gateway, live) async {
        await snakesTapDie(tester);
        if (snakesStill(tester)) {
          await tester.pumpAndSettle();
          expect(find.text('You rolled 6 and moved to 6.'), findsOneWidget);
          return;
        }
        // The tumble's 600 ms, then most of the first step: in its hop.
        await tester.pump(const Duration(milliseconds: 750));
        final token = snakesMoving(tester);
        expect(token, isNotNull, reason: 'mid-walk');
        expect(token!.mine, isTrue);
        expect(token.motion.movement, SnakesMovement.normal);
      },
    ),
    // In motion: my 4 from 12 lands on the snake at 16, sliding to 6.
    'play_mid_slide': play(
      snakesOn12,
      arrange: (gateway) => gateway.dice.add(4),
      then: (tester, gateway, live) async {
        await snakesTapDie(tester);
        if (snakesStill(tester)) {
          await tester.pumpAndSettle();
          expect(find.text('You rolled 4 and slid down to 6.'), findsOneWidget);
          return;
        }
        // 600 + 4 x 220 + 200: the slide begins at 1,680 ms and takes 520.
        await tester.pump(const Duration(milliseconds: 1940));
        final token = snakesMoving(tester);
        expect(token, isNotNull, reason: 'mid-slide');
        expect(token!.motion.movement, SnakesMovement.snake);
      },
    ),
    // In motion: Ama's 5, replayed on opening.
    'play_replay': play(
      snakesMyTurn,
      then: (tester, gateway, live) async {
        if (snakesStill(tester)) {
          expect(
            find.text(
              SnakesStrings.movedTo(en, SnakesStrings.who(en, partnerName), 5, 5),
            ),
            findsOneWidget,
          );
          return;
        }
        // The board lands first (owner 2026-12-14); the replay follows it.
        final intro =
            tester
                .widget<SnakesTileBoard>(find.byType(SnakesTileBoard))
                .intro;
        for (
          var i = 0;
          i < 200 &&
              intro != null &&
              intro.status != AnimationStatus.completed;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pump(const Duration(milliseconds: 160));
        final token = snakesMoving(tester);
        expect(token, isNotNull, reason: 'mid-replay');
        expect(token!.mine, isFalse);
      },
    ),
    'play_roll_failed': snakesRollFailed(partnerName: partnerName),
    'play_not_set_up': play(
      const SnakesFacts(boardVersion: null),
      then: (tester, gateway, live) async {
        await snakesTapDie(tester);
        await tester.pumpAndSettle();
        expect(find.text(SnakesStrings.notSetUp(en)), findsOneWidget);
        expect(_secondary(SnakesStrings.endThisGame(en)), findsOneWidget);
      },
    ),
    'play_leaving': play(
      snakesMyTurn,
      then: (tester, gateway, live) async {
        gateway.holdNext('declineSession', Completer<void>());
        await snakesAskToLeave(tester);
        await tester.tap(_inDialog(SnakesStrings.endGame(en)));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
      },
    ),
    'play_leave_failed': play(
      snakesMyTurn,
      then: (tester, gateway, live) async {
        gateway.failNext('declineSession', Exception('offline'));
        await snakesAskToLeave(tester);
        await tester.tap(_inDialog(SnakesStrings.endGame(en)));
        await tester.pumpAndSettle();
        expect(gateway.count('declineSession'), 1);
        expect(find.text(GameStrings.notThrough), findsOneWidget);
      },
    ),
    'leave_dialog': play(
      snakesMyTurn,
      then: (tester, gateway, live) => snakesAskToLeave(tester),
    ),
    'play_tutorial': snakesPlayTutorial(partnerName: partnerName),
  };
}

/// The result for each headline, and with a Play again that failed.
Map<String, GameShellScreen> snakesResultScreens({
  String? partnerName = 'Ama',
}) => {
  'result_mine': snakesRouterScreen(snakesIWon, partnerName: partnerName),
  'result_theirs': snakesRouterScreen(snakesTheyWon, partnerName: partnerName),
  'result_over': snakesRouterScreen(
    snakesNobodyWon,
    partnerName: partnerName,
    then: (tester, gateway, live) async {
      expect(find.text(SnakesStrings.headlineOver(en)), findsOneWidget);
    },
  ),
  'result_play_again_failed': snakesPlayAgainFailed(partnerName: partnerName),
};

/// The landing page scrolled until [finder] is in view (on a small phone
/// its rows are below the fold, and not built until then), then [finder]
/// found once.
Future<void> snakesLandingShows(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  expect(finder, findsOneWidget);
}

/// The landing page scrolled back to its top.
Future<void> snakesLandingToTop(WidgetTester tester) async {
  final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
  list.position.jumpTo(0);
  await tester.pumpAndSettle();
}

/// The landing page in each of its states: loading (its read held on
/// [loadingHold]), fresh (Play), invited (Join), waiting on my invitation,
/// Your turn with where each token is, waiting on the partner's roll, and
/// finished (Play again with its two rows).
Map<String, GameShellScreen> snakesLandingScreens({
  String? partnerName = 'Ama',
  required Completer<void> loadingHold,
}) => {
  'landing_loading': snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) {
      gateway
        ..game = snakesTheirInvitation
        ..holdNext('getActiveSession', loadingHold);
    },
    then: (tester, gateway, live) async {
      expect(gateway.count('getActiveSession'), 1, reason: 'held');
    },
  ),
  'landing_fresh': snakesLandingScreen(
    partnerName: partnerName,
    then: (tester, gateway, live) async {
      expect(_primary('Play'), findsOneWidget);
    },
  ),
  'landing_invited': snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = snakesTheirInvitation,
    then: (tester, gateway, live) async {
      expect(_primary('Join'), findsOneWidget);
    },
  ),
  'landing_waiting': snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = snakesMyInvitation,
    then: (tester, gateway, live) async {
      expect(
        find.text(SnakesStrings.captionInvitationSent(en).toUpperCase()),
        findsOneWidget,
      );
    },
  ),
  'landing_your_turn': snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = snakesMyTurn,
    then: (tester, gateway, live) async {
      expect(_primary('Your turn'), findsOneWidget);
      expect(
        find.text(
          SnakesStrings.captionPositions(en, 3, 5, partnerName).toUpperCase(),
        ),
        findsOneWidget,
      );
    },
  ),
  'landing_their_roll': snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = snakesTheirTurn,
    then: (tester, gateway, live) async {
      expect(
        find.text(
          SnakesStrings.captionPositions(en, 3, 0, partnerName).toUpperCase(),
        ),
        findsOneWidget,
      );
    },
  ),
  'landing_finished': snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = snakesLastFinished,
    then: (tester, gateway, live) async {
      expect(_primary(GameStrings.playAgain), findsOneWidget);
      await snakesLandingShows(tester, find.text(SnakesStrings.seeLastGame(en)));
      await snakesLandingShows(tester, find.text(SnakesStrings.pastGames(en)));
      await snakesLandingToTop(tester);
    },
  ),
};

/// The landing page with the couple's last game finished, and Past games
/// opened over it: [rows] finished games (at least one: the last game the
/// page offers), every one at local noon; with [empty], the games gone by
/// the time the sheet reads them; with [fails], the sheet's read failing.
GameShellScreen snakesPastGamesScreen({
  int rows = 3,
  bool empty = false,
  bool fails = false,
  String? partnerName = 'Ama',
}) {
  assert(rows >= 1, 'the page offers Past games only after a finished game');
  return snakesLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) {
      gateway.game = snakesLastFinished;
      for (var i = 1; i < rows; i++) {
        gateway.pastGames.add(
          SnakesPastGame(
            sessionId: 'p$i',
            completedAt:
                i < snakesPastDates.length
                    ? snakesPastDates[i]
                    : DateTime(2026, 10, 31 - i, 12).toUtc(),
          ),
        );
      }
    },
    then: (tester, gateway, live) async {
      await snakesLandingShows(tester, find.text(SnakesStrings.pastGames(en)));
      if (empty) {
        gateway.games.clear();
        gateway.pastGames.clear();
      }
      gateway.pastReadsFail = fails;
      await tester.tap(find.text(SnakesStrings.pastGames(en)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      if (fails) {
        expect(find.text(SnakesStrings.pastGamesFailed(en)), findsOneWidget);
      } else if (empty) {
        expect(find.text(SnakesStrings.pastGamesEmpty(en)), findsOneWidget);
      }
    },
  );
}

/// Past games over the landing page: with rows, empty, and failed.
Map<String, GameShellScreen> snakesPastGamesScreens({
  String? partnerName = 'Ama',
}) => {
  'past_games': snakesPastGamesScreen(partnerName: partnerName),
  'past_games_empty': snakesPastGamesScreen(
    empty: true,
    partnerName: partnerName,
  ),
  'past_games_failed': snakesPastGamesScreen(
    fails: true,
    partnerName: partnerName,
  ),
};

/// The screen of [snakesPlayScreens] that shows each step of a game.
const Map<SnakesStepKind, String> snakesStepScreens = {
  SnakesStepKind.notFound: 'not_found',
  SnakesStepKind.invitationSent: 'invitation_sent',
  SnakesStepKind.invitation: 'invitation',
  SnakesStepKind.endedUnplayed: 'ended_unplayed',
  SnakesStepKind.ended: 'ended',
  SnakesStepKind.play: 'play_my_roll',
  SnakesStepKind.result: 'result_mine',
};

/// The step the router on screen is on, as it works it out itself from the
/// game as last read, and that reading.
({SnakesStepKind kind, SnakesReading? reading}) snakesStepOn(
  WidgetTester tester, {
  String sessionId = 's1',
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(SnakesGameScreen)),
  );
  final reading = container.read(snakesReadingProvider(sessionId)).valueOrNull;
  return (
    kind: reading == null ? SnakesStepKind.notFound : snakesStepFor(reading),
    reading: reading,
  );
}

/// Every Snakes and Ladders screen a player can reach, by name, with the
/// partner named [partnerName]: the gate's loading (its read held on
/// [loadingHold], which the test makes and keeps), sign-in, error and error
/// retrying; the router's own; each invitation, with a failure line and
/// with its working ring; the board in each of its states, End this game's
/// question and the tutorial among them; the result for each headline and
/// with a failed Play again; the landing page in each of its states; and
/// Past games with rows, empty and failed.
///
/// One list, so a check meant for every screen cannot miss one that is
/// added to only one of the maps above. Each screen's fakes are made when
/// it is pumped, inside the test, and closed with it. Pump one with
/// [pumpSnakesScreen]: [snakesMovingScreens] are judged in motion.
Map<String, GameShellScreen> snakesPlayScreens({
  String? partnerName = 'Ama',
  required Completer<void> loadingHold,
}) => {
  'loading': snakesRouterScreen(
    snakesMyTurn,
    arrange: (gateway) => gateway.holdNext('getState', loadingHold),
  ),
  ...snakesRouterScreens(partnerName: partnerName),
  ...snakesInvitationScreens(partnerName: partnerName),
  ...snakesBoardScreens(partnerName: partnerName),
  ...snakesResultScreens(partnerName: partnerName),
  ...snakesLandingScreens(partnerName: partnerName, loadingHold: loadingHold),
  ...snakesPastGamesScreens(partnerName: partnerName),
};
