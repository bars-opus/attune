import 'package:attune/features/games/chess/domain/chess_touch.dart';
import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a tap on a square does: one test per branch, first match.
void main() {
  final start = ChessPosition.start;
  int sq(String name) => chessSquare(name);

  ChessTouch touch(
    String square, {
    ChessPosition? position,
    ChessSide viewer = ChessSide.white,
    bool canMove = true,
    String? selected,
  }) => chessTouch(
    position: position ?? start,
    viewer: viewer,
    canMove: canMove,
    selected: selected == null ? null : sq(selected),
    square: sq(square),
  );

  Set<String> targetsOf(ChessTouch touch) => {
    for (final move in (touch as ChessTouchSelect).moves)
      chessSquareName(move.to),
  };

  test('not my move: the partner\'s move, whatever is touched', () {
    expect(touch('g1', canMove: false), isA<ChessTouchPartnersMove>());
    expect(
      touch('f3', canMove: false, selected: 'g1'),
      isA<ChessTouchPartnersMove>(),
    );
  });

  test('my knight on g1: selected, with moves to f3 and h3', () {
    final result = touch('g1');
    expect(result, isA<ChessTouchSelect>());
    expect((result as ChessTouchSelect).square, sq('g1'));
    expect(targetsOf(result), {'f3', 'h3'});
    expect(result.moves.every((move) => move.from == sq('g1')), isTrue);
  });

  test('my rook on a1: selected, with nowhere to go', () {
    final result = touch('a1');
    expect(result, isA<ChessTouchSelect>());
    expect((result as ChessTouchSelect).square, sq('a1'));
    expect(result.moves, isEmpty);
  });

  test('the partner\'s pawn on e7 with nothing selected', () {
    expect(touch('e7'), isA<ChessTouchPartnersPiece>());
  });

  test('an empty square with nothing selected clears', () {
    expect(touch('e4'), isA<ChessTouchClear>());
  });

  test('the selected square again clears', () {
    expect(touch('g1', selected: 'g1'), isA<ChessTouchClear>());
  });

  test('another of my pieces selects it instead', () {
    final result = touch('b1', selected: 'g1');
    expect(result, isA<ChessTouchSelect>());
    expect((result as ChessTouchSelect).square, sq('b1'));
    expect(targetsOf(result), {'a3', 'c3'});
  });

  test('a square the selected piece can go to is a move', () {
    final result = touch('f3', selected: 'g1');
    expect(result, isA<ChessTouchMove>());
    result as ChessTouchMove;
    expect(result.from, sq('g1'));
    expect(result.to, sq('f3'));
    expect(result.needsPromotion, isFalse);
  });

  test('a pawn reaching the last row needs a promotion', () {
    final position = ChessPosition.fromFen('8/P7/8/8/8/8/8/k6K w - - 0 1');
    final result = touch('a8', position: position, selected: 'a7');
    expect(result, isA<ChessTouchMove>());
    result as ChessTouchMove;
    expect(result.from, sq('a7'));
    expect(result.to, sq('a8'));
    expect(result.needsPromotion, isTrue);
  });

  test('a square the piece cannot reach is refused, with why and which '
      'piece', () {
    final result = touch('g3', selected: 'g1');
    expect(result, isA<ChessTouchRefuse>());
    result as ChessTouchRefuse;
    expect(result.reason, ChessRefusal.shape);
    expect(result.piece, ChessKind.knight);
  });

  test('a partner\'s piece the selected piece cannot take is refused', () {
    final result = touch('e7', selected: 'g1');
    expect(result, isA<ChessTouchRefuse>());
    expect((result as ChessTouchRefuse).piece, ChessKind.knight);
  });

  test('Black, on Black\'s move, selects Black\'s pieces', () {
    final afterE4 = ChessPosition.fromFen(
      'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1',
    );
    final mine = touch('g8', position: afterE4, viewer: ChessSide.black);
    expect(mine, isA<ChessTouchSelect>());
    expect(targetsOf(mine), {'f6', 'h6'});
    expect(
      touch('e4', position: afterE4, viewer: ChessSide.black),
      isA<ChessTouchPartnersPiece>(),
    );
    final move = touch(
      'f6',
      position: afterE4,
      viewer: ChessSide.black,
      selected: 'g8',
    );
    expect(move, isA<ChessTouchMove>());
    expect((move as ChessTouchMove).to, sq('f6'));
  });
}
