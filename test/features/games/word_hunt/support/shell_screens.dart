import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_game_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/shell_screen.dart';
import 'word_hunt_fakes.dart';
import 'word_hunt_landing_support.dart';
import '../../support/en.dart';

/// What a screen's [GameShellScreen.then] is handed: the tester, and the
/// fake server the screen was pumped over (made when it was pumped).
typedef WordHuntThen =
    Future<void> Function(WidgetTester tester, FakeWordHuntGateway gateway);

/// The real session router, [WordHuntGameScreen], over [hunt] (null: no
/// such hunt), opened on [sessionId] (null: the route with no session) for
/// [signedIn] (null: signed out), with the partner named [partnerName].
///
/// The fake server, its live stream and the display clock are made when
/// the screen is pumped, inside the test, and checked and closed with it
/// (every hold and failure set must have been used). The display clock is
/// the test binding's fake time, so a pump of a second moves it a second;
/// the server's own clock stands still ([WordHuntFacts.secondsSinceStart]).
/// [arrange] sets the server up before anything is read; [then] acts on
/// the screen once it has settled. The tutorial is seen unless [coached].
///
/// Hosted by `pumpGameScreen` as the MaterialApp's home: nothing here
/// navigates by name (no Play again that works, no route with no session
/// and nothing open), so no GoRouter is needed.
GameShellScreen wordHuntRouterScreen(
  WordHuntFacts? hunt, {
  String? partnerName = 'Ama',
  String? signedIn = wordHuntMe,
  String? sessionId = 's1',
  bool coached = false,
  void Function(FakeWordHuntGateway gateway)? arrange,
  WordHuntThen? then,
}) {
  late FakeWordHuntGateway gateway;
  return (
    build:
        () => WordHuntGameScreen(
          relationshipId: wordHuntRelationship,
          sessionId: sessionId,
        ),
    overrides: () {
      gateway = FakeWordHuntGateway(hunt: hunt);
      arrange?.call(gateway);
      addTearDown(gateway.verifyAllUsed);
      final live = ControlledLive();
      addTearDown(live.close);
      final binding = TestWidgetsFlutterBinding.instance;
      final epoch = binding.clock.now();
      return [
        ...wordHuntOverrides(
          gateway: gateway,
          signedIn: signedIn,
          partnerName: partnerName,
          live: live,
          clock: () => binding.clock.now().difference(epoch),
        ),
        if (!coached) tutorialsSeen(),
      ];
    },
    then: then == null ? null : (tester) => then(tester, gateway),
  );
}

/// Word Hunt's landing page over the couple's hunts as [arrange] sets them
/// (none by default), with the partner named [partnerName]. Its reads,
/// live stream and session events are made when it is pumped, and closed
/// with it.
GameShellScreen wordHuntLandingScreen({
  String? partnerName = 'Ama',
  void Function(FakeWordHuntGateway gateway)? arrange,
  WordHuntThen? then,
}) {
  late FakeWordHuntGateway gateway;
  return (
    build: () => const GameLandingPage(gameType: 'word_hunt'),
    overrides: () {
      gateway = FakeWordHuntGateway(hunt: null);
      arrange?.call(gateway);
      addTearDown(gateway.verifyAllUsed);
      final live = ControlledLive();
      addTearDown(live.close);
      final events = StreamController<void>.broadcast();
      addTearDown(events.close);
      return wordHuntLandingOverrides(
        gateway: gateway,
        live: live,
        events: events,
        partnerName: partnerName,
      );
    },
    then: then == null ? null : (tester) => then(tester, gateway),
  );
}

/// When the couple's hunts in [wordHuntPastGamesScreen] were completed: at
/// local noon, held in UTC, so a row (which prints the local time) reads the
/// same day and 12:00 PM wherever the test runs.
final List<DateTime> wordHuntPastDates = [
  DateTime(2026, 11, 27, 12).toUtc(),
  DateTime(2026, 11, 20, 12).toUtc(),
  DateTime(2026, 11, 12, 12).toUtc(),
];

