// Our time together's ticks (owner 2026-12-10): the days counting up and
// the day bars sliding past. Short and soft, so a run of them reads as
// a gentle ratchet, not a buzz. Regenerate with
// `dart run tool/generate_together_sounds.dart`.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;

void main() {
  Directory('assets/sounds').createSync(recursive: true);

  // A bright, glassy tick for each number of the count: very short, as
  // one plays on every number (up to one a frame).
  _write('together_count_tick.wav', 0.016, (t, duration, noise) {
    final tone =
        0.7 * math.sin(2 * math.pi * 2350 * t) +
        0.3 * math.sin(2 * math.pi * 4700 * t);
    return _envelope(t, duration, attack: 0.001, release: 0.012) *
        math.exp(-160 * t) *
        (0.32 * tone + 0.04 * noise);
  });

  // A lower, woody click as each day bar passes the middle.
  _write('together_bar_tick.wav', 0.04, (t, duration, noise) {
    final body = math.sin(2 * math.pi * (1450 * t - 3000 * t * t));
    return _envelope(t, duration, attack: 0.001, release: 0.03) *
        math.exp(-90 * t) *
        (0.36 * body + 0.10 * noise * math.exp(-200 * t));
  });

  // The days to come: the same click pitched down, with a soft bass body
  // under it, so the future sounds deeper than the days behind.
  _write('together_bar_tick_future.wav', 0.06, (t, duration, noise) {
    final body = math.sin(2 * math.pi * (620 * t - 1500 * t * t));
    final bass = math.sin(2 * math.pi * 170 * t) * math.exp(-45 * t);
    return _envelope(t, duration, attack: 0.0015, release: 0.045) *
        (0.34 * body * math.exp(-70 * t) +
            0.30 * bass +
            0.06 * noise * math.exp(-220 * t));
  });
}

typedef _Sample = double Function(double t, double duration, double noise);

void _write(String filename, double duration, _Sample sample) {
  final count = (_sampleRate * duration).round();
  final pcm = Int16List(count);
  var random = 0x5A17;

  for (var i = 0; i < count; i++) {
    random = (1664525 * random + 1013904223) & 0xFFFFFFFF;
    final noise = ((random / 0xFFFFFFFF) * 2) - 1;
    final value = sample(i / _sampleRate, duration, noise).clamp(-0.72, 0.72);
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
