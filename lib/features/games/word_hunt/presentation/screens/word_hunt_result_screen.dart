import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_motion.dart';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The result: both attempts are over. The same screen for both partners.
///
/// On the shell's completion screen: the headline, the word in tiles (HUNT
/// for a viewer who never started: the server sends them no word), no
/// names line -- the headline and the two panels name the players -- and,
/// under them, the two outcomes side by side, "within a second" when it
/// holds, and where the word was on a board that takes no touch. Nothing
/// ranks the two.
///
/// Drawn by the session router on the reading it stands on, and reached
/// by either partner, by the first to finish coming back later, and by a
/// viewer who never started. Play again creates a hunt (or is handed the
/// one already open: the partner's new invitation) and opens it in this
/// screen's place.
class WordHuntResultScreen extends ConsumerStatefulWidget {
  const WordHuntResultScreen({
    super.key,
    required this.reading,
    this.partnerName,
    this.witness,
  });

  /// The hunt as last read; its session is not null, and both attempts are
  /// over.
  final WordHuntReading reading;

  /// Null: "your partner". Read from here on every build: it arrives after
  /// the first frames under the router.
  final String? partnerName;

  /// Handed on to [GameCompleteScreen.witness]: whether the completion
  /// sounds.
  final GameEndWitness? witness;

  @override
  ConsumerState<WordHuntResultScreen> createState() =>
      _WordHuntResultScreenState();
}

class _WordHuntResultScreenState extends ConsumerState<WordHuntResultScreen>
    with GameWriteGates<WordHuntResultScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Play again. The screen leaves once it worked: it never opens again.
  late final GameWriteGate _again = writeGate(rereading: () => true);

  /// The failure line, last in the summary: under the board, below the
  /// fold on a small phone, so it is brought into view when it appears.
  final GlobalKey _failureLine = GlobalKey();

  /// The rows the word lies in, on the board: on a small phone the board
  /// runs below the fold, so they are brought into view after the first
  /// frame.
  final GlobalKey _wordRows = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bringWordIntoView());
  }

  /// Scrolls only when the word's rows are not all in view, and only as far
  /// as they need; at once under reduce motion. A failure line shown later
  /// scrolls after it, and wins. Not for a viewer who found it: they know
  /// where it was, and the headline stays in view.
  void _bringWordIntoView() {
    final rows = _wordRows.currentContext;
    if (!mounted || rows == null || _again.failed) return;
    final session = widget.reading.session;
    if (session == null || wordHuntMyOutcome(session).foundIt) return;
    unawaited(
      Scrollable.ensureVisible(
        rows,
        duration: GameMotion.of(context, GameMotion.settle),
        curve: GameMotion.enterCurve,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ),
    );
  }

  Future<void> _playAgain() async {
    // Read before the first await.
    final container = ProviderScope.containerOf(context, listen: false);
    ({String relationshipId, String sessionId})? made;
    final worked = await _again.run(() async {
      made = await createWordHunt(container);
    });
    // Failed: said in place, nothing read again, Play again works again.
    if (!worked) {
      if (mounted && _again.failed) _bringFailureIntoView();
      return;
    }
    if (!mounted) return;
    final hunt = made!;
    // In this screen's place; nothing waits on it (a replaced route's
    // future completes only on a pop).
    context.pushReplacementNamed(
      'wordHuntGame',
      pathParameters: {'relationshipId': hunt.relationshipId},
      queryParameters: {'session': hunt.sessionId},
    );
  }

  /// After the frame that draws the failure line: scrolled to, at once
  /// under reduce motion.
  void _bringFailureIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final line = _failureLine.currentContext;
      if (!mounted || line == null) return;
      unawaited(
        Scrollable.ensureVisible(
          line,
          duration: GameMotion.of(context, GameMotion.settle),
          curve: GameMotion.enterCurve,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.reading.session!;
    final failure =
        _again.failed ? wordHuntStartFailureText(l, _again.error!) : null;
    return GameCompleteScreen(
      theme: wordHuntTheme,
      headline: wordHuntHeadline(l, session, partnerName: widget.partnerName),
      word: session.word ?? WordHuntStrings.fallbackWord,
      names: const [],
      onPlayAgain: _playAgain,
      onBackToGames: () => backToGames(context),
      busy: _again.quiet,
      witness: widget.witness,
      // The finished hunt's own id, never Play again's new one; only once
      // the server reads it completed.
      sessionId: session.status == 'completed' ? session.sessionId : null,
      summary: _Summary(
        session: session,
        partnerName: widget.partnerName,
        failure: failure,
        failureKey: _failureLine,
        wordRowsKey: _wordRows,
      ),
    );
  }
}