/// The landing page with the couple's last hunt finished, and Past games
/// opened over it: [rows] finished hunts (at least one: the last hunt the
/// page offers), every one at local noon; with [empty], the hunts gone by the
/// time the sheet reads them; with [fails], the sheet's read failing.
GameShellScreen wordHuntPastGamesScreen({
  int rows = 3,
  bool empty = false,
  bool fails = false,
  String? partnerName = 'Ama',
}) {
  assert(rows >= 1, 'the page offers Past games only after a finished hunt');
  return wordHuntLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) {
      gateway.hunt = WordHuntFacts(
        status: 'completed',
        started: true,
        mine: WordHuntStatus.found,
        partnerStarted: true,
        partner: WordHuntStatus.found,
        observedAt: wordHuntPastDates.first,
      );
      for (var i = 1; i < rows; i++) {
        gateway.pastHunts.add(
          WordHuntPastHunt(
            sessionId: 'p$i',
            completedAt:
                i < wordHuntPastDates.length
                    ? wordHuntPastDates[i]
                    : DateTime(2026, 10, 31 - i, 12).toUtc(),
          ),
        );
      }
    },
    then: (tester, gateway) async {
      await wordHuntLandingShows(tester, find.text(WordHuntStrings.pastGames(en)));
      if (empty) {
        gateway.hunts.clear();
        gateway.pastHunts.clear();
      }
      gateway.pastReadsFail = fails;
      await tester.tap(find.text(WordHuntStrings.pastGames(en)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      if (fails) {
        expect(find.text(WordHuntStrings.pastGamesFailed(en)), findsOneWidget);
      } else if (empty) {
        expect(find.text(WordHuntStrings.pastGamesEmpty(en)), findsOneWidget);
      }
    },
  );
}

/// The landing page scrolled until [finder] is in view (on a small phone
/// its rows are below the fold, and not built until then), then [finder]
/// found once.
Future<void> wordHuntLandingShows(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  expect(finder, findsOneWidget);
}

/// The landing page scrolled back to its top.
Future<void> wordHuntLandingToTop(WidgetTester tester) async {
  final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
  list.position.jumpTo(0);
  await tester.pumpAndSettle();
}

/// The centre of [cell] on the board on screen.
Offset wordHuntCellCentre(WidgetTester tester, WordHuntCell cell) {
  final rect = tester.getRect(find.byType(WordHuntTileBoard));
  final p = rect.width / 10;
  return rect.topLeft + Offset((cell.col + 0.5) * p, (cell.row + 0.5) * p);
}

/// [n] cells from [row], [col], a step of [dRow], [dCol] each.
List<WordHuntCell> wordHuntLine(int row, int col, int dRow, int dCol, int n) =>
    [for (var i = 0; i < n; i++) WordHuntCell(row + dRow * i, col + dCol * i)];

/// A straight line of the word's length that is not the word.
final List<WordHuntCell> wordHuntMissLine = wordHuntLine(5, 0, 0, 1, 5);

/// A finger down on the first of [path] and moved through each centre,
/// left down: the board mid-drag.
Future<TestGesture> wordHuntDragHeld(
  WidgetTester tester,
  List<WordHuntCell> path,
) async {
  expect(path, isNotEmpty);
  var at = wordHuntCellCentre(tester, path.first);
  final gesture = await tester.startGesture(at);
  await tester.pump();
  for (final cell in path.skip(1)) {
    final to = wordHuntCellCentre(tester, cell);
    for (var s = 1; s <= 4; s++) {
      await gesture.moveTo(Offset.lerp(at, to, s / 4)!);
      await tester.pump();
    }
    at = to;
  }
  return gesture;
}

/// A guess handed to the board, as a released drag hands it.
void wordHuntGuess(WidgetTester tester, List<WordHuntCell> cells) => tester
    .widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard))
    .onGuess!(List<WordHuntCell>.unmodifiable(cells));

/// A reply that lands with no frame scheduled is drawn only by a later
/// pump: enough pumps, with no time passing, for it to land and be drawn.
Future<void> wordHuntTurn(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
}

Finder _secondary(String label) =>
    find.widgetWithText(GameSecondaryButton, label);
