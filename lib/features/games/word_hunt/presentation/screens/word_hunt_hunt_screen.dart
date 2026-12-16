import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart'
    show wordHuntGatewayProvider;
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_clock.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/services/word_hunt_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The hunt: the word, the clock, the board, and Stop looking.
///
/// Drawn by the session router on the reading it stands on. The board is
/// never dead for a round trip while the clock runs: one guess is in flight
/// at a time, and a guess released meanwhile is held (drawn selected) and
/// sent after it. A find, the end of the attempt and Stop looking hand
/// their reply to the read, and the router draws what the hunt now is.
///
/// Leaving a running hunt goes through Stop looking (decision 1): while the
/// clock runs, or a stop is under way, the route does not pop. The back
/// arrow and the system back (Android's button or gesture) then ask what
/// Stop looking asks ([onStopLooking]); on iOS the back swipe is simply
/// off, and asks nothing. At zero, back leaves.
class WordHuntHuntScreen extends ConsumerStatefulWidget {
  const WordHuntHuntScreen({
    super.key,
    required this.reading,
    required this.onStopLooking,
    this.stopping = false,
    this.stopFailed = false,
  });

  /// Session, grid and word are not null on this step.
  final WordHuntReading reading;

  /// The router asks and stops (Task 9).
  final VoidCallback onStopLooking;

  /// A stop is under way: nothing here takes a touch.
  final bool stopping;

  /// The last stop failed: said under the board.
  final bool stopFailed;

  @override
  ConsumerState<WordHuntHuntScreen> createState() => _WordHuntHuntScreenState();
}

/// How a guess that went through came out.
enum _Outcome { find, over, news, miss }

