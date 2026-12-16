import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:flutter/widgets.dart';

/// The path of a roll, and where a move is at each moment.
///
/// Pure: no clock, no ticker, no widget. The player drives
/// [snakesMoveFrame] with its ticker's elapsed time and follows what it
/// says; everything about when a square is reached is decided here.

/// What carries a token on from the square its die put it on.
enum SnakesFeature { none, ladder, snake }

/// One roll's movement, square by square.
@immutable
class SnakesMovePath {
  const SnakesMovePath({
    required this.from,
    required this.walk,
    required this.bounced,
    required this.feature,
    required this.landsOn,
  }) : assert(walk.length > 0, 'a walk is never empty');

  /// Where the token set off.
  final int from;

  /// Every square stepped on, in order; never empty.
  final List<int> walk;

  /// The roll passed 100 and turned back.
  final bool bounced;

  /// The one ladder or snake on [rolledTo], if any.
  final SnakesFeature feature;

  /// Where the token comes to rest: the feature's far end, or [rolledTo].
  final int landsOn;

  /// Where the die alone put the token.
  int get rolledTo => walk.last;
}

/// The path of [die] from [from] on [board], by the server's rule
/// (`snakes_resolve_move`): one square at a time from `from + 1`; past 100
/// it turns back by the excess, so a walk is always [die] squares long and
/// a bounce passes through 100. Then one feature at most, on the square the
/// die reached (a ladder before a snake, as the server checks them); a
/// ladder's top or a snake's tail is never followed.
SnakesMovePath snakesMovePath({
  required int from,
  required int die,
  required SnakesBoard board,
}) {
  final start = from.clamp(0, kSnakesCells);
  final walk = <int>[
    for (var i = 1; i <= die; i++)
      start + i > kSnakesCells ? 2 * kSnakesCells - (start + i) : start + i,
  ];
  // A die the server never sends: the token stays, and nothing is walked.
  if (walk.isEmpty) walk.add(start);
  final rolledTo = walk.last;
  final ladder = board.ladders[rolledTo];
  final snake = board.snakes[rolledTo];
  final feature =
      ladder != null
          ? SnakesFeature.ladder
          : snake != null
          ? SnakesFeature.snake
          : SnakesFeature.none;
  return SnakesMovePath(
    from: start,
    walk: List.unmodifiable(walk),
    bounced: die >= 1 && start + die > kSnakesCells,
    feature: feature,
    landsOn: ladder ?? snake ?? rolledTo,
  );
}

/// What the screen plays for [turn]: [snakesMovePath] from the turn's start
/// and die -- or, when that does not reach the server's `rolledTo` and land
/// on its `movedTo`, a path whose walk is `[turn.movedTo]` alone, with no
/// feature. No walk is ever played to a square the server did not name.
SnakesMovePath snakesPathOfTurn(SnakesTurn turn, SnakesBoard board) {
  final path = snakesMovePath(
    from: turn.movedFrom,
    die: turn.dieRoll,
    board: board,
  );
  if (path.from == turn.movedFrom &&
      path.rolledTo == turn.rolledTo &&
      path.landsOn == turn.movedTo) {
    return path;
  }
  return SnakesMovePath(
    from: turn.movedFrom,
    walk: List.unmodifiable([turn.movedTo]),
    bounced: false,
    feature: SnakesFeature.none,
    landsOn: turn.movedTo,
  );
}

/// How long each part of a move lasts.
@immutable
class SnakesMoveTimes {
  const SnakesMoveTimes({
    required this.lead,
    required this.step,
    required this.pause,
    required this.climb,
  });

  /// Each through [GameMotion.of]: the tumble's [lead] (what is left of the
  /// throw's tumble since the die was let go, held to 0 to [most]; zero for
  /// the partner's move), [SnakesTiming.step] a square,
  /// [SnakesTiming.featurePause] before a feature and, along it,
  /// [SnakesTiming.featureFor] the ladder or snake of [path] (the shortest
  /// one's when no path is given). All zero under reduce motion.
  factory SnakesMoveTimes.of(
    BuildContext context, {
    Duration lead = Duration.zero,
    Duration most = SnakesTiming.tumbleMin,
    SnakesMovePath? path,
  }) {
    final held =
        lead < Duration.zero
            ? Duration.zero
            : lead > most
            ? most
            : lead;
    return SnakesMoveTimes(
      lead: GameMotion.of(context, held),
      step: GameMotion.of(context, SnakesTiming.step),
      pause: GameMotion.of(context, SnakesTiming.featurePause),
      climb: GameMotion.of(
        context,
        path == null
            ? SnakesTiming.featureFor(1, 1)
            : SnakesTiming.featureFor(path.rolledTo, path.landsOn),
      ),
    );
  }

