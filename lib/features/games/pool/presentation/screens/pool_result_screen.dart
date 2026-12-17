import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The end of a game of pool, the same screen for both partners but for
/// the name.
///
/// On the shell's completion screen: who won and how (Spec §8.5's
/// sentences), one word in tiles, no names line, and under them how many
/// shots it took and the final table, taking no touch. A game that was
/// abandoned after shots were taken says why it ended instead, over the
/// table as it was left.
///
/// The headline is announced once, once the partner's name read is over.
/// The completion sound is the shell's, through [witness]: a game opened
/// later is silent.
///
/// Play again creates a game (or is handed the one already open: the
/// partner's new invitation) and opens it in this screen's place. As
/// ChessResultScreen.
class PoolResultScreen extends ConsumerStatefulWidget {
  const PoolResultScreen({
    super.key,
    required this.reading,
    this.partnerName,
    this.partnerNameSettled = true,
    this.witness,
  });

  /// The game as last read, for the account that asked: its session is not
  /// null, and it is completed or abandoned.
  final PoolReading reading;

  /// Null: "your partner". Read on every build.
  final String? partnerName;

  /// Whether the partner's name read is over. The headline is announced
  /// once, on the first build where this is true.
  final bool partnerNameSettled;

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  @override
  ConsumerState<PoolResultScreen> createState() => _PoolResultScreenState();
}

/// The headline of [reading], for its viewer: who won and how, or, for a
/// game that ended without a result, that it ended.
String poolResultHeadline(
  AppLocalizations l,
  PoolReading reading, {
  String? partnerName,
}) {
  final session = reading.session!;
  if (!session.isFinished) return PoolStrings.endedTitle(l);
  return PoolStrings.resultSaid(l, 
    session.resultReason,
    won: session.winnerId != null && session.winnerId == reading.viewerId,
    name: partnerName,
  );
}

/// [text] with its last two words held together, so the headline never
/// ends on one word alone on its line.
String _lastWordsTogether(String text) {
  final last = text.lastIndexOf(' ');
  // Already held (PoolStrings writes some of its own): leave it.
  if (last <= 0 || text.substring(last + 1).contains('\u00A0')) return text;
  return '${text.substring(0, last)}\u00A0${text.substring(last + 1)}';
}

class _PoolResultScreenState extends ConsumerState<PoolResultScreen>
    with GameWriteGates<PoolResultScreen> {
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
          poolResultHeadline(l, widget.reading, partnerName: widget.partnerName),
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
      made = await createPoolGame(container);
    });
    if (!worked) {
      if (mounted && _again.failed) _bringFailureIntoView();
      return;
    }
    if (!mounted) return;
    final game = made!;
    context.pushReplacementNamed(
      'poolGame',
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
    _announceOnce();
    final reading = widget.reading;
    final session = reading.session!;
    final failure = _again.failed ? poolStartFailureText(l, _again.error!) : null;
    return GameCompleteScreen(
      theme: PoolLook.theme,
      headline: _lastWordsTogether(
        poolResultHeadline(l, reading, partnerName: widget.partnerName),
      ),
      word: PoolStrings.resultWord(l, 
        session.isFinished ? session.resultReason : null,
      ),
      names: const [],
      onPlayAgain: _playAgain,
      onBackToGames: () => backToGames(context),
      busy: _again.quiet,
      witness: widget.witness,
      // The finished game's own id, and only once it is completed: never
      // Play again's new one, never an abandoned game (it has no result).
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

/// A failed Play again, how many shots it took (or why it ended), and the
/// final table.
class _Summary extends StatefulWidget {
  const _Summary({
    required this.reading,
    required this.partnerName,
    required this.failure,
    required this.failureKey,
  });

  final PoolReading reading;
  final String? partnerName;
  final String? failure;
  final Key failureKey;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// The table is no wider than this, and no taller than [_tableMaxHeight].
  static const double _tableMaxWidth = 280;
  static const double _tableMaxHeight = 360;

  final PoolTableController _table = PoolTableController();

  @override
  void initState() {
    super.initState();
    _table.show(widget.reading.session!.balls);
  }

  @override
  void didUpdateWidget(_Summary old) {
    super.didUpdateWidget(old);
    final balls = widget.reading.session!.balls;
    if (!identical(balls, old.reading.session!.balls)) _table.show(balls);
  }

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.reading.session!;
    final failure = widget.failure;
    final line =
        session.isFinished
            ? PoolStrings.shotsPlayed(l, session.shotNo)
            : PoolStrings.endedBody(l, 
              session.shotNo,
              widget.partnerName,
              lapsed: session.abandonReason == 'inactivity',
            );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          GameFailureLine(key: widget.failureKey, text: failure),
          const SizedBox(height: 16),
        ],
        Text(
          line,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, box) {
            final width = math.min(box.maxWidth, _tableMaxWidth);
            return Center(
              // The table as it was left: a picture, not a control.
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: SizedBox(
                    width: width,
                    height: math.min(width * 1.9, _tableMaxHeight),
                    child: PoolTableView(controller: _table),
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