Finder _primary(String label) => find.widgetWithText(GamePrimaryButton, label);

/// The gear's Leave row, in the sheet: its words can be on the screen under
/// it too (Stop looking).
Finder _leaveRow(String label) => find.descendant(
  of: find.byType(GameSettingsSheet),
  matching: find.text(label),
);
Finder _inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

/// The hunt with its clock at zero: Time is up, Stop looking not drawn, and
/// the re-read zero asks for held on a [Completer] made here, in the test.
Future<void> wordHuntToZero(
  WidgetTester tester,
  FakeWordHuntGateway gateway, {
  int seconds = 1,
}) async {
  gateway.holdNext('getState', Completer<void>());
  await tester.pump(Duration(seconds: seconds));
  await tester.pump();
  expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
}

/// Leave game, from the gear's Support page, confirmed in its dialog.
Future<void> wordHuntLeaveFromTheGear(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(GameStrings.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(GameStrings.support));
  await tester.pumpAndSettle();
  await tester.tap(_leaveRow(WordHuntStrings.stopLooking(en)));
  await tester.pumpAndSettle();
  await tester.tap(_inDialog(WordHuntStrings.stopLooking(en)));
  await tester.pumpAndSettle();
}

/// The hunt: started 30 s before the server answered.
const WordHuntFacts wordHuntHunting = WordHuntFacts(started: true);

/// The partner's invitation, and the viewer's.
const WordHuntFacts wordHuntTheirInvitation = WordHuntFacts(status: 'invited');
const WordHuntFacts wordHuntMyInvitation = WordHuntFacts(
  status: 'invited',
  viewerSent: true,
);

/// The viewer's attempt over as [mine]; the partner still hunting.
WordHuntFacts wordHuntWaiting(WordHuntStatus mine) => WordHuntFacts(
  started: true,
  mine: mine,
  myMs: mine == WordHuntStatus.found ? 24300 : null,
  secondsSinceStart: mine == WordHuntStatus.timedOut ? 600 : 30,
  partnerStarted: true,
  partnerSecondsSinceStart: 300,
);

/// Both attempts over: [mine] and [partner], with their times.
WordHuntFacts wordHuntOver({
  WordHuntStatus mine = WordHuntStatus.found,
  int myMs = 12000,
  WordHuntStatus partner = WordHuntStatus.found,
  int partnerMs = 40000,
}) => WordHuntFacts(
  status: 'completed',
  started: true,
  mine: mine,
  myMs: mine == WordHuntStatus.found ? myMs : null,
  partnerStarted: true,
  partner: partner,
  partnerMs: partner == WordHuntStatus.found ? partnerMs : null,
);

/// The invitation, with [write] tapped and failing: the failure line over
/// its buttons.
GameShellScreen wordHuntInvitationFailed(
  WordHuntFacts hunt, {
  required String write,
  required String failure,
  String? partnerName = 'Ama',
}) => wordHuntRouterScreen(
  hunt,
  partnerName: partnerName,
  arrange:
      (gateway) => gateway.failNext(
        write == WordHuntStrings.join(en) ? 'acceptSession' : 'declineSession',
        Exception('offline'),
      ),
  then: (tester, gateway) async {
    // The control: nothing has failed yet.
    expect(find.text(failure), findsNothing);
    await tester.tap(find.text(write));
    await tester.pumpAndSettle();
    expect(find.text(failure), findsOneWidget);
  },
);

/// Start, its write failing: the failure line over Start.
GameShellScreen wordHuntStartFailed({String? partnerName = 'Ama'}) =>
    wordHuntRouterScreen(
      const WordHuntFacts(),
      partnerName: partnerName,
      arrange: (gateway) => gateway.failNext('start', Exception('offline')),
      then: (tester, gateway) async {
        expect(find.text(WordHuntStrings.startFailed(en)), findsNothing);
        await tester.tap(_primary(WordHuntStrings.start(en)));
        await tester.pumpAndSettle();
        expect(find.text(WordHuntStrings.startFailed(en)), findsOneWidget);
      },
    );

