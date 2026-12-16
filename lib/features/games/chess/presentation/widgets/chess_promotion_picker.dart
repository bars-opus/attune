import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The pieces a pawn can become, in the order they are offered.
const List<ChessKind> chessPromotionKinds = [
  ChessKind.queen,
  ChessKind.rook,
  ChessKind.bishop,
  ChessKind.knight,
];

/// Asks which piece a pawn of [side] becomes on the last row: the shell's
/// dialog in the game's dark theme (as askToLeaveGame builds one), four
/// real buttons, the first with focus (Review Focus 7). Null: dismissed,
/// and nothing is to be sent. A second tap answers nothing.
Future<ChessKind?> showChessPromotionPicker(
  BuildContext context, {
  required ChessSide side,
}) async {
  if (!context.mounted) return null;
  final l = AppLocalizations.of(context)!;
  var answered = false;
  void answer(BuildContext dialogContext, ChessKind kind) {
    if (answered) return;
    answered = true;
    Navigator.pop(dialogContext, kind);
  }

  return showDialog<ChessKind>(
    context: context,
    builder:
        (dialogContext) => gameDarkTheme(
          dialogContext,
          chessTheme,
          child: AlertDialog(
            scrollable: true,
            // Wider than a question's dialog: each choice keeps its words
            // on one line on a phone.
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            // The route's name for a screen reader, which moves into the
            // picker as it opens (the board under it is out of reach).
            semanticLabel: ChessStrings.promotionTitle(l),
            title: Text(ChessStrings.promotionTitle(l)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, kind) in chessPromotionKinds.indexed) ...[
                  if (index > 0) const SizedBox(height: 10),
                  _Choice(
                    piece: ChessPiece(side, kind),
                    autofocus: index == 0,
                    onTap: () => answer(dialogContext, kind),
                  ),
                ],
              ],
            ),
          ),
        ),
  );
}

/// One piece to choose: a [GameSecondaryButton] holding the piece, that
/// takes focus (the first one at once) and answers Enter and Space.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.piece,
    required this.autofocus,
    required this.onTap,
  });

  final ChessPiece piece;
  final bool autofocus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // One node for a screen reader: the button, its focus with it (the
    // first one focused as the picker opens).
    return MergeSemantics(
      child: Focus(
        autofocus: autofocus,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GameSecondaryButton(
          label: ChessStrings.promoteTo(l, piece.kind),
          leading: ChessPieceMark(piece: piece, size: 32),
          onTap: onTap,
        ),
      ),
    );
  }
}
