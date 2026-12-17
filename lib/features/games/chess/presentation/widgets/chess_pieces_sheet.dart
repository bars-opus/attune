import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/platform/feel/game_board_frame.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:flutter/material.dart';

/// "How the pieces move": each piece with its sentence and a small board
/// showing where it goes, then check, checkmate, castling, taking in
/// passing, promotion and draws. On the shell's info sheet, as How to play.
Future<void> showChessPieces(BuildContext context) => showGameInfoSheet(
  context,
  theme: chessTheme,
  child: const ChessPiecesSheet(),
);

/// The sheet [showChessPieces] opens.
class ChessPiecesSheet extends StatelessWidget {
  const ChessPiecesSheet({super.key});

  /// The pieces in the order the sheet teaches them.
  static const List<ChessKind> order = [
    ChessKind.pawn,
    ChessKind.knight,
    ChessKind.bishop,
    ChessKind.rook,
    ChessKind.queen,
    ChessKind.king,
  ];

  static const TextStyle _heading = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
  );
  static const TextStyle _body = TextStyle(fontSize: 16, height: 1.35);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return GameInfoSheet(
      title: ChessStrings.piecesTitle(l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final kind in order)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _PieceRow(kind: kind),
            ),
          for (final entry in ChessStrings.piecesEntries(l))
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: _heading),
                    const SizedBox(height: 4),
                    Text(entry.body, style: _body),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PieceRow extends StatelessWidget {
  const _PieceRow({required this.kind});

  final ChessKind kind;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ChessPieceMark(
                      piece: ChessPiece(ChessSide.white, kind),
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        ChessStrings.pieceTitle(l, kind),
                        style: ChessPiecesSheet._heading,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(ChessStrings.shape(l, kind), style: ChessPiecesSheet._body),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        ChessPieceDiagram(kind: kind),
      ],
    );
  }
}

/// Five squares by five of a board, [kind] (White's) on the middle one and
/// a dot on every square it can reach; for a pawn, two Black pawns it can
/// take, ringed. A picture only: no taps, no coordinates, nothing for a
/// screen reader (the sentence beside it says it).
///
/// The middle of the full board's view, cut out of a [ChessBoard]: the
/// board is drawn 8/5 as large and moved so that c2–g6 fill the box.
class ChessPieceDiagram extends StatelessWidget {
  const ChessPieceDiagram({super.key, required this.kind, this.side = 100});

  final ChessKind kind;

  /// The box's width and height: five squares.
  final double side;

  /// Where the piece stands.
  static final int middle = chessSquare('e4');

  static ChessPosition positionFor(ChessKind kind) {
    final squares = List<ChessPiece?>.filled(64, null);
    squares[middle] = ChessPiece(ChessSide.white, kind);
    if (kind == ChessKind.pawn) {
      final pawn = ChessPiece(ChessSide.black, ChessKind.pawn);
      squares[chessSquare('d5')] = pawn;
      squares[chessSquare('f5')] = pawn;
    }
    return ChessPosition(
      squares: squares,
      turn: ChessSide.white,
      whiteKingSide: false,
      whiteQueenSide: false,
      blackKingSide: false,
      blackQueenSide: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final position = positionFor(kind);
    final moves = chessPatternMovesFrom(position, middle);
    final unit = side / 5;
    // The frame's band on a board this small: its least (GameBoardFrame).
    final inner = unit * 8;
    final band = GameBoardFrame.thickness(inner + 8);
    final board = inner + band * 2;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(
            dimension: side,
            child: ColoredBox(
              color: GameTheme.tileInk,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: board,
                maxWidth: board,
                minHeight: board,
                maxHeight: board,
                child: Transform.translate(
                  // Files c–g and ranks 6–2 from White's side: two squares
                  // in from the top and left.
                  offset: Offset(-(band + unit * 2), -(band + unit * 2)),
                  child: ChessBoard(
                    position: position,
                    viewer: ChessSide.white,
                    selected: middle,
                    targets: {for (final move in moves) move.to},
                    captures: {
                      for (final move in moves)
                        if (move.isCapture) move.to,
                    },
                    coordinates: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
