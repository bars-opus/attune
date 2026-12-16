import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/foundation.dart';

/// Why a first ball may not be hit (Spec §6's `wrong_ball_first`, told
/// before the shot). The status row says each in words (`PoolStrings`).
enum PoolRefusal {
  /// The table is open and the first ball is the 8.
  eightOnOpenTable,

  /// The first ball is not of my group (the 8 included, while I still have
  /// balls).
  notMyGroup,

  /// I am on the 8 and the first ball is another.
  notTheEight,
}

/// The shot being lined up, as pure values (Spec §8.2): the gestures and
/// the step controls turn it; [toInput] makes it the integers the engine
/// and the server take.
///
/// The direction is a unit vector in table coordinates (x right, y towards
/// the foot). [power] runs 0…1; [spinA] and [spinB] are thousandths of the
/// radius, inside half of it.
@immutable
class PoolAim {
  const PoolAim({
    this.dirX = 0,
    this.dirY = 1,
    this.power = 0,
    this.spinA = 0,
    this.spinB = 0,
    this.place,
    this.call,
  });

  final double dirX, dirY;
  final double power;
  final int spinA, spinB;

  /// Where the cue ball is put down with ball in hand, in u.
  final (int, int)? place;

  /// The pocket called for the 8.
  final int? call;

  /// The fine-aim ruler: degrees per dp dragged.
  static const double rulerDegreesPerDp = 0.05;

  /// A pull under this share of the strip is not drawn (no shot).
  static const double minPower = 0.03;

  /// The spin dot stays inside this share of the radius.
  static const double maxSpin = 0.5;

  bool get drawn => power >= minPower;

  /// The aim from the cue ball towards the finger, both in table metres.
  /// A finger on the cue ball itself says nothing about a direction.
  PoolAim turnedTo((double, double) cue, (double, double) finger) {
    final dx = finger.$1 - cue.$1, dy = finger.$2 - cue.$2;
    final d = math.sqrt(dx * dx + dy * dy);
    if (d <= poolBallRadius) return this;
    return _with(dirX: dx / d, dirY: dy / d);
  }

  /// Turned anticlockwise (as seen, the head at the bottom) by [degrees];
  /// negative turns clockwise.
  PoolAim turnedBy(double degrees) {
    final t = degrees * math.pi / 180;
    final c = math.cos(t), s = math.sin(t);
    final x = dirX * c - dirY * s, y = dirX * s + dirY * c;
    final n = math.sqrt(x * x + y * y);
    return _with(dirX: x / n, dirY: y / n);
  }

  /// The cue pulled back [pulledDp] along a strip [stripDp] long: the whole
  /// strip is full power.
  PoolAim withPull(double pulledDp, double stripDp) {
    final p = stripDp <= 0 ? 0.0 : (pulledDp / stripDp).clamp(0.0, 1.0);
    return _with(power: p);
  }

  /// The tip's offset as a share of the radius (`a` right, `b` up), held
  /// inside [maxSpin] and kept in thousandths.
  PoolAim withSpin(double a, double b) {
    final l = math.sqrt(a * a + b * b);
    if (l > maxSpin) {
      a = a / l * maxSpin;
      b = b / l * maxSpin;
    }
    var ia = (a * 1000).round(), ib = (b * 1000).round();
    const limit = PoolShotInput.maxSpin * PoolShotInput.maxSpin;
    // Rounding may step just outside the circle: walk back in.
    while (ia * ia + ib * ib > limit) {
      if (ia.abs() >= ib.abs()) {
        ia -= ia.sign;
      } else {
        ib -= ib.sign;
      }
    }
    return _with(spinA: ia, spinB: ib);
  }

  PoolAim withPlace((int, int)? at) => PoolAim(
    dirX: dirX,
    dirY: dirY,
    power: power,
    spinA: spinA,
    spinB: spinB,
    place: at,
    call: call,
  );

  PoolAim withCall(int? pocket) => PoolAim(
    dirX: dirX,
    dirY: dirY,
    power: power,
    spinA: spinA,
    spinB: spinB,
    place: place,
    call: pocket,
  );

  /// The shot as the engine and the server take it, or null until it may be
  /// sent: not drawn, no place with ball in hand, no pocket on the 8.
  /// `place` and `call` are given exactly when they are needed.
  PoolShotInput? toInput({required bool needsPlace, required bool needsCall}) {
    if (!drawn) return null;
    if (needsPlace && place == null) return null;
    if (needsCall && call == null) return null;
    var ax = (dirX * PoolShotInput.maxAim).round();
    var ay = (dirY * PoolShotInput.maxAim).round();
    if (ax == 0 && ay == 0) ay = 1;
    ax = ax.clamp(-PoolShotInput.maxAim, PoolShotInput.maxAim);
    ay = ay.clamp(-PoolShotInput.maxAim, PoolShotInput.maxAim);
    return PoolShotInput(
      place: needsPlace ? place : null,
      aimX: ax,
      aimY: ay,
      power: (power * 1000).round().clamp(1, 1000),
      spinA: spinA,
      spinB: spinB,
      call: needsCall ? call : null,
    );
  }

  PoolAim _with({
    double? dirX,
    double? dirY,
    double? power,
    int? spinA,
    int? spinB,
  }) => PoolAim(
    dirX: dirX ?? this.dirX,
    dirY: dirY ?? this.dirY,
    power: power ?? this.power,
    spinA: spinA ?? this.spinA,
    spinB: spinB ?? this.spinB,
    place: place,
    call: call,
  );

