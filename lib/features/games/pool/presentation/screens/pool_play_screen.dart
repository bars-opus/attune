import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:isolate';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/state/pool_prefs.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_game_ui.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_placement.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_rules_sheet.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_spin_picker.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_step_controls.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runs one shot on [balls] (the cue ball put at `input.place` when given).
typedef PoolSimulate =
    Future<PoolShot> Function(List<PoolBallAt> balls, PoolShotInput input);

/// The app's: the engine on another isolate, so the frame never waits.
Future<PoolShot> poolSimulateOnIsolate(
  List<PoolBallAt> balls,
  PoolShotInput input,
) => Isolate.run(() => poolSimulate(balls: balls, input: input));

/// Where the cue ball in hand first stands: behind the head string, on the
/// table's long axis.
const (int, int) poolHandStart = (0, -12000);

/// Between two replayed shots: the first one's sentence stands alone this
/// long before the next plays. None under Reduce Motion.
const Duration poolReplayGap = Duration(milliseconds: 600);

/// The table in play (Spec §8.1–8.2), top to bottom: whose shot it is with
/// each player's group and balls, the table as large as the space allows,
/// one line under it, and the control band (the fine-aim ruler and the cue
/// strip).
///
/// Drawn by the session router on the reading it stands on, and kept
/// across shots. The shot is lined up as a [PoolAim]: dragging on the
/// table turns it, the ruler turns it finely, the spin button sets the
/// spin, the cue ball in hand is dragged where it may go (behind the line
/// on the break), and on the 8 a pocket is called first. [poolPreview]
/// draws the aim line from the engine itself on every change.
///
/// On release the engine runs the shot ([simulate]: another isolate), and
/// in the same frame the table starts playing it and the shot is sent
/// through one write gate: nothing waits for the network. The band stays
/// quiet until the shot has stopped AND the game has been read again with
/// data, in either order (lessons 1–2): then the table is the server's.
///
/// A send that failed (lost twice, or refused for a reason that is not
/// news) keeps the shot: the line says so with Send again, which sends the
/// very same bytes at the same number, and the band sleeps until it has
/// gone. A shot the referee could not check (BAD_RECORDING,
/// INVALID_INPUT) didn't count: the table goes back to before it, the band
/// wakes and the line says it can be taken again, at the same number.
/// News (a stale shot, a game that ended) is no failure: the game is shown
/// as it now is, and a game over goes to the result once its shot has
/// stopped ([onEndingShown]).
///
/// The shots this phone has not shown (Spec §8.3, Task 23), as Chess
/// replays the partner's newest move but a queue instead of one: on
/// opening, and as each new reading arrives, every shot above the seen
/// number this phone keeps (PoolSeenShots) plays in order at real speed,
/// mine from another phone included. Each is noted seen as it begins. The
/// status row counts them ("This is Ama's second shot of three."), Skip
/// jumps to the table as it is now, and after each one sentence says what
/// it did (then [poolReplayGap] before the next, none under Reduce Motion), with a foul's sentence, what follows from it and Why? ([onWhy]).
/// A shot whose recording was trimmed shows its table after, with no
/// motion. The band sleeps while any of it runs. A game already over when
/// the screen opens replays nothing and goes to the result.
class PoolPlayScreen extends ConsumerStatefulWidget {
  const PoolPlayScreen({
    super.key,
    required this.reading,
    this.partnerName,
    this.partnerNameSettled = true,
    this.leaving = false,
    this.leaveFailed = false,
    this.onEndingShown,
    this.simulate = poolSimulateOnIsolate,
    this.onWhy,
  });

  /// The session is not null and the viewer a member. Active -- or
  /// completed, while the last shot is shown.
  final PoolReading reading;

  /// Null: "your partner".
  final String? partnerName;

  /// The partner's name has been read (or could not be).
  final bool partnerNameSettled;

  /// A leave is being sent: nothing here takes a touch.
  final bool leaving;

  /// The last leave failed: said in the line.
  final bool leaveFailed;

  /// The game is over and nothing of it is left to show. Called once.
  final VoidCallback? onEndingShown;

  final PoolSimulate simulate;

  /// A foul's Why?, with its code. Null opens the rules sheet at that
  /// foul's rule ([showPoolRules]).
  final ValueChanged<String>? onWhy;

  /// The status sentence, the line under the table and Send again.
  static const Key statusKey = ValueKey('pool-status');
  static const Key sentenceKey = ValueKey('pool-status-sentence');

  /// The sentence of the last shot replayed.
  static const Key saidKey = ValueKey('pool-said');

  /// The table as one spoken node (Spec §10): whose shot it is, each
  /// group in words, and the balls left.
  static const Key tableKey = ValueKey('pool-table');

