import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';

/// The rules of chess: legal moves, playing a move, check, the verdicts
/// (checkmate, stalemate, not enough pieces) and the key a repetition is
/// counted by. Pure Dart. The app's engine never decides a game -- the
/// server's referee does -- it shows where a piece can go and explains
/// why not; perft proves it against the published counts.
///
/// Approach: pseudo-legal moves (each piece's own pattern), kept only when
/// the mover's king is not attacked after it (copy-make, no undo).

const _knightJumps = [
  (1, 2),
  (2, 1),
  (2, -1),
  (1, -2),
  (-1, -2),
  (-2, -1),
  (-2, 1),
  (-1, 2),
];
const _kingSteps = [
  (1, 0),
  (1, 1),
  (0, 1),
  (-1, 1),
  (-1, 0),
  (-1, -1),
  (0, -1),
  (1, -1),
];
const _straight = [(1, 0), (0, 1), (-1, 0), (0, -1)];
const _diagonal = [(1, 1), (-1, 1), (-1, -1), (1, -1)];
const _promotions = [
  ChessKind.queen,
  ChessKind.rook,
  ChessKind.bishop,
  ChessKind.knight,
];

/// The square [df] files and [dr] ranks from [square], or -1 off the board.
int _step(int square, int df, int dr) {
  final file = chessFile(square) + df;
  final rank = chessRank(square) + dr;
  if (file < 0 || file > 7 || rank < 0 || rank > 7) return -1;
  return rank * 8 + file;
}

/// Whether [square] is attacked by a piece of side [by] on [board].
bool _attacked(List<ChessPiece?> board, int square, ChessSide by) {
  // Pawns: a white pawn attacks up the board, so it stands below.
  final pawnRank = by == ChessSide.white ? -1 : 1;
  for (final df in const [-1, 1]) {
    final from = _step(square, df, pawnRank);
    if (from < 0) continue;
    final piece = board[from];
    if (piece != null && piece.side == by && piece.kind == ChessKind.pawn) {
      return true;
    }
  }
  for (final (df, dr) in _knightJumps) {
    final from = _step(square, df, dr);
    if (from < 0) continue;
    final piece = board[from];
    if (piece != null && piece.side == by && piece.kind == ChessKind.knight) {
      return true;
    }
  }
  for (final (df, dr) in _kingSteps) {
    final from = _step(square, df, dr);
    if (from < 0) continue;
    final piece = board[from];
    if (piece != null && piece.side == by && piece.kind == ChessKind.king) {
      return true;
    }
  }
  bool slides(List<(int, int)> lines, ChessKind kind) {
    for (final (df, dr) in lines) {
      var at = _step(square, df, dr);
      while (at >= 0) {
        final piece = board[at];
        if (piece != null) {
          if (piece.side == by &&
              (piece.kind == kind || piece.kind == ChessKind.queen)) {
            return true;
          }
          break;
        }
        at = _step(at, df, dr);
      }
    }
    return false;
  }

  return slides(_straight, ChessKind.rook) ||
      slides(_diagonal, ChessKind.bishop);
}

int _kingOn(List<ChessPiece?> board, ChessSide side) {
  for (var square = 0; square < 64; square++) {
    final piece = board[square];
    if (piece != null && piece.side == side && piece.kind == ChessKind.king) {
      return square;
    }
  }
  return -1;
}

/// The board after [move] (pieces only).
List<ChessPiece?> _boardAfter(List<ChessPiece?> board, ChessMove move) {
  final next = List<ChessPiece?>.of(board);
  final piece = next[move.from]!;
  next[move.from] = null;
  next[move.to] =
      move.promotion == null ? piece : ChessPiece(piece.side, move.promotion!);
  if (move.isEnPassant) {
    // The pawn taken stands beside the mover, on the mover's rank.
    next[chessRank(move.from) * 8 + chessFile(move.to)] = null;
  }
  if (move.isCastleKingSide) {
    next[move.from + 1] = next[move.from + 3];
    next[move.from + 3] = null;
  } else if (move.isCastleQueenSide) {
    next[move.from - 1] = next[move.from - 4];
    next[move.from - 4] = null;
  }
  return next;
}

