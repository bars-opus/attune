import 'dart:math' as math;

import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_cube.dart';
import 'package:flutter_test/flutter_test.dart';

/// The 3D die and its throw (owner 2026-12-14): the cube's faces, and how a
/// thrown die turns and travels. Pure: no canvas here.

double _between(SnakesDieTurn a, SnakesDieTurn b) => (a * b.inverse).angle;

void main() {
  group('the die is a cube', () {
    test('each face can be turned toward the viewer, and its opposite (the '
        'two add up to seven) then faces away', () {
      for (var face = 1; face <= 6; face++) {
        final turn = SnakesDieTurn.facing(face);
        expect(snakesDieFaceToward(turn), face);
        final (_, _, z) = turn.apply(snakesDieNormal(7 - face));
        expect(z, closeTo(-1, 1e-9), reason: '$face');
      }
    });

    test('a turn and its inverse are no turn; an axis and angle make the '
        'turn they were read from, half turns too', () {
      final random = math.Random(4);
      for (var i = 0; i < 200; i++) {
        final a = random.nextDouble() * 2 * math.pi;
        final z = random.nextDouble() * 2 - 1;
        final r = math.sqrt(1 - z * z);
        final axis = (r * math.cos(a), r * math.sin(a), z);
        final angle = i < 20 ? math.pi : random.nextDouble() * math.pi;
        final turn = SnakesDieTurn.about(axis, angle);
        expect((turn * turn.inverse).angle, closeTo(0, 1e-6));
        expect(turn.angle, closeTo(angle, 1e-6));
        final again = SnakesDieTurn.about(turn.axis, turn.angle);
        expect(_between(turn, again), closeTo(0, 1e-5), reason: '$i');
      }
      expect(SnakesDieTurn.identity.angle, 0);
    });
  });

  group('a throw', () {
    SnakesDieThrow thrown(double power, int seed, {int from = 3}) =>
        SnakesDieThrow(
          power: power,
          random: math.Random(seed),
          from: SnakesDieTurn.facing(from),
          pulled: 56 * power,
          size: 64,
        );

    test('it lands with the rolled face toward the viewer, upright, whatever '
        'was rolled, however hard and whenever the roll came back', () {
      for (var face = 1; face <= 6; face++) {
        for (final power in [0.1, 0.5, 1.0]) {
          for (final at in [0.0, 0.2, 0.9, 3.7]) {
            final die = thrown(power, face * 31 + (at * 10).round())
              ..land(face, at: at, over: 0.4);
            expect(die.settledAt(at + 0.39), isFalse);
            expect(die.settledAt(at + 0.4), isTrue);
            expect(
              _between(die.turnAt(at + 0.4), SnakesDieTurn.facing(face)),
              closeTo(0, 1e-6),
              reason: '$face at $at, power $power',
            );
            expect(snakesDieFaceToward(die.turnAt(at + 5)), face);
          }
        }
      }
    });

    test('it turns smoothly all the way: no jump when it is let go, none '
        'when the roll comes back, none as it settles', () {
      for (var seed = 0; seed < 12; seed++) {
        final power = (seed % 4 + 1) / 4;
        final die = thrown(power, seed);
        expect(_between(die.turnAt(0), SnakesDieTurn.facing(3)), 0);
        var before = die.turnAt(0);
        const dt = 1 / 120;
        for (var k = 1; k <= 240; k++) {
          if (k == 70) die.land(seed % 6 + 1, at: k * dt, over: 0.5);
          final now = die.turnAt(k * dt);
          expect(_between(now, before), lessThan(0.6), reason: '$seed, $k');
          before = now;
        }
      }
    });

    test('the harder the pull, the more the die turns', () {
      double turned(double power, int seed) {
        final die = thrown(power, seed);
        final length = SnakesTiming.tumbleFor(power).inMilliseconds / 1000;
        die.land(4, at: length * 0.5, over: length * 0.5);
        var sum = 0.0;
        var before = die.turnAt(0);
        for (var t = 1 / 240; t <= length; t += 1 / 240) {
          final now = die.turnAt(t);
          sum += _between(now, before);
          before = now;
        }
        return sum / (2 * math.pi);
      }

      for (var seed = 0; seed < 8; seed++) {
        final soft = turned(0.1, seed);
        final half = turned(0.5, seed);
        final full = turned(1, seed);
        expect(soft, lessThan(1.3), reason: 'a short pull: about a turn');
        expect(half, greaterThan(soft * 1.5));
        expect(full, greaterThan(half * 1.3));
        expect(full, greaterThan(3), reason: 'a full pull: several turns');
      }
      expect(SnakesTiming.tumbleFor(0), const Duration(milliseconds: 600));
      expect(SnakesTiming.tumbleFor(1), const Duration(milliseconds: 1300));
    });

    test('it flies up from where it was pulled to, higher the harder the '
        'pull, bounces, and is home before its tumble is over', () {
      var lastApex = 0.0;
      for (final power in [0.1, 0.4, 0.7, 1.0]) {
        final die = thrown(power, 9);
        expect(die.placeAt(0), Offset(0, 56 * power));
        var apex = 0.0;
        var bounced = 0;
        var wasDown = false;
        for (var t = 0.0; t < 2; t += 1 / 240) {
          final at = die.placeAt(t);
          expect(at.dy, lessThanOrEqualTo(56 * power + 1e-6));
          apex = math.max(apex, -at.dy);
          final down = at.dy > -0.5 && t > 0.1;
          if (down && !wasDown) bounced++;
          wasDown = down;
        }
        expect(apex, greaterThan(lastApex + 5), reason: '$power');
        expect(bounced, greaterThanOrEqualTo(2), reason: 'it bounces');
        lastApex = apex;
        expect(
          die.flightEnd,
          lessThan(SnakesTiming.tumbleFor(power).inMilliseconds / 1000),
        );
        expect(die.placeAt(die.flightEnd), Offset.zero);
        expect(die.placeAt(9), Offset.zero);
      }
    });

    test('no two throws are alike: the axis, the speed and the drift are '
        'drawn at random', () {
      final axes = <String>{};
      final drifts = <double>{};
      for (var seed = 0; seed < 20; seed++) {
        final die = thrown(0.8, seed);
        final turn = die.turnAt(0.05) * SnakesDieTurn.facing(3).inverse;
        final (x, y, z) = turn.axis;
        axes.add(
          '${x.toStringAsFixed(2)} ${y.toStringAsFixed(2)} '
          '${z.toStringAsFixed(2)}',
        );
        drifts.add(die.placeAt(die.flightEnd / 2).dx);
      }
      expect(axes.length, greaterThan(15));
      expect(drifts.length, greaterThan(15));
      expect(drifts.any((d) => d < 0), isTrue);
      expect(drifts.any((d) => d > 0), isTrue);
    });
  });
}
