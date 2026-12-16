// The lab (Spec §11): the real table, the real controls and the real
// replay, with a slider for every physics constant, the golden scenarios,
// a frame-time read-out and the Determinism check. Its own main()
// (pool_lab_main.dart); nothing in the app imports it. A tool for the
// owner and the builder, so its words are plain labels, not PoolStrings.
import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_scenarios.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/lab/pool_lab_expected.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_spin_picker.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// Runs one shot. The lab's default runs it on another isolate.
typedef PoolLabSimulate =
    Future<PoolShot> Function(
      List<PoolBallAt> balls,
      PoolShotInput input,
      PoolTable table,
      PoolPhysics physics,
    );

Future<PoolShot> _onIsolate(
  List<PoolBallAt> balls,
  PoolShotInput input,
  PoolTable table,
  PoolPhysics physics,
) => Isolate.run(
  () =>
      poolSimulate(balls: balls, input: input, table: table, physics: physics),
);

/// One slider: a constant of Spec §3.9, inside its range.
@immutable
class PoolLabTunable {
  const PoolLabTunable(this.name, this.min, this.max, this.get, this.set);

  final String name;
  final double min, max;
  final double Function(PoolPhysics) get;
  final PoolPhysics Function(PoolPhysics, double) set;
}

/// Spec §3.9's ranges. `vMin` and `eCushionFloor` have none written there;
/// theirs are the starting value ± about 40% and ± 0.10.
final List<PoolLabTunable> poolLabTunables = [
  PoolLabTunable(
    'muSlide',
    0.15,
    0.25,
    (p) => p.muSlide,
    (p, v) => p.copyWith(muSlide: v),
  ),
  PoolLabTunable(
    'muRoll',
    0.008,
    0.020,
    (p) => p.muRoll,
    (p, v) => p.copyWith(muRoll: v),
  ),
  PoolLabTunable(
    'spinDecel',
    8,
    14,
    (p) => p.spinDecel,
    (p, v) => p.copyWith(spinDecel: v),
  ),
  PoolLabTunable(
    'eBall',
    0.90,
    0.98,
    (p) => p.eBall,
    (p, v) => p.copyWith(eBall: v),
  ),
  PoolLabTunable(
    'muBall',
    0,
    0.08,
    (p) => p.muBall,
    (p, v) => p.copyWith(muBall: v),
  ),
  PoolLabTunable(
    'eCushion',
    0.75,
    0.90,
    (p) => p.eCushion,
    (p, v) => p.copyWith(eCushion: v),
  ),
  PoolLabTunable(
    'eCushionPerSpeed',
    0,
    0.05,
    (p) => p.eCushionPerSpeed,
    (p, v) => p.copyWith(eCushionPerSpeed: v),
  ),
  PoolLabTunable(
    'eCushionFloor',
    0.45,
    0.65,
    (p) => p.eCushionFloor,
    (p, v) => p.copyWith(eCushionFloor: v),
  ),
  PoolLabTunable(
    'muCushion',
    0.14,
    0.25,
    (p) => p.muCushion,
    (p, v) => p.copyWith(muCushion: v),
  ),
  PoolLabTunable(
    'jawScale',
    0.5,
    1.0,
    (p) => p.jawScale,
    (p, v) => p.copyWith(jawScale: v),
  ),
  PoolLabTunable(
    'squirt',
    0,
    0.06,
    (p) => p.squirt,
    (p, v) => p.copyWith(squirt: v),
  ),
  PoolLabTunable(
    'vMin',
    0.15,
    0.35,
    (p) => p.vMin,
    (p, v) => p.copyWith(vMin: v),
  ),
  PoolLabTunable('vMax', 6, 9, (p) => p.vMax, (p, v) => p.copyWith(vMax: v)),
];

/// [p] as the Dart literal to paste into `PoolPhysics.v1`: every constant.
String poolPhysicsLiteral(PoolPhysics p) {
  String n(double v) => v.toString();
  return 'PoolPhysics(\n'
      '  g: ${n(p.g)},\n'
      '  muSlide: ${n(p.muSlide)},\n'
      '  muRoll: ${n(p.muRoll)},\n'
      '  spinDecel: ${n(p.spinDecel)},\n'
      '  eBall: ${n(p.eBall)},\n'
      '  muBall: ${n(p.muBall)},\n'
      '  eCushion: ${n(p.eCushion)},\n'
      '  eCushionPerSpeed: ${n(p.eCushionPerSpeed)},\n'
      '  eCushionFloor: ${n(p.eCushionFloor)},\n'
      '  muCushion: ${n(p.muCushion)},\n'
      '  jawScale: ${n(p.jawScale)},\n'
      '  squirt: ${n(p.squirt)},\n'
      '  vMin: ${n(p.vMin)},\n'
      '  vMax: ${n(p.vMax)},\n'
      '  noseSin: ${n(p.noseSin)},\n'
      '  noseCos: ${n(p.noseCos)},\n'
      ')';
}

