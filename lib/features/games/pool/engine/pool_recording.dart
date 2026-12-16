// The recording: reduce, encode, decode and replay (Spec §4.2, §4.3).
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable;

import 'pool_types.dart';

/// Spec §4.3's limits.
const int poolMaxRecordingBytes = 16384;
const int poolMaxEvents = 600;
const int poolMaxKeyframes = 2400;
const int poolMaxDurationMs = 30000;

/// How long a pocketed ball takes to sink on screen.
const int poolSinkMs = 180;

const int _header = 9;

/// Keeps the first and last frame, every frame at a time in [keepAtMs], and
/// between those only the frames needed so that no dense frame is more than
/// [toleranceU] from the straight line, in time, between its kept
/// neighbours (the line the replay draws). Recursive splitting at the worst
/// frame, without recursion.
List<PoolKeyframe> poolReduce(
  List<PoolKeyframe> dense,
  Set<int> keepAtMs, {
  int toleranceU = 10,
}) {
  final n = dense.length;
  if (n <= 2) return List.of(dense);
  final keep = List<bool>.filled(n, false);
  keep[0] = true;
  keep[n - 1] = true;
  for (var i = 1; i < n - 1; i++) {
    if (keepAtMs.contains(dense[i].tMs)) keep[i] = true;
  }
  final tol2 = (toleranceU * toleranceU).toDouble();

  // Every span between neighbouring kept frames, split where it is worst.
  final stack = <int>[];
  var a = 0;
  for (var i = 1; i < n; i++) {
    if (keep[i]) {
      stack
        ..add(a)
        ..add(i);
      a = i;
    }
  }
  while (stack.isNotEmpty) {
    final hi = stack.removeLast();
    final lo = stack.removeLast();
    if (hi - lo < 2) continue;
    final f0 = dense[lo], f1 = dense[hi];
    final span = (f1.tMs - f0.tMs).toDouble();
    var worst = tol2;
    var at = -1;
    for (var i = lo + 1; i < hi; i++) {
      final f = dense[i];
      final k = (f.tMs - f0.tMs) / span;
      final dx = f.x - (f0.x + (f1.x - f0.x) * k);
      final dy = f.y - (f0.y + (f1.y - f0.y) * k);
      final d = dx * dx + dy * dy;
      if (d > worst) {
        worst = d;
        at = i;
      }
    }
    if (at < 0) continue;
    keep[at] = true;
    stack
      ..add(lo)
      ..add(at)
      ..add(at)
      ..add(hi);
  }
  return [
    for (var i = 0; i < n; i++)
      if (keep[i]) dense[i],
  ];
}

/// The recording's bytes, little-endian (Spec §4.2). Writes what it is given;
/// [poolDecode] is where the limits are enforced.
Uint8List poolEncode(PoolRecording r) {
  var size = _header + 6 * r.events.length;
  for (final t in r.tracks) {
    size += 3 + 6 * t.frames.length;
  }
  final out = ByteData(size);
  var o = 0;
  void u8(int v) {
    if (v < 0 || v > 0xFF) throw ArgumentError.value(v, 'u8');
    out.setUint8(o, v);
    o += 1;
  }

  void u16(int v) {
    if (v < 0 || v > 0xFFFF) throw ArgumentError.value(v, 'u16');
    out.setUint16(o, v, Endian.little);
    o += 2;
  }

  void i16(int v) {
    if (v < -0x8000 || v > 0x7FFF) throw ArgumentError.value(v, 'i16');
    out.setInt16(o, v, Endian.little);
    o += 2;
  }

  u8(0x50); // 'P'
  u8(0x38); // '8'
  u8(r.format);
  u8(r.engine);
  u16(r.durationMs);
  u16(r.events.length);
  u8(r.tracks.length);
  for (final e in r.events) {
    u16(e.tMs);
    u8(e.kind.index + 1);
    u8(e.a);
    u8(e.b);
    u8(e.force);
  }
  for (final t in r.tracks) {
    u8(t.ball);
    u16(t.frames.length);
    for (final f in t.frames) {
      u16(f.tMs);
      i16(f.x);
      i16(f.y);
    }
  }
  return out.buffer.asUint8List();
}