  /// What follows a foul: a live region.
  static const Key foulKey = ValueKey('pool-foul');
  static const Key skipKey = ValueKey('pool-skip');
  static const Key lineKey = ValueKey('pool-line');
  static const Key sendAgainKey = ValueKey('pool-send-again');

  /// Kept per phone once the first time on the 8 has been explained
  /// ([PoolStrings.firstOnEight(l)]): later the line is the short one.
  static const String eightExplainedKey = 'games.pool.eight_explained';

  @override
  ConsumerState<PoolPlayScreen> createState() => _PoolPlayScreenState();
}

/// A write of this screen: what [GameWriteGate.busy] holds.
enum _Write { shot, again }

class _PoolPlayScreenState extends ConsumerState<PoolPlayScreen>
    with
        TickerProviderStateMixin,
        GameWriteGates<PoolPlayScreen>,
        GameCoachReplay<PoolPlayScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  final PoolTableController _table = PoolTableController();

  /// What the first game's coach points at.
  final GlobalKey _tableTarget = GlobalKey();
  final GlobalKey _bandTarget = GlobalKey();
  final GlobalKey _spinTarget = GlobalKey();
  final GlobalKey _statusTarget = GlobalKey();

  /// The shot being lined up. Its place and call belong to [_aimFor].
  PoolAim _aim = const PoolAim();
  int _aimFor = -1;

  /// Every write: the shot and Send again. Quiet while one is out, and
  /// after one landed until the shot has stopped and the game is back
  /// with data.
  late final GameWriteGate _gate = writeGate(
    rereading: () => _awaitingData || _shotPlaying,
  );

  /// The shot landed (or was news) and the game is being read again: only
  /// a reading handed in that is not [_sentFrom] clears it.
  bool _awaitingData = false;
  PoolReading? _sentFrom;

  /// The table is playing a shot of mine.
  bool _shotPlaying = false;

  /// From release until the shot's fate is known and, if it landed, the
  /// game is back with data: the table is not redrawn from the read.
  bool _inFlight = false;

  /// The shot number a refused, unchecked shot was taken at: said while
  /// the game is still at that number.
  int? _notCheckedAt;

  /// Why the cue ball in hand will not go down where it is held.
  String? _placeProblem;

  /// What Aim at… could not do (a ball in the way, a cut too thin): said
  /// in the line until the aim changes.
  String? _stepSaid;

  /// My shot, judged: its sentence is said once it has stopped.
  PoolShotRecord? _mineJudged;

  /// The aiming finger, for the loupe.
  Offset? _finger;

  /// What the table shows when no shot plays: never shown twice.
  List<PoolBallAt>? _shown;

  /// The preview, kept for the aim and table it was worked out for.
  (PoolAim, List<PoolBallAt>)? _previewFor;
  PoolPreview? _preview;

  bool _opened = false;
  bool _endingScheduled = false;

  /// The shots waiting to be replayed, oldest first, and the one playing.
  final List<PoolShotRecord> _queue = [];
  PoolShotRecord? _replaying;

  /// The newest shot this screen has queued, shown or taken.
  int _queuedThrough = 0;

  /// The replay's count: the shot playing, of how many.
  int _index = 0;
  int _total = 0;

  /// Skip: the shot whose sentence is said once the table jumps.
  PoolShotRecord? _skipTo;

  /// The last shot replayed: its sentence shows under the table.
  PoolShotRecord? _saidShot;

  /// The pause between two replayed shots ([poolReplayGap]).
  late final AnimationController _gap;

  @override
  void initState() {
    super.initState();
    _gap = AnimationController(vsync: this)..addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) _next();
    });
  }

  PoolSession get _session => widget.reading.session!;
  String get _viewer => widget.reading.viewerId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    final session = _session;
    final prefs = ref.read(sharedPreferencesProvider);
    _queuedThrough = PoolSeenShots.read(prefs, session.sessionId);
    if (!session.isActive) {
      // Over when opened (Review Focus 10): its result, silently.
      _queuedThrough = session.shotNo;
      unawaited(PoolSeenShots.note(prefs, session.sessionId, session.shotNo));
    }
    _syncAim();
    // The view is not mounted yet, and a shot played before it is would
    // never be driven (Task 10): the queue starts after the first frame,
    // on the table its first shot was taken from.
    _consider(start: false);
    if (_queue.isNotEmpty) {
      _table.show(_beforeOf(_queue.first));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _next();
      });
    }
    _syncTable();
    _maybeEnd();
    _dropStalePending();
  }

  /// A kept shot the game has moved past (the phone kept it through a
  /// restart) is dropped, after the frame: providers are not changed while
  /// the tree builds.
  void _dropStalePending() {
    final reading = widget.reading;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      poolDropStalePending(
        ProviderScope.containerOf(context, listen: false),
        reading,
      );
    });
  }

  @override
  void didUpdateWidget(PoolPlayScreen old) {
    // Before the gates are settled: a reading that is not the one the shot
    // came back on is the game back with data.
    if (_awaitingData && !identical(widget.reading, _sentFrom)) {
      _awaitingData = false;
      _inFlight = false;
    }
    super.didUpdateWidget(old);
    _syncAim();
    _consider();
    _syncTable();
    _maybeEnd();
    if (!identical(widget.reading, old.reading)) _dropStalePending();
  }

  @override
  void dispose() {
    _gap.dispose();
    _table.dispose();
    super.dispose();
  }

  // ---- The shots this phone has not shown, replayed.

  /// A replay is running or waiting.
  bool get _replayRunning => _replaying != null || _queue.isNotEmpty;

  /// Queues every shot of the reading above [_queuedThrough], and starts.
  void _consider({bool start = true}) {
    final session = _session;
    if (!poolIsMember(session, _viewer)) return;
    var added = false;
    for (final shot in session.shots) {
      if (shot.shotNo <= _queuedThrough) continue;
      _queuedThrough = shot.shotNo;
      _queue.add(shot);
      _total++;
      added = true;
    }
    if (added && start) _next();
  }

  /// The next queued shot plays, unless one plays already or mine is out.
  void _next() {
    if (_replaying != null ||
        _gap.isAnimating ||
        _shotPlaying ||
        _inFlight ||
        _queue.isEmpty) {
      return;
    }
    final shot = _queue.removeAt(0);
    _index++;
    _shown = null;
    // Noted as it begins: left mid-replay, it is not replayed again.
    unawaited(
      PoolSeenShots.note(
        ref.read(sharedPreferencesProvider),
        _session.sessionId,
        shot.shotNo,
      ),
    );
    final recording = shot.recording;
    if (recording == null) {
      // Trimmed: its table after, no motion.
      _table.show(shot.ballsAfter);
      _replayed(shot);
      return;
    }
    setState(() => _replaying = shot);
    unawaited(
      _table.play(_beforeOf(shot), recording, power: shot.input.power).then((
        _,
      ) {
        if (!mounted || !identical(_replaying, shot)) return;
        final skipTo = _skipTo;
        _skipTo = null;
        _replayed(skipTo ?? shot);
      }),
    );
  }

  /// The table [shot] was taken from: the cue ball in hand where it was put.
  static List<PoolBallAt> _beforeOf(PoolShotRecord shot) {
    final place = shot.input.place;
    if (place == null) return shot.ballsBefore;
    return [
      for (final b in shot.ballsBefore)
        if (b.id != poolCue) b,
      PoolBallAt(poolCue, place.$1, place.$2),
    ];
  }

  /// [shot] has stopped: its sentence, then the next, or the game as it is.
  void _replayed(PoolShotRecord shot) {
    setState(() {
      _replaying = null;
      _saidShot = shot;
    });
    _announce(shot);
    if (_queue.isNotEmpty) {
      final gap = GameMotion.of(context, poolReplayGap);
      if (gap == Duration.zero) {
        _next();
      } else {
        _gap.duration = gap;
        _gap.forward(from: 0);
      }
      return;
    }
    setState(() {
      _index = 0;
      _total = 0;
    });
    _gate.settle();
    _syncTable();
    _maybeEnd();
  }

  /// Skip: every queued shot seen, the table as it is now, and the newest
  /// shot's sentence.
  void _skip() {
    final playing = _replaying;
    if (playing == null && _queue.isEmpty) return;
    final last = _queue.isEmpty ? playing! : _queue.last;
    _queue.clear();
    unawaited(
      PoolSeenShots.note(
        ref.read(sharedPreferencesProvider),
        _session.sessionId,
        last.shotNo,
      ),
    );
    if (playing == null) {
      // In the pause between two shots: the newest is said at once.
      _gap.stop();
      _replayed(last);
      return;
    }
    _skipTo = last;
    _table.skip();
  }

  PoolShotLines _linesOf(PoolShotRecord shot) => poolShotLines(
    l,
    _session,
    shot,
    viewerId: _viewer,
    partnerName: widget.partnerName,
  );

  /// [shot]'s lines read aloud once, after the frame.
  void _announce(PoolShotRecord shot) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_saidShot, shot)) return;
      final lines = _linesOf(shot);
      final text = [
        lines.said,
        if (lines.foul != null) lines.foul!,
        if (lines.consequence.isNotEmpty) lines.consequence,
      ].join(' ');
      unawaited(SemanticsService.announce(text, Directionality.of(context)));
    });
  }

  // ---- What is needed for this shot.

  bool get _inHand => _session.ballInHand;
  bool get _isBreak => _session.phase == 'break';
  bool get _onEight => _session.onEight(_viewer);

  /// A new shot number: the aim keeps its direction; the power, the spin,
  /// the place and the call start again.
  void _syncAim() {
    final session = _session;
    if (session.shotNo == _aimFor) return;
    _aimFor = session.shotNo;
    _placeProblem = null;
    _stepSaid = null;
    _aim = PoolAim(
      dirX: _aim.dirX,
      dirY: _aim.dirY,
      place: session.ballInHand ? _handStart(session) : null,
    );
  }

  /// Where the cue ball in hand first stands: where it lies if it may go
  /// down there, else behind the head string, else nowhere (it is dragged).
  (int, int)? _handStart(PoolSession session) {
    final headOnly = session.phase == 'break';
    final others = [
      for (final b in session.balls)
        if (b.id != poolCue) b,
    ];
    final candidates = [
      for (final b in session.balls)
        if (b.id == poolCue) (b.x, b.y),
      poolHandStart,
      (0, PoolTable.sevenFoot.headString - 3000),
    ];
    for (final at in candidates) {
      final problem = PoolTable.sevenFoot.placementProblem(
        at,
        others,
        headOnly: headOnly,
      );
      if (problem == null) return at;
    }
    return null;
  }

  /// The balls as they stand for this shot: the cue ball in hand where it
  /// is held.
  List<PoolBallAt> _standing({(int, int)? place}) {
    final session = _session;
    final at = place ?? (session.ballInHand ? _aim.place : null);
    if (at == null) return session.balls;
    return [
      for (final b in session.balls)
        if (b.id != poolCue) b,
      PoolBallAt(poolCue, at.$1, at.$2),
    ];
  }

  /// The table shows the balls as they stand, unless a shot of mine is
  /// playing or its fate is not yet known.
  void _syncTable() {
    if (_shotPlaying || _inFlight || _replayRunning) return;
    // A kept shot: the table as it stood when it was taken.
    final kept = _kept(ref.read(poolPendingShotProvider(_session.sessionId)));
    final balls = _standing(place: kept?.input.place);
    final shown = _shown;
    if (shown != null && _sameBalls(shown, balls)) return;
    _shown = balls;
    _table.show(balls);
  }

  static bool _sameBalls(List<PoolBallAt> a, List<PoolBallAt> b) {
    if (a.length != b.length) return false;
    final sa = [...a]..sort((p, q) => p.id.compareTo(q.id));
    final sb = [...b]..sort((p, q) => p.id.compareTo(q.id));
    for (var i = 0; i < sa.length; i++) {
      if (sa[i] != sb[i]) return false;
    }
    return true;
  }

  // ---- The ending.

  /// The game is over and its shot has stopped: onEndingShown, once,
  /// after the frame.
  void _maybeEnd() {
    if (_endingScheduled || _shotPlaying || _inFlight || _replayRunning) {
      return;
    }
    if (_session.status != 'completed') return;
    _endingScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onEndingShown?.call();
    });
  }

  // ---- The shot.

  /// The shot as it would be sent now, or null (not drawn, no place, no
  /// pocket called).
  PoolShotInput? _input() =>
      _aim.toInput(needsPlace: _inHand, needsCall: _onEight);

  /// Kept from a send that failed (in this run or before the app was
  /// closed), for this account, this shot, and while it is still my turn.
  PoolPendingShot? _kept(PoolPendingShot? pending) {
    if (pending == null) return null;
    final session = _session;
    if (pending.viewerId != _viewer ||
        pending.shotNo != session.shotNo ||
        !session.isActive ||
        !session.isMyTurn(_viewer)) {
      return null;
    }
    return pending;
  }

  /// Plays [recording] from [before], and settles what waited on it.
  void _play(List<PoolBallAt> before, PoolRecording recording, int power) {
    setState(() => _shotPlaying = true);
    _shown = null;
    unawaited(
      _table.play(before, recording, power: power).then((_) {
        if (!mounted) return;
        setState(() => _shotPlaying = false);
        _sayMine();
        _gate.settle();
        _syncTable();
        _next();
        _maybeEnd();
      }),
    );
  }

  /// What a send came to, inside the gate: a refusal or a failure is
  /// thrown so the gate opens and says so; anything else waits for the
  /// game read again.
  ///
  /// [input], [recording] and [before] are the shot sent: once judged, its
  /// sentence is said when it has stopped.
  void _landed(
    PoolSendOutcome outcome, {
    required PoolShotInput input,
    required PoolRecording? recording,
    required List<PoolBallAt> before,
  }) {
    switch (outcome) {
      case PoolRefused():
        throw outcome;
      case PoolFailed(:final error):
        throw error;
      case PoolJudged(:final reply):
        if (reply.shotNo > _queuedThrough) _queuedThrough = reply.shotNo;
        if (!mounted) return;
        _awaitingData = true;
        _sentFrom = widget.reading;
        // Mine is never replayed here: its sentence is said once it stops.
        _mineJudged = PoolShotRecord(
          shotNo: reply.shotNo,
          userId: _viewer,
          input: input,
          recording: recording,
          ballsBefore: before,
          ballsAfter: reply.balls,
          verdict: reply.verdict,
        );
        if (!_shotPlaying) _sayMine();
      case PoolNews() || PoolExpired():
        if (!mounted) return;
        _awaitingData = true;
        _sentFrom = widget.reading;
    }
  }

  /// My judged shot has stopped: its sentence under the table, said once.
  void _sayMine() {
    final shot = _mineJudged;
    if (shot == null || _shotPlaying) return;
    _mineJudged = null;
    setState(() => _saidShot = shot);
    _announce(shot);
  }

  /// After a write: open, or the table back as it stood and the failure
  /// said.
  void _after(bool ok, int shotNo) {
    if (!mounted) return;
    if (ok) {
      _gate.settle();
      return;
    }
    setState(() {
      _inFlight = false;
      if (_gate.error is PoolRefused) _notCheckedAt = shotNo;
    });
    _syncTable();
    _next();
  }

  Future<void> _release() async {
    if (!_awake) return;
    final input = _input();
    if (input == null) return;
    final session = _session;
    // Read before the first await: the reply reaches the read even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = session.sessionId;
    final shotNo = session.shotNo;
    final balls = session.balls;
    final before = _standing();
    setState(() {
      _inFlight = true;
      _notCheckedAt = null;
      _finger = null;
      _saidShot = null;
      _stepSaid = null;
      _mineJudged = null;
    });
    final ok = await _gate.run(control: _Write.shot, () async {
      final shot = await widget.simulate(balls, input);
      if (!mounted) throw const GameWriteDeclined();
      _play(before, shot.recording, input.power);
      _landed(
        await sendPoolShot(
          container,
          sessionId,
          shotNo: shotNo,
          input: input,
          recording: poolEncode(shot.recording),
        ),
        input: input,
        recording: shot.recording,
        before: before,
      );
    });
    _after(ok, shotNo);
  }

  Future<void> _sendAgain() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _session.sessionId;
    final pending = _kept(ref.read(poolPendingShotProvider(sessionId)));
    if (pending == null || _gate.quiet || widget.leaving) return;
    setState(() => _inFlight = true);
    final ok = await _gate.run(control: _Write.again, () async {
      // The shot plays again from where it was taken while it is sent.
      final before = _standing(place: pending.input.place);
      PoolRecording? recording;
      try {
        recording = poolDecode(pending.recording);
        _play(before, recording, pending.input.power);
      } on FormatException {
        // Not shown again; still sent.
      }
      _landed(
        await resendPoolShot(container, sessionId),
        input: pending.input,
        recording: recording,
        before: before,
      );
    });
    _after(ok, pending.shotNo);
  }

  Future<void> _spin() async {
    final (a, b) = await showPoolSpinPicker(
      context,
      a: _aim.spinA,
      b: _aim.spinB,
      words: PoolStrings.controls(l),
    );
    if (!mounted) return;
    setState(() => _aim = _aim.withSpin(a / 1000, b / 1000));
  }

  // ---- Drawing.

  /// The band takes a touch: my shot, nothing out, no shot playing, none
  /// kept to send again.
  bool get _awake {
    if (!poolCanShoot(widget.reading)) return false;
    if (_gate.quiet || _shotPlaying || _inFlight || widget.leaving) {
      return false;
    }
    if (_replayRunning) return false;
    final pending = ref.read(poolPendingShotProvider(_session.sessionId));
    if (_kept(pending) != null) return false;
    if (_inHand && _aim.place == null) return false;
    if (_onEight && _aim.call == null) return false;
    return true;
  }

  /// Lining up: my shot and the table still, whether or not the cue may
  /// be drawn yet.
  bool get _lining {
    if (!poolCanShoot(widget.reading)) return false;
    if (_gate.quiet || _shotPlaying || _inFlight || widget.leaving) {
      return false;
    }
    if (_replayRunning) return false;
    final pending = ref.read(poolPendingShotProvider(_session.sessionId));
    return _kept(pending) == null;
  }

  PoolPreview? _previewOf(List<PoolBallAt> standing) {
    final aim = _aim.withPlace(null).withCall(null);
    final key = (aim, standing);
    final held = _previewFor;
    if (held != null && held.$1 == aim && _sameBalls(held.$2, standing)) {
      return _preview;
    }
    final drawn = aim.drawn ? aim : aim.withPull(1, 1);
    final input = drawn.toInput(needsPlace: false, needsCall: false);
    PoolPreview? preview;
    if (input != null && standing.any((b) => b.id == poolCue)) {
      try {
        preview = poolPreview(balls: standing, input: input);
      } on ArgumentError {
        preview = null;
      }
    }
    _previewFor = key;
    return _preview = preview;
  }

  /// A PoolRefusal name when the aim line's first ball may not be hit.
  String? _problemOf(PoolPreview? preview) {
    final session = _session;
    return poolFirstBallProblem(
      preview?.firstBall,
      phase: session.phase,
      mine: session.groupOf(_viewer),
      onEight: _onEight,
    );
  }

  /// The line under the table: what went wrong, or what this shot needs.
  String? _line(PoolPendingShot? kept, String? problem) {
    if (widget.leaveFailed) return PoolStrings.leaveFailed(l);
    if (kept != null) return PoolStrings.shotNotSent(l);
    if (_notCheckedAt == _session.shotNo) return PoolStrings.shotNotChecked(l);
    if (_gate.failed && _gate.error is! PoolRefused) {
      return PoolStrings.somethingWentWrong;
    }
    if (!_lining) return null;
    final stepSaid = _stepSaid;
    if (stepSaid != null) return stepSaid;
    final placing = _placeProblem;
    if (placing != null) return PoolStrings.placementSaid(l, placing);
    if (_onEight && _aim.call == null) {
      // The first time on the 8, on this phone: what calling a pocket is.
      final explained =
          ref
              .read(sharedPreferencesProvider)
              .getBool(PoolPlayScreen.eightExplainedKey) ??
          false;
      return explained ? PoolStrings.callThePocket(l) : PoolStrings.firstOnEight(l);
    }
    if (problem != null) return PoolStrings.refusalNamed(l, problem);
    if (_inHand && _saidShot?.verdict.isFoul != true) {
      return _isBreak ? PoolStrings.placeForBreak(l) : PoolStrings.placeCueBall(l);
    }
    final call = _aim.call;
    if (_onEight && call != null) return PoolStrings.calledPocket(l, call);
    return null;
  }

  /// Why the band sleeps, in its place.
  String? _reason() {
    final session = _session;
    if (!session.isActive) return null;
    if (!session.isMyTurn(_viewer)) {
      return PoolStrings.theirShot(l, widget.partnerName);
    }
    if (_replayRunning) return null;
    if (!_lining) return null;
    if (_inHand && _aim.place == null) return PoolStrings.placeCueBall(l);
    if (_onEight && _aim.call == null) return PoolStrings.callThePocket(l);
    return null;
  }

  Widget _overlay(BuildContext context, PoolPreview? preview, String? problem) {
    final v = PoolTableView.viewportOf(context);
    if (v == null || !_lining) return const SizedBox.expand();
    final standing = _standing();
    PoolBallAt? cue;
    for (final b in standing) {
      if (b.id == poolCue) cue = b;
    }
    final place = _aim.place;
    return Stack(
      children: [
        if (cue != null) ...[
          PoolAimOverlay(
            viewport: v,
            cue: (cue.x / poolUnitsPerMetre, cue.y / poolUnitsPerMetre),
            aim: _aim,
            preview: preview,
            lines: ref.watch(poolAimLineProvider),
            problem: problem,
            finger: _finger,
          ),
          PoolAimSurface(
            viewport: v,
            cue: (cue.x / poolUnitsPerMetre, cue.y / poolUnitsPerMetre),
            aim: _aim,
            onAim: (aim) => setState(() => _aim = aim),
            onFinger: (f) => setState(() => _finger = f),
          ),
        ],
        if (_inHand && place != null)
          Positioned.fill(
            child: PoolPlacement(
              viewport: v,
              at: place,
              balls: [
                for (final b in _session.balls)
                  if (b.id != poolCue) b,
              ],
              headOnly: _isBreak,
              words: PoolStrings.controls(l),
              onMoved: (at) {
                setState(() => _aim = _aim.withPlace(at));
                _syncTable();
              },
              onProblem: (p) => setState(() => _placeProblem = p),
            ),
          ),
      ],
    );
  }

  static const TextStyle _lineStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// What the last replayed shot did, and after a foul what follows and
  /// Why?.
  Widget _saidBlock(PoolShotLines lines) {
    final foul = lines.foul;
    final follows = [
      if (foul != null) foul,
      if (lines.consequence.isNotEmpty) lines.consequence,
    ].join(' ');
    final code = lines.foulCode;
    final why =
        widget.onWhy ??
        (String code) => unawaited(showPoolRules(context, openAt: code));
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(lines.said, key: PoolPlayScreen.saidKey, style: _lineStyle),
          if (follows.isNotEmpty)
            Semantics(
              key: PoolPlayScreen.foulKey,
              container: true,
              liveRegion: true,
              child: Text(follows, style: _lineStyle),
            ),
          if (code != null)
            Semantics(
              label: PoolStrings.whyLabel(l),
              button: true,
              excludeSemantics: true,
              child: TextButton(
                onPressed: () => why(code),
                style: TextButton.styleFrom(
                  foregroundColor: GameTheme.onGround,
                  minimumSize: const Size(48, 48),
                ),
                child: Text(PoolStrings.why(l)),
              ),
            ),
        ],
      ),
    );
  }

  /// A pocket called for the 8: the first time's explanation has done its
  /// work on this phone.
  void _call(int pocket) {
    setState(() => _aim = _aim.withCall(pocket));
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setBool(PoolPlayScreen.eightExplainedKey, true),
    );
  }

  // ---- The step controls (Spec §10): a whole shot by taps alone.

  /// The step controls stand in for the cue strip: the switch is on, or a
  /// screen reader is running.
  bool get _stepping =>
      ref.watch(poolStepControlsProvider) ||
      MediaQuery.accessibleNavigationOf(context);

  /// The balls I may hit: the 8 when I am on it, else my group's, else
  /// every object ball but the 8.
  List<int> _targets() {
    final session = _session;
    if (_onEight) return const [poolEight];
    final mine = session.groupOf(_viewer);
    if (mine != null) return session.ballsLeft(mine);
    return [
      for (final b in session.balls)
        if (b.id != poolCue && b.id != poolEight) b.id,
    ]..sort();
  }

  void _stepAim(PoolAim aim) => setState(() {
    _stepSaid = null;
    _aim = aim;
  });

  /// Aim at…: [ball] lined up for [pocket], or the line says why not. On
  /// the 8 the pocket is called too.
  bool _aimAt(int ball, int pocket) {
    const table = PoolTable.sevenFoot;
    final balls = _standing();
    final blocker = poolBlocker(balls, ball, pocket, table, place: _aim.place);
    final aimed =
        blocker == null
            ? poolAimAt(balls, ball, pocket, table, from: _aim)
            : null;
    if (aimed == null) {
      setState(
        () =>
            _stepSaid =
                blocker != null
                    ? PoolStrings.inTheWay(l, blocker)
                    : PoolStrings.cutTooThin(l),
      );
      return false;
    }
    _stepAim(aimed);
    if (_onEight && ball == poolEight) _call(pocket);
    return true;
  }

  /// The cue ball in hand put at [at], or the line says why it may not go.
  void _placeAt((int, int) at) {
    final problem = PoolTable.sevenFoot.placementProblem(at, [
      for (final b in _session.balls)
        if (b.id != poolCue) b,
    ], headOnly: _isBreak);
    setState(() {
      _stepSaid = null;
      _placeProblem = problem;
      if (problem == null) _aim = _aim.withPlace(at);
    });
    _syncTable();
  }

  /// 0 the head spot, 1 the centre, 2 the foot spot.
  void _placeSpot(int spot) {
    const table = PoolTable.sevenFoot;
    _placeAt(switch (spot) {
      0 => (0, table.headString),
      1 => (0, 0),
      _ => table.footSpot,
    });
  }

  /// One ball's width in [direction], from where the cue ball is held.
  void _nudgePlace(PoolNudge direction) {
    final (x, y) = _aim.place ?? poolHandStart;
    const step = PoolTable.ballDiameterU ~/ 1;
    _placeAt(switch (direction) {
      PoolNudge.left => (x - step, y),
      PoolNudge.right => (x + step, y),
      PoolNudge.up => (x, y + step),
      PoolNudge.down => (x, y - step),
    });
  }

  /// Shoot: at Medium when no power has been chosen.
  void _stepShoot() {
    if (!_aim.drawn) {
      _aim = _aim.withPull(PoolStepControls.defaultPower / 1000, 1);
    }
    unawaited(_release());
  }

  /// The first game's coach (Spec §8.5), five steps; none once the game is
  /// over, and none shown while the cue is drawn.
  List<GameCoachStep> _coachSteps(PoolSession session) {
    if (!session.isActive || _aim.drawn) return const [];
    return [
      GameCoachStep(
        text: PoolStrings.coachTable(l, 
          mine: session.isMyTurn(_viewer),
          name: widget.partnerName,
        ),
        target: _tableTarget,
      ),
      GameCoachStep(text: PoolStrings.coachAim(l), target: _tableTarget),
      GameCoachStep(text: PoolStrings.coachPull(l), target: _bandTarget),
      GameCoachStep(text: PoolStrings.coachSpin(l), target: _spinTarget),
      GameCoachStep(text: PoolStrings.coachBalls(l), target: _statusTarget),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final pending = ref.watch(poolPendingShotProvider(session.sessionId));
    final kept = _kept(pending);
    final lining = _lining;
    final preview = lining ? _previewOf(_standing()) : null;
    final problem = lining ? _problemOf(preview) : null;
    final line = _line(kept, problem);
    final awake = _awake;
    final mine = session.isMyTurn(_viewer);
    final replaying = _replaying;
    // Counted from the first frame: a queue about to start is counted too.
    final counted = replaying ?? (_queue.isEmpty ? null : _queue.first);
    final sentence =
        counted != null
            ? PoolStrings.replayCount(l, 
              mine: counted.userId == _viewer,
              name: widget.partnerName,
              index: replaying != null ? _index : _index + 1,
              total: _total,
            )
            : session.isActive
            ? PoolStrings.status(l, mine: mine, name: widget.partnerName)
            : '';
    final saidShot = _saidShot;
    return PoolScaffold(
      scrolls: false,
      onSettings:
          () => openGameSettings(
            context,
            definition: poolGame,
            onHowToPlay: replayCoach,
          ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The coach's bubble stays in the part above the band: the band
            // is never covered.
            Expanded(
              child: GameCoach(
                gameType: 'pool',
                steps: _coachSteps(session),
                replay: coachReplay,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KeyedSubtree(
                      key: _statusTarget,
                      child: PoolStatusRow(
                        key: PoolPlayScreen.statusKey,
                        sentence: sentence,
                        sentenceKey: PoolPlayScreen.sentenceKey,
                        sides: poolSidesOf(session, _viewer),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: KeyedSubtree(
                        key: _tableTarget,
                        // One spoken node: the step controls do by buttons
                        // what the table does by touch.
                        child: Semantics(
                          key: PoolPlayScreen.tableKey,
                          container: true,
                          excludeSemantics: true,
                          label: PoolStrings.tableSaid(l, 
                            session,
                            _viewer,
                            name: widget.partnerName,
                          ),
                          child: PoolTableView(
                            controller: _table,
                            headLit: lining && _inHand && _isBreak,
                            calledPocket: _onEight ? _aim.call : null,
                            onPocketTap: lining && _onEight ? _call : null,
                            overlay: Builder(
                              builder:
                                  (context) =>
                                      _overlay(context, preview, problem),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (saidShot != null) _saidBlock(_linesOf(saidShot)),
                    if (_replayRunning)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Semantics(
                          label: PoolStrings.skipLabel(l),
                          button: true,
                          excludeSemantics: true,
                          child: GameSecondaryButton(
                            key: PoolPlayScreen.skipKey,
                            label: PoolStrings.skip(l),
                            onTap: _skip,
                          ),
                        ),
                      ),
                    if (line != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          line,
                          key: PoolPlayScreen.lineKey,
                          style: _lineStyle,
                        ),
                      ),
                    if (kept != null) ...[
                      const SizedBox(height: 8),
                      GameSecondaryButton(
                        key: PoolPlayScreen.sendAgainKey,
                        label: PoolStrings.sendAgain(l),
                        onTap:
                            _gate.quiet || widget.leaving ? null : _sendAgain,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            KeyedSubtree(
              key: _bandTarget,
              child:
                  _stepping
                      ? KeyedSubtree(
                        key: _spinTarget,
                        child: PoolStepControls(
                          aim: _aim,
                          enabled: lining,
                          targets: _targets(),
                          inHand: _inHand,
                          onEight: _onEight,
                          onAim: _stepAim,
                          aimAt: _aimAt,
                          onShoot: awake ? _stepShoot : null,
                          onPlace: _placeSpot,
                          onNudgePlace: _nudgePlace,
                          onCall: _call,
                          reason: _reason(),
                        ),
                      )
                      : PoolCueStrip(
                        spinTarget: _spinTarget,
                        words: PoolStrings.controls(l),
                        spinA: _aim.spinA,
                        spinB: _aim.spinB,
                        enabled: awake,
                        reason: _reason(),
                        onPull:
                            (power) =>
                                setState(() => _aim = _aim.withPull(power, 1)),
                        onRelease: _release,
                        onCancel:
                            () => setState(() => _aim = _aim.withPull(0, 1)),
                        onRuler:
                            (degrees) =>
                                setState(() => _aim = _aim.turnedBy(degrees)),
                        onSpinTap: awake ? _spin : () {},
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
