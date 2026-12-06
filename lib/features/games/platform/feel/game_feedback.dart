import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something that just happened in a game.
///
/// Games name the event and nothing else. Which clip plays and how the phone
/// taps back is decided here, once, so every game answers a tap the same way
/// and a new sound pack is a change to this file rather than to ten games.
enum GameEvent {
  /// A finger chose something.
  tap,

  /// A piece or an answer went down.
  place,

  /// Two things agreed: a match, a found word.
  match,

  /// Something hidden was shown.
  reveal,

  /// The move passed to the other player.
  turn,

  /// The game finished.
  complete,

  /// A card began to turn.
  flip,

  /// The card landed on a truth.
  truth,

  /// The card landed on a dare.
  dare,

  /// A die landed.
  roll,

  /// A token reached the next square.
  step,

  /// A token went up a ladder.
  climb,

  /// A token went down a snake.
  slide,
}

class GameFeedback {
  GameFeedback(this._ref);

  final Ref _ref;

  /// The clip for each event. Every event has one.
  static const Map<GameEvent, AppSound> sounds = {
    GameEvent.tap: AppSound.gameTap,
    GameEvent.place: AppSound.gameAnswer,
    GameEvent.match: AppSound.gameMatch,
    GameEvent.reveal: AppSound.gameReveal,
    GameEvent.turn: AppSound.gameAnswer,
    GameEvent.complete: AppSound.gameComplete,
    GameEvent.flip: AppSound.gameCardFlip,
    GameEvent.truth: AppSound.gameTruth,
    GameEvent.dare: AppSound.gameDare,
    GameEvent.roll: AppSound.gameDice,
    GameEvent.step: AppSound.gameStep,
    GameEvent.climb: AppSound.gameLadder,
    GameEvent.slide: AppSound.gameSnake,
  };

  void fire(GameEvent event) {
    final prefs = _ref.read(gamePrefsProvider);

    if (prefs.sound) {
      _ref.read(soundServiceProvider).play(sounds[event]!);
    }
    if (!prefs.haptics) return;

    final haptics = _ref.read(hapticsProvider);
    switch (event) {
      case GameEvent.tap:
      case GameEvent.flip:
      case GameEvent.step:
        haptics.selection();
      case GameEvent.place:
      case GameEvent.reveal:
      case GameEvent.turn:
      case GameEvent.truth:
      case GameEvent.climb:
        haptics.light();
      case GameEvent.match:
      case GameEvent.complete:
      case GameEvent.dare:
      case GameEvent.roll:
      case GameEvent.slide:
        haptics.medium();
    }
  }

  /// One step of something continuous under a finger: a letter crossed, a
  /// cell walked. Felt, never heard; follows the Vibration switch.
  void tick() {
    if (!_ref.read(gamePrefsProvider).haptics) return;
    _ref.read(hapticsProvider).selection();
  }
}

final gameFeedbackProvider = Provider<GameFeedback>(GameFeedback.new);
