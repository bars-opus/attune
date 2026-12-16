// The engine's types: units, ids, the input of a shot and its recording
// (Spec §3.1, §4).
//
// Inside the engine everything is SI (metres, seconds, radians). On the wire
// and at rest a position is an integer in u (0.05 mm) and a time an integer
// in milliseconds.
import 'package:flutter/foundation.dart' show immutable;

/// Metres in one u.
const double poolUnit = 5e-5;

/// u in one metre. Converting with this (exact) number keeps a whole u a
/// whole u after a round trip.
const double poolUnitsPerMetre = 20000.0;

/// The ball's radius in metres (571.5 u).
const double poolBallRadius = 0.028575;

/// The cue ball's id and the 8's.
const int poolCue = 0, poolEight = 8;

enum PoolGroup { solids, stripes }

/// 1–7 solids, 9–15 stripes; the cue ball and the 8 belong to nobody.
PoolGroup? poolGroupOf(int ball) {
  if (ball >= 1 && ball <= 7) return PoolGroup.solids;
  if (ball >= 9 && ball <= 15) return PoolGroup.stripes;
  return null;
}

/// One ball while a shot runs, in metres, metres per second and radians per
/// second. `wx, wy` roll the ball; `wz` is side spin.
class PoolBody {
  PoolBody(this.id, this.x, this.y);

  final int id;
  double x, y;
  double vx = 0, vy = 0;
  double wx = 0, wy = 0, wz = 0;
  bool onTable = true;
}

/// A ball at rest, in u.
@immutable
class PoolBallAt {
  const PoolBallAt(this.id, this.x, this.y);

  final int id, x, y;

  @override
  bool operator ==(Object other) =>
      other is PoolBallAt && other.id == id && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(id, x, y);

  @override
  String toString() => 'PoolBallAt($id, $x, $y)';
}

/// What the shooter did, in integers (Spec §4.1).
@immutable
class PoolShotInput {
  const PoolShotInput({
    required this.place,
    required this.aimX,
    required this.aimY,
    required this.power,
    required this.spinA,
    required this.spinB,
    this.call,
  });

  /// Where the cue ball was put down, in u; given exactly with ball in hand.
  final (int, int)? place;

  /// The aim, any non-zero vector with `|ax|, |ay| ≤ 1 000 000`.
  final int aimX, aimY;

  /// 1…1000.
  final int power;

  /// The tip's offset in thousandths of R: `a` right, `b` up;
  /// `a² + b² ≤ 500²`.
  final int spinA, spinB;

  /// The pocket called for the 8, 0…5.
  final int? call;

  static const int maxAim = 1000000;
  static const int maxSpin = 500;

  /// Null when the input is in range; otherwise what is out of range.
  String? get problem {
    if (power < 1 || power > 1000) return 'power';
    if (aimX == 0 && aimY == 0) return 'aim';
    if (aimX.abs() > maxAim || aimY.abs() > maxAim) return 'aim';
    if (spinA * spinA + spinB * spinB > maxSpin * maxSpin) return 'spin';
    final c = call;
    if (c != null && (c < 0 || c > 5)) return 'call';
    return null;
  }

  Map<String, Object?> toJson() => {
    'place': place == null ? null : [place!.$1, place!.$2],
    'aim': [aimX, aimY],
    'power': power,
    'spin': [spinA, spinB],
    'call': call,
  };

