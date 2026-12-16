import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_motion.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

const _p = PoolPhysics.v1;
const _dt = 0.002;
const _r = poolBallRadius;

double _speed(PoolBody b) => math.sqrt(b.vx * b.vx + b.vy * b.vy);

double _slip(PoolBody b) {
  final ux = b.vx - _r * b.wy;
  final uy = b.vy + _r * b.wx;
  return math.sqrt(ux * ux + uy * uy);
}

PoolShotInput _input({
  int ax = 0,
  int ay = 1,
  int power = 475,
  int a = 0,
  int b = 0,
}) => PoolShotInput(
  place: null,
  aimX: ax,
  aimY: ay,
  power: power,
  spinA: a,
  spinB: b,
);

PoolBody _struck(PoolShotInput input, [PoolPhysics p = _p]) {
  final b = PoolBody(0, 0, 0);
  poolStrike(b, input, p);
  return b;
}

/// Steps [b] to rest; returns (time, distance) and calls [each] after every
/// step with the time.
(double, double) _toRest(PoolBody b, {void Function(double t)? each}) {
  var t = 0.0;
  var steps = 0;
  final x0 = b.x, y0 = b.y;
  while (!poolAtRest(b)) {
    final px = b.x, py = b.y;
    // The cloth changes velocity; the shot loop moves the ball. Here the
    // ball moves at the step's starting velocity, as in the loop.
    b.x += b.vx * _dt;
    b.y += b.vy * _dt;
    poolCloth(b, _p, _dt);
    steps++;
    t = steps * _dt;
    each?.call(t);
    expect(steps, lessThan(100000));
    expect(px.isFinite && py.isFinite, isTrue);
  }
  final dx = b.x - x0, dy = b.y - y0;
  return (t, math.sqrt(dx * dx + dy * dy));
}

void main() {
  test('full power is 8 m/s and the softest is just over a quarter', () {
    expect(_speed(_struck(_input(power: 1000))), closeTo(8.0, 1e-9));
    expect(_speed(_struck(_input(power: 1))), closeTo(0.25, 1e-3));
  });

  test('an off-centre hit is a little slower', () {
    final centre = _speed(_struck(_input(power: 600)));
    final side = _speed(_struck(_input(power: 600, a: 500)));
    expect(side / centre, closeTo(0.95, 1e-9));
  });

  test('b = 0.4 is natural roll', () {
    final b = _struck(_input(power: 600, b: 400));
    expect(_slip(b), lessThan(1e-9));
  });

  test('power 475 is 2 m/s', () {
    expect(_speed(_struck(_input(power: 475))), closeTo(2.0, 0.01));
  });

  test('a centre hit at 2 m/s rolls from 0.291 s at 1.429 m/s', () {
    final b = PoolBody(0, 0, 0)..vy = 2.0;
    double? rolledAt;
    double? speedThen;
    _toRest(
      b,
      each: (t) {
        // |u| == 0 up to the last bit of R·(v/R).
        if (rolledAt == null && _slip(b) <= 1e-12) {
          rolledAt = t;
          speedThen = _speed(b);
        }
      },
    );
    expect(rolledAt, inInclusiveRange(0.290, 0.294));
    expect(speedThen, closeTo(1.4286, 0.005));
  });

  test('draw comes off the cloth as backspin until it catches', () {
    final b = PoolBody(0, 0, 0);
    poolStrike(b, _input(power: 475, b: -400), _p);
    // Scale to exactly 2 m/s along +y, keeping the spin's ratio.
    final k = 2.0 / _speed(b);
    b
      ..vx *= k
      ..vy *= k
      ..wx *= k
      ..wy *= k;
    // Natural roll along +y has wx = −vy/R < 0; draw is the other way.
    expect(b.wx, greaterThan(0));
    var t = 0.0;
    var rollingForwardBy1s = false;
    while (t < 1.0 - 1e-9) {
      b.y += b.vy * _dt;
      poolCloth(b, _p, _dt);
      t += _dt;
    }
    rollingForwardBy1s = b.vy > 0 && _slip(b) <= 1e-12;
    expect(rollingForwardBy1s, isTrue);
  });

  test('a rolling ball slows by muRoll·g and stops exactly', () {
    final b =
        PoolBody(0, 0, 0)
          ..vy = 1.0
          ..wx = -1.0 / _r;
    final (t, d) = _toRest(b);
    // 1 / (muRoll·g) s and 1 / (2·muRoll·g) m: 8.49 s and 4.25 m at the
    // spec's starting 0.012; 10.19 s and 5.10 m at v1's 0.010.
    final a = _p.muRoll * _p.g;
    expect(t, closeTo(1 / a, 0.05));
    expect(d, closeTo(1 / (2 * a), 0.05));
    expect(b.vx, 0.0);
    expect(b.vy, 0.0);
  });

  test('side spin dies on its own', () {
    final b = PoolBody(0, 0, 0)..wz = 60;
    final (t, d) = _toRest(b);
    expect(t, closeTo(5.50, 0.05));
    expect(d, 0.0);
    expect(b.wz, 0.0);
  });

  test('squirt', () {
    final b = _struck(_input(power: 600, a: 500));
    expect(b.vx / b.vy, closeTo(-0.020, 0.002));
    final none = _struck(_input(power: 600, a: 500), _p.copyWith(squirt: 0));
    expect(none.vx / none.vy, 0.0);
  });

  test('energy never rises on the cloth', () {
    final rnd = math.Random(7);
    double r(double lo, double hi) => lo + (hi - lo) * rnd.nextDouble();
    for (var i = 0; i < 1000; i++) {
      final b =
          PoolBody(0, 0, 0)
            ..vx = r(-6, 6)
            ..vy = r(-6, 6)
            ..wx = r(-250, 250)
            ..wy = r(-250, 250)
            ..wz = r(-120, 120);
      var e = poolEnergy(b);
      _toRest(
        b,
        each: (_) {
          final now = poolEnergy(b);
          expect(now, lessThanOrEqualTo(e), reason: 'body $i');
          e = now;
        },
      );
      expect(poolEnergy(b), 0.0);
    }
  });
}