/// Start, the partner having started, End hunt asked from the gear's Leave
/// game: the question open; with [confirm], answered End hunt, and the
/// end refused (GAME_IN_PROGRESS): its line over Start.
GameShellScreen wordHuntEndHunt({
  required bool confirm,
  String? partnerName = 'Ama',
}) => wordHuntRouterScreen(
  const WordHuntFacts(partnerStarted: true),
  partnerName: partnerName,
  then: (tester, gateway) async {
    expect(find.text(WordHuntStrings.endRefused(en)), findsNothing);
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
    await tester.tap(_leaveRow(WordHuntStrings.endThisHunt(en)));
    await tester.pumpAndSettle();
    expect(find.text(WordHuntStrings.endHuntTitle(en)), findsOneWidget);
    if (!confirm) return;
    await tester.tap(_inDialog(WordHuntStrings.endHunt(en)));
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
  },
);

/// The result, a Play again tapped and failing: the failure line under the
/// board, brought into view.
GameShellScreen wordHuntPlayAgainFailed({String? partnerName = 'Ama'}) =>
    wordHuntRouterScreen(
      wordHuntOver(),
      partnerName: partnerName,
      then: (tester, gateway) async {
        expect(find.text(GameStrings.couldNotStart), findsNothing);
        gateway.failNext('createSession', Exception('offline'));
        await tester.tap(_primary(GameStrings.playAgain));
        await tester.pumpAndSettle();
        expect(find.text(GameStrings.couldNotStart), findsOneWidget);
      },
    );

/// The screens the router draws itself, settled under reduced motion: the
/// gate's sign-in and error, a hunt not found, ended before it was played,
/// not set up, and the route with no session whose look-up failed.
Map<String, GameShellScreen> wordHuntRouterScreens() => {
  'sign_in': wordHuntRouterScreen(wordHuntHunting, signedIn: null),
  'error': wordHuntRouterScreen(
    wordHuntHunting,
    arrange:
        (gateway) => gateway.failNext('getState', wordHuntRefusal('INTERNAL')),
    then: (tester, gateway) async {
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(_primary(GameStrings.tryAgain), findsOneWidget);
    },
  ),
  'not_found': wordHuntRouterScreen(null),
  'ended_unplayed': wordHuntRouterScreen(
    const WordHuntFacts(status: 'abandoned'),
  ),
  'not_set_up': wordHuntRouterScreen(const WordHuntFacts(puzzle: false)),
  'no_session_error': wordHuntRouterScreen(
    wordHuntMyInvitation,
    sessionId: null,
    arrange:
        (gateway) =>
            gateway.failNext('getActiveSession', wordHuntRefusal('INTERNAL')),
    then: (tester, gateway) async {
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(_primary(GameStrings.tryAgain), findsOneWidget);
    },
  ),
};

/// The invitation's two faces, and each with a write that failed.
Map<String, GameShellScreen> wordHuntInvitationScreens({
  String? partnerName = 'Ama',
}) => {
  'invitation': wordHuntRouterScreen(
    wordHuntTheirInvitation,
    partnerName: partnerName,
  ),
  'invitation_sent': wordHuntRouterScreen(
    wordHuntMyInvitation,
    partnerName: partnerName,
  ),
  'invitation_join_failed': wordHuntInvitationFailed(
    wordHuntTheirInvitation,
    write: WordHuntStrings.join(en),
    failure: WordHuntStrings.joinFailed(en),
    partnerName: partnerName,
  ),
  'invitation_not_now_failed': wordHuntInvitationFailed(
    wordHuntTheirInvitation,
    write: WordHuntStrings.notNow(en),
    failure: GameStrings.notThrough,
    partnerName: partnerName,
  ),
  'invitation_cancel_failed': wordHuntInvitationFailed(
    wordHuntMyInvitation,
    write: WordHuntStrings.cancelInvitation(en),
    failure: GameStrings.notThrough,
    partnerName: partnerName,
  ),
};

