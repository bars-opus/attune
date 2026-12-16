// The shot loop and the aim preview (Spec §3.7, §8.2).
//
// A shot starts from integers only (the balls in u, the input), runs fixed
// steps of 2 ms until every ball is exactly still, and ends as integers
// again. Contacts are found in continuous time, so nothing tunnels.
import 'dart:math' show sqrt;

import 'package:flutter/foundation.dart' show immutable;

import 'pool_collisions.dart';
import 'pool_cushions.dart';
import 'pool_motion.dart';
import 'pool_recording.dart';
import 'pool_table.dart';
import 'pool_types.dart';

/// The fixed step: 2 ms (500 Hz).
const double poolDt = 0.002;
const int poolStepMs = 2;

/// 30 s of table time; never reached in practice.
const int poolMaxSteps = 15000;

/// Balls closer than this (surface to surface, 0.015 mm = 0.3 u) when a
/// ball-on-ball contact is resolved take the impact together with it (a
/// deviation from Spec §3.7's one-at-a-time, for the break: resolved one by
/// one, a near-touching rack acts as a Newton's cradle and stays put).
///
/// Measured on the fixed rack (rows 0.4 u apart, balls in a row 1 u apart):
/// at 7.5e-6 or below the break is dead again (2–4 of 15 balls move 10 cm);
/// from 1e-5 to 1.75e-5 it spreads (12–15 move, 0–2 drop, ~6 s, the cue
/// ball drawn back towards the head); at 2e-5 and above the whole rack is
/// one lump and 2–6 balls drop, with the cue ball loose on the table.
const double poolGroupGap = 1.5e-5;

/// At most this many contacts in one step; time still left is dropped.
const int poolMaxContactsPerStep = 64;

/// A simulated shot: its recording, the table after it, and its length in
/// steps.
@immutable
class PoolShot {
  const PoolShot(this.recording, this.ballsAfter, this.steps);

  final PoolRecording recording;
  final List<PoolBallAt> ballsAfter;
  final int steps;
}

/// What the aim line draws, in metres: the cue ball's path to its first
/// ball (or until its second cushion, or rest), the ghost ball where it
/// touches, the struck ball's first 0.30 m, and the cue ball's path for
/// 0.25 s after the contact. [steps] is what it cost.
@immutable
class PoolPreview {
  const PoolPreview({
    required this.cuePath,
    required this.ghost,
    required this.firstBall,
    required this.objectPath,
    required this.cueAfter,
    required this.steps,
  });

  final List<(double, double)> cuePath;
  final (double, double)? ghost;
  final int? firstBall;
  final List<(double, double)> objectPath;
  final List<(double, double)> cueAfter;
  final int steps;
}

/// Simulates one shot (Spec §3.7). [balls] is the table before the shot;
/// `input.place` adds the cue ball there, otherwise the cue ball must be
/// among [balls]. [probe] sees the bodies after the strike (t = 0) and after
/// every step.
PoolShot poolSimulate({
  required List<PoolBallAt> balls,
  required PoolShotInput input,
  PoolTable table = PoolTable.sevenFoot,
  PoolPhysics physics = PoolPhysics.v1,
  void Function(double t, List<PoolBody> bodies)? probe,
}) {
  final sim = _Sim(balls, input, table, physics, record: true);
  probe?.call(0, sim.bodies);
  while (sim.steps < poolMaxSteps && !sim.allAtRest) {
    sim.step();
    probe?.call(sim.steps * poolDt, sim.bodies);
  }
  return sim.finish();
}

