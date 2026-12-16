import 'dart:io';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';

void main() {
  late FakeSoundService sound;
  late FakeHaptics haptics;

  Future<ProviderContainer> container([
    Map<String, Object> stored = const {},
  ]) async {
    sound = FakeSoundService();
    haptics = FakeHaptics();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await testPrefs(stored)),
        soundServiceProvider.overrideWithValue(sound),
        hapticsProvider.overrideWithValue(haptics),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  int hapticTotal() =>
      haptics.lightCount + haptics.selectionCount + haptics.mediumCount;

  test('every event has a sound', () {
    // A new event added without a clip would otherwise fail at the moment
    // a player triggers it, not here.
    for (final event in GameEvent.values) {
      expect(
        GameFeedback.sounds.containsKey(event),
        isTrue,
        reason: '$event has no sound',
      );
    }
  });

  test('every clip an event plays has a file on disk', () {
    // A clip named in the map but missing from assets/sounds is silent on a
    // phone: the player preloads each one and drops a failure quietly.
    final clips = GameFeedback.sounds.values.toSet();
    expect(clips, isNotEmpty);
    final service =
        File('lib/core/ui/feedback/sound_service.dart').readAsStringSync();
    for (final clip in clips) {
      final line = RegExp(
        "AppSound\\.${clip.name}: '(sounds/[^']+)'",
      ).firstMatch(service);
      expect(line, isNotNull, reason: '$clip has no path in the service');
      final path = 'assets/${line!.group(1)}';
      expect(File(path).existsSync(), isTrue, reason: '$clip: $path');
    }
  });

  test('every event plays its sound, and all but the pen one tap you can feel', () async {
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);

    for (final event in GameEvent.values) {
      feedback.fire(event);
    }

    expect(sound.played, [
      for (final event in GameEvent.values) GameFeedback.sounds[event],
    ]);
    // All but the pen writing, which repeats while it writes, and a pool
    // ball reaching a cushion: heard only.
    expect(hapticTotal(), GameEvent.values.length - 2);
  });

  test('bigger moments tap harder', () async {
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);

    feedback.fire(GameEvent.tap);
    expect(haptics.selectionCount, 1);

    feedback.fire(GameEvent.place);
    expect(haptics.lightCount, 1);

    feedback.fire(GameEvent.complete);
    expect(haptics.mediumCount, 1);
  });

  test('a card turning, and landing on a truth or a dare, each have their '
      'own clip', () {
    expect(GameFeedback.sounds[GameEvent.flip], AppSound.gameCardFlip);
    expect(GameFeedback.sounds[GameEvent.truth], AppSound.gameTruth);
    expect(GameFeedback.sounds[GameEvent.dare], AppSound.gameDare);
  });

  test('a turn ticks, a truth taps and a dare lands harder', () async {
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);

    feedback.fire(GameEvent.flip);
    expect(haptics.selectionCount, 1);

    feedback.fire(GameEvent.truth);
    expect(haptics.lightCount, 1);

    feedback.fire(GameEvent.dare);
    expect(haptics.mediumCount, 1);
    expect(hapticTotal(), 3);
  });

  test('a roll, a step, a climb and a slide each have their own sound', () {
    expect(GameFeedback.sounds[GameEvent.roll], AppSound.gameDice);
    expect(GameFeedback.sounds[GameEvent.step], AppSound.gameStep);
    expect(GameFeedback.sounds[GameEvent.climb], AppSound.gameLadder);
    expect(GameFeedback.sounds[GameEvent.slide], AppSound.gameSnake);
  });

  test('a step ticks, a climb taps, a roll and a slide land harder', () async {
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);

    feedback.fire(GameEvent.step);
    expect(haptics.selectionCount, 1);

    feedback.fire(GameEvent.climb);
    expect(haptics.lightCount, 1);

    feedback.fire(GameEvent.roll);
    feedback.fire(GameEvent.slide);
    expect(haptics.mediumCount, 2);
    expect(hapticTotal(), 4);
    expect(sound.played, [
      AppSound.gameStep,
      AppSound.gameLadder,
      AppSound.gameDice,
      AppSound.gameSnake,
    ]);
  });

  test('the envelope\'s sounds, and the pen\'s, are in the app', () {
    for (final clip in [
      'game_envelope_open.wav',
      'game_paper_slide.wav',
      'game_paper_unfold.wav',
      'game_pen_write.wav',
      'game_paper_crumple.wav',
      'game_word_wrong.wav',
      'game_word_found.wav',
    ]) {
      final file = File('assets/sounds/$clip');
      expect(file.existsSync(), isTrue, reason: clip);
      // A clip, not an empty header.
      expect(file.lengthSync(), greaterThan(4000), reason: clip);
    }
  });

  test('every event keeps the sound and the tap it had', () async {
    // The whole map, pinned: four events were added for Snakes and Ladders,
    // and no event that was there before them changed its clip or its tap.
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);
    const expected = <GameEvent, (AppSound, String)>{
      GameEvent.tap: (AppSound.gameTap, 'selection'),
      GameEvent.place: (AppSound.gameAnswer, 'light'),
      GameEvent.match: (AppSound.gameMatch, 'medium'),
      GameEvent.reveal: (AppSound.gameReveal, 'light'),
      GameEvent.turn: (AppSound.gameAnswer, 'light'),
      GameEvent.complete: (AppSound.gameComplete, 'medium'),
      GameEvent.flip: (AppSound.gameCardFlip, 'selection'),
      GameEvent.truth: (AppSound.gameTruth, 'light'),
      GameEvent.dare: (AppSound.gameDare, 'medium'),
      GameEvent.roll: (AppSound.gameDice, 'medium'),
      GameEvent.step: (AppSound.gameStep, 'selection'),
      GameEvent.climb: (AppSound.gameLadder, 'light'),
      GameEvent.slide: (AppSound.gameSnake, 'medium'),
      // Truth or Dare's envelope opening (owner 2026-12-13).
      GameEvent.unseal: (AppSound.gameEnvelopeOpen, 'light'),
      GameEvent.paperOut: (AppSound.gamePaperSlide, 'selection'),
      GameEvent.unfold: (AppSound.gamePaperUnfold, 'light'),
      // The answer written out on the result's paper: heard, not felt
      // (it repeats while the pen moves).
      GameEvent.write: (AppSound.gamePenWrite, 'none'),
      // The result's paper balled up and thrown out on Next round.
      GameEvent.crumple: (AppSound.gamePaperCrumple, 'light'),
      // Word Hunt: a wrong word shakes its head, a found word hops
      // (owner 2026-12-14).
      GameEvent.wrong: (AppSound.gameWordWrong, 'medium'),
      GameEvent.found: (AppSound.gameWordFound, 'medium'),
      // Chess: a move knocks, a capture knocks twice and lands harder,
      // castling knocks twice evenly, check rings (2026-12-14 plan).
      GameEvent.pieceMove: (AppSound.gameChessMove, 'light'),
      GameEvent.capture: (AppSound.gameChessCapture, 'medium'),
      GameEvent.castle: (AppSound.gameChessCastle, 'light'),
      GameEvent.check: (AppSound.gameChessCheck, 'medium'),
      // Pool (Spec §9): the cue's tap, a ball's click soft and hard, a
      // cushion (heard only), a ball dropping into a pocket.
      GameEvent.cueStrike: (AppSound.gamePoolCue, 'light'),
      GameEvent.ballClick: (AppSound.gamePoolClickSoft, 'light'),
      GameEvent.ballClickHard: (AppSound.gamePoolClickHard, 'light'),
      GameEvent.railHit: (AppSound.gamePoolRail, 'none'),
      GameEvent.pocketDrop: (AppSound.gamePoolPocket, 'medium'),
    };
    expect(expected.keys.toSet(), GameEvent.values.toSet());
    expect(GameFeedback.sounds, {
      for (final MapEntry(:key, :value) in expected.entries) key: value.$1,
    });
    for (final MapEntry(key: event, value: (_, tap)) in expected.entries) {
      final before = (
        haptics.selectionCount,
        haptics.lightCount,
        haptics.mediumCount,
      );
      feedback.fire(event);
      final felt = (
        haptics.selectionCount - before.$1,
        haptics.lightCount - before.$2,
        haptics.mediumCount - before.$3,
      );
      expect(felt, switch (tap) {
        'selection' => (1, 0, 0),
        'light' => (0, 1, 0),
        'none' => (0, 0, 0),
        _ => (0, 0, 1),
      }, reason: '$event');
    }
  });

  test('a chess move, a capture, castling and check each have their own '
      'clip', () {
    expect(GameFeedback.sounds[GameEvent.pieceMove], AppSound.gameChessMove);
    expect(GameFeedback.sounds[GameEvent.capture], AppSound.gameChessCapture);
    expect(GameFeedback.sounds[GameEvent.castle], AppSound.gameChessCastle);
    expect(GameFeedback.sounds[GameEvent.check], AppSound.gameChessCheck);
  });

  test('chess with Sound off plays nothing, with Vibration off taps nothing',
      () async {
    const chess = [
      GameEvent.pieceMove,
      GameEvent.capture,
      GameEvent.castle,
      GameEvent.check,
    ];
    final quiet = await container({GamePrefsNotifier.soundKey: false});
    for (final event in chess) {
      quiet.read(gameFeedbackProvider).fire(event);
    }
    expect(sound.played, isEmpty);
    expect(hapticTotal(), 4);

    final still = await container({GamePrefsNotifier.hapticsKey: false});
    for (final event in chess) {
      still.read(gameFeedbackProvider).fire(event);
    }
    expect(sound.played, [
      AppSound.gameChessMove,
      AppSound.gameChessCapture,
      AppSound.gameChessCastle,
      AppSound.gameChessCheck,
    ]);
    expect(hapticTotal(), 0);
  });

  test('sound off silences the clips but keeps the vibration', () async {
    final c = await container({GamePrefsNotifier.soundKey: false});

    c.read(gameFeedbackProvider).fire(GameEvent.match);

    expect(sound.played, isEmpty);
    expect(hapticTotal(), 1);
  });

  test('vibration off keeps the sound', () async {
    final c = await container({GamePrefsNotifier.hapticsKey: false});

    c.read(gameFeedbackProvider).fire(GameEvent.match);

    expect(sound.played, [AppSound.gameMatch]);
    expect(hapticTotal(), 0);
  });

  test('a change in settings applies to the very next event', () async {
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);

    feedback.fire(GameEvent.tap);
    c.read(gamePrefsProvider.notifier).setSound(false);
    feedback.fire(GameEvent.tap);

    expect(sound.played, hasLength(1));
  });

  test('a tick is felt and not heard', () async {
    // One step of a drag: a letter crossed, a cell walked. A clip for each
    // would be a machine gun of sound under a finger.
    final c = await container();

    c.read(gameFeedbackProvider).tick();

    expect(haptics.selectionCount, 1);
    expect(hapticTotal(), 1);
    expect(sound.played, isEmpty);
  });

  test('a tick follows the Vibration switch', () async {
    final off = await container({GamePrefsNotifier.hapticsKey: false});
    off.read(gameFeedbackProvider).tick();
    expect(hapticTotal(), 0);
    expect(sound.played, isEmpty);

    // The control: the same tick with Vibration on is felt.
    final on = await container();
    on.read(gameFeedbackProvider).tick();
    expect(haptics.selectionCount, 1);
  });

  test('play is heard and not felt; buzz is felt and not heard; each follows '
      'its switch', () async {
    final c = await container();
    final feedback = c.read(gameFeedbackProvider);
    feedback.play(GameEvent.pocketDrop);
    expect(sound.played, [AppSound.gamePoolPocket]);
    expect(hapticTotal(), 0);
    feedback.buzz();
    feedback.buzz(medium: true);
    expect((haptics.lightCount, haptics.mediumCount), (1, 1));
    expect(sound.played, [AppSound.gamePoolPocket]);

    final quiet = await container({
      GamePrefsNotifier.soundKey: false,
      GamePrefsNotifier.hapticsKey: false,
    });
    quiet.read(gameFeedbackProvider)
      ..play(GameEvent.pocketDrop)
      ..buzz(medium: true);
    expect(sound.played, isEmpty);
    expect(hapticTotal(), 0);
  });
}