/// The Determinism check's answer.
@immutable
class PoolLabDeterminism {
  const PoolLabDeterminism(this.passed, this.text);
  final bool passed;
  final String text;
}

/// Where the cue ball goes back on after it was pocketed: the head spot.
const PoolBallAt _cueHome = PoolBallAt(poolCue, 0, -14000);

const _words = PoolControlWords(
  cue: 'Cue. Drag right to draw it back, let go to shoot.',
  ruler: 'Fine aim',
  spin: 'Spin',
  spinTitle: 'Spin',
  spinPad: 'The cue ball. Drag the dot to where the cue strikes it.',
  centre: 'Centre',
  cueBallInHand: 'The cue ball',
);

class PoolLabScreen extends StatefulWidget {
  const PoolLabScreen({this.simulate = _onIsolate, super.key});

  final PoolLabSimulate simulate;

  static const Key shootKey = ValueKey('lab-shoot');
  static const Key rackKey = ValueKey('lab-rack');
  static const Key clearKey = ValueKey('lab-clear');
  static const Key moveKey = ValueKey('lab-move');
  static const Key tuneKey = ValueKey('lab-tune');
  static const Key copyKey = ValueKey('lab-copy');
  static const Key determinismKey = ValueKey('lab-determinism');
  static Key scenarioKey(String name) => ValueKey('lab-scenario-$name');
  static Key sliderKey(String name) => ValueKey('lab-slider-$name');

  @override
  State<PoolLabScreen> createState() => PoolLabScreenState();
}

class PoolLabScreenState extends State<PoolLabScreen> {
  final PoolTableController table = PoolTableController();
  PoolPhysics physics = PoolPhysics.v1;
  PoolTable _table = PoolTable.sevenFoot;
  List<PoolBallAt> balls = [_cueHome, ...PoolTable.sevenFoot.rack()];
  PoolAim aim = const PoolAim(power: 0.5);

  /// A scenario's own input, shot as it is until the aim is touched.
  PoolShotInput? pendingInput;
  bool shooting = false;
  bool moving = false;
  Offset? _finger;
  int? _dragged;
  PoolLabDeterminism? determinism;

  // The worst frame of the last shot.
  double? _worstBuild, _worstRaster;
  bool _timing = false;

