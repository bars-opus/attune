import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';

/// Pool's sounds and haptics (Spec §9), from a shot's strike and its
/// events, on the games' shared [GameFeedback] (its Sound and Vibration
/// switches).
///
/// - The strike: the cue's clip; a light haptic under half power, medium
///   from half up.
/// - Two balls meeting: a soft click, or a hard one from force 96; the cue
///   ball's first contact is also a light haptic.
/// - A cushion: its thud, heard and never felt.
/// - A pocket: its clip and a medium haptic.
///
/// At most one of each clip every [clipGapMs] and one haptic every
/// [buzzGapMs], so a break is a rattle and not a buzz. Time is the shot's
/// own (the strike's moment plus the event's `tMs`), so a replayed shot
/// sounds the same as the shot did, and under Reduce Motion -- where the
/// table hands the first event and every pocket at once -- each pocket is
/// still felt.
class PoolFeel {
  PoolFeel(this._feedback, {int Function()? nowMs})
    : _now = nowMs ?? _wallClock;

  final GameFeedback _feedback;
  final int Function() _now;

  static const int clipGapMs = 45;
  static const int buzzGapMs = 80;

  /// A contact at this force or above is the hard click.
  static const int hardForce = 96;

  static final Stopwatch _clock = Stopwatch()..start();
  static int _wallClock() => _clock.elapsedMilliseconds;

  /// When the shot playing was struck; null before any strike.
  int? _struckAt;
  final Map<GameEvent, int> _lastClip = {};
  int? _lastBuzz;

  /// The cue strikes with [power] (0…1).
  void strike(double power) {
    final at = _now();
    _struckAt = at;
    _lastClip.clear();
    _lastBuzz = null;
    _clip(GameEvent.cueStrike, at);
    _buzz(at, medium: power >= 0.5);
  }

  /// [e] of the shot playing. [cueFirstContact]: the cue ball's first
  /// touch of a ball in this shot.
  void event(PoolEvent e, {required bool cueFirstContact}) {
    final at = (_struckAt ?? _now()) + e.tMs;
    switch (e.kind) {
      case PoolEventKind.ballBall:
        _clip(
          e.force >= hardForce ? GameEvent.ballClickHard : GameEvent.ballClick,
          at,
        );
        if (cueFirstContact) _buzz(at);
      case PoolEventKind.cushion:
        _clip(GameEvent.railHit, at);
      case PoolEventKind.pocketed:
        _clip(GameEvent.pocketDrop, at);
        _buzz(at, medium: true);
    }
  }

  void _clip(GameEvent clip, int at) {
    final last = _lastClip[clip];
    if (last != null && at - last < clipGapMs) return;
    _lastClip[clip] = at;
    _feedback.play(clip);
  }

  void _buzz(int at, {bool medium = false}) {
    final last = _lastBuzz;
    if (last != null && at - last < buzzGapMs) return;
    _lastBuzz = at;
    _feedback.buzz(medium: medium);
  }
}