class _WordHuntHuntScreenState extends ConsumerState<WordHuntHuntScreen>
    with GameWriteGates<WordHuntHuntScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Read once, while mounted: a guess's reply is handed to the read
  /// through it even after this screen has gone.
  late final ProviderContainer _container;

  String get _sessionId => widget.reading.session!.sessionId;

  /// The guess in flight. Quiet while one runs; after a find or the end of
  /// the attempt, until the hunt is back with data.
  late final GameWriteGate _guess = writeGate(
    rereading: () => wordHuntRereading(_container, _sessionId),
  );

  /// The guess in flight, drawn selected.
  List<WordHuntCell>? _inFlight;

  /// A guess released while another was in flight: drawn selected, sent
  /// once the gate is open.
  List<WordHuntCell>? _held;

  List<WordHuntCell>? _missed;
  int _misses = 0;

  /// The find: its cells, in order, and the burst.
  List<WordHuntCell>? _found;
  int _celebrate = 0;

  /// From the find's reply until it has been handed on: the board takes no
  /// touch through the beat.
  bool _finding = false;

  /// The clock reads zero: no touch, Time is up, and the hunt read again.
  bool _over = false;
  Timer? _overRetry;

  /// When the last reply landed, stamped as a read is (wordHuntStampProvider:
  /// a monotonic stopwatch, never the wall clock): no guess leaves sooner
  /// than guessSpacing after it, and none waits longer.
  WordHuntReading? _lastReply;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _over = _readsOver();
    if (_over) _readAgainAfterFrame();
  }

  @override
  void didUpdateWidget(WordHuntHuntScreen old) {
    // Settles the gate: the hunt was drawn again from above.
    super.didUpdateWidget(old);
    if (!identical(old.reading, widget.reading)) {
      // A new reading reseeds the clock (WordHuntClock does it itself);
      // the selection, the held guess and the failure line are kept.
      final over = _readsOver();
      if (over && !_over) {
        _over = true;
        _held = null;
        _readAgainAfterFrame();
      } else if (!over && _over) {
        // The server's clock was behind the phone's guess: the board back.
        _over = false;
        _overRetry?.cancel();
        _overRetry = null;
      }
    }
    _sendHeld();
  }

  @override
  void dispose() {
    _overRetry?.cancel();
    _overRetry = null;
    super.dispose();
  }

  bool _readsOver() {
    final session = widget.reading.session;
    if (session == null) return false;
    return wordHuntClockOver(session, widget.reading.sinceArrival());
  }

  bool get _takesTouch => !_over && !_finding && !widget.stopping;

  // ---- The deadline.

  /// From the clock's tick, outside a build.
  void _onOver() {
    if (!mounted || _over) return;
    setState(() {
      _over = true;
      _held = null;
    });
    _readAgainNow();
  }

  /// From initState or didUpdateWidget: a read may not be dropped while
  /// the tree builds.
  void _readAgainAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _over) _readAgainNow();
    });
  }

  /// Read again at once and every overRetry while this screen is drawn: a
  /// repeating ask, since one made while a read is in flight follows it
  /// only once.
  void _readAgainNow() {
    _overRetry?.cancel();
    wordHuntReadAgain(_container, _sessionId);
    _overRetry = Timer.periodic(WordHuntTiming.overRetry, (_) {
      if (!mounted || !_over) return;
      wordHuntReadAgain(_container, _sessionId);
    });
  }

  // ---- A guess.

  void _onGuess(List<WordHuntCell> cells) {
    if (!mounted || !_takesTouch) return;
    final word = widget.reading.session!.word!;
    if (cells.length != word.length) {
      // A miss on the phone: never sent (the server refuses it).
      setState(() {
        _missed = cells;
        _misses++;
      });
      return;
    }
    if (_guess.quiet) {
      setState(() {
        // The newest release is the one to send; one equal to the guess
        // in flight leaves nothing more to send.
        _held = listEquals(cells, _inFlight) ? null : cells;
      });
      return;
    }
    unawaited(_send(cells));
  }

  void _sendHeld() {
    final held = _held;
    if (held == null || !mounted || !_takesTouch || _guess.quiet) return;
    _held = null;
    unawaited(_send(held));
  }

  Future<void> _send(List<WordHuntCell> cells) async {
    // Read before the first await: the reply is handed to the read even if
    // this screen has gone by then.
    final container = _container;
    final sessionId = _sessionId;
    final gateway = container.read(wordHuntGatewayProvider);
    final stamp = container.read(wordHuntStampProvider);
    final feedback = ref.read(gameFeedbackProvider);
    final beat = GameMotion.of(context, WordHuntTiming.foundBeat);
    final direction = Directionality.of(context);
    final since = _lastReply?.sinceArrival();
    var spacing =
        since == null ? Duration.zero : WordHuntTiming.guessSpacing - since;
    // Never longer than the spacing itself, whatever the source says.
    if (spacing > WordHuntTiming.guessSpacing) {
      spacing = WordHuntTiming.guessSpacing;
    }
    // Drawn selected in the frame it was released in.
    setState(() => _inFlight = cells);

    _Outcome? outcome;
    final worked = await _guess.run(() async {
      if (spacing > Duration.zero) await Future<void>.delayed(spacing);
      final ({WordHuntReading? reply, bool hit}) answer;
      try {
        answer = await _submit(gateway, stamp, sessionId, cells);
      } finally {
        _lastReply = stamp(null);
      }
      final reply = answer.reply;
      if (reply == null) {
        // The hunt has moved on: landed with no reply, and read again.
        outcome = _Outcome.news;
        wordHuntWriteLanded(container, sessionId);
        return;
      }
      if (answer.hit) {
        outcome = _Outcome.find;
        if (mounted) {
          setState(() {
            _finding = true;
            _found = cells;
            _celebrate++;
            _inFlight = null;
            _held = null;
          });
          feedback.fire(GameEvent.found);
          unawaited(
            SemanticsService.announce(
              WordHuntStrings.foundAnnounced(l),
              direction,
            ),
          );
        }
        if (beat > Duration.zero) await Future<void>.delayed(beat);
        // The last step, synchronously: the reply is the next read.
        wordHuntWriteLanded(container, sessionId, reply: reply);
        wordHuntAttemptEnded(container, sessionId);
        return;
      }
      if (reply.session!.myStatus.isTerminal) {
        // The deadline passed, or the hunt lapsed: moved on at once.
        outcome = _Outcome.over;
        if (mounted) setState(() => _held = null);
        wordHuntWriteLanded(container, sessionId, reply: reply);
        wordHuntAttemptEnded(container, sessionId);
        return;
      }
      // A write that worked and changed nothing: nothing to read again, so
      // the gate opens at once, whatever any read is doing -- the next
      // guess's reply is the word on the hunt.
      outcome = _Outcome.miss;
      throw const GameWriteDeclined();
    });
    if (!mounted) return;

    if (outcome == _Outcome.miss) {
      setState(() {
        // After zero a late miss is not marked, nor said over Time is up.
        if (!_over) {
          _missed = cells;
          _misses++;
        }
        _inFlight = null;
      });
      _sendHeld();
      return;
    }
    // Whatever came of it, these cells are no longer on their way.
    if (identical(_inFlight, cells)) setState(() => _inFlight = null);
    // Failed: said in place, nothing read again, the board works again.
    if (!worked && outcome == null) _sendHeld();
  }

  /// One guess, answered: the reply and whether it is the find. Null reply:
  /// a refusal that is news. Throws when it failed.
  ///
  /// The limiter's refusal is sent again after guessSpacing, limiterResends
  /// times at most. A throw that is not the server's (a reply lost on the
  /// way) is looked up once: an attempt over there is the reply.
  static Future<({WordHuntReading? reply, bool hit})> _submit(
    WordHuntGateway gateway,
    WordHuntReading Function(WordHuntSession? session) stamp,
    String sessionId,
    List<WordHuntCell> cells,
  ) async {
    var resends = 0;
    while (true) {
      try {
        final submission = await gateway.submit(
          sessionId: sessionId,
          cells: cells,
        );
        return (reply: stamp(submission.session), hit: submission.hit);
      } on WordHuntApiError catch (error) {
        if (error.code == 'RATE_LIMITED' &&
            resends < WordHuntTiming.limiterResends) {
          resends++;
          await Future<void>.delayed(WordHuntTiming.guessSpacing);
          continue;
        }
        if (wordHuntRefusalIsNews(error.code)) return (reply: null, hit: false);
        rethrow;
      } catch (error, stack) {
        final WordHuntSession session;
        try {
          session = await gateway.getState(sessionId);
        } catch (_) {
          Error.throwWithStackTrace(error, stack);
        }
        if (!session.myStatus.isTerminal) {
          Error.throwWithStackTrace(error, stack);
        }
        return (reply: stamp(session), hit: session.myStatus.foundIt);
      }
    }
  }

  // ---- Stop looking, and the way back.

  bool get _stopTakesTouch => !widget.stopping && !_finding && !_over;

  String? get _line {
    // A stop the player has just asked for that failed outranks the clock,
    // which already reads 0:00.
    if (widget.stopFailed) return GameText.notThrough(l);
    // Nothing under a find's celebration, Time is up included: the find
    // landed after zero, and the hunt moves on with it.
    if (_finding) return null;
    if (_over) return WordHuntStrings.timeUp(l);
    if (_guess.failed) return WordHuntStrings.guessFailed(l);
    return null;
  }

  /// Between the board and the line under it.
  static const double _lineGap = 8;

  /// The height of the tallest line that can show under the board, laid
  /// out as GameFailureLine lays it out, [width] wide.
  static double _lineRoom(BuildContext context, double width) {
    final l = AppLocalizations.of(context)!;
    final style = DefaultTextStyle.of(context).style.merge(
      Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: GameTheme.onGround,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    );
    var room = 0.0;
    for (final text in [
      WordHuntStrings.timeUp(l),
      GameText.notThrough(l),
      WordHuntStrings.guessFailed(l),
    ]) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textAlign: TextAlign.center,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: width);
      if (painter.height > room) room = painter.height;
      painter.dispose();
    }
    return room;
  }

  @override
  Widget build(BuildContext context) {
    // At zero the hunt is read again until the server says the attempt is
    // over: then the card is read again too. (A guess or Stop looking that
    // ends the attempt says so where its write lands.)
    ref.listen<AsyncValue<WordHuntReading>>(
      wordHuntReadingProvider(_sessionId),
      (previous, next) {
        if (!_over) return;
        final before = previous?.valueOrNull?.session?.myStatus;
        final now = next.valueOrNull?.session?.myStatus;
        if (before != null && !before.isTerminal && now != null &&
            now.isTerminal) {
          wordHuntAttemptEnded(_container, _sessionId);
        }
      },
    );
    final session = widget.reading.session!;
    final word = session.word!;
    final held = _held;
    final inFlight = _inFlight;
    final sent =
        inFlight == null && held == null
            ? null
            : List<WordHuntCell>.unmodifiable([...?inFlight, ...?held]);
    final line = _line;

    return PopScope(
      // Leaving a running hunt is Stop looking's question (decision 1).
      canPop: _over && !widget.stopping,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !_stopTakesTouch) return;
        widget.onStopLooking();
      },
      child: WordHuntScaffold(
        subtitle: WordHuntStrings.find(l),
        title: word,
        // The board must not sit in a scroll view: it would win every drag.
        scrolls: false,
        // At zero it takes no tap and is not drawn as if it did; its room
        // is kept, so nothing moves.
        bottom: Visibility(
          visible: !_over,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: SizedBox(
            width: double.infinity,
            child: GameSecondaryButton(
              label: WordHuntStrings.stopLooking(l),
              onTap: _stopTakesTouch ? widget.onStopLooking : null,
            ),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 4),
            WordHuntClock(reading: widget.reading, onOver: _onOver),
            const SizedBox(height: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, area) {
                  // Room for the longest line, kept whether or not one
                  // shows: the board does not move under a finger when a
                  // line appears. The board is the largest square left,
                  // 12 px clear of each side; the two are centred together.
                  final lineWidth = math.max(0.0, area.maxWidth - 40);
                  final room = _lineRoom(context, lineWidth);
                  final side = math.max(
                    0.0,
                    math.min(
                      area.maxWidth - 24,
                      area.maxHeight - _lineGap - room,
                    ),
                  );
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox.square(
                        dimension: side,
                        child: WordHuntTileBoard(
                          grid: session.grid!,
                          wordLength: word.length,
                          onGuess: _takesTouch ? _onGuess : null,
                          sent: sent,
                          missed: _missed,
                          misses: _misses,
                          word: _found,
                          wordText: word,
                          celebrate: _celebrate,
                        ),
                      ),
                      const SizedBox(height: _lineGap),
                      SizedBox(
                        width: lineWidth,
                        height: room,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child:
                              widget.stopping
                                  // A stop under way outranks every line:
                                  // the shell's still ring, said once as
                                  // Working. Its padding below may pass the
                                  // slot's foot; nothing is drawn there.
                                  ? const OverflowBox(
                                    alignment: Alignment.topCenter,
                                    maxHeight: double.infinity,
                                    child: GameWriteStatus(
                                      working: true,
                                      failed: false,
                                    ),
                                  )
                                  : line == null
                                  ? const SizedBox.shrink()
                                  : GameFailureLine(text: line),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
