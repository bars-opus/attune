// Runs a golden scenario with a probe and measures what Spec §12 holds it
// to. Angles are measured here with atan2; the engine stays free of it.
import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_scenarios.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';

const _r = poolBallRadius;

/// One body's state at a step's end.
class PoolSnap {
  PoolSnap(PoolBody b)
    : id = b.id,
      x = b.x,
      y = b.y,
      vx = b.vx,
      vy = b.vy,
      wx = b.wx,
      wy = b.wy,
      onTable = b.onTable;

  final int id;
  final double x, y, vx, vy, wx, wy;
  final bool onTable;

  double get speed => math.sqrt(vx * vx + vy * vy);
  double get slip {
    final ux = vx - _r * wy, uy = vy + _r * wx;
    return math.sqrt(ux * ux + uy * uy);
  }

  /// Degrees from +y, positive to the right.
  double get heading => math.atan2(vx, vy) * 180 / math.pi;
}

class PoolRun {
  PoolRun(this.scenario, this.shot, this.snaps);

  final PoolScenario scenario;
  final PoolShot shot;

  /// snaps[k]: every body after k steps (snaps[0] after the strike). The
  /// velocity in snaps[k] is the one held through step k.
  final List<Map<int, PoolSnap>> snaps;

  List<PoolEvent> get events => shot.recording.events;

  /// The step a contact at event time [tMs] happened in.
  static int stepOf(int tMs) => tMs == 0 ? 0 : (tMs - 1) ~/ 2;

  PoolSnap last(int id) => snaps.last[id]!;
}

PoolRun runScenario(PoolScenario s) {
  final snaps = <Map<int, PoolSnap>>[];
  final shot = poolSimulate(
    balls: s.balls,
    input: s.input,
    table: s.table,
    probe:
        (t, bodies) => snaps.add({for (final b in bodies) b.id: PoolSnap(b)}),
  );
  return PoolRun(s, shot, snaps);
}

/// The numbers Spec §12 holds each scenario to, by name.
Map<String, double> measure(PoolRun run) {
  final name = run.scenario.name;
  final ev = run.events;
  final out = <String, double>{};
  PoolEvent? firstBallBall() {
    for (final e in ev) {
      if (e.kind == PoolEventKind.ballBall && e.a == poolCue) return e;
    }
    return null;
  }

  // The cue ball's heading once it rolls again after the first contact.
  double? rolledHeadingAfter(PoolEvent e) {
    for (var k = PoolRun.stepOf(e.tMs) + 1; k < run.snaps.length; k++) {
      final c = run.snaps[k][poolCue]!;
      if (c.speed > 0 && c.slip <= 1e-12) return c.heading;
    }
    return null;
  }

  out['seconds'] = run.shot.recording.durationMs / 1000;
  switch (name) {
    case 'slide_to_roll':
      for (var k = 1; k < run.snaps.length; k++) {
        final c = run.snaps[k][poolCue]!;
        if (c.slip <= 1e-12) {
          out['rolls at s'] = k * poolDt;
          out['at m/s'] = c.speed;
          break;
        }
      }
    case 'straight_in_soft' || 'straight_in_medium' || 'straight_in_full':
      final p = ev.where((e) => e.kind == PoolEventKind.pocketed && e.a == 3);
      out['object pocketed in'] = p.isEmpty ? -1 : p.first.b.toDouble();
    case 'stop_shot':
      // The contact point: the cue ball's centre at contact, 2R short of the
      // object ball along the line.
      final c = run.last(poolCue);
      out['ends from contact m'] = math.sqrt(
        c.x * c.x + (c.y - 1200 * poolUnit) * (c.y - 1200 * poolUnit),
      );
    case 'follow':
      out['past contact m'] = run.last(poolCue).y - 6000 * poolUnit;
    case 'draw':
      out['behind contact m'] = 6000 * poolUnit - run.last(poolCue).y;
    case 'half_ball_roll' || 'half_ball_stun':
      final e = firstBallBall()!;
      out['cue leaves deg'] = -(rolledHeadingAfter(e) ?? double.nan);
      final o = run.snaps[PoolRun.stepOf(e.tMs) + 1][3]!;
      out['object leaves deg'] = o.heading;
    case 'rail_square':
      final e = ev.firstWhere((e) => e.kind == PoolEventKind.cushion);
      final k = PoolRun.stepOf(e.tMs);
      final before = run.snaps[k][poolCue]!, after = run.snaps[k + 1][poolCue]!;
      out['in m/s'] = before.speed;
      out['back ratio'] = after.speed / before.speed;
    case 'bank_45' || 'bank_45_running' || 'bank_45_reverse':
      final e = ev.firstWhere((e) => e.kind == PoolEventKind.cushion);
      final k = PoolRun.stepOf(e.tMs);
      final before = run.snaps[k][poolCue]!, after = run.snaps[k + 1][poolCue]!;
      // The top rail: the normal is +y.
      out['rail'] = e.b.toDouble();
      out['in deg'] = math.atan2(before.vx.abs(), before.vy) * 180 / math.pi;
      out['out deg'] = math.atan2(after.vx.abs(), -after.vy) * 180 / math.pi;
    case 'side_pocket_thin':
      out['pocketed'] =
          ev.where((e) => e.kind == PoolEventKind.pocketed).length.toDouble();
      out['max y m'] = run.snaps.map((s) => s[poolCue]!.y).reduce(math.max);
    case 'jaw_rattle_firm' || 'jaw_rattle_soft':
      out['jaw hits'] =
          ev
              .where((e) => e.kind == PoolEventKind.cushion && e.b == 4)
              .length
              .toDouble();
      final p = ev.where((e) => e.kind == PoolEventKind.pocketed);
      out['pocketed in'] = p.isEmpty ? -1 : p.first.b.toDouble();
    case 'squirt':
      final s0 = run.snaps[0][poolCue]!, s1 = run.snaps[100][poolCue]!;
      out['path deg'] = math.atan2(s1.x - s0.x, s1.y - s0.y) * 180 / math.pi;
    case 'break':
      out['balls to a cushion'] =
          {
            for (final e in ev)
              if (e.kind == PoolEventKind.cushion && e.a != poolCue) e.a,
          }.length.toDouble();
      out['pocketed'] =
          ev.where((e) => e.kind == PoolEventKind.pocketed).length.toDouble();
      out['events'] = ev.length.toDouble();
      // How far the rack spread: object balls that ended (or dropped) more
      // than 10 cm from where they were racked.
      final start = {for (final b in run.scenario.balls) b.id: b};
      var moved = 0;
      for (final t in run.shot.recording.tracks) {
        final b = start[t.ball];
        if (b == null) continue;
        final f = t.frames.last;
        final dx = (f.x - b.x) * poolUnit, dy = (f.y - b.y) * poolUnit;
        if (math.sqrt(dx * dx + dy * dy) > 0.10) moved++;
      }
      out['balls moved 10 cm'] = moved.toDouble();
  }
  return out;
}

String describe(Map<String, double> m) =>
    m.entries.map((e) => '${e.key} ${_fmt(e.value)}').join(', ');

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(3);
