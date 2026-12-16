import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/core/ui/feedback/audio_session.dart';

/// Universal one-shot UI sounds. Content-blind — these are event sounds, not
/// tied to any message/answer content. Any feature can add a value here.
enum AppSound {
  // Chat
  chatSend,
  chatReceive,
  streakCaptureReady, // recording stopped and a valid take is ready to review
  streakSend, // captured streak entered the chat outbox
  voiceSend, // a valid voice note stopped and entered the chat outbox
  voiceDelete, // a captured voice note was deliberately discarded
  // Games — shared beats across This or That / Truth or Dare / 36 Questions.
  gameMatch, // both partners aligned — the celebratory beat
  gameCardFlip, // Truth or Dare card flip
  gameTruth, // the flip landed on TRUTH -- a descending fifth, at rest
  gameDare, // the flip landed on DARE -- a rising third, leaning forward
  gameEnvelopeOpen, // Truth or Dare: the seal cracks and the flap lifts
  gamePaperSlide, // Truth or Dare: the folded paper slides out
  gamePaperUnfold, // Truth or Dare: the paper unfolds
  gamePaperCrumple, // Truth or Dare: the round's paper balled up and thrown out
  gamePenWrite, // Truth or Dare: a few strokes of the pen writing an answer
  gameWordWrong, // Word Hunt: a dragged word that is not the word -- a soft "uh-uh"
  gameWordFound, // Word Hunt: the word found -- a rising run of bright notes
  gameAnswer, // a partner's answer landing on the result screen
  gameDice, // Snakes and Ladders: the die landing
  gameStep, // Snakes and Ladders: one cell of a token's walk
  gameLadder, // Snakes and Ladders: climbing -- a rising arpeggio
  gameSnake, // Snakes and Ladders: sliding -- the same shape inverted
  gameReveal, // a round result / answer reveal
  gameTap, // option / choice selection
  gameComplete, // session finished (end screen)
  gameFire, // Paint Ball shot leaves the player's cover
  gameHit, // Paint Ball direct hit
  gameMiss, // Paint Ball miss/opening reveal
  gameKnockout, // Paint Ball final life
  gamePenaltyReveal, // Paint Ball loser sees the persisted prompt
  gameChessMove, // Chess: a move -- one soft wooden knock
  gameChessCapture, // Chess: a capture -- two knocks, the second lower
  gameChessCastle, // Chess: castling -- two equal knocks, king and rook
  gameChessCheck, // Chess: check -- two rising bell notes
  gamePoolCue, // Pool: the cue's tip striking the cue ball
  gamePoolClickSoft, // Pool: two balls meeting gently
  gamePoolClickHard, // Pool: two balls meeting hard
  gamePoolRail, // Pool: a ball reaching a cushion -- a dull thud
  gamePoolPocket, // Pool: a ball dropping into a pocket
  // Our time together
  togetherHearts, // the two hearts become one; little hearts burst and rise
  togetherCountTick, // each number as the days together count up
  togetherBarTick, // a day bar passing the middle as the strip slides
  togetherBarTickFuture, // the same, on a day to come: pitched down, bassier
}

/// Back-compat alias for the original chat-only names. Existing chat call sites
/// use `ChatSound.send` / `ChatSound.receive`; keep them working unchanged.
abstract final class ChatSound {
  static const AppSound send = AppSound.chatSend;
  static const AppSound receive = AppSound.chatReceive;
}

/// Injectable one-shot sound player. Universal (any feature can use it).
/// Playback failures are silent no-ops and never block the caller.
abstract class SoundService {
  /// Preloads the clips so the first play has no cold-start latency.
  Future<void> preload();

  /// Plays [sound] if audio is available. Never throws.
  void play(AppSound sound);
}

/// Test double: records calls, plays nothing.
class FakeSoundService implements SoundService {
  final List<AppSound> played = [];
  int preloadCount = 0;

