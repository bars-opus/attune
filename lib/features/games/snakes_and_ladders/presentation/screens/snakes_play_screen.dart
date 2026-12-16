import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_move.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_game_ui.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_move_player.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The board in play, on either turn: the board, where each token rests,
/// what the last roll did, whose roll it is, and the die.
///
/// Drawn by the session router on the reading it stands on, and kept across
/// a change of turn: a move is shown from the read, never from an event
/// (decision 22). Each reading is asked [snakesShowFor]: the newest roll
/// this screen has not begun to show is played -- the partner's or the
/// player's own, from a reply or a re-read alike -- one move at a time;
/// older ones are jumped. A re-read that lands mid-walk changes nothing;
/// the question is asked again when the move ends.
///
/// The roll goes through one write gate. A folded or already known roll
/// opens it at once, whatever any read is doing; one the server already
/// had, or refused because the game moved, keeps it quiet until the game is
/// handed in again with data.
class SnakesPlayScreen extends ConsumerStatefulWidget {
  const SnakesPlayScreen({
    super.key,
    required this.reading,
    this.partnerName,
    required this.onLeave,
    this.leaving = false,
    this.leaveFailed = false,
    this.onEndingShown,
  });

  /// The session is not null and the viewer a member. Active -- or completed,
  /// while the last move is shown.
  final SnakesReading reading;

  /// Null: "your partner".
  final String? partnerName;

  /// The router asks and ends (Task 8). Called by End this game.
  final VoidCallback onLeave;

  /// A leave is being sent: nothing here takes a touch.
  final bool leaving;

  /// The last leave failed: said in the line.
  final bool leaveFailed;

  /// The game is over and nothing of it is left to show. Called once.
  final VoidCallback? onEndingShown;

  @override
  ConsumerState<SnakesPlayScreen> createState() => _SnakesPlayScreenState();
}

const String _coachGame = 'snakes_and_ladders';

