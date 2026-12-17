import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_result_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/chess_router_host.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Every event the game fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.events);

  final List<String> events;

  @override
  void fire(GameEvent event) => events.add(event.name);

  @override
  void tick() => events.add('tick');
}

/// [uci] from [fen], said by moveSentence.
String _said(
  String fen,
  String uci, {
  required bool mine,
  String? name = 'Ama',
}) {
  final before = ChessPosition.fromFen(fen);
  final move = chessMoveFromUci(before, uci)!;
  return ChessStrings.moveSentence(en, 
    before,
    move,
    mine: mine,
    name: name,
    givesCheck: chessInCheck(chessPlay(before, move)),
  );
}

/// The partner's last move replayed on opening and live, once per move per
/// app run (as Snakes' replay): the position before it, the lead, the move,
/// then its sentence in the line and read aloud. A tap ends it; Reduce
/// Motion shows it at its end; my own move and a finished game opened later
/// are never replayed. And every form of moveSentence.
void main() {
  setUpAll(loadGameTestFonts);

  group('moveSentence', () {
    const start = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
    const afterE4 =
        'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1';
    // 1. e4 d5 2. exd5 Nf6 3. c4: Black to move, Nxd5 takes a pawn.
    const knightTakes =
        'rnbqkb1r/ppp1pppp/5n2/3P4/2P5/8/PP1P1PPP/RNBQKBNR b KQkq - 0 3';
    const castleWhite = 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1';
    const castleBlack = 'r3k2r/8/8/8/8/8/8/R3K2R b KQkq - 0 1';
    const passant = 'k7/8/8/8/3pP3/8/8/K7 b - e3 0 1';
    const promote = 'k7/4P3/8/8/8/8/8/K6R w - - 0 1';
    const promoteQuiet = '8/4P3/k7/8/8/8/8/K7 w - - 0 1';
    const foolsMate =
        'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq - 0 2';

    test('a move', () {
      expect(_said(afterE4, 'g8f6', mine: false), 'Ama moved a knight to f6.');
      expect(_said(start, 'g1f3', mine: true), 'You moved a knight to f3.');
      expect(
        _said(afterE4, 'g8f6', mine: false, name: null),
        'Your partner moved a knight to f6.',
      );
    });

    test('a capture', () {
      expect(
        _said(knightTakes, 'f6d5', mine: false),
        "Ama's knight took your pawn on d5.",
      );
      expect(
        _said(knightTakes, 'f6d5', mine: true),
        "Your knight took Ama's pawn on d5.",
      );
      expect(
        _said(knightTakes, 'f6d5', mine: false, name: null),
        "Your partner's knight took your pawn on d5.",
      );
      expect(
        _said(knightTakes, 'f6d5', mine: true, name: null),
        "Your knight took your partner's pawn on d5.",
      );
    });

    test('castling on the king\'s side', () {
      expect(
        _said(castleBlack, 'e8g8', mine: false),
        "Ama castled on the king's side.",
      );
      expect(
        _said(castleWhite, 'e1g1', mine: true),
        "You castled on the king's side.",
      );
    });

    test('castling on the queen\'s side', () {
      expect(
        _said(castleBlack, 'e8c8', mine: false),
        "Ama castled on the queen's side.",
      );
      expect(
        _said(castleWhite, 'e1c1', mine: true, name: null),
        "You castled on the queen's side.",
      );
    });

    test('en passant', () {
      expect(
        _said(passant, 'd4e3', mine: false),
        "Ama's pawn took your pawn in passing.",
      );
      expect(
        _said(passant, 'd4e3', mine: true, name: null),
        "Your pawn took your partner's pawn in passing.",
      );
    });

    test('promotion', () {
      expect(
        _said(promoteQuiet, 'e7e8n', mine: false),
        "Ama's pawn reached the last row and became a knight.",
      );
      expect(
        _said(promoteQuiet, 'e7e8r', mine: true),
        'Your pawn reached the last row and became a rook.',
      );
    });

    test('with check, a second sentence: mine and theirs, named and '
        'unnamed', () {
      expect(
        _said(foolsMate, 'd8h4', mine: false),
        'Ama moved a queen to h4. You are in check.',
      );
      expect(
        _said(foolsMate, 'd8h4', mine: false, name: null),
        'Your partner moved a queen to h4. You are in check.',
      );
      expect(
        _said(promote, 'e7e8q', mine: true),
        'Your pawn reached the last row and became a queen. Ama is in check.',
      );
      expect(
        _said(promote, 'e7e8q', mine: true, name: null),
        'Your pawn reached the last row and became a queen. Your partner is '
        'in check.',
      );
    });

    test('without check, one sentence', () {
      expect(
        _said(promoteQuiet, 'e7e8q', mine: true),
        'Your pawn reached the last row and became a queen.',
      );
    });
  });

  group('the replay', () {
    late FakeChessGateway gateway;
    late ChessPassThrough via;
    late ControlledLive live;
    late List<String> events;
    late List<String> said;

    setUp(() {
      gateway = FakeChessGateway();
      via = ChessPassThrough(gateway);
      live = ControlledLive();
      events = [];
      said = [];
    });

    void listen(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            message,
          ) async {
            final event = message as Map<Object?, Object?>;
            if (event['type'] == 'announce') {
              said.add(
                (event['data'] as Map<Object?, Object?>)['message'] as String,
              );
            }
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
    }

    Widget step(ChessReading reading) =>
        ChessPlayScreen(reading: reading, partnerName: 'Ama');

    /// The game opened with its opening read held: returns once the
    /// loading screen is up; [land] hands the read in and pumps to the
    /// play screen's first frame.
    Future<void> open(
      WidgetTester tester, {
      required ChessFacts game,
      bool reduceMotion = false,
      bool fromAPage = false,
      bool hold = true,
    }) async {
      gateway.game = game;
      listen(tester);
      final opening = Completer<void>();
      if (hold) via.state = opening;
      await pumpChessStep(
        tester,
        overrides: [
          ...chessOverrides(gateway: gateway, via: via),
          gameFeedbackProvider.overrideWith(
            (ref) => _RecordingFeedback(ref, events),
          ),
        ],
        live: live,
        step: step,
        reduceMotion: reduceMotion,
        fromAPage: fromAPage,
      );
      if (!hold) return;
      opening.complete();
      await _toBoard(tester);
    }

    ChessBoard boardOf(WidgetTester tester) =>
        tester.widget<ChessBoard>(find.byType(ChessBoard));

    Finder square(String label) => find.bySemanticsLabel(label);

    Finder sentence(String text) => find.descendant(
      of: find.byKey(ChessPlayScreen.sentenceKey),
      matching: find.text(text),
    );

    const ama = "Ama moved a pawn to e5.";

    testWidgets('opening on the partner\'s new move shows the position before '
        'it, then the move, then says it', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      // The position before it: Black's pawn still on e7, still Ama's move.
      expect(square('Black pawn on e7'), findsOneWidget);
      expect(square('e5, empty'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      expect(boardOf(tester).onSquare, isNull, reason: 'no touch meanwhile');
      expect(find.byKey(ChessPlayScreen.sentenceKey), findsNothing);

      // The lead, then the pawn crossing.
      await tester.pump(ChessTiming.replayLead ~/ 2);
      expect(boardOf(tester).moving, isNull);
      await tester.pump(ChessTiming.replayLead ~/ 2 + ChessTiming.move ~/ 2);
      final moving = boardOf(tester).moving;
      expect(moving, isNotNull);
      expect(moving!.from, chessSquare('e7'));
      expect(moving.to, chessSquare('e5'));
      expect(moving.t, inExclusiveRange(0, 1));
      expect(said, isEmpty);

      // Then the position as it is, and the sentence, said.
      await tester.pump(
        ChessTiming.move ~/ 2 + const Duration(milliseconds: 1),
      );
      await tester.pump();
      expect(boardOf(tester).moving, isNull);
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(sentence(ama), findsOneWidget);
      expect(boardOf(tester).onSquare, isNotNull);
      await tester.pumpAndSettle();
      expect(said, [ama]);
    });

    testWidgets('it is replayed once: reopening shows the position as it is', (
      tester,
    ) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'e7e5']),
        fromAPage: true,
      );
      await tester.pumpAndSettle();
      expect(said, [ama]);

      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(find.byType(ChessPlayScreen), findsNothing);
      final opening = Completer<void>();
      via.state = opening;
      await tester.tap(find.text(chessHostOpener));
      await tester.pump();
      await tester.pumpAndSettle();
      opening.complete();
      await _toBoard(tester);
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(said, [ama], reason: 'said once, when it was replayed');
    });

    testWidgets('left mid-replay and opened again: not replayed', (
      tester,
    ) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'e7e5']),
        fromAPage: true,
      );
      await tester.pump(ChessTiming.replayLead);
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      final before = said.length;
      final opening = Completer<void>();
      via.state = opening;
      await tester.tap(find.text(chessHostOpener));
      await tester.pump();
      await tester.pumpAndSettle();
      opening.complete();
      await _toBoard(tester);
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(said, hasLength(before), reason: 'nothing said on reopening');
    });

    testWidgets('only the newest move is replayed', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'e7e5', 'g1f3', 'b8c6']),
      );
      // Everything before Ama's newest is already in place.
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(square('White knight on f3'), findsOneWidget);
      expect(square('Black knight on b8'), findsOneWidget);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      final moving = boardOf(tester).moving!;
      expect(moving.from, chessSquare('b8'));
      expect(moving.to, chessSquare('c6'));
      await tester.pumpAndSettle();
      expect(square('Black knight on c6'), findsOneWidget);
      expect(said, ['Ama moved a knight to c6.']);
    });

    testWidgets('a tap ends it at its end', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      expect(square('Black pawn on e7'), findsOneWidget);
      await tester.tap(find.byType(ChessBoard));
      await tester.pump();
      expect(boardOf(tester).moving, isNull);
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(sentence(ama), findsOneWidget);
      // Nothing moves afterwards.
      await tester.pump(ChessTiming.replayLead + ChessTiming.move);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(said, [ama]);
    });

    testWidgets('a tap during the slide ends it too', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      expect(boardOf(tester).moving, isNotNull);
      await tester.tap(find.byType(ChessBoard));
      await tester.pump();
      expect(boardOf(tester).moving, isNull);
      expect(square('Black pawn on e5'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('under reduce motion the position and the sentence are there '
        'at once', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'e7e5']),
        reduceMotion: true,
      );
      expect(boardOf(tester).moving, isNull);
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(sentence(ama), findsOneWidget);
      await tester.pump();
      expect(said, [ama]);
      await tester.pumpAndSettle();
      expect(said, [ama]);
    });

    testWidgets('my own move is not replayed', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4']));
      expect(square('White pawn on e4'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(find.byKey(ChessPlayScreen.sentenceKey), findsNothing);
      expect(said, isEmpty);
    });

    testWidgets('my move made on this phone is shown once, not replayed', (
      tester,
    ) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      await tester.pumpAndSettle();
      said.clear();
      await tester.tap(square('White knight on g1'));
      await tester.pump();
      await tester.tap(square('Move knight to f3'));
      await tester.pump();
      expect(boardOf(tester).moving!.from, chessSquare('g1'));
      await tester.pumpAndSettle();
      expect(square('White knight on f3'), findsOneWidget);
      expect(find.byKey(ChessPlayScreen.sentenceKey), findsNothing);
      expect(said, isEmpty);
    });

    testWidgets('a live move by the partner while my board is open is played '
        'the same way', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4']));
      await tester.pumpAndSettle();
      gateway.partnerMoves('e7e5');
      live.fire();
      // The read lands: the position before it, then the move.
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump();
      }
      expect(square('Black pawn on e7'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      expect(boardOf(tester).moving!.to, chessSquare('e5'));
      await tester.pumpAndSettle();
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(sentence(ama), findsOneWidget);
      expect(said, [ama]);
    });

    testWidgets('a reading that arrives mid-replay changes nothing until it '
        'ends', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      await tester.pump(ChessTiming.replayLead ~/ 2);
      live.fire();
      await tester.pump();
      await tester.pump();
      expect(square('Black pawn on e7'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(said, [ama], reason: 'said once');
    });

    testWidgets('my castling on this phone slides the rook too', (
      tester,
    ) async {
      await open(
        tester,
        game: const ChessFacts().after([
          'e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6', //
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(square('White king on e1'));
      await tester.pump();
      await tester.tap(square('Move king to g1'));
      await tester.pump();
      await tester.pump(ChessTiming.move ~/ 2);
      final rook = boardOf(tester).moving!.alongside!;
      expect((rook.from, rook.to), (chessSquare('h1'), chessSquare('f1')));
      await tester.pumpAndSettle();
      expect(square('White rook on f1'), findsOneWidget);
      expect(square('White king on g1'), findsOneWidget);
    });

    testWidgets('the board handed a game already over on opening replays '
        'nothing (Review Focus 12)', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']),
      );
      expect(square('Black queen on h4'), findsOneWidget);
      expect(boardOf(tester).moving, isNull);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(find.byKey(ChessPlayScreen.sentenceKey), findsNothing);
      expect(said, isEmpty);
      expect(events, isEmpty);
    });

    testWidgets('castling slides the rook as well as the king', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after([
          'e2e4', 'e7e5', 'g1f3', 'g8f6', 'f1c4', 'f8c5', 'd2d3', 'e8g8', //
        ]),
      );
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      final moving = boardOf(tester).moving!;
      expect((moving.from, moving.to), (chessSquare('e8'), chessSquare('g8')));
      final rook = moving.alongside!;
      expect(rook.piece, const ChessPiece(ChessSide.black, ChessKind.rook));
      expect((rook.from, rook.to), (chessSquare('h8'), chessSquare('f8')));
      await tester.pumpAndSettle();
      expect(square('Black rook on f8'), findsOneWidget);
      expect(said, ["Ama castled on the king's side."]);
    });
  });

  testWidgets('a finished game opened later replays nothing and makes no '
      'sound', (tester) async {
    final gateway = FakeChessGateway();
    final via = ChessPassThrough(gateway);
    final live = ControlledLive();
    final events = <String>[];
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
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
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    // Ama mated me while the board was closed.
    gateway.game = const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    await pumpChessRouter(
      tester,
      overrides: [
        ...chessOverrides(gateway: gateway, via: via),
        gameFeedbackProvider.overrideWith(
          (ref) => _RecordingFeedback(ref, events),
        ),
      ],
      live: live,
      reduceMotion: false,
      fromAPage: false,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChessPlayScreen), findsNothing);
    expect(find.byType(ChessResultScreen), findsOneWidget);
    final board = tester.widget<ChessBoard>(find.byType(ChessBoard));
    expect(board.moving, isNull);
    expect(events, isEmpty, reason: 'no sound');
    expect(
      said.where((line) => line.contains('moved a queen')),
      isEmpty,
      reason: 'no move is said',
    );
    live.fire();
    await tester.pumpAndSettle();
    expect(find.byType(ChessResultScreen), findsOneWidget);
    expect(events, isEmpty);
  });
}

/// Pumps until the play screen is drawn (the held read has landed). With
/// motion the board arrives first (owner 2026-12-15) and an opening replay
/// waits for it: the entrance is played through here, so a test begins
/// where it always did -- the replay on its first frame. The entrance
/// itself is chess_entrance_test's.
Future<void> _toBoard(WidgetTester tester) async {
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump();
    if (find.byType(ChessPlayScreen).evaluate().isNotEmpty) {
      final intro = tester.widget<ChessBoard>(find.byType(ChessBoard)).intro;
      if (intro == null || intro.value >= 1) return;
      // A hair past its length: a run is over on the first frame after its
      // end, not on the one that reaches it.
      await tester.pump(
        ChessBoardIntro.length + const Duration(milliseconds: 1),
      );
      return;
    }
  }
  fail('the play screen was never drawn');
}
