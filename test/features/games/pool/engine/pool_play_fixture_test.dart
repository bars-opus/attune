// The pinned play fixture: seeded chained games played by the real engine,
// with ball in hand placed anywhere, and often 1–3 cm behind a ball, so the
// cue ball's first contact comes within its first few ms. The server's
// sanity test (supabase/functions/pool-shot/sanity.test.ts) runs every one
// through sane() and expects no refusal: an honest shot is never refused.
//
// The eleven golden shots stay in fixtures/shots.json (pool_fixture_test).
//
// After any change to PoolPhysics.v1 or PoolTable.sevenFoot, regenerate:
//   flutter test --dart-define=POOL_WRITE_FIXTURE=true test/features/games/pool/engine/pool_play_fixture_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

const _write = bool.fromEnvironment('POOL_WRITE_FIXTURE');
const _path = 'supabase/functions/pool-shot/fixtures/play.json';
const _t = PoolTable.sevenFoot;

List<List<int>> _balls(Iterable<PoolBallAt> balls) => [
  for (final b in balls) [b.id, b.x, b.y],
];

/// Six games of up to ten shots each, seed 7. After the break every shot has
/// ball in hand; every other one is placed 1–3 cm (200–600 u of gap) behind
/// a ball and aimed at it, a little off centre.
String playFixture() {
  final rnd = math.Random(7);
  int between(int lo, int hi) => lo + rnd.nextInt(hi - lo + 1);
  final shots = <Object>[];
  for (var g = 0; g < 6; g++) {
    var balls = <PoolBallAt>[..._t.rack()];
    for (var s = 0; s < 10; s++) {
      final brk = s == 0;
      final others = [
        for (final b in balls)
          if (b.id != poolCue) b,
      ];
      if (others.isEmpty || !others.any((b) => b.id == 8)) break;
      final close = !brk && s.isOdd;
      (int, int)? place;
      var target = others[rnd.nextInt(others.length)];
      for (var tries = 0; tries < 500 && place == null; tries++) {
        target = others[rnd.nextInt(others.length)];
        final ang = rnd.nextDouble() * 2 * math.pi;
        final r = PoolTable.ballDiameterU + between(200, 600);
        final at =
            brk
                ? (between(-9300, 9300), between(-19200, -9906))
                : close
                ? (
                  (target.x + r * math.cos(ang)).round(),
                  (target.y + r * math.sin(ang)).round(),
                )
                : (between(-9300, 9300), between(-19200, 19200));
        if (_t.placementProblem(at, others, headOnly: brk) == null) {
          place = at;
        }
      }
      if (place == null) break;
      final jitter = close ? 150 : 600;
      var ax = target.x - place.$1 + between(-jitter, jitter);
      final ay = target.y - place.$2 + between(-jitter, jitter);
      if (ax == 0 && ay == 0) ax = 1;
      int a, b;
      do {
        a = between(-500, 500);
        b = between(-500, 500);
      } while (a * a + b * b > 250000);
      final input = PoolShotInput(
        place: place,
        aimX: ax,
        aimY: ay,
        power: brk ? 1000 : between(1, 1000),
        spinA: a,
        spinB: b,
      );
      final shot = poolSimulate(balls: others, input: input);
      shots.add({
        'name': 'g${g}s$s${close ? 'close' : ''}',
        'brk': brk,
        'balls': _balls(others),
        'input': input.toJson(),
        'rec': base64.encode(poolEncode(shot.recording)),
        'after': _balls(shot.ballsAfter),
      });
      balls = shot.ballsAfter;
    }
  }
  return '${jsonEncode({'engine': 1, 'shots': shots})}\n';
}

void main() {
  setUpAll(() {
    if (!_write) return;
    File(_path).writeAsStringSync(playFixture());
  });

  test('the play fixture is what this engine produces', () {
    final file = File(_path);
    expect(file.existsSync(), isTrue, reason: 'regenerate: see the header');
    expect(file.readAsStringSync(), playFixture());
  });

  test('the play fixture holds close shots', () {
    final json = jsonDecode(File(_path).readAsStringSync()) as Map;
    final shots = (json['shots'] as List).cast<Map<String, Object?>>();
    expect(shots.length, greaterThanOrEqualTo(40));
    expect(
      shots.where((s) => (s['name']! as String).endsWith('close')).length,
      greaterThanOrEqualTo(20),
    );
  });
}