/// Start, with the tutorial over it, and with a failure line.
Map<String, GameShellScreen> wordHuntStartScreens({
  String? partnerName = 'Ama',
}) => {
  'start': wordHuntRouterScreen(
    const WordHuntFacts(),
    partnerName: partnerName,
  ),
  'start_tutorial': wordHuntRouterScreen(
    const WordHuntFacts(),
    partnerName: partnerName,
    coached: true,
    then: (tester, gateway) async {
      expect(find.text(WordHuntStrings.coach(en).first), findsOneWidget);
    },
  ),
  'start_failed': wordHuntStartFailed(partnerName: partnerName),
};

/// The hunt: plain, mid-drag, a miss marked, a guess that failed, the last
/// minute, at zero, Stop looking that failed (and at zero, where it
/// outranks Time is up), and Stop looking's question over it.
Map<String, GameShellScreen> wordHuntHuntScreens({
  String? partnerName = 'Ama',
}) {
  GameShellScreen hunt({
    WordHuntFacts facts = wordHuntHunting,
    void Function(FakeWordHuntGateway gateway)? arrange,
    WordHuntThen? then,
  }) => wordHuntRouterScreen(
    facts,
    partnerName: partnerName,
    arrange: arrange,
    then: then,
  );

  Future<void> stopFails(WidgetTester tester) async {
    await tester.tap(_secondary(WordHuntStrings.stopLooking(en)));
    await tester.pumpAndSettle();
    await tester.tap(_inDialog(WordHuntStrings.stopLooking(en)));
    await tester.pumpAndSettle();
  }

  return {
    'hunt': hunt(),
    'hunt_drag': hunt(
      then: (tester, gateway) async {
        await wordHuntDragHeld(tester, wordHuntLine(2, 2, 1, 1, 5));
        expect(gateway.count('submit'), 0);
      },
    ),
    'hunt_miss': hunt(
      then: (tester, gateway) async {
        wordHuntGuess(tester, wordHuntMissLine);
        await wordHuntTurn(tester);
        expect(gateway.count('submit'), 1);
        final board = tester.widget<WordHuntTileBoard>(
          find.byType(WordHuntTileBoard),
        );
        expect(board.missed, wordHuntMissLine);
      },
    ),
    'hunt_guess_failed': hunt(
      then: (tester, gateway) async {
        gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
        wordHuntGuess(tester, wordHuntMissLine);
        await wordHuntTurn(tester);
        expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);
      },
    ),
    'hunt_last_minute': hunt(
      facts: wordHuntHunting.copyWith(secondsSinceStart: 553),
      then: (tester, gateway) async {
        expect(find.text(WordHuntStrings.timeLeft(en)), findsOneWidget);
      },
    ),
    'hunt_zero': hunt(
      facts: wordHuntHunting.copyWith(secondsSinceStart: 599),
      then: (tester, gateway) => wordHuntToZero(tester, gateway),
    ),
    'hunt_stop_failed': hunt(
      arrange: (gateway) => gateway.failNext('giveUp', Exception('offline')),
      then: (tester, gateway) async {
        await stopFails(tester);
        expect(find.text(GameStrings.notThrough), findsOneWidget);
      },
    ),
    'hunt_stop_failed_zero': hunt(
      facts: wordHuntHunting.copyWith(secondsSinceStart: 595),
      then: (tester, gateway) async {
        await wordHuntToZero(tester, gateway, seconds: 6);
        gateway.failNext('giveUp', Exception('offline'));
        await wordHuntLeaveFromTheGear(tester);
        expect(gateway.count('giveUp'), 1);
        expect(find.text(GameStrings.notThrough), findsOneWidget);
        expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);
      },
    ),
    'hunt_stop_dialog': hunt(
      then: (tester, gateway) async {
        await tester.tap(_secondary(WordHuntStrings.stopLooking(en)));
        await tester.pumpAndSettle();
        expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      },
    ),
  };
}