  @override
  Future<void> preload() async => preloadCount++;

  @override
  void play(AppSound sound) => played.add(sound);
}

/// Real player. One preloaded AudioPlayer per sound, on AppAudioContexts.chirp
/// (no Android focus, iOS ambient) via the AudioSessionCoordinator.
class AudioPlayerSoundService implements SoundService {
  AudioPlayerSoundService({
    AudioSessionCoordinator? session,
    AudioPlayer Function()? createPlayer,
    bool Function()? isVisible,
  }) : _isVisible = isVisible,
       _session =
           session ??
           AudioSessionCoordinator(port: const AudioplayersSessionPort()),
       _createPlayer = createPlayer ?? AudioPlayer.new;

  /// Owns every audio-context decision; see AudioSessionCoordinator.
  final AudioSessionCoordinator _session;

  /// Test seam: a host with no audio plugin hands in a player double.
  final AudioPlayer Function() _createPlayer;

  /// Whether Attune's content is on screen (appContentVisibleProvider).
  /// Stories Wave 3: the app stays mounted behind the privacy cover and the
  /// lock check, so a sound fired there (a partner's game move, a chirp)
  /// is dropped rather than heard. Null plays always.
  final bool Function()? _isVisible;

  // AssetSource paths are relative to the `assets/` prefix already declared in
  // pubspec, so they start at `sounds/…`.
  //
  // Per-asset load failures are caught individually (see preload), so a missing
  // or unsupported clip is a silent no-op and never breaks other sounds.
  static const _assets = {
    AppSound.chatSend: 'sounds/chat_send.wav',
    AppSound.chatReceive: 'sounds/chat_receive.wav',
    AppSound.streakCaptureReady: 'sounds/streak_capture_ready.wav',
    AppSound.streakSend: 'sounds/streak_send.wav',
    AppSound.voiceSend: 'sounds/voice_send.wav',
    AppSound.voiceDelete: 'sounds/voice_delete.wav',
    AppSound.gameMatch: 'sounds/game_match.wav',
    AppSound.gameCardFlip: 'sounds/game_card_flip.wav',
    AppSound.gameTruth: 'sounds/game_truth.wav',
    AppSound.gameDare: 'sounds/game_dare.wav',
    AppSound.gameEnvelopeOpen: 'sounds/game_envelope_open.wav',
    AppSound.gamePaperSlide: 'sounds/game_paper_slide.wav',
    AppSound.gamePaperUnfold: 'sounds/game_paper_unfold.wav',
    AppSound.gamePenWrite: 'sounds/game_pen_write.wav',
    AppSound.gamePaperCrumple: 'sounds/game_paper_crumple.wav',
    AppSound.gameWordWrong: 'sounds/game_word_wrong.wav',
    AppSound.gameWordFound: 'sounds/game_word_found.wav',
    AppSound.gameAnswer: 'sounds/game_answer.wav',
    AppSound.gameDice: 'sounds/game_dice.wav',
    AppSound.gameStep: 'sounds/game_step.wav',
    AppSound.gameLadder: 'sounds/game_ladder.wav',
    AppSound.gameSnake: 'sounds/game_snake.wav',
    AppSound.gameReveal: 'sounds/game_reveal.wav',
    AppSound.gameTap: 'sounds/game_tap.wav',
    AppSound.gameComplete: 'sounds/game_complete.wav',
    AppSound.gameFire: 'sounds/game_fire.wav',
    AppSound.gameHit: 'sounds/game_hit.wav',
    AppSound.gameMiss: 'sounds/game_miss.wav',
    AppSound.gameKnockout: 'sounds/game_knockout.wav',
    AppSound.gamePenaltyReveal: 'sounds/game_penalty_reveal.wav',
    AppSound.gameChessMove: 'sounds/game_chess_move.wav',
    AppSound.gameChessCapture: 'sounds/game_chess_capture.wav',
    AppSound.gameChessCastle: 'sounds/game_chess_castle.wav',
    AppSound.gameChessCheck: 'sounds/game_chess_check.wav',
    AppSound.gamePoolCue: 'sounds/game_pool_cue.wav',
    AppSound.gamePoolClickSoft: 'sounds/game_pool_click_soft.wav',
    AppSound.gamePoolClickHard: 'sounds/game_pool_click_hard.wav',
    AppSound.gamePoolRail: 'sounds/game_pool_rail.wav',
    AppSound.gamePoolPocket: 'sounds/game_pool_pocket.wav',
    AppSound.togetherHearts: 'sounds/together_hearts.wav',
    AppSound.togetherCountTick: 'sounds/together_count_tick.wav',
    AppSound.togetherBarTick: 'sounds/together_bar_tick.wav',
    AppSound.togetherBarTickFuture: 'sounds/together_bar_tick_future.wav',
  };

