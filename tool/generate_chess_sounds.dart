// Generates Chess's sounds, the same way the other games' were:
// synthesised from sine waves, nothing licensed, tiny files, reproducible
// byte-for-byte from this source.
//
// Wood on wood for the board, and a small bell for check. A move is one
// knock; a capture is two, the second lower, so a taken piece is heard
// without looking; castling is two equal knocks, the king and the rook.
// Check is the only pitched sound, so it cannot be mistaken for a move.
//
// Run: dart run tool/generate_chess_sounds.dart

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;

void main() {
  Directory('assets/sounds').createSync(recursive: true);

  // A move: one soft wooden knock.
  _write('game_chess_move.wav', 0.09, (t, duration) {
    return 0.42 * _knock(t, 0, 220) * _fadeOut(t, duration);
  });

  // A capture: two knocks, the second lower -- the piece taken going down.
  _write('game_chess_capture.wav', 0.16, (t, duration) {
    final first = _knock(t, 0, 220);
    final second = 0.9 * _knock(t, 0.07, 165);
    return 0.40 * (first + second) * _fadeOut(t, duration);
  });

  // Castling: two equal knocks 70 ms apart, the king and then the rook.
  _write('game_chess_castle.wav', 0.2, (t, duration) {
    final king = _knock(t, 0, 220);
    final rook = _knock(t, 0.07, 220);
    return 0.38 * (king + rook) * _fadeOut(t, duration);
  });

  // Check: two rising bell notes, E5 then A5.
  _write('game_chess_check.wav', 0.3, (t, duration) {
    final e5 = _bell(t, 0, 659.25);
    final a5 = _bell(t, 0.11, 880.0);
    return 0.24 * (e5 + a5) * _fadeOut(t, duration);
  });
}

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

typedef _Sample = double Function(double t, double duration);

double _sine(double t, double frequency) =>
    math.sin(2 * math.pi * frequency * t);

/// A wooden knock at [delay]: [low] and its octave, a 1.5 ms attack and a
/// fast exponential decay (the octave dies faster, which is what makes it
/// wood rather than a tone).
double _knock(double t, double delay, double low) {
  final local = t - delay;
  if (local < 0) return 0;
  final attack = math.min(1.0, local / 0.0015);
  final body = _sine(local, low) * math.exp(-local / 0.022);
  final top = 0.7 * _sine(local, low * 2) * math.exp(-local / 0.010);
  return attack * (body + top);
}

/// A small bell note at [delay]: the note, a quieter inharmonic partial
/// (2.76x, a bell's) that fades first, and a slow decay.
double _bell(double t, double delay, double frequency) {
  final local = t - delay;
  if (local < 0) return 0;
  final attack = math.min(1.0, local / 0.003);
  final note = _sine(local, frequency) * math.exp(-local / 0.09);
  final partial =
      0.25 * _sine(local, frequency * 2.76) * math.exp(-local / 0.03);
  return attack * (note + partial);
}

/// The last 15 ms fade to silence, so no clip ends on a click.
double _fadeOut(double t, double duration) =>
    math.max(0.0, math.min(1.0, (duration - t) / 0.015));