/// Every move each piece's pattern allows, before asking about the king.
List<ChessMove> _pseudoLegal(ChessPosition position, {int? only}) {
  final board = position.squares;
  final side = position.turn;
  final moves = <ChessMove>[];

  void add(int from, int to, ChessKind kind, {bool enPassant = false}) {
    final captured = enPassant ? ChessKind.pawn : board[to]?.kind;
    moves.add(
      ChessMove(
        from: from,
        to: to,
        piece: kind,
        captured: captured,
        isEnPassant: enPassant,
      ),
    );
  }

  void addPawn(int from, int to, {bool enPassant = false}) {
    final lastRank = side == ChessSide.white ? 7 : 0;
    if (chessRank(to) != lastRank) {
      add(from, to, ChessKind.pawn, enPassant: enPassant);
      return;
    }
    for (final promotion in _promotions) {
      moves.add(
        ChessMove(
          from: from,
          to: to,
          piece: ChessKind.pawn,
          captured: board[to]?.kind,
          promotion: promotion,
        ),
      );
    }
  }

  for (var from = 0; from < 64; from++) {
    if (only != null && from != only) continue;
    final piece = board[from];
    if (piece == null || piece.side != side) continue;
    switch (piece.kind) {
      case ChessKind.pawn:
        final forward = side == ChessSide.white ? 1 : -1;
        final startRank = side == ChessSide.white ? 1 : 6;
        final one = _step(from, 0, forward);
        if (one >= 0 && board[one] == null) {
          addPawn(from, one);
          final two = _step(from, 0, 2 * forward);
          if (chessRank(from) == startRank && board[two] == null) {
            add(from, two, ChessKind.pawn);
          }
        }
        for (final df in const [-1, 1]) {
          final to = _step(from, df, forward);
          if (to < 0) continue;
          final target = board[to];
          if (target != null && target.side != side) {
            addPawn(from, to);
          } else if (target == null && to == position.enPassant) {
            addPawn(from, to, enPassant: true);
          }
        }
      case ChessKind.knight:
        for (final (df, dr) in _knightJumps) {
          final to = _step(from, df, dr);
          if (to < 0 || board[to]?.side == side) continue;
          add(from, to, ChessKind.knight);
        }
      case ChessKind.bishop:
      case ChessKind.rook:
      case ChessKind.queen:
        final lines = switch (piece.kind) {
          ChessKind.bishop => _diagonal,
          ChessKind.rook => _straight,
          _ => [..._straight, ..._diagonal],
        };
        for (final (df, dr) in lines) {
          var to = _step(from, df, dr);
          while (to >= 0) {
            final target = board[to];
            if (target?.side == side) break;
            add(from, to, piece.kind);
            if (target != null) break;
            to = _step(to, df, dr);
          }
        }
      case ChessKind.king:
        for (final (df, dr) in _kingSteps) {
          final to = _step(from, df, dr);
          if (to < 0 || board[to]?.side == side) continue;
          add(from, to, ChessKind.king);
        }
        _castles(position, from, moves);
    }
  }
  return moves;
}

/// Castling from [king], when the right is held, the squares between are
/// empty, and the king is not in check, crosses no attacked square and does
/// not land on one. (b1 / b8 may be attacked: the king never crosses it.)
void _castles(ChessPosition position, int king, List<ChessMove> moves) {
  final side = position.turn;
  final home = side == ChessSide.white ? chessSquare('e1') : chessSquare('e8');
  if (king != home) return;
  final board = position.squares;
  final enemy = side.other;
  final rook = ChessPiece(side, ChessKind.rook);
  final kingSide =
      side == ChessSide.white ? position.whiteKingSide : position.blackKingSide;
  final queenSide =
      side == ChessSide.white
          ? position.whiteQueenSide
          : position.blackQueenSide;
  if (!kingSide && !queenSide) return;
  if (_attacked(board, king, enemy)) return;
  if (kingSide &&
      board[king + 3] == rook &&
      board[king + 1] == null &&
      board[king + 2] == null &&
      !_attacked(board, king + 1, enemy) &&
      !_attacked(board, king + 2, enemy)) {
    moves.add(
      ChessMove(
        from: king,
        to: king + 2,
        piece: ChessKind.king,
        isCastleKingSide: true,
      ),
    );
  }
  if (queenSide &&
      board[king - 4] == rook &&
      board[king - 1] == null &&
      board[king - 2] == null &&
      board[king - 3] == null &&
      !_attacked(board, king - 1, enemy) &&
      !_attacked(board, king - 2, enemy)) {
    moves.add(
      ChessMove(
        from: king,
        to: king - 2,
        piece: ChessKind.king,
        isCastleQueenSide: true,
      ),
    );
  }
}

bool _leavesKingSafe(ChessPosition position, ChessMove move) {
  final after = _boardAfter(position.squares, move);
  final king = _kingOn(after, position.turn);
  return king >= 0 && !_attacked(after, king, position.turn.other);
}

/// The moves the piece on [from] makes by its own pattern, before asking
/// whether its king is safe after them (castling is held to its own rules
/// here as in [chessLegalMoves]). For explaining a refusal; never for play.
List<ChessMove> chessPatternMovesFrom(ChessPosition position, int from) =>
    _pseudoLegal(position, only: from);

/// Every legal move of the side to move.
List<ChessMove> chessLegalMoves(ChessPosition position) => [
  for (final move in _pseudoLegal(position))
    if (_leavesKingSafe(position, move)) move,
];

/// The legal moves of the piece on [from] (none if it is not the mover's).
List<ChessMove> chessLegalMovesFrom(ChessPosition position, int from) => [
  for (final move in _pseudoLegal(position, only: from))
    if (_leavesKingSafe(position, move)) move,
];