  final Map<AppSound, AudioPlayer> _players = {};
  bool _ready = false;
  bool _preloading = false;

  @override
  Future<void> preload() async {
    if (_ready || _preloading) return;
    _preloading = true;
    try {
      // Chirps never take Android audio focus and are ambient on iOS. The
      // old respectSilence config helper silently defaulted to
      // AUDIOFOCUS_GAIN, which stopped the person's music permanently.
      await _session.applyChirpGlobalContext();
      for (final entry in _assets.entries) {
        // Per-asset guard: a missing clip (e.g. game_*.wav not yet added) loads
        // nothing for that key and is skipped, without aborting the others.
        AudioPlayer? player;
        try {
          final created = player = _createPlayer();
          created
            ..setReleaseMode(ReleaseMode.stop)
            ..setPlayerMode(PlayerMode.lowLatency);
          // Per player: on Android this is the context that actually
          // governs focus and stream for this player.
          await _session.configureChirpPlayer(created.setAudioContext);
          await created.setSource(AssetSource(entry.value));
          _players[entry.key] = created;
        } catch (_) {
          // A player that got this far holds a native player: release it
          // rather than leak one per failed clip.
          final failed = player;
          if (failed != null) {
            unawaited(
              Future.sync(failed.dispose).catchError((Object _) {}),
            );
          }
          if (kDebugMode) {
            debugPrint('[sound] ${entry.value} unavailable: silent no-op');
          }
        }
      }
      // Ready if at least one clip loaded; play() no-ops any missing key.
      _ready = true;
    } catch (e) {
      // Audio unavailable (e.g. test host, missing assets) — stay a no-op.
      _ready = false;
      if (kDebugMode) debugPrint('[sound] preload failed: silent no-op');
    } finally {
      _preloading = false;
    }
  }

  @override
  void play(AppSound sound) {
    if (!(_isVisible?.call() ?? true)) return;
    // Lazily preload if startup didn't (so the feature works even without an
    // explicit preload); the first play may be silent while it warms up, but
    // subsequent plays are ready. Never awaits, never throws into the caller.
    if (!_ready) {
      unawaited(preload());
      return;
    }
    final player = _players[sound];
    if (player == null) return;
    // iOS re-asserts ambient before each chirp (AVAudioSession is global and
    // a voice note / video may have moved it); Android is a no-op here.
    // Future.sync: even a beforeChirp that throws synchronously lands in
    // the catchError below rather than in the caller.
    Future.sync(() => _session.beforeChirp(player.setAudioContext))
        .then((_) => player.seek(Duration.zero))
        .then((_) => player.resume())
        .catchError((_) {});
  }

  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
    _players.clear();
  }
}

/// Overridden in app startup / by the real impl. Now returns the real
/// audioplayers-backed implementation.
final soundServiceProvider = Provider<SoundService>((ref) {
  final service = AudioPlayerSoundService(
    session: ref.read(audioSessionProvider),
    isVisible: () => ref.read(appContentVisibleProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
