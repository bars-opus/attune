// Ball against ball (Spec §3.4).
import 'dart:math' show sqrt;

import 'pool_table.dart';
import 'pool_types.dart';

const double _r = poolBallRadius;
const double _touch2 = 4 * _r * _r;

/// Seconds until [a] and [b] touch with their velocities held: 0 when they
/// already touch (or overlap) and are approaching, null when they never
/// will, are parting, or not within [within] seconds.
double? poolBallToi(PoolBody a, PoolBody b, double within) {
  final dx = b.x - a.x, dy = b.y - a.y;
  final dvx = b.vx - a.vx, dvy = b.vy - a.vy;
  final bh = dx * dvx + dy * dvy; // half the linear coefficient
  final c = dx * dx + dy * dy - _touch2;
  if (c <= 0) return bh < 0 ? 0.0 : null;
  if (bh >= 0) return null;
  final aa = dvx * dvx + dvy * dvy;
  final disc = bh * bh - aa * c;
  if (disc <= 0) return null; // misses, or only grazes with no approach
  // The smaller root, in the form that keeps its precision.
  final t = c / (-bh + sqrt(disc));
  return t > within ? null : t;
}

/// Resolves a touching pair (Spec §3.4) and returns the closing speed along
/// the line of centres; 0 means they were not approaching and nothing was
/// done.
///
/// The normal impulse `½(1 + eBall)·vn` swaps speed along the line; friction
/// between the balls, from the whole slip of the two surfaces at the contact
/// (the vertical part from follow and draw included), throws the object
/// ball and passes spin on. The vertical push is dropped: the balls stay on
/// the cloth.
double poolBallCollide(PoolBody a, PoolBody b, PoolPhysics p) {
  var nx = b.x - a.x, ny = b.y - a.y;
  final d = sqrt(nx * nx + ny * ny);
  if (d == 0) return 0.0;
  nx /= d;
  ny /= d;
  final dvx = a.vx - b.vx, dvy = a.vy - b.vy;
  final vn = dvx * nx + dvy * ny;
  if (vn <= 0) return 0.0;

  final jn = 0.5 * (1 + p.eBall) * vn;

  // The slip of A's surface over B's at the contact: vA − vB + R(ωA + ωB)×n.
  final wx = a.wx + b.wx, wy = a.wy + b.wy, wz = a.wz + b.wz;
  var sx = dvx - _r * wz * ny;
  var sy = dvy + _r * wz * nx;
  final sz = _r * (wx * ny - wy * nx);
  final sn = sx * nx + sy * ny;
  sx -= sn * nx;
  sy -= sn * ny;
  final s = sqrt(sx * sx + sy * sy + sz * sz);

  a
    ..vx -= jn * nx
    ..vy -= jn * ny;
  b
    ..vx += jn * nx
    ..vy += jn * ny;

  if (s > 0 && p.muBall > 0) {
    final f = p.muBall * jn;
    final cap = s / 7;
    final jt = f < cap ? f : cap;
    final ux = sx / s, uy = sy / s, uz = sz / s;
    a
      ..vx -= jt * ux
      ..vy -= jt * uy;
    b
      ..vx += jt * ux
      ..vy += jt * uy;
    // Δω = −(jt / 0.4R)·(n × ŝ), the same for both balls.
    final k = jt / (0.4 * _r);
    final cx = ny * uz, cy = -nx * uz, cz = nx * uy - ny * ux;
    a
      ..wx -= k * cx
      ..wy -= k * cy
      ..wz -= k * cz;
    b
      ..wx -= k * cx
      ..wy -= k * cy
      ..wz -= k * cz;
  }
  return vn;
}

