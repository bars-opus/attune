import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const _r = poolBallRadius;
const _table = PoolTable.sevenFoot;

PoolShotInput _shot(
  (int, int)? place, {
  int ax = 0,
  int ay = 1,
  int power = 500,
  int a = 0,
  int b = 0,
}) => PoolShotInput(
  place: place,
  aimX: ax,
  aimY: ay,
  power: power,
  spinA: a,
  spinB: b,
);

void main() {
  test('a shot at nothing ends at rest with one track', () {
    final shot = poolSimulate(
      balls: const [],
      input: _shot((0, -9906), ax: 3, ay: 7, power: 400),
    );
    expect(shot.recording.tracks, hasLength(1));
    expect(shot.recording.tracks.single.ball, poolCue);
    final last = shot.recording.tracks.single.frames.last;
    expect(shot.ballsAfter, [PoolBallAt(0, last.x, last.y)]);
    expect(
      shot.recording.events.where((e) => e.kind == PoolEventKind.ballBall),
      isEmpty,
    );
    expect(shot.recording.durationMs, shot.steps * 2);
  });

  test('the first event of a straight shot is cue on object', () {
    // The cue ball's velocity is held through a step, so its speed at the
    // contact is the speed the probe saw at the end of the step before.
    final speeds = <double>[];
    final shot = poolSimulate(
      balls: const [PoolBallAt(3, 0, 0)],
      input: _shot((0, -6000), power: 450),
      probe: (t, bodies) {
        final c = bodies.firstWhere((b) => b.id == poolCue);
        speeds.add(math.sqrt(c.vx * c.vx + c.vy * c.vy));
      },
    );
    final first = shot.recording.events.first;
    expect(first.kind, PoolEventKind.ballBall);
    expect((first.a, first.b), (0, 3));
    // Contact at (ms − 1 … ms]: the probe before it ran at the step's start.
    final step = (first.tMs - 1) ~/ 2;
    expect(first.force, (32 * speeds[step]).round());
  });

  test('the same integers give the same bytes', () {
    final rnd = math.Random(41);
    final rack = _table.rack();
    for (var i = 0; i < 20; i++) {
      final input = _shot(
        (rnd.nextInt(16000) - 8000, -9906 - rnd.nextInt(8000)),
        ax: rnd.nextInt(2001) - 1000,
        ay: rnd.nextInt(1000) + 1,
        power: rnd.nextInt(1000) + 1,
        a: rnd.nextInt(601) - 300,
        b: rnd.nextInt(601) - 300,
      );
      final one = poolEncode(poolSimulate(balls: rack, input: input).recording);
      final two = poolEncode(poolSimulate(balls: rack, input: input).recording);
      expect(listEquals(one, two), isTrue, reason: 'input $i');
    }
  });

  test("the recording's end is the table after", () {
    final rack = _table.rack();
    final input = _shot(
      (1200, -12000),
      ax: -40,
      ay: 700,
      power: 900,
      a: 100,
      b: -200,
    );
    final shot = poolSimulate(balls: rack, input: input);
    final before = [const PoolBallAt(0, 1200, -12000), ...rack];
    expect(shot.recording.ballsAfter(before), shot.ballsAfter);
    final decoded = poolDecode(poolEncode(shot.recording));
    expect(decoded.ballsAfter(before), shot.ballsAfter);
  });

  test('place puts the cue ball there', () {
    final shot = poolSimulate(
      balls: _table.rack(),
      input: _shot((-3000, -11000), ax: 1, ay: 5),
    );
    final cue = shot.recording.tracks.firstWhere((t) => t.ball == poolCue);
    expect((cue.frames.first.x, cue.frames.first.y), (-3000, -11000));
    expect(cue.frames.first.tMs, 0);
  });

  test('without place the cue ball must be on the table', () {
    expect(
      () =>
          poolSimulate(balls: const [PoolBallAt(3, 0, 0)], input: _shot(null)),
      throwsArgumentError,
    );
    final shot = poolSimulate(
      balls: const [PoolBallAt(0, 0, -6000), PoolBallAt(3, 0, 0)],
      input: _shot(null),
    );
    expect(shot.recording.events.first.kind, PoolEventKind.ballBall);
  });

  group("the preview's ghost is where the full shot first touches", () {
    // A straight shot and a cut, each with the contact worked out on paper:
    // the cue ball slides straight until the first contact, so it touches
    // where its line meets the circle of radius 2R round the object ball.
    for (final (name, ax, ay) in [
      ('straight', 1500, 12000),
      ('cut', 1000, 12000),
    ]) {
      test(name, () {
        const balls = [PoolBallAt(5, 1500, 2000)];
        final input = _shot((0, -10000), ax: ax, ay: ay, power: 600);
        final preview = poolPreview(balls: balls, input: input);
        final shot = poolSimulate(balls: balls, input: input);
        final first = shot.recording.events.first;
        expect(first.kind, PoolEventKind.ballBall);
        expect(preview.firstBall, first.b);

        // The aim from the cue ball through the object ball's offset.
        final cx = 0.0, cy = -10000 * poolUnit;
        final ox = 1500 * poolUnit, oy = 2000 * poolUnit;
        final len = math.sqrt((ax * ax + ay * ay).toDouble());
        final dx = ax / len, dy = ay / len;
        // |c + d·s − o| = 2R, the nearer root.
        final px = cx - ox, py = cy - oy;
        final bh = px * dx + py * dy;
        final c = px * px + py * py - 4 * _r * _r;
        final s = -bh - math.sqrt(bh * bh - c);
        final gx = cx + dx * s, gy = cy + dy * s;
        final (ghostX, ghostY) = preview.ghost!;
        expect(ghostX, closeTo(gx, 1e-4));
        expect(ghostY, closeTo(gy, 1e-4));

        // The recorded keyframe at the event is the cue ball's true place at
        // that whole millisecond, at most 1 ms after the contact.
        final cue = shot.recording.tracks.firstWhere((t) => t.ball == 0);
        final kf = cue.frames.firstWhere((f) => f.tMs == first.tMs);
        final gap = math.sqrt(
          math.pow(kf.x * poolUnit - ghostX, 2) +
              math.pow(kf.y * poolUnit - ghostY, 2),
        );
        expect(gap, lessThanOrEqualTo(4.0 * 0.001 + 1e-4));
        expect(preview.cuePath.first, (0.0, -10000 / poolUnitsPerMetre));
        expect(preview.cuePath.last, preview.ghost);
        expect(preview.objectPath, isNotEmpty);
        expect(preview.cueAfter.first, preview.ghost);
      });
    }
  });

  test('the preview stops at the cue ball\'s second cushion', () {
    final preview = poolPreview(
      balls: const [],
      input: _shot((0, -9906), ax: 1, ay: 1, power: 900),
    );
    expect(preview.ghost, isNull);
    expect(preview.firstBall, isNull);
    // Start, two cushions, and points between.
    expect(preview.cuePath.length, greaterThanOrEqualTo(3));
  });

  test('the preview is cheap', () {
    final rnd = math.Random(99);
    final rack = _table.rack();
    var worstSteps = 0;
    var worstMs = 0;
    for (var i = 0; i < 50; i++) {
      final input = _shot(
        (0, -9906),
        // At the rack: aims that reach a ball (a miss runs to its second
        // cushion or to rest, which is Spec §8.2's stop, not a cost bound).
        ax: rnd.nextInt(1201) - 600,
        ay: 19812,
        power: 400 + rnd.nextInt(601),
        a: rnd.nextInt(401) - 200,
        b: rnd.nextInt(401) - 200,
      );
      final sw = Stopwatch()..start();
      final p = poolPreview(balls: rack, input: input);
      sw.stop();
      if (p.steps > worstSteps) worstSteps = p.steps;
      if (sw.elapsedMilliseconds > worstMs) worstMs = sw.elapsedMilliseconds;
      expect(p.steps, lessThanOrEqualTo(1000), reason: 'aim $i');
    }
    // ignore: avoid_print
    print('preview: worst $worstSteps steps, worst $worstMs ms');
  });
}
