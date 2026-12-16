// Generates Word Hunt's two sounds, the same way the other games' were:
// synthesised from sine waves, nothing licensed, tiny files, reproducible
// byte-for-byte from this source.
//
// Run: dart run tool/generate_word_hunt_sounds.dart
//
// They follow the two animations (owner 2026-12-14). A wrong word shakes
// its head, so its sound is a soft two-note "uh-uh", the second note on the
// return swing (0.4 of the 420 ms shake, where the phone taps again). A
// found word hops letter by letter, so its sound is a quick rising run of
// bright bell notes, higher and faster than the Snakes ladder so the two
// never read as one another. Neither is a buzzer: a wrong guess is part of
// hunting, not a failure.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;

void main() {
  Directory('assets/sounds').createSync(recursive: true);

  // "Uh-uh": B3 then G3, round and woody, each note sagging a little.
  _write('game_word_wrong.wav', 0.36, (t, duration) {
    final a = _hum(t, 0, 0.15, 246.94);
    final b = _hum(t, 0.168, 0.18, 196.00);
    return 0.30 * (a + b) * _envelope(t, duration, 0.004, 0.08);
  });

  // The find: C6 D6 E6 G6 C7, 50 ms apart, bells with a short shimmer.
  _write('game_word_found.wav', 0.62, (t, duration) {
    const notes = [1046.50, 1174.66, 1318.51, 1567.98, 2093.00];
    var sum = 0.0;
    for (var i = 0; i < notes.length; i++) {
      sum += _bell(t, 0.05 * i, i == notes.length - 1 ? 0.40 : 0.22, notes[i]);
    }
    return 0.16 * sum * _envelope(t, duration, 0.002, 0.20);
  });
}

/// A low hummed note: a sine with a little of its third harmonic for body,
/// its pitch drooping 4 % over the note.
double _hum(double t, double start, double length, double frequency) {
  final local = t - start;
  if (local < 0 || local > length) return 0;
  final droop = 1 - 0.04 * (local / length);
  final phase = 2 * math.pi * frequency * droop * local;
  final tone = math.sin(phase) + 0.25 * math.sin(3 * phase);
  return tone * _envelope(local, length, 0.012, length * 0.55);
}

/// A bell: the note and a quieter partial a little over two octaves up,
/// both dying away.
double _bell(double t, double start, double length, double frequency) {
  final local = t - start;
  if (local < 0 || local > length) return 0;
  final decay = math.exp(-local * 9);
  final tone =
      math.sin(2 * math.pi * frequency * local) +
      0.30 *
          math.sin(2 * math.pi * frequency * 2.76 * local) *
          math.exp(-local * 18);
  return tone * decay * _envelope(local, length, 0.002, length * 0.4);
}

/// Linear attack and release, 1 in between.
double _envelope(double t, double duration, double attack, double release) {
  if (t < attack) return t / attack;
  if (t > duration - release) {
    return math.max(0, (duration - t) / release);
  }
  return 1;
}

typedef _Sample = double Function(double t, double duration);

void _write(String filename, double duration, _Sample sample) {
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
  File('assets/sounds/$filename').writeAsBytesSync(bytes.buffer.asUint8List());
  stdout.writeln('wrote assets/sounds/$filename');
}
