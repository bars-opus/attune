import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// How the die is drawn.
enum SnakesDieLook {
  /// The player's to roll: a white tile that takes a tap.
  ready,

  /// In the air: the same tile, its face turning; it takes no tap.
  rolling,

  /// While a move plays: a flat dark face, showing the roll.
  resting,
}

/// Where the pips of [face] sit on a 3x3 grid, each coordinate -1, 0 or 1
/// (x to the right, y down), in the usual patterns. A face outside 1 to 6
/// is drawn as the nearest one.
List<Offset> snakesDiePips(int face) => switch (face.clamp(1, 6)) {
  1 => const [Offset(0, 0)],
  2 => const [Offset(-1, -1), Offset(1, 1)],
  3 => const [Offset(-1, -1), Offset(0, 0), Offset(1, 1)],
  4 => const [Offset(-1, -1), Offset(1, -1), Offset(-1, 1), Offset(1, 1)],
  5 => const [
    Offset(-1, -1),
    Offset(1, -1),
    Offset(0, 0),
    Offset(-1, 1),
    Offset(1, 1),
  ],
  _ => const [
    Offset(-1, -1),
    Offset(-1, 0),
    Offset(-1, 1),
    Offset(1, -1),
    Offset(1, 0),
    Offset(1, 1),
  ],
};

/// The faces a tumble shows, one every [GameMotion.press], round and round.
const List<int> _tumble = [2, 5, 3, 6, 1, 4];

/// The die: the player's own, and the one control of a roll.
///
/// [SnakesDieLook.ready]: a [GameTile] (white, pressing down) with the
/// face's pips in ink, one button for a screen reader, "Roll the die".
/// [SnakesDieLook.rolling]: the same tile, its face changing every
/// [GameMotion.press]; under reduce motion no pips and a still ring; it takes
/// no tap and says "Rolling" once, as a live region. [SnakesDieLook.resting]:
/// a flat face in the raised grey with no shadow, its pips muted; not a
/// button; "The die shows {n}".
///
/// It writes nothing: a tap calls [onTap], and the play screen's gate
/// decides what a tap does. On the partner's turn the play screen shows the
/// shell's waiting mark in its place (decision 26), not this.
class SnakesDieTile extends StatefulWidget {
  const SnakesDieTile({
    super.key,
    required this.face,
    required this.look,
    this.onTap,
    this.size = 64,
  }) : assert(
         look != SnakesDieLook.ready || onTap != null,
         'a ready die always has an action: a live-looking key that does '
         'nothing is never drawn',
       );

  /// 1 to 6.
  final int face;
  final SnakesDieLook look;

  /// Taken only when [look] is [SnakesDieLook.ready], and never null then
  /// (asserted): a white "Roll the die" key always does something.
  final VoidCallback? onTap;

  /// The die's side, its shadow included.
  final double size;

  @override
  State<SnakesDieTile> createState() => _SnakesDieTileState();
}

class _SnakesDieTileState extends State<SnakesDieTile>
    with SingleTickerProviderStateMixin {
  /// Which of [_tumble] is showing while it rolls. Only the face's painter
  /// listens: a turn of the face rebuilds nothing.
  final ValueNotifier<int> _turn = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_onTick);
  Duration _every = GameMotion.press;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SnakesDieTile old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Turning while it rolls with motion; still otherwise. Each roll begins
  /// on the first face of the tumble.
  void _sync() {
    _every = GameMotion.of(context, GameMotion.press);
    final turning =
        widget.look == SnakesDieLook.rolling && _every > Duration.zero;
    if (turning && !_ticker.isActive) {
      _turn.value = 0;
      _ticker.start();
    } else if (!turning && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final every = _every.inMicroseconds;
    if (every <= 0) return;
    _turn.value = (elapsed.inMicroseconds ~/ every) % _tumble.length;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final look = widget.look;
    final taps = look == SnakesDieLook.ready ? widget.onTap : null;
    final still = GameMotion.of(context, GameMotion.press) == Duration.zero;
    // The tile's shadow takes its depth below the face and 0.6 of it to the
    // right; the face is square, and the whole sits in [size].
    final depth = size * 0.08;
    final face = size - depth;

    final Widget drawn;
    switch (look) {
      case SnakesDieLook.ready:
      case SnakesDieLook.rolling:
        final rolling = look == SnakesDieLook.rolling;
        drawn = GameTile(
          onTap: taps,
          depth: depth,
          child: SizedBox.square(
            dimension: face,
            child:
                rolling && still
                    ? Center(
                      child: SizedBox.square(
                        dimension: face * 0.5,
                        child: const CircularProgressIndicator(
                          value: 0.75,
                          color: GameTheme.tileInk,
                          strokeWidth: 4,
                        ),
                      ),
                    )
                    : CustomPaint(
                      painter: SnakesDieFacePainter(
                        face: widget.face,
                        size: size,
                        color: GameTheme.tileInk,
                        tumble: rolling ? _turn : null,
                      ),
                    ),
          ),
        );
      case SnakesDieLook.resting:
        drawn = Padding(
          padding: EdgeInsets.only(right: depth * GameTile.lean, bottom: depth),
          child: DecoratedBox(
            key: const ValueKey('snakes-die-resting'),
            decoration: BoxDecoration(
              color: GameTheme.raised,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SizedBox.square(
              dimension: face,
              child: CustomPaint(
                painter: SnakesDieFacePainter(
                  face: widget.face,
                  size: size,
                  color: GameTheme.mutedOnGround,
                ),
              ),
            ),
          ),
        );
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: taps != null,
      liveRegion: look == SnakesDieLook.rolling,
      label: switch (look) {
        SnakesDieLook.ready => SnakesStrings.rollTheDie,
        SnakesDieLook.rolling => SnakesStrings.rolling,
        SnakesDieLook.resting => SnakesStrings.dieShows(widget.face),
      },
      onTap: taps,
      child: SizedBox.square(
        dimension: size,
        child: Align(alignment: Alignment.topLeft, child: drawn),
      ),
    );
  }
}

/// A die's face: its pips, discs of radius `size * 0.085` on a 3x3 grid
/// whose outer points sit `size * 0.27` from the centre of the box it paints.
/// While [tumble] is given the face shown is the tumble's, and each turn
/// repaints this alone.
@visibleForTesting
class SnakesDieFacePainter extends CustomPainter {
  SnakesDieFacePainter({
    required this.face,
    required this.size,
    required this.color,
    this.tumble,
  }) : super(repaint: tumble);

  final int face;

  /// The die's side, which sizes the pips.
  final double size;
  final Color color;
  final ValueListenable<int>? tumble;

  @override
  void paint(Canvas canvas, Size box) {
    final turn = tumble;
    final shown = turn == null ? face : _tumble[turn.value % _tumble.length];
    final centre = box.center(Offset.zero);
    final apart = size * 0.27;
    final paint = Paint()..color = color;
    for (final pip in snakesDiePips(shown)) {
      canvas.drawCircle(centre + pip * apart, size * 0.085, paint);
    }
  }

  @override
  bool shouldRepaint(SnakesDieFacePainter old) =>
      old.face != face ||
      old.size != size ||
      old.color != color ||
      !identical(old.tumble, tumble);
}
