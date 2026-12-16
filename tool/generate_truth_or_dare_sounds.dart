// Generates Truth or Dare's sounds from scratch, the same way
// tool/generate_this_or_that_sounds.dart does.
//
// Synthesised rather than sourced: nothing to licence, nothing to
// attribute, tiny files, and the pitches are tunable by editing a number
// and re-running. The committed .wav files are build artifacts of this.
//
// The two card sounds are the point. A flip landing on TRUTH and one
// landing on DARE must not sound the same -- the player should know which
// they got before the text resolves. Truth settles DOWN a perfect fifth
// (open, inviting, at rest); dare climbs UP a minor third and sharpens
// (unresolved, leaning forward). Same instrument, opposite motion.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const _sampleRate = 44100;

void main() {
  Directory('assets/sounds').createSync(recursive: true);

  // TRUTH: G5 falling to C5 -- a descending fifth, the most restful
  // interval there is. It sounds like someone sitting down to talk.
  _write('game_truth.wav', 0.42, (t, duration) {
    final first = _note(t, 0, 0.22, 783.99);
    final second = _note(t, 0.13, 0.28, 523.25);
    return 0.23 * (first + second) * _envelope(t, duration, 0.006, 0.17);
  });

  // DARE: C5 climbing to E5 then G5, quicker and brighter, with a touch
  // of shimmer on top. It leans forward rather than resolving.
  _write('game_dare.wav', 0.40, (t, duration) {
    final first = _note(t, 0, 0.16, 523.25);
    final second = _note(t, 0.08, 0.16, 659.25);
    final third = _note(t, 0.16, 0.22, 783.99);
    final shimmer = 0.16 * _note(t, 0.16, 0.20, 1567.98);
    return 0.21 *
        (first + second + third + shimmer) *
        _envelope(t, duration, 0.004, 0.14);
  });

  // The answer landing. Softer than either card sound, because it marks
  // something received rather than something dealt.
  _write('game_answer.wav', 0.30, (t, duration) {
    final body = _note(t, 0, 0.20, 440);
    final lift = 0.5 * _note(t, 0.06, 0.20, 659.25);
    return 0.20 * (body + lift) * _envelope(t, duration, 0.008, 0.15);
  });

  // The card beginning to turn: a short, dry double tick, quieter than
  // either landing sound, so the truth or the dare that follows is the event.
  _write('game_card_flip.wav', 0.16, (t, duration) {
    final first = _note(t, 0, 0.05, 1174.66);
    final second = _note(t, 0.05, 0.09, 880.0);
    return 0.18 * (first + second) * _envelope(t, duration, 0.003, 0.08);
  });

  _writePaperSounds();
}

// ---------------------------------------------------------------------
// The envelope and its paper (owner 2026-12-13).
//
// Paper has no pitch: these are shaped noise, not notes. A band of noise
// swept upward reads as something sliding out; short sharp grains of it
// read as creases giving. Seeded, so a re-run writes the same files.
// ---------------------------------------------------------------------

