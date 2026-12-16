import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_moves_sheet.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The result of a finished game of chess. The same screen for both
/// partners, but for the name and the side the board is drawn from.
///
/// On the shell's completion screen: how the game ended (the brief's own
/// sentences), one word in tiles, no names line, and under them how many
/// moves it took and the final position from the viewer's side, the last
/// move marked, taking no touch.
///
/// The headline is announced once, once the partner's name read is over.
/// The completion sound is the shell's, through [witness]: a game opened
/// later is silent.
///
/// Play again creates a game (or is handed the one already open: the
/// partner's new invitation) and opens it in this screen's place. Who is
/// White in it is the server's choice (Decision 6). As SnakesResultScreen.
class ChessResultScreen extends ConsumerStatefulWidget {
  const ChessResultScreen({
    super.key,
    required this.reading,
    this.partnerName,
    this.partnerNameSettled = true,
    this.witness,
  });

  /// The game as last read, for the account that asked: its session is not
  /// null, and it is completed.
  final ChessReading reading;

  /// Null: "your partner". Read on every build.
  final String? partnerName;

  /// Whether the partner's name read is over. The headline is announced
  /// once, on the first build where this is true.
  final bool partnerNameSettled;

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  @override
  ConsumerState<ChessResultScreen> createState() => _ChessResultScreenState();
}

/// The headline of [reading], for its viewer.
String chessResultHeadline(
  AppLocalizations l,
  ChessReading reading, {
  String? partnerName,
}) {
  final session = reading.session!;
  final reason = session.reason;
  if (reason == null) return ChessStrings.resultOver(l);
  final viewer = reading.viewerId;
  final winner = session.winnerId;
  final bool? viewerWon;
  if (winner == null || session.isDraw) {
    viewerWon = null;
  } else if (winner == viewer) {
    viewerWon = true;
  } else if (chessIsMember(session, viewer) &&
      winner == chessPartnerId(session, viewer)) {
    viewerWon = false;
  } else {
    viewerWon = null;
  }
  final ChessSide turn;
  try {
    turn = chessPositionOf(session).turn;
  } on Object {
    return ChessStrings.resultOver(l);
  }
  return ChessStrings.resultHeadline(l, 
    reason: reason,
    viewerWon: viewerWon,
    viewerToMove: turn == chessSideOf(session, viewer),
    name: partnerName,
  );
}

class _ChessResultScreenState extends ConsumerState<ChessResultScreen>
    with GameWriteGates<ChessResultScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Play again. The screen leaves once it worked: it never opens again.
  late final GameWriteGate _again = writeGate(rereading: () => true);

  /// The failure line, first in the summary.
  final GlobalKey _failureLine = GlobalKey();

  bool _announced = false;

  void _announceOnce() {
    if (_announced || !widget.partnerNameSettled) return;
    _announced = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        SemanticsService.announce(
          chessResultHeadline(
            l,
            widget.reading,
            partnerName: widget.partnerName,
          ),
          Directionality.of(context),
        ),
      );
    });
  }

  Future<void> _playAgain() async {
    // Read before the first await.
    final container = ProviderScope.containerOf(context, listen: false);
    ({String relationshipId, String sessionId})? made;
    final worked = await _again.run(() async {
      made = await createChessGame(container);
    });
    if (!worked) {
      if (mounted && _again.failed) _bringFailureIntoView();
      return;
    }
    if (!mounted) return;
    final game = made!;
    context.pushReplacementNamed(
      'chessGame',
      pathParameters: {'relationshipId': game.relationshipId},
      queryParameters: {'session': game.sessionId},
    );
  }

  void _bringFailureIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final line = _failureLine.currentContext;
      if (!mounted || line == null) return;
      unawaited(
        Scrollable.ensureVisible(
          line,
          alignment: 1,
          duration: GameMotion.of(context, GameMotion.settle),
          curve: GameMotion.enterCurve,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    _announceOnce();
    final reading = widget.reading;
    final session = reading.session!;
    final reason = session.reason;
    final failure = _again.failed ? chessStartFailureText(l, _again.error!) : null;
    return GameCompleteScreen(
      theme: chessTheme,
      // Drawn with its last two words together: never one word alone on
      // the headline's last line (Task 21).
      headline: ChessStrings.lastWordsTogether(
        chessResultHeadline(l, reading, partnerName: widget.partnerName),
      ),
      word:
          reason == null
              ? ChessStrings.resultOverWord(l)
              : ChessStrings.resultWord(l, reason),
      names: const [],
      onPlayAgain: _playAgain,
      onBackToGames: () => backToGames(context),
      busy: _again.quiet,
      witness: widget.witness,
      // The finished game's own id, and only once it is completed: never
      // Play again's new one.
      sessionId: session.isFinished ? session.sessionId : null,
      summary: _Summary(
        reading: reading,
        partnerName: widget.partnerName,
        failure: failure,
        failureKey: _failureLine,
      ),
    );
  }
}

/// A failed Play again, the moves (and See the moves), the final position.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.reading,
    required this.partnerName,
    required this.failure,
    required this.failureKey,
  });

  final ChessReading reading;
  final String? partnerName;
  final String? failure;
  final Key failureKey;

  /// The board is no wider than this.
  static const double _boardMax = 280;

  static ({int from, int to})? _squaresOf(String uci) {
    try {
      return (
        from: chessSquare(uci.substring(0, 2)),
        to: chessSquare(uci.substring(2, 4)),
      );
    } on Object {
      return null;
    }
  }

  static int? _checkedKing(ChessPosition position) {
    try {
      return chessInCheck(position) ? position.kingOf(position.turn) : null;
    } on StateError {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final session = reading.session!;
    final failure = this.failure;
    ChessPosition? position;
    try {
      position = chessPositionOf(session);
    } on Object {
      position = null;
    }
    final newest = session.moves.isEmpty ? null : session.moves.last;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          GameFailureLine(key: failureKey, text: failure),
          const SizedBox(height: 16),
        ],
        Text(
          ChessStrings.movesPlayed(l, (session.ply + 1) ~/ 2),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        GameSecondaryButton(
          label: ChessStrings.seeMoves(l),
          onTap:
              () => showChessMoves(
                context,
                session: session,
                viewerId: reading.viewerId,
                partnerName: partnerName,
              ),
        ),
        if (position != null) ...[
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, box) {
              final side = math.min(box.maxWidth, _boardMax);
              return Center(
                child: SizedBox.square(
                  dimension: side,
                  child: ChessBoard(
                    position: position!,
                    viewer: chessSideOf(session, reading.viewerId),
                    lastMove: newest == null ? null : _squaresOf(newest.uci),
                    checkSquare: _checkedKing(position),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