/// The aim line for [input]: the same loop as [poolSimulate], stopped 0.25 s
/// after the cue ball's first ball contact, at its second cushion before
/// any ball, when it is pocketed, or at rest.
PoolPreview poolPreview({
  required List<PoolBallAt> balls,
  required PoolShotInput input,
  PoolTable table = PoolTable.sevenFoot,
  PoolPhysics physics = PoolPhysics.v1,
}) {
  final sim = _Sim(balls, input, table, physics, record: false);
  final cue = sim.bodies.firstWhere((b) => b.id == poolCue);
  final cuePath = <(double, double)>[(cue.x, cue.y)];
  final objectPath = <(double, double)>[];
  final cueAfter = <(double, double)>[];
  (double, double)? ghost;
  int? firstBall;
  PoolBody? object;
  var objectRun = 0.0;
  var contactStep = 0;
  var cushions = 0;
  var stop = false;

  sim.onContact = (kind, a, b) {
    if (ghost != null || stop) return;
    if (kind == PoolEventKind.ballBall &&
        (a.id == poolCue || b.id == poolCue)) {
      final other = a.id == poolCue ? b : a;
      ghost = (cue.x, cue.y);
      cuePath.add(ghost!);
      cueAfter.add(ghost!);
      firstBall = other.id;
      object = other;
      objectPath.add((other.x, other.y));
      contactStep = sim.steps;
    } else if (a.id == poolCue && kind == PoolEventKind.cushion) {
      cuePath.add((cue.x, cue.y));
      cushions++;
      if (cushions >= 2) stop = true;
    } else if (a.id == poolCue && kind == PoolEventKind.pocketed) {
      cuePath.add((cue.x, cue.y));
      stop = true;
    }
  };

  const afterSteps = 125; // 0.25 s
  while (!stop && sim.steps < poolMaxSteps && !sim.allAtRest) {
    sim.step();
    if (ghost == null) {
      if (!stop && sim.steps % 4 == 0) cuePath.add((cue.x, cue.y));
      continue;
    }
    if (cue.onTable) cueAfter.add((cue.x, cue.y));
    final o = object!;
    if (objectRun < 0.30 && o.onTable) {
      final (px, py) = objectPath.last;
      final dx = o.x - px, dy = o.y - py;
      final d = sqrt(dx * dx + dy * dy);
      if (d > 0) {
        if (objectRun + d >= 0.30) {
          final k = (0.30 - objectRun) / d;
          objectPath.add((px + dx * k, py + dy * k));
          objectRun = 0.30;
        } else {
          objectPath.add((o.x, o.y));
          objectRun += d;
        }
      }
    }
    if (sim.steps - contactStep >= afterSteps) stop = true;
  }
  if (ghost == null && !stop && cue.onTable) {
    final last = cuePath.last;
    if (last.$1 != cue.x || last.$2 != cue.y) cuePath.add((cue.x, cue.y));
  }
  return PoolPreview(
    cuePath: List.unmodifiable(cuePath),
    ghost: ghost,
    firstBall: firstBall,
    objectPath: List.unmodifiable(objectPath),
    cueAfter: List.unmodifiable(cueAfter),
    steps: sim.steps,
  );
}

int _force(double speed) {
  final f = (32 * speed).round();
  return f > 255 ? 255 : f;
}

/// The earliest contact found in a step.
class _Contact {
  _Contact.pair(this.t, this.a, PoolBody this.b) : edge = null;
  _Contact.edge(this.t, this.a, PoolEdgeHit this.edge) : b = null;

  final double t;
  final PoolBody a;
  final PoolBody? b;
  final PoolEdgeHit? edge;
}

class _Sim {
  _Sim(
    List<PoolBallAt> balls,
    PoolShotInput input,
    this.table,
    this.physics, {
    required this.record,
  }) {
    final atRest = <PoolBallAt>[
      for (final b in balls)
        if (b.id != poolCue || input.place == null) b,
    ];
    final place = input.place;
    if (place != null) atRest.add(PoolBallAt(poolCue, place.$1, place.$2));
    atRest.sort((a, b) => a.id.compareTo(b.id));
    if (!atRest.any((b) => b.id == poolCue)) {
      throw ArgumentError('the cue ball is neither placed nor on the table');
    }
    before = List.unmodifiable(atRest);
    for (final b in atRest) {
      bodies.add(
        PoolBody(b.id, b.x / poolUnitsPerMetre, b.y / poolUnitsPerMetre),
      );
      _last.add((b.x, b.y));
      _lastMs.add(-1);
      _dense.add(<PoolKeyframe>[]);
      _keep.add(<int>{});
    }
    poolStrike(bodies.firstWhere((b) => b.id == poolCue), input, physics);
  }

  final PoolTable table;
  final PoolPhysics physics;
  final bool record;
  late final List<PoolBallAt> before;

  /// In id order, always.
  final List<PoolBody> bodies = [];
  int steps = 0;

  /// Called after each contact is resolved (the preview listens).
  void Function(PoolEventKind kind, PoolBody a, PoolBody b)? onContact;

  final List<PoolEvent> _events = [];
  // Per body (same index as [bodies]): the rounded place at the last mark,
  // the ms of its last dense frame, its dense frames, the ms to keep.
  final List<(int, int)> _last = [];
  final List<int> _lastMs = [];
  final List<List<PoolKeyframe>> _dense = [];
  final List<Set<int>> _keep = [];

