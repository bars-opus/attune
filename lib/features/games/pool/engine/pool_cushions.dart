// Cushions, jaws, mouth points and pockets (Spec §3.5, §3.6).
import 'dart:math' show sqrt;

import 'pool_table.dart';
import 'pool_types.dart';

const double _r = poolBallRadius;

enum PoolEdgeKind { rail, jaw, pocket }

/// The first edge a ball meets: [t] seconds from now; [index] the rail
/// (0 bottom, 1 right, 2 top, 3 left) or the pocket (0–5, for a jaw, a point
/// or a capture); (`nx`, `ny`) the unit normal from the ball into the edge.
class PoolEdgeHit {
  const PoolEdgeHit(this.t, this.kind, this.index, this.nx, this.ny);

  final double t;
  final PoolEdgeKind kind;
  final int index;
  final double nx, ny;
}

class _Segment {
  _Segment(this.x0, this.y0, double x1, double y1, this.kind, this.index)
    : len = sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0)) {
    tx = (x1 - x0) / len;
    ty = (y1 - y0) / len;
  }

  final double x0, y0, len;
  late final double tx, ty;
  final PoolEdgeKind kind;
  final int index;
}

class _Point {
  const _Point(this.x, this.y, this.pocket);
  final double x, y;
  final int pocket;
}

class _Circle {
  const _Circle(this.x, this.y, this.r, this.pocket);
  final double x, y, r;
  final int pocket;
}

class _Geometry {
  _Geometry(this.segments, this.points, this.captures);
  final List<_Segment> segments;
  final List<_Point> points;
  final List<_Circle> captures;
}

final Expando<_Geometry> _cache = Expando<_Geometry>('pool table geometry');

double _m(int u) => u / poolUnitsPerMetre;

/// The table's edges in metres: cushion segments between mouth points (in
/// rail order), the jaws, the mouth and throat points, the capture circles.
_Geometry _geometry(PoolTable table) {
  final cached = _cache[table];
  if (cached != null) return cached;
  final segments = <_Segment>[];
  final points = <_Point>[];
  final captures = <_Circle>[];
  if (table.hasCushions) {
    final p = {for (final k in table.pockets) k.id: k};
    void rail((int, int) a, (int, int) b, int index) => segments.add(
      _Segment(
        _m(a.$1),
        _m(a.$2),
        _m(b.$1),
        _m(b.$2),
        PoolEdgeKind.rail,
        index,
      ),
    );
    rail(p[0]!.mouthA, p[1]!.mouthA, 0);
    rail(p[1]!.mouthB, p[3]!.mouthA, 1);
    rail(p[3]!.mouthB, p[5]!.mouthB, 1);
    rail(p[4]!.mouthA, p[5]!.mouthA, 2);
    rail(p[0]!.mouthB, p[2]!.mouthA, 3);
    rail(p[2]!.mouthB, p[4]!.mouthB, 3);
    for (final k in table.pockets) {
      for (final (m, t) in [(k.mouthA, k.throatA), (k.mouthB, k.throatB)]) {
        segments.add(
          _Segment(
            _m(m.$1),
            _m(m.$2),
            _m(t.$1),
            _m(t.$2),
            PoolEdgeKind.jaw,
            k.id,
          ),
        );
      }
    }
    for (final k in table.pockets) {
      for (final q in [k.mouthA, k.mouthB, k.throatA, k.throatB]) {
        points.add(_Point(_m(q.$1), _m(q.$2), k.id));
      }
    }
    for (final k in table.pockets) {
      captures.add(
        _Circle(
          _m(k.capture.$1),
          _m(k.capture.$2),
          k.captureRadius / poolUnitsPerMetre,
          k.id,
        ),
      );
    }
  }
  return _cache[table] = _Geometry(segments, points, captures);
}

