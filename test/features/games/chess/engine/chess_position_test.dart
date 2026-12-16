import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter_test/flutter_test.dart';

/// The board's squares, the position, and FEN in and out.
void main() {
  test('squares are named from a1', () {
    expect(chessSquare('a1'), 0);
    expect(chessSquare('h1'), 7);
    expect(chessSquare('a8'), 56);
    expect(chessSquare('h8'), 63);
    expect(chessSquare('e4'), 28);
    expect(chessSquareName(28), 'e4');
    expect(chessFile(chessSquare('e4')), 4);
    expect(chessRank(chessSquare('e4')), 3);
    expect(() => chessSquare('i1'), throwsFormatException);
    expect(() => chessSquare('a9'), throwsFormatException);
    expect(() => chessSquare('e'), throwsFormatException);
  });

  test('the start position writes the start FEN', () {
    final start = ChessPosition.start;
    expect(start.toFen(), chessStartFen);
    expect(
      start.at(chessSquare('e1')),
      const ChessPiece(ChessSide.white, ChessKind.king),
    );
    expect(
      start.at(chessSquare('d8')),
      const ChessPiece(ChessSide.black, ChessKind.queen),
    );
    expect(start.at(chessSquare('e4')), isNull);
    expect(start.kingOf(ChessSide.black), chessSquare('e8'));
    expect(start.kingOf(ChessSide.white), chessSquare('e1'));
    expect(start.turn, ChessSide.white);
    expect(ChessSide.white.other, ChessSide.black);
  });

  test('a FEN read and written is the same FEN', () {
    for (final fen in [
      chessStartFen,
      'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2',
      'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1',
      '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1',
      'r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1',
      'rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8',
      'r4rk1/1pp1qppp/p1np1n2/2b1p1B1/2B1P1b1/P1NP1N2/1PP1QPPP/R4RK1 w - - 0 10',
    ]) {
      expect(ChessPosition.fromFen(fen).toFen(), fen, reason: fen);
    }
  });

  test('what is not a position is refused', () {
    for (final fen in [
      'not a fen',
      'rnbqkbnr/pppppppp/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      'rnbqkbnr/pppppppp/9/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQ1BNR w kq - 0 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBKKBNR w kq - 0 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR x KQkq - 0 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - -1 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkqX - 0 1',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq e4 0 1',
    ]) {
      expect(
        () => ChessPosition.fromFen(fen),
        throwsFormatException,
        reason: fen,
      );
    }
  });

  test('a position\'s squares cannot be changed from outside', () {
    final squares = List<ChessPiece?>.of(ChessPosition.start.squares);
    final position = ChessPosition(
      squares: squares,
      turn: ChessSide.white,
      whiteKingSide: true,
      whiteQueenSide: true,
      blackKingSide: true,
      blackQueenSide: true,
    );
    squares[chessSquare('e1')] = null;
    expect(
      position.at(chessSquare('e1')),
      const ChessPiece(ChessSide.white, ChessKind.king),
    );
    expect(() => position.squares[0] = null, throwsUnsupportedError);
  });

  test('a move says what it is, and its UCI', () {
    const push = ChessMove(from: 12, to: 28, piece: ChessKind.pawn);
    expect(push.uci, 'e2e4');
    expect(push.isCapture, isFalse);
    const promote = ChessMove(
      from: 48,
      to: 56,
      piece: ChessKind.pawn,
      promotion: ChessKind.queen,
    );
    expect(promote.uci, 'a7a8q');
    const castle = ChessMove(
      from: 4,
      to: 6,
      piece: ChessKind.king,
      isCastleKingSide: true,
    );
    expect(castle.isCastle, isTrue);
    expect(castle.uci, 'e1g1');
    expect(
      const ChessMove(
        from: 1,
        to: 2,
        piece: ChessKind.knight,
        captured: ChessKind.pawn,
      ).isCapture,
      isTrue,
    );
    expect(push, const ChessMove(from: 12, to: 28, piece: ChessKind.pawn));
  });
}
