import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter_test/flutter_test.dart';

/// The rules: legal moves, playing one, check, the verdicts and the key a
/// repetition is counted by.

ChessPosition _fen(String fen) => ChessPosition.fromFen(fen);

List<String> _ucis(String fen) =>
    chessLegalMoves(_fen(fen)).map((m) => m.uci).toList()..sort();

ChessPosition _played(ChessPosition from, List<String> moves) {
  var position = from;
  for (final uci in moves) {
    final move = chessMoveFromUci(position, uci);
    expect(move, isNotNull, reason: '$uci in ${position.toFen()}');
    position = chessPlay(position, move!);
  }
  return position;
}

void main() {
  const epFen = 'rnbqkbnr/1pp1pppp/p7/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3';
  const castles = 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1';
  const promotion = '8/P7/8/8/8/8/8/k6K w - - 0 1';

  test('en passant is offered on the very next move', () {
    final position = _fen(epFen);
    final move = chessMoveFromUci(position, 'e5d6');
    expect(move, isNotNull);
    expect(move!.isEnPassant, isTrue);
    expect(move.captured, ChessKind.pawn);
    final after = chessPlay(position, move);
    expect(after.at(chessSquare('d5')), isNull);
    expect(
      after.at(chessSquare('d6')),
      const ChessPiece(ChessSide.white, ChessKind.pawn),
    );
    expect(after.halfmoveClock, 0);
  });

  test('en passant is gone a move later', () {
    expect(_ucis(epFen.replaceFirst(' d6 ', ' - ')), isNot(contains('e5d6')));
  });

  test(
    'en passant that would uncover the king along the rank is not legal',
    () {
      expect(_ucis('7k/8/8/KPp4r/8/8/8/8 w - c6 0 2'), [
        'a5a4',
        'a5a6',
        'a5b6',
        'b5b6',
      ]);
    },
  );

  test('castling both ways', () {
    final moves = _ucis(castles);
    expect(moves, hasLength(26));
    expect(moves, containsAll(['e1g1', 'e1c1']));
    final position = _fen(castles);
    final short = chessMoveFromUci(position, 'e1g1')!;
    expect(short.isCastleKingSide, isTrue);
    final after = chessPlay(position, short);
    expect(
      after.at(chessSquare('g1')),
      const ChessPiece(ChessSide.white, ChessKind.king),
    );
    expect(
      after.at(chessSquare('f1')),
      const ChessPiece(ChessSide.white, ChessKind.rook),
    );
    expect(after.at(chessSquare('h1')), isNull);
    expect(after.castlingFen, 'kq');
    final long = chessPlay(position, chessMoveFromUci(position, 'e1c1')!);
    expect(
      long.at(chessSquare('d1')),
      const ChessPiece(ChessSide.white, ChessKind.rook),
    );
    expect(long.at(chessSquare('a1')), isNull);
  });

  test('a rook taken at home takes its side\'s right with it', () {
    final after = _played(_fen(castles), ['h1h8']);
    expect(after.castlingFen, 'Qq');
  });

  test('no castling out of check', () {
    expect(_ucis('4k3/8/8/8/8/8/4r3/4K2R w K - 0 1'), isNot(contains('e1g1')));
  });

  test('no castling through an attacked square', () {
    expect(_ucis('4k3/8/8/8/8/8/5r2/4K2R w K - 0 1'), isNot(contains('e1g1')));
  });

  test('no castling onto an attacked square', () {
    expect(_ucis('4k3/8/8/8/8/8/6r1/4K2R w K - 0 1'), isNot(contains('e1g1')));
  });

  test('the queen\'s knight square may be attacked', () {
    expect(_ucis('1r2k3/8/8/8/8/8/8/R3K3 w Q - 0 1'), contains('e1c1'));
  });

  test('a pawn reaching the last row has four moves', () {
    final moves =
        chessLegalMovesFrom(
            _fen(promotion),
            chessSquare('a7'),
          ).map((m) => m.uci).toList()
          ..sort();
    expect(moves, ['a7a8b', 'a7a8n', 'a7a8q', 'a7a8r']);
  });

  test('a pinned piece may not leave the line', () {
    expect(
      chessLegalMovesFrom(
        _fen('4k3/8/8/8/4r3/8/4B3/4K3 w - - 0 1'),
        chessSquare('e2'),
      ),
      isEmpty,
    );
  });

  test('checkmate', () {
    final position = _fen(
      'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3',
    );
    expect(chessVerdict(position), ChessVerdict.checkmate);
    expect(chessInCheck(position), isTrue);
    expect(chessLegalMoves(position), isEmpty);
  });

  test('stalemate', () {
    final position = _fen('7k/5Q2/6K1/8/8/8/8/8 b - - 0 1');
    expect(chessVerdict(position), ChessVerdict.stalemate);
    expect(chessInCheck(position), isFalse);
  });

  test('not enough pieces to mate', () {
    for (final fen in [
      '8/8/8/8/8/8/8/K6k w - - 0 1',
      '8/8/8/8/8/8/8/KB5k w - - 0 1',
      '8/8/8/8/8/8/8/KN5k w - - 0 1',
      '5b1k/8/8/8/8/8/8/K1B5 w - - 0 1',
    ]) {
      expect(
        chessVerdict(_fen(fen)),
        ChessVerdict.insufficientMaterial,
        reason: fen,
      );
      expect(chessInsufficientMaterial(_fen(fen)), isTrue, reason: fen);
    }
    for (final fen in [
      '6bk/8/8/8/8/8/8/K1B5 w - - 0 1',
      '8/8/8/8/8/8/8/KNN4k w - - 0 1',
      '8/8/8/8/8/8/P7/K6k w - - 0 1',
      '8/8/8/8/8/8/8/KR5k w - - 0 1',
    ]) {
      expect(chessVerdict(_fen(fen)), ChessVerdict.playing, reason: fen);
    }
  });

  test('the position key', () {
    expect(
      chessPositionKey(ChessPosition.start),
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
    );
    final afterE4 = _played(ChessPosition.start, ['e2e4']);
    expect(afterE4.enPassant, chessSquare('e3'), reason: 'plain FEN keeps it');
    expect(chessPositionKey(afterE4), endsWith(' b KQkq -'));
    expect(chessPositionKey(_fen(epFen)), endsWith(' w KQkq d6'));
    expect(
      chessPositionKey(_fen('7k/8/8/KPp4r/8/8/8/8 w - c6 0 2')),
      '7k/8/8/KPp4r/8/8/8/8 w - -',
    );
  });

  test('kings out and back is a different position', () {
    final once = _played(ChessPosition.start, ['e2e4', 'e7e5']);
    final back = _played(ChessPosition.start, [
      'e2e4',
      'e7e5',
      'e1e2',
      'e8e7',
      'e2e1',
      'e7e8',
    ]);
    expect(back.placementFen, once.placementFen);
    expect(chessPositionKey(back), isNot(chessPositionKey(once)));
    expect(back.castlingFen, '-');
  });

  test('the clocks', () {
    final knight = _played(ChessPosition.start, ['g1f3']);
    expect(knight.halfmoveClock, 1);
    expect(knight.fullmove, 1);
    final both = _played(ChessPosition.start, ['g1f3', 'g8f6']);
    expect(both.halfmoveClock, 2);
    expect(both.fullmove, 2);
    expect(both.turn, ChessSide.white);
    expect(_played(ChessPosition.start, ['e2e4']).halfmoveClock, 0);
  });

  test('chessMoveFromUci', () {
    final push = chessMoveFromUci(ChessPosition.start, 'e2e4');
    expect(push, const ChessMove(from: 12, to: 28, piece: ChessKind.pawn));
    expect(chessMoveFromUci(ChessPosition.start, 'e2e5'), isNull);
    expect(chessMoveFromUci(ChessPosition.start, 'zz'), isNull);
    expect(chessMoveFromUci(_fen(promotion), 'a7a8'), isNull);
    expect(
      chessMoveFromUci(_fen(promotion), 'a7a8n')?.promotion,
      ChessKind.knight,
    );
    final promoted = chessPlay(
      _fen(promotion),
      chessMoveFromUci(_fen(promotion), 'a7a8n')!,
    );
    expect(
      promoted.at(chessSquare('a8')),
      const ChessPiece(ChessSide.white, ChessKind.knight),
    );
  });

  test('attacked squares', () {
    final start = ChessPosition.start;
    expect(
      chessAttacked(start, chessSquare('f3'), by: ChessSide.white),
      isTrue,
    );
    expect(
      chessAttacked(start, chessSquare('e4'), by: ChessSide.white),
      isFalse,
    );
    expect(
      chessAttacked(start, chessSquare('f6'), by: ChessSide.black),
      isTrue,
    );
  });
}