/// The wait: found, stopped, and timed out.
Map<String, GameShellScreen> wordHuntWaitScreens({
  String? partnerName = 'Ama',
}) => {
  'wait_found': wordHuntRouterScreen(
    wordHuntWaiting(WordHuntStatus.found),
    partnerName: partnerName,
  ),
  'wait_not_found': wordHuntRouterScreen(
    wordHuntWaiting(WordHuntStatus.gaveUp),
    partnerName: partnerName,
  ),
  'wait_timed_out': wordHuntRouterScreen(
    wordHuntWaiting(WordHuntStatus.timedOut),
    partnerName: partnerName,
  ),
};

/// The result for each of the four headlines; within a second of each
/// other; for a viewer who never started (HUNT in tiles, no board) and for
/// a partner who did not play; and with a Play again that failed.
Map<String, GameShellScreen> wordHuntResultScreens({
  String? partnerName = 'Ama',
}) {
  GameShellScreen result(WordHuntFacts facts) =>
      wordHuntRouterScreen(facts, partnerName: partnerName);
  return {
    'result_together': result(wordHuntOver()),
    'result_you': result(wordHuntOver(partner: WordHuntStatus.gaveUp)),
    'result_partner': result(wordHuntOver(mine: WordHuntStatus.gaveUp)),
    'result_nobody': result(
      wordHuntOver(
        mine: WordHuntStatus.timedOut,
        partner: WordHuntStatus.gaveUp,
      ),
    ),
    'result_within_a_second': result(
      wordHuntOver(myMs: 12000, partnerMs: 12400),
    ),
    'result_never_started': result(
      const WordHuntFacts(
        status: 'abandoned',
        partnerStarted: true,
        partner: WordHuntStatus.found,
        partnerMs: 30000,
      ),
    ),
    'result_partner_absent': result(
      const WordHuntFacts(
        status: 'abandoned',
        started: true,
        mine: WordHuntStatus.found,
        myMs: 20000,
      ),
    ),
    'result_play_again_failed': wordHuntPlayAgainFailed(
      partnerName: partnerName,
    ),
  };
}

/// The landing page in each of its states: loading (its read held on
/// [loadingHold]), fresh (Play), invited (Join, the caption naming the
/// partner), Your turn, waiting on the partner with a finished hunt too
/// (Open game above See the last hunt and Past games), and finished (Play
/// again with its two rows).
Map<String, GameShellScreen> wordHuntLandingScreens({
  String? partnerName = 'Ama',
  required Completer<void> loadingHold,
}) => {
  'landing_loading': wordHuntLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) {
      gateway
        ..hunt = wordHuntTheirInvitation
        ..holdNext('getActiveSession', loadingHold);
    },
  ),
  'landing_fresh': wordHuntLandingScreen(
    partnerName: partnerName,
    then: (tester, gateway) async {
      expect(_primary('Play'), findsOneWidget);
    },
  ),
  'landing_invited': wordHuntLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.hunt = wordHuntTheirInvitation,
    then: (tester, gateway) async {
      expect(_primary('Join'), findsOneWidget);
    },
  ),
  'landing_your_turn': wordHuntLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.hunt = const WordHuntFacts(),
    then: (tester, gateway) async {
      expect(_primary('Your turn'), findsOneWidget);
    },
  ),
  'landing_waiting': wordHuntLandingWaiting(partnerName: partnerName),
  'landing_finished': wordHuntLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.hunt = wordHuntOver(),
    then: (tester, gateway) async {
      expect(_primary(GameStrings.playAgain), findsOneWidget);
      await wordHuntLandingShows(
        tester,
        find.text(WordHuntStrings.seeLastHunt(en)),
      );
      await wordHuntLandingShows(tester, find.text(WordHuntStrings.pastGames(en)));
      await wordHuntLandingToTop(tester);
    },
  ),
};

