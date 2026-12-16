import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pool_ball_painter.dart';
import 'pool_feel.dart';
import 'pool_table_painter.dart';
import 'pool_viewport.dart';

/// Shows the balls at rest, or plays a recording through the shared
/// sampler ([PoolReplay]) at real speed (Spec §4, §8.3). Both phones draw a
/// shot this way; nothing is simulated here.
class PoolTableController extends ChangeNotifier {
  List<PoolBallView> _views = const [];
  PoolReplay? _replay;
  Completer<void>? _done;
  double _t = -1;
  bool _playing = false;
  bool _disposed = false;

  /// Reduce Motion, as the mounted view last read it.
  bool _reduced = false;

  /// While a Reduce Motion cross-fade runs: the table before, and how far
  /// the fade has gone (0…1).
  List<PoolBallView>? _fadeFrom;
  double _fade = 1;

  final StreamController<PoolEvent> _events =
      StreamController<PoolEvent>.broadcast();

  /// The stroke's power (1…1000) of the shot playing or last played, for
  /// the strike's sound and haptic.
  int power = 0;

  bool get playing => _playing;

  /// Every ball as it is drawn now, in metres.
  List<PoolBallView> get views => _views;

  /// Each of a shot's events once, as its time is passed. Under Reduce
  /// Motion only the first event and the pocketed balls.
  Stream<PoolEvent> get events => _events.stream;

  /// The balls at rest, no motion. Ends a shot that is playing.
  void show(List<PoolBallAt> balls) {
    if (_playing) _finish();
    _views = _at(balls);
    notifyListeners();
  }

  /// Plays [recording] from the table [before]. Completes when the last
  /// ball has stopped (and sunk), or on [skip]. A play while one runs skips
  /// that one first.
  Future<void> play(
    List<PoolBallAt> before,
    PoolRecording recording, {
    int power = 0,
  }) {
    if (_playing) skip();
    final replay = PoolReplay(before, recording);
    this.power = power;
    final done = _done = Completer<void>();
    _replay = replay;
    _playing = true;
    if (_reduced) {
      _fadeFrom = replay.at(0);
      _fade = 0;
      _views = _at(replay.after);
      final first = recording.events.isEmpty ? null : recording.events.first;
      if (first != null) _events.add(first);
      for (final e in recording.events) {
        if (e.kind == PoolEventKind.pocketed && !identical(e, first)) {
          _events.add(e);
        }
      }
    } else {
      _t = -1;
      _views = replay.at(0);
    }
    notifyListeners();
    return done.future;
  }

  /// Ends the shot now: the table after, no more events.
  void skip() {
    if (_playing) _finish();
  }

  /// Called by the view's ticker with the time since the shot started.
  void _advance(double ms) {
    final replay = _replay;
    if (_disposed || !_playing || replay == null) return;
    if (_fadeFrom != null) {
      _fade = (ms / _fadeMs).clamp(0.0, 1.0);
      if (_fade >= 1) {
        _finish();
      } else {
        notifyListeners();
      }
      return;
    }
    final from = _t;
    _t = ms;
    for (final e in replay.eventsIn(from, ms)) {
      _events.add(e);
    }
    if (ms >= replay.durationMs) {
      _finish();
      return;
    }
    _views = replay.at(ms);
    notifyListeners();
  }

  void _finish() {
    final replay = _replay;
    if (replay != null) _views = _at(replay.after);
    _replay = null;
    _fadeFrom = null;
    _fade = 1;
    _playing = false;
    final done = _done;
    _done = null;
    notifyListeners();
    if (done != null && !done.isCompleted) done.complete();
  }

  static List<PoolBallView> _at(List<PoolBallAt> balls) => [
    for (final b in [...balls]..sort((a, b) => a.id.compareTo(b.id)))
      PoolBallView(b.id, b.x / poolUnitsPerMetre, b.y / poolUnitsPerMetre, 0),
  ];

  @override
  void dispose() {
    _disposed = true;
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete();
    _events.close();
    super.dispose();
  }
}

/// Reduce Motion's cross-fade from the table before to the table after.
const double _fadeMs = 200;

/// The rack's triangle lifting off, once per opening of a new game.
const Duration _entrance = Duration(milliseconds: 600);

/// The table that plays a recording: the still table in its own layer, the
/// balls in a second one that repaints from [controller], and [overlay]
/// (the aim, the placement) on top.
class PoolTableView extends StatefulWidget {
  const PoolTableView({
    required this.controller,
    this.overlay,
    this.headLit = false,
    this.calledPocket,
    this.onPocketTap,
    this.entrance = false,
    super.key,
  });

  final PoolTableController controller;

  /// Drawn over the table; it can read the viewport with
  /// [PoolTableView.viewportOf].
  final Widget? overlay;
  final bool headLit;
  final int? calledPocket;

