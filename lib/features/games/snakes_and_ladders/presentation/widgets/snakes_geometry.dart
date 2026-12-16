import 'dart:math' as math;

import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The board's numbering and the curve a token follows, moved here word for
/// word from the first board (since retired), so the tiled board kept its
/// geometry. Pure: no canvas, no widget.

const int kSnakesCells = 100;
const int kSnakesPerRow = 10;

@immutable
class SnakesFeatureMotion {
  const SnakesFeatureMotion({
    required this.from,
    required this.to,
    required this.progress,
    required this.movement,
  });

  final int from;
  final int to;
  final double progress;
  final SnakesMovement movement;
}

Offset snakesFeaturePoint(SnakesFeatureMotion motion, Size size) {
  final a = snakesCellCentre(motion.from, size);
  final b = snakesCellCentre(motion.to, size);
  final t = motion.progress.clamp(0.0, 1.0);
  if (motion.movement != SnakesMovement.snake) {
    return Offset.lerp(a, b, t)!;
  }

  final along = b - a;
  final length = along.distance;
  if (length == 0) return a;
  final normal = Offset(-along.dy, along.dx) / length;
  // A deeper S, like a printed board's snakes (owner 2026-12-14); the
  // token's slide follows the same curve.
  final wave = math.min(length * 0.22, size.width * 0.12);
  final c1 = a + along * 0.33 + normal * wave;
  final c2 = a + along * 0.66 - normal * wave;
  final oneMinusT = 1 - t;
  return a * (oneMinusT * oneMinusT * oneMinusT) +
      c1 * (3 * oneMinusT * oneMinusT * t) +
      c2 * (3 * oneMinusT * t * t) +
      b * (t * t * t);
}

/// Where a cell sits, in board coordinates (0,0 top-left).
///
/// Boustrophedon: row 1 runs left to right, row 2 right to left, so the
/// path from 1 to 100 is continuous and a token's walk never teleports
/// across the board at a row end.
Offset snakesCellCentre(int cell, Size size) {
  if (cell < 1) {
    // Off-board tokens sit at the near corner of cell 1, INSIDE the
    // board. They used to sit below it, where the board's clip made both
    // starting tokens invisible -- so a new game opened showing nobody
    // on it.
    final cw = size.width / kSnakesPerRow;
    final ch = size.height / kSnakesPerRow;
    return Offset(cw * 0.30, size.height - ch * 0.28);
  }

  final index = cell - 1;
  final rowFromBottom = index ~/ kSnakesPerRow;
  final withinRow = index % kSnakesPerRow;
  final leftToRight = rowFromBottom.isEven;
  final column = leftToRight ? withinRow : kSnakesPerRow - 1 - withinRow;

  final cw = size.width / kSnakesPerRow;
  final ch = size.height / kSnakesPerRow;
  return Offset(
    cw * column + cw / 2,
    size.height - (ch * rowFromBottom + ch / 2),
  );
}