void _writePaperSounds() {
  // The seal cracks in two, then the flap turns up, slowly: the scene's
  // flap moves from 0.10 s to 0.73 s (owner 2026-12-13, a slow opening).
  {
    final out = _buffer(0.74);
    final random = math.Random(11);
    _grain(out, random, at: 0, decay: 0.004, frequency: 2800, gain: 0.9);
    _grain(out, random, at: 0.028, decay: 0.003, frequency: 3600, gain: 0.5);
    _thump(out, at: 0, frequency: 190, decay: 0.02, gain: 0.35);
    _rustle(
      out,
      random,
      from: 0.12,
      to: 0.70,
      startFrequency: 900,
      endFrequency: 2600,
      gain: 0.36,
    );
    _writeSamples('game_envelope_open.wav', out);
  }

  // The folded paper slides up out of the envelope: one rising breath of
  // friction, and a tick as its edge clears. The scene's paper rises for
  // 0.68 s.
  {
    final out = _buffer(0.70);
    final random = math.Random(23);
    _rustle(
      out,
      random,
      from: 0,
      to: 0.64,
      startFrequency: 1400,
      endFrequency: 3600,
      gain: 0.5,
      hold: true,
    );
    _grain(out, random, at: 0.62, decay: 0.003, frequency: 3500, gain: 0.3);
    _writeSamples('game_paper_slide.wav', out);
  }

  // The paper unfolds: two swings, the top third then the bottom, each a
  // soft rustle with its creases giving, and the sheet patting flat. The
  // scene's top third opens over 0.49 s and its bottom third from 0.39 s
  // to 0.94 s.
  {
    final out = _buffer(0.96);
    final random = math.Random(37);
    for (final (from, to, low, high) in [
      (0.0, 0.44, 1200.0, 3000.0),
      (0.40, 0.90, 1000.0, 2600.0),
    ]) {
      _rustle(
        out,
        random,
        from: from,
        to: to,
        startFrequency: low,
        endFrequency: high,
        gain: 0.24,
      );
      for (var i = 0; i < 9; i++) {
        _grain(
          out,
          random,
          at: from + 0.02 + random.nextDouble() * (to - from - 0.06),
          decay: 0.002 + random.nextDouble() * 0.004,
          frequency: 1500 + random.nextDouble() * 2800,
          gain: 0.25 + random.nextDouble() * 0.35,
        );
      }
    }
    _thump(out, at: 0.88, frequency: 140, decay: 0.03, gain: 0.2);
    _grain(out, random, at: 0.88, decay: 0.008, frequency: 800, gain: 0.2);
    _writeSamples('game_paper_unfold.wav', out);
  }

  // The pen writing (owner 2026-12-13): four short strokes on paper, each
  // a scratch of narrow noise that rises or falls as the nib turns. Quiet,
  // and played again and again while an answer is written out, so it ends
  // on nothing rather than on a tick.
  {
    final out = _buffer(0.32);
    final random = math.Random(53);
    for (final (from, to, low, high, gain) in [
      (0.0, 0.07, 2200.0, 3400.0, 0.34),
      (0.085, 0.13, 3300.0, 2400.0, 0.26),
      (0.15, 0.225, 2000.0, 3600.0, 0.32),
      (0.245, 0.30, 3100.0, 2300.0, 0.22),
    ]) {
      _rustle(
        out,
        random,
        from: from,
        to: to,
        startFrequency: low,
        endFrequency: high,
        gain: gain,
        hold: true,
      );
    }
    _writeSamples('game_pen_write.wav', out, peak: 0.28);
  }

  // The paper balled up and thrown out (owner 2026-12-13): two squeezes
  // of the hand, each a burst of creases giving all at once over a rough
  // rustle, the second tighter and shorter; then the air as it is tossed.
  // Timed to the crumple on the result screen: balled by 0.65 s, in the
  // air after.
  {
    final out = _buffer(1.05);
    final random = math.Random(71);
    for (final (from, to, grains, low, high) in [
      (0.0, 0.33, 46, 900.0, 2600.0),
      (0.36, 0.63, 38, 1300.0, 3200.0),
    ]) {
      _rustle(
        out,
        random,
        from: from,
        to: to,
        startFrequency: low,
        endFrequency: high,
        gain: 0.3,
      );
      for (var i = 0; i < grains; i++) {
        // Thickest in the middle of the squeeze.
        final spread = (random.nextDouble() + random.nextDouble()) / 2;
        _grain(
          out,
          random,
          at: from + spread * (to - from - 0.03),
          decay: 0.0015 + random.nextDouble() * 0.004,
          frequency: 1300 + random.nextDouble() * 3000,
          gain: 0.2 + random.nextDouble() * 0.5,
        );
      }
    }
    _rustle(
      out,
      random,
      from: 0.68,
      to: 1.0,
      startFrequency: 1500,
      endFrequency: 600,
      gain: 0.16,
    );
    _writeSamples('game_paper_crumple.wav', out);
  }
}

Float64List _buffer(double duration) =>
    Float64List((_sampleRate * duration).round());

/// A band of noise: the state-variable filter's band-pass, whose centre
/// may move from sample to sample.
class _Band {
  double _low = 0;
  double _band = 0;

