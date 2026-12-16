import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';

/// Why a move is not allowed: the one reason a partner who has never played
/// is told when they try it. The sentence for each lives in ChessStrings.

enum ChessRefusal {
  /// The piece does not move that way.
  shape,

  /// The right direction, but a piece is in the way.
  blocked,

  /// A pawn straight ahead onto a piece: a pawn takes diagonally.
  pawnStraightCapture,

  /// A pawn diagonally onto an empty square (and not en passant).
  pawnDiagonalNeedsCapture,

  /// A pawn two squares, not from its first row.
  pawnDoubleStep,

  /// The move would uncover its own king.
  leavesKingInCheck,

  /// The king onto an attacked square.
  kingIntoCheck,

  /// In check, and this move does not end it.
  mustAnswerCheck,
  castleNoRight,
  castleOutOfCheck,
  castleBlocked,
  castleThroughCheck,
}

/// Null when a legal move goes from [from] to [to]; otherwise why not. Asked
/// only for a piece of the side to move standing on [from], and a [to] that
/// does not hold one of that side's pieces.
///
/// The first that applies: a legal move; castling's reasons; a move the
/// piece's pattern allows that the king's safety forbids; a pawn's rules;
/// a line with a piece in it; the shape.
ChessRefusal? chessWhyNot(ChessPosition position, int from, int to) {
  final piece = position.at(from);
  assert(piece != null && piece.side == position.turn);
  if (piece == null) return ChessRefusal.shape;
  if (chessLegalMovesFrom(position, from).any((m) => m.to == to)) return null;

  final side = position.turn;
  final home = side == ChessSide.white ? chessSquare('e1') : chessSquare('e8');
  if (piece.kind == ChessKind.king && from == home && (to - from).abs() == 2) {
    final kingSide = to > from;
    final right = switch ((side, kingSide)) {
      (ChessSide.white, true) => position.whiteKingSide,
      (ChessSide.white, false) => position.whiteQueenSide,
      (ChessSide.black, true) => position.blackKingSide,
      (ChessSide.black, false) => position.blackQueenSide,
    };
    final corner = kingSide ? from + 3 : from - 4;
    if (!right || position.at(corner) != ChessPiece(side, ChessKind.rook)) {
      return ChessRefusal.castleNoRight;
    }
    if (chessInCheck(position)) return ChessRefusal.castleOutOfCheck;
    final between =
        kingSide ? [from + 1, from + 2] : [from - 1, from - 2, from - 3];
    if (between.any((square) => position.at(square) != null)) {
      return ChessRefusal.castleBlocked;
    }
    return ChessRefusal.castleThroughCheck;
  }

  if (chessPatternMovesFrom(position, from).any((m) => m.to == to)) {
    if (piece.kind == ChessKind.king) return ChessRefusal.kingIntoCheck;
    return chessInCheck(position)
        ? ChessRefusal.mustAnswerCheck
        : ChessRefusal.leavesKingInCheck;
  }

  final df = chessFile(to) - chessFile(from);
  final dr = chessRank(to) - chessRank(from);
  switch (piece.kind) {
    case ChessKind.pawn:
      final forward = side == ChessSide.white ? 1 : -1;
      final ahead = dr * forward;
      final firstRow = side == ChessSide.white ? 1 : 6;
      if (df == 0 && ahead == 1) return ChessRefusal.pawnStraightCapture;
      if (df == 0 && ahead == 2) {
        if (chessRank(from) != firstRow) return ChessRefusal.pawnDoubleStep;
        if (position.at(from + 8 * forward) != null) {
          return ChessRefusal.blocked;
        }
        return ChessRefusal.pawnStraightCapture;
      }
      if (df.abs() == 1 && ahead == 1 && position.at(to) == null) {
        return ChessRefusal.pawnDiagonalNeedsCapture;
      }
      return ChessRefusal.shape;
    case ChessKind.bishop:
    case ChessKind.rook:
    case ChessKind.queen:
      final straight = df == 0 || dr == 0;
      final diagonal = df.abs() == dr.abs();
      final onLine = switch (piece.kind) {
        ChessKind.bishop => diagonal,
        ChessKind.rook => straight,
        _ => straight || diagonal,
      };
      return onLine ? ChessRefusal.blocked : ChessRefusal.shape;
    case ChessKind.knight:
    case ChessKind.king:
      return ChessRefusal.shape;
  }
}
