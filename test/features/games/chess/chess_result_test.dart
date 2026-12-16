import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_result_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Every event the screen fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<String> said;

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// The result: how the game ended, in the brief's words, one word in tiles,
/// the final position from the viewer's side (no touch), the moves, and
/// Play again, which opens the server's new game in this screen's place.
void main() {
  setUpAll(loadGameTestFonts);

  group('the headline', () {
    // (reason, viewerWon, viewerToMove, named, unnamed)
    final rows = <
      ({
        ChessEndReason reason,
        bool? won,
        bool toMove,
        String named,
        String unnamed,
      })
    >[
      (
        reason: ChessEndReason.checkmate,
        won: true,
        toMove: false,
        named: 'Checkmate. You won.',
        unnamed: 'Checkmate. You won.',
      ),
      (
        reason: ChessEndReason.checkmate,
        won: false,
        toMove: true,
        named: 'Checkmate. Ama won.',
        unnamed: 'Checkmate. Your partner won.',
      ),
      (
        reason: ChessEndReason.resignation,
        won: true,
        toMove: true,
        named: 'Ama resigned, so you won.',
        unnamed: 'Your partner resigned, so you won.',
      ),
      (
        reason: ChessEndReason.resignation,
        won: false,
        toMove: true,
        named: 'You resigned, so Ama won.',
        unnamed: 'You resigned, so your partner won.',
      ),
      (
        reason: ChessEndReason.stalemate,
        won: null,
        toMove: true,
        named:
            'It is a draw by stalemate: you have no move you are allowed '
            'to make, and you are not in check.',
        unnamed:
            'It is a draw by stalemate: you have no move you are allowed '
            'to make, and you are not in check.',
      ),
      (
        reason: ChessEndReason.stalemate,
        won: null,
        toMove: false,
        named:
            'It is a draw by stalemate: Ama has no move they are allowed '
            'to make, and is not in check.',
        unnamed:
            'It is a draw by stalemate: your partner has no move they are '
            'allowed to make, and is not in check.',
      ),
      (
        reason: ChessEndReason.agreement,
        won: null,
        toMove: true,
        named: 'You agreed a draw.',
        unnamed: 'You agreed a draw.',
      ),
      (
        reason: ChessEndReason.repetition,
        won: null,
        toMove: true,
        named: 'It is a draw, because the same position came up three times.',
        unnamed: 'It is a draw, because the same position came up three times.',
      ),
      (
        reason: ChessEndReason.seventyFiveMoves,
        won: null,
        toMove: true,
        named:
            'It is a draw, because 75 moves each went by with no capture '
            'and no pawn move.',
        unnamed:
            'It is a draw, because 75 moves each went by with no capture '
            'and no pawn move.',
      ),
      (
        reason: ChessEndReason.insufficientMaterial,
        won: null,
        toMove: true,
        named:
            'It is a draw, because neither of you has enough pieces left '
            'to give checkmate.',
        unnamed:
            'It is a draw, because neither of you has enough pieces left '
            'to give checkmate.',
      ),
    ];

    test('every row is here', () => expect(rows, hasLength(10)));
    for (final row in rows) {
      for (final name in const ['Ama', null]) {
        final want = name == null ? row.unnamed : row.named;
        test('${row.reason.name}, won ${row.won}, to move ${row.toMove}, '
            '${name ?? 'no name'}: $want', () {
          expect(
            ChessStrings.resultHeadline(en, 
              reason: row.reason,
              viewerWon: row.won,
              viewerToMove: row.toMove,
              name: name,
            ),
            want,
          );
        });
      }
    }
  });

  test('the tile word for each of the seven reasons', () {
    final words = {
      for (final reason in ChessEndReason.values)
        reason: ChessStrings.resultWord(en, reason),
    };
    expect(words, {
      ChessEndReason.checkmate: 'CHECKMATE',
      ChessEndReason.resignation: 'RESIGNED',
      ChessEndReason.stalemate: 'STALEMATE',
      ChessEndReason.agreement: 'DRAW',
      ChessEndReason.repetition: 'DRAW',
      ChessEndReason.seventyFiveMoves: 'DRAW',
      ChessEndReason.insufficientMaterial: 'DRAW',
    });
  });

  /// Scholar's mate: I am White and mate on f7 at ply 7 (4 moves).
  final iMated = const ChessFacts().after([
    'e2e4',
    'e7e5',
    'f1c4',
    'b8c6',
    'd1h5',
    'g8f6',
    'h5f7',
  ]);

  /// A game still being played: for "only for a completed game".
  final stillPlaying = const ChessFacts().after(['e2e4']);

  late FakeChessGateway gateway;
  late ControlledLive live;
  late List<String> events;
  late ValueNotifier<bool> shown;
  String? partnerName = 'Ama';
  var nameSettled = true;
  GameEndWitness? witness;

  /// Draw the result even for a reading that is not completed.
  var forceResult = false;

  setUp(() {
    gateway = FakeChessGateway(game: iMated);
    live = ControlledLive();
    events = [];
    shown = ValueNotifier(true);
    partnerName = 'Ama';
    nameSettled = true;
    witness = null;
    forceResult = false;
  });
  tearDown(() => gateway.verifyAllUsed());

  /// Any step but the result: a line naming it and its session.
  String stepLine(ChessStepKind kind, String sessionId) =>
      'step ${kind.name} $sessionId';

  Widget step(ChessReading reading) => ValueListenableBuilder<bool>(
    valueListenable: shown,
    builder: (context, on, _) {
      if (!on) return const Scaffold(body: Center(child: Text('gone')));
      final name = reading.viewerId == chessMe ? partnerName : 'Kofi';
      final kind = chessStepFor(reading);
      if (kind == ChessStepKind.result || forceResult) {
        return ChessResultScreen(
          reading: reading,
          partnerName: name,
          partnerNameSettled: nameSettled,
          witness: witness,
        );
      }
      return Scaffold(
        body: Center(child: Text(stepLine(kind, reading.session!.sessionId))),
      );
    },
  );

  Future<void> pump(
    WidgetTester tester, {
    String signedIn = chessMe,
    bool fromAPage = false,
    Size size = phone,
    List<Override> more = const [],
  }) async {
    await pumpChessStep(
      tester,
      overrides: [
        ...chessOverrides(gateway: gateway, signedIn: signedIn),
        gameFeedbackProvider.overrideWith(
          (ref) => _RecordingFeedback(ref, events),
        ),
        ...more,
      ],
      live: live,
      step: step,
      fromAPage: fromAPage,
      size: size,
    );
  }

  int creates() => gateway.count('createSession');
  GameCompleteScreen complete(WidgetTester tester) =>
      tester.widget<GameCompleteScreen>(find.byType(GameCompleteScreen));
  Finder playAgainButton() =>
      find.widgetWithText(GamePrimaryButton, GameStrings.playAgain);
  Finder boardFinder() => find.byType(ChessBoard);
  String? routeSession(WidgetTester tester, Finder finder) =>
      GoRouterState.of(tester.element(finder)).uri.queryParameters['session'];

  List<String> listenToAnnouncements(WidgetTester tester) {
    final said = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data'] as Map<Object?, Object?>)['message'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<dynamic>(
        SystemChannels.accessibility,
        null,
      ),
    );
    return said;
  }

  testWidgets('the result: the headline, the word in tiles, the moves and '
      'the final position', (tester) async {
    await pump(tester);
    final shell = complete(tester);
    // Its last two words held together (Task 21).
    expect(shell.headline, 'Checkmate. You\u00A0won.');
    expect(shell.word, 'CHECKMATE');
    expect(shell.names, isEmpty);
    expect(shell.sessionId, 's1');
    expect(
      tester.widget<GameLetterTiles>(find.byType(GameLetterTiles)).word,
      'CHECKMATE',
    );
    final moves = find.text('The game took 4 moves.');
    expect(moves, findsOneWidget);
    expect(boardFinder(), findsOneWidget);
    // The moves line is over the board.
    expect(
      tester.getRect(moves).bottom,
      lessThanOrEqualTo(tester.getRect(boardFinder()).top),
    );
    expect(find.byType(GameFailureLine), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the partner is told the same game from their side', (
    tester,
  ) async {
    await pump(tester, signedIn: chessPartner);
    expect(complete(tester).headline, 'Checkmate. Kofi\u00A0won.');
    final board = tester.widget<ChessBoard>(boardFinder());
    expect(board.viewer, ChessSide.black);
    expect(find.text('The game took 4 moves.'), findsOneWidget);
  });

  testWidgets('the final position is drawn from my side and takes no '
      'touch', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, fromAPage: true);
    final board = tester.widget<ChessBoard>(boardFinder());
    expect(board.viewer, ChessSide.white);
    expect(board.onSquare, isNull);
    expect(board.position.toFen(), ChessPosition.fromFen(iMated.fen).toFen());
    expect(board.lastMove, (from: chessSquare('h5'), to: chessSquare('f7')));
    expect(board.checkSquare, chessSquare('e8'));
    expect(board.selected, isNull);
    final rect = tester.getRect(boardFinder());
    expect(rect.width, lessThanOrEqualTo(280));
    expect(rect.width, closeTo(rect.height, 0.01));
    // The square a1 is bottom-left for White.
    final a1 = tester.getRect(find.byKey(ChessBoard.squareKey(0)));
    expect(a1.left, closeTo(rect.left, rect.width / 8));
    expect(a1.bottom, closeTo(rect.bottom, rect.width / 8));
    // No square is a button; a tap writes nothing and opens nothing.
    final node = tester.getSemantics(find.byKey(ChessBoard.squareKey(0)));
    expect(node.hasFlag(SemanticsFlag.isButton), isFalse);
    final calls = gateway.log.length;
    await tester.ensureVisible(find.byKey(ChessBoard.squareKey(12)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChessBoard.squareKey(12)));
    await tester.pumpAndSettle();
    expect(gateway.log.length, calls);
    expect(find.byType(ChessResultScreen), findsOneWidget);
    semantics.dispose();
  });

  group('Play again', () {
    testWidgets('Play again starts a game and opens it here; a second tap '
        'while it runs starts none', (tester) async {
      await pump(tester, fromAPage: true);
      final creating = Completer<void>();
      gateway.hold(creating);
      await tester.tap(playAgainButton());
      await tester.pump();
      expect(creates(), 1);
      expect(complete(tester).busy, isTrue);
      complete(tester).onPlayAgain!();
      await tester.pump();
      expect(creates(), 1);
      creating.complete();
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.byType(ChessResultScreen), findsNothing);
      final line = find.text(stepLine(ChessStepKind.invitationSent, 's2'));
      expect(line, findsOneWidget);
      expect(routeSession(tester, line), 's2');
      // Decision 6: I was White last time, so Ama is White now.
      expect(gateway.games['s2']!.whiteId, chessPartner);
      // Replaced, not pushed: back is the page under the result.
      GoRouter.of(tester.element(line)).pop();
      await tester.pumpAndSettle();
      expect(find.text(chessHostOpener), findsOneWidget);
    });

    testWidgets('whoever taps it invites, and the other plays White (the '
        'server decides)', (tester) async {
      await pump(tester, signedIn: chessPartner);
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(gateway.games['s2']!.initiatorId, chessPartner);
      expect(gateway.games['s2']!.whiteId, chessMe);
      expect(
        find.text(stepLine(ChessStepKind.invitationSent, 's2')),
        findsOneWidget,
      );
    });

    testWidgets('Play again handed the partner\'s new invitation opens '
        'that', (tester) async {
      await pump(tester);
      gateway.game = const ChessFacts.invited(sessionId: 's5');
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.byType(ChessResultScreen), findsNothing);
      final line = find.text(stepLine(ChessStepKind.invitation, 's5'));
      expect(line, findsOneWidget);
      expect(routeSession(tester, line), 's5');
      expect(gateway.games.containsKey('s2'), isFalse);
    });

    testWidgets('a failed Play again says so (chessStartFailureText) and can '
        'be tried again', (tester) async {
      await pump(tester);
      gateway.failNext(chessRefusal('INTERNAL_ERROR'));
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 1);
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(
        find.widgetWithText(GameFailureLine, GameStrings.couldNotStart),
        findsOneWidget,
      );
      expect(find.textContaining('INTERNAL'), findsNothing);
      expect(complete(tester).busy, isFalse);
      // The hourly limit, in the game's words.
      gateway.otherGamesThisHour = 5;
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 2);
      expect(
        find.widgetWithText(GameFailureLine, ChessStrings.tooManyGames(en)),
        findsOneWidget,
      );
      // Tried again: it works.
      gateway.otherGamesThisHour = 0;
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(creates(), 3);
      expect(
        find.text(stepLine(ChessStepKind.invitationSent, 's2')),
        findsOneWidget,
      );
    });
  });

  group('reported as seen', () {
    late List<String> seen;
    List<Override> seenOverride() => [
      gameResultSeenProvider.overrideWithValue((sessionId) {
        seen.add(sessionId);
        return Future<void>.value();
      }),
    ];
    setUp(() => seen = []);

    testWidgets('the result is reported as seen once it is drawn, and only '
        'for a completed game', (tester) async {
      await pump(tester, fromAPage: true, more: seenOverride());
      expect(seen, ['s1']);
      // A redraw says nothing more.
      shown.value = false;
      shown.value = true;
      await tester.pumpAndSettle();
      expect(seen, ['s1']);
      // Play again: never the new game.
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(find.byType(ChessResultScreen), findsNothing);
      expect(seen, ['s1']);
    });

    testWidgets('a game not completed is never reported', (tester) async {
      gateway.game = stillPlaying;
      forceResult = true;
      await pump(tester, more: seenOverride());
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(complete(tester).sessionId, isNull);
      expect(seen, isEmpty);
    });
  });

  testWidgets('the headline is announced once, after the partner\'s name '
      'has settled', (tester) async {
    final said = listenToAnnouncements(tester);
    gateway.game = const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    nameSettled = false;
    partnerName = null;
    await pump(tester);
    await tester.pump(const Duration(seconds: 1));
    // Drawn with its last two words held together (Task 21); said with
    // the plain space.
    expect(find.text('Checkmate. Your partner\u00A0won.'), findsOneWidget);
    expect(find.text('The game took 2 moves.'), findsOneWidget);
    expect(said, isEmpty);
    partnerName = 'Ama';
    nameSettled = true;
    shown.value = false;
    shown.value = true;
    await tester.pump();
    await tester.pump();
    expect(said, ['Checkmate. Ama won.']);
    // A rebuild, a new name, a new reading: nothing more.
    partnerName = 'Ama Serwaa';
    shown.value = false;
    shown.value = true;
    await tester.pump();
    live.fire();
    await tester.pumpAndSettle();
    expect(find.text('Checkmate. Ama Serwaa\u00A0won.'), findsOneWidget);
    expect(said, ['Checkmate. Ama won.']);
  });

  group('the sound', () {
    testWidgets('opened later (no witness) it is silent', (tester) async {
      // The route's witness saw this game only finished.
      witness = GameEndWitness()..note(finished: true);
      await pump(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ChessResultScreen), findsOneWidget);
      expect(events, isNot(contains('complete')));
      expect(events, isEmpty);
    });

    testWidgets('seen being played, the ending sounds once', (tester) async {
      witness =
          GameEndWitness()
            ..note(finished: false)
            ..note(finished: true);
      await pump(tester);
      await tester.pumpAndSettle();
      expect(events, ['complete']);
      shown.value = false;
      shown.value = true;
      await tester.pumpAndSettle();
      expect(events, ['complete']);
    });
  });

  test('one move reads as one move, not "1 moves"', () {
    expect(ChessStrings.movesPlayed(en, 1), 'The game took 1 move.');
    expect(ChessStrings.movesPlayed(en, 2), 'The game took 2 moves.');
  });
}