  /// Given while a pocket is to be called for the 8: every pocket is a tap
  /// target (48 dp at least) and pulses (a steady ring under Reduce Motion).
  final ValueChanged<int>? onPocketTap;

  /// Runs the rack's entrance once, when the view first opens.
  final bool entrance;

  static const Key tableLayerKey = ValueKey('pool-table-layer');
  static const Key ballLayerKey = ValueKey('pool-ball-layer');
  static const Key entranceKey = ValueKey('pool-entrance');

  /// The viewport of the nearest table, for the overlay.
  static PoolViewport? viewportOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ViewportScope>()?.viewport;

  @override
  State<PoolTableView> createState() => PoolTableViewState();
}

class PoolTableViewState extends State<PoolTableView>
    with TickerProviderStateMixin {
  AppLocalizations get l => AppLocalizations.of(context)!;

  late final Ticker _ticker;
  AnimationController? _entranceRun;
  AnimationController? _pulse;
  bool _entranceDone = false;

  /// Each ball's turn, kept while the view is mounted (orientation is
  /// cosmetic and lives on this phone only).
  final Map<int, Float64List> _turns = {};
  final Map<int, (double, double)> _last = {};

  /// The shot's sounds and haptics (Task 27): the strike as a play starts,
  /// then each of its events. None without a ProviderScope above.
  PoolFeel? _feel;
  StreamSubscription<PoolEvent>? _heard;
  bool _wasPlaying = false;
  bool _cueTouched = false;

  /// A ball's turn (world from ball, row-major).
  Float64List turnOf(int id) => _turns[id] ??= _identity();

  static Float64List _identity() =>
      Float64List.fromList(const [1, 0, 0, 0, 1, 0, 0, 0, 1]);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    widget.controller.addListener(_onController);
    _heard = widget.controller.events.listen(_onEvent);
  }

  void _onEvent(PoolEvent e) {
    final first =
        !_cueTouched && e.kind == PoolEventKind.ballBall && e.a == poolCue;
    if (first) _cueTouched = true;
    _feel?.event(e, cueFirstContact: first);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = reduceMotionOf(context);
    widget.controller._reduced = reduce;
    if (_feel == null &&
        context
                .getElementForInheritedWidgetOfExactType<
                  UncontrolledProviderScope
                >() !=
            null) {
      _feel = PoolFeel(
        ProviderScope.containerOf(
          context,
          listen: false,
        ).read(gameFeedbackProvider),
      );
    }
    if (!_entranceDone) {
      _entranceDone = true;
      if (widget.entrance && !reduce) {
        _entranceRun =
            AnimationController(vsync: this, duration: _entrance)
              ..addStatusListener((s) {
                if (s == AnimationStatus.completed && mounted) setState(() {});
              })
              ..forward();
      }
    }
    _syncPulse(reduce);
  }

  @override
  void didUpdateWidget(PoolTableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onController);
      widget.controller.addListener(_onController);
      unawaited(_heard?.cancel());
      _heard = widget.controller.events.listen(_onEvent);
      widget.controller._reduced = reduceMotionOf(context);
    }
    _syncPulse(reduceMotionOf(context));
  }

  void _syncPulse(bool reduce) {
    final want = widget.onPocketTap != null && !reduce;
    if (want && _pulse == null) {
      _pulse = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
      )..repeat(reverse: true);
    } else if (!want && _pulse != null) {
      _pulse!.dispose();
      _pulse = null;
    }
  }

  void _onController() {
    final c = widget.controller;
    if (c.playing && !_wasPlaying) {
      _cueTouched = false;
      _feel?.strike(c.power / 1000);
    }
    _wasPlaying = c.playing;
    if (c.playing && !_ticker.isActive) _ticker.start();
    if (!c.playing && _ticker.isActive) _ticker.stop();
    // Roll each ball by the way it moved since the last frame. A jump (a
    // new table, a skip, the fade) only moves the mark.
    final rolling = c.playing && c._fadeFrom == null;
    for (final v in c.views) {
      final last = _last[v.id];
      if (rolling && last != null) {
        final dx = v.x - last.$1, dy = v.y - last.$2;
        if (dx * dx + dy * dy < 0.25) {
          _turns[v.id] = poolRolled(turnOf(v.id), dx, dy);
        }
      }
      _last[v.id] = (v.x, v.y);
    }
  }

  void _onTick(Duration elapsed) {
    widget.controller._advance(elapsed.inMicroseconds / 1000);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    unawaited(_heard?.cancel());
    _ticker.dispose();
    _entranceRun?.dispose();
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotionOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final viewport = PoolViewport(size, PoolTable.sevenFoot);
        final entrance = _entranceRun;
        Widget table(double pulse) => RepaintBoundary(
          key: PoolTableView.tableLayerKey,
          child: CustomPaint(
            size: size,
            painter: PoolTablePainter(
              viewport,
              headLit: widget.headLit,
              calledPocket: widget.calledPocket,
              pulse: pulse,
            ),
          ),
        );
        final pulse = _pulse;
        return _ViewportScope(
          viewport: viewport,
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              children: [
                if (widget.onPocketTap == null)
                  table(0)
                else if (pulse == null || reduce)
                  table(1)
                else
                  AnimatedBuilder(
                    animation: pulse,
                    builder: (context, _) => table(0.25 + 0.75 * pulse.value),
                  ),
                RepaintBoundary(
                  key: PoolTableView.ballLayerKey,
                  child: CustomPaint(
                    size: size,
                    painter: _BallsPainter(widget.controller, viewport, this),
                  ),
                ),
                if (entrance != null && !entrance.isCompleted)
                  IgnorePointer(
                    child: CustomPaint(
                      key: PoolTableView.entranceKey,
                      size: size,
                      painter: _RackPainter(viewport, entrance),
                    ),
                  ),
                if (widget.overlay != null)
                  Positioned.fill(child: widget.overlay!),
                if (widget.onPocketTap != null)
                  for (var p = 0; p < viewport.table.pockets.length; p++)
                    Positioned.fromRect(
                      rect: viewport.pocketTarget(p),
                      child: GestureDetector(
                        key: ValueKey('pool-pocket-$p'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onPocketTap?.call(p),
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ViewportScope extends InheritedWidget {
  const _ViewportScope({required this.viewport, required super.child});

  final PoolViewport viewport;

  @override
  bool updateShouldNotify(_ViewportScope old) => old.viewport != viewport;
}

/// The balls, repainted from the controller.
class _BallsPainter extends CustomPainter {
  _BallsPainter(this.controller, this.viewport, this.view)
    : super(repaint: controller);

  final PoolTableController controller;
  final PoolViewport viewport;
  final PoolTableViewState view;

  @override
  void paint(Canvas canvas, Size size) {
    final from = controller._fadeFrom;
    if (from != null) {
      final k = controller._fade;
      _layer(canvas, size, from, 1 - k);
      _layer(canvas, size, controller.views, k);
      return;
    }
    _draw(canvas, controller.views);
  }

  void _layer(Canvas canvas, Size size, List<PoolBallView> balls, double a) {
    if (a <= 0) return;
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = ui.Color.fromRGBO(0, 0, 0, a),
    );
    _draw(canvas, balls);
    canvas.restore();
  }

  void _draw(Canvas canvas, List<PoolBallView> balls) {
    final r = viewport.ballRadius;
    for (final b in balls) {
      paintPoolBall(
        canvas,
        viewport.toScreen(b.x, b.y),
        r,
        b.id,
        turn: view.turnOf(b.id),
        sunk: b.sunk,
      );
    }
  }

  @override
  bool shouldRepaint(_BallsPainter old) =>
      old.viewport != viewport || old.controller != controller;
}

/// The rack's wooden triangle, lifting off the balls and fading.
class _RackPainter extends CustomPainter {
  _RackPainter(this.viewport, this.lift) : super(repaint: lift);

  final PoolViewport viewport;
  final Animation<double> lift;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeIn.transform(lift.value);
    final v = viewport;
    final foot = v.table.footSpot;
    const pad = 900.0; // u outside the outer balls' centres
    final apex = v.toScreen(
      foot.$1 / poolUnitsPerMetre,
      (foot.$2 - pad) / poolUnitsPerMetre,
    );
    final backY =
        (foot.$2 + 4 * PoolTable.rackRowPitch + pad * 0.6) / poolUnitsPerMetre;
    final half = (2 * PoolTable.rackBallPitch + pad * 1.1) / poolUnitsPerMetre;
    final left = v.toScreen(-half, backY);
    final right = v.toScreen(half, backY);
    final centre = Offset(
      (apex.dx + left.dx + right.dx) / 3,
      (apex.dy + left.dy + right.dy) / 3,
    );
    canvas.save();
    // Up off the cloth: a little larger, a little higher, then gone.
    canvas.translate(centre.dx, centre.dy - t * 0.04 * v.scale);
    canvas.scale(1 + 0.12 * t);
    canvas.translate(-centre.dx, -centre.dy);
    final path =
        Path()
          ..moveTo(apex.dx, apex.dy)
          ..lineTo(left.dx, left.dy)
          ..lineTo(right.dx, right.dy)
          ..close();
    final width = (0.014 * v.scale).clamp(2.0, 8.0);
    canvas.drawPath(
      path.shift(Offset(0, width * (0.4 + 1.5 * t))),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = ui.Color.fromRGBO(0, 0, 0, 0.35 * (1 - t)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = PoolLook.railBevel.withValues(alpha: 1 - t),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RackPainter old) => old.viewport != viewport;
}
