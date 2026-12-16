import 'dart:io';
import 'dart:typed_data';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_feel.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/generate_pool_sounds.dart' as generator;
import '../platform/support/game_test_support.dart';
import 'support/pool_fakes.dart';

const _clicks = {AppSound.gamePoolClickSoft, AppSound.gamePoolClickHard};

void main() {
  late FakeSoundService sound;
  late FakeHaptics haptics;
  var now = 0;

  Future<PoolFeel> feel([Map<String, Object> stored = const {}]) async {
    sound = FakeSoundService();
    haptics = FakeHaptics();
    now = 1000;
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await testPrefs(stored)),
        soundServiceProvider.overrideWithValue(sound),
        hapticsProvider.overrideWithValue(haptics),
      ],
    );
    addTearDown(c.dispose);
    return PoolFeel(c.read(gameFeedbackProvider), nowMs: () => now);
  }

  int buzzes() => haptics.lightCount + haptics.mediumCount;

  PoolEvent click(int t, {int force = 40, int a = 3, int b = 5}) =>
      PoolEvent(t, PoolEventKind.ballBall, a, b, force);

  test('every pool event has a clip', () {
    const pool = {
      GameEvent.cueStrike: AppSound.gamePoolCue,
      GameEvent.ballClick: AppSound.gamePoolClickSoft,
      GameEvent.ballClickHard: AppSound.gamePoolClickHard,
      GameEvent.railHit: AppSound.gamePoolRail,
      GameEvent.pocketDrop: AppSound.gamePoolPocket,
    };
    for (final MapEntry(:key, :value) in pool.entries) {
      expect(GameFeedback.sounds[key], value);
    }
    for (final event in GameEvent.values) {
      expect(GameFeedback.sounds.containsKey(event), isTrue, reason: '$event');
    }
  });

  test('a soft and a hard contact play different clips', () async {
    final f = await feel();
    f.strike(0.5);
    f.event(click(10, force: 95), cueFirstContact: false);
    f.event(click(100, force: 96), cueFirstContact: false);
    expect(sound.played.where(_clicks.contains), [
      AppSound.gamePoolClickSoft,
      AppSound.gamePoolClickHard,
    ]);
  });

  test('sixty contacts in 200 ms play at most five clicks and buzz at most '
      'three times', () async {
    final f = await feel();
    for (var i = 0; i < 60; i++) {
      f.event(click(i * 200 ~/ 60), cueFirstContact: true);
    }
    expect(sound.played.where(_clicks.contains).length, lessThanOrEqualTo(5));
    expect(sound.played.where(_clicks.contains), isNotEmpty);
    expect(buzzes(), lessThanOrEqualTo(3));
    expect(buzzes(), greaterThan(0));
  });

  test('a rail is heard and not felt', () async {
    final f = await feel();
    f.event(
      const PoolEvent(300, PoolEventKind.cushion, 4, 1, 80),
      cueFirstContact: false,
    );
    expect(sound.played, [AppSound.gamePoolRail]);
    expect(buzzes(), 0);
  });

  test('a pocket is a medium haptic and its own clip', () async {
    final f = await feel();
    f.event(
      const PoolEvent(500, PoolEventKind.pocketed, 3, 5, 30),
      cueFirstContact: false,
    );
    expect(sound.played, [AppSound.gamePoolPocket]);
    expect((haptics.lightCount, haptics.mediumCount), (0, 1));
  });

  test('the strike is light under half power and medium above', () async {
    var f = await feel();
    f.strike(0.3);
    expect(sound.played, [AppSound.gamePoolCue]);
    expect((haptics.lightCount, haptics.mediumCount), (1, 0));
    f = await feel();
    f.strike(0.8);
    expect((haptics.lightCount, haptics.mediumCount), (0, 1));
  });

  test('the cue ball\'s first contact is a light haptic; other contacts are '
      'heard only', () async {
    final f = await feel();
    f.event(click(400, a: 0, b: 1), cueFirstContact: true);
    f.event(click(900), cueFirstContact: false);
    expect(sound.played.where(_clicks.contains).length, 2);
    expect((haptics.lightCount, haptics.mediumCount), (1, 0));
  });

  test(
    'with Sound off nothing plays and with Vibration off nothing buzzes',
    () async {
      var f = await feel({GamePrefsNotifier.soundKey: false});
      f.strike(0.9);
      f.event(
        const PoolEvent(500, PoolEventKind.pocketed, 3, 5, 30),
        cueFirstContact: false,
      );
      expect(sound.played, isEmpty);
      expect(buzzes(), 2);

      f = await feel({GamePrefsNotifier.hapticsKey: false});
      f.strike(0.9);
      f.event(
        const PoolEvent(500, PoolEventKind.pocketed, 3, 5, 30),
        cueFirstContact: false,
      );
      expect(sound.played, [AppSound.gamePoolCue, AppSound.gamePoolPocket]);
      expect(buzzes(), 0);
    },
  );

  test('under Reduce Motion the strike and each pocketed ball still buzz '
      'once', () async {
    // The table hands the first event and every pocket at once.
    final f = await feel();
    f.strike(0.9);
    f.event(click(40, a: 0, b: 1), cueFirstContact: true);
    f.event(
      const PoolEvent(700, PoolEventKind.pocketed, 3, 5, 30),
      cueFirstContact: false,
    );
    f.event(
      const PoolEvent(1600, PoolEventKind.pocketed, 9, 2, 20),
      cueFirstContact: false,
    );
    expect(haptics.mediumCount, 3, reason: 'the strike and two pockets');
    expect(sound.played.where((s) => s == AppSound.gamePoolPocket).length, 2);
  });

  test('a replayed shot sounds the same as the shot did', () async {
    final events = [
      click(30, a: 0, b: 1, force: 150),
      for (var i = 0; i < 20; i++) click(60 + i * 7, force: 40 + i * 5),
      const PoolEvent(300, PoolEventKind.cushion, 4, 1, 80),
      const PoolEvent(700, PoolEventKind.pocketed, 3, 5, 30),
    ];
    Future<(List<AppSound>, int, int)> run({required int waitMs}) async {
      final f = await feel();
      now += waitMs;
      f.strike(1);
      for (final e in events) {
        // Real time drifts from the shot's: the feel follows the shot.
        now += 3;
        f.event(e, cueFirstContact: identical(e, events.first));
      }
      return ([...sound.played], haptics.lightCount, haptics.mediumCount);
    }

    final shot = await run(waitMs: 0);
    final replay = await run(waitMs: 777);
    expect(replay.$1, shot.$1);
    expect((replay.$2, replay.$3), (shot.$2, shot.$3));
  });

  group('the generator', () {
    test('writes five 44.1 kHz mono files under 60 KB each, and writes the '
        'same bytes twice', () {
      final first = generator.poolSounds();
      final second = generator.poolSounds();
      expect(first.keys.toSet(), {
        'game_pool_cue.wav',
        'game_pool_click_soft.wav',
        'game_pool_click_hard.wav',
        'game_pool_rail.wav',
        'game_pool_pocket.wav',
      });
      for (final MapEntry(:key, :value) in first.entries) {
        expect(value, second[key], reason: key);
        final header = ByteData.sublistView(value);
        expect(header.getUint16(22, Endian.little), 1, reason: '$key mono');
        expect(header.getUint32(24, Endian.little), 44100, reason: key);
        expect(value.length, lessThan(60 * 1024), reason: key);
        expect(
          File('assets/sounds/$key').readAsBytesSync(),
          value,
          reason: '$key on disk is the generator\'s',
        );
      }
    });
  });

  testWidgets('the table sounds its own shots: the strike first, then the '
      'shot\'s events', (tester) async {
    final played = FakeSoundService();
    final felt = FakeHaptics();
    final controller = PoolTableController();
    addTearDown(controller.dispose);
    final rack = PoolTable.sevenFoot.rack();
    final shot = poolSimulate(balls: rack, input: poolBreakInput);
    final before = [
      ...rack,
      PoolBallAt(poolCue, poolBreakInput.place!.$1, poolBreakInput.place!.$2),
    ];
    await tester.pumpWidget(
      gameHost(
        PoolTableView(controller: controller),
        prefs: await testPrefs(),
        sound: played,
        haptics: felt,
      ),
    );
    controller.show(before);
    await tester.pump();
    final done = controller.play(before, shot.recording, power: 1000);
    await tester.pumpAndSettle();
    await done;
    expect(played.played.first, AppSound.gamePoolCue);
    expect(played.played.where(_clicks.contains), isNotEmpty);
    expect(felt.mediumCount, greaterThanOrEqualTo(1), reason: 'full power');
  });
}