  @override
  void initState() {
    super.initState();
    table.show(balls);
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    table.dispose();
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!_timing) return;
    for (final t in timings) {
      final b = t.buildDuration.inMicroseconds / 1000;
      final r = t.rasterDuration.inMicroseconds / 1000;
      if (b > (_worstBuild ?? 0)) _worstBuild = b;
      if (r > (_worstRaster ?? 0)) _worstRaster = r;
    }
  }

  /// Forgets the read-out, so a picture of the lab does not hold this
  /// machine's frame times.
  @visibleForTesting
  void clearFrameTimes() => setState(() {
    _worstBuild = null;
    _worstRaster = null;
  });

  PoolBallAt? get _cue {
    for (final b in balls) {
      if (b.id == poolCue) return b;
    }
    return null;
  }

  void _setTable(List<PoolBallAt> next, {PoolTable t = PoolTable.sevenFoot}) {
    setState(() {
      _table = t;
      balls = next;
      pendingInput = null;
    });
    table.show(next);
  }

  /// Aims along (dx, dy) in table coordinates (for tests and pictures).
  void aimAt(double dx, double dy, {double? power, int? spinA, int? spinB}) {
    final d = (dx * dx + dy * dy);
    final l = d == 0 ? 1.0 : math.sqrt(d);
    setState(() {
      aim = PoolAim(
        dirX: dx / l,
        dirY: dy / l,
        power: power ?? aim.power,
        spinA: spinA ?? aim.spinA,
        spinB: spinB ?? aim.spinB,
      );
      pendingInput = null;
    });
  }

  void _scenario(PoolScenario s) {
    final place = s.input.place!;
    _setTable([
      PoolBallAt(poolCue, place.$1, place.$2),
      ...s.balls,
    ], t: s.table);
    final i = s.input;
    final l = math.sqrt((i.aimX * i.aimX + i.aimY * i.aimY).toDouble());
    setState(() {
      aim = PoolAim(
        dirX: i.aimX / l,
        dirY: i.aimY / l,
        power: i.power / 1000,
        spinA: i.spinA,
        spinB: i.spinB,
      );
      pendingInput = i;
    });
  }

  PoolShotInput? get _input {
    final p = pendingInput;
    if (p != null) {
      // A scenario puts its cue ball down with `place`; the lab holds it
      // among the balls, so the same shot without the place.
      return PoolShotInput(
        place: null,
        aimX: p.aimX,
        aimY: p.aimY,
        power: p.power,
        spinA: p.spinA,
        spinB: p.spinB,
      );
    }
    // Shoot with nothing pulled takes the shot at the lab's own power.
    final a = aim.drawn ? aim : aim.withPull(_buttonPower, 1);
    return a.toInput(needsPlace: false, needsCall: false);
  }

  /// The power Shoot uses when the cue is not drawn back.
  static const double _buttonPower = 0.5;

  Future<void> shoot() async {
    final input = _input;
    if (shooting || input == null || _cue == null) return;
    final before = balls;
    setState(() => shooting = true);
    final shot = await widget.simulate(before, input, _table, physics);
    if (!mounted) return;
    _worstBuild = null;
    _worstRaster = null;
    _timing = true;
    await table.play(before, shot.recording, power: input.power);
    _timing = false;
    if (!mounted) return;
    var after = shot.ballsAfter;
    if (!after.any((b) => b.id == poolCue)) {
      after = [_cueHome, ...after];
    }
    setState(() {
      shooting = false;
      balls = after;
      pendingInput = null;
      // The cue is let go: it no longer stands drawn back after the shot.
      aim = aim.withPull(0, 1);
    });
    table.show(after);
  }

  Future<void> checkDeterminism() async {
    setState(() => determinism = null);
    for (final entry in poolExpectedHashes.entries) {
      final s = poolScenarios.firstWhere((s) => s.name == entry.key);
      final shot = await widget.simulate(
        s.balls,
        s.input,
        s.table,
        PoolPhysics.v1,
      );
      final h = poolHash(poolEncode(shot.recording));
      if (h != entry.value) {
        if (mounted) {
          setState(
            () =>
                determinism = PoolLabDeterminism(
                  false,
                  'Differs first at ${entry.key}.',
                ),
          );
        }
        return;
      }
    }
    if (!mounted) return;
    setState(
      () =>
          determinism = PoolLabDeterminism(
            true,
            '✓ All ${poolExpectedHashes.length} recordings match.',
          ),
    );
  }

  Future<void> _spin() async {
    final (a, b) = await showPoolSpinPicker(
      context,
      a: aim.spinA,
      b: aim.spinB,
      words: _words,
    );
    if (!mounted) return;
    setState(() {
      aim = PoolAim(
        dirX: aim.dirX,
        dirY: aim.dirY,
        power: aim.power,
        spinA: a,
        spinB: b,
      );
      pendingInput = null;
    });
  }

  // Moving balls by hand.
  void _grab(PoolViewport v, Offset at) {
    int? best;
    var far = 28.0 * 28.0;
    for (final b in balls) {
      final d = (v.toScreenU(b.x, b.y) - at).distanceSquared;
      if (d < far) {
        far = d;
        best = b.id;
      }
    }
    _dragged = best;
  }

  void _drag(PoolViewport v, Offset at) {
    final id = _dragged;
    if (id == null) return;
    final (x, y) = v.toTable(at);
    final u = (
      (x * poolUnitsPerMetre).round(),
      (y * poolUnitsPerMetre).round(),
    );
    final others = [
      for (final b in balls)
        if (b.id != id) b,
    ];
    // placementProblem skips the cue ball, so test every other ball as if
    // it were one.
    final problem = _table.placementProblem(u, [
      for (final b in others) PoolBallAt(b.id == poolCue ? 99 : b.id, b.x, b.y),
    ], headOnly: false);
    if (problem != null) return;
    final next = [...others, PoolBallAt(id, u.$1, u.$2)]
      ..sort((a, b) => a.id.compareTo(b.id));
    setState(() {
      balls = next;
      pendingInput = null;
    });
    table.show(next);
  }

  Widget _overlay(BuildContext context) {
    final v = PoolTableView.viewportOf(context);
    final cue = _cue;
    if (v == null || cue == null || shooting) return const SizedBox.expand();
    if (moving) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (d) => _grab(v, d.localPosition),
        onPanUpdate: (d) => _drag(v, d.localPosition),
        onPanEnd: (_) => _dragged = null,
      );
    }
    final c = (cue.x / poolUnitsPerMetre, cue.y / poolUnitsPerMetre);
    final input =
        _input ??
        aim.withPull(1, 1).toInput(needsPlace: false, needsCall: false);
    final preview =
        input == null
            ? null
            : poolPreview(
              balls: balls,
              input: input,
              table: _table,
              physics: physics,
            );
    return Stack(
      children: [
        PoolAimOverlay(
          viewport: v,
          cue: c,
          aim: aim,
          preview: preview,
          lines: true,
          problem: null,
          finger: _finger,
        ),
        PoolAimSurface(
          viewport: v,
          cue: c,
          aim: aim,
          onAim:
              (a) => setState(() {
                aim = a;
                pendingInput = null;
              }),
          onFinger: (f) => setState(() => _finger = f),
        ),
      ],
    );
  }

  String get _frames {
    final b = _worstBuild, r = _worstRaster;
    if (b == null || r == null) return 'Worst frame of the last shot: —';
    return 'Worst frame of the last shot: build ${b.toStringAsFixed(1)} ms, '
        'raster ${r.toStringAsFixed(1)} ms';
  }

  Widget _drawer() {
    return Drawer(
      backgroundColor: GameTheme.raised,
      child: SafeArea(
        child: StatefulBuilder(
          builder: (context, redraw) {
            // Every slider built at once (13 of them): no lazy list.
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final t in poolLabTunables) ...[
                    Text('${t.name}: ${t.get(physics).toStringAsFixed(4)}'),
                    Slider(
                      key: PoolLabScreen.sliderKey(t.name),
                      min: t.min,
                      max: t.max,
                      value: t.get(physics).clamp(t.min, t.max),
                      onChanged: (v) {
                        setState(() => physics = t.set(physics, v));
                        redraw(() {});
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: PoolLabScreen.copyKey,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: GameTheme.onGround,
                      side: const BorderSide(color: GameTheme.mutedOnGround),
                    ),
                    onPressed:
                        () => Clipboard.setData(
                          ClipboardData(text: poolPhysicsLiteral(physics)),
                        ),
                    child: const Text('Copy values'), // i18n-ignore
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: GameTheme.onGround,
                    ),
                    onPressed: () {
                      setState(() => physics = PoolPhysics.v1);
                      redraw(() {});
                    },
                    child: const Text('Back to v1'), // i18n-ignore
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = determinism;
    return Theme(
      data: gameMaterialTheme(context, PoolLook.theme),
      child: Scaffold(
        backgroundColor: GameTheme.ground,
        appBar: AppBar(
          backgroundColor: GameTheme.ground,
          title: const Text('Pool lab'), // i18n-ignore
          actions: [
            Builder(
              builder:
                  (context) => IconButton(
                    key: PoolLabScreen.tuneKey,
                    tooltip: 'Constants', // i18n-ignore
                    icon: const Icon(Icons.tune),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
            ),
          ],
        ),
        endDrawer: _drawer(),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PoolTableView(
                  controller: table,
                  overlay: Builder(builder: _overlay),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: PoolCueStrip(
                  words: _words,
                  spinA: aim.spinA,
                  spinB: aim.spinB,
                  enabled: !shooting && !moving,
                  reason: shooting ? 'Shooting…' : 'Moving balls',
                  onPull:
                      (p) => setState(() {
                        aim = aim.withPull(p, 1);
                        pendingInput = null;
                      }),
                  onRelease: shoot,
                  onCancel: () {},
                  onRuler:
                      (deg) => setState(() {
                        aim = aim.turnedBy(deg);
                        pendingInput = null;
                      }),
                  onSpinTap: _spin,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    _button(
                      PoolLabScreen.shootKey,
                      'Shoot',
                      // Always enabled (shoot() ignores a tap mid-shot): a
                      // button disabled from inside its own onPressed and
                      // enabled again keeps its disabled colours (Flutter
                      // 3.29), which is how Shoot looked greyed after a shot.
                      shoot,
                    ),
                    _button(
                      PoolLabScreen.rackKey,
                      'Rack',
                      () =>
                          _setTable([_cueHome, ...PoolTable.sevenFoot.rack()]),
                    ),
                    _button(
                      PoolLabScreen.clearKey,
                      'Clear',
                      () => _setTable([_cueHome]),
                    ),
                    _button(
                      PoolLabScreen.moveKey,
                      moving ? 'Aim' : 'Move balls',
                      () => setState(() => moving = !moving),
                    ),
                    _button(
                      PoolLabScreen.determinismKey,
                      'Determinism check',
                      checkDeterminism,
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    for (final s in poolScenarios)
                      _button(
                        PoolLabScreen.scenarioKey(s.name),
                        s.name,
                        () => _scenario(s),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  d == null ? _frames : '$_frames\n${d.text}',
                  style: TextStyle(
                    color:
                        d == null || d.passed
                            ? GameTheme.mutedOnGround
                            : const Color(0xFFFF6B5E),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(Key key, String label, VoidCallback? onTap) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: OutlinedButton(
      key: key,
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: GameTheme.onGround,
        disabledForegroundColor: GameTheme.mutedOnGround.withValues(alpha: 0.5),
        side: const BorderSide(color: GameTheme.mutedOnGround),
      ),
      child: Text(label),
    ),
  );
}
