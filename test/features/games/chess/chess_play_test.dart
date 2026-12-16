import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Passes every call through to the fake, holding getState while [state]
/// is set.
class _HeldReads implements ChessGateway {
  _HeldReads(this.inner);

  final FakeChessGateway inner;

  /// The next getState is acted on, and answered when this completes.
  Completer<void>? state;

  @override
  Future<ChessSession> getState(String sessionId) async {
    final held = state;
    state = null;
    final reply = inner.getState(sessionId);
    if (held != null) await held.future;
    return reply;
  }

  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) => inner.sendMove(sessionId: sessionId, ply: ply, uci: uci);

  @override
  Future<void> acceptSession(String sessionId) =>
      inner.acceptSession(sessionId);

  @override
  Future<void> answerDraw(String sessionId, {required bool accept}) =>
      inner.answerDraw(sessionId, accept: accept);

  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) => inner.createSession(
    relationshipId: relationshipId,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<void> endSession(String sessionId, {required String whileStatus}) =>
      inner.endSession(sessionId, whileStatus: whileStatus);

  @override
  Future<ChessSession?> getActiveSession(String relationshipId) =>
      inner.getActiveSession(relationshipId);

  @override
  Future<void> offerDraw(String sessionId, {required int ply}) =>
      inner.offerDraw(sessionId, ply: ply);

  @override
  Future<void> resign(String sessionId) => inner.resign(sessionId);
}

/// [_HeldReads], whose next [internal] sendMove calls answer INTERNAL_ERROR:
/// after the server made the move when [commit], else before it acts.
class _Internal extends _HeldReads {
  _Internal(super.inner, {required this.internal, required this.commit});

  int internal;
  final bool commit;

  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) async {
    if (internal > 0) {
      internal--;
      if (commit) {
        await inner.sendMove(sessionId: sessionId, ply: ply, uci: uci);
      }
      throw chessRefusal('INTERNAL_ERROR');
    }
    return inner.sendMove(sessionId: sessionId, ply: ply, uci: uci);
  }
}