  /// Throws [FormatException] when a field has the wrong shape.
  factory PoolShotInput.fromJson(Map<String, Object?> json) {
    (int, int) pair(Object? v, String name) {
      if (v is List && v.length == 2 && v[0] is int && v[1] is int) {
        return (v[0] as int, v[1] as int);
      }
      throw FormatException('pool input: $name');
    }

    int integer(Object? v, String name) {
      if (v is int) return v;
      throw FormatException('pool input: $name');
    }

    final place = json['place'];
    final call = json['call'];
    final aim = pair(json['aim'], 'aim');
    final spin = pair(json['spin'], 'spin');
    return PoolShotInput(
      place: place == null ? null : pair(place, 'place'),
      aimX: aim.$1,
      aimY: aim.$2,
      power: integer(json['power'], 'power'),
      spinA: spin.$1,
      spinB: spin.$2,
      call: call == null ? null : integer(call, 'call'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PoolShotInput &&
      other.place == place &&
      other.aimX == aimX &&
      other.aimY == aimY &&
      other.power == power &&
      other.spinA == spinA &&
      other.spinB == spinB &&
      other.call == call;

  @override
  int get hashCode => Object.hash(place, aimX, aimY, power, spinA, spinB, call);

  @override
  String toString() => 'PoolShotInput(${toJson()})';
}

/// Wire kinds 1, 2, 3.
enum PoolEventKind { ballBall, cushion, pocketed }

/// One thing that happened in a shot (Spec §4.2).
///
/// `ballBall`: `a < b`. `cushion`: `a` the ball, `b` rail 0–3 (bottom,
/// right, top, left) or 4 for a jaw or a mouth point. `pocketed`: `a` the
/// ball, `b` the pocket 0–5. `force = min(255, round(32 × speed))`.
@immutable
class PoolEvent {
  const PoolEvent(this.tMs, this.kind, this.a, this.b, this.force);

  final int tMs;
  final PoolEventKind kind;
  final int a, b, force;

  @override
  bool operator ==(Object other) =>
      other is PoolEvent &&
      other.tMs == tMs &&
      other.kind == kind &&
      other.a == a &&
      other.b == b &&
      other.force == force;

  @override
  int get hashCode => Object.hash(tMs, kind, a, b, force);

  @override
  String toString() => 'PoolEvent($tMs, ${kind.name}, $a, $b, $force)';
}

/// A ball's place at a time, in ms and u.
@immutable
class PoolKeyframe {
  const PoolKeyframe(this.tMs, this.x, this.y);

  final int tMs, x, y;

  @override
  bool operator ==(Object other) =>
      other is PoolKeyframe && other.tMs == tMs && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(tMs, x, y);

  @override
  String toString() => 'PoolKeyframe($tMs, $x, $y)';
}

/// The reduced path of one ball that moved.
@immutable
class PoolTrack {
  const PoolTrack(this.ball, this.frames);

  final int ball;
  final List<PoolKeyframe> frames;

  @override
  bool operator ==(Object other) =>
      other is PoolTrack &&
      other.ball == ball &&
      _listEquals(other.frames, frames);

  @override
  int get hashCode => Object.hash(ball, Object.hashAll(frames));
}

/// One shot as both phones draw it (Spec §4.2).
@immutable
class PoolRecording {
  const PoolRecording({
    this.format = 1,
    this.engine = 1,
    required this.durationMs,
    required this.events,
    required this.tracks,
  });

  final int format, engine, durationMs;
  final List<PoolEvent> events;
  final List<PoolTrack> tracks;

  /// The table after the shot: each ball at its track's last keyframe (or
  /// where it was), pocketed balls gone, in id order.
  List<PoolBallAt> ballsAfter(List<PoolBallAt> before) {
    final pocketed = {
      for (final e in events)
        if (e.kind == PoolEventKind.pocketed) e.a,
    };
    final ends = {
      for (final t in tracks)
        if (t.frames.isNotEmpty) t.ball: t.frames.last,
    };
    final out = <PoolBallAt>[];
    for (final b in before) {
      if (pocketed.contains(b.id)) continue;
      final end = ends[b.id];
      out.add(end == null ? b : PoolBallAt(b.id, end.x, end.y));
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is PoolRecording &&
      other.format == format &&
      other.engine == engine &&
      other.durationMs == durationMs &&
      _listEquals(other.events, events) &&
      _listEquals(other.tracks, tracks);

  @override
  int get hashCode => Object.hash(
    format,
    engine,
    durationMs,
    Object.hashAll(events),
    Object.hashAll(tracks),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
