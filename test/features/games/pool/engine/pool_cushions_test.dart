import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_cushions.dart';
import 'package:attune/features/games/pool/engine/pool_motion.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

const _p = PoolPhysics.v1;
const _r = poolBallRadius;
const _table = PoolTable.sevenFoot;
const _u = poolUnit;

/// A ball rolling at [speed] with velocity direction ([dx], [dy]) (unit).
PoolBody _rolling(double speed, double dx, double dy, {double wz = 0}) =>
    PoolBody(0, 0, 0)
      ..vx = speed * dx
      ..vy = speed * dy
      ..wx = -speed * dy / _r
      ..wy = speed * dx / _r
      ..wz = wz;

double _speed(PoolBody b) => math.sqrt(b.vx * b.vx + b.vy * b.vy);

/// The angle in degrees of [b]'s velocity from the normal (nx, ny) after a
/// rail, measured away from the rail.
double _fromNormal(PoolBody b, double nx, double ny) {
  final out = -(b.vx * nx + b.vy * ny);
  final along = (b.vx * -ny + b.vy * nx).abs();
  return math.atan2(along, out) * 180 / math.pi;
}

void main() {
  test('square on, a rolling ball returns at 0.55–0.72 of its speed', () {
    final ratios = <double, double>{};
    for (final v in [1.0, 3.0, 6.0]) {
      final b = _rolling(v, 0, 1);
      final closing = poolCushionCollide(b, 0, 1, _p, jaw: false);
      expect(closing, closeTo(v, 1e-12));
      expect(b.vy, lessThan(0));
      ratios[v] = _speed(b) / v;
      expect(ratios[v], inInclusiveRange(0.55, 0.72), reason: 'at $v m/s');
    }
    // ignore: avoid_print
    print('rail square: $ratios');
    expect(ratios[6]!, lessThan(ratios[1]!));
  });

  group('at 45°', () {
    const s = 0.7071067811865476;
    // The top rail (normal +y), the ball moving right: running side is
    // wz > 0 (the contact's surface turns against the cushion the way the
    // ball travels, and the cushion pushes the ball on along it).
    double top(double wz) {
      final b = _rolling(2, s, s, wz: wz);
      poolCushionCollide(b, 0, 1, _p, jaw: false);
      return _fromNormal(b, 0, 1);
    }

    // The bottom rail is its mirror: running side is wz < 0.
    double bottom(double wz) {
      final b = _rolling(2, s, -s, wz: wz);
      poolCushionCollide(b, 0, -1, _p, jaw: false);
      return _fromNormal(b, 0, -1);
    }

    test('with no side it leaves at 38–46°', () {
      // ignore: avoid_print
      print('bank 45: none ${top(0)}, running ${top(60)}, reverse ${top(-60)}');
      expect(top(0), inInclusiveRange(38, 46));
      expect(bottom(0), closeTo(top(0), 1e-9));
    });

    test('running side leaves at least 8° wider', () {
      expect(top(60), greaterThanOrEqualTo(top(0) + 8));
      expect(bottom(-60), closeTo(top(60), 1e-9));
    });

    test('reverse side at least 12° narrower', () {
      expect(top(-60), lessThanOrEqualTo(top(0) - 12));
      expect(bottom(60), closeTo(top(-60), 1e-9));
    });
  });

  test('energy never rises on a rail', () {
    final rnd = math.Random(11);
    double r(double lo, double hi) => lo + (hi - lo) * rnd.nextDouble();
    const normals = [(0.0, -1.0), (1.0, 0.0), (0.0, 1.0), (-1.0, 0.0)];
    var hits = 0;
    for (var i = 0; i < 2000; i++) {
      for (var k = 0; k < 5; k++) {
        final double nx, ny;
        if (k < 4) {
          (nx, ny) = normals[k];
        } else {
          final a = r(0, 2 * math.pi);
          nx = math.cos(a);
          ny = math.sin(a);
        }
        final rolling = rnd.nextBool();
        final speed = r(0.05, 8);
        final a = r(0, 2 * math.pi);
        final b =
            rolling
                ? _rolling(speed, math.cos(a), math.sin(a), wz: r(-150, 150))
                : (PoolBody(0, 0, 0)
                  ..vx = speed * math.cos(a)
                  ..vy = speed * math.sin(a)
                  ..wx = r(-300, 300)
                  ..wy = r(-300, 300)
                  ..wz = r(-150, 150));
        final e = poolEnergy(b);
        if (poolCushionCollide(b, nx, ny, _p, jaw: k == 4) > 0) hits++;
        expect(poolEnergy(b), lessThanOrEqualTo(e + 1e-12), reason: '$i/$k');
        // After a contact the ball is never still going into the edge.
        expect(b.vx * nx + b.vy * ny, lessThanOrEqualTo(1e-12));
      }
    }
    expect(hits, greaterThan(3000));
  });

  test('a ball moving away from a rail is not hit', () {
    final b = _rolling(2, 0, -1, wz: 20);
    final before = [b.vx, b.vy, b.wx, b.wy, b.wz];
    expect(poolCushionCollide(b, 0, 1, _p, jaw: false), 0.0);
    expect([b.vx, b.vy, b.wx, b.wy, b.wz], before);
  });

  test('time to a rail', () {
    // Not along y = 0: the middle right pocket is there.
    final b = PoolBody(0, 0, 0.5)..vx = 1;
    final hit = poolEdgeToi(b, _table, 10)!;
    expect(hit.t, closeTo(0.4953 - _r, 1e-12));
    expect(hit.kind, PoolEdgeKind.rail);
    expect(hit.index, 1);
    expect((hit.nx, hit.ny), (1.0, 0.0));
  });

  test('the mouth is open', () {
    // Pocket 0's corner of the nose lines, and 0.3 m along its diagonal.
    const cx = -9906 * _u, cy = -19812 * _u;
    const d = 0.3 / math.sqrt2;
    final b =
        PoolBody(0, cx + d, cy + d)
          ..vx = -1
          ..vy = -1;
    final hit = poolEdgeToi(b, _table, 10)!;
    expect(hit.kind, PoolEdgeKind.pocket);
    expect(hit.index, 0);
  });

  test('a mouth point is hard', () {
    // Pocket 0's bottom mouth point, approached from inside the table.
    const qx = (-9906 + 1778) * _u, qy = -19812 * _u;
    const sx = qx - 0.03, sy = qy + 0.2;
    final dx = qx - sx, dy = qy - sy;
    final len = math.sqrt(dx * dx + dy * dy);
    final b =
        PoolBody(0, sx, sy)
          ..vx = dx / len
          ..vy = dy / len;
    final hit = poolEdgeToi(b, _table, 10)!;
    expect(hit.kind, PoolEdgeKind.jaw);
    expect(hit.index, 0);
    final px = sx + b.vx * hit.t, py = sy + b.vy * hit.t;
    final nx = qx - px, ny = qy - py;
    final nl = math.sqrt(nx * nx + ny * ny);
    expect(nl, closeTo(_r, 1e-9));
    expect(hit.nx, closeTo(nx / nl, 1e-9));
    expect(hit.ny, closeTo(ny / nl, 1e-9));
  });

  test('along the side rail past the middle pocket', () {
    final b = PoolBody(0, 0.4953 - _r, -0.3)..vy = 1;
    var t = 0.0;
    while (b.y < 0.3) {
      final hit = poolEdgeToi(b, _table, 0.01);
      if (hit != null) {
        expect(hit.kind, isNot(PoolEdgeKind.pocket), reason: 'at y ${b.y}');
        b
          ..x += b.vx * hit.t
          ..y += b.vy * hit.t;
        poolCushionCollide(
          b,
          hit.nx,
          hit.ny,
          _p,
          jaw: hit.kind == PoolEdgeKind.jaw,
        );
        t += hit.t;
        continue;
      }
      b
        ..x += b.vx * 0.01
        ..y += b.vy * 0.01;
      t += 0.01;
      expect(t, lessThan(2));
    }
  });

  test('the unbounded table has no edges', () {
    final rnd = math.Random(5);
    for (var i = 0; i < 100; i++) {
      final b =
          PoolBody(0, rnd.nextDouble() - 0.5, rnd.nextDouble() * 2 - 1)
            ..vx = rnd.nextDouble() * 8 - 4
            ..vy = rnd.nextDouble() * 8 - 4;
      expect(poolEdgeToi(b, PoolTable.open, 100), isNull);
    }
  });
}