/// The play screen alone, under the real session gate, over the fake
/// referee: a move picked by two taps and sent once through one write
/// gate; promotion asked first; check, the last move and captures shown;
/// a failure in place, news and lesson 2; the ending; Reduce Motion; an
/// unknown partner; and a game opened again in the same app run.
void main() {
  setUpAll(loadGameTestFonts);

  late FakeChessGateway gateway;
  late ControlledLive live;
  String? partnerName = 'Ama';
  var endings = 0;

  setUp(() {
    gateway = FakeChessGateway();
    live = ControlledLive();
    partnerName = 'Ama';
    endings = 0;
  });
  tearDown(() => gateway.verifyAllUsed());

  Widget step(ChessReading reading) => ChessPlayScreen(
    reading: reading,
    partnerName: partnerName,
    onEndingShown: () => endings++,
  );

  Future<void> pumpGame(
    WidgetTester tester, {
    ChessFacts? game,
    String? name = 'Ama',
    bool reduceMotion = true,
    bool fromAPage = false,
    ChessGateway? via,
  }) async {
    if (game != null) gateway.game = game;
    partnerName = name;
    await pumpChessStep(
      tester,
      overrides: chessOverrides(gateway: gateway, partnerName: name, via: via),
      live: live,
      step: step,
      fromAPage: fromAPage,
      reduceMotion: reduceMotion,
    );
  }

  Finder square(String label) => find.bySemanticsLabel(label);

  Future<void> tapLabel(WidgetTester tester, String label) async {
    expect(square(label), findsOneWidget, reason: label);
    await tester.tap(square(label));
    await tester.pump();
  }

  ChessBoard boardOf(WidgetTester tester) =>
      tester.widget<ChessBoard>(find.byType(ChessBoard));

  List<({int ply, String uci})> sends() => [
    for (final call in gateway.log)
      if (call.name == 'sendMove')
        (ply: call.args['ply']! as int, uci: call.args['uci']! as String),
  ];

  int sq(String name) => chessSquare(name);

  /// The text of the status sentence.
  String status(WidgetTester tester) =>
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(ChessPlayScreen.statusKey),
              matching: find.byType(Text),
            ),
          )
          .data!;

  Finder rowMarks(Key row, ChessPiece piece) => find.descendant(
    of: find.byKey(row),
    matching: find.byWidgetPredicate(
      (widget) => widget is ChessPieceMark && widget.piece == piece,
    ),
  );

  testWidgets('my move: a piece, then a square, and the move is sent once', (
    tester,
  ) async {
    await pumpGame(tester);
    expect(status(tester), ChessStrings.yourMove(en));
    await tapLabel(tester, 'White knight on g1');
    expect(square('White knight on g1, selected'), findsOneWidget);
    expect(boardOf(tester).targets, {sq('f3'), sq('h3')});
    await tapLabel(tester, 'Move knight to f3');
    await tester.pumpAndSettle();

    expect(sends(), [(ply: 0, uci: 'g1f3')]);
    expect(status(tester), "It is Ama's move.");
    expect(square('White knight on f3'), findsOneWidget);
    expect(square('g1, empty'), findsOneWidget);
    expect(boardOf(tester).selected, isNull);
  });

  testWidgets('a move that goes through shows the sent tick', (
    tester,
  ) async {
    await pumpGame(tester, reduceMotion: false);
    await tester.pumpAndSettle();
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'Move knight to f3');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('game-sent-tick')), findsOneWidget);
    expect(find.text(ChessStrings.moveSent(en)), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-sent-tick')), findsNothing);
  });

  testWidgets('a move that does not go through shows no tick', (
    tester,
  ) async {
    await pumpGame(tester, reduceMotion: false);
    await tester.pumpAndSettle();
    gateway.loseNextReplies(2);
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'Move knight to f3');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('game-sent-tick')), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-sent-tick')), findsNothing);
  });

  testWidgets('while a move is in flight the board takes no touch', (
    tester,
  ) async {
    await pumpGame(tester);
    final hold = Completer<void>();
    gateway.hold(hold);
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'Move knight to f3');
    expect(sends(), hasLength(1));
    // The piece is shown where it went; the board offers no tap.
    expect(square('White knight on f3'), findsOneWidget);
    expect(boardOf(tester).onSquare, isNull);
    await tester.tap(find.byKey(ChessBoard.squareKey(sq('b1'))));
    await tester.pump();
    await tester.tap(find.byKey(ChessBoard.squareKey(sq('c3'))));
    await tester.pump();
    expect(sends(), hasLength(1));

    hold.complete();
    await tester.pumpAndSettle();
    expect(sends(), hasLength(1));
    expect(boardOf(tester).onSquare, isNotNull);
  });

  testWidgets('not my move: a touch sends nothing', (tester) async {
    await pumpGame(tester, game: const ChessFacts().after(['e2e4']));
    expect(status(tester), "It is Ama's move.");
    await tapLabel(tester, 'White knight on g1');
    expect(boardOf(tester).selected, isNull);
    await tester.tap(find.byKey(ChessBoard.squareKey(sq('f3'))));
    await tester.pumpAndSettle();
    expect(sends(), isEmpty);
  });

  testWidgets('Black sees the board from Black\'s side and moves Black\'s '
      'pieces', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts(
        whiteId: chessPartner,
        currentTurn: chessPartner,
      ).after(['e2e4']),
    );
    expect(boardOf(tester).viewer, ChessSide.black);
    // The bottom-left corner is h8 for Black.
    final h8 = tester.getCenter(find.byKey(ChessBoard.squareKey(sq('h8'))));
    final a1 = tester.getCenter(find.byKey(ChessBoard.squareKey(sq('a1'))));
    expect(h8.dy, greaterThan(a1.dy));
    expect(h8.dx, lessThan(a1.dx));

    await tapLabel(tester, 'Black knight on g8');
    await tapLabel(tester, 'Move knight to f6');
    await tester.pumpAndSettle();
    expect(sends(), [(ply: 1, uci: 'g8f6')]);
    expect(square('Black knight on f6'), findsOneWidget);
  });

  group('promotion', () {
    const lastRow = ChessFacts(fen: '8/P7/8/8/8/8/8/k6K w - - 0 1');

    testWidgets('a promotion asks first', (tester) async {
      await pumpGame(tester, game: lastRow);
      await tapLabel(tester, 'White pawn on a7');
      await tapLabel(tester, 'Move pawn to a8');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.promotionTitle(en)), findsOneWidget);
      expect(sends(), isEmpty);

      // Four real buttons, the first with focus (Review Focus 7).
      for (final kind in [
        ChessKind.queen,
        ChessKind.rook,
        ChessKind.bishop,
        ChessKind.knight,
      ]) {
        final label = ChessStrings.promoteTo(en, kind);
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          containsSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            // Each takes focus, as one node (Task 21).
            isFocusable: true,
          ),
        );
        expect(find.widgetWithText(GameSecondaryButton, label), findsOneWidget);
      }
      expect(
        Focus.of(
          tester.element(find.text(ChessStrings.promoteTo(en, ChessKind.queen))),
        ).hasPrimaryFocus,
        isTrue,
      );
      expect(ChessStrings.promoteTo(en, ChessKind.queen), 'Promote to a\u00A0queen');

      await tester.tap(find.text('Promote to a\u00A0rook'));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.promotionTitle(en)), findsNothing);
      expect(sends(), [(ply: 0, uci: 'a7a8r')]);
      expect(square('White rook on a8'), findsOneWidget);
    });

    // Review Phase 3 M3: a refresh that changes nothing (a live event, a
    // resume) must not drop the piece chosen.
    testWidgets('a refresh while the picker is open keeps the choice', (
      tester,
    ) async {
      await pumpGame(tester, game: lastRow);
      await tapLabel(tester, 'White pawn on a7');
      await tapLabel(tester, 'Move pawn to a8');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.promotionTitle(en)), findsOneWidget);
      live.fire();
      await tester.pumpAndSettle();
      expect(gateway.count('getState'), 2);
      await tester.tap(find.text('Promote to a\u00A0rook'));
      await tester.pumpAndSettle();
      expect(sends(), [(ply: 0, uci: 'a7a8r')]);
      expect(square('White rook on a8'), findsOneWidget);
    });

    testWidgets('the game ending while the picker is open sends nothing', (
      tester,
    ) async {
      await pumpGame(
        tester,
        game: const ChessFacts(fen: '8/P7/8/8/8/8/8/k6K w - - 0 1', ply: 4),
      );
      await tapLabel(tester, 'White pawn on a7');
      await tapLabel(tester, 'Move pawn to a8');
      await tester.pumpAndSettle();
      gateway.partnerResigns();
      live.fire();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Promote to a\u00A0rook'));
      await tester.pumpAndSettle();
      expect(sends(), isEmpty);
    });

    testWidgets('a promotion dismissed sends nothing and keeps the pawn '
        'selected', (tester) async {
      await pumpGame(tester, game: lastRow);
      await tapLabel(tester, 'White pawn on a7');
      await tapLabel(tester, 'Move pawn to a8');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.promotionTitle(en)), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.promotionTitle(en)), findsNothing);
      expect(sends(), isEmpty);
      expect(square('White pawn on a7, selected'), findsOneWidget);
      expect(boardOf(tester).onSquare, isNotNull);
    });
  });

  testWidgets('check is said and marked', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts().after(['f2f3', 'e7e6', 'e2e4', 'd8h4']),
    );
    expect(status(tester), startsWith('You are in check.'));
    expect(status(tester), 'You are in check. It is your move.');
    expect(square('White king on e1, in check'), findsOneWidget);
    expect(boardOf(tester).checkSquare, sq('e1'));
  });

  testWidgets('the last move is marked', (tester) async {
    await pumpGame(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
    expect(boardOf(tester).lastMove, (from: sq('e7'), to: sq('e5')));
  });

  // Review Phase 3 M8: the captured pieces are worked out once per
  // position, not on every build (a tap, a gate change, a setState).
  testWidgets('captured pieces are counted once per position', (tester) async {
    await pumpGame(tester, game: const ChessFacts().after(['e2e4', 'd7d5']));
    final first = chessCapturedReplays;
    expect(first, greaterThan(0));
    await tapLabel(tester, 'White pawn on e4');
    await tapLabel(tester, 'White pawn on e4, selected');
    await tapLabel(tester, 'White knight on g1');
    await tester.pumpAndSettle();
    expect(chessCapturedReplays, first);

    // A new position counts again.
    await tapLabel(tester, 'White pawn on e4');
    await tapLabel(tester, 'Move pawn to d5 and capture the pawn');
    await tester.pumpAndSettle();
    expect(chessCapturedReplays, greaterThan(first));
  });

  testWidgets('captured pieces are shown by whoever took them', (tester) async {
    // I take a pawn, Ama a pawn, I a knight.
    await pumpGame(
      tester,
      game: const ChessFacts().after([
        'e2e4',
        'd7d5',
        'e4d5',
        'g8f6',
        'b1c3',
        'f6d5',
        'c3d5',
      ]),
    );
    const black = ChessSide.black, white = ChessSide.white;
    expect(
      rowMarks(
        ChessPlayScreen.myRowKey,
        const ChessPiece(black, ChessKind.pawn),
      ),
      findsOneWidget,
    );
    expect(
      rowMarks(
        ChessPlayScreen.myRowKey,
        const ChessPiece(black, ChessKind.knight),
      ),
      findsOneWidget,
    );
    expect(
      rowMarks(
        ChessPlayScreen.partnerRowKey,
        const ChessPiece(white, ChessKind.pawn),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ChessPlayScreen.partnerRowKey),
        matching: find.byType(ChessPieceMark),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        ChessStrings.playerRow(en, 
          name: 'Ama',
          mine: false,
          side: black,
          taken: const [ChessKind.pawn],
        ),
      ),
      findsOneWidget,
    );
    expect(
      ChessStrings.playerRow(en, 
        mine: true,
        side: white,
        taken: const [ChessKind.pawn, ChessKind.knight],
      ),
      'You play White and have taken a pawn and a knight.',
    );
  });

  group('a move that does not go through', () {
    testWidgets('a move that failed in place puts the piece back and says '
        'so; the line goes when the position changes', (tester) async {
      await pumpGame(tester);
      // The server makes the move; both replies are lost.
      gateway.loseNextReplies(2);
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.moveNotSent(en)), findsOneWidget);
      expect(square('White knight on g1'), findsOneWidget);
      expect(square('f3, empty'), findsOneWidget);
      expect(boardOf(tester).onSquare, isNotNull);

      // The partner's phone (or this one's live event) reads the game: the
      // move was made, so the position changed and the line is gone.
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
      expect(square('White knight on f3'), findsOneWidget);
    });

    // Review Phase 3 M2: the server answered twice but did not move.
    testWidgets('INTERNAL_ERROR twice and the move was not made: the piece '
        'goes back and the line says so', (tester) async {
      final via = _Internal(gateway, internal: 2, commit: false);
      await pumpGame(tester, via: via);
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();
      expect(via.internal, 0);
      expect(find.text(ChessStrings.moveNotSent(en)), findsOneWidget);
      expect(square('White knight on g1'), findsOneWidget);
      expect(boardOf(tester).onSquare, isNotNull);

      // A second try goes through, and the line goes with it.
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
      expect(square('White knight on f3'), findsOneWidget);
    });

    testWidgets('INTERNAL_ERROR twice after the server made the move: shown '
        'as made, with no line', (tester) async {
      final via = _Internal(gateway, internal: 2, commit: true);
      await pumpGame(tester, via: via);
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
      expect(square('White knight on f3'), findsOneWidget);
      expect(status(tester), "It is Ama's move.");
    });

    testWidgets('a move the server would not accept says nothing changed', (
      tester,
    ) async {
      await pumpGame(tester);
      gateway.failNext(chessRefusal('ILLEGAL_MOVE'));
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.moveNotAccepted(en)), findsOneWidget);
      expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
      expect(square('White knight on g1'), findsOneWidget);
      expect(gateway.count('getState'), 1);

      // A second try sends again, and the line goes with it.
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.moveNotAccepted(en)), findsNothing);
      expect(square('White knight on f3'), findsOneWidget);
    });

    testWidgets('a refused move that is news shows the game as it now is, '
        'with no failure line', (tester) async {
      await pumpGame(tester);
      // Meanwhile, from another phone: d4, and Ama's d5. My move again.
      gateway.game = const ChessFacts().after(['d2d4', 'd7d5']);
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      await tester.pumpAndSettle();

      expect(sends(), [(ply: 0, uci: 'g1f3')]);
      expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
      expect(find.text(ChessStrings.moveNotAccepted(en)), findsNothing);
      expect(square('White pawn on d4'), findsOneWidget);
      expect(square('Black pawn on d5'), findsOneWidget);
      expect(square('White knight on g1'), findsOneWidget);
      expect(status(tester), ChessStrings.yourMove(en));
      expect(boardOf(tester).onSquare, isNotNull);
    });

    testWidgets('a move that landed whose re-read is still out keeps the '
        'board quiet; when it lands with data the board answers again', (
      tester,
    ) async {
      final via = _HeldReads(gateway);
      await pumpGame(tester, via: via);
      // The first reply is lost after the server made the move; the resend
      // answers existing, so the game is read again -- and that read is
      // held.
      gateway.loseNextReplies(1);
      final reread = Completer<void>();
      via.state = reread;
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(sends(), hasLength(2));
      expect(find.text(chessHostLoading), findsNothing);
      expect(boardOf(tester).onSquare, isNull);
      expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
      // The move stays shown where it went meanwhile.
      expect(square('White knight on f3'), findsOneWidget);

      reread.complete();
      await tester.pumpAndSettle();
      expect(boardOf(tester).onSquare, isNotNull);
      expect(square('White knight on f3'), findsOneWidget);
      expect(status(tester), "It is Ama's move.");
    });
  });

  group('the ending', () {
    testWidgets('handed a finished game, it shows the last move and calls '
        'onEndingShown once', (tester) async {
      await pumpGame(
        tester,
        game: const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']),
      );
      expect(boardOf(tester).lastMove, (from: sq('d8'), to: sq('h4')));
      expect(square('Black queen on h4'), findsOneWidget);
      expect(endings, 1);
      live.fire();
      await tester.pumpAndSettle();
      expect(endings, 1);
    });

    testWidgets('my mating move is shown to its end, then onEndingShown, '
        'once', (tester) async {
      await pumpGame(
        tester,
        reduceMotion: false,
        game: const ChessFacts(
          whiteId: chessPartner,
          currentTurn: chessPartner,
        ).after(['f2f3', 'e7e5', 'g2g4']),
      );
      await tapLabel(tester, 'Black queen on d8');
      await tapLabel(tester, 'Move queen to h4');
      expect(boardOf(tester).moving, isNotNull);
      expect(endings, 0);
      await tester.pump(const Duration(milliseconds: 100));
      expect(endings, 0);
      await tester.pumpAndSettle();
      expect(boardOf(tester).moving, isNull);
      expect(endings, 1);
      expect(sends(), [(ply: 3, uci: 'd8h4')]);
    });
  });

  group('motion', () {
    testWidgets('under reduce motion a move is at its end at once', (
      tester,
    ) async {
      await pumpGame(tester);
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      expect(boardOf(tester).moving, isNull);
      expect(square('White knight on f3'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('with motion the piece crosses the board in ChessTiming.move', (
      tester,
    ) async {
      await pumpGame(tester, reduceMotion: false);
      await tapLabel(tester, 'White knight on g1');
      await tapLabel(tester, 'Move knight to f3');
      final moving = boardOf(tester).moving;
      expect(moving, isNotNull);
      expect(moving!.from, sq('g1'));
      expect(moving.to, sq('f3'));
      await tester.pump(ChessTiming.move ~/ 2);
      expect(boardOf(tester).moving!.t, inExclusiveRange(0, 1));
      await tester.pump(
        ChessTiming.move ~/ 2 + const Duration(milliseconds: 1),
      );
      await tester.pump();
      expect(boardOf(tester).moving, isNull);
      expect(square('White knight on f3'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('an unknown partner is "your partner" in every sentence', (
    tester,
  ) async {
    // Ama is in check, on her move.
    await pumpGame(
      tester,
      name: null,
      game: const ChessFacts().after(['e2e4', 'f7f6', 'd1h5']),
    );
    expect(
      status(tester),
      "Your partner is in check. It is your partner's move.",
    );
    expect(
      find.bySemanticsLabel(
        ChessStrings.playerRow(en, 
          name: null,
          mine: false,
          side: ChessSide.black,
          taken: const [],
        ),
      ),
      findsOneWidget,
    );
    expect(
      ChessStrings.playerRow(en, 
        name: null,
        mine: false,
        side: ChessSide.black,
        taken: const [],
      ),
      'Your partner plays Black and has taken nothing yet.',
    );
    expect(find.textContaining('Partner '), findsNothing);
    expect(find.textContaining('opponent'), findsNothing);
  });

  testWidgets('opened a second time in the same app run, it shows the game '
      'as it is now (Review Focus 10)', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts().after(['e2e4']),
      fromAPage: true,
    );
    expect(square('Black pawn on e7'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(ChessPlayScreen), findsNothing);

    gateway.partnerMoves('e7e5');
    await tester.tap(find.text(chessHostOpener));
    await tester.pumpAndSettle();
    expect(find.byType(ChessPlayScreen), findsOneWidget);
    expect(square('Black pawn on e5'), findsOneWidget);
    expect(square('e7, empty'), findsOneWidget);
    expect(status(tester), ChessStrings.yourMove(en));
  });

  testWidgets('every square is a button with a name while the board takes '
      'touches', (tester) async {
    await pumpGame(tester);
    final node = tester.getSemantics(square('White knight on g1'));
    expect(node.getSemanticsData().hasFlag(SemanticsFlag.isButton), isTrue);
  });
}
