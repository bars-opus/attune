import 'dart:async';
import 'dart:io';

import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/core/ui/feedback/audio_session.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What plays the games' one track, on a loop.
abstract class GameMusicPlayer {
  /// Makes the track ready. Throws where there is no audio to be had.
  Future<void> load();

  /// Plays on from where it was, round and round.
  Future<void> play();

  Future<void> pause();

  Future<void> setVolume(double value);

  Future<void> dispose();
}

/// The games' background music (owner 2026-12-13): one soft looping track,
/// the same for every game, for as long as a game's screen is up.
///
/// A game screen [hold]s it while it is on screen and [release]s it when
/// it goes; the music plays while anything holds it, Music is switched on
/// ([enabled]) and Attune is on screen ([visible]). It comes up from
/// nothing and fades away, and a screen giving way to the next one (a
/// round's result to the next turn) does not stop it: it lingers a moment
/// for the next hold.
///
/// It never throws into a screen: a device with no audio, or a player
/// that fails, is silence.
class GameMusic {
  GameMusic({
    required GameMusicPlayer Function()? createPlayer,
    bool enabled = true,
    bool visible = true,
  }) : _createPlayer = createPlayer,
       _enabled = enabled,
       _visible = visible;

  /// How loud it plays, of the player's full volume: under the games' own
  /// sounds and under talk.
  static const double level = 0.22;

  static const Duration _fadeIn = Duration(milliseconds: 900);
  static const Duration _fadeOut = Duration(milliseconds: 500);
  static const Duration _step = Duration(milliseconds: 50);

  /// How long it plays on with nothing holding it, for the next screen.
  static const Duration _linger = Duration(milliseconds: 700);

  /// Null: no music at all (a test host).
  final GameMusicPlayer Function()? _createPlayer;

  GameMusicPlayer? _player;
  bool _loading = false;
  bool _loaded = false;

  /// The player could not load: not asked again.
  bool _dead = false;
  bool _disposed = false;

  int _holds = 0;
  bool _enabled;
  bool _visible;

  /// The player has been told to play and not yet to pause.
  bool _sounding = false;

  /// How loud it is now, 0 to [level].
  double _volume = 0;

  Timer? _fade;
  Timer? _lingering;

  /// Music is switched on in the games' settings.
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    _sync();
  }

  /// Attune is on screen: the app is in front and not locked.
  set visible(bool value) {
    if (_visible == value) return;
    _visible = value;
    if (!value) {
      // Off the screen is at once: nothing fades out in a pocket.
      _silence();
    } else {
      _sync();
    }
  }

  /// A game screen is up.
  void hold() {
    _holds++;
    _lingering?.cancel();
    _lingering = null;
    _sync();
  }

  /// That screen has gone.
  void release() {
    if (_holds > 0) _holds--;
    if (_holds > 0) return;
    if (!_sounding) return;
    // The next screen may be a frame away.
    _lingering?.cancel();
    _lingering = Timer(_linger, () {
      _lingering = null;
      _sync();
    });
  }

  bool get _wanted => _holds > 0 && _enabled && _visible && !_disposed;

  void _sync() {
    if (_disposed || _dead || _createPlayer == null) return;
    if (_wanted) {
      _start();
    } else if (_sounding && _lingering == null) {
      _fadeTo(0);
    }
  }

  void _start() {
    if (!_loaded) {
      if (_loading) return;
      _loading = true;
      final player = _player = _createPlayer!();
      Future.sync(player.load).then(
        (_) {
          _loading = false;
          _loaded = true;
          if (_disposed) return;
          _sync();
        },
        onError: (Object _) {
          _loading = false;
          _dead = true;
        },
      );
      return;
    }
    if (!_sounding) {
      _sounding = true;
      _ask((player) => player.setVolume(_volume));
      _ask((player) => player.play());
    }
    _fadeTo(level);
  }

  /// Moves the volume to [target] in steps; at nothing, pauses.
  void _fadeTo(double target) {
    _fade?.cancel();
    _fade = null;
    if (_volume == target) {
      if (target == 0) _silence();
      return;
    }
    final over = target > _volume ? _fadeIn : _fadeOut;
    final stride = level / (over.inMilliseconds / _step.inMilliseconds);
    _fade = Timer.periodic(_step, (timer) {
      if (target > _volume) {
        _volume = (_volume + stride).clamp(0.0, target);
      } else {
        _volume = (_volume - stride).clamp(target, level);
      }
      _ask((player) => player.setVolume(_volume));
      if (_volume == target) {
        timer.cancel();
        _fade = null;
        if (target == 0) _silence();
      }
    });
  }

  /// Paused, at nothing, with nothing left ticking.
  void _silence() {
    _fade?.cancel();
    _fade = null;
    _lingering?.cancel();
    _lingering = null;
    _volume = 0;
    if (!_sounding) return;
    _sounding = false;
    _ask((player) => player.setVolume(0));
    _ask((player) => player.pause());
  }

  /// A call on the player that can fail without anyone hearing of it.
  void _ask(Future<void> Function(GameMusicPlayer player) call) {
    final player = _player;
    if (player == null) return;
    unawaited(Future.sync(() => call(player)).catchError((Object _) {}));
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _fade?.cancel();
    _fade = null;
    _lingering?.cancel();
    _lingering = null;
    _sounding = false;
    _ask((player) => player.dispose());
    _player = null;
  }
}

