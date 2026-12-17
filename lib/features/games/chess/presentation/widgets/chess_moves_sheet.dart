import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:flutter/material.dart';

/// The moves of [session] so far, one row per full move, in the game's dark
/// sheet (the shell's, as Past games and How the pieces move). [viewerId]
/// says who "You" is; [partnerName] null is "your partner".
///
/// Completes when the sheet has closed.
Future<void> showChessMoves(
  BuildContext context, {
  required ChessSession session,
  required String viewerId,
  String? partnerName,
}) => showGameInfoSheet(
  context,
  theme: chessTheme,
  child: ChessMovesSheet(
    session: session,
    viewerId: viewerId,
    partnerName: partnerName,
  ),
);

/// One full move: White's record and Black's (null until Black answers).
typedef _FullMove =
    ({int number, ChessMoveRecord white, ChessMoveRecord? black});

/// What [showChessMoves] shows: a heading, who plays White, then the rows,
/// scrolled to the newest.
///
/// Each row is one screen-reader node read in words (ChessStrings.moveRow(l)
/// of ChessStrings.moveWords(l)), never the SAN letters it shows. The newest
/// move's cell is filled and bold, a shape as well as a colour.
class ChessMovesSheet extends StatefulWidget {
  const ChessMovesSheet({
    super.key,
    required this.session,
    required this.viewerId,
    this.partnerName,
  });

  final ChessSession session;
  final String viewerId;
  final String? partnerName;

  /// The row of full move [number], for tests.
  static Key rowKey(int number) => ValueKey('chess-moves-row-$number');

  /// The newest move's cell, for tests.
  static const Key newestKey = ValueKey('chess-moves-newest');

  @override
  State<ChessMovesSheet> createState() => _ChessMovesSheetState();
}

class _ChessMovesSheetState extends State<ChessMovesSheet> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // The newest move in view as the sheet opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// [record] in words, from the position it was played on; its SAN if
  /// that cannot be read (a payload this app cannot replay).
  String _words(ChessMoveRecord record) {
    try {
      final before = chessPositionBefore(widget.session, record.ply);
      final move = chessMoveFromUci(before, record.uci);
      if (move == null) return record.san;
      return ChessStrings.moveWords(l, 
        before,
        move,
        givesCheck: chessInCheck(chessPlay(before, move)),
      );
    } on Object {
      return record.san;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final session = widget.session;
    final moves = session.moves;
    final rows = <_FullMove>[
      for (var i = 0; i < moves.length; i += 2)
        (
          number: i ~/ 2 + 1,
          white: moves[i],
          black: i + 1 < moves.length ? moves[i + 1] : null,
        ),
    ];
    final newestPly = moves.isEmpty ? null : moves.last.ply;

    final Widget body;
    if (rows.isEmpty) {
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          ChessStrings.noMovesYet(l),
          style: TextStyle(
            color: GameTheme.onGround,
            fontSize: 16,
            height: 1.35,
          ),
        ),
      );
    } else {
      body = Flexible(
        child: ListView(
          controller: _scroll,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          children: [
            for (final row in rows)
              _MoveRow(
                key: ChessMovesSheet.rowKey(row.number),
                number: row.number,
                white: row.white.san,
                black: row.black?.san,
                newestWhite: row.white.ply == newestPly,
                newestBlack: row.black != null && row.black!.ply == newestPly,
                label: ChessStrings.moveRow(l, 
                  row.number,
                  _words(row.white),
                  row.black == null ? null : _words(row.black!),
                  newest:
                      row.white.ply == newestPly ||
                      (row.black != null && row.black!.ply == newestPly),
                ),
              ),
          ],
        ),
      );
    }

    return DefaultTextStyle.merge(
      style: const TextStyle(color: GameTheme.onGround),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    ChessStrings.movesTitle(l),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  ChessStrings.whiteIs(l, 
                    mine: session.whiteId == widget.viewerId,
                    name: widget.partnerName,
                  ),
                  style: const TextStyle(
                    color: GameTheme.mutedOnGround,
                    fontSize: 15,
                    height: 1.3,
                  ),
                ),
                if (rows.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  // What the letters mean, for a beginner. A screen reader
                  // hears each row in words, so this is visual only.
                  ExcludeSemantics(
                    child: Text(
                      ChessStrings.movesKey(l),
                      style: TextStyle(
                        color: GameTheme.mutedOnGround,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                body,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One full move: its number, White's SAN, Black's SAN; one node for a
/// screen reader, [label].
class _MoveRow extends StatelessWidget {
  const _MoveRow({
    super.key,
    required this.number,
    required this.white,
    required this.black,
    required this.newestWhite,
    required this.newestBlack,
    required this.label,
  });

  final int number;
  final String white;
  final String? black;
  final bool newestWhite, newestBlack;
  final String label;

  static const TextStyle _number = TextStyle(
    color: GameTheme.mutedOnGround,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  Widget _cell(String san, {required bool newest}) {
    final text = Text(
      san,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: GameTheme.onGround,
        fontSize: 16,
        fontWeight: newest ? FontWeight.w900 : FontWeight.w600,
      ),
    );
    if (!newest) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: text,
      );
    }
    return Container(
      key: ChessMovesSheet.newestKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: chessTheme.primary.withValues(alpha: 0.35),
        border: Border.all(color: chessTheme.primary, width: 1.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final black = this.black;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                SizedBox(width: 44, child: Text('$number.', style: _number)),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _cell(white, newest: newestWhite),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child:
                        black == null
                            ? const SizedBox.shrink()
                            : _cell(black, newest: newestBlack),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: GameTheme.hairline),
        ],
      ),
    );
  }
}