  bool get allAtRest {
    for (final b in bodies) {
      if (b.onTable && !poolAtRest(b)) return false;
    }
    return true;
  }

  static bool _moving(PoolBody b) => b.vx != 0 || b.vy != 0;

  /// One fixed step: contacts in time order (velocities held), then the
  /// cloth for the whole step.
  void step() {
    final baseMs = steps * poolStepMs;
    const half = poolDt / 2;
    var now = 0.0;
    var midDone = false;
    var contacts = 0;
    while (true) {
      final left = poolDt - now;
      final c = _earliest(left);
      final adv = c == null ? left : c.t;
      if (!midDone && now + adv >= half) {
        _mark(baseMs + 1, half - now);
        midDone = true;
      }
      for (final b in bodies) {
        if (b.onTable && _moving(b)) {
          b
            ..x += b.vx * adv
            ..y += b.vy * adv;
        }
      }
      now += adv;
      if (c == null) break;
      _resolve(c, baseMs + now * 1000);
      contacts++;
      if (contacts >= poolMaxContactsPerStep) break;
    }
    if (!midDone) _mark(baseMs + 1, 0);
    for (final b in bodies) {
      if (b.onTable && !poolAtRest(b)) poolCloth(b, physics, poolDt);
    }
    steps++;
    _mark(baseMs + poolStepMs, 0);
  }

  _Contact? _earliest(double left) {
    _Contact? best;
    var bestT = left;
    final n = bodies.length;
    for (var i = 0; i < n; i++) {
      final a = bodies[i];
      if (!a.onTable) continue;
      final am = _moving(a);
      for (var j = i + 1; j < n; j++) {
        final b = bodies[j];
        if (!b.onTable || (!am && !_moving(b))) continue;
        final t = poolBallToi(a, b, bestT);
        if (t == null || (best != null && t >= bestT)) continue;
        bestT = t;
        best = _Contact.pair(t, a, b);
      }
    }
    for (final a in bodies) {
      if (!a.onTable || !_moving(a)) continue;
      final h = poolEdgeToi(a, table, bestT);
      if (h == null || (best != null && h.t >= bestT)) continue;
      bestT = h.t;
      best = _Contact.edge(h.t, a, h);
    }
    return best;
  }

  void _resolve(_Contact c, double atMs) {
    // An event's time is the whole millisecond at or after it: the
    // keyframe there is the ball's true place, after the contact.
    final ms = _ceilMs(atMs);
    final a = c.a;
    final b = c.b;
    if (b != null) {
      final group = _touching(a, b);
      if (group.length == 1) {
        final closing = poolBallCollide(a, b, physics);
        _event(ms, PoolEventKind.ballBall, a.id, b.id, closing);
        _keepAt(a, ms);
        _keepAt(b, ms);
        onContact?.call(PoolEventKind.ballBall, a, b);
        return;
      }
      // Balls touching each other at this moment take the impact together.
      final closing = poolBallGroupCollide(group, physics);
      for (var k = 0; k < group.length; k++) {
        if (closing[k] <= 0) continue;
        final (p, q) = group[k];
        _event(ms, PoolEventKind.ballBall, p.id, q.id, closing[k]);
        _keepAt(p, ms);
        _keepAt(q, ms);
        onContact?.call(PoolEventKind.ballBall, p, q);
      }
      return;
    }
    final h = c.edge!;
    if (h.kind == PoolEdgeKind.pocket) {
      final speed = sqrt(a.vx * a.vx + a.vy * a.vy);
      _event(ms, PoolEventKind.pocketed, a.id, h.index, speed);
      if (record) _capture(a, ms);
      a
        ..onTable = false
        ..vx = 0
        ..vy = 0
        ..wx = 0
        ..wy = 0
        ..wz = 0;
      onContact?.call(PoolEventKind.pocketed, a, a);
      return;
    }
    final jaw = h.kind == PoolEdgeKind.jaw;
    final closing = poolCushionCollide(a, h.nx, h.ny, physics, jaw: jaw);
    _event(ms, PoolEventKind.cushion, a.id, jaw ? 4 : h.index, closing);
    _keepAt(a, ms);
    onContact?.call(PoolEventKind.cushion, a, a);
  }

