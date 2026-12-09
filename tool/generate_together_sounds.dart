// Generates the Our time together sounds: `dart run tool/generate_together_sounds.dart`.
//
// together_hearts.wav (owner 2026-12-08: romantic, subtle, smooth): as
// the two hearts become one and the little hearts rise, a warm chord that
// blooms rather than rings. A soft C major 7 (C, G, C, E, B), rolled
// slowly from the bottom like a harp brushed gently; every note fades in
// (no strike), is a pure tone doubled with a twin a hair out of tune (a
// gentle chorus, like strings), and melts away over two seconds. Quiet,
// like the other UI sounds; the same cultural/clinical review applies.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;

void main() {
  Directory('assets/sounds').createSync(recursive: true);

  // C4, G4, C5, E5, B5: open at the bottom (phone speakers lose much below
  // C4), a soft shimmer on top.
  const notes = [261.63, 392.00, 523.25, 659.25, 987.77];
  const gains = [0.17, 0.15, 0.13, 0.11, 0.065];
  const roll = 0.14; // seconds between notes: a slow, brushed roll
  _write('together_hearts.wav', 2.6, (t, duration) {
    var v = 0.0;
    for (var i = 0; i < notes.length; i++) {
      final s = t - i * roll;
      if (s <= 0) continue;
      // Fades in over a quarter second, then melts away slowly.
      final swell = _smooth(math.min(1.0, s / 0.25));
      final fade = math.exp(-1.25 * s);
      v += gains[i] * swell * fade * _warm(s, notes[i]);
    }
    return _envelope(t, duration, attack: 0.02, release: 0.9) * v;
  });
}

/// A smooth 0..1 ease (no corners, so nothing clicks).
double _smooth(double x) => x * x * (3 - 2 * x);

/// A warm, pure note: the tone and a twin 1.5 cents apart (a slow, soft
/// chorus), with only a whisper of the octave.
double _warm(double t, double f) {
  const detune = 1.00087;
  return 0.5 * math.sin(2 * math.pi * f * t) +
      0.5 * math.sin(2 * math.pi * f * detune * t + 0.7) +
      0.06 * math.sin(2 * math.pi * f * 2 * t) * math.exp(-2 * t);
}

typedef _Sample = double Function(double t, double duration);

void _write(String filename, double duration, _Sample sample) {
  final count = (_sampleRate * duration).round();
  final pcm = Int16List(count);
  for (var i = 0; i < count; i++) {
    final value = sample(i / _sampleRate, duration).clamp(-0.7, 0.7);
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
  File('assets/sounds/$filename').writeAsBytesSync(bytes.buffer.asUint8List());
}

double _envelope(
  double t,
  double duration, {
  required double attack,
  required double release,
}) {
  final attackGain = math.min(1.0, t / attack);
  final releaseGain = math.min(1.0, (duration - t) / release);
  return math.max(0.0, math.min(attackGain, releaseGain));
}
