import 'dart:math' as math;
import 'dart:typed_data';

import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

/// The largest gap, in u, between any dense frame and the straight line
/// (in time) between the kept frames either side of it.
double _worst(List<PoolKeyframe> dense, List<PoolKeyframe> kept) {
  var worst = 0.0;
  var j = 0;
  for (final f in dense) {
    while (j < kept.length - 2 && kept[j + 1].tMs < f.tMs) {
      j++;
    }
    final a = kept[j], b = kept[j + 1];
    final k = (f.tMs - a.tMs) / (b.tMs - a.tMs);
    final x = a.x + (b.x - a.x) * k, y = a.y + (b.y - a.y) * k;
    final dx = f.x - x, dy = f.y - y;
    final d = (dx * dx + dy * dy).toDouble();
    if (d > worst) worst = d;
  }
  return math.sqrt(worst);
}

const _rec = PoolRecording(
  durationMs: 1234,
  events: [
    PoolEvent(10, PoolEventKind.ballBall, 0, 3, 64),
    PoolEvent(400, PoolEventKind.cushion, 3, 2, 20),
    PoolEvent(900, PoolEventKind.pocketed, 3, 5, 12),
  ],
  tracks: [
    PoolTrack(0, [
      PoolKeyframe(0, 0, -9906),
      PoolKeyframe(10, 0, -9000),
      PoolKeyframe(800, 120, -2000),
    ]),
    PoolTrack(3, [
      PoolKeyframe(9, 0, -7800),
      PoolKeyframe(10, 0, -7790),
      PoolKeyframe(400, 9334, 3000),
      PoolKeyframe(900, 10066, 19972),
    ]),
  ],
);

const _before = [
  PoolBallAt(0, 0, -9906),
  PoolBallAt(3, 0, -7800),
  PoolBallAt(7, 500, 500),
];