  @override
  bool operator ==(Object other) =>
      other is PoolAim &&
      other.dirX == dirX &&
      other.dirY == dirY &&
      other.power == power &&
      other.spinA == spinA &&
      other.spinB == spinB &&
      other.place == place &&
      other.call == call;

  @override
  int get hashCode => Object.hash(dirX, dirY, power, spinA, spinB, place, call);

  @override
  String toString() =>
      'PoolAim(($dirX, $dirY), $power, ($spinA, $spinB), $place, $call)';
}

/// Null when [firstBall] may be the cue ball's first ball; otherwise a
/// [PoolRefusal] name (Spec §6 `wrong_ball_first`). [phase] is the
/// server's: `break`, `open` or `groups`. Not judged on the break; a shot
/// that touches no ball is a different question.
String? poolFirstBallProblem(
  int? firstBall, {
  required String phase,
  required PoolGroup? mine,
  required bool onEight,
}) {
  if (firstBall == null || phase == 'break') return null;
  if (phase == 'groups' && mine != null) {
    if (onEight) {
      return firstBall == poolEight ? null : PoolRefusal.notTheEight.name;
    }
    return poolGroupOf(firstBall) == mine ? null : PoolRefusal.notMyGroup.name;
  }
  return firstBall == poolEight ? PoolRefusal.eightOnOpenTable.name : null;
}

/// The aim that sends [ball] towards [pocket] (the ghost ball: the cue
/// ball's centre one ball behind [ball] on the line from the pocket's
/// capture point through it), keeping [from]'s power, spin, place and
/// call. The cue ball is at `from.place` when there is one, else among
/// [balls]. Null when a ball is in the way ([poolBlocker]), when the cut
/// is too thin to make (90° or more), or when there is no cue ball.
PoolAim? poolAimAt(
  List<PoolBallAt> balls,
  int ball,
  int pocket,
  PoolTable table, {
  required PoolAim from,
}) {
  final line = _line(balls, ball, pocket, table, from.place);
  if (line == null) return null;
  if (poolBlocker(balls, ball, pocket, table, place: from.place) != null) {
    return null;
  }
  final (cue, ghost, target) = line;
  final dx = ghost.$1 - cue.$1, dy = ghost.$2 - cue.$2;
  final d = math.sqrt(dx * dx + dy * dy);
  if (d == 0) return null;
  // The cue ball must arrive from the side away from the pocket.
  final ox = target.$1 - ghost.$1, oy = target.$2 - ghost.$2;
  if (dx * ox + dy * oy <= 0) return null;
  return PoolAim(
    dirX: dx / d,
    dirY: dy / d,
    power: from.power,
    spinA: from.spinA,
    spinB: from.spinB,
    place: from.place,
    call: from.call,
  );
}

/// The first ball in the way of sending [ball] to [pocket]: on the cue
/// ball's way to the ghost ball, then on [ball]'s way to the pocket. Null
/// when both ways are clear. [place] is the cue ball's place with ball in
/// hand.
int? poolBlocker(
  List<PoolBallAt> balls,
  int ball,
  int pocket,
  PoolTable table, {
  (int, int)? place,
}) {
  final line = _line(balls, ball, pocket, table, place);
  if (line == null) return null;
  final (cue, ghost, target) = line;
  final b = balls.firstWhere((x) => x.id == ball);
  final object = (b.x.toDouble(), b.y.toDouble());
  int? first((double, double) from, (double, double) to, Set<int> skip) {
    int? best;
    var bestT = double.infinity;
    for (final o in balls) {
      if (skip.contains(o.id)) continue;
      final t = _hitAlong(from, to, (o.x.toDouble(), o.y.toDouble()));
      if (t != null && t < bestT) {
        bestT = t;
        best = o.id;
      }
    }
    return best;
  }

  return first(cue, ghost, {poolCue, ball}) ??
      first(object, target, {poolCue, ball});
}

/// The cue ball, the ghost ball and the pocket's capture point, in u.
((double, double), (double, double), (double, double))? _line(
  List<PoolBallAt> balls,
  int ball,
  int pocket,
  PoolTable table,
  (int, int)? place,
) {
  if (pocket < 0 || pocket >= table.pockets.length) return null;
  PoolBallAt? b, c;
  for (final x in balls) {
    if (x.id == ball) b = x;
    if (x.id == poolCue) c = x;
  }
  if (b == null || ball == poolCue) return null;
  final cue =
      place != null
          ? (place.$1.toDouble(), place.$2.toDouble())
          : c == null
          ? null
          : (c.x.toDouble(), c.y.toDouble());
  if (cue == null) return null;
  final p = table.pockets[pocket].capture;
  final lx = p.$1 - b.x.toDouble(), ly = p.$2 - b.y.toDouble();
  final l = math.sqrt(lx * lx + ly * ly);
  if (l == 0) return null;
  final ghost = (
    b.x - lx / l * PoolTable.ballDiameterU,
    b.y - ly / l * PoolTable.ballDiameterU,
  );
  return (cue, ghost, (p.$1.toDouble(), p.$2.toDouble()));
}

/// How far along `from → to` (0…1) a ball moving that way first touches a
/// ball at [o]; null when it passes clear.
double? _hitAlong(
  (double, double) from,
  (double, double) to,
  (double, double) o,
) {
  final dx = to.$1 - from.$1, dy = to.$2 - from.$2;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) return null;
  final t = ((o.$1 - from.$1) * dx + (o.$2 - from.$2) * dy) / len2;
  if (t < 0 || t > 1) return null;
  final px = from.$1 + dx * t - o.$1, py = from.$2 + dy * t - o.$2;
  const r = PoolTable.ballDiameterU;
  return px * px + py * py < r * r ? t : null;
}