/// The legal move written [uci] ('e2e4', 'e7e8q'), or null. A pawn reaching
/// the last rank needs its piece.
ChessMove? chessMoveFromUci(ChessPosition position, String uci) {
  if (uci.length != 4 && uci.length != 5) return null;
  final int from;
  final int to;
  try {
    from = chessSquare(uci.substring(0, 2));
    to = chessSquare(uci.substring(2, 4));
  } on FormatException {
    return null;
  }
  for (final move in chessLegalMovesFrom(position, from)) {
    if (move.uci == uci && move.to == to) return move;
  }
  return null;
}

/// Whether [square] is attacked by a piece of side [by].
bool chessAttacked(
  ChessPosition position,
  int square, {
  required ChessSide by,
}) => _attacked(position.squares, square, by);

/// Whether [side]'s king (the side to move's, by default) is in check.
bool chessInCheck(ChessPosition position, {ChessSide? side}) {
  final who = side ?? position.turn;
  return _attacked(position.squares, position.kingOf(who), who.other);
}

/// The position after [move], which is one of [chessLegalMoves] of it.
ChessPosition chessPlay(ChessPosition position, ChessMove move) {
  final side = position.turn;
  final board = _boardAfter(position.squares, move);
  var whiteKingSide = position.whiteKingSide;
  var whiteQueenSide = position.whiteQueenSide;
  var blackKingSide = position.blackKingSide;
  var blackQueenSide = position.blackQueenSide;

  // A king that moves gives up both; a rook that leaves, or is taken on,
  // its home square gives up its own.
  void touched(int square) {
    switch (square) {
      case 4:
        whiteKingSide = false;
        whiteQueenSide = false;
      case 60:
        blackKingSide = false;
        blackQueenSide = false;
      case 0:
        whiteQueenSide = false;
      case 7:
        whiteKingSide = false;
      case 56:
        blackQueenSide = false;
      case 63:
        blackKingSide = false;
    }
  }

  touched(move.from);
  touched(move.to);

  final doubleStep =
      move.piece == ChessKind.pawn && (move.to - move.from).abs() == 16;
  return ChessPosition(
    squares: board,
    turn: side.other,
    whiteKingSide: whiteKingSide,
    whiteQueenSide: whiteQueenSide,
    blackKingSide: blackKingSide,
    blackQueenSide: blackQueenSide,
    enPassant: doubleStep ? (move.from + move.to) ~/ 2 : null,
    halfmoveClock:
        move.piece == ChessKind.pawn || move.isCapture
            ? 0
            : position.halfmoveClock + 1,
    fullmove:
        side == ChessSide.black ? position.fullmove + 1 : position.fullmove,
  );
}

enum ChessVerdict { playing, checkmate, stalemate, insufficientMaterial }

/// How the position stands: checkmate and stalemate are asked before
/// material.
ChessVerdict chessVerdict(ChessPosition position) {
  if (chessLegalMoves(position).isEmpty) {
    return chessInCheck(position)
        ? ChessVerdict.checkmate
        : ChessVerdict.stalemate;
  }
  return chessInsufficientMaterial(position)
      ? ChessVerdict.insufficientMaterial
      : ChessVerdict.playing;
}

/// Neither side can ever mate, by chess.js's rule: only the two kings; or
/// one knight or one bishop in all besides them; or nothing but kings and
/// bishops, every bishop on squares of one colour.
bool chessInsufficientMaterial(ChessPosition position) {
  var others = 0;
  var knights = 0;
  final bishopColours = <int>{};
  var bishops = 0;
  for (var square = 0; square < 64; square++) {
    final piece = position.squares[square];
    if (piece == null || piece.kind == ChessKind.king) continue;
    switch (piece.kind) {
      case ChessKind.knight:
        knights++;
      case ChessKind.bishop:
        bishops++;
        bishopColours.add((chessFile(square) + chessRank(square)) % 2);
      default:
        others++;
    }
  }
  if (others > 0) return false;
  if (knights + bishops <= 1) return true;
  return knights == 0 && bishopColours.length == 1;
}

/// The key a repetition is counted by: FEN's placement, side and castling,
/// and the en passant square only when an en passant capture is legal.
String chessPositionKey(ChessPosition position) {
  var enPassant = '-';
  final square = position.enPassant;
  if (square != null) {
    final open = chessLegalMoves(
      position,
    ).any((move) => move.isEnPassant && move.to == square);
    if (open) enPassant = chessSquareName(square);
  }
  return '${position.placementFen} '
      '${position.turn == ChessSide.white ? 'w' : 'b'} '
      '${position.castlingFen} $enPassant';
}

/// The number of move sequences [depth] long from [position].
int chessPerft(ChessPosition position, int depth) {
  if (depth <= 0) return 1;
  final moves = chessLegalMoves(position);
  if (depth == 1) return moves.length;
  var nodes = 0;
  for (final move in moves) {
    nodes += chessPerft(chessPlay(position, move), depth - 1);
  }
  return nodes;
}
