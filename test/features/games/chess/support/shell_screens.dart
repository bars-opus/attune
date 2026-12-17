import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_game_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import '../../platform/support/shell_screen.dart';
import 'chess_fakes.dart';
import 'chess_landing_support.dart';
import '../../support/en.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Chess's screens as a test pumps them. Begun in Task 13 with the step
/// host (one step screen under the real session gate); Task 21 completes it
/// with every screen a player can reach through the real router, by name,
/// as Snakes' `snakesPlayScreens`.

/// What the host draws while the game is being read.
const String chessHostLoading = 'loading';

/// What the host draws when the read failed; its button says Try again.
const String chessHostError = 'error';
const String chessHostTryAgain = 'Try again';

/// The page under the game when it is opened `fromAPage`: its one button.
const String chessHostOpener = 'open the game';

/// A step screen under the gate, as the router will hold it: a real
/// [GameSessionGate] over the real `chessReadingProvider(sessionId)`, keyed
/// by the session, in a GoRouter route named `chessGame` at
/// `/games/chess/:relationshipId?session=…`. As Snakes' `pumpSnakesStep`.
///
/// - [overrides]: the game's, from `chessOverrides(gateway: …)`. The live
///   stream is the host's [live] only (one already in [overrides] throws).
/// - [live]: the session's live events, for the test to fire. The host
///   fires nothing: on opening the gate reads once, after its first frame.
/// - [step]: draws the screen for the reading, as the router will.
/// - [fromAPage]: the game is pushed over a page ([chessHostOpener]), so it
///   can be left and opened again in the same app run.
/// - [reduceMotion]: true by default.
/// - [coachSeen]: the first game's tutorial already seen; true by default.
///
/// Returns after `pumpAndSettle`: the opening read has landed (or failed).
/// Reach the container through [chessHostContainer].
Future<void> pumpChessStep(
  WidgetTester tester, {
  required List<Override> overrides,
  required Widget Function(ChessReading reading) step,
  ControlledLive? live,
  String sessionId = 's1',
  Size size = phone,
  bool fromAPage = false,
  Map<String, Object> stored = const {},
  bool reduceMotion = true,
  double textScale = 1,
  bool coachSeen = true,
}) async {
  if (overrides.any(_overridesLive)) {
    throw StateError(
      'pumpChessStep: the overrides already override the live stream '
      '(gameSessionLiveProvider). Pass the test\'s ControlledLive to the '
      'host\'s live: only.',
    );
  }
  final events = live ?? ControlledLive();
  useSurface(tester, size);
  addTearDown(events.close);
  // The first game's tutorial is seen unless a test asks for it (Task
  // 17): it sits over the body.
  final prefs = await testPrefs({
    if (coachSeen) GameCoachStore.key('chess'): true,
    ...stored,
  });

  const path = '/games/chess/:relationshipId';
  final game = '/games/chess/$chessRelationship?session=$sessionId';
  final router = GoRouter(
    initialLocation: fromAPage ? '/' : game,
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push(game),
                  child: const Text(chessHostOpener),
                ),
              ),
            ),
      ),
      GoRoute(
        path: path,
        name: 'chessGame',
        builder: (context, state) {
          final session = state.uri.queryParameters['session'];
          if (session == null) return const Text('no session');
          return _StepHost(
            key: ValueKey(session),
            sessionId: session,
            step: step,
          );
        },
      ),
      gamesHubStandIn(),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...overrides,
        events.override,
      ],
      child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Roboto'),
        routerConfig: router,
        builder:
            (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: reduceMotion,
                textScaler: TextScaler.linear(textScale),
              ),
              child: app!,
            ),
      ),
    ),
  );
  if (fromAPage) {
    await tester.pumpAndSettle();
    await tester.tap(find.text(chessHostOpener));
    await tester.pump();
  }
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  await tester.pumpAndSettle();
}

/// The scope the host's screens read through.
ProviderContainer chessHostContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// The gate, as the router holds it.
class _StepHost extends ConsumerWidget {
  const _StepHost({super.key, required this.sessionId, required this.step});

  final String sessionId;
  final Widget Function(ChessReading reading) step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = chessReadingProvider(sessionId);
    return GameSessionGate(
      sessionId: sessionId,
      reads: [read],
      signedIn: true,
      loading:
          (_) => const Scaffold(body: Center(child: Text(chessHostLoading))),
      signIn: (_) => const Scaffold(body: Center(child: Text('sign in'))),
      error:
          (_, retry, busy) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(chessHostError),
                  TextButton(
                    onPressed: busy ? null : retry,
                    child: const Text(chessHostTryAgain),
                  ),
                ],
              ),
            ),
          ),
      builder: (context, gate) => gate.when(read, data: step),
    );
  }
}

