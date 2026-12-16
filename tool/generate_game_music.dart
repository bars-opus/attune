// Generates the games' background music from scratch, the same way the
// games' other sounds are made (tool/generate_truth_or_dare_sounds.dart).
//
// Synthesised rather than sourced: nothing to licence, nothing to
// attribute, and the tune is tunable by editing a number and re-running.
// The committed .wav is a build artifact of this. A recorded track can
// take its place under the same file name.
//
// What it is: eight slow bars in C, made to sit under a conversation and
// not on top of it. A warm pad holds each chord, a soft bass marks the
// bar, and a music-box line picks out a few notes of the chord, with an
// echo. Nothing is loud, nothing is sharp, and there is no drum: the
// games' own sounds are the percussion.
//
// It loops with no seam: every note and every echo that runs past the end
// is carried round to the start, so the last bar rings into the first.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 32000;
const _beatsPerMinute = 66.0;
const _beat = 60.0 / _beatsPerMinute;
const _bars = 8;
const _beatsPerBar = 4;

void main() {
  Directory('assets/sounds').createSync(recursive: true);
  final length = (_bars * _beatsPerBar * _beat * _sampleRate).round();
  final dry = Float64List(length);

  // One chord a bar: its bass note, the pad's notes, and the notes the
  // music box may pick, low to high. (Cmaj7, Am7, Fmaj7, G6, Cmaj7, Em7,
  // Fmaj7, Gsus4.)
  const chords = <({double bass, List<double> pad, List<double> box})>[
    (bass: _c2, pad: [_c3, _g3, _b3, _e4], box: [_e5, _g5, _b5, _c6]),
    (bass: _a1, pad: [_a2, _e3, _g3, _c4], box: [_c5, _e5, _g5, _a5]),
    (bass: _f1, pad: [_f2, _c3, _e3, _a3], box: [_a4, _c5, _e5, _f5]),
    (bass: _g1, pad: [_g2, _d3, _e3, _b3], box: [_b4, _d5, _e5, _g5]),
    (bass: _c2, pad: [_c3, _g3, _b3, _e4], box: [_g5, _e5, _c6, _b5]),
    (bass: _e2, pad: [_e3, _g3, _b3, _d4], box: [_b4, _e5, _g5, _d5]),
    (bass: _f1, pad: [_f2, _c3, _e3, _a3], box: [_c5, _a4, _f5, _e5]),
    (bass: _g1, pad: [_g2, _d3, _c4, _d4], box: [_d5, _g5, _c5, _d5]),
  ];

  // Which of the chord's notes the music box plays on each half-beat of a
  // bar (-1: a rest). Two shapes, alternating, so it never quite repeats.
  const shapes = <List<int>>[
    [0, -1, 1, -1, 2, -1, 1, 3],
    [1, -1, 0, 2, -1, 3, -1, 2],
  ];

  for (var bar = 0; bar < _bars; bar++) {
    final chord = chords[bar];
    final start = bar * _beatsPerBar * _beat;

    // The pad: each note swells in over a beat and a half, holds, and
    // falls away over the first beats of the next bar, so chords melt
    // into one another.
    for (final frequency in chord.pad) {
      _pad(dry, at: start, hold: _beatsPerBar * _beat, frequency: frequency);
    }

    // The bass: the root on the first beat, and again, softer, on the
    // third.
    _bass(dry, at: start, frequency: chord.bass, gain: 0.5);
    _bass(dry, at: start + 2 * _beat, frequency: chord.bass, gain: 0.3);

    final shape = shapes[bar.isEven ? 0 : 1];
    for (var step = 0; step < shape.length; step++) {
      final note = shape[step];
      if (note < 0) continue;
      _box(
        dry,
        at: start + step * _beat / 2,
        frequency: chord.box[note],
        // The first note of a bar a little fuller than the rest.
        gain: step == 0 ? 0.34 : 0.24,
      );
    }
  }

  // The echo: a dotted half-beat behind, each repeat softer and duller.
  // Run round the loop twice, so what echoes past the end is already at
  // the start.
  final out = Float64List.fromList(dry);
  final delay = (_beat * 0.75 * _sampleRate).round();
  var dull = 0.0;
  for (var pass = 0; pass < 2; pass++) {
    for (var i = 0; i < length; i++) {
      final from = (i - delay) % length;
      // A one-pole low-pass on what comes back: echoes lose their edge.
      dull += 0.22 * (out[from < 0 ? from + length : from] - dull);
      out[i] = dry[i] + 0.36 * dull;
    }
  }

  var loudest = 0.0;
  for (final sample in out) {
    loudest = math.max(loudest, sample.abs());
  }
  final scale = loudest == 0 ? 0.0 : 0.6 / loudest;
  final pcm = Int16List(length);
  for (var i = 0; i < length; i++) {
    pcm[i] = (out[i] * scale * 32767).round().clamp(-32767, 32767);
  }
  _writeWav('assets/sounds/game_music.wav', pcm);
  stdout.writeln(
    'wrote assets/sounds/game_music.wav '
    '(${(length / _sampleRate).toStringAsFixed(2)} s)',
  );
}

