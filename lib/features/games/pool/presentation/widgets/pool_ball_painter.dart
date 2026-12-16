import 'dart:math' as math;
import 'dart:typed_data';

import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/material.dart';

import 'pool_table_painter.dart';

/// The balls in the games' printed style (Spec §2, §9): flat colour, one
/// soft highlight, a light rim, a contact shadow. Each ball carries a turn
/// (a 3×3 rotation, row-major, world from ball) that the table view rolls
/// by the distance moved, so the band and the number roll with the ball.
///
/// The ball is seen from above: world x right, y up the screen (the foot),
/// z towards the viewer. In the ball's own frame the number spot is on +z
/// and a stripe's band runs round the x axis, through the spot.

/// How far round the band reaches either side of its middle (sin 30°).
const double _bandHalf = 0.5;

/// The number spot's size: the cos of its angular radius.
const double _spotCos = 0.89;

/// Below this radius (px) the number is left out: it could not be read.
const double _numberMinRadius = 10;

void paintPoolBall(
  Canvas canvas,
  Offset centre,
  double radius,
  int id, {
  required Float64List turn,
  double sunk = 0,
}) {
  final k = sunk.clamp(0.0, 1.0);
  final r = radius * (1 - 0.4 * k);

  // The contact shadow, a little below and right (the lamp is above left).
  canvas.drawCircle(
    centre + Offset(0.12 * r, 0.2 * r),
    r,
    Paint()..color = Color.fromRGBO(0, 0, 0, 0.38 * (1 - k)),
  );

  final colour = PoolLook.ball(id);
  canvas.drawCircle(centre, r, Paint()..color = colour);

  // Columns of the turn: where the ball's own axes point now.
  final band = (turn[0], turn[3], turn[6]);
  final spot = (turn[2], turn[5], turn[8]);
  final white = Paint()..color = PoolLook.ball(0);

  if (id >= 9) {
    // A stripe: white everywhere but the band.
    for (final axis in [band, (-band.$1, -band.$2, -band.$3)]) {
      final cap = _cap(axis, _bandHalf, centre, r);
      if (cap != null) canvas.drawPath(cap, white);
    }
  }
  if (id != 0) {
    final cap = _cap(spot, _spotCos, centre, r);
    if (cap != null) canvas.drawPath(cap, white);
    // The number, while the spot faces the viewer enough to read it.
    if (radius >= _numberMinRadius && spot.$3 > 0.7) {
      final at =
          centre + Offset(spot.$1 * r * _spotCos, -spot.$2 * r * _spotCos);
      final text = _number(id, r * 0.5);
      text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
    }
  }

  // One soft highlight, fixed: the lamp does not turn with the ball.
  canvas.drawCircle(
    centre,
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.38, -0.42),
        radius: 0.55,
        colors: const [Color(0x73FFFFFF), Color(0x00FFFFFF)],
      ).createShader(Rect.fromCircle(center: centre, radius: r)),
  );

  // The rim, so no ball is found by its hue alone.
  final rimWidth = math.max(1.0, 0.09 * r);
  canvas.drawCircle(
    centre,
    r - rimWidth / 2,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rimWidth
      ..color = PoolLook.rim,
  );

  if (k > 0) {
    canvas.drawCircle(
      centre,
      r,
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.6 * k),
    );
  }
}

/// The turn after rolling [dxM], [dyM] metres along the cloth without
/// slipping: a turn of distance / R about the axis z × the way travelled.
/// (UI code: trigonometry is allowed here, not in the engine.)
Float64List poolRolled(Float64List turn, double dxM, double dyM) {
  final d = math.sqrt(dxM * dxM + dyM * dyM);
  if (d == 0) return Float64List.fromList(turn);
  final kx = -dyM / d, ky = dxM / d; // kz = 0
  final angle = d / poolBallRadius;
  final c = math.cos(angle), s = math.sin(angle), t = 1 - c;
  // Rodrigues, with k = (kx, ky, 0).
  final rot = [
    c + t * kx * kx, t * kx * ky, s * ky, //
    t * kx * ky, c + t * ky * ky, -s * kx,
    -s * ky, s * kx, c,
  ];
  final out = Float64List(9);
  for (var i = 0; i < 3; i++) {
    for (var j = 0; j < 3; j++) {
      out[i * 3 + j] =
          rot[i * 3] * turn[j] +
          rot[i * 3 + 1] * turn[3 + j] +
          rot[i * 3 + 2] * turn[6 + j];
    }
  }
  return out;
}

/// The part of the sphere with `n · axis ≥ level` that faces the viewer,
/// as a path on the screen; null when none of it does.
Path? _cap((double, double, double) axis, double level, Offset o, double r) {
  final (cx, cy, cz) = axis;
  final rho = math.sqrt(1 - level * level);
  // Two unit vectors across the axis.
  final (ax, ay, az) = cx.abs() < 0.9 ? (1.0, 0.0, 0.0) : (0.0, 1.0, 0.0);
  var e1x = ay * cz - az * cy, e1y = az * cx - ax * cz, e1z = ax * cy - ay * cx;
  final n1 = math.sqrt(e1x * e1x + e1y * e1y + e1z * e1z);
  e1x /= n1;
  e1y /= n1;
  e1z /= n1;
  final e2x = cy * e1z - cz * e1y;
  final e2y = cz * e1x - cx * e1z;
  final e2z = cx * e1y - cy * e1x;

  Offset at(double th) {
    final ct = math.cos(th), st = math.sin(th);
    final x = level * cx + rho * (ct * e1x + st * e2x);
    final y = level * cy + rho * (ct * e1y + st * e2y);
    return o + Offset(x * r, -y * r);
  }

  // Where the edge of the cap crosses the limb (z = 0).
  final a = rho * e1z, b = rho * e2z;
  final m = math.sqrt(a * a + b * b);
  final q = -level * cz;
  const n = 36;
  final path = Path();
  if (m < 1e-12 || q.abs() >= m) {
    if (level * cz + m <= 0) return null; // all of it behind
    path.moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < n; i++) {
      final p = at(2 * math.pi * i / n);
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }
  final phi = math.atan2(b, a);
  final delta = math.acos(q / m);
  // The edge that faces the viewer runs from phi − delta to phi + delta.
  for (var i = 0; i <= n; i++) {
    final p = at(phi - delta + 2 * delta * i / n);
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  // Back along the limb, the way that lies inside the cap.
  final start = at(phi - delta), end = at(phi + delta);
  final b0 = math.atan2(-(start.dy - o.dy), start.dx - o.dx);
  final b1 = math.atan2(-(end.dy - o.dy), end.dx - o.dx);
  // Going from b1 to b0, one way or the other round.
  var sweep = b0 - b1;
  while (sweep <= 0) {
    sweep += 2 * math.pi;
  }
  final mid = b1 + sweep / 2;
  if (math.cos(mid) * cx + math.sin(mid) * cy < level) {
    sweep -= 2 * math.pi;
  }
  for (var i = 1; i < n; i++) {
    final beta = b1 + sweep * i / n;
    path.lineTo(o.dx + math.cos(beta) * r, o.dy - math.sin(beta) * r);
  }
  return path..close();
}

final Map<(int, int), TextPainter> _numbers = {};

TextPainter _number(int id, double size) {
  final key = (id, (size * 2).round());
  return _numbers[key] ??= TextPainter(
    text: TextSpan(
      text: '$id',
      style: TextStyle(
        color: const Color(0xFF111111),
        fontSize: key.$2 / 2,
        // Roboto on Android (and in tests); the system font elsewhere.
        fontFamily: 'Roboto',
        fontWeight: FontWeight.w800,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
}