/// [override] replaces the live stream of every session.
bool _overridesLive(Override override) {
  try {
    return identical(
      (override as dynamic).overriddenFamily,
      gameSessionLiveProvider,
    );
  } on NoSuchMethodError {
    return false;
  }
}

// ---------------------------------------------------------------------------
// Every chess screen a player can reach, through the real router (Task 21).

/// What a screen's [GameShellScreen.then] is handed: the tester, the fake
/// referee and the live stream the screen was pumped over (made when it was
/// pumped).
typedef ChessThen =
    Future<void> Function(
      WidgetTester tester,
      FakeChessGateway gateway,
      ControlledLive live,
    );

/// The real session router, [ChessGameScreen], over [game] (null: no such
/// game), opened on [sessionId] for [signedIn] (null: signed out), with the
/// partner named [partnerName]. As Snakes' `snakesRouterScreen`: the fake
/// referee and the live stream are made when the screen is pumped, inside
/// the test, and checked and closed with it. [arrange] sets the referee up
/// before anything is read; [then] acts on the screen once it has come to
/// rest. The tutorial is seen unless [coached].
GameShellScreen chessRouterScreen(
  ChessFacts? game, {
  String? partnerName = 'Ama',
  String? signedIn = chessMe,
  String? sessionId = 's1',
  bool coached = false,
  void Function(FakeChessGateway gateway)? arrange,
  ChessThen? then,
}) {
  late FakeChessGateway gateway;
  late ControlledLive live;
  return (
    build:
        () => ChessGameScreen(
          relationshipId: chessRelationship,
          sessionId: sessionId,
        ),
    overrides: () {
      gateway = FakeChessGateway(game: game);
      arrange?.call(gateway);
      addTearDown(gateway.verifyAllUsed);
      live = ControlledLive();
      addTearDown(live.close);
      return [
        ...chessOverrides(
          gateway: gateway,
          signedIn: signedIn,
          partnerName: partnerName,
        ),
        live.override,
        if (!coached) tutorialsSeen(),
      ];
    },
    then: then == null ? null : (tester) => then(tester, gateway, live),
  );
}

/// Chess's landing page over the couple's games as [arrange] sets them
/// (none by default), with the partner named [partnerName].
GameShellScreen chessLandingScreen({
  String? partnerName = 'Ama',
  void Function(FakeChessGateway gateway)? arrange,
  ChessThen? then,
}) {
  late FakeChessGateway gateway;
  late ControlledLive live;
  return (
    build: () => const GameLandingPage(gameType: 'chess'),
    overrides: () {
      gateway = FakeChessGateway(game: null);
      arrange?.call(gateway);
      addTearDown(gateway.verifyAllUsed);
      live = ControlledLive();
      addTearDown(live.close);
      final events = StreamController<void>.broadcast();
      addTearDown(events.close);
      return chessLandingOverrides(
        gateway: gateway,
        live: live,
        events: events,
        partnerName: partnerName,
      );
    },
    then: then == null ? null : (tester) => then(tester, gateway, live),
  );
}

