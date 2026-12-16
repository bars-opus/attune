import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter/foundation.dart' show immutable;

/// A position: where every piece is, whose move it is, the castling rights,
/// the en passant square and the two clocks. FEN in and out. Pure Dart.

const String chessStartFen =
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';

@immutable
class ChessPosition {
  ChessPosition({
    required List<ChessPiece?> squares,
    required this.turn,
    required this.whiteKingSide,
    required this.whiteQueenSide,
    required this.blackKingSide,
    required this.blackQueenSide,
    this.enPassant,
    this.halfmoveClock = 0,
    this.fullmove = 1,
  }) : assert(squares.length == 64),
       squares = List.unmodifiable(squares);

  static final ChessPosition start = ChessPosition.fromFen(chessStartFen);

  /// Reads [fen]; throws a [FormatException] for what is not a position:
  /// not six fields, not eight ranks of eight, not exactly one king a side,
  /// an unknown side, castling letter, en passant square or clock.
  factory ChessPosition.fromFen(String fen) {
    final fields = fen.trim().split(RegExp(r'\s+'));
    if (fields.length != 6) throw FormatException('Not a FEN', fen);
    final ranks = fields[0].split('/');
    if (ranks.length != 8) throw FormatException('Not eight ranks', fen);
    final squares = List<ChessPiece?>.filled(64, null);
    final kings = {ChessSide.white: 0, ChessSide.black: 0};
    for (var r = 0; r < 8; r++) {
      final rank = 7 - r;
      var file = 0;
      for (final char in ranks[r].split('')) {
        final empty = int.tryParse(char);
        if (empty != null) {
          if (empty < 1 || empty > 8) throw FormatException('Bad rank', fen);
          file += empty;
          continue;
        }
        final kind = ChessKind.ofLetter(char);
        if (kind == null) throw FormatException('Bad piece', fen);
        if (file > 7) throw FormatException('Rank too long', fen);
        final side =
            char == char.toUpperCase() ? ChessSide.white : ChessSide.black;
        if (kind == ChessKind.king) kings[side] = kings[side]! + 1;
        squares[rank * 8 + file] = ChessPiece(side, kind);
        file++;
      }
      if (file != 8) throw FormatException('Rank not eight squares', fen);
    }
    if (kings[ChessSide.white] != 1 || kings[ChessSide.black] != 1) {
      throw FormatException('Not one king a side', fen);
    }
    final ChessSide turn = switch (fields[1]) {
      'w' => ChessSide.white,
      'b' => ChessSide.black,
      _ => throw FormatException('Bad side to move', fen),
    };
    final castling = fields[2];
    if (castling != '-' &&
        (!RegExp(r'^K?Q?k?q?$').hasMatch(castling) || castling.isEmpty)) {
      throw FormatException('Bad castling', fen);
    }
    int? enPassant;
    if (fields[3] != '-') {
      try {
        enPassant = chessSquare(fields[3]);
      } on FormatException {
        throw FormatException('Bad en passant square', fen);
      }
      final rank = chessRank(enPassant);
      if (rank != 2 && rank != 5) {
        throw FormatException('Bad en passant square', fen);
      }
    }
    final halfmove = int.tryParse(fields[4]);
    final fullmove = int.tryParse(fields[5]);
    if (halfmove == null || halfmove < 0 || fullmove == null || fullmove < 1) {
      throw FormatException('Bad clock', fen);
    }
    return ChessPosition(
      squares: squares,
      turn: turn,
      whiteKingSide: castling.contains('K'),
      whiteQueenSide: castling.contains('Q'),
      blackKingSide: castling.contains('k'),
      blackQueenSide: castling.contains('q'),
      enPassant: enPassant,
      halfmoveClock: halfmove,
      fullmove: fullmove,
    );
  }

  /// Unmodifiable, 64 long, a1 first.
  final List<ChessPiece?> squares;
  final ChessSide turn;
  final bool whiteKingSide;
  final bool whiteQueenSide;
  final bool blackKingSide;
  final bool blackQueenSide;

  /// The square a pawn that has just moved two passed over; null otherwise.
  final int? enPassant;

  /// Half-moves since the last capture or pawn move.
  final int halfmoveClock;

  /// Starts at 1, and goes up after Black's move.
  final int fullmove;

  ChessPiece? at(int square) => squares[square];

  /// Where [side]'s king stands.
  int kingOf(ChessSide side) {
    for (var square = 0; square < 64; square++) {
      final piece = squares[square];
      if (piece != null && piece.kind == ChessKind.king && piece.side == side) {
        return square;
      }
    }
    throw StateError('No $side king');
  }

  /// FEN's first field: the placement.
  String get placementFen {
    final out = StringBuffer();
    for (var rank = 7; rank >= 0; rank--) {
      var empty = 0;
      for (var file = 0; file < 8; file++) {
        final piece = squares[rank * 8 + file];
        if (piece == null) {
          empty++;
          continue;
        }
        if (empty > 0) out.write(empty);
        empty = 0;
        out.write(piece.letter);
      }
      if (empty > 0) out.write(empty);
      if (rank > 0) out.write('/');
    }
    return out.toString();
  }

  /// FEN's third field.
  String get castlingFen {
    final out =
        '${whiteKingSide ? 'K' : ''}${whiteQueenSide ? 'Q' : ''}'
        '${blackKingSide ? 'k' : ''}${blackQueenSide ? 'q' : ''}';
    return out.isEmpty ? '-' : out;
  }

  String toFen() =>
      '$placementFen ${turn == ChessSide.white ? 'w' : 'b'} $castlingFen '
      '${enPassant == null ? '-' : chessSquareName(enPassant!)} '
      '$halfmoveClock $fullmove';

  @override
  String toString() => 'ChessPosition(${toFen()})';
}