class _SnakesPlayScreenState extends ConsumerState<SnakesPlayScreen>
    with TickerProviderStateMixin, GameWriteGates<SnakesPlayScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// The newest round whose showing has begun.
  int _seen = 0;

  /// The newest round fully shown.
  int _shown = 0;

  /// The roll line A tells of: the newest whose die has landed (a jump's
  /// at once).
  SnakesTurn? _sentence;

  /// The roll of the move in play: line A's once its die lands.
  SnakesTurn? _playingTurn;

  /// Plays one move at a time. Owned here, disposed here.
  late final SnakesMovePlayer _player;

  /// Whose move the player is playing: the viewer's own.
  bool _playingMine = false;

  /// The roll. Quiet while it is sent; after a roll the server already had
  /// or refused as news, until the game is handed in again with data.
  late final GameWriteGate _roll = writeGate(rereading: () => _awaitingData);

  /// The roll landed and the game is being read again: only a reading
  /// handed in that is not [_rolledOn] clears it.
  bool _awaitingData = false;

  /// The reading the screen held when the roll came back.
  SnakesReading? _rolledOn;

  /// [_seen] when the roll last failed, and when the leave last failed (as
  /// handed in): each failure line stands only while no move has begun
  /// showing since -- once one has, the game went on and the line is stale.
  int? _rollFailedAt;
  int? _leaveFailedAt;

  /// The round the die was last thrown for, the time since it was let go
  /// (snakesClockProvider: it cannot jump), and how hard it was thrown, 0
  /// to 1: the harder, the longer it tumbles.
  int? _tapRound;
  Duration Function()? _sinceTap;
  double _tapPower = 0;

  /// How long the die of the move in play tumbles on before it lands.
  Duration _playingLead = Duration.zero;

  /// How far the die is pulled, 0 to 1: the lines under it make way.
  final ValueNotifier<double> _pull = ValueNotifier<double>(0);

  /// The first reading has been met.
  bool _opened = false;

  /// The move in play was begun by the first reading: the replay of what
  /// happened while the board was closed. Its end does not say "your turn"
  /// -- the die being ready says it.
  bool _playingFromOpening = false;

  /// The burst on the board: raised when a climb ends or a token reaches
  /// 100.
  int _burst = 0;
  int? _burstAt;
  Color _burstColor = SnakesColors.ladder;

  /// The ending has been scheduled (or reported): never twice.
  bool _endingScheduled = false;
  Timer? _endTimer;

  /// The tutorial: due on the first build whose die is ready while it has
  /// not been seen; done once it was finished or the die was tapped.
  bool _coachDue = false;
  bool _coachDone = false;
  int _coachReplay = 0;
  final GlobalKey _dieKey = GlobalKey();
  final GlobalKey _boardKey = GlobalKey();

  /// The board landing as the game opens (owner 2026-12-14): see
  /// [SnakesBoardIntro]. Run once, on opening; at its end at once under
  /// Reduce Motion.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: SnakesBoardIntro.length,
  )..addStatusListener(_onIntro);

  /// The opening's replay, held until the board has landed: no token walks
  /// a board still arriving.
  VoidCallback? _heldPlay;

  /// The landing was run (not skipped under Reduce Motion).
  bool _landed = false;

  @override
  void initState() {
    super.initState();
    _player = SnakesMovePlayer(vsync: this, fire: _fire);
  }

  void _onIntro(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    final held = _heldPlay;
    _heldPlay = null;
    // The board's tap (skip the landing) goes with it. Not when the landing
    // was never run (Reduce Motion sets it at its end while this State is
    // still being set up).
    if (_landed) setState(() {});
    held?.call();
  }

  /// The landing at its end now, and what waited on it begun.
  void _skipIntro() {
    if (_intro.isAnimating) _intro.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The first reading, once: the move's times need the context.
    if (_opened) return;
    _opened = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _landed = true;
      _intro.forward();
    }
    _consider(widget.reading, opening: true);
    // Drawn anew over a leave that failed: said, until a move begins.
    if (widget.leaveFailed) _leaveFailedAt = _seen;
    _maybeEnd(afterMove: false);
  }

  @override
  void didUpdateWidget(SnakesPlayScreen old) {
    // Before the gates are settled: a reading that is not the one the roll
    // came back on is the game back with data.
    if (_awaitingData && !identical(widget.reading, _rolledOn)) {
      _awaitingData = false;
    }
    super.didUpdateWidget(old);
    _consider(widget.reading, opening: false);
    // A leave that failed just now: said, until the next move begins.
    if (widget.leaveFailed && !old.leaveFailed) _leaveFailedAt = _seen;
    _maybeEnd(afterMove: false);
  }

  @override
  void dispose() {
    _endTimer?.cancel();
    _endTimer = null;
    _heldPlay = null;
    _intro.dispose();
    _player.dispose();
    _pull.dispose();
    super.dispose();
  }

  /// The player's events, passed on; the die lands with the roll.
  void _fire(GameEvent event) {
    if (!mounted) return;
    // The die switches from rolling to resting as it lands: the player's
    // own `landed` is read in build.
    // Line A names the roll only now, never while the die still tumbles.
    if (event == GameEvent.roll) {
      setState(() => _sentence = _playingTurn ?? _sentence);
    }
    ref.read(gameFeedbackProvider).fire(event);
  }

  // ---- A reading, and the move it shows.

  /// What to do about [reading]'s newest roll. A move in play: nothing now;
  /// asked again when it ends.
  void _consider(SnakesReading reading, {required bool opening}) {
    if (_player.playing || _heldPlay != null) return;
    final session = reading.session;
    if (session == null || !snakesIsMember(session, reading.viewerId)) return;
    final watched = ref.read(snakesWatchedProvider);
    final show = snakesShowFor(
      reading,
      seenThrough: _seen,
      opening: opening,
      watchedThrough: watched.through(reading.viewerId, session.sessionId),
    );
    final newest = snakesNewestRoll(session);
    if (show == SnakesShow.nothing || newest == null) return;
    final round = newest.roundNumber;
    watched.note(reading.viewerId, session.sessionId, round);
    if (show == SnakesShow.jump) {
      setState(() {
        _seen = round;
        _shown = round;
        _sentence = newest;
      });
      return;
    }

    final mine = newest.playerId == reading.viewerId;
    var lead = Duration.zero;
    var most = Duration.zero;
    final sinceTap = _sinceTap;
    if (mine && sinceTap != null && _tapRound == round) {
      most = SnakesTiming.tumbleFor(_tapPower);
      lead = most - sinceTap();
    }
    final path = snakesPathOfTurn(newest, session.board);
    final times = SnakesMoveTimes.of(
      context,
      lead: lead,
      most: most,
      path: path,
    );
    _playingLead = times.lead;
    setState(() {
      _seen = round;
      _shown = round - 1;
      _playingTurn = newest;
      _playingMine = mine;
    });
    _playingFromOpening = opening;
    // Under reduce motion the move is at its end before this returns.
    void start() {
      if (!mounted) return;
      _player.play(
        path,
        mine: mine,
        times: times,
        onDone: () => _moveEnded(path, mine: mine),
      );
    }

    // The opening's replay waits while the board lands; the landing's end,
    // or a tap that skips it, begins it. A move that arrives live while the
    // board is still landing does not wait: it ends the landing and plays.
    if (opening && _intro.isAnimating) {
      _heldPlay = start;
    } else {
      _skipIntro();
      start();
    }
  }

  /// The player's value is already cleared: the resting square moves in
  /// this same turn, so no frame shows the token back where it set off.
  void _moveEnded(SnakesMovePath path, {required bool mine}) {
    if (!mounted) return;
    final replayed = _playingFromOpening;
    _playingFromOpening = false;
    setState(() {
      _shown = _seen;
      _sentence = _playingTurn ?? _sentence;
      _playingTurn = null;
      if (path.landsOn == kSnakesCells) {
        _burstAt = kSnakesCells;
        _burstColor = SnakesColors.partner;
        _burst++;
      } else if (path.feature == SnakesFeature.ladder) {
        _burstAt = path.landsOn;
        _burstColor = SnakesColors.ladder;
        _burst++;
      }
    });
    final reading = widget.reading;
    final newest =
        reading.session == null ? null : snakesNewestRoll(reading.session!);
    final nothingMore = newest == null || newest.roundNumber <= _shown;
    if (!mine && !replayed && nothingMore && snakesCanRoll(reading)) {
      ref.read(gameFeedbackProvider).fire(GameEvent.turn);
    }
    _consider(reading, opening: false);
    _maybeEnd(afterMove: true);
  }

  /// The game is over and nothing of it is left to show: onEndingShown,
  /// once -- after the beat when a move was just played to its end, after
  /// the frame otherwise.
  void _maybeEnd({required bool afterMove}) {
    if (_endingScheduled || _player.playing || _heldPlay != null) return;
    final session = widget.reading.session;
    if (session == null || session.status != 'completed') return;
    final newest = snakesNewestRoll(session);
    if (newest != null && newest.roundNumber > _shown) return;
    _endingScheduled = true;
    if (afterMove) {
      _endTimer = Timer(
        GameMotion.of(context, SnakesTiming.endBeat),
        _reportEnding,
      );
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reportEnding());
    }
  }

  void _reportEnding() {
    _endTimer = null;
    if (!mounted) return;
    widget.onEndingShown?.call();
  }

  /// A tap over the board while the partner's move plays: it ends now.
  void _endReplay() {
    // While the board lands, a tap skips the landing instead.
    if (_intro.isAnimating) {
      _skipIntro();
      return;
    }
    if (_player.playing && !_playingMine) _player.finishNow();
  }

  // ---- The roll.

  /// The die was let go, thrown with [power] (0 to 1).
  Future<void> _onRoll(double power) async {
    // One roll at a time: a second throw in the same frame is refused here,
    // and changes nothing.
    if (_roll.quiet) return;
    // A roll ends the landing first: no token walks a board still arriving.
    _skipIntro();
    if (widget.leaving || _player.playing) return;
    final session = widget.reading.session!;
    // Read before the first await: the reply reaches the read even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = session.sessionId;
    final round = session.currentRound;
    ref.read(gameFeedbackProvider).fire(GameEvent.tap);
    // Decision 31: tapping the die marks the tutorial seen.
    _coachDue = false;
    _coachDone = true;
    final coach = ref.read(gameCoachStoreProvider);
    if (!coach.seen(_coachGame)) unawaited(coach.markSeen(_coachGame));
    _tapRound = round;
    _tapPower = power;
    _sinceTap = ref.read(snakesClockProvider)();
    // The board as it was at the tap: a move shown while the roll is out
    // (its own live event) already makes a later failure stale.
    final seenAtTap = _seen;
    final ok = await _roll.run(() async {
      final outcome = await rollSnakesDie(container, sessionId, round: round);
      if (!mounted) return;
      _awaitingData = outcome == SnakesRollOutcome.rereading;
      _rolledOn = widget.reading;
    });
    if (ok) {
      _roll.settle();
    } else if (_roll.failed && mounted) {
      // Said until the next roll is sent -- or until a move begins showing
      // after the tap (the roll may have been made: its live event shows it).
      setState(() => _rollFailedAt = seenAtTap);
    }
  }

  // ---- Drawing.

  /// How tall [lines] lines of [style] are here, at the text scale.
  static double _linesHigh(BuildContext context, TextStyle? style, int lines) {
    final painter = TextPainter(
      text: TextSpan(
        text: List.filled(lines, 'A').join('\n'),
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  static const TextStyle _positionsStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle _sentenceStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 15,
  );
  static const TextStyle _quietStyle = TextStyle(
    color: GameTheme.mutedOnGround,
    fontSize: 15,
  );
  static const TextStyle _turnStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final session = reading.session!;
    final viewer = reading.viewerId;
    final name = widget.partnerName;
    final notSetUp = ref.watch(snakesNotSetUpProvider(session.sessionId));
    final active = session.status == 'active';
    final rests = snakesShownPositions(reading, shownThrough: _shown);
    final playing = _player.playing;
    final mineInPlay = playing && _playingMine;
    final theirsInPlay = playing && !_playingMine;
    final newest = snakesNewestRoll(session);
    final allShown = newest == null || newest.roundNumber <= _shown;
    final myDie = snakesCanRoll(reading);
    final quiet = _roll.quiet;
    final tapRound = _tapRound;
    final rollBegun = tapRound != null && _seen >= tapRound;

    final SnakesDieLook look;
    if ((_roll.busy != null && !rollBegun) || (mineInPlay && !_player.landed)) {
      look = SnakesDieLook.rolling;
    } else if (myDie && !playing && allShown && !quiet && !widget.leaving) {
      look = SnakesDieLook.ready;
    } else {
      look = SnakesDieLook.resting;
    }

    // The face: the player's own newest roll shown, or the one in play once
    // its die has landed; 1 before any.
    var face = 1;
    for (final turn in session.turns.reversed) {
      if (turn.playerId != viewer) continue;
      final round = turn.roundNumber;
      if (round <= _shown || (playing && round == _seen && _player.landed)) {
        face = turn.dieRoll;
        break;
      }
    }

    // The tutorial, the first time the die is the player's to roll.
    if (!_coachDue &&
        !_coachDone &&
        look == SnakesDieLook.ready &&
        !ref.read(gameCoachStoreProvider).seen(_coachGame)) {
      _coachDue = true;
      _coachReplay++;
    }

    // Line A: what happened. A failure line only while no move has begun
    // showing since the failure; after one, the sentence (or what line A
    // said before, until the move's die has landed).
    final Widget lineA;
    if (widget.leaveFailed && _leaveFailedAt == _seen) {
      lineA = GameFailureLine(text: GameText.notThrough(l));
    } else if (widget.leaving) {
      lineA = const GameWriteStatus(working: true, failed: false);
    } else if (_roll.failed && _rollFailedAt == _seen) {
      lineA = GameFailureLine(text: SnakesStrings.rollFailed(l));
    } else if (notSetUp) {
      lineA = GameFailureLine(text: SnakesStrings.notSetUp(l));
    } else if (_sentence case final turn?) {
      lineA = Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          snakesTurnSentence(l, reading, turn, partnerName: name),
          textAlign: TextAlign.center,
          style: _sentenceStyle,
        ),
      );
    } else {
      lineA = Text(
        SnakesStrings.noRollsYet(l),
        textAlign: TextAlign.center,
        style: _quietStyle,
      );
    }

    // Line B: whose roll.
    String? lineB;
    final turnHidden =
        playing || quiet || !allShown || widget.leaving || notSetUp || !active;
    if (!turnHidden) {
      if (myDie) {
        final exact = snakesExactNeeded(snakesPositions(session, viewer).mine);
        lineB =
            exact == null
                ? SnakesStrings.yourRoll(l)
                : SnakesStrings.yourRollExact(l, exact);
      } else {
        lineB = SnakesStrings.partnersRoll(l, name);
      }
    }

    // The die row.
    final Widget dieRow;
    if (notSetUp) {
      dieRow = GameSecondaryButton(
        label: SnakesStrings.endThisGame(l),
        onTap: widget.leaving ? null : widget.onLeave,
      );
    } else if (myDie || mineInPlay || quiet) {
      dieRow = KeyedSubtree(
        key: _dieKey,
        child: SnakesDieTile(
          face: face,
          look: look,
          onRoll:
              look == SnakesDieLook.ready
                  ? (power) => unawaited(_onRoll(power))
                  : null,
          // Once the move is in play its roll is known: the die turns down
          // to it over what is left of its tumble.
          landing:
              mineInPlay && !_player.landed ? _playingTurn?.dieRoll : null,
          landIn: _playingLead,
          pull: _pull,
          onNotch: () => ref.read(gameFeedbackProvider).tick(),
          random: ref.watch(snakesDieRandomProvider),
        ),
      );
    } else if (active) {
      dieRow = const GameWaitingMark();
    } else {
      dieRow = const SizedBox.shrink();
    }

    final failureStyle = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.35);
    final lineARoom = math.max(
      _linesHigh(context, _sentenceStyle, 2),
      _linesHigh(context, failureStyle, 2),
    );
    final lineBRoom = _linesHigh(context, _turnStyle, 2);

    Widget slot(double room, Widget child) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: room),
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: child,
      ),
    );

    Widget readout({
      required bool mine,
      required String mark,
      required Widget words,
    }) => MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(label: mark, child: SnakesTokenMark(mine: mine)),
          const SizedBox(width: 6),
          Flexible(child: words),
        ],
      ),
    );

    Text oneLine(String text, {bool cut = false}) => Text(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: cut ? TextOverflow.ellipsis : TextOverflow.clip,
      style: _positionsStyle,
    );

    final steps =
        _coachDue
            ? [
              GameCoachStep(text: SnakesStrings.coach(l)[0], target: _dieKey),
              GameCoachStep(text: SnakesStrings.coach(l)[1], target: _boardKey),
              GameCoachStep(text: SnakesStrings.coach(l)[2]),
            ]
            : const <GameCoachStep>[];

    return SnakesScaffold(
      scrolls: false,
      child: GameCoach(
        gameType: _coachGame,
        steps: steps,
        replay: _coachReplay,
        onDone: () {
          if (!mounted) return;
          setState(() {
            _coachDue = false;
            _coachDone = true;
          });
        },
        // While the partner's move plays a tap anywhere here ends it; it
        // cannot roll (the die takes a tap only when nothing is playing).
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap:
              (theirsInPlay || _intro.isAnimating) && !widget.leaving
                  ? _endReplay
                  : null,
          child: LayoutBuilder(
            builder: (context, area) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // The board gives up height first: it takes what the
                  // tray leaves, a square whose frame is 8 px clear of each
                  // side (the frame sits in what was the 12 px margin, so
                  // the squares keep their room).
                  Flexible(
                    child: LayoutBuilder(
                      builder: (context, room) {
                        final side = math.max(
                          0.0,
                          math.min(area.maxWidth - 16, room.maxHeight),
                        );
                        return SizedBox.square(
                          key: _boardKey,
                          dimension: side,
                          // In its thick frame (owner 2026-12-14).
                          child: SnakesBoardFrame(
                            intro: _intro,
                            child: SnakesTileBoard(
                              intro: _intro,
                              board: session.board,
                              mine: rests.mine,
                              theirs: rests.theirs,
                              moving: _player,
                              label: SnakesStrings.boardLabel(l, 
                                rests.mine,
                                rests.theirs,
                                name,
                              ),
                              burstAt: _burstAt,
                              burst: _burst,
                              burstColor: _burstColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // The die sits right under the board, and what is said
                  // sits under the die: a pull needs room below it (owner
                  // 2026-12-14). The die is drawn over the lines, which
                  // make way while it is pulled.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // The die's room.
                            const SizedBox(height: 10 + 72 + 8),
                            ValueListenableBuilder<double>(
                              valueListenable: _pull,
                              builder:
                                  (context, pulled, lines) => Opacity(
                                    opacity: 1 - 0.8 * pulled,
                                    child: lines,
                                  ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // One line, always: centred when it fits; when it
                                  // does not, the partner's name is cut, never "you".
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      readout(
                                        mine: true,
                                        mark: SnakesStrings.tokenYou(l),
                                        words: oneLine(
                                          SnakesStrings.readoutYou(l, rests.mine),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Flexible(
                                        child: readout(
                                          mine: false,
                                          mark: SnakesStrings.tokenPartner(l, name),
                                          // The name gives way, never the square:
                                          // two texts, said as one.
                                          words: Semantics(
                                            label: SnakesStrings.readoutPartner(l, 
                                              name,
                                              rests.theirs,
                                            ),
                                            excludeSemantics: true,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Flexible(
                                                  child: oneLine(
                                                    SnakesStrings.readoutPartnerName(l, 
                                                      name,
                                                    ),
                                                    cut: true,
                                                  ),
                                                ),
                                                oneLine(
                                                  SnakesStrings.readoutPartnerSquare(l, 
                                                    rests.theirs,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  slot(lineARoom, lineA),
                                  const SizedBox(height: 4),
                                  slot(
                                    lineBRoom,
                                    lineB == null
                                        ? const SizedBox.shrink()
                                        : Semantics(
                                          container: true,
                                          liveRegion: true,
                                          child: Text(
                                            lineB,
                                            textAlign: TextAlign.center,
                                            style: _turnStyle,
                                          ),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                        Positioned(
                          top: 10,
                          left: 0,
                          right: 0,
                          height: 72,
                          child: Center(child: dieRow),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
