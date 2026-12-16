import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_motion.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

const _r = poolBallRadius;
const _table = PoolTable.sevenFoot;

/// A shot with what it started from.
class _Case {
  _Case(this.balls, this.input);
  final List<PoolBallAt> balls;
  final PoolShotInput input;
}

/// Spec §12's properties on 200 seeded random shots from random legal
/// tables: the rack broken at full power, then 0–5 balls taken away.
void main() {
  final rnd = math.Random(20261216);
  int between(int lo, int hi) => lo + rnd.nextInt(hi - lo + 1);

  // Ten different breaks (the cue ball put down at ten places behind the
  // head string), each a random legal table.
  final broken = <List<PoolBallAt>>[];
  for (var i = 0; i < 10; i++) {
    final place = (between(-8000, 8000), between(-18000, -9906));
    final shot = poolSimulate(
      balls: _table.rack(),
      input: PoolShotInput(
        place: place,
        aimX: -place.$1 + between(-300, 300),
        aimY: 9906 - place.$2,
        power: 1000,
        spinA: 0,
        spinB: 0,
      ),
    );
    broken.add(shot.ballsAfter);
  }

  final cases = <_Case>[];
  while (cases.length < 200) {
    final table = [...broken[rnd.nextInt(broken.length)]];
    for (var k = between(0, 5); k > 0 && table.length > 1; k--) {
      final i = rnd.nextInt(table.length);
      if (table[i].id != poolCue) table.removeAt(i);
    }
    final others = table.where((b) => b.id != poolCue).toList();
    (int, int)? place;
    for (var tries = 0; tries < 200; tries++) {
      final at = (between(-9300, 9300), between(-19200, 19200));
      if (_table.placementProblem(at, others, headOnly: false) == null) {
        place = at;
        break;
      }
    }
    if (place == null) continue;
    int a, b;
    do {
      a = between(-500, 500);
      b = between(-500, 500);
    } while (a * a + b * b > 250000);
    cases.add(
      _Case(
        others,
        PoolShotInput(
          place: place,
          aimX: between(-1000, 1000),
          aimY: between(-1000, 1000) | 1,
          power: between(1, 1000),
          spinA: a,
          spinB: b,
        ),
      ),
    );
  }

  double energy(List<PoolBody> bodies) {
    var e = 0.0;
    for (final b in bodies) {
      if (b.onTable) e += poolEnergy(b);
    }
    return e;
  }

  /// Checks every step of [c]: energy never rises; no pair closer than 2R
  /// (or than they started, a rounded table may start 0.7 u short); no ball
  /// outside the cushions except in a pocket's mouth.
  PoolShot run(_Case c) {
    var last = double.infinity;
    Map<(int, int), double>? start;
    return poolSimulate(
      balls: c.balls,
      input: c.input,
      probe: (t, bodies) {
        final e = energy(bodies);
        expect(e, lessThanOrEqualTo(last + 1e-12), reason: 'energy at $t');
        last = e;
        final on = bodies.where((b) => b.onTable).toList();
        final first = start == null;
        start ??= {};
        for (var i = 0; i < on.length; i++) {
          final a = on[i];
          for (var j = i + 1; j < on.length; j++) {
            final b = on[j];
            final dx = a.x - b.x, dy = a.y - b.y;
            final d = math.sqrt(dx * dx + dy * dy);
            if (first) start![(a.id, b.id)] = d;
            final floor = math.min(2 * _r, start![(a.id, b.id)] ?? 2 * _r);
            expect(
              d,
              greaterThanOrEqualTo(floor - 1e-9),
              reason: 'balls ${a.id} and ${b.id} at $t',
            );
          }
          final inside =
              a.x.abs() <= _table.halfWidth * poolUnit - _r + poolUnit &&
              a.y.abs() <= _table.halfLength * poolUnit - _r + poolUnit;
          if (!inside) {
            final nearPocket = _table.pockets.any((p) {
              final dx = a.x - p.capture.$1 * poolUnit;
              final dy = a.y - p.capture.$2 * poolUnit;
              return math.sqrt(dx * dx + dy * dy) <
                  p.captureRadius * poolUnit + 2 * _r;
            });
            expect(nearPocket, isTrue, reason: 'ball ${a.id} off at $t');
          }
        }
      },
    );
  }

  test('energy never rises, no two balls overlap, nothing leaves the table; '
      'every shot ends in under 30 s; every recording is within its limits; '
      'rounded tables are still legal', () {
    var longest = 0;
    var mostEvents = 0;
    var largest = 0;
    for (var i = 0; i < cases.length; i++) {
      final c = cases[i];
      final shot = run(c);
      final rec = shot.recording;
      expect(rec.durationMs, lessThan(30000), reason: 'case $i');
      if (rec.durationMs > longest) longest = rec.durationMs;
      if (rec.events.length > mostEvents) mostEvents = rec.events.length;
      final bytes = poolEncode(rec);
      if (bytes.length > largest) largest = bytes.length;
      expect(poolDecode(bytes), rec, reason: 'case $i');

      final after = shot.ballsAfter;
      for (var a = 0; a < after.length; a++) {
        for (final p in _table.pockets) {
          final dx = (after[a].x - p.capture.$1).toDouble();
          final dy = (after[a].y - p.capture.$2).toDouble();
          expect(
            dx * dx + dy * dy,
            greaterThanOrEqualTo(p.captureRadius * p.captureRadius),
            reason: 'case $i ball ${after[a].id} in pocket ${p.id}',
          );
        }
        for (var b = a + 1; b < after.length; b++) {
          final dx = (after[a].x - after[b].x).toDouble();
          final dy = (after[a].y - after[b].y).toDouble();
          expect(
            math.sqrt(dx * dx + dy * dy),
            greaterThanOrEqualTo(1141),
            reason: 'case $i balls ${after[a].id}/${after[b].id}',
          );
        }
      }
    }
    // ignore: avoid_print
    print(
      'properties: longest ${longest / 1000} s, most events $mostEvents, '
      'largest recording $largest bytes',
    );
  });

  test('nothing tunnels at full power', () {
    // 5 mm from the top rail, square at it.
    final rail = run(
      _Case(
        const [],
        PoolShotInput(
          place: (0, 19812 - 11430 ~/ 20 - 100),
          aimX: 0,
          aimY: 1,
          power: 1000,
          spinA: 0,
          spinB: 0,
        ),
      ),
    );
    expect(rail.recording.events.first.kind, PoolEventKind.cushion);
    // 1 mm from another ball, at its centre.
    final ball = run(
      _Case(
        const [PoolBallAt(4, 0, 0)],
        const PoolShotInput(
          place: (0, -1143 - 20),
          aimX: 0,
          aimY: 1,
          power: 1000,
          spinA: 0,
          spinB: 0,
        ),
      ),
    );
    final first = ball.recording.events.first;
    expect((first.kind, first.a, first.b), (PoolEventKind.ballBall, 0, 4));
  });

  test('a break is quick to compute', () {
    var total = 0;
    var steps = 0;
    var bytes = 0;
    for (var i = 0; i < 20; i++) {
      final sw = Stopwatch()..start();
      final shot = poolSimulate(
        balls: _table.rack(),
        input: PoolShotInput(
          place: (i * 300 - 3000, -9906),
          aimX: -(i * 300 - 3000),
          aimY: 19812,
          power: 1000,
          spinA: 0,
          spinB: 0,
        ),
      );
      sw.stop();
      total += sw.elapsedMicroseconds;
      expect(shot.steps, lessThanOrEqualTo(15000));
      final n = poolEncode(shot.recording).length;
      expect(n, lessThanOrEqualTo(4096));
      if (shot.steps > steps) steps = shot.steps;
      if (n > bytes) bytes = n;
    }
    // ignore: avoid_print
    print(
      'break: mean ${(total / 20 / 1000).toStringAsFixed(1)} ms, '
      'most steps $steps, largest $bytes bytes',
    );
  });
}