  double pass(double input, double frequency, {double damping = 1.0}) {
    final f = 2 * math.sin(math.pi * frequency / _sampleRate);
    _low += f * _band;
    final high = input - _low - damping * _band;
    _band += f * high;
    return _band;
  }
}

/// One crease giving: a few milliseconds of noise round [frequency].
void _grain(
  Float64List out,
  math.Random random, {
  required double at,
  required double decay,
  required double frequency,
  required double gain,
}) {
  final first = _Band();
  final second = _Band();
  final start = (at * _sampleRate).round();
  final count = (decay * 8 * _sampleRate).round();
  for (var i = 0; i < count && start + i < out.length; i++) {
    final t = i / _sampleRate;
    final noise = random.nextDouble() * 2 - 1;
    // Twice through the band: the hiss above it is what makes noise
    // sound like static rather than paper.
    final banded = second.pass(
      first.pass(noise, frequency, damping: 0.8),
      frequency,
      damping: 0.8,
    );
    out[start + i] += gain * banded * math.exp(-t / decay);
  }
}

/// Paper moving: noise whose band climbs from [startFrequency] to
/// [endFrequency], swelling and falling away (or, with [hold], held at
/// full between a short rise and fall), and never quite even -- friction
/// catches and lets go.
void _rustle(
  Float64List out,
  math.Random random, {
  required double from,
  required double to,
  required double startFrequency,
  required double endFrequency,
  required double gain,
  bool hold = false,
}) {
  final first = _Band();
  final second = _Band();
  final start = (from * _sampleRate).round();
  final count = ((to - from) * _sampleRate).round();
  var catching = 0.0;
  for (var i = 0; i < count && start + i < out.length; i++) {
    final u = i / count;
    final frequency = startFrequency + (endFrequency - startFrequency) * u;
    final noise = random.nextDouble() * 2 - 1;
    // A slow, rough wander in loudness: the catch and release of friction.
    catching += 0.035 * ((random.nextDouble() * 2 - 1) - catching);
    final rough = (0.55 + 6 * catching.abs()).clamp(0.0, 1.0);
    final double swell;
    if (hold) {
      swell = math.min(1.0, math.min(u / 0.14, (1 - u) / 0.22));
    } else {
      final half = math.sin(math.pi * u);
      swell = half * half;
    }
    final banded = second.pass(
      first.pass(noise, frequency, damping: 1.2),
      frequency,
      damping: 1.2,
    );
    out[start + i] += gain * banded * swell * rough;
  }
}

/// The soft knock under a crack or a pat: a low tone that dies at once.
void _thump(
  Float64List out, {
  required double at,
  required double frequency,
  required double decay,
  required double gain,
}) {
  final start = (at * _sampleRate).round();
  final count = (decay * 8 * _sampleRate).round();
  for (var i = 0; i < count && start + i < out.length; i++) {
    final t = i / _sampleRate;
    out[start + i] += gain * _sine(t, frequency) * math.exp(-t / decay);
  }
}

/// Writes [samples] with its loudest moment at [peak], and its last few
/// milliseconds faded so the clip never ends on a click.
void _writeSamples(String filename, Float64List samples, {double peak = 0.5}) {
  var loudest = 0.0;
  for (final sample in samples) {
    loudest = math.max(loudest, sample.abs());
  }
  final scale = loudest == 0 ? 0.0 : peak / loudest;
  final fade = (_sampleRate * 0.008).round();
  final duration = samples.length / _sampleRate;
  _write(filename, duration, (t, _) {
    final i = math.min(samples.length - 1, (t * _sampleRate).round());
    final tail = math.min(1.0, (samples.length - 1 - i) / fade);
    return samples[i] * scale * tail;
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

double _note(double t, double delay, double length, double frequency) {
  final local = t - delay;
  if (local < 0 || local > length) return 0;
  final envelope = _envelope(local, length, 0.008, math.min(0.18, length / 2));
  return (_sine(local, frequency) + (0.22 * _sine(local, frequency * 2))) *
      envelope;
}

double _envelope(double t, double duration, double attack, double release) {
  final attackGain = math.min(1.0, t / attack);
  final releaseGain = math.min(1.0, (duration - t) / release);
  return math.max(0.0, math.min(attackGain, releaseGain));
}
