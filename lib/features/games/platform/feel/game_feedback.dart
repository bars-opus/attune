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

  /// An envelope's seal cracked and its flap lifted.
  unseal,

  /// A folded paper slid out of its envelope.
  paperOut,

  /// A folded paper opened.
  unfold,

  /// A pen wrote a few strokes. Fired again and again while it writes:
  /// heard, never felt.
  write,

  /// A paper was balled up and thrown out.
  crumple,

  /// A guess that was not it: Word Hunt's dragged letters shake their head.
  wrong,

  /// The word was found: Word Hunt's letters hop.
  found,

  /// A chess piece went to an empty square.
  pieceMove,

  /// A chess piece took another.
  capture,

  /// A king castled: the king and the rook moved together.
  castle,

  /// A king was put in check. Fired a moment after the move's own sound.
  check,

  /// Pool: the cue's tip struck the cue ball.
  cueStrike,

  /// Pool: two balls met gently.
  ballClick,

  /// Pool: two balls met hard.
  ballClickHard,

  /// Pool: a ball reached a cushion. Heard, never felt (a break would be a
  /// rattle).
  railHit,

  /// Pool: a ball dropped into a pocket.
  pocketDrop,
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
    GameEvent.unseal: AppSound.gameEnvelopeOpen,
    GameEvent.paperOut: AppSound.gamePaperSlide,
    GameEvent.unfold: AppSound.gamePaperUnfold,
    GameEvent.write: AppSound.gamePenWrite,
    GameEvent.crumple: AppSound.gamePaperCrumple,
    GameEvent.wrong: AppSound.gameWordWrong,
    GameEvent.found: AppSound.gameWordFound,
    GameEvent.pieceMove: AppSound.gameChessMove,
    GameEvent.capture: AppSound.gameChessCapture,
    GameEvent.castle: AppSound.gameChessCastle,
    GameEvent.check: AppSound.gameChessCheck,
    GameEvent.cueStrike: AppSound.gamePoolCue,
    GameEvent.ballClick: AppSound.gamePoolClickSoft,
    GameEvent.ballClickHard: AppSound.gamePoolClickHard,
    GameEvent.railHit: AppSound.gamePoolRail,
    GameEvent.pocketDrop: AppSound.gamePoolPocket,
  };

  void fire(GameEvent event) {
    final prefs = _ref.read(gamePrefsProvider);

    if (prefs.sound) {
      _ref.read(soundServiceProvider).play(sounds[event]!);
    }
    if (!prefs.haptics) return;

    final haptics = _ref.read(hapticsProvider);
    switch (event) {
      case GameEvent.write:
      case GameEvent.railHit:
        // Repeats while the pen moves, or a break's balls hit the cushions:
        // a buzz for each would be a rattle.
        return;
      case GameEvent.tap:
      case GameEvent.flip:
      case GameEvent.step:
      case GameEvent.paperOut:
        haptics.selection();
      case GameEvent.place:
      case GameEvent.reveal:
      case GameEvent.turn:
      case GameEvent.truth:
      case GameEvent.climb:
      case GameEvent.unseal:
      case GameEvent.unfold:
      case GameEvent.crumple:
      case GameEvent.pieceMove:
      case GameEvent.castle:
      case GameEvent.cueStrike:
      case GameEvent.ballClick:
      case GameEvent.ballClickHard:
        haptics.light();
      case GameEvent.match:
      case GameEvent.complete:
      case GameEvent.dare:
      case GameEvent.roll:
      case GameEvent.slide:
      case GameEvent.wrong:
      case GameEvent.found:
      case GameEvent.capture:
      case GameEvent.check:
      case GameEvent.pocketDrop:
        haptics.medium();
    }
  }

  /// [event]'s clip alone, never felt; follows the Sound switch. For a
  /// game that chooses its own haptics and spaces them out (Pool's
  /// PoolFeel).
  void play(GameEvent event) {
    if (!_ref.read(gamePrefsProvider).sound) return;
    _ref.read(soundServiceProvider).play(sounds[event]!);
  }

  /// A tap felt, never heard: light, or [medium]; follows the Vibration
  /// switch.
  void buzz({bool medium = false}) {
    if (!_ref.read(gamePrefsProvider).haptics) return;
    final haptics = _ref.read(hapticsProvider);
    medium ? haptics.medium() : haptics.light();
  }

  /// One step of something continuous under a finger: a letter crossed, a
  /// cell walked. Felt, never heard; follows the Vibration switch.
  void tick() {
    if (!_ref.read(gamePrefsProvider).haptics) return;
    _ref.read(hapticsProvider).selection();
  }
}

final gameFeedbackProvider = Provider<GameFeedback>(GameFeedback.new);