/// Pumps [screen] on [size], settled, under reduce motion unless
/// [reduceMotion] is false (then a few frames, never settled: the board
/// is the screen's first thing). The name is for the reader of a failure.
Future<void> pumpChessScreen(
  WidgetTester tester,
  String name,
  GameShellScreen screen, {
  Size size = phone,
  double textScale = 1,
  ThemeData? theme,
  bool reduceMotion = true,
}) async {
  if (reduceMotion) {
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
  for (var i = 0; i < 6 && find.byType(ChessBoard).evaluate().isEmpty; i++) {
    await tester.pump();
  }
  await screen.then?.call(tester);
}

/// The board on screen.
ChessBoard chessBoardOf(WidgetTester tester) =>
    tester.widget<ChessBoard>(find.byType(ChessBoard));

/// Taps the square a screen reader calls [label] where it is (the board
/// is whole on screen without scrolling: chess_fit_test), and settles.
Future<void> chessTapSquare(WidgetTester tester, String label) async {
  final square = find.bySemanticsLabel(label);
  expect(square, findsOneWidget, reason: label);
  await tester.tap(square);
  await tester.pumpAndSettle();
}

/// Taps [label] where it is (scrolled into view first) and settles.
Future<void> chessTapText(WidgetTester tester, String label) async {
  final finder = find.text(label);
  expect(finder, findsOneWidget, reason: label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The gear's Support page, and its way out ([row]): the question asked.
Future<void> chessAskToLeave(WidgetTester tester, String row) async {
  await tester.tap(find.bySemanticsLabel(GameStrings.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(GameStrings.support));
  await tester.pumpAndSettle();
  await tester.tap(find.text(row));
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsOneWidget);
}

/// A name long enough to strain a row.
const String chessLongName = 'Bartholomew-James Featherstonehaugh';

/// The opening: my move (I am White), nobody has moved.
const ChessFacts chessFresh = ChessFacts();

/// e4 e5: my move at ply 2; Ama's e5 is the newest move.
final ChessFacts chessMyMove = const ChessFacts().after(['e2e4', 'e7e5']);

/// I play Black: Ama (White) opened e4, I answered e5; her move, ply 2.
final ChessFacts chessTheirMove = const ChessFacts(
  initiatorId: chessPartner,
  whiteId: chessPartner,
  currentTurn: chessPartner,
).after(['e2e4', 'e7e5']);

/// e4 e5 f3 Qh4+: I am in check (g3 saves me), my move.
final ChessFacts chessInCheckGame = const ChessFacts().after([
  'e2e4',
  'e7e5',
  'f2f3',
  'd8h4',
]);

/// A pawn of mine one step from the last row, my move.
const ChessFacts chessPromotionGame = ChessFacts(
  fen: '8/P7/8/8/8/8/8/k6K w - - 0 1',
  ply: 4,
);

/// The first 23 half-moves of a Ruy Lopez: Ama's move (Black), a list of
/// twelve rows.
final ChessFacts chessLongGame = const ChessFacts().after([
  'e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1b5', 'a7a6', 'b5a4', 'g8f6', //
  'e1g1', 'f8e7', 'f1e1', 'b7b5', 'a4b3', 'd7d6', 'c2c3', 'e8g8', //
  'h2h3', 'c6a5', 'b3c2', 'c7c5', 'd2d4', 'd8c7', 'b1d2', //
]);

/// Scholar's mate: I mate on f7 at ply 7.
final ChessFacts chessIMated = const ChessFacts().after([
  'e2e4',
  'e7e5',
  'f1c4',
  'b8c6',
  'd1h5',
  'g8f6',
  'h5f7',
]);

/// [base] completed for [reason] with [winner] (null: a draw).
ChessFacts chessCompleted(
  ChessFacts base, {
  required String reason,
  String? winner,
}) => base.copyWith(
  status: 'completed',
  currentTurn: null,
  reason: reason,
  winner: winner,
  result:
      winner == null
          ? 'draw'
          : ((winner == base.whiteId) ? 'white' : 'black'),
  completedAt: const Duration(minutes: -1),
);

/// The seven ways a game ends, as a result screen each.
final Map<String, ChessFacts> chessResults = {
  'result_checkmate': chessIMated,
  'result_resignation': chessCompleted(
    chessMyMove,
    reason: 'resignation',
    winner: chessMe,
  ),
  'result_stalemate': chessCompleted(
    // Black (Ama) to move, with no move and not in check.
    const ChessFacts(
      fen: '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1',
      ply: 40,
    ),
    reason: 'stalemate',
  ),
  'result_agreement': chessCompleted(chessMyMove, reason: 'agreement'),
  'result_repetition': chessCompleted(chessMyMove, reason: 'repetition'),
  'result_seventy_five_moves': chessCompleted(
    chessMyMove,
    reason: 'seventy_five_moves',
  ),
  'result_insufficient_material': chessCompleted(
    const ChessFacts(fen: '8/8/4k3/8/8/4K3/8/8 w - - 0 1', ply: 90),
    reason: 'insufficient_material',
  ),
};

/// A game left after its moves: I had played e4, Ama e5.
final ChessFacts chessEnded = chessMyMove.copyWith(
  status: 'abandoned',
  currentTurn: null,
  abandonReason: 'inactivity',
);

/// An invitation that ended before anyone joined.
final ChessFacts chessEndedUnplayed = const ChessFacts.invited().copyWith(
  status: 'abandoned',
);

const ChessFacts chessMyInvitation = ChessFacts.invited(from: chessMe);
const ChessFacts chessTheirInvitation = ChessFacts.invited();

/// A finished game of the couple's, completed at local noon on [day]
/// (held in UTC, so a row reads the same wherever the test runs).
ChessFacts chessFinishedOn(String id, DateTime day, {String? winner}) =>
    ChessFacts(
      sessionId: id,
      status: 'completed',
      currentTurn: null,
      result: winner == null ? 'draw' : (winner == chessMe ? 'white' : 'black'),
      reason: winner == null ? 'agreement' : 'checkmate',
      winner: winner,
      completedAt: day.toUtc().difference(chessEpoch),
    );

/// The couple's finished games, newest last (as the fake holds them).
void chessPastGamesOn(FakeChessGateway gateway) {
  gateway
    ..game = chessFinishedOn('p3', DateTime(2026, 11, 12, 12))
    ..game = chessFinishedOn(
      'p2',
      DateTime(2026, 11, 20, 12),
      winner: chessPartner,
    )
    ..game = chessFinishedOn('s1', DateTime(2026, 11, 27, 12), winner: chessMe);
}

Finder _secondary(String label) =>
    find.widgetWithText(GameSecondaryButton, label);

/// The screens of the board in play.
Map<String, GameShellScreen> chessBoardScreens({String? partnerName = 'Ama'}) {
  GameShellScreen play(
    ChessFacts game, {
    String? name,
    bool named = true,
    void Function(FakeChessGateway gateway)? arrange,
    ChessThen? then,
  }) => chessRouterScreen(
    game,
    partnerName: named ? (name ?? partnerName) : partnerName,
    arrange: arrange,
    then: then,
  );

  return {
    'play_my_move': play(chessMyMove),
    'play_their_move': play(chessTheirMove),
    'play_selected': play(
      chessMyMove,
      then: (tester, gateway, live) async {
        await chessTapSquare(tester, 'White knight on g1');
        expect(chessBoardOf(tester).selected, isNotNull);
      },
    ),
    'play_check': play(chessInCheckGame),
    'play_draw_offer': play(
      chessMyMove.copyWith(drawOfferedBy: chessPartner, drawOfferPly: 2),
    ),
    'play_my_draw_offer': play(
      chessMyMove
          .after(['g1f3'])
          .copyWith(drawOfferedBy: chessMe, drawOfferPly: 3),
    ),
    'play_reason': play(
      chessMyMove,
      then: (tester, gateway, live) async {
        await chessTapSquare(tester, 'White knight on g1');
        await chessTapSquare(tester, 'g3, empty');
        expect(find.byKey(ChessPlayScreen.teachKey), findsOneWidget);
      },
    ),
    'play_in_flight': play(
      chessMyMove,
      then: (tester, gateway, live) async {
        gateway.hold(Completer<void>());
        await chessTapSquare(tester, 'White knight on g1');
        await chessTapSquare(tester, 'Move knight to f3');
        expect(gateway.count('sendMove'), 1);
      },
    ),
    'play_failed': play(
      chessMyMove,
      then: (tester, gateway, live) async {
        gateway.failNext(chessRefusal('ILLEGAL_MOVE'));
        await chessTapSquare(tester, 'White knight on g1');
        await chessTapSquare(tester, 'Move knight to f3');
        expect(find.text(ChessStrings.moveNotAccepted(en)), findsOneWidget);
      },
    ),
    'play_long_name': play(chessMyMove, name: chessLongName),
    'promotion': play(
      chessPromotionGame,
      then: (tester, gateway, live) async {
        await chessTapSquare(tester, 'White pawn on a7');
        await chessTapSquare(tester, 'Move pawn to a8');
        expect(find.text(ChessStrings.promotionTitle(en)), findsOneWidget);
      },
    ),
    'pieces_sheet': play(
      chessMyMove,
      then: (tester, gateway, live) async {
        await tester.tap(find.bySemanticsLabel(ChessStrings.piecesTitle(en)));
        await tester.pumpAndSettle();
        expect(find.text(ChessStrings.piecesTitle(en)), findsWidgets);
      },
    ),
    'moves_sheet': play(
      chessLongGame,
      then: (tester, gateway, live) async {
        await tester.ensureVisible(_secondary(ChessStrings.seeMoves(en)));
        await tester.pumpAndSettle();
        await tester.tap(_secondary(ChessStrings.seeMoves(en)));
        await tester.pumpAndSettle();
        expect(find.text(ChessStrings.movesTitle(en)), findsOneWidget);
      },
    ),
    'settings_chess': play(
      chessMyMove,
      then: (tester, gateway, live) async {
        await tester.tap(find.bySemanticsLabel(GameStrings.settings));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(GameSettingsSheet),
            matching: find.text(ChessStrings.title(en)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(ChessStrings.showMoves(en)), findsOneWidget);
      },
    ),
    'end_game_question': play(
      chessFresh,
      then:
          (tester, gateway, live) =>
              chessAskToLeave(tester, ChessStrings.endGame(en)),
    ),
    'resign_question': play(
      chessMyMove,
      then:
          (tester, gateway, live) =>
              chessAskToLeave(tester, ChessStrings.resign(en)),
    ),
  };
}

/// The result for each of the seven reasons.
Map<String, GameShellScreen> chessResultScreens({
  String? partnerName = 'Ama',
}) => {
  for (final MapEntry(key: name, value: game) in chessResults.entries)
    name: chessRouterScreen(game, partnerName: partnerName),
};

/// The router's own: ended, ended unplayed, not found, sign-in.
Map<String, GameShellScreen> chessRouterScreens({
  String? partnerName = 'Ama',
}) => {
  'ended': chessRouterScreen(chessEnded, partnerName: partnerName),
  'ended_unplayed': chessRouterScreen(
    chessEndedUnplayed,
    partnerName: partnerName,
  ),
  'not_found': chessRouterScreen(null, partnerName: partnerName),
  'sign_in': chessRouterScreen(
    chessMyMove,
    signedIn: null,
    partnerName: partnerName,
    then: (tester, gateway, live) async {
      expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    },
  ),
};

/// The invitation's two faces.
Map<String, GameShellScreen> chessInvitationScreens({
  String? partnerName = 'Ama',
}) => {
  'invitation': chessRouterScreen(
    chessTheirInvitation,
    partnerName: partnerName,
  ),
  'invitation_sent': chessRouterScreen(
    chessMyInvitation,
    partnerName: partnerName,
  ),
};

/// The landing page in each of its states, and Past games over it.
Map<String, GameShellScreen> chessLandingScreens({
  String? partnerName = 'Ama',
}) => {
  'landing_fresh': chessLandingScreen(
    partnerName: partnerName,
    then: (tester, gateway, live) async {
      expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    },
  ),
  'landing_your_move': chessLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = chessMyMove,
  ),
  'landing_waiting': chessLandingScreen(
    partnerName: partnerName,
    arrange: (gateway) => gateway.game = chessMyInvitation,
  ),
  'landing_play_again': chessLandingScreen(
    partnerName: partnerName,
    arrange: chessPastGamesOn,
    then: (tester, gateway, live) async {
      expect(
        find.widgetWithText(GamePrimaryButton, GameStrings.playAgain),
        findsOneWidget,
      );
    },
  ),
  'past_games': chessLandingScreen(
    partnerName: partnerName,
    arrange: chessPastGamesOn,
    then: (tester, gateway, live) async {
      await tester.scrollUntilVisible(
        find.text(ChessStrings.pastGames(en)),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(ChessStrings.pastGames(en)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    },
  ),
};

/// The screen of [chessPlayScreens] that shows each step of a game.
const Map<ChessStepKind, String> chessStepScreens = {
  ChessStepKind.notFound: 'not_found',
  ChessStepKind.invitationSent: 'invitation_sent',
  ChessStepKind.invitation: 'invitation',
  ChessStepKind.endedUnplayed: 'ended_unplayed',
  ChessStepKind.ended: 'ended',
  ChessStepKind.play: 'play_my_move',
  ChessStepKind.result: 'result_checkmate',
};

/// The step the router on screen is on, as it works it out from the game
/// as last read, and that reading.
({ChessStepKind kind, ChessReading? reading}) chessStepOn(
  WidgetTester tester, {
  String sessionId = 's1',
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ChessGameScreen)),
  );
  final reading = container.read(chessReadingProvider(sessionId)).valueOrNull;
  return (
    kind:
        reading == null || reading.session == null
            ? ChessStepKind.notFound
            : chessStepFor(reading),
    reading: reading,
  );
}

/// Every chess screen a player can reach, by name, with the partner named
/// [partnerName]: the gate's loading (its read held on [loadingHold]) and
/// sign-in; the router's own; both invitations; the board in each of its
/// states, its sheets and questions; the result for each reason; the
/// landing page in each of its states; and Past games.
///
/// One list, so a check meant for every screen cannot miss one. Each
/// screen's fakes are made when it is pumped, inside the test.
Map<String, GameShellScreen> chessPlayScreens({
  String? partnerName = 'Ama',
  required Completer<void> loadingHold,
}) => {
  'loading': chessRouterScreen(
    chessMyMove,
    partnerName: partnerName,
    arrange: (gateway) => gateway.hold(loadingHold),
  ),
  ...chessRouterScreens(partnerName: partnerName),
  ...chessInvitationScreens(partnerName: partnerName),
  ...chessBoardScreens(partnerName: partnerName),
  ...chessResultScreens(partnerName: partnerName),
  ...chessLandingScreens(partnerName: partnerName),
};
