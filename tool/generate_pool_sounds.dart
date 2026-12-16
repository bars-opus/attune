// Generates Pool's sounds, the same way the other games' were: synthesised
// from sine waves, nothing sampled, tiny files, reproducible byte for byte
// from this source (Spec §9).
//
// The cue's leather tip is a short mid knock. Two balls meeting is a bright
// click: soft, or hard with a sharper top and a little more ring (the
// event's force chooses). A cushion is a dull low thud. A ball dropping
// into a pocket is a knock on the lip and a low roll down the pocket.
//
// Run: dart run tool/generate_pool_sounds.dart

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;

/// Every pool clip, by file name: the bytes of a 16-bit mono WAV.
Map<String, Uint8List> poolSounds() => {
  // The cue's tip on the cue ball: a short knock.
  'game_pool_cue.wav': _wav(0.07, (t, d) {
    return 0.5 * _knock(t, 0, 640, 0.012, 0.005) * _fadeOut(t, d);
  }),
  // Two balls meeting gently: a small bright click.
  'game_pool_click_soft.wav': _wav(0.05, (t, d) {
    return 0.32 * _knock(t, 0, 2100, 0.006, 0.003) * _fadeOut(t, d);
  }),
  // Two balls meeting hard: louder, sharper and ringing a little longer.
  'game_pool_click_hard.wav': _wav(0.07, (t, d) {
    final click = _knock(t, 0, 2500, 0.009, 0.004);
    final ring = 0.35 * _sine(t, 3900) * math.exp(-t / 0.012);
    return 0.5 * (click + ring) * _fadeOut(t, d);
  }),
  // A ball reaching a cushion: a dull low thud.
  'game_pool_rail.wav': _wav(0.09, (t, d) {
    return 0.45 * _knock(t, 0, 120, 0.03, 0.012) * _fadeOut(t, d);
  }),
  // A ball dropping into a pocket: a knock on the lip, then a low roll.
  'game_pool_pocket.wav': _wav(0.3, (t, d) {
    final lip = _knock(t, 0, 330, 0.02, 0.008);
    final local = t - 0.04;
    final roll =
        local < 0
            ? 0.0
            : 0.6 *
                (_sine(local, 85) + 0.4 * _sine(local, 131)) *
                math.min(1.0, local / 0.02) *
                math.exp(-local / 0.09);
    return 0.42 * (lip + roll) * _fadeOut(t, d);
  }),
};

void main() {
  Directory('assets/sounds').createSync(recursive: true);
  for (final MapEntry(:key, :value) in poolSounds().entries) {
    File('assets/sounds/$key').writeAsBytesSync(value);
    stdout.writeln('wrote assets/sounds/$key');
  }
}

typedef _Sample = double Function(double t, double duration);

Uint8List _wav(double duration, _Sample sample) {
  final count = (_sampleRate * duration).round();
  final pcm = Int16List(count);
  for (var i = 0; i < count; i++) {
    final value = sample(i / _sampleRate, duration).clamp(-0.68, 0.68);
    pcm[i] = (value * 32767).round();
  }
  final dataSize = pcm.lengthInBytes;
  final bytes =
      ByteData(44 + dataSize)
        ..setUint32(0, 0x52494646, Endian.big)
        ..setUint32(4, 36 + dataSize, Endian.little)
        ..setUint32(8, 0x57415645, Endian.big)
        ..setUint32(12, 0x666D7420, Endian.big)
        ..setUint32(16, 16, Endian.little)
        ..setUint16(20, 1, Endian.little)
        ..setUint16(22, 1, Endian.little)
        ..setUint32(24, _sampleRate, Endian.little)
        ..setUint32(28, _sampleRate * 2, Endian.little)
        ..setUint16(32, 2, Endian.little)
        ..setUint16(34, 16, Endian.little)
        ..setUint32(36, 0x64617461, Endian.big)
        ..setUint32(40, dataSize, Endian.little);
  bytes.buffer.asInt16List(44).setAll(0, pcm);
  return bytes.buffer.asUint8List();
}

double _sine(double t, double frequency) =>
    math.sin(2 * math.pi * frequency * t);

/// A knock at [delay]: [low] and its octave, a 1 ms attack, the body
/// decaying over [body] s and the octave faster, over [top] s.
double _knock(double t, double delay, double low, double body, double top) {
  final local = t - delay;
  if (local < 0) return 0;
  final attack = math.min(1.0, local / 0.001);
  final b = _sine(local, low) * math.exp(-local / body);
  final o = 0.7 * _sine(local, low * 2) * math.exp(-local / top);
  return attack * (b + o);
}

/// The last 10 ms fade to silence, so no clip ends on a click.
double _fadeOut(double t, double duration) =>
    math.max(0.0, math.min(1.0, (duration - t) / 0.010));
