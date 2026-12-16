import 'package:attune/features/games/platform/feel/game_music.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

/// A player that records what it was asked, and how loud it was left.
class _FakePlayer implements GameMusicPlayer {
  _FakePlayer({this.loads = true});

  final bool loads;
  final List<String> asked = [];
  double volume = -1;
  bool sounding = false;

  @override
  Future<void> load() async {
    asked.add('load');
    if (!loads) throw StateError('no audio here');
  }

  @override
  Future<void> play() async {
    asked.add('play');
    sounding = true;
  }

  @override
  Future<void> pause() async {
    asked.add('pause');
    sounding = false;
  }

  @override
  Future<void> setVolume(double value) async => volume = value;

  @override
  Future<void> dispose() async => asked.add('dispose');
}

/// The games' background music (owner 2026-12-13): one looping track for
/// every game, while a game's screen is up.
void main() {
  late _FakePlayer player;

  GameMusic music({bool enabled = true, bool loads = true}) {
    player = _FakePlayer(loads: loads);
    return GameMusic(createPlayer: () => player, enabled: enabled);
  }

  int plays() => player.asked.where((call) => call == 'play').length;

  test('silent until a game screen holds it', () {
    fakeAsync((async) {
      music();
      async.elapse(const Duration(seconds: 5));
      expect(player.asked, isEmpty);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a held screen starts it, and it comes up from nothing to its '
      'quiet level', () {
    fakeAsync((async) {
      final m = music()..hold();
      async.flushMicrotasks();
      expect(player.asked, ['load', 'play']);
      expect(player.volume, lessThan(0.05));

      async.elapse(const Duration(seconds: 2));
      expect(player.volume, moreOrLessEquals(GameMusic.level));
      expect(GameMusic.level, lessThanOrEqualTo(0.3), reason: 'under talk');
      expect(player.sounding, isTrue);
      // Up and steady: nothing left ticking.
      expect(async.pendingTimers, isEmpty);
      m.dispose();
    });
  });

  test('the last screen going fades it out and pauses it', () {
    fakeAsync((async) {
      final m = music()..hold();
      async.elapse(const Duration(seconds: 2));
      m.release();
      async.elapse(const Duration(seconds: 3));
      expect(player.sounding, isFalse);
      expect(player.volume, 0);
      expect(async.pendingTimers, isEmpty);
      m.dispose();
    });
  });

  test('one screen giving way to the next does not restart it', () {
    fakeAsync((async) {
      final m = music()..hold();
      async.elapse(const Duration(seconds: 2));
      // The router swaps the result for the next turn: gone, then held
      // again a moment later.
      m.release();
      async.elapse(const Duration(milliseconds: 200));
      m.hold();
      async.elapse(const Duration(seconds: 3));
      expect(plays(), 1);
      expect(player.asked, isNot(contains('pause')));
      expect(player.volume, moreOrLessEquals(GameMusic.level));
      m.dispose();
    });
  });

  test('two screens up at once: it plays until both have gone', () {
    fakeAsync((async) {
      final m =
          music()
            ..hold()
            ..hold();
      async.elapse(const Duration(seconds: 2));
      m.release();
      async.elapse(const Duration(seconds: 3));
      expect(player.sounding, isTrue);
      m.release();
      async.elapse(const Duration(seconds: 3));
      expect(player.sounding, isFalse);
      m.dispose();
    });
  });

  test('Music switched off stops it; on again, it comes back if a screen '
      'still holds it', () {
    fakeAsync((async) {
      final m = music()..hold();
      async.elapse(const Duration(seconds: 2));
      m.enabled = false;
      async.elapse(const Duration(seconds: 2));
      expect(player.sounding, isFalse);

      m.enabled = true;
      async.elapse(const Duration(seconds: 2));
      expect(player.sounding, isTrue);
      expect(player.volume, moreOrLessEquals(GameMusic.level));
      // Loaded once, however often it stops and starts.
      expect(player.asked.where((call) => call == 'load'), hasLength(1));
      m.dispose();
    });
  });

  test('switched off before a game opens, it never loads', () {
    fakeAsync((async) {
      final m = music(enabled: false)..hold();
      async.elapse(const Duration(seconds: 2));
      expect(player.asked, isEmpty);
      m.dispose();
    });
  });

  test('the app leaving the screen pauses it at once; coming back '
      'resumes it', () {
    fakeAsync((async) {
      final m = music()..hold();
      async.elapse(const Duration(seconds: 2));
      m.visible = false;
      async.flushMicrotasks();
      expect(player.sounding, isFalse, reason: 'no fade into the pocket');

      m.visible = true;
      async.elapse(const Duration(seconds: 2));
      expect(player.sounding, isTrue);
      expect(player.volume, moreOrLessEquals(GameMusic.level));
      m.dispose();
    });
  });

  test('no audio on this device: silent, and nothing left running', () {
    fakeAsync((async) {
      final m = music(loads: false)..hold();
      async.elapse(const Duration(seconds: 2));
      expect(player.asked, ['load']);
      m.release();
      m.hold();
      async.elapse(const Duration(seconds: 2));
      // Not asked again.
      expect(player.asked, ['load']);
      expect(async.pendingTimers, isEmpty);
      m.dispose();
    });
  });

  test('with no player at all it is a no-op', () {
    fakeAsync((async) {
      final m =
          GameMusic(createPlayer: null)
            ..hold()
            ..release();
      async.elapse(const Duration(seconds: 2));
      expect(async.pendingTimers, isEmpty);
      m.dispose();
    });
  });

  test('disposed mid-fade, it stops and lets the player go', () {
    fakeAsync((async) {
      final m = music()..hold();
      async.elapse(const Duration(milliseconds: 200));
      m.dispose();
      async.flushMicrotasks();
      expect(player.asked.last, 'dispose');
      expect(async.pendingTimers, isEmpty);
    });
  });
}
