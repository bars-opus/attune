import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The result: someone reached 100. The same screen for both partners, but
/// for the name.
///
/// On the shell's completion screen: who reached 100 (never won, lost or
/// beat), HOME in tiles, no names line (decision 34), and under them what
/// the last roll did, how many rolls the game took, and the final board,
/// which takes no touch and says where each token ended. On a small phone
/// the board is reached by scrolling; everything above it is in view.
///
/// The headline is announced once, once the partner's name read is over:
/// on arrival when it already is.
///
/// Drawn by the session router on the reading it stands on. Play again
/// creates a game (or is handed the one already open: the partner's new
/// invitation) and opens it in this screen's place.
class SnakesResultScreen extends ConsumerStatefulWidget {
  const SnakesResultScreen({
    super.key,
    required this.reading,
    this.partnerName,
    this.partnerNameSettled = true,
    this.witness,
  });

  /// The game as last read, for the account that asked: its session is not
  /// null, and it is completed.
  final SnakesReading reading;

  /// Null: "your partner". Read from here on every build: it arrives after
  /// the first frames under the router.
  final String? partnerName;

  /// Whether the partner's name read is over (a name, or none after a
  /// failure). The headline is announced once, on the first build where
  /// this is true.
  final bool partnerNameSettled;

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  @override
  ConsumerState<SnakesResultScreen> createState() => _SnakesResultScreenState();
}

class _SnakesResultScreenState extends ConsumerState<SnakesResultScreen>
    with GameWriteGates<SnakesResultScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Play again. The screen leaves once it worked: it never opens again.
  late final GameWriteGate _again = writeGate(rereading: () => true);

  /// The failure line, first in the summary: above the board, so on a small
  /// phone scrolled down to the board it is off the top, and is brought
  /// into view when it appears.
  final GlobalKey _failureLine = GlobalKey();

  /// The headline's one announcement has been asked for.
  bool _announced = false;

  /// Once, after the first build where the partner's name read is over:
  /// not on a later rebuild, a new reading of the same game, a name that
  /// changes afterwards, or the failure line. Said as the headline is then.
  void _announceOnce() {
    if (_announced || !widget.partnerNameSettled) return;
    _announced = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        SemanticsService.announce(
          snakesHeadline(l, widget.reading, partnerName: widget.partnerName),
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
      made = await createSnakesGame(container);
    });
    // Failed: said in place, nothing read again, Play again works again.
    if (!worked) {
      if (mounted && _again.failed) _bringFailureIntoView();
      return;
    }
    if (!mounted) return;
    final game = made!;
    // Whatever the server returned, in this screen's place; nothing waits
    // on it (a replaced route's future completes only on a pop).
    context.pushReplacementNamed(
      'snakesGame',
      pathParameters: {'relationshipId': game.relationshipId},
      queryParameters: {'session': game.sessionId},
    );
  }

  /// After the frame that draws the failure line: its bottom brought to the
  /// bottom of the view, as far as the scroll allows. The line is first in
  /// the summary, so this scrolls up only, and keeps the headline and the
  /// tiles in view whenever they fit above it. At once under reduce motion.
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
    _announceOnce();
    final reading = widget.reading;
    final failure =
        _again.failed ? snakesStartFailureText(l, _again.error!) : null;
    return GameCompleteScreen(
      theme: snakesTheme,
      headline: snakesHeadline(l, reading, partnerName: widget.partnerName),
      word: SnakesStrings.resultWord(l),
      names: const [],
      onPlayAgain: _playAgain,
      onBackToGames: () => backToGames(context),
      busy: _again.quiet,
      witness: widget.witness,
      // The finished game's own id: never Play again's new one.
      sessionId: reading.session!.sessionId,
      summary: _Summary(
        reading: reading,
        partnerName: widget.partnerName,
        failure: failure,
        failureKey: _failureLine,
      ),
    );
  }
}

/// A failed Play again, what the last roll did, the rolls, the final board.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.reading,
    required this.partnerName,
    required this.failure,
    required this.failureKey,
  });

  final SnakesReading reading;
  final String? partnerName;
  final String? failure;
  final Key failureKey;

  /// The board is no wider than this.
  static const double _boardMax = 280;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final session = reading.session!;
    final last = snakesNewestRoll(session);
    final at = snakesPositions(session, reading.viewerId);
    final failure = this.failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          GameFailureLine(key: failureKey, text: failure),
          const SizedBox(height: 16),
        ],
        // A completed game has its winning roll; a payload without one says
        // nothing about it rather than something wrong.
        if (last != null) ...[
          Text(
            snakesTurnSentence(l, reading, last, partnerName: partnerName),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            SnakesStrings.rollsLine(l, last.roundNumber),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 20),
        ],
        LayoutBuilder(
          builder: (context, box) {
            // A bounded square: in the scrolling summary the height is not.
            final side = math.min(box.maxWidth, _boardMax);
            return Center(
              child: SizedBox.square(
                dimension: side,
                // In its thick frame, like a chess board's (owner 2026-12-14).
                child: SnakesBoardFrame(
                  child: SnakesTileBoard(
                    board: session.board,
                    mine: at.mine,
                    theirs: at.theirs,
                    label: SnakesStrings.boardLabel(l, 
                      at.mine,
                      at.theirs,
                      partnerName,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
