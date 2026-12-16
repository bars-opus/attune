import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_game_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_invitation_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_result_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_game_ui.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/chess_router_host.dart';
import '../support/en.dart';

/// Every event the game fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<String> said;

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// Chess's session router, the real ChessGameScreen on the app's route
/// shape, over the fake referee, as snakes_router_test.dart: which game,
/// the read again on opening (lesson 3), the step's screen, the live events
/// (ControlledLive, lesson 4), the last move before the result, End game
/// and Resign (Decision 7), and the route with no session.
///
/// Reads are counted as getState calls alone.
void main() {
  setUpAll(loadGameTestFonts);

  /// Ama's invitation: I accept, so I am White (Decision 6).
  const theirInvitation = ChessFacts.invited();

  /// My invitation: Ama accepts, so Ama is White.
  const myInvitation = ChessFacts.invited(from: chessMe);

  /// I am White; nobody has moved: my move.
  const fresh = ChessFacts();

  /// I played e4: Ama's move.
  final theirMove = const ChessFacts().after(['e2e4']);

  /// e4 e5: my move, ply 2 (Resign from here on).
  final twoPlies = const ChessFacts().after(['e2e4', 'e7e5']);

  late FakeChessGateway gateway;
  late ChessPassThrough via;
  late ControlledLive live;
  late List<String> said;

  setUp(() {
    gateway = FakeChessGateway();
    via = ChessPassThrough(gateway);
    live = ControlledLive();
    said = [];
  });
  tearDown(() async {
    gateway.verifyAllUsed();
    await live.close();
  });

  int reads() => gateway.count('getState');
  int count(String event) => said.where((e) => e == event).length;

  List<Override> overrides({String? signedIn = chessMe}) => [
    ...chessOverrides(gateway: gateway, signedIn: signedIn, via: via),
    gameFeedbackProvider.overrideWith((ref) => _RecordingFeedback(ref, said)),
  ];

  Future<void> pump(
    WidgetTester tester, {
    ChessFacts? game,
    String? sessionId = 's1',
    bool fromAPage = true,
    String? signedIn = chessMe,
    bool reduceMotion = true,
  }) async {
    if (game != null) gateway.game = game;
    await pumpChessRouter(
      tester,
      overrides: overrides(signedIn: signedIn),
      live: live,
      sessionId: sessionId,
      fromAPage: fromAPage,
      reduceMotion: reduceMotion,
    );
  }

  /// The game's route closed, whatever it holds back.
  Future<void> close(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(ChessGameScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ChessGameScreen), findsNothing);
  }

  ChessFacts now() => gateway.game!;

  Finder primary(String label) => find.widgetWithText(GamePrimaryButton, label);
  Finder secondary(String label) =>
      find.widgetWithText(GameSecondaryButton, label);
  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

  /// The dialog's button [label] (its title may say the same words).
  Finder answer(String label) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(TextButton, label),
  );
  Finder square(String label) => find.bySemanticsLabel(label);

  String status(WidgetTester tester) =>
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(ChessPlayScreen.statusKey),
              matching: find.byType(Text),
            ),
          )
          .data!;

  List<({int ply, String uci})> sends() => [
    for (final call in gateway.log)
      if (call.name == 'sendMove')
        (ply: call.args['ply']! as int, uci: call.args['uci']! as String),
  ];

  /// Taps [from], then [to], on the board.
  Future<void> move(WidgetTester tester, String from, String to) async {
    await tester.tap(find.byKey(ChessBoard.squareKey(chessSquare(from))));
    await tester.pump();
    await tester.tap(find.byKey(ChessBoard.squareKey(chessSquare(to))));
    await tester.pump();
  }

  /// A live event delivered, and proven to have landed: the game was asked
  /// for.
  Future<void> fire(WidgetTester tester) async {
    final before = reads();
    live.fire();
    for (var i = 0; i < 3 && reads() == before; i++) {
      await tester.pump(Duration.zero);
    }
    expect(reads(), before + 1, reason: 'the live event landed');
    await tester.pump(Duration.zero);
  }

  /// Ama plays [uci] on the server, and its live event lands.
  Future<void> partnerMoves(WidgetTester tester, String uci) async {
    gateway.now += const Duration(seconds: 5);
    gateway.partnerMoves(uci);
    await fire(tester);
    await tester.pumpAndSettle();
  }

  /// The gear's settings at Support, where the way out is.
  Future<void> openSupport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
  }

  /// The gear's [row], and its question asked.
  Future<void> ask(WidgetTester tester, String row, String question) async {
    await openSupport(tester);
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
    expect(find.text(question), findsOneWidget);
  }

  test('every step has a screen; only a game in play offers a way out; the '
      'result is never handed a null witness', () {
    final readings = <ChessStepKind, ChessReading>{
      ChessStepKind.notFound: const ChessReading(
        session: null,
        viewerId: chessMe,
      ),
      ChessStepKind.invitationSent: ChessReading(
        session: chessSession(myInvitation),
        viewerId: chessMe,
      ),
      ChessStepKind.invitation: ChessReading(
        session: chessSession(theirInvitation),
        viewerId: chessMe,
      ),
      ChessStepKind.endedUnplayed: ChessReading(
        session: chessSession(theirInvitation.copyWith(status: 'abandoned')),
        viewerId: chessMe,
      ),
      ChessStepKind.ended: ChessReading(
        session: chessSession(
          twoPlies.copyWith(status: 'abandoned', currentTurn: null),
        ),
        viewerId: chessMe,
      ),
      ChessStepKind.play: ChessReading(
        session: chessSession(twoPlies),
        viewerId: chessMe,
      ),
      ChessStepKind.result: ChessReading(
        session: chessSession(
          const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']),
        ),
        viewerId: chessMe,
      ),
    };
    const screens = <ChessStepKind, Type>{
      ChessStepKind.notFound: ChessStatusScreen,
      ChessStepKind.invitationSent: ChessInvitationScreen,
      ChessStepKind.invitation: ChessInvitationScreen,
      ChessStepKind.endedUnplayed: ChessStatusScreen,
      ChessStepKind.ended: ChessStatusScreen,
      ChessStepKind.play: ChessPlayScreen,
      ChessStepKind.result: ChessResultScreen,
    };
    expect(readings.keys.toSet(), ChessStepKind.values.toSet());
    final keys = <Key?>{};
    for (final kind in ChessStepKind.values) {
      final reading = readings[kind]!;
      expect(chessStepFor(reading), kind, reason: kind.name);
      final screen = chessStepScreen(l: en, kind,
        reading,
        partnerName: 'Ama',
        onBack: () {},
        partnerNameSettled: true,
      );
      expect(screen.runtimeType, screens[kind], reason: kind.name);
      expect(screen.key, ValueKey('chess-$kind-${reading.session?.sessionId}'));
      keys.add(screen.key);
      expect(chessOffersLeave(kind), kind == ChessStepKind.play);
    }
    expect(keys, hasLength(ChessStepKind.values.length));

    // Review Focus 12: a witness is always handed on. A fresh one never
    // celebrates.
    final result =
        chessStepScreen(l: en, ChessStepKind.result,
              readings[ChessStepKind.result]!,
              onBack: () {},
              partnerNameSettled: true,
            )
            as ChessResultScreen;
    expect(result.witness, isNotNull);
    expect(result.witness!.takeCelebration(), isFalse);
    final given = GameEndWitness();
    expect(
      (chessStepScreen(l: en, ChessStepKind.result,
                readings[ChessStepKind.result]!,
                onBack: () {},
                partnerNameSettled: true,
                witness: given,
              )
              as ChessResultScreen)
          .witness,
      same(given),
    );

    // The ended screens say what they are.
    final ended =
        chessStepScreen(l: en, ChessStepKind.ended,
              readings[ChessStepKind.ended]!,
              partnerName: 'Ama',
              onBack: () {},
              partnerNameSettled: true,
            )
            as ChessStatusScreen;
    expect(ended.title, ChessStrings.endedTitle(en));
    expect(ended.message, 'This game ended after 1 move, with no\u00A0winner.');
    expect(ended.actionLabel, GameStrings.backToGames);

    // A game that lapsed says why it ended (final review M7).
    final lapsed =
        chessStepScreen(l: en, ChessStepKind.ended,
              ChessReading(
                session: chessSession(
                  twoPlies.copyWith(
                    status: 'abandoned',
                    currentTurn: null,
                    abandonReason: 'inactivity',
                  ),
                ),
                viewerId: chessMe,
              ),
              partnerName: 'Ama',
              onBack: () {},
              partnerNameSettled: true,
            )
            as ChessStatusScreen;
    expect(
      lapsed.message,
      'Nobody moved for 14 days, so this game ended after 1 move, with '
      'no\u00A0winner.',
    );

    // The board, drawn for the result under an open board.
    expect(
      chessStepScreen(l: en, ChessStepKind.play,
        readings[ChessStepKind.result]!,
        onBack: () {},
        partnerNameSettled: true,
      ),
      isA<ChessPlayScreen>(),
    );

    // A stranger's reading is the not-found screen on any step.
    final stranger = ChessReading(
      session: chessSession(twoPlies),
      viewerId: 'zed',
    );
    for (final kind in ChessStepKind.values) {
      expect(
        chessStepScreen(l: en, kind,
          stranger,
          onBack: () {},
          partnerNameSettled: true,
        ),
        isA<ChessStatusScreen>().having(
          (screen) => screen.title,
          'title',
          ChessStrings.notFoundTitle(en),
        ),
      );
    }
  });

  group('a game played through: the invitation, Join, White\'s move, '
      'Black\'s reply by a live event, checkmate, the result', () {
    testWidgets('from Black\'s phone (fool\'s mate, I give mate)', (
      tester,
    ) async {
      // I invite; Ama accepts, so Ama is White.
      await pump(tester, game: myInvitation);
      expect(find.text(ChessStrings.inviteSentHeading(en, 'Ama')), findsOneWidget);
      expect(find.text('Ama plays White and moves first'), findsOneWidget);
      expect(reads(), 1);

      // Ama joins: a live event.
      gateway.partnerAccepts();
      await fire(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ChessPlayScreen), findsOneWidget);
      expect(status(tester), "It is Ama's move.");
      // Black's side: h8 is under the bottom-left corner.
      expect(
        tester
            .getCenter(find.byKey(ChessBoard.squareKey(chessSquare('h8'))))
            .dy,
        greaterThan(
          tester
              .getCenter(find.byKey(ChessBoard.squareKey(chessSquare('h1'))))
              .dy,
        ),
      );

      // White's move, by a live event.
      await partnerMoves(tester, 'f2f3');
      expect(square('White pawn on f3'), findsOneWidget);
      expect(status(tester), ChessStrings.yourMove(en));

      await move(tester, 'e7', 'e5');
      await tester.pumpAndSettle();
      expect(sends(), [(ply: 1, uci: 'e7e5')]);
      expect(status(tester), "It is Ama's move.");

      await partnerMoves(tester, 'g2g4');
      expect(status(tester), ChessStrings.yourMove(en));

      final shown = tester.state(find.byType(ChessPlayScreen));
      await move(tester, 'd8', 'h4');
      await tester.pumpAndSettle();
      expect(sends().last, (ply: 3, uci: 'd8h4'));
      expect(now().status, 'completed');
      expect(now().reason, 'checkmate');
      expect(now().winner, chessMe);
      // The same board carried the whole game.
      expect(shown.mounted, isFalse, reason: 'the result replaced it');
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(find.byType(ChessPlayScreen), findsNothing);
      expect(count('complete'), 1, reason: 'seen played: celebrated once');
    });

    testWidgets('from White\'s phone (fool\'s mate, I am mated)', (
      tester,
    ) async {
      // Ama invites; I join, so I am White and move first.
      await pump(tester, game: theirInvitation);
      expect(find.text(ChessStrings.inviteHeading(en, 'Ama')), findsOneWidget);
      expect(find.text('You play White and move first'), findsOneWidget);

      await tester.tap(primary(ChessStrings.join(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.byType(ChessPlayScreen), findsOneWidget);
      expect(status(tester), ChessStrings.yourMove(en));
      final shown = tester.state(find.byType(ChessPlayScreen));

      await move(tester, 'f2', 'f3');
      await tester.pumpAndSettle();
      await partnerMoves(tester, 'e7e5');
      expect(square('Black pawn on e5'), findsOneWidget);
      await move(tester, 'g2', 'g4');
      await tester.pumpAndSettle();
      expect(sends(), [(ply: 0, uci: 'f2f3'), (ply: 2, uci: 'g2g4')]);
      expect(tester.state(find.byType(ChessPlayScreen)), same(shown));

      await partnerMoves(tester, 'd8h4');
      expect(now().winner, chessPartner);
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(count('complete'), 1);
    });
  });

  testWidgets('opened a second time in the same app run, it shows the game as '
      'it is now', (tester) async {
    await pump(tester, game: theirMove);
    expect(status(tester), "It is Ama's move.");
    expect(reads(), 1);
    await close(tester);

    // Ama moves while the game is closed: no event reaches it.
    gateway.partnerMoves('e7e5');
    await tester.tap(find.text(chessRouterOpener));
    var loading = 0;
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump();
      // Never the last visit's board: a board drawn has Ama's move on it.
      if (find.byType(ChessPlayScreen).evaluate().isNotEmpty) {
        expect(square('Black pawn on e5'), findsOneWidget);
      }
      loading += find.byType(ChessLoadingScreen).evaluate().length;
    }
    expect(loading, greaterThan(0), reason: 'never the last visit\'s board');
    await tester.pumpAndSettle();
    expect(reads(), 2);
    expect(square('Black pawn on e5'), findsOneWidget);
    expect(status(tester), ChessStrings.yourMove(en));
  });

  testWidgets('the partner joining while my invitation is open shows the '
      'board', (tester) async {
    await pump(tester, game: myInvitation);
    gateway.partnerAccepts();
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ChessPlayScreen), findsOneWidget);
    // Ama accepted, so Ama is White and moves first.
    expect(status(tester), ChessStrings.theirMove(en, 'Ama'));
    expect(find.text(ChessStrings.inviteSentHeading(en, 'Ama')), findsNothing);
  });

  testWidgets('the partner saying Not now shows it ended', (tester) async {
    await pump(tester, game: myInvitation);
    gateway.game = now().copyWith(status: 'abandoned');
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.endedUnplayedTitle(en)), findsOneWidget);
    expect(find.text(ChessStrings.cancelInvitation(en)), findsNothing);
    expect(find.byType(ChessPlayScreen), findsNothing);
  });

  testWidgets('the inviter cancelling shows it ended', (tester) async {
    await pump(tester, game: theirInvitation);
    expect(primary(ChessStrings.join(en)), findsOneWidget);
    gateway.game = now().copyWith(status: 'abandoned');
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.endedUnplayedTitle(en)), findsOneWidget);
    expect(primary(ChessStrings.join(en)), findsNothing);
  });

  testWidgets('the partner moving while my board is open moves their piece '
      'and gives me the move', (tester) async {
    await pump(tester, game: theirMove);
    final shown = tester.state(find.byType(ChessPlayScreen));
    expect(square('e7, empty'), findsNothing);
    await partnerMoves(tester, 'e7e5');
    expect(square('Black pawn on e5'), findsOneWidget);
    expect(square('e7, empty'), findsOneWidget);
    expect(status(tester), ChessStrings.yourMove(en));
    expect(tester.state(find.byType(ChessPlayScreen)), same(shown));
  });

  testWidgets('my own move\'s live event during my move: one move, and the '
      'board answers once', (tester) async {
    await pump(tester, game: fresh, reduceMotion: false);
    final shown = tester.state(find.byType(ChessPlayScreen));
    await move(tester, 'g1', 'f3');
    await tester.pump(const Duration(milliseconds: 60));
    expect(sends(), hasLength(1));

    final at = <double>[];
    void sample() {
      final moving = tester.widget<ChessBoard>(find.byType(ChessBoard)).moving;
      if (moving != null) at.add(moving.t);
    }

    sample();
    expect(at, isNotEmpty, reason: 'the slide is under way');
    // The move's own live event, mid-slide.
    await fire(tester);
    sample();
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      sample();
    }
    // One slide: never back, never started again.
    for (var i = 1; i < at.length; i++) {
      expect(at[i], greaterThanOrEqualTo(at[i - 1]), reason: 'frame $i');
    }
    await tester.pumpAndSettle();
    expect(sends(), [(ply: 0, uci: 'g1f3')]);
    expect(now().ply, 1);
    expect(square('White knight on f3'), findsOneWidget);
    expect(status(tester), "It is Ama's move.");
    expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
    expect(tester.state(find.byType(ChessPlayScreen)), same(shown));
  });

  group('leaving (Decision 7)', () {
    testWidgets('End game before two half-moves ends it with no result', (
      tester,
    ) async {
      for (final game in [fresh, theirMove]) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        gateway.log.clear();
        await pump(tester, game: game);
        expect(find.byType(GameLeaveScope), findsOneWidget);
        await ask(tester, ChessStrings.endGame(en), ChessStrings.endGameBody(en));
        expect(inDialog(ChessStrings.keepPlaying(en)), findsOneWidget);
        await tester.tap(answer(ChessStrings.endGame(en)));
        await tester.pumpAndSettle();
        expect(gateway.count('endSession'), 1);
        expect(gateway.count('resign'), 0);
        expect(
          gateway.log.firstWhere((c) => c.name == 'endSession').args,
          containsPair('whileStatus', 'active'),
        );
        expect(now().status, 'abandoned');
        expect(now().winner, isNull);
        expect(now().result, isNull);
        // Back by the game's own route.
        expect(find.text(chessRouterOpener), findsOneWidget);
        expect(find.byType(ChessGameScreen), findsNothing);
      }
    });

    testWidgets('from two half-moves the row is Resign, never End game', (
      tester,
    ) async {
      await pump(tester, game: twoPlies);
      await openSupport(tester);
      expect(find.text(ChessStrings.resign(en)), findsOneWidget);
      expect(find.text(ChessStrings.endGame(en)), findsNothing);
    });

    testWidgets('Resign asks, then the partner has won', (tester) async {
      await pump(tester, game: twoPlies);
      // Keep playing changes nothing.
      await ask(
        tester,
        ChessStrings.resign(en),
        ChessStrings.resignBody(en, 'Ama'),
      );
      expect(
        ChessStrings.resignBody(en, 'Ama'),
        'If you resign, Ama wins the game.',
      );
      // The title is the question; the button keeps the row's word.
      expect(find.text(ChessStrings.resignTitle(en)), findsOneWidget);
      expect(ChessStrings.resignTitle(en), 'Resign this game?');
      await tester.tap(answer(ChessStrings.keepPlaying(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('resign'), 0);
      expect(find.byType(ChessPlayScreen), findsOneWidget);

      await ask(
        tester,
        ChessStrings.resign(en),
        ChessStrings.resignBody(en, 'Ama'),
      );
      await tester.tap(answer(ChessStrings.resign(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('resign'), 1);
      expect(gateway.count('endSession'), 0);
      expect(now().status, 'completed');
      expect(now().reason, 'resignation');
      expect(now().winner, chessPartner);
      // The result is drawn here.
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(find.text(ChessStrings.leaveFailed(en)), findsNothing);
    });

    testWidgets('Resign crossing the partner\'s mating move: the result is the '
        'mate, and nothing is said to have failed', (tester) async {
      await pump(
        tester,
        game: const ChessFacts().after(['f2f3', 'e7e5', 'g2g4']),
      );
      await ask(
        tester,
        ChessStrings.resign(en),
        ChessStrings.resignBody(en, 'Ama'),
      );
      via.onCall = (name) {
        if (name == 'resign') gateway.partnerMoves('d8h4');
      };
      await tester.tap(answer(ChessStrings.resign(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('resign'), 1);
      expect(now().reason, 'checkmate');
      expect(now().winner, chessPartner);
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(find.text(ChessStrings.leaveFailed(en)), findsNothing);
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    });

    testWidgets('End game crossing the partner\'s second move: shown as it '
        'is, nothing failed, and the row is Resign now', (tester) async {
      await pump(tester, game: theirMove);
      await ask(tester, ChessStrings.endGame(en), ChessStrings.endGameBody(en));
      via.onCall = (name) {
        if (name == 'endSession') gateway.partnerMoves('e7e5');
      };
      await tester.tap(answer(ChessStrings.endGame(en)));
      await tester.pumpAndSettle();
      via.onCall = null;
      expect(gateway.count('endSession'), 1);
      expect(now().status, 'active');
      expect(find.byType(ChessPlayScreen), findsOneWidget);
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(find.text(ChessStrings.leaveFailed(en)), findsNothing);
      await openSupport(tester);
      expect(find.text(ChessStrings.resign(en)), findsOneWidget);
    });

    testWidgets('a leave that fails says so on the board and can be asked '
        'again', (tester) async {
      await pump(tester, game: twoPlies);
      await ask(
        tester,
        ChessStrings.resign(en),
        ChessStrings.resignBody(en, 'Ama'),
      );
      gateway.failNext(Exception('offline'));
      final before = reads();
      await tester.tap(answer(ChessStrings.resign(en)));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.leaveFailed(en)), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(reads(), before, reason: 'lesson 1: nothing read again');
      expect(now().status, 'active');

      await ask(
        tester,
        ChessStrings.resign(en),
        ChessStrings.resignBody(en, 'Ama'),
      );
      await tester.tap(answer(ChessStrings.resign(en)));
      await tester.pumpAndSettle();
      expect(now().winner, chessPartner);
      expect(find.byType(ChessResultScreen), findsOneWidget);
    });
  });

  testWidgets('the partner resigning while my move is in flight: the result, '
      'no error', (tester) async {
    await pump(tester, game: twoPlies);
    final held = Completer<void>();
    via.onCall = (name) {
      if (name == 'sendMove') {
        gateway.partnerResigns();
        gateway.hold(held);
      }
    };
    await move(tester, 'g1', 'f3');
    expect(sends(), hasLength(1));
    // The resignation's live event, while the move is in flight.
    await fire(tester);
    held.complete();
    await tester.pumpAndSettle();
    expect(now().reason, 'resignation');
    expect(now().winner, chessMe);
    expect(find.byType(ChessResultScreen), findsOneWidget);
    expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the game lapsing while my board is open: this game has ended', (
    tester,
  ) async {
    await pump(tester, game: twoPlies);
    gateway
      ..lapse()
      ..sweep();
    expect(now().status, 'abandoned');
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.endedTitle(en)), findsOneWidget);
    // It says why: nobody moved for 14 days (final review M7).
    expect(
      find.text(
        'Nobody moved for 14 days, so this game ended after 1 move, with '
        'no\u00A0winner.',
      ),
      findsOneWidget,
    );
    expect(find.byType(GameLeaveScope), findsNothing);
    expect(primary(GameStrings.backToGames), findsOneWidget);
  });

  // Review Phase 3 I1: lapsed, and no sweep has run (the game opened
  // straight from a card or a push). The move must not just bounce back.
  testWidgets('the game lapsed unswept and I move: this game has ended', (
    tester,
  ) async {
    await pump(tester, game: twoPlies);
    gateway.lapse();
    expect(now().status, 'active');
    await move(tester, 'g1', 'f3');
    await tester.pumpAndSettle();
    expect(now().status, 'abandoned');
    expect(find.text(ChessStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
    expect(find.byType(GameLeaveScope), findsNothing);
    expect(primary(GameStrings.backToGames), findsOneWidget);
    expect(sends(), hasLength(1));
  });

  testWidgets('the game lapsed unswept and the server could not end it: '
      'still drawn as ended', (tester) async {
    await pump(tester, game: twoPlies);
    gateway
      ..lapseWriterDown = true
      ..lapse();
    await move(tester, 'g1', 'f3');
    await tester.pumpAndSettle();
    expect(now().status, 'active');
    expect(find.text(ChessStrings.endedTitle(en)), findsOneWidget);
    expect(find.byType(ChessPlayScreen), findsNothing);
    expect(find.byType(GameLeaveScope), findsNothing);
    expect(primary(GameStrings.backToGames), findsOneWidget);
    expect(sends(), hasLength(1));
  });

  // Coordinator follow-up: only SESSION_EXPIRED draws a live game as ended.
  testWidgets('a move refused twice with NOT_YOUR_TURN keeps the game in '
      'play', (tester) async {
    await pump(tester, game: twoPlies);
    gateway.failNext(chessRefusal('NOT_YOUR_TURN'));
    await move(tester, 'g1', 'f3');
    await tester.pumpAndSettle();
    gateway.failNext(chessRefusal('NOT_YOUR_TURN'));
    await move(tester, 'g1', 'f3');
    await tester.pumpAndSettle();
    expect(sends(), hasLength(2));
    expect(now().status, 'active');
    expect(find.byType(ChessPlayScreen), findsOneWidget);
    expect(find.text(ChessStrings.endedTitle(en)), findsNothing);
    expect(find.byType(GameLeaveScope), findsOneWidget);
  });

  testWidgets('a live refresh that fails keeps the board', (tester) async {
    await pump(tester, game: twoPlies);
    final shown = tester.element(find.byType(ChessPlayScreen));
    via.stateFails = Exception('offline');
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    expect(tester.element(find.byType(ChessPlayScreen)), same(shown));
    expect(status(tester), ChessStrings.yourMove(en));
  });

  testWidgets('a move that landed whose re-read fails is the error, and Try '
      'again reads it', (tester) async {
    await pump(tester, game: twoPlies);
    // Refused as news (the partner resigned first): landed, and read again
    // -- and that read fails.
    via.onCall = (name) {
      if (name == 'sendMove') {
        gateway.partnerResigns();
        via.stateFails = Exception('offline');
        via.onCall = null;
      }
    };
    await move(tester, 'g1', 'f3');
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.byType(ChessPlayScreen), findsNothing);
    final before = reads();
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(reads(), before + 1);
    expect(find.byType(ChessResultScreen), findsOneWidget);
  });

  testWidgets('a finished game opened later goes straight to the result, '
      'silently', (tester) async {
    gateway.game = const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    final opening = Completer<void>();
    via.state = opening;
    await pumpChessRouter(
      tester,
      overrides: overrides(),
      live: live,
      fromAPage: false,
    );
    expect(find.byType(ChessLoadingScreen), findsOneWidget);
    opening.complete();
    var boards = 0;
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump();
      boards += find.byType(ChessPlayScreen).evaluate().length;
    }
    await tester.pumpAndSettle();
    expect(boards, 0, reason: 'no board drawn for a game already over');
    expect(find.byType(ChessResultScreen), findsOneWidget);
    // Never null: null would have the shell sound the end.
    expect(
      tester.widget<ChessResultScreen>(find.byType(ChessResultScreen)).witness,
      isNotNull,
    );
    expect(count('complete'), 0, reason: 'an old result is not celebrated');
    // A live event on the finished game re-reads it: still silent.
    await fire(tester);
    await tester.pumpAndSettle();
    expect(count('complete'), 0);
  });

  testWidgets('an abandoned game with moves says how far it got', (
    tester,
  ) async {
    await pump(
      tester,
      game: const ChessFacts()
          .after(['e2e4', 'e7e5', 'g1f3', 'b8c6'])
          .copyWith(status: 'abandoned', currentTurn: null),
    );
    expect(find.text(ChessStrings.endedTitle(en)), findsOneWidget);
    expect(
      find.text('This game ended after 2 moves, with no\u00A0winner.'),
      findsOneWidget,
    );
    expect(find.byType(ChessPlayScreen), findsNothing);
  });

  group('opened with no session', () {
    testWidgets('the couple\'s open game is shown; it never starts a game', (
      tester,
    ) async {
      await pump(tester, game: twoPlies, sessionId: null);
      expect(gateway.count('getActiveSession'), 1);
      expect(gateway.count('createSession'), 0);
      expect(find.byType(ChessPlayScreen), findsOneWidget);
      expect(reads(), 1);
    });

    testWidgets('nothing open: the landing page in its place; it never starts '
        'a game', (tester) async {
      gateway.game = null;
      await pump(tester, sessionId: null);
      expect(gateway.count('getActiveSession'), 1);
      expect(gateway.count('createSession'), 0);
      expect(find.text(chessLandingStandIn), findsOneWidget);
      expect(find.byType(ChessGameScreen), findsNothing);
      Navigator.of(tester.element(find.text(chessLandingStandIn))).pop();
      await tester.pumpAndSettle();
      expect(find.text(chessRouterOpener), findsOneWidget);
      expect(gateway.count('createSession'), 0);
    });
  });

  testWidgets('signed out: the sign-in screen; another account signing in '
      'reads for that account', (tester) async {
    await pump(tester, game: myInvitation, signedIn: null);
    expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    expect(gateway.calls, isEmpty);
    await close(tester);

    // The partner signs in on this phone; the same game is opened.
    gateway.signedIn = chessPartner;
    await openChessAgain(tester);
    expect(gateway.log.single.name, 'getState');
    expect(gateway.log.single.caller, chessPartner);
    // Their face of the invitation: Join, and they are told they play White
    // (whoever accepts moves first).
    expect(primary(ChessStrings.join(en)), findsOneWidget);
    expect(find.text(ChessStrings.cancelInvitation(en)), findsNothing);
    expect(find.text('You play White and move first'), findsOneWidget);
  });

  testWidgets('Phase 3 through the router: an invitation, a whole game, a '
      'draw offer, a resignation, the result, Past games and Play again', (
    tester,
  ) async {
    gateway.game = null;
    final events = StreamController<void>.broadcast();
    addTearDown(events.close);
    await pumpChessRouter(
      tester,
      overrides: [
        ...overrides(),
        hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
      ],
      live: live,
      landing: true,
    );
    // The landing page: Play.
    await tester.tap(primary(GameStrings.play));
    await tester.pumpAndSettle();
    expect(gateway.count('createSession'), 1);
    final first = now().sessionId;
    expect(find.byType(ChessGameScreen), findsOneWidget);
    expect(find.text(ChessStrings.inviteSentHeading(en, 'Ama')), findsOneWidget);
    // Ama accepts, so Ama is White and moves first.
    expect(find.text('Ama plays White and moves first'), findsOneWidget);

    // Ama joins; the game is played, Ama first.
    gateway.partnerAccepts();
    await fire(tester);
    await tester.pumpAndSettle();
    await partnerMoves(tester, 'e2e4');
    await move(tester, 'e7', 'e5');
    await tester.pumpAndSettle();
    await partnerMoves(tester, 'g1f3');

    // A draw offer of Ama's, declined.
    gateway.partnerOffersDraw();
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.drawOfferFrom(en, 'Ama')), findsOneWidget);
    await tester.tap(secondary(ChessStrings.declineDraw(en)));
    await tester.pumpAndSettle();
    expect(gateway.count('answerDraw'), 1);
    expect(now().drawOfferedBy, isNull);
    expect(find.text(ChessStrings.drawOfferFrom(en, 'Ama')), findsNothing);

    await move(tester, 'b8', 'c6');
    await tester.pumpAndSettle();
    await partnerMoves(tester, 'f1c4');

    // A resignation, and the result.
    await ask(tester, ChessStrings.resign(en), ChessStrings.resignBody(en, 'Ama'));
    await tester.tap(answer(ChessStrings.resign(en)));
    await tester.pumpAndSettle();
    expect(now().winner, chessPartner);
    expect(find.byType(ChessResultScreen), findsOneWidget);

    // Play again: my new invitation, and Ama, accepting, is White again
    // (Decision 6).
    await tester.tap(primary(GameStrings.playAgain));
    await tester.pumpAndSettle();
    expect(gateway.count('createSession'), 2);
    expect(now().sessionId, isNot(first));
    expect(now().whiteId, chessPartner);
    expect(find.text(ChessStrings.inviteSentHeading(en, 'Ama')), findsOneWidget);
    expect(find.text('Ama plays White and moves first'), findsOneWidget);

    // Back to the landing page: Past games lists the resigned game.
    Navigator.of(tester.element(find.byType(ChessGameScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ChessGameScreen), findsNothing);
    await tester.tap(find.text(ChessStrings.pastGames(en)));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      find.text(ChessStrings.pastGameLine(en, youWon: false, resigned: true)),
      findsOneWidget,
    );
  });
}
