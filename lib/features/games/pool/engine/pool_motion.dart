// The stroke and the cloth (Spec §3.2, §3.3).
import 'dart:math' show sqrt;

import 'pool_table.dart';
import 'pool_types.dart';

const double _r = poolBallRadius;

/// Sets the cue ball's velocity and spin from the input (Spec §3.2).
///
/// Launch speed `(vMin + (vMax − vMin)·p²)·(1 − 0.2·(a² + b²))`, direction
/// the aim pushed away from the side by squirt, follow or draw about
/// `ẑ × d`, side spin about `z`.
void poolStrike(PoolBody cue, PoolShotInput input, PoolPhysics p) {
  final pw = input.power / 1000.0;
  final a = input.spinA / 1000.0;
  final b = input.spinB / 1000.0;
  final v0 =
      (p.vMin + (p.vMax - p.vMin) * pw * pw) * (1 - 0.2 * (a * a + b * b));

  final ax = input.aimX.toDouble(), ay = input.aimY.toDouble();
  final len = sqrt(ax * ax + ay * ay);
  var dx = ax / len, dy = ay / len;
  if (p.squirt != 0 && a != 0) {
    // perp(d) = (dy, −dx), the shooter's right: a right-hand tip pushes the
    // ball to the left.
    final k = p.squirt * a;
    final sx = dx - k * dy, sy = dy + k * dx;
    final sl = sqrt(sx * sx + sy * sy);
    dx = sx / sl;
    dy = sy / sl;
  }

  cue
    ..vx = v0 * dx
    ..vy = v0 * dy;
  // Follow or draw about ẑ × d = (−dy, dx); b = 0.4 is natural roll.
  final roll = 2.5 * v0 * b / _r;
  cue
    ..wx = -dy * roll
    ..wy = dx * roll
    ..wz = -2.5 * v0 * a / _r;
}

/// One step of the cloth for a ball, [dt] seconds (Spec §3.3). Changes the
/// velocity and the spin; the shot loop moves the ball.
void poolCloth(PoolBody b, PoolPhysics p, double dt) {
  final ux = b.vx - _r * b.wy;
  final uy = b.vy + _r * b.wx;
  final us = sqrt(ux * ux + uy * uy);
  final slide = p.muSlide * p.g * dt;

  if (us > 3.5 * slide) {
    // Sliding: friction against the slip, whose direction does not change.
    final nx = ux / us, ny = uy / us;
    b
      ..vx -= slide * nx
      ..vy -= slide * ny
      ..wx -= 2.5 * slide * ny / _r
      ..wy += 2.5 * slide * nx / _r;
  } else {
    if (us != 0) {
      // The slip ends inside this step: the rolling velocity that keeps the
      // angular momentum about the contact point.
      final vx = (5 * b.vx + 2 * _r * b.wy) / 7;
      final vy = (5 * b.vy - 2 * _r * b.wx) / 7;
      b
        ..vx = vx
        ..vy = vy;
    }
    // Rolling: |v| falls by muRoll·g·dt, to exactly 0.
    final s = sqrt(b.vx * b.vx + b.vy * b.vy);
    final roll = p.muRoll * p.g * dt;
    if (s <= roll) {
      b
        ..vx = 0.0
        ..vy = 0.0;
    } else {
      final k = (s - roll) / s;
      b
        ..vx *= k
        ..vy *= k;
    }
    b
      ..wx = b.vy == 0 ? 0.0 : -b.vy / _r
      ..wy = b.vx == 0 ? 0.0 : b.vx / _r;
  }

  // Side spin dies on its own, to exactly 0.
  final spin = p.spinDecel * dt;
  if (b.wz > spin) {
    b.wz -= spin;
  } else if (b.wz < -spin) {
    b.wz += spin;
  } else {
    b.wz = 0.0;
  }
}

/// Kinetic energy per unit mass: `½v² + ½·0.4R²·ω²`.
double poolEnergy(PoolBody b) =>
    0.5 * (b.vx * b.vx + b.vy * b.vy) +
    0.2 * _r * _r * (b.wx * b.wx + b.wy * b.wy + b.wz * b.wz);

/// Exactly still: no velocity and no spin of any kind. Exact zeros end a
/// shot; there is no "nearly stopped".
bool poolAtRest(PoolBody b) =>
    b.vx == 0 && b.vy == 0 && b.wz == 0 && b.wx == 0 && b.wy == 0;