/// The two outcomes, the line for a near tie, where the word was, and a
/// failed Play again.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.session,
    required this.partnerName,
    required this.failure,
    required this.failureKey,
    required this.wordRowsKey,
  });

  final WordHuntSession session;
  final String? partnerName;
  final String? failure;
  final Key failureKey;

  /// On a box over the rows the word lies in.
  final Key wordRowsKey;

  /// The board is no wider than this on a wide screen.
  static const double _boardMax = 360;

  /// An attempt still in progress on a hunt that is over is one the server
  /// should never send (only a generic abandon could leave it): it ended
  /// with the hunt, so it reads as a timeout, never as an assertion.
  static String _label(
    AppLocalizations l,
    WordHuntStatus outcome,
    int? elapsedMs,
  ) =>
      wordHuntOutcomeLabel(
        l,
        outcome == WordHuntStatus.inProgress
            ? WordHuntStatus.timedOut
            : outcome,
        elapsedMs,
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final grid = session.grid;
    final placement = session.placement;
    final word = session.word;
    final failure = this.failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Panel(
                  who: WordHuntStrings.you(l),
                  outcome: _label(
                    l,
                    wordHuntMyOutcome(session),
                    session.myElapsedMs,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Panel(
                  who: GameText.partnerLabel(l, 
                    partnerName,
                    sentenceStart: true,
                  ),
                  outcome: _label(
                    l,
                    wordHuntPartnerOutcome(session),
                    session.partnerElapsedMs,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (wordHuntWithinASecond(session)) ...[
          const SizedBox(height: 16),
          Text(
            WordHuntStrings.withinASecond(l),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ],
        if (grid != null && placement != null && placement.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            WordHuntStrings.whereItWas(l),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameTheme.onGround,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              // A bounded square: in the scrolling summary the height is
              // not.
              final side = math.min(box.maxWidth, _boardMax);
              final pitch = side / 10;
              final rows = [for (final cell in placement) cell.row];
              final top = rows.reduce(math.min);
              final bottom = rows.reduce(math.max);
              return Center(
                child: SizedBox.square(
                  dimension: side,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: WordHuntTileBoard(
                          grid: grid,
                          wordLength: word?.length ?? placement.length,
                          word: placement,
                          wordText: word,
                        ),
                      ),
                      // Nothing drawn: where the word's rows are, for the
                      // scroll that brings them into view.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: top * pitch,
                        height: (bottom - top + 1) * pitch,
                        child: SizedBox(key: wordRowsKey),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 20),
          GameFailureLine(key: failureKey, text: failure),
        ],
      ],
    );
  }
}

/// One player's outcome on a raised panel: who, then the time or the line.
class _Panel extends StatelessWidget {
  const _Panel({required this.who, required this.outcome});

  final String who;
  final String outcome;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GameTheme.raised,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          // Who at the top, the outcome at the bottom: with a name that
          // wraps, the two outcomes still sit level.
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                who,
                style: const TextStyle(
                  color: GameTheme.mutedOnGround,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  outcome,
                  style: const TextStyle(
                    color: GameTheme.onGround,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