/// The track, through audioplayers: looping, mixed with whatever else the
/// phone is playing, and never taking the audio away from it.
class AudioplayersGameMusicPlayer implements GameMusicPlayer {
  static const String asset = 'sounds/game_music.wav';

  AudioPlayer? _player;

  @override
  Future<void> load() async {
    final player = _player = AudioPlayer();
    await player.setAudioContext(AppAudioContexts.gameMusic);
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setVolume(0);
    await player.setSource(AssetSource(asset));
  }

  @override
  Future<void> play() async => _player?.resume();

  @override
  Future<void> pause() async => _player?.pause();

  @override
  Future<void> setVolume(double value) async => _player?.setVolume(value);

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    await player?.dispose();
  }
}

/// The games' music. It follows the Music switch and whether Attune is on
/// screen by itself; a game screen only holds and releases it
/// ([GameMusicHold]).
final gameMusicProvider = Provider<GameMusic>((ref) {
  // Under `flutter test` there is no audio plugin, and nothing should try
  // one from every game screen a test builds: no player, and nothing
  // listened to (the app's visibility keeps a lifecycle listener of its
  // own, which a test stepping the lifecycle by hand would trip over).
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    final silent = GameMusic(createPlayer: null);
    ref.onDispose(silent.dispose);
    return silent;
  }
  final music = GameMusic(
    createPlayer: AudioplayersGameMusicPlayer.new,
    enabled: ref.read(gamePrefsProvider).music,
    visible: ref.read(appContentVisibleProvider),
  );
  ref
    ..listen<bool>(
      gamePrefsProvider.select((prefs) => prefs.music),
      (_, on) => music.enabled = on,
    )
    ..listen<bool>(
      appContentVisibleProvider,
      (_, visible) => music.visible = visible,
    )
    ..onDispose(music.dispose);
  return music;
});

/// Holds the games' music for as long as it is on screen. The games'
/// scaffold wraps itself in one, so every game screen plays the music
/// with nothing to do.
///
/// A plain State, so a screen built with no ProviderScope above it (as
/// some widget tests build one) is simply a screen with no music.
class GameMusicHold extends StatefulWidget {
  const GameMusicHold({super.key, required this.child});

  final Widget child;

  @override
  State<GameMusicHold> createState() => _GameMusicHoldState();
}

class _GameMusicHoldState extends State<GameMusicHold> {
  /// Kept from initState: there is no looking it up in dispose.
  GameMusic? _music;

  @override
  void initState() {
    super.initState();
    try {
      final music = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(gameMusicProvider);
      music.hold();
      _music = music;
    } catch (_) {
      // No scope, or nothing to read the switch from: no music.
    }
  }

  @override
  void dispose() {
    _music?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
