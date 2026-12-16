import 'dart:math' as math;

import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

double _angle(PoolAim a) => math.atan2(a.dirY, a.dirX) * 180 / math.pi;

double _norm(double deg) {
  var d = deg % 360;
  if (d > 180) d -= 360;
  if (d <= -180) d += 360;
  return d;
}

void main() {
  const table = PoolTable.sevenFoot;

  group('turning', () {
    test('the aim follows the finger around the cue ball', () {
      const cue = (0.1, -0.5);
      for (final (fx, fy) in [
        (0.4, 0.2),
        (-0.3, -0.9),
        (0.1, 0.9),
        (0.6, -0.5),
      ]) {
        final aim = const PoolAim().turnedTo(cue, (fx, fy));
        final dx = fx - cue.$1, dy = fy - cue.$2;
        final d = math.sqrt(dx * dx + dy * dy);
        expect(aim.dirX, closeTo(dx / d, 1e-12));
        expect(aim.dirY, closeTo(dy / d, 1e-12));
      }
    });

    test('a finger on the cue ball changes nothing', () {
      final before = const PoolAim().turnedTo((0, 0), (1, 0));
      final after = before.turnedTo((0, 0), (0.01, 0.02));
      expect(after.dirX, before.dirX);
      expect(after.dirY, before.dirY);
    });

    test('the ruler turns by 0.05° per dp, both ways', () {
      expect(PoolAim.rulerDegreesPerDp, 0.05);
      final start = const PoolAim().turnedTo((0, 0), (0.3, 0.4));
      final left = start.turnedBy(20 * PoolAim.rulerDegreesPerDp);
      expect(_norm(_angle(left) - _angle(start)), closeTo(1, 1e-9));
      final right = start.turnedBy(-30 * PoolAim.rulerDegreesPerDp);
      expect(_norm(_angle(right) - _angle(start)), closeTo(-1.5, 1e-9));
      final back = left.turnedBy(-20 * PoolAim.rulerDegreesPerDp);
      expect(back.dirX, closeTo(start.dirX, 1e-12));
      expect(back.dirY, closeTo(start.dirY, 1e-12));
      // Still a unit vector after many small turns.
      var many = start;
      for (var i = 0; i < 1000; i++) {
        many = many.turnedBy(0.05);
      }
      expect(
        math.sqrt(many.dirX * many.dirX + many.dirY * many.dirY),
        closeTo(1, 1e-12),
      );
    });
  });

  group('the pull and the spin', () {
    test('a pull of the whole strip is full power, and less than 3% is not '
        'drawn', () {
      const aim = PoolAim();
      expect(aim.withPull(300, 300).power, 1);
      expect(aim.withPull(450, 300).power, 1);
      expect(aim.withPull(-20, 300).power, 0);
      expect(aim.withPull(150, 300).power, closeTo(0.5, 1e-12));
      expect(aim.withPull(8, 300).drawn, isFalse);
      expect(aim.withPull(10, 300).drawn, isTrue);
      expect(
        aim.withPull(8, 300).toInput(needsPlace: false, needsCall: false),
        isNull,
      );
      expect(
        aim
            .withPull(300, 300)
            .toInput(needsPlace: false, needsCall: false)!
            .power,
        1000,
      );
      expect(
        aim
            .withPull(10, 300)
            .toInput(needsPlace: false, needsCall: false)!
            .power,
        33,
      );
    });

    test('spin is held inside half the radius', () {
      const aim = PoolAim();
      final a = aim.withSpin(0.9, 0);
      expect((a.spinA, a.spinB), (500, 0));
      final b = aim.withSpin(0.2, -0.1);
      expect((b.spinA, b.spinB), (200, -100));
      for (var i = 0; i < 360; i += 7) {
        final t = i * math.pi / 180;
        final s = aim.withSpin(math.cos(t), math.sin(t));
        expect(
          s.spinA * s.spinA + s.spinB * s.spinB,
          lessThanOrEqualTo(500 * 500),
          reason: 'at $i°',
        );
        expect(
          s.spinA * s.spinA + s.spinB * s.spinB,
          greaterThan(495 * 495),
          reason: 'at $i°',
        );
      }
      final input =
          a.withPull(1, 1).toInput(needsPlace: false, needsCall: false)!;
      expect(input.problem, isNull);
      expect((input.spinA, input.spinB), (500, 0));
    });
  });

  group('the input', () {
    final full = const PoolAim().turnedTo((0, 0), (0.3, 0.7)).withPull(1, 1);

    test('the input waits for a pocket on the 8 and a place with ball in '
        'hand', () {
      expect(full.toInput(needsPlace: false, needsCall: true), isNull);
      expect(
        full.withCall(3).toInput(needsPlace: false, needsCall: true)!.call,
        3,
      );
      expect(full.toInput(needsPlace: true, needsCall: false), isNull);
      final placed = full.withPlace((100, -12000));
      expect(placed.toInput(needsPlace: true, needsCall: false)!.place, (
        100,
        -12000,
      ));
      // Given exactly when needed: a stale place or call is not sent.
      final plain =
          placed.withCall(2).toInput(needsPlace: false, needsCall: false)!;
      expect(plain.place, isNull);
      expect(plain.call, isNull);
    });

    test('the input\'s aim is an integer vector within 1e-6 of the '
        'direction', () {
      for (var i = 0; i < 360; i += 13) {
        final t = i * math.pi / 180 + 0.0123;
        final aim = const PoolAim()
            .turnedTo((0, 0), (math.cos(t), math.sin(t)))
            .withPull(1, 1);
        final input = aim.toInput(needsPlace: false, needsCall: false)!;
        expect(input.problem, isNull);
        final n = math.sqrt(
          input.aimX * input.aimX.toDouble() +
              input.aimY * input.aimY.toDouble(),
        );
        expect(input.aimX / n, closeTo(aim.dirX, 1e-6));
        expect(input.aimY / n, closeTo(aim.dirY, 1e-6));
        expect(input.aimX.abs(), lessThanOrEqualTo(PoolShotInput.maxAim));
        expect(input.aimY.abs(), lessThanOrEqualTo(PoolShotInput.maxAim));
      }
    });
  });

  group('aim at', () {
    const balls = [
      PoolBallAt(poolCue, 2000, -12000),
      PoolBallAt(3, -4000, 8000),
      PoolBallAt(12, 5000, 4000),
    ];

    test('aiming a ball at a pocket puts the ghost one ball behind it on the '
        'pocket\'s line', () {
      for (final (ball, pocket) in [(3, 4), (3, 5), (12, 5), (12, 4)]) {
        final aim = poolAimAt(
          balls,
          ball,
          pocket,
          table,
          from: const PoolAim(),
        );
        expect(aim, isNotNull, reason: '$ball → $pocket');
        final b = balls.firstWhere((x) => x.id == ball);
        final p = table.pockets[pocket].capture;
        final lx = (p.$1 - b.x).toDouble(), ly = (p.$2 - b.y).toDouble();
        final l = math.sqrt(lx * lx + ly * ly);
        final gx = b.x - lx / l * PoolTable.ballDiameterU;
        final gy = b.y - ly / l * PoolTable.ballDiameterU;
        final cx = gx - 2000, cy = gy + 12000;
        final c = math.sqrt(cx * cx + cy * cy);
        expect(aim!.dirX, closeTo(cx / c, 1e-9));
        expect(aim.dirY, closeTo(cy / c, 1e-9));

        final preview = poolPreview(
          balls: balls,
          input:
              aim.withPull(1, 2).toInput(needsPlace: false, needsCall: false)!,
        );
        expect(preview.firstBall, ball, reason: '$ball → $pocket');
        final (hx, hy) = preview.ghost!;
        expect(hx * poolUnitsPerMetre, closeTo(gx, 30));
        expect(hy * poolUnitsPerMetre, closeTo(gy, 30));
      }
    });

    test('aim at keeps the power, the spin, the place and the call', () {
      final from = const PoolAim()
          .withPull(0.4, 1)
          .withSpin(0.1, 0.2)
          .withPlace((2000, -12000))
          .withCall(1);
      final aim = poolAimAt(balls, 3, 4, table, from: from)!;
      expect(aim.power, from.power);
      expect((aim.spinA, aim.spinB), (from.spinA, from.spinB));
      expect(aim.place, from.place);
      expect(aim.call, from.call);
    });

    test('a ball in the way is named', () {
      // The 5 sits on the 3's line to the top left pocket.
      const blocked = [
        PoolBallAt(poolCue, 2000, -12000),
        PoolBallAt(3, -4000, 8000),
        PoolBallAt(5, -6500, 13000),
      ];
      expect(poolBlocker(blocked, 3, 4, table), 5);
      expect(poolAimAt(blocked, 3, 4, table, from: const PoolAim()), isNull);
      // And on the cue ball's way to the ghost.
      const inFront = [
        PoolBallAt(poolCue, -4000, -12000),
        PoolBallAt(3, -4000, 8000),
        PoolBallAt(7, -4100, -2000),
      ];
      expect(poolBlocker(inFront, 3, 4, table), 7);
      // A clear line.
      expect(poolBlocker(balls, 3, 4, table), isNull);
    });

    test('a cut of 90° or more cannot be made', () {
      // The cue ball is below the 3, the middle left pocket is below it too.
      expect(poolBlocker(balls, 3, 2, table), isNull);
      expect(poolAimAt(balls, 3, 2, table, from: const PoolAim()), isNull);
    });

    test(
      'with ball in hand the aim is taken from where the ball is placed',
      () {
        const noCue = [PoolBallAt(3, -4000, 8000)];
        expect(poolAimAt(noCue, 3, 4, table, from: const PoolAim()), isNull);
        final aim = poolAimAt(
          noCue,
          3,
          4,
          table,
          from: const PoolAim().withPlace((0, -14000)),
        );
        expect(aim, isNotNull);
        expect(aim!.dirY, greaterThan(0));
      },
    );
  });

  group('the first ball', () {
    test('the first ball I may not hit is refused in words', () {
      // Open table: anything but the 8.
      expect(
        poolFirstBallProblem(8, phase: 'open', mine: null, onEight: false),
        PoolRefusal.eightOnOpenTable.name,
      );
      expect(
        poolFirstBallProblem(3, phase: 'open', mine: null, onEight: false),
        isNull,
      );
      expect(
        poolFirstBallProblem(12, phase: 'open', mine: null, onEight: false),
        isNull,
      );
      // Solids: a stripe or the 8 is not mine.
      expect(
        poolFirstBallProblem(
          12,
          phase: 'groups',
          mine: PoolGroup.solids,
          onEight: false,
        ),
        PoolRefusal.notMyGroup.name,
      );
      expect(
        poolFirstBallProblem(
          8,
          phase: 'groups',
          mine: PoolGroup.solids,
          onEight: false,
        ),
        PoolRefusal.notMyGroup.name,
      );
      expect(
        poolFirstBallProblem(
          4,
          phase: 'groups',
          mine: PoolGroup.solids,
          onEight: false,
        ),
        isNull,
      );
      // On the 8: only the 8.
      expect(
        poolFirstBallProblem(
          3,
          phase: 'groups',
          mine: PoolGroup.stripes,
          onEight: true,
        ),
        PoolRefusal.notTheEight.name,
      );
      expect(
        poolFirstBallProblem(
          8,
          phase: 'groups',
          mine: PoolGroup.stripes,
          onEight: true,
        ),
        isNull,
      );
      // The break is not judged; a miss is not this question.
      expect(
        poolFirstBallProblem(8, phase: 'break', mine: null, onEight: false),
        isNull,
      );
      expect(
        poolFirstBallProblem(
          null,
          phase: 'groups',
          mine: PoolGroup.solids,
          onEight: false,
        ),
        isNull,
      );
    });
  });
}
