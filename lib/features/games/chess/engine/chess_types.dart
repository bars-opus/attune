import 'package:flutter/foundation.dart' show immutable;

/// The pieces, the squares and a move: the words the rules are written in.
/// Pure Dart: no Flutter.
///
/// Squares are integers 0 to 63: a1 = 0, b1 = 1, h1 = 7, a2 = 8, h8 = 63.

enum ChessSide {
  white,
  black;

  ChessSide get other => this == white ? black : white;
}

enum ChessKind {
  pawn('p'),
  knight('n'),
  bishop('b'),
  rook('r'),
  queen('q'),
  king('k');

  const ChessKind(this.letter);

  /// The lower-case FEN letter.
  final String letter;

  static ChessKind? ofLetter(String letter) {
    for (final kind in values) {
      if (kind.letter == letter.toLowerCase()) return kind;
    }
    return null;
  }
}

@immutable
class ChessPiece {
  const ChessPiece(this.side, this.kind);

  final ChessSide side;
  final ChessKind kind;

  /// The FEN letter: upper case for White.
  String get letter =>
      side == ChessSide.white ? kind.letter.toUpperCase() : kind.letter;

  @override
  bool operator ==(Object other) =>
      other is ChessPiece && other.side == side && other.kind == kind;

  @override
  int get hashCode => Object.hash(side, kind);

  @override
  String toString() => 'ChessPiece($letter)';
}

/// The square named [name] ('e4'); throws a [FormatException] otherwise.
int chessSquare(String name) {
  if (name.length != 2) throw FormatException('Not a square', name);
  final file = name.codeUnitAt(0) - 0x61;
  final rank = name.codeUnitAt(1) - 0x31;
  if (file < 0 || file > 7 || rank < 0 || rank > 7) {
    throw FormatException('Not a square', name);
  }
  return rank * 8 + file;
}

/// The name of [square] ('e4').
String chessSquareName(int square) =>
    String.fromCharCode(0x61 + chessFile(square)) +
    String.fromCharCode(0x31 + chessRank(square));

/// The file of [square], 0 to 7, a = 0.
int chessFile(int square) => square & 7;

/// The rank of [square], 0 to 7, rank 1 = 0.
int chessRank(int square) => square >> 3;

/// One move, as the rules made it: never built from outside the rules but
/// to compare.
@immutable
class ChessMove {
  const ChessMove({
    required this.from,
    required this.to,
    required this.piece,
    this.captured,
    this.promotion,
    this.isEnPassant = false,
    this.isCastleKingSide = false,
    this.isCastleQueenSide = false,
  });

  final int from;
  final int to;

  /// The kind that moves (a promoting pawn is a pawn).
  final ChessKind piece;
  final ChessKind? captured;
  final ChessKind? promotion;
  final bool isEnPassant;
  final bool isCastleKingSide;
  final bool isCastleQueenSide;

  bool get isCapture => captured != null;
  bool get isCastle => isCastleKingSide || isCastleQueenSide;

  /// As the wire carries it: 'e2e4', 'e7e8q'; castling is the king's move.
  String get uci =>
      chessSquareName(from) + chessSquareName(to) + (promotion?.letter ?? '');

  @override
  bool operator ==(Object other) =>
      other is ChessMove &&
      other.from == from &&
      other.to == to &&
      other.piece == piece &&
      other.captured == captured &&
      other.promotion == promotion &&
      other.isEnPassant == isEnPassant &&
      other.isCastleKingSide == isCastleKingSide &&
      other.isCastleQueenSide == isCastleQueenSide;

  @override
  int get hashCode => Object.hash(
    from,
    to,
    piece,
    captured,
    promotion,
    isEnPassant,
    isCastleKingSide,
    isCastleQueenSide,
  );

  @override
  String toString() => 'ChessMove($uci)';
}