  /// No time at all: a move is at its end the moment it begins.
  static const SnakesMoveTimes none = SnakesMoveTimes(
    lead: Duration.zero,
    step: Duration.zero,
    pause: Duration.zero,
    climb: Duration.zero,
  );

  /// The die tumbles on before it lands.
  final Duration lead;

  /// One square of the walk.
  final Duration step;

  /// On the square the die reached, before a ladder or a snake.
  final Duration pause;

  /// Along the ladder or the snake.
  final Duration climb;

  /// The whole of [path]: the lead, every square, then the pause and the
  /// feature when there is one.
  Duration lengthOf(SnakesMovePath path) =>
      lead +
      step * path.walk.length +
      (path.feature == SnakesFeature.none ? Duration.zero : pause + climb);
}

/// Where a move is, some time into it.
@immutable
class SnakesMoveFrame {
  const SnakesMoveFrame({
    required this.landed,
    required this.stepsDone,
    required this.featureBegun,
    required this.done,
    required this.motion,
  });

  /// The lead is over: the die has landed.
  final bool landed;

  /// How many squares of the walk have been reached.
  final int stepsDone;

  /// The ladder or the snake has begun.
  final bool featureBegun;

  /// The token is at its end.
  final bool done;

  /// Where the token is drawn.
  final SnakesFeatureMotion motion;
}

/// Where a move along [path] is, [elapsed] into it. Total: an elapsed below
/// zero is the start, one past the end is the end; a part of no length is
/// over as soon as it begins. [SnakesMoveFrame.done] first reads true at
/// exactly `times.lengthOf(path)`.
SnakesMoveFrame snakesMoveFrame(
  SnakesMovePath path,
  SnakesMoveTimes times,
  Duration elapsed,
) {
  final at = elapsed < Duration.zero ? Duration.zero : elapsed;
  final walk = path.walk;
  final squares = walk.length;
  final movement = switch (path.feature) {
    SnakesFeature.none => SnakesMovement.normal,
    SnakesFeature.ladder => SnakesMovement.ladder,
    SnakesFeature.snake => SnakesMovement.snake,
  };

  int squareBefore(int index) => index == 0 ? path.from : walk[index - 1];

  // The walk, from the square before each one to it.
  SnakesFeatureMotion stepping(int index, double progress) =>
      SnakesFeatureMotion(
        from: squareBefore(index),
        to: walk[index],
        progress: progress,
        movement: SnakesMovement.normal,
      );

  SnakesFeatureMotion along(double progress) => SnakesFeatureMotion(
    from: path.rolledTo,
    to: path.landsOn,
    progress: progress,
    movement: movement,
  );

  final end =
      path.feature == SnakesFeature.none ? stepping(squares - 1, 1) : along(1);

  if (at >= times.lengthOf(path)) {
    return SnakesMoveFrame(
      landed: true,
      stepsDone: squares,
      featureBegun: path.feature != SnakesFeature.none,
      done: true,
      motion: end,
    );
  }

  if (at < times.lead) {
    return SnakesMoveFrame(
      landed: false,
      stepsDone: 0,
      featureBegun: false,
      done: false,
      motion: stepping(0, 0),
    );
  }

  final intoWalk = at - times.lead;
  final walkLength = times.step * squares;
  if (intoWalk < walkLength) {
    // Only here is step above zero: a walk of no length is never entered.
    final stepUs = times.step.inMicroseconds;
    final reached = intoWalk.inMicroseconds ~/ stepUs;
    final progress = (intoWalk.inMicroseconds - reached * stepUs) / stepUs;
    return SnakesMoveFrame(
      landed: true,
      stepsDone: reached,
      featureBegun: false,
      done: false,
      motion: stepping(reached, progress),
    );
  }

  // Past the walk, not yet done: there is a feature (a move without one is
  // done when its walk is).
  final intoFeature = intoWalk - walkLength - times.pause;
  if (intoFeature < Duration.zero) {
    return SnakesMoveFrame(
      landed: true,
      stepsDone: squares,
      featureBegun: false,
      done: false,
      motion: along(0),
    );
  }
  return SnakesMoveFrame(
    landed: true,
    stepsDone: squares,
    featureBegun: true,
    done: false,
    // Only here is climb above zero, and intoFeature below it.
    motion: along(intoFeature.inMicroseconds / times.climb.inMicroseconds),
  );
}