/// Reads a recording, refusing ([FormatException]) anything Spec §4.2–4.3
/// does not allow: a wrong magic, format or engine; a size that does not
/// match its counts exactly; more than 600 events, 2,400 keyframes or
/// 30,000 ms; times that go backwards or past the duration; an unknown kind;
/// a ball over 15; a rail over 4; a pocket over 5; a ball with two tracks.
PoolRecording poolDecode(Uint8List bytes) {
  Never bad(String why) => throw FormatException('pool recording: $why');
  if (bytes.length > poolMaxRecordingBytes) bad('too large');
  if (bytes.length < _header) bad('too short');
  final d = ByteData.sublistView(bytes);
  if (d.getUint8(0) != 0x50 || d.getUint8(1) != 0x38) bad('magic');
  final format = d.getUint8(2), engine = d.getUint8(3);
  if (format != 1) bad('format');
  if (engine != 1) bad('engine');
  final duration = d.getUint16(4, Endian.little);
  if (duration > poolMaxDurationMs) bad('duration');
  final eventCount = d.getUint16(6, Endian.little);
  if (eventCount > poolMaxEvents) bad('events');
  final trackCount = d.getUint8(8);
  if (trackCount > 16) bad('tracks');

  var o = _header;
  void need(int n) {
    if (o + n > bytes.length) bad('short');
  }

  final events = <PoolEvent>[];
  var lastT = 0;
  for (var i = 0; i < eventCount; i++) {
    need(6);
    final t = d.getUint16(o, Endian.little);
    final kind = d.getUint8(o + 2);
    final a = d.getUint8(o + 3), b = d.getUint8(o + 4);
    final force = d.getUint8(o + 5);
    o += 6;
    if (t > duration) bad('event after the end');
    if (t < lastT) bad('events out of order');
    lastT = t;
    if (a > 15) bad('ball');
    switch (kind) {
      case 1:
        if (b > 15 || a >= b) bad('ball pair');
      case 2:
        if (b > 4) bad('rail');
      case 3:
        if (b > 5) bad('pocket');
      default:
        bad('kind');
    }
    events.add(PoolEvent(t, PoolEventKind.values[kind - 1], a, b, force));
  }

  final tracks = <PoolTrack>[];
  final seen = <int>{};
  var keyframes = 0;
  for (var i = 0; i < trackCount; i++) {
    need(3);
    final ball = d.getUint8(o);
    final n = d.getUint16(o + 1, Endian.little);
    o += 3;
    if (ball > 15) bad('track ball');
    if (!seen.add(ball)) bad('two tracks');
    if (n == 0) bad('empty track');
    keyframes += n;
    if (keyframes > poolMaxKeyframes) bad('keyframes');
    need(6 * n);
    final frames = <PoolKeyframe>[];
    var prev = -1;
    for (var k = 0; k < n; k++) {
      final t = d.getUint16(o, Endian.little);
      final x = d.getInt16(o + 2, Endian.little);
      final y = d.getInt16(o + 4, Endian.little);
      o += 6;
      if (t > duration) bad('keyframe after the end');
      if (t <= prev) bad('keyframes out of order');
      prev = t;
      frames.add(PoolKeyframe(t, x, y));
    }
    tracks.add(PoolTrack(ball, List.unmodifiable(frames)));
  }
  if (o != bytes.length) bad('trailing bytes');
  return PoolRecording(
    format: format,
    engine: engine,
    durationMs: duration,
    events: List.unmodifiable(events),
    tracks: List.unmodifiable(tracks),
  );
}