/// Resolves several touching (or all but touching) pairs at once, as one
/// impact, and returns each pair's closing speed before it (0 for a pair
/// that was not approaching).
///
/// A break is many contacts inside a few microseconds; resolved one after
/// another, the rack acts as a Newton's cradle and the momentum runs out
/// along its straight edges while the middle stays put. Here the normal
/// impulses are found together: each pair ends parting at `eBall` times its
/// closing speed (or at least not approaching), impulses never pull, solved
/// by repeated passes in the given order (the engine gives them in id order)
/// until nothing changes. Friction then acts on each pair as in
/// [poolBallCollide], from its share of the impulse.
List<double> poolBallGroupCollide(
  List<(PoolBody, PoolBody)> pairs,
  PoolPhysics p,
) {
  final n = pairs.length;
  final nx = List<double>.filled(n, 0), ny = List<double>.filled(n, 0);
  final closing = List<double>.filled(n, 0);
  final target = List<double>.filled(n, 0);
  final lam = List<double>.filled(n, 0);
  for (var k = 0; k < n; k++) {
    final (a, b) = pairs[k];
    var x = b.x - a.x, y = b.y - a.y;
    final d = sqrt(x * x + y * y);
    x /= d;
    y /= d;
    nx[k] = x;
    ny[k] = y;
    final vn = (a.vx - b.vx) * x + (a.vy - b.vy) * y;
    closing[k] = vn > 0 ? vn : 0.0;
    target[k] = p.eBall * closing[k];
  }

  // Projected Gauss–Seidel on the accumulated normal impulses. With equal
  // masses a unit impulse changes a pair's parting speed by 2.
  for (var pass = 0; pass < 2000; pass++) {
    var change = 0.0;
    for (var k = 0; k < n; k++) {
      final (a, b) = pairs[k];
      final sep = (b.vx - a.vx) * nx[k] + (b.vy - a.vy) * ny[k];
      var next = lam[k] + (target[k] - sep) / 2;
      if (next < 0) next = 0.0;
      final dl = next - lam[k];
      if (dl == 0) continue;
      lam[k] = next;
      a
        ..vx -= dl * nx[k]
        ..vy -= dl * ny[k];
      b
        ..vx += dl * nx[k]
        ..vy += dl * ny[k];
      final m = dl < 0 ? -dl : dl;
      if (m > change) change = m;
    }
    if (change <= 1e-13) break;
  }

  if (p.muBall > 0) {
    // All pairs' friction from the same state, applied together (so the
    // order of the pairs does not matter), each capped at its share of what
    // would stop its slip: a ball with several contacts splits it.
    final degree = <PoolBody, int>{};
    for (final (a, b) in pairs) {
      degree[a] = (degree[a] ?? 0) + 1;
      degree[b] = (degree[b] ?? 0) + 1;
    }
    final kicks = <List<double>>[];
    for (var k = 0; k < n; k++) {
      final (a, b) = pairs[k];
      final da = degree[a]!, db = degree[b]!;
      kicks.add(
        lam[k] > 0
            ? _friction(a, b, nx[k], ny[k], lam[k], p, da > db ? da : db)
            : const [],
      );
    }
    for (var k = 0; k < n; k++) {
      final f = kicks[k];
      if (f.isEmpty) continue;
      final (a, b) = pairs[k];
      a
        ..vx -= f[0]
        ..vy -= f[1]
        ..wx -= f[2]
        ..wy -= f[3]
        ..wz -= f[4];
      b
        ..vx += f[0]
        ..vy += f[1]
        ..wx -= f[2]
        ..wy -= f[3]
        ..wz -= f[4];
    }
  }
  return closing;
}

/// Friction between two touching balls for a normal impulse [jn] (Spec
/// §3.4): against the whole slip of the surfaces at the contact, at most
/// `muBall·jn` and never more than 1/[share] of what stops the slip.
/// Returns (Δv x, Δv y, Δω x, Δω y, Δω z): A's velocity falls by the first
/// two and B's rises by them; both spins fall by the last three. Empty when
/// there is no slip.
List<double> _friction(
  PoolBody a,
  PoolBody b,
  double nx,
  double ny,
  double jn,
  PoolPhysics p,
  int share,
) {
  final wx = a.wx + b.wx, wy = a.wy + b.wy, wz = a.wz + b.wz;
  var sx = (a.vx - b.vx) - _r * wz * ny;
  var sy = (a.vy - b.vy) + _r * wz * nx;
  final sz = _r * (wx * ny - wy * nx);
  final sn = sx * nx + sy * ny;
  sx -= sn * nx;
  sy -= sn * ny;
  final s = sqrt(sx * sx + sy * sy + sz * sz);
  if (s == 0) return const [];
  final f = p.muBall * jn;
  final cap = s / (7 * share);
  final jt = f < cap ? f : cap;
  final ux = sx / s, uy = sy / s, uz = sz / s;
  final k = jt / (0.4 * _r);
  return [
    jt * ux,
    jt * uy,
    k * (ny * uz),
    k * (-nx * uz),
    k * (nx * uy - ny * ux),
  ];
}