/// The earliest edge [b] meets within [within] seconds with its velocity
/// held: every cushion segment, jaw, mouth or throat point, and capture
/// circle. Only approaching contacts count; a tie goes to the edge listed
/// first (rails, then jaws, then points, then pockets).
PoolEdgeHit? poolEdgeToi(PoolBody b, PoolTable table, double within) {
  if (!table.hasCushions) return null;
  final vx = b.vx, vy = b.vy;
  if (vx == 0 && vy == 0) return null;
  final g = _geometry(table);
  PoolEdgeHit? best;
  var bestT = within;

  for (final s in g.segments) {
    // The side of the segment's line the ball is on, and the normal from
    // the ball into the line.
    final rx = b.x - s.x0, ry = b.y - s.y0;
    final mx = -s.ty, my = s.tx;
    final d = rx * mx + ry * my;
    final double nx, ny;
    if (d > 0 || (d == 0 && vx * mx + vy * my < 0)) {
      nx = -mx;
      ny = -my;
    } else {
      nx = mx;
      ny = my;
    }
    final vn = vx * nx + vy * ny;
    if (vn <= 0) continue;
    final dist = d.abs();
    final t = dist <= _r ? 0.0 : (dist - _r) / vn;
    if (t > bestT || (best != null && t == bestT)) continue;
    // The foot of the contact must lie on the segment; its ends are points.
    final along = (rx + vx * t) * s.tx + (ry + vy * t) * s.ty;
    if (along < 0 || along > s.len) continue;
    bestT = t;
    best = PoolEdgeHit(t, s.kind, s.index, nx, ny);
  }

  for (final q in g.points) {
    final dx = q.x - b.x, dy = q.y - b.y;
    final bh = -(dx * vx + dy * vy); // half the linear coefficient
    final c = dx * dx + dy * dy - _r * _r;
    double t;
    if (c <= 0) {
      if (bh >= 0) continue;
      t = 0.0;
    } else {
      if (bh >= 0) continue;
      final aa = vx * vx + vy * vy;
      final disc = bh * bh - aa * c;
      if (disc <= 0) continue;
      t = c / (-bh + sqrt(disc));
    }
    if (t > bestT || (best != null && t == bestT)) continue;
    final nx = dx - vx * t, ny = dy - vy * t;
    final nl = sqrt(nx * nx + ny * ny);
    bestT = t;
    best = PoolEdgeHit(t, PoolEdgeKind.jaw, q.pocket, nx / nl, ny / nl);
  }

  for (final k in g.captures) {
    final dx = b.x - k.x, dy = b.y - k.y;
    final bh = dx * vx + dy * vy;
    final c = dx * dx + dy * dy - k.r * k.r;
    double t;
    if (c <= 0) {
      t = 0.0;
    } else {
      if (bh >= 0) continue;
      final aa = vx * vx + vy * vy;
      final disc = bh * bh - aa * c;
      if (disc <= 0) continue;
      t = c / (-bh + sqrt(disc));
    }
    if (t > bestT || (best != null && t == bestT)) continue;
    final sp = sqrt(vx * vx + vy * vy);
    bestT = t;
    best = PoolEdgeHit(t, PoolEdgeKind.pocket, k.pocket, vx / sp, vy / sp);
  }
  return best;
}

/// Resolves a ball against a cushion, jaw or point whose normal (from the
/// ball into the edge) is ([nx], [ny]); returns the closing speed, 0 when
/// the ball was not moving into the edge (nothing is changed then).
///
/// Han (2005) in the cushion's frame, `x'` into the cushion, `y' = ẑ × x'`
/// (Spec §3.5). A jaw or a point is the same model with `e × jawScale`.
double poolCushionCollide(
  PoolBody b,
  double nx,
  double ny,
  PoolPhysics p, {
  required bool jaw,
}) {
  var vx = b.vx * nx + b.vy * ny;
  if (vx <= 0) return 0.0;
  final closing = vx;
  var vy = -b.vx * ny + b.vy * nx;
  var wx = b.wx * nx + b.wy * ny;
  var wy = -b.wx * ny + b.wy * nx;
  var wz = b.wz;

  final sn = p.noseSin, cs = p.noseCos;
  final sx = vx * sn + _r * wy;
  final sy = -vy - _r * wz * cs + _r * wx * sn;
  final c = vx * cs;
  var e = p.eCushion - p.eCushionPerSpeed * vx;
  if (e < p.eCushionFloor) e = p.eCushionFloor;
  if (jaw) e *= p.jawScale;
  final normal = (1 + e) * c;

  final s = sqrt(sx * sx + sy * sy);
  final double px, py, pz;
  if (s / 3.5 <= normal) {
    // Sticking: the slip is stopped.
    px = -(sx / 3.5) * sn - normal * cs;
    py = sy / 3.5;
    pz = (sx / 3.5) * cs - normal * sn;
  } else {
    // Sliding: friction muCushion of the normal impulse, against the slip.
    final f = p.muCushion * normal;
    final ux = sx / s, uy = sy / s;
    px = -f * ux * sn - normal * cs;
    py = f * uy;
    pz = f * ux * cs - normal * sn;
  }

  vx += px;
  vy += py;
  // A ball spun hard enough against the cushion can come out of Han's
  // impulse still moving into it; the cushion stops that part (it only
  // takes energy away) so the next search does not meet the same contact
  // again at time 0.
  if (vx > 0) vx = 0.0;
  wx -= 2.5 * py * sn / _r;
  wy += 2.5 * (px * sn - pz * cs) / _r;
  wz += 2.5 * py * cs / _r;

  b
    ..vx = vx * nx - vy * ny
    ..vy = vx * ny + vy * nx
    ..wx = wx * nx - wy * ny
    ..wy = wx * ny + wy * nx
    ..wz = wz;
  return closing;
}