/// A snake crawling in to where it lies ([rest], head first), [crawled] of
/// the way (0 to 1): the board landing (owner 2026-12-14).
///
/// It moves the way a snake does: the head goes along a track and every
/// part of the body follows through the same places, so nothing is slid
/// sideways or stretched. The track comes up from under the bottom edge
/// below the tail's place, winds to it, and then runs along the resting
/// body to the head's square. At 0 the whole snake is under the edge (the
/// painter clips to the board); at 1 it is [rest] exactly. It slows as it
/// settles.
List<Offset> snakesCrawling(List<Offset> rest, double crawled, Size board) {
  final n = rest.length;
  if (crawled >= 1 || n < 2) return rest;
  final pitch = board.width / kSnakesPerRow;

  // How far each point lies from the tail, along the resting body.
  final fromTail = List<double>.filled(n, 0);
  for (var i = n - 2; i >= 0; i--) {
    fromTail[i] = fromTail[i + 1] + (rest[i] - rest[i + 1]).distance;
  }
  final body = fromTail.first;
  if (body == 0) return rest;

  // The way in: from the bottom edge under the tail, leaving straight up
  // and arriving along the tail's own line, winding in between.
  final tail = rest.last;
  final onward = (rest[n - 2] - tail) / (rest[n - 2] - tail).distance;
  final door = Offset(
    tail.dx.clamp(pitch * 0.5, board.width - pitch * 0.5),
    board.height,
  );
  final gap = (tail - door).distance;
  final c1 = door - Offset(0, gap * 0.4);
  final c2 = tail - onward * (gap * 0.4);
  final swing = math.min(pitch * 0.3, gap * 0.12);
  final bends = math.max(1, (gap / (pitch * 2.4)).round());
  const steps = 48;
  // Under the edge the track is straight down, a body's length and a little
  // more, so the head starts just out of sight.
  final hidden = pitch * 0.4;
  final track = <Offset>[door + Offset(0, body + hidden)];
  for (var k = 0; k <= steps; k++) {
    final u = k / steps;
    final v = 1 - u;
    final at =
        door * (v * v * v) +
        c1 * (3 * v * v * u) +
        c2 * (3 * v * u * u) +
        tail * (u * u * u);
    final heading =
        (c1 - door) * (3 * v * v) +
        (c2 - c1) * (6 * v * u) +
        (tail - c2) * (3 * u * u);
    final span = heading.distance;
    final side = span == 0 ? Offset.zero : Offset(-heading.dy, heading.dx) / span;
    // No swing, and no turn, at either end: the track joins the edge and
    // the tail smoothly.
    final sway =
        swing * math.sin(2 * math.pi * bends * u) * math.sin(math.pi * u);
    track.add(k == steps ? tail : at + side * sway);
  }
  for (var i = n - 2; i >= 0; i--) {
    track.add(rest[i]);
  }
  final along = List<double>.filled(track.length, 0);
  for (var i = 1; i < track.length; i++) {
    along[i] = along[i - 1] + (track[i] - track[i - 1]).distance;
  }
  // Where the resting body starts on the track (its tail).
  final home = along[track.length - n];

  final eased = math.sin(crawled.clamp(0.0, 1.0) * math.pi / 2);
  // The head: from just under the edge (a body's length along the track)
  // to its square (a body's length past the tail's place).
  final headAt = body + home * eased;

  var seg = 1;
  Offset onTrack(double distance) {
    final d = distance.clamp(0.0, along.last);
    while (seg > 1 && along[seg - 1] > d) {
      seg--;
    }
    while (seg < track.length - 1 && along[seg] < d) {
      seg++;
    }
    final length = along[seg] - along[seg - 1];
    if (length == 0) return track[seg];
    return Offset.lerp(track[seg - 1], track[seg], (d - along[seg - 1]) / length)!;
  }

  // Tail first, so the walk along the track only goes forward.
  final out = List<Offset>.filled(n, Offset.zero);
  for (var i = n - 1; i >= 0; i--) {
    out[i] = onTrack(headAt - (body - fromTail[i]));
  }
  return out;
}

/// Where a token in motion is drawn (owner 2026-12-14): [motion] says which
/// two squares it is between and how far through that part of the move it
/// is; this is how the token gets there.
///
/// A step of the walk is a hop: a beat standing on the square (the first
/// fifth), then up and over to the next one, coming down on its centre.
/// Up a ladder it climbs rung by rung, a rung for about every square of the
/// ladder's length, never off the ladder's line. Down a snake it slides
/// along the snake's own body from head to tail, slowly at first.
Offset snakesTokenPoint(SnakesFeatureMotion motion, Size size) {
  final t = motion.progress.clamp(0.0, 1.0);
  SnakesFeatureMotion at(double progress) => SnakesFeatureMotion(
    from: motion.from,
    to: motion.to,
    progress: progress,
    movement: motion.movement,
  );
  switch (motion.movement) {
    case SnakesMovement.normal:
    case SnakesMovement.bounce:
      if (t <= _stepBeat) return snakesCellCentre(motion.from, size);
      final over = _easeInOut((t - _stepBeat) / (1 - _stepBeat));
      final lift = math.sin(math.pi * over) * size.height / kSnakesPerRow;
      return snakesFeaturePoint(at(over), size) - Offset(0, lift * 0.32);
    case SnakesMovement.ladder:
      final rungs = _rungs(motion.from, motion.to);
      final climbed = t * rungs;
      final whole = climbed.floorToDouble();
      return snakesFeaturePoint(
        at(t >= 1 ? 1 : (whole + _easeInOut(climbed - whole)) / rungs),
        size,
      );
    case SnakesMovement.snake:
      // Half its speed at the head, one and a half times it at the tail.
      return snakesFeaturePoint(at(t * (0.5 + 0.5 * t)), size);
  }
}

/// How large a token in motion is drawn, 1 being its own size: smaller
/// while it is inside a snake, most in the middle of it.
double snakesTokenScale(SnakesFeatureMotion motion) =>
    motion.movement == SnakesMovement.snake
        ? 1 - 0.3 * math.sin(math.pi * motion.progress.clamp(0.0, 1.0))
        : 1;

/// The part of a step the token stands on its square before it hops.
const double _stepBeat = 0.2;

double _easeInOut(double t) => t * t * (3 - 2 * t);

/// How many rungs a climb from [foot] to [top] is made in.
int _rungs(int foot, int top) {
  const unit = Size(kSnakesPerRow * 1.0, kSnakesPerRow * 1.0);
  final apart =
      (snakesCellCentre(top, unit) - snakesCellCentre(foot, unit)).distance;
  return math.max(2, (apart * 1.4).round());
}