/// FNV-1a (32-bit) of [bytes]: the recording's fingerprint for the lab's
/// Determinism check. The multiply is split so no step exceeds 2^41.
int poolHash(Uint8List bytes) {
  var h = 0x811c9dc5;
  for (final b in bytes) {
    h ^= b;
    // h × 0x01000193 mod 2^32 = h × 0x193 + (h's low byte) << 24.
    h = (h * 0x193 + ((h & 0xff) << 24)) & 0xffffffff;
  }
  return h;
}

/// A ball as the replay draws it at a moment, in metres; [sunk] runs 0…1
/// over the 180 ms after its capture.
@immutable
class PoolBallView {
  const PoolBallView(this.id, this.x, this.y, this.sunk);

  final int id;
  final double x, y;
  final double sunk;

  @override
  String toString() => 'PoolBallView($id, $x, $y, $sunk)';
}

/// Plays a recording: every ball on the straight line between its two
/// neighbouring keyframes. Both phones use this, so both draw the same.
class PoolReplay {
  PoolReplay(List<PoolBallAt> before, this.recording)
    : _before = [...before]..sort((a, b) => a.id.compareTo(b.id)) {
    for (final t in recording.tracks) {
      _tracks[t.ball] = t.frames;
    }
    var end = recording.durationMs;
    for (final e in recording.events) {
      if (e.kind == PoolEventKind.pocketed) {
        _sunkAt[e.a] = e.tMs;
        if (e.tMs + poolSinkMs > end) end = e.tMs + poolSinkMs;
      }
    }
    durationMs = end;
    after = recording.ballsAfter(_before);
  }

  final PoolRecording recording;
  final List<PoolBallAt> _before;
  final Map<int, List<PoolKeyframe>> _tracks = {};
  final Map<int, int> _sunkAt = {};

  /// The recording's length, and the last pocketed ball's sinking.
  late final int durationMs;

  /// The table at the end: [PoolRecording.ballsAfter].
  late final List<PoolBallAt> after;

  /// Every ball still to be drawn at [tMs], in id order.
  List<PoolBallView> at(double tMs) {
    final out = <PoolBallView>[];
    for (final b in _before) {
      var sunk = 0.0;
      final te = _sunkAt[b.id];
      if (te != null) {
        if (tMs >= te + poolSinkMs) continue;
        if (tMs > te) sunk = (tMs - te) / poolSinkMs;
      }
      final frames = _tracks[b.id];
      if (frames == null) {
        out.add(
          PoolBallView(
            b.id,
            b.x / poolUnitsPerMetre,
            b.y / poolUnitsPerMetre,
            sunk,
          ),
        );
        continue;
      }
      final (x, y) = _sample(frames, tMs);
      out.add(PoolBallView(b.id, x, y, sunk));
    }
    return out;
  }

  /// The events with `fromMs < t ≤ toMs`, in order.
  Iterable<PoolEvent> eventsIn(double fromMs, double toMs) =>
      recording.events.where((e) => e.tMs > fromMs && e.tMs <= toMs);

  static (double, double) _sample(List<PoolKeyframe> f, double t) {
    if (t <= f.first.tMs) {
      return (f.first.x / poolUnitsPerMetre, f.first.y / poolUnitsPerMetre);
    }
    if (t >= f.last.tMs) {
      return (f.last.x / poolUnitsPerMetre, f.last.y / poolUnitsPerMetre);
    }
    // The last frame at or before t.
    var lo = 0, hi = f.length - 1;
    while (hi - lo > 1) {
      final mid = (lo + hi) >> 1;
      if (f[mid].tMs <= t) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final a = f[lo], b = f[hi];
    final k = (t - a.tMs) / (b.tMs - a.tMs);
    return (
      (a.x + (b.x - a.x) * k) / poolUnitsPerMetre,
      (a.y + (b.y - a.y) * k) / poolUnitsPerMetre,
    );
  }
}
