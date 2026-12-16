import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_collisions.dart';
import 'package:attune/features/games/pool/engine/pool_motion.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

const _p = PoolPhysics.v1;
const _r = poolBallRadius;

/// Moves both bodies by their velocities to the moment they touch, and
/// resolves the contact.
double _hit(PoolBody a, PoolBody b, [PoolPhysics p = _p]) {
  final t = poolBallToi(a, b, 10)!;
  for (final x in [a, b]) {
    x
      ..x += x.vx * t
      ..y += x.vy * t;
  }
  return poolBallCollide(a, b, p);
}

double _deg(double x, double y) => math.atan2(x, y) * 180 / math.pi;

void main() {
  test('time to touching', () {
    PoolBody a() => PoolBody(0, 0, 0)..vy = 1;
    PoolBody b() => PoolBody(1, 0, 1);
    expect(poolBallToi(a(), b(), 10), closeTo(1 - 2 * _r, 1e-12));
    expect(poolBallToi(a()..vy = -1, b(), 10), isNull);
    expect(poolBallToi(a(), b(), 0.5), isNull);
    final touching = PoolBody(1, 0, 2 * _r - 1e-6);
    expect(poolBallToi(a(), touching, 10), 0.0);
    expect(poolBallToi(a()..vy = -1, touching, 10), isNull);
  });

  test('a full hit passes the speed on', () {
    final a = PoolBody(0, 0, 0)..vy = 1;
    final b = PoolBody(1, 0, 0.3);
    final closing = _hit(a, b);
    expect(closing, closeTo(1, 1e-9));
    expect(b.vy, closeTo(0.97, 0.001));
    expect(a.vy, closeTo(0.03, 0.001));
    expect(a.vx.abs() + b.vx.abs(), lessThan(1e-12));
  });

  final rnd = math.Random(3);
  double r(double lo, double hi) => lo + (hi - lo) * rnd.nextDouble();
  final pairs = <(PoolBody, PoolBody)>[];
  for (var i = 0; i < 500; i++) {
    final angle = r(0, 2 * math.pi);
    final a =
        PoolBody(0, 0, 0)
          ..vx = r(-6, 6)
          ..vy = r(-6, 6)
          ..wx = r(-250, 250)
          ..wy = r(-250, 250)
          ..wz = r(-150, 150);
    final b =
        PoolBody(1, 2 * _r * math.cos(angle), 2 * _r * math.sin(angle))
          ..vx = r(-3, 3)
          ..vy = r(-3, 3)
          ..wx = r(-150, 150)
          ..wy = r(-150, 150)
          ..wz = r(-100, 100);
    pairs.add((a, b));
  }

  test('momentum is kept, energy never rises', () {
    var resolved = 0;
    for (final (a, b) in pairs) {
      final px = a.vx + b.vx, py = a.vy + b.vy;
      final e = poolEnergy(a) + poolEnergy(b);
      final closing = poolBallCollide(a, b, _p);
      if (closing > 0) resolved++;
      expect(a.vx + b.vx, closeTo(px, 1e-12));
      expect(a.vy + b.vy, closeTo(py, 1e-12));
      expect(poolEnergy(a) + poolEnergy(b), lessThanOrEqualTo(e + 1e-12));
    }
    // About half the random pairs are approaching; those are resolved.
    expect(resolved, greaterThan(150));
  });

  test('a half-ball hit throws the object ball', () {
    final a = PoolBody(0, 0, 0)..vy = 1.5;
    final b = PoolBody(1, _r, 0.2);
    _hit(a, b);
    final angle = _deg(b.vx, b.vy);
    expect(angle, inInclusiveRange(25, 30));
    expect(b.vx, greaterThan(0));
  });

  test('with muBall 0 there is no throw and no spin given', () {
    final a = PoolBody(0, 0, 0)..vy = 1.5;
    final b = PoolBody(1, _r, 0.2);
    _hit(a, b, _p.copyWith(muBall: 0));
    expect(_deg(b.vx, b.vy), closeTo(30, 0.01));
    expect(b.wz, 0.0);
  });

  test('side spin throws the other way and is partly passed on', () {
    final a =
        PoolBody(0, 0, 0)
          ..vy = 1.5
          ..wz = 40;
    final b = PoolBody(1, 0, 0.2);
    _hit(a, b);
    expect(b.vx.abs(), greaterThan(1e-3));
    expect(b.wz, lessThan(0));
    expect(a.wz, lessThan(40));
  });

  test('balls moving apart are left alone', () {
    final a = PoolBody(0, 0, 0)..vy = -1;
    final b = PoolBody(1, 0, 2 * _r);
    expect(poolBallCollide(a, b, _p), 0.0);
    expect(a.vy, -1.0);
    expect(b.vy, 0.0);
  });

  group('touching balls hit together', () {
    // Ball 1 moving up into 2 and 10, which sit side by side touching it.
    (PoolBody, PoolBody, PoolBody) rack3() {
      final one = PoolBody(1, 0, 0)..vy = 2;
      final two = PoolBody(2, _r, 2 * _r * 0.8660254037844386);
      final ten = PoolBody(10, -_r, 2 * _r * 0.8660254037844386);
      return (one, two, ten);
    }

    test('a ball into two at once gives each the same', () {
      final (one, two, ten) = rack3();
      final closing = poolBallGroupCollide([(one, two), (one, ten)], _p);
      expect(closing[0], closeTo(closing[1], 1e-12));
      expect(two.vx, closeTo(-ten.vx, 1e-9));
      expect(two.vy, closeTo(ten.vy, 1e-9));
      expect(one.vx.abs(), lessThan(1e-9));
      // Neither pair is still approaching.
      for (final (a, b) in [(one, two), (one, ten)]) {
        final nx = b.x - a.x, ny = b.y - a.y;
        expect(
          (a.vx - b.vx) * nx + (a.vy - b.vy) * ny,
          lessThanOrEqualTo(1e-12),
        );
      }
    });

    test('momentum is kept and energy never rises in a group', () {
      final rnd = math.Random(17);
      double r(double lo, double hi) => lo + (hi - lo) * rnd.nextDouble();
      for (var i = 0; i < 300; i++) {
        final (one, two, ten) = rack3();
        final three = PoolBody(3, 0, 4 * _r * 0.8660254037844386);
        for (final b in [one, two, ten, three]) {
          b
            ..vx = r(-4, 4)
            ..vy = r(-4, 4)
            ..wx = r(-150, 150)
            ..wy = r(-150, 150)
            ..wz = r(-80, 80);
        }
        final all = [one, two, ten, three];
        final px = all.fold<double>(0, (s, b) => s + b.vx);
        final py = all.fold<double>(0, (s, b) => s + b.vy);
        final e = all.fold<double>(0, (s, b) => s + poolEnergy(b));
        poolBallGroupCollide([
          (one, two),
          (one, ten),
          (two, three),
          (ten, three),
        ], _p);
        expect(all.fold<double>(0, (s, b) => s + b.vx), closeTo(px, 1e-9));
        expect(all.fold<double>(0, (s, b) => s + b.vy), closeTo(py, 1e-9));
        expect(
          all.fold<double>(0, (s, b) => s + poolEnergy(b)),
          lessThanOrEqualTo(e + 1e-12),
          reason: 'group $i',
        );
      }
    });
  });
}
