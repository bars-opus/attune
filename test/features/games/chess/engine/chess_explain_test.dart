import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chess_perft_test.dart' show perftPositions;

/// Why a move is not allowed: the one reason a beginner is told.

ChessRefusal? _why(String fen, String from, String to) =>
    chessWhyNot(ChessPosition.fromFen(fen), chessSquare(from), chessSquare(to));

void main() {
  const start = chessStartFen;
  const e4e5 = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';
  const inCheck = '4k3/8/8/8/8/8/4r3/4K2R w K - 0 1';

  for (final (name, fen, from, to, expected)
      in <(String, String, String, String, ChessRefusal?)>[
        ('a legal move has no reason', start, 'e2', 'e4', null),
        ('a knight off its L', start, 'g1', 'g3', ChessRefusal.shape),
        ('a rook behind its pawn', start, 'a1', 'a3', ChessRefusal.blocked),
        ('a bishop behind its pawn', start, 'c1', 'e3', ChessRefusal.blocked),
        (
          'a pawn onto the piece ahead',
          e4e5,
          'e4',
          'e5',
          ChessRefusal.pawnStraightCapture,
        ),
        (
          'a pawn diagonally onto nothing',
          start,
          'e2',
          'd3',
          ChessRefusal.pawnDiagonalNeedsCapture,
        ),
        (
          'a pawn two squares late',
          'rnbqkbnr/ppp1pppp/8/3p4/8/4P3/PPPP1PPP/RNBQKBNR w KQkq - 0 2',
          'e3',
          'e5',
          ChessRefusal.pawnDoubleStep,
        ),
        (
          'a pawn two squares through a piece',
          'rnbqkbnr/pppppppp/8/8/8/4N3/PPPPPPPP/RNBQKB1R w KQkq - 0 1',
          'e2',
          'e4',
          ChessRefusal.blocked,
        ),
        ('a pawn backwards', e4e5, 'e4', 'e3', ChessRefusal.shape),
        (
          'a pinned bishop',
          '4k3/8/8/8/4r3/8/4B3/4K3 w - - 0 1',
          'e2',
          'd3',
          ChessRefusal.leavesKingInCheck,
        ),
        (
          'the king onto an attacked square',
          '4k3/8/8/8/8/8/3r4/4K3 w - - 0 1',
          'e1',
          'e2',
          ChessRefusal.kingIntoCheck,
        ),
        (
          'in check, a move that ignores it',
          inCheck,
          'h1',
          'h2',
          ChessRefusal.mustAnswerCheck,
        ),
        (
          'castling while in check',
          inCheck,
          'e1',
          'g1',
          ChessRefusal.castleOutOfCheck,
        ),
        (
          'castling across an attacked square',
          '4k3/8/8/8/8/8/5r2/4K2R w K - 0 1',
          'e1',
          'g1',
          ChessRefusal.castleThroughCheck,
        ),
        (
          'castling onto an attacked square',
          '4k3/8/8/8/8/8/6r1/4K2R w K - 0 1',
          'e1',
          'g1',
          ChessRefusal.castleThroughCheck,
        ),
        (
          'castling with pieces between',
          start,
          'e1',
          'g1',
          ChessRefusal.castleBlocked,
        ),
        (
          'castling after the right is gone',
          '4k3/8/8/8/8/8/8/4K2R w - - 0 1',
          'e1',
          'g1',
          ChessRefusal.castleNoRight,
        ),
        (
          'a king two squares that is not castling',
          '4k3/8/8/8/8/4K3/8/8 w - - 0 1',
          'e3',
          'g3',
          ChessRefusal.shape,
        ),
      ]) {
    test(name, () => expect(_why(fen, from, to), expected));
  }

  test('every refusal is honest', () {
    for (final fen in perftPositions.values) {
      final position = ChessPosition.fromFen(fen);
      for (var from = 0; from < 64; from++) {
        if (position.at(from)?.side != position.turn) continue;
        final legal = chessLegalMovesFrom(position, from);
        for (var to = 0; to < 64; to++) {
          if (position.at(to)?.side == position.turn) continue;
          final reason = chessWhyNot(position, from, to);
          expect(
            reason == null,
            legal.any((m) => m.to == to),
            reason: '$fen ${chessSquareName(from)}${chessSquareName(to)}',
          );
        }
      }
    }
  });
}
