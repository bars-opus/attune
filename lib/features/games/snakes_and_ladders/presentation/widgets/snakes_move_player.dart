import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_move.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Plays one move at a time. Owned by a State (its vsync), disposed with it
/// -- before that State's own `super.dispose()`, so no ticker of it is alive
/// when the State checks.
///
/// Its value is the token in motion, or null: hand it to
/// [SnakesTileBoard.moving]. It notifies whenever the token moves -- every
/// tick of the walk and the feature, never while the die tumbles and the
/// token waits at rest -- and only the board's token layer listens, so a
/// tick rebuilds nothing.
///
/// Where the move is comes from [snakesMoveFrame] at the ticker's elapsed
/// time, never a wall clock. Each event fires once, as the frame first says
/// so: [GameEvent.roll] when the die has landed, one [GameEvent.step] for
/// each frame that reaches a new square (a slow frame that passes three
/// squares fires one), [GameEvent.climb] or [GameEvent.slide] when the
/// feature begins. A walk of no length (reduce motion) is not walked, so it
/// fires no step: a move with no time says its roll and its climb or slide,
/// and nothing else.
///
/// When the move ends, the value is cleared and `onDone` is called in the
/// same turn, before the frame is drawn: the owner moves the resting square
/// in `onDone`, so no frame shows the token back on its old square.
class SnakesMovePlayer extends ChangeNotifier
    implements ValueListenable<SnakesMovingToken?> {
  SnakesMovePlayer({
    required TickerProvider vsync,
    required void Function(GameEvent event) fire,
  }) : _fire = fire {
    _ticker = vsync.createTicker(_tick);
  }

  final void Function(GameEvent event) _fire;
  late final Ticker _ticker;

  SnakesMovePath? _path;
  SnakesMoveTimes _times = SnakesMoveTimes.none;
  bool _mine = true;
  VoidCallback? _onDone;
  bool _rolled = false;
  int _stepped = 0;
  bool _featured = false;
  bool _disposed = false;
  SnakesMovingToken? _value;

  @override
  SnakesMovingToken? get value => _value;

  /// A move is in play.
  bool get playing => _path != null;

  /// The die of the move in play has landed, or nothing is playing.
  bool get landed => _path == null || _rolled;

  /// Plays [path] for the viewer's token when [mine], else the partner's.
  ///
  /// Not while [playing] (asserted; were it to happen in a release build,
  /// the move in play is finished at once first). With [times] of no length
  /// it fires its events and calls [onDone] before it returns, and
  /// schedules nothing. [onDone] may start the next move.
  void play(
    SnakesMovePath path, {
    required bool mine,
    required SnakesMoveTimes times,
    required VoidCallback onDone,
  }) {
    assert(!_disposed, 'a SnakesMovePlayer was played after dispose');
    assert(!playing, 'a move was played while another was playing');
    if (_disposed) return;
    while (playing) {
      finishNow();
    }
    _path = path;
    _times = times;
    _mine = mine;
    _onDone = onDone;
    _rolled = false;
    _stepped = 0;
    _featured = false;
    if (!_advance(Duration.zero)) return;
    _ticker.start();
  }

  /// The token at its end now; nothing more sounds; onDone once. Nothing
  /// playing: nothing.
  void finishNow() {
    if (!playing) return;
    _finish();
  }

  void _tick(Duration elapsed) {
    if (!playing) return;
    _advance(elapsed);
  }

  /// Follows the frame at [elapsed]: fires what it newly says, then either
  /// ends the move or shows the token. False once the move is over (or was
  /// ended, or the player was disposed, by an event's listener).
  bool _advance(Duration elapsed) {
    final path = _path!;
    final frame = snakesMoveFrame(path, _times, elapsed);
    // Each fire may end this move or dispose the player: checked after each.
    bool still() => !_disposed && identical(_path, path);

    if (frame.landed && !_rolled) {
      _rolled = true;
      _fire(GameEvent.roll);
      if (!still()) return false;
    }
    if (_times.step == Duration.zero) {
      _stepped = frame.stepsDone;
    }
    // One step a frame, however many squares it passed (decision 31): a
    // phone coming back mid-move draws one long frame, and a clip and a
    // buzz per square would burst.
    if (_stepped < frame.stepsDone) {
      _stepped = frame.stepsDone;
      _fire(GameEvent.step);
      if (!still()) return false;
    }
    if (frame.featureBegun && !_featured) {
      _featured = true;
      _fire(
        path.feature == SnakesFeature.ladder
            ? GameEvent.climb
            : GameEvent.slide,
      );
      if (!still()) return false;
    }

    if (frame.done) {
      _finish();
      return false;
    }
    // While the die tumbles the token waits at rest, and nothing changes:
    // no notice, so the token layer does not repaint for nothing.
    final next =
        frame.landed
            ? SnakesMovingToken(mine: _mine, motion: frame.motion)
            : null;
    if (next == null && _value == null) return true;
    _value = next;
    notifyListeners();
    return true;
  }

  void _finish() {
    final done = _onDone;
    _path = null;
    _onDone = null;
    if (_ticker.isActive) _ticker.stop();
    // The value is cleared before onDone, so an owner that moves the resting
    // square there (and may start the next move) draws one consistent frame.
    if (_value != null) {
      _value = null;
      notifyListeners();
    }
    done?.call();
  }

  @override
  void dispose() {
    _disposed = true;
    _path = null;
    _onDone = null;
    _value = null;
    _ticker.dispose();
    super.dispose();
  }
}
