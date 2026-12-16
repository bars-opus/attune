import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter/foundation.dart' show immutable, listEquals;

/// What a tap on a square does. Pure: the play screen acts on it.
@immutable
sealed class ChessTouch {
  const ChessTouch();
}

/// One of the viewer's pieces picked up, and where it can go. [moves]
/// empty: nowhere to go.
final class ChessTouchSelect extends ChessTouch {
  const ChessTouchSelect({required this.square, required this.moves});

  final int square;
  final List<ChessMove> moves;

  @override
  bool operator ==(Object other) =>
      other is ChessTouchSelect &&
      other.square == square &&
      listEquals(other.moves, moves);

  @override
  int get hashCode => Object.hash(square, Object.hashAll(moves));
}

/// Nothing picked up.
final class ChessTouchClear extends ChessTouch {
  const ChessTouchClear();

  @override
  bool operator ==(Object other) => other is ChessTouchClear;

  @override
  int get hashCode => (ChessTouchClear).hashCode;
}

/// A legal move. [needsPromotion]: a pawn reaching the last row, whose new
/// piece is asked for first.
final class ChessTouchMove extends ChessTouch {
  const ChessTouchMove({
    required this.from,
    required this.to,
    required this.needsPromotion,
  });

  final int from, to;
  final bool needsPromotion;

  @override
  bool operator ==(Object other) =>
      other is ChessTouchMove &&
      other.from == from &&
      other.to == to &&
      other.needsPromotion == needsPromotion;

  @override
  int get hashCode => Object.hash(from, to, needsPromotion);
}

/// The picked-up [piece] cannot go there, for [reason].
final class ChessTouchRefuse extends ChessTouch {
  const ChessTouchRefuse({required this.reason, required this.piece});

  final ChessRefusal reason;
  final ChessKind piece;

  @override
  bool operator ==(Object other) =>
      other is ChessTouchRefuse &&
      other.reason == reason &&
      other.piece == piece;

  @override
  int get hashCode => Object.hash(reason, piece);
}

/// One of the partner's pieces, with nothing picked up.
final class ChessTouchPartnersPiece extends ChessTouch {
  const ChessTouchPartnersPiece();

  @override
  bool operator ==(Object other) => other is ChessTouchPartnersPiece;

  @override
  int get hashCode => (ChessTouchPartnersPiece).hashCode;
}

/// Any square while it is not the viewer's move.
final class ChessTouchPartnersMove extends ChessTouch {
  const ChessTouchPartnersMove();

  @override
  bool operator ==(Object other) => other is ChessTouchPartnersMove;

  @override
  int get hashCode => (ChessTouchPartnersMove).hashCode;
}

/// What a tap on [square] does, the first that matches:
///
/// - not [canMove]: the partner's move;
/// - nothing [selected]: the viewer's piece is picked up (with its legal
///   moves), the partner's piece is theirs, an empty square clears;
/// - something selected: the same square clears, another of the viewer's
///   pieces is picked up instead, a square a legal move goes to is that
///   move, anything else is refused with chessWhyNot's reason.
///
/// A [selected] square that no longer holds a piece of the side to move
/// counts as nothing selected.
ChessTouch chessTouch({
  required ChessPosition position,
  required ChessSide viewer,
  required bool canMove,
  required int? selected,
  required int square,
}) {
  if (!canMove) return const ChessTouchPartnersMove();
  final piece = position.at(square);
  final held = selected == null ? null : position.at(selected);
  final from =
      held != null && held.side == viewer && held.side == position.turn
          ? selected
          : null;

  if (from == null) {
    if (piece == null) return const ChessTouchClear();
    if (piece.side != viewer) return const ChessTouchPartnersPiece();
    return ChessTouchSelect(
      square: square,
      moves: chessLegalMovesFrom(position, square),
    );
  }

  if (square == from) return const ChessTouchClear();
  if (piece != null && piece.side == viewer) {
    return ChessTouchSelect(
      square: square,
      moves: chessLegalMovesFrom(position, square),
    );
  }
  final moves = [
    for (final move in chessLegalMovesFrom(position, from))
      if (move.to == square) move,
  ];
  if (moves.isNotEmpty) {
    return ChessTouchMove(
      from: from,
      to: square,
      needsPromotion: moves.any((move) => move.promotion != null),
    );
  }
  return ChessTouchRefuse(
    reason: chessWhyNot(position, from, square)!,
    piece: held!.kind,
  );
}
