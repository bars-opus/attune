import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// The die as a cube, and how a thrown one turns and travels (owner
/// 2026-12-14). Pure: no canvas, no widget. The painter is in
/// snakes_die_tile.dart.
///
/// Axes are the screen's: x to the right, y down, z toward the viewer.

/// A direction or an axis.
typedef SnakesDieAxis = (double x, double y, double z);

/// Which way each face looks on a die that has not been turned: 1 toward
/// the viewer, and opposite faces add up to seven.
SnakesDieAxis snakesDieNormal(int face) => switch (face.clamp(1, 6)) {
  1 => (0, 0, 1),
  2 => (0, 1, 0),
  3 => (1, 0, 0),
  4 => (-1, 0, 0),
  5 => (0, -1, 0),
  _ => (0, 0, -1),
};

/// The face a die turned by [turn] shows the viewer: the one looking most
/// their way.
int snakesDieFaceToward(SnakesDieTurn turn) {
  var best = 1;
  var most = double.negativeInfinity;
  for (var face = 1; face <= 6; face++) {
    final (_, _, z) = turn.apply(snakesDieNormal(face));
    if (z > most) {
      most = z;
      best = face;
    }
  }
  return best;
}

/// A turn in space: a rotation, kept as its 3x3 matrix, row by row.
@immutable
class SnakesDieTurn {
  const SnakesDieTurn._(this._m);

  /// By [angle] (radians) about [axis] (need not be of length one).
  factory SnakesDieTurn.about(SnakesDieAxis axis, double angle) {
    var (x, y, z) = axis;
    final length = math.sqrt(x * x + y * y + z * z);
    if (length == 0 || angle == 0) return identity;
    x /= length;
    y /= length;
    z /= length;
    final c = math.cos(angle);
    final s = math.sin(angle);
    final k = 1 - c;
    return SnakesDieTurn._([
      c + x * x * k, x * y * k - z * s, x * z * k + y * s, //
      y * x * k + z * s, c + y * y * k, y * z * k - x * s, //
      z * x * k - y * s, z * y * k + x * s, c + z * z * k, //
    ]);
  }

  /// The turn that shows [face] to the viewer the right way up: its pips as
  /// the flat face draws them.
  factory SnakesDieTurn.facing(int face) => faceFrame(face).inverse;

  /// From a face's own flat frame (x right, y down, z out of the face) to
  /// the die's: where the face sits on a die that has not been turned.
  static SnakesDieTurn faceFrame(int face) => switch (face.clamp(1, 6)) {
    1 => identity,
    2 => SnakesDieTurn.about((1, 0, 0), -math.pi / 2),
    3 => SnakesDieTurn.about((0, 1, 0), math.pi / 2),
    4 => SnakesDieTurn.about((0, 1, 0), -math.pi / 2),
    5 => SnakesDieTurn.about((1, 0, 0), math.pi / 2),
    _ => SnakesDieTurn.about((0, 1, 0), math.pi),
  };

  static const SnakesDieTurn identity = SnakesDieTurn._([
    1, 0, 0, //
    0, 1, 0, //
    0, 0, 1, //
  ]);

  final List<double> _m;

  /// Row [row], column [column].
  double at(int row, int column) => _m[row * 3 + column];

  /// This turn after [first].
  SnakesDieTurn operator *(SnakesDieTurn first) {
    final a = _m;
    final b = first._m;
    return SnakesDieTurn._([
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++)
          a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c],
    ]);
  }

  SnakesDieTurn get inverse => SnakesDieTurn._([
    _m[0], _m[3], _m[6], //
    _m[1], _m[4], _m[7], //
    _m[2], _m[5], _m[8], //
  ]);

  SnakesDieAxis apply(SnakesDieAxis v) {
    final (x, y, z) = v;
    return (
      _m[0] * x + _m[1] * y + _m[2] * z,
      _m[3] * x + _m[4] * y + _m[5] * z,
      _m[6] * x + _m[7] * y + _m[8] * z,
    );
  }

  /// How far it turns, 0 to pi.
  double get angle =>
      math.acos(((_m[0] + _m[4] + _m[8] - 1) / 2).clamp(-1.0, 1.0));

  /// What it turns about (length one; any axis when it does not turn).
  SnakesDieAxis get axis {
    final theta = angle;
    if (theta < 1e-9) return (1, 0, 0);
    if (math.pi - theta > 1e-4) {
      final s = 2 * math.sin(theta);
      return ((_m[7] - _m[5]) / s, (_m[2] - _m[6]) / s, (_m[3] - _m[1]) / s);
    }
    // A half turn (or nearly): the matrix is 2aaT - I, so the axis is read
    // off its largest diagonal entry, and its sign from the little that is
    // left of the antisymmetric part.
    final xx = (_m[0] + 1) / 2;
    final yy = (_m[4] + 1) / 2;
    final zz = (_m[8] + 1) / 2;
    double x;
    double y;
    double z;
    if (xx >= yy && xx >= zz) {
      x = math.sqrt(xx);
      y = (_m[1] + _m[3]) / (4 * x);
      z = (_m[2] + _m[6]) / (4 * x);
    } else if (yy >= zz) {
      y = math.sqrt(yy);
      x = (_m[1] + _m[3]) / (4 * y);
      z = (_m[5] + _m[7]) / (4 * y);
    } else {
      z = math.sqrt(zz);
      x = (_m[2] + _m[6]) / (4 * z);
      y = (_m[5] + _m[7]) / (4 * z);
    }
    final sign =
        x * (_m[7] - _m[5]) + y * (_m[2] - _m[6]) + z * (_m[3] - _m[1]) < 0
            ? -1.0
            : 1.0;
    final length = math.sqrt(x * x + y * y + z * z);
    return (sign * x / length, sign * y / length, sign * z / length);
  }
}