// Equal temperament, A4 = 440.
const _f1 = 43.65, _g1 = 49.00, _a1 = 55.00;
const _c2 = 65.41, _e2 = 82.41, _f2 = 87.31, _g2 = 98.00, _a2 = 110.00;
const _c3 = 130.81, _d3 = 146.83, _e3 = 164.81, _g3 = 196.00;
const _a3 = 220.00, _b3 = 246.94;
const _c4 = 261.63, _d4 = 293.66, _e4 = 329.63;
const _a4 = 440.00, _b4 = 493.88;
const _c5 = 523.25, _d5 = 587.33, _e5 = 659.25, _f5 = 698.46;
const _g5 = 783.99, _a5 = 880.00, _b5 = 987.77;
const _c6 = 1046.50;

/// Adds [value] at sample [index], carried round the loop.
void _add(Float64List out, int index, double value) {
  out[index % out.length] += value;
}

/// One note of the pad: two sines a hair apart, so it moves a little,
/// with a breath of the octave above.
void _pad(
  Float64List out, {
  required double at,
  required double hold,
  required double frequency,
}) {
  const attack = _beat * 1.5;
  const release = _beat * 2.5;
  final start = (at * _sampleRate).round();
  final count = ((hold + release) * _sampleRate).round();
  for (var i = 0; i < count; i++) {
    final t = i / _sampleRate;
    final double level;
    if (t < attack) {
      final rise = t / attack;
      level = rise * rise * (3 - 2 * rise);
    } else if (t < hold) {
      level = 1;
    } else {
      final fall = 1 - (t - hold) / release;
      level = fall * fall;
    }
    final phase = 2 * math.pi * frequency * t;
    final tone =
        math.sin(phase) +
        math.sin(phase * 1.003 + 0.7) +
        0.18 * math.sin(phase * 2 + 0.3);
    _add(out, start + i, 0.055 * level * tone);
  }
}

/// The bass: a round sine with a soft start, dying over two beats.
void _bass(
  Float64List out, {
  required double at,
  required double frequency,
  required double gain,
}) {
  final start = (at * _sampleRate).round();
  final count = (_beat * 3 * _sampleRate).round();
  for (var i = 0; i < count; i++) {
    final t = i / _sampleRate;
    final level = math.min(1.0, t / 0.03) * math.exp(-t / (_beat * 0.9));
    final phase = 2 * math.pi * frequency * t;
    final tone = math.sin(phase) + 0.25 * math.sin(phase * 2);
    _add(out, start + i, 0.2 * gain * level * tone);
  }
}

/// One note of the music box: a struck tine. The note itself, a little
/// of its octave, and a bright partial that is gone almost at once.
void _box(
  Float64List out, {
  required double at,
  required double frequency,
  required double gain,
}) {
  final start = (at * _sampleRate).round();
  final count = (_beat * 4 * _sampleRate).round();
  for (var i = 0; i < count; i++) {
    final t = i / _sampleRate;
    final strike = math.min(1.0, t / 0.004);
    final phase = 2 * math.pi * frequency * t;
    final tone =
        math.sin(phase) * math.exp(-t / 0.9) +
        0.3 * math.sin(phase * 2) * math.exp(-t / 0.45) +
        0.12 * math.sin(phase * 4.2) * math.exp(-t / 0.07);
    _add(out, start + i, 0.3 * gain * strike * tone);
  }
}

void _writeWav(String path, Int16List pcm) {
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
  for (var i = 0; i < pcm.length; i++) {
    bytes.setInt16(44 + i * 2, pcm[i], Endian.little);
  }
  File(path).writeAsBytesSync(bytes.buffer.asUint8List());
}