/// The landing page waiting on the partner: the viewer stopped looking in
/// the open hunt, and the couple finished one before it. Open game above
/// See the last hunt and Past games; the caption "You did not find it this
/// time".
GameShellScreen wordHuntLandingWaiting({String? partnerName = 'Ama'}) =>
    wordHuntLandingScreen(
      partnerName: partnerName,
      arrange: (gateway) {
        gateway
          ..hunt = WordHuntFacts(
            sessionId: 's0',
            status: 'completed',
            started: true,
            mine: WordHuntStatus.found,
            partnerStarted: true,
            partner: WordHuntStatus.found,
            observedAt: wordHuntPastDates.first,
          )
          ..hunt = wordHuntWaiting(WordHuntStatus.gaveUp);
      },
      then: (tester, gateway) async {
        await wordHuntLandingShows(
          tester,
          find.text(WordHuntStrings.captionNotFound(en).toUpperCase()),
        );
        await wordHuntLandingShows(tester, find.text(GameStrings.openGame));
        await wordHuntLandingShows(
          tester,
          find.text(WordHuntStrings.seeLastHunt(en)),
        );
        final open = tester.getRect(find.text(GameStrings.openGame));
        final last = tester.getRect(find.text(WordHuntStrings.seeLastHunt(en)));
        expect(open.top, lessThan(last.top));
        await wordHuntLandingToTop(tester);
      },
    );

/// Past games over the landing page: with rows, empty, and failed.
Map<String, GameShellScreen> wordHuntPastGamesScreens({
  String? partnerName = 'Ama',
}) => {
  'past_games': wordHuntPastGamesScreen(partnerName: partnerName),
  'past_games_empty': wordHuntPastGamesScreen(
    empty: true,
    partnerName: partnerName,
  ),
  'past_games_failed': wordHuntPastGamesScreen(
    fails: true,
    partnerName: partnerName,
  ),
};

/// The play screen that shows each step of a hunt, by name in
/// [wordHuntPlayScreens].
const Map<WordHuntStepKind, String> wordHuntStepScreens = {
  WordHuntStepKind.notFound: 'not_found',
  WordHuntStepKind.invitationSent: 'invitation_sent',
  WordHuntStepKind.invitation: 'invitation',
  WordHuntStepKind.endedUnplayed: 'ended_unplayed',
  WordHuntStepKind.start: 'start',
  WordHuntStepKind.notSetUp: 'not_set_up',
  WordHuntStepKind.hunt: 'hunt',
  WordHuntStepKind.waiting: 'wait_found',
  WordHuntStepKind.result: 'result_together',
};

/// The step the router on screen is on, as it works it out itself from the
/// hunt as last read, and that reading.
({WordHuntStepKind kind, WordHuntReading? reading}) wordHuntStepOn(
  WidgetTester tester, {
  String sessionId = 's1',
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(WordHuntGameScreen)),
  );
  final reading =
      container.read(wordHuntReadingProvider(sessionId)).valueOrNull;
  return (kind: wordHuntStepFor(reading?.session), reading: reading);
}

/// Every Word Hunt screen a player can reach, settled under reduced
/// motion, by name, with the partner named [partnerName]: the gate's
/// loading (its read held on [loadingHold], which the test makes and
/// keeps), sign-in and error; the router's own; each invitation, with a
/// failure line; Start with the tutorial and with a failure line; the hunt
/// in each of its states, Stop looking's question among them; the wait;
/// the result for each headline and each kind of player; the landing page
/// in each of its states; and Past games with rows, empty and failed.
///
/// One list, so a check meant for every screen cannot miss one that is
/// added to only one of the maps above. Each screen's fakes are made when
/// it is pumped, inside the test, and closed with it.
Map<String, GameShellScreen> wordHuntPlayScreens({
  String? partnerName = 'Ama',
  required Completer<void> loadingHold,
}) => {
  'loading': wordHuntRouterScreen(
    wordHuntHunting,
    arrange: (gateway) => gateway.holdNext('getState', loadingHold),
  ),
  ...wordHuntRouterScreens(),
  ...wordHuntInvitationScreens(partnerName: partnerName),
  ...wordHuntStartScreens(partnerName: partnerName),
  ...wordHuntHuntScreens(partnerName: partnerName),
  ...wordHuntWaitScreens(partnerName: partnerName),
  ...wordHuntResultScreens(partnerName: partnerName),
  ...wordHuntLandingScreens(partnerName: partnerName, loadingHold: loadingHold),
  ...wordHuntPastGamesScreens(partnerName: partnerName),
};