  /// Every pair of balls on the table that touch, or all but touch (a gap
  /// of at most [poolGroupGap]), and are connected through touching balls
  /// to [a] and [b]; in id order. One pair is the ordinary contact.
  List<(PoolBody, PoolBody)> _touching(PoolBody a, PoolBody b) {
    const reach = 2 * poolBallRadius + poolGroupGap;
    bool near(PoolBody p, PoolBody q) {
      final dx = q.x - p.x, dy = q.y - p.y;
      return dx * dx + dy * dy <= reach * reach;
    }

    final inGroup = <PoolBody>{a, b};
    final queue = <PoolBody>[a, b];
    while (queue.isNotEmpty) {
      final p = queue.removeLast();
      for (final q in bodies) {
        if (!q.onTable || inGroup.contains(q)) continue;
        if (near(p, q)) {
          inGroup.add(q);
          queue.add(q);
        }
      }
    }
    if (inGroup.length == 2) return [(a, b)];
    final members = [
      for (final q in bodies)
        if (inGroup.contains(q)) q,
    ];
    return [
      for (var i = 0; i < members.length; i++)
        for (var j = i + 1; j < members.length; j++)
          if (near(members[i], members[j])) (members[i], members[j]),
    ];
  }

  static int _ceilMs(double ms) {
    final f = ms.floor();
    return ms > f ? f + 1 : f;
  }

  void _event(int ms, PoolEventKind kind, int a, int b, double speed) {
    if (!record) return;
    _events.add(PoolEvent(ms, kind, a, b, _force(speed)));
  }

  void _keepAt(PoolBody b, int ms) {
    if (record) _keep[bodies.indexOf(b)].add(ms);
  }

  /// A pocketed ball's track ends at its capture, at the event's ms.
  void _capture(PoolBody b, int ms) {
    final i = bodies.indexOf(b);
    final dense = _dense[i];
    while (dense.isNotEmpty && dense.last.tMs >= ms) {
      dense.removeLast();
    }
    final at = _round(b.x, b.y);
    if (dense.isEmpty || _lastMs[i] < ms - 1) {
      // It had not moved since its last frame: hold it there until now.
      final (lx, ly) = _last[i];
      if (dense.isEmpty || dense.last.tMs < ms - 1) {
        dense.add(PoolKeyframe(ms - 1, lx, ly));
      }
    }
    dense.add(PoolKeyframe(ms, at.$1, at.$2));
    _lastMs[i] = ms;
  }

  static (int, int) _round(double x, double y) => (
    (x * poolUnitsPerMetre).round(),
    (y * poolUnitsPerMetre).round(),
  );

  /// The dense frames at a whole millisecond: every ball on the table whose
  /// rounded place changed since the last mark, with the frame before it if
  /// it had been still. [ahead] seconds of travel are added (a mark inside
  /// a step, before the time has been advanced to it).
  void _mark(int ms, double ahead) {
    if (!record) return;
    for (var i = 0; i < bodies.length; i++) {
      final b = bodies[i];
      if (!b.onTable) continue;
      final at = _round(b.x + b.vx * ahead, b.y + b.vy * ahead);
      final last = _last[i];
      if (at == last) continue;
      if (_lastMs[i] != ms - 1) {
        _dense[i].add(PoolKeyframe(ms - 1, last.$1, last.$2));
      }
      _dense[i].add(PoolKeyframe(ms, at.$1, at.$2));
      _lastMs[i] = ms;
      _last[i] = at;
    }
  }

  PoolShot finish() {
    final after = <PoolBallAt>[];
    final tracks = <PoolTrack>[];
    for (var i = 0; i < bodies.length; i++) {
      final b = bodies[i];
      final dense = _dense[i];
      if (b.onTable) {
        final (x, y) = _round(b.x, b.y);
        after.add(PoolBallAt(b.id, x, y));
        // The final position is the last keyframe (it always is: every
        // change of the rounded place is a frame, and the shot ends on a
        // mark).
        if (dense.isNotEmpty && (dense.last.x != x || dense.last.y != y)) {
          dense.add(PoolKeyframe(steps * poolStepMs, x, y));
        }
      }
      if (dense.isEmpty) continue;
      tracks.add(
        PoolTrack(b.id, List.unmodifiable(poolReduce(dense, _keep[i]))),
      );
    }
    final recording = PoolRecording(
      durationMs: steps * poolStepMs,
      events: List.unmodifiable(_events),
      tracks: List.unmodifiable(tracks),
    );
    return PoolShot(recording, List.unmodifiable(after), steps);
  }
}