void main() {
  group('reduce', () {
    test('a straight even run reduces to its two ends', () {
      final dense = [
        for (var t = 0; t <= 500; t++) PoolKeyframe(t, 3 * t, -2 * t),
      ];
      expect(poolReduce(dense, const {}), [dense.first, dense.last]);
    });

    test(
      'a decelerating run keeps points so no step is more than 0.5 mm off the chord',
      () {
        // 2 m/s slowing at 1.2 m/s² along a straight line: 40 u/ms at first.
        final dense = <PoolKeyframe>[];
        for (var t = 0; t <= 1600; t++) {
          final s = 0.001 * t;
          final d = (2 * s - 0.6 * s * s) * 20000;
          dense.add(PoolKeyframe(t, (d * 0.6).round(), (d * 0.8).round()));
        }
        final kept = poolReduce(dense, const {});
        expect(kept.length, greaterThan(2));
        expect(kept.length, lessThan(60));
        expect(_worst(dense, kept), lessThanOrEqualTo(10));
      },
    );

    test('kept times are always kept', () {
      final dense = [for (var t = 0; t <= 500; t++) PoolKeyframe(t, 3 * t, 0)];
      final kept = poolReduce(dense, const {17, 250, 9999});
      expect(kept.map((f) => f.tMs), [0, 17, 250, 500]);
    });

    test('a ball that never moved has no frames', () {
      expect(poolReduce(const [], const {}), isEmpty);
      final still = [for (var t = 0; t < 50; t++) PoolKeyframe(t, 5, 5)];
      expect(poolReduce(still, const {}), [still.first, still.last]);
    });
  });

  group('bytes', () {
    test('encode then decode is the same recording', () {
      final bytes = poolEncode(_rec);
      expect(bytes.sublist(0, 4), [0x50, 0x38, 0x01, 0x01]);
      expect(ByteData.sublistView(bytes).getUint16(4, Endian.little), 1234);
      expect(poolDecode(bytes), _rec);
    });

    test('decode then encode is the same bytes', () {
      final bytes = poolEncode(_rec);
      expect(poolEncode(poolDecode(bytes)), bytes);
      expect(bytes.length, 9 + 3 * 6 + (3 + 3 * 6) + (3 + 4 * 6));
    });

    group('decode refuses', () {
      Uint8List bytes() => Uint8List.fromList(poolEncode(_rec));
      void refuses(String name, Uint8List b) =>
          test(name, () => expect(() => poolDecode(b), throwsFormatException));

      refuses('bad magic', bytes()..[0] = 0x51);
      refuses('format 2', bytes()..[2] = 2);
      refuses('engine 2', bytes()..[3] = 2);
      refuses('short by one byte', bytes().sublist(0, bytes().length - 1));
      refuses('one byte too many', Uint8List.fromList([...bytes(), 0]));
      refuses(
        '601 events',
        poolEncode(
          PoolRecording(
            durationMs: 1000,
            events: [
              for (var i = 0; i < 601; i++)
                PoolEvent(1, PoolEventKind.cushion, 0, 1, 1),
            ],
            tracks: const [],
          ),
        ),
      );
      refuses(
        '2,401 keyframes',
        poolEncode(
          PoolRecording(
            durationMs: 30000,
            events: const [],
            tracks: [
              PoolTrack(0, [
                for (var t = 0; t < 1300; t++) PoolKeyframe(t, t, 0),
              ]),
              PoolTrack(1, [
                for (var t = 0; t < 1101; t++) PoolKeyframe(t, t, 0),
              ]),
            ],
          ),
        ),
      );
      refuses(
        'a duration over 30 s',
        bytes()..buffer.asByteData().setUint16(4, 30001, Endian.little),
      );
      refuses(
        'a time after the duration',
        bytes()..buffer.asByteData().setUint16(4, 899, Endian.little),
      );
      refuses(
        'times that go backwards',
        // The second event's time (offset 9 + 6) set before the first's.
        bytes()..buffer.asByteData().setUint16(15, 5, Endian.little),
      );
      refuses(
        'keyframe times that go backwards',
        // The cue track's second keyframe (9 + 18 + 3 + 6) at t 0.
        bytes()..buffer.asByteData().setUint16(36, 0, Endian.little),
      );
      refuses('a ball id of 16', bytes()..[9 + 6 + 3] = 16);
      refuses('a pocket of 6', bytes()..[9 + 12 + 4] = 6);
      refuses('an unknown kind', bytes()..[9 + 2] = 4);
      refuses('a ball-ball event with a ≥ b', bytes()..[9 + 4] = 0);
      refuses('a track ball of 16', bytes()..[9 + 18] = 16);
    });
  });

  group('replay', () {
    final replay = PoolReplay(_before, _rec);

    test('at t = 0 every ball is where before has it', () {
      final at = replay.at(0);
      expect(at.map((b) => b.id), [0, 3, 7]);
      for (final b in _before) {
        final v = at.firstWhere((x) => x.id == b.id);
        expect(v.x, closeTo(b.x * poolUnit, 1e-12));
        expect(v.y, closeTo(b.y * poolUnit, 1e-12));
        expect(v.sunk, 0);
      }
    });

    test('halfway between two keyframes a ball is at their midpoint', () {
      final v = replay.at(405).firstWhere((b) => b.id == 0);
      expect(v.x, closeTo(60 * poolUnit, 1e-12));
      expect(v.y, closeTo(-5500 * poolUnit, 1e-12));
    });

    test('a pocketed ball sinks after its event and is gone 180 ms later', () {
      expect(replay.at(900).firstWhere((b) => b.id == 3).sunk, 0);
      final sinking = replay.at(990).firstWhere((b) => b.id == 3);
      expect(sinking.sunk, closeTo(0.5, 1e-12));
      expect(sinking.x, closeTo(10066 * poolUnit, 1e-12));
      expect(replay.at(1080).where((b) => b.id == 3), isEmpty);
    });

    test('after durationMs, at equals after', () {
      expect(replay.after, _rec.ballsAfter(_before));
      expect(replay.after, const [
        PoolBallAt(0, 120, -2000),
        PoolBallAt(7, 500, 500),
      ]);
      for (final t in [
        replay.durationMs.toDouble(),
        replay.durationMs + 500.0,
      ]) {
        final at = replay.at(t);
        expect(at.map((b) => b.id), replay.after.map((b) => b.id));
        for (var i = 0; i < at.length; i++) {
          expect(at[i].x, replay.after[i].x / poolUnitsPerMetre);
          expect(at[i].y, replay.after[i].y / poolUnitsPerMetre);
          expect(at[i].sunk, 0);
        }
      }
    });

    test('events in a window', () {
      final seen = <PoolEvent>[];
      for (var t = 0.0; t < 1300; t += 16.7) {
        seen.addAll(replay.eventsIn(t, t + 16.7));
      }
      expect(seen, _rec.events);
      expect(replay.eventsIn(10, 400), [_rec.events[1]]);
      expect(replay.eventsIn(9.99, 10), [_rec.events[0]]);
    });
  });
}