/// One throw of the die, from the moment it is let go.
///
/// It spins about an axis drawn at random, faster the harder the pull, and
/// flies up from where it was pulled to, comes down and bounces to rest at
/// home ([placeAt], an offset from home; y down). What was rolled is not
/// known when it is let go: it spins on until [land] says, and from then
/// turns down, without a jump, to show that face the right way up.
///
/// Times are seconds since it was let go.
class SnakesDieThrow {
  SnakesDieThrow({
    required double power,
    required math.Random random,
    required this.from,
    required double pulled,
    required double size,
  }) : power = power.clamp(0.0, 1.0) {
    final p = this.power;
    final a = random.nextDouble() * 2 * math.pi;
    // Mostly in the screen's plane, so faces turn over and are seen to.
    _axis = (math.cos(a), math.sin(a), random.nextDouble() * 0.8 - 0.4);
    _speed = 2 * math.pi * (0.6 + 3.4 * p) * (0.9 + random.nextDouble() * 0.2);

    // The flight: up to an apex above home, down, and two or three bounces.
    final gravity = size * 34;
    final apex = size * (0.45 + 0.95 * p);
    final start = math.max(0.0, pulled);
    final up = math.sqrt(2 * gravity * (apex + start));
    _hops.add((
      from: 0.0,
      y: start,
      up: up,
      length: (up + math.sqrt(up * up - 2 * gravity * start)) / gravity,
    ));
    var speed = math.sqrt(2 * gravity * apex) * _bounce;
    while (speed > size * 0.9 && _hops.length < 4) {
      final last = _hops.last;
      _hops.add((
        from: last.from + last.length,
        y: 0.0,
        up: speed,
        length: 2 * speed / gravity,
      ));
      speed *= _bounce;
    }
    _gravity = gravity;
    flightEnd = _hops.last.from + _hops.last.length;
    _drift =
        size *
        0.35 *
        p *
        (0.5 + random.nextDouble() * 0.5) *
        (random.nextBool() ? 1 : -1);
  }

  /// What is kept of the speed at each bounce.
  static const double _bounce = 0.45;

  final double power;

  /// How the die was turned when it was let go.
  final SnakesDieTurn from;

  late final SnakesDieAxis _axis;
  late final double _speed;
  late final double _gravity;
  late final double _drift;
  final List<({double from, double y, double up, double length})> _hops = [];

  /// When the die has come to rest at home.
  late final double flightEnd;

  double? _landAt;
  double _landOver = 0;
  SnakesDieTurn _target = SnakesDieTurn.identity;
  SnakesDieAxis _settleAxis = (1, 0, 0);
  double _settleAngle = 0;

  /// The face it is landing on, once [land] has said.
  int? get landing => _landing;
  int? _landing;

  /// The roll came back at [at]: from then, over [over], the die turns down
  /// to show [face]. Its speed carries on: it turns as many more whole
  /// turns as that speed would have made.
  void land(int face, {required double at, required double over}) {
    final now = turnAt(at);
    _landing = face;
    _target = SnakesDieTurn.facing(face);
    final left = now * _target.inverse;
    _settleAxis = left.axis;
    final least = left.angle;
    // Slowing evenly to a stop from the spin's speed covers speed * over / 2.
    final wanted = _speed * over / 2;
    final more = math.max(0, ((wanted - least) / (2 * math.pi)).round());
    _settleAngle = least + 2 * math.pi * more;
    _landAt = at;
    _landOver = math.max(over, 1e-6);
  }

  bool settledAt(double seconds) {
    final at = _landAt;
    return at != null && seconds >= at + _landOver - 1e-9;
  }

  /// How the die is turned at [seconds].
  SnakesDieTurn turnAt(double seconds) {
    final at = _landAt;
    if (at == null || seconds < at) {
      return SnakesDieTurn.about(_axis, _speed * math.max(0.0, seconds)) * from;
    }
    final s = ((seconds - at) / _landOver).clamp(0.0, 1.0);
    if (s >= 1) return _target;
    final left = (1 - s) * (1 - s);
    return SnakesDieTurn.about(_settleAxis, _settleAngle * left) * _target;
  }

  /// Where the die is at [seconds], from home: y down, so above home is
  /// less than zero.
  Offset placeAt(double seconds) {
    final t = math.max(0.0, seconds);
    if (t >= flightEnd) return Offset.zero;
    var hop = _hops.first;
    for (final next in _hops) {
      if (t >= next.from) hop = next;
    }
    final into = t - hop.from;
    final y = hop.y - hop.up * into + _gravity * into * into / 2;
    final x = _drift * math.sin(math.pi * t / flightEnd);
    return Offset(x, math.min(y, hop.y));
  }
}
