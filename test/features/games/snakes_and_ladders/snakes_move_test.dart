import 'package:attune/features/games/snakes_and_ladders/domain/snakes_move.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';

/// The path of a roll, as data, and where a move is at each moment: both
/// pure, so every square, every die and every boundary is checked here and
/// the player only has to follow them.

const _v1 = SnakesBoard(ladders: snakesV1Ladders, snakes: snakesV1Snakes);

const _ms = Duration(milliseconds: 1);

const _n = SnakesMovement.normal;
const _l = SnakesMovement.ladder;
const _s = SnakesMovement.snake;

/// The times the brief's table is written for.
const _times = SnakesMoveTimes(
  lead: Duration(milliseconds: 100),
  step: Duration(milliseconds: 90),
  pause: Duration(milliseconds: 200),
  climb: Duration(milliseconds: 420),
);

SnakesFeature _featureOfKind(String kind) => switch (kind) {
  'ladder' => SnakesFeature.ladder,
  'snake' => SnakesFeature.snake,
  _ => SnakesFeature.none,
};

SnakesTurn _turn({
  required int from,
  required int die,
  required int rolledTo,
  required int movedTo,
  SnakesMovement movement = SnakesMovement.normal,
  bool bounced = false,
}) => SnakesTurn(
  roundNumber: 3,
  playerId: snakesMe,
  dieRoll: die,
  movedFrom: from,
  rolledTo: rolledTo,
  movedTo: movedTo,
  movement: movement,
  didBounce: bounced,
);

void main() {
  test('the path of a roll', () {
    const table = <(int, int, List<int>, bool, SnakesFeature, int)>[
      (0, 3, [1, 2, 3], false, SnakesFeature.none, 3),
      (0, 2, [1, 2], false, SnakesFeature.ladder, 38),
      (12, 4, [13, 14, 15, 16], false, SnakesFeature.snake, 6),
      (97, 3, [98, 99, 100], false, SnakesFeature.none, 100),
      (95, 6, [96, 97, 98, 99, 100, 99], true, SnakesFeature.none, 99),
      (97, 5, [98, 99, 100, 99, 98], true, SnakesFeature.snake, 78),
      (99, 6, [100, 99, 98, 97, 96, 95], true, SnakesFeature.snake, 75),
    ];
    expect(table, hasLength(7));
    for (final (from, die, walk, bounced, feature, landsOn) in table) {
      final path = snakesMovePath(from: from, die: die, board: _v1);
      final row = '$from + $die';
      expect(path.from, from, reason: row);
      expect(path.walk, walk, reason: row);
      expect(path.bounced, bounced, reason: row);
      expect(path.feature, feature, reason: row);
      expect(path.landsOn, landsOn, reason: row);
      expect(path.rolledTo, walk.last, reason: row);
    }
  });

  test('a walk is as long as the die, and a bounce passes through 100', () {
    var bounces = 0;
    for (var from = 94; from <= 99; from++) {
      for (var die = 1; die <= 6; die++) {
        final path = snakesMovePath(
          from: from,
          die: die,
          board: SnakesBoard.empty,
        );
        final row = '$from + $die';
        expect(path.walk, hasLength(die), reason: row);
        // One square at a time, never a jump.
        var at = from;
        for (final square in path.walk) {
          expect((square - at).abs(), 1, reason: row);
          expect(square, inInclusiveRange(1, 100), reason: row);
          at = square;
        }
        expect(path.bounced, from + die > 100, reason: row);
        if (path.bounced) {
          bounces++;
          expect(path.walk, contains(100), reason: row);
          expect(path.walk.indexOf(100), 100 - from - 1, reason: row);
          expect(path.rolledTo, 200 - from - die, reason: row);
        } else {
          expect(path.rolledTo, from + die, reason: row);
        }
      }
    }
    // The bounces were checked, not skipped: 15 of the 36 overshoot.
    expect(bounces, 15);
    // Exactly the number reaches 100, and stops there.
    final exact = snakesMovePath(from: 97, die: 3, board: SnakesBoard.empty);
    expect(exact.walk, [98, 99, 100]);
    expect(exact.bounced, isFalse);
    final over = snakesMovePath(from: 97, die: 6, board: SnakesBoard.empty);
    expect(over.walk, [98, 99, 100, 99, 98, 97]);
    expect(over.bounced, isTrue);
    expect(over.landsOn, 97);
  });

  test('one feature at most: a ladder\'s top or a snake\'s tail is never '
      'followed', () {
    // A ladder whose top is a snake's head, and a snake whose tail is a
    // ladder's foot.
    const board = SnakesBoard(ladders: {3: 16, 5: 40}, snakes: {16: 6, 60: 5});
    final up = snakesMovePath(from: 0, die: 3, board: board);
    expect(up.feature, SnakesFeature.ladder);
    expect(up.landsOn, 16);
    final down = snakesMovePath(from: 57, die: 3, board: board);
    expect(down.feature, SnakesFeature.snake);
    expect(down.landsOn, 5);
    // The control: from the snake's head itself the snake is taken.
    final bite = snakesMovePath(from: 13, die: 3, board: board);
    expect(bite.feature, SnakesFeature.snake);
    expect(bite.landsOn, 6);
    // A square that is both, which no board deals: the ladder, as the
    // server checks it first.
    final both = snakesMovePath(
      from: 0,
      die: 3,
      board: const SnakesBoard(ladders: {3: 30}, snakes: {3: 1}),
    );
    expect(both.feature, SnakesFeature.ladder);
    expect(both.landsOn, 30);
    // No feature on the square reached: it lands where it rolled.
    final plain = snakesMovePath(from: 0, die: 1, board: board);
    expect(plain.feature, SnakesFeature.none);
    expect(plain.landsOn, 1);
  });

  test('the path lands where the server\'s rule lands, for every square and '
      'every die', () {
    final cases = [
      for (var from = 0; from <= 99; from++)
        for (var die = 1; die <= 6; die++) (from, die),
    ];
    expect(cases, hasLength(600));
    for (final (from, die) in cases) {
      final server = snakesResolve(from, die);
      final path = snakesMovePath(from: from, die: die, board: _v1);
      final row = '$from + $die';
      expect(path.rolledTo, server.rolledTo, reason: row);
      expect(path.landsOn, server.movedTo, reason: row);
      expect(path.bounced, server.bounced, reason: row);
      // The kind is `bounce` only when no feature overwrote it.
      expect(path.feature, _featureOfKind(server.kind), reason: row);
      // And the screen plays the path itself for the server's own turn.
      final turn = _turn(
        from: from,
        die: die,
        rolledTo: server.rolledTo,
        movedTo: server.movedTo,
        movement: SnakesMovement.fromWire(server.kind),
        bounced: server.bounced,
      );
      expect(snakesPathOfTurn(turn, _v1).walk, path.walk, reason: row);
    }
  });

  test('a turn the board does not agree with is not walked: it only lands', () {
    // 0 + 2 lands on 38 by v1's ladder; the server says 40.
    final turn = _turn(
      from: 0,
      die: 2,
      rolledTo: 2,
      movedTo: 40,
      movement: SnakesMovement.ladder,
    );
    final path = snakesPathOfTurn(turn, _v1);
    expect(path.from, 0);
    expect(path.walk, [40]);
    expect(path.feature, SnakesFeature.none);
    expect(path.bounced, isFalse);
    expect(path.landsOn, 40);

    // Where the board's path ends on movedTo but walks through a square the
    // server did not roll to, it only lands as well.
    final other = _turn(from: 10, die: 3, rolledTo: 12, movedTo: 13);
    final landed = snakesPathOfTurn(other, SnakesBoard.empty);
    expect(landed.walk, [13]);
    expect(landed.feature, SnakesFeature.none);

    // The control: the same turn the board agrees with is walked.
    final agreed = _turn(
      from: 0,
      die: 2,
      rolledTo: 2,
      movedTo: 38,
      movement: SnakesMovement.ladder,
    );
    final walked = snakesPathOfTurn(agreed, _v1);
    expect(walked.walk, [1, 2]);
    expect(walked.feature, SnakesFeature.ladder);
    expect(walked.landsOn, 38);
  });

  test('how long a move takes', () {
    final three = snakesMovePath(from: 0, die: 3, board: _v1);
    expect(_times.lengthOf(three), const Duration(milliseconds: 370));
    final ladder = snakesMovePath(from: 0, die: 2, board: _v1);
    expect(
      _times.lengthOf(ladder),
      const Duration(milliseconds: 100 + 180 + 620),
    );
    expect(SnakesMoveTimes.none.lengthOf(ladder), Duration.zero);
  });

  testWidgets('the times of a move are the game\'s, and none under reduce '
      'motion', (tester) async {
    late SnakesMoveTimes moving;
    late SnakesMoveTimes still;
    Widget probe(
      void Function(SnakesMoveTimes) take, {
      Duration lead = const Duration(milliseconds: 250),
    }) => Builder(
      builder: (context) {
        take(SnakesMoveTimes.of(context, lead: lead));
        return const SizedBox();
      },
    );
    await tester.pumpWidget(
      gameHost(probe((t) => moving = t), prefs: await testPrefs()),
    );
    expect(moving.lead, const Duration(milliseconds: 250));
    // A square is a beat and a hop, and a ladder or a snake takes longer
    // the longer it is (owner 2026-12-14).
    expect(moving.step, SnakesTiming.step);
    expect(moving.pause, SnakesTiming.featurePause);
    expect(moving.climb, SnakesTiming.featureFor(1, 1));
    final ladder = snakesMovePath(from: 26, die: 2, board: _v1);
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder: (context) {
            moving = SnakesMoveTimes.of(context, path: ladder);
            return const SizedBox();
          },
        ),
        prefs: await testPrefs(),
      ),
    );
    expect(moving.climb, SnakesTiming.featureFor(28, 84));
    expect(moving.climb, greaterThan(SnakesTiming.featureFor(1, 1)));

    // What is left of the tumble: never less than nothing, nor more than it.
    await tester.pumpWidget(
      gameHost(
        probe((t) => moving = t, lead: const Duration(milliseconds: -40)),
        prefs: await testPrefs(),
      ),
    );
    expect(moving.lead, Duration.zero);
    await tester.pumpWidget(
      gameHost(
        probe((t) => moving = t, lead: const Duration(seconds: 5)),
        prefs: await testPrefs(),
      ),
    );
    expect(moving.lead, SnakesTiming.tumbleMin);

    await tester.pumpWidget(
      gameHost(
        probe((t) => still = t),
        prefs: await testPrefs(),
        reduceMotion: true,
      ),
    );
    expect(still.lead, Duration.zero);
    expect(still.step, Duration.zero);
    expect(still.pause, Duration.zero);
    expect(still.climb, Duration.zero);
  });

  group('where a move is at each moment', () {
    final walk = snakesMovePath(from: 30, die: 3, board: _v1); // 31, 32, 33
    final ladder = snakesMovePath(from: 0, die: 2, board: _v1); // 1, 2 -> 38
    final snake = snakesMovePath(from: 84, die: 3, board: _v1); // 87 -> 24
    final bounce = snakesMovePath(from: 97, die: 5, board: _v1); // ... 98 -> 78
    final one = snakesMovePath(from: 40, die: 1, board: _v1); // 41
    final lands = snakesPathOfTurn(
      _turn(from: 0, die: 2, rolledTo: 2, movedTo: 40),
      _v1,
    ); // [40]

    test('the paths are the ones the rows are written for', () {
      expect(walk.walk, [31, 32, 33]);
      expect(ladder.feature, SnakesFeature.ladder);
      expect(snake.feature, SnakesFeature.snake);
      expect(snake.landsOn, 24);
      expect(bounce.walk, [98, 99, 100, 99, 98]);
      expect(one.walk, [41]);
      expect(lands.walk, [40]);
    });

    // (path, elapsed ms, landed, stepsDone, featureBegun, done, from, to,
    // progress, movement)
    final rows = <
      (
        String,
        SnakesMovePath,
        int,
        bool,
        int,
        bool,
        bool,
        int,
        int,
        double,
        SnakesMovement,
      )
    >[
      // Before the lead ends: not landed, drawn on `from`.
      ('negative', walk, -50, false, 0, false, false, 30, 31, 0, _n),
      ('zero', walk, 0, false, 0, false, false, 30, 31, 0, _n),
      ('in the lead', walk, 60, false, 0, false, false, 30, 31, 0, _n),
      ('lead ends', walk, 100, true, 0, false, false, 30, 31, 0, _n),
      ('first half', walk, 145, true, 0, false, false, 30, 31, .5, _n),
      ('first reached', walk, 190, true, 1, false, false, 31, 32, 0, _n),
      // Half-way through the second square.
      ('second half', walk, 235, true, 1, false, false, 31, 32, .5, _n),
      ('second reached', walk, 280, true, 2, false, false, 32, 33, 0, _n),
      ('last reached', walk, 370, true, 3, false, true, 32, 33, 1, _n),
      ('past the end', walk, 9000, true, 3, false, true, 32, 33, 1, _n),
      // A ladder: the walk, the pause on rolledTo, then along it.
      ('ladder walked', ladder, 280, true, 2, false, false, 2, 38, 0, _l),
      ('in the pause', ladder, 380, true, 2, false, false, 2, 38, 0, _l),
      ('climb begins', ladder, 480, true, 2, true, false, 2, 38, 0, _l),
      // Half-way up the ladder: the motion along it.
      ('half-way up', ladder, 690, true, 2, true, false, 2, 38, .5, _l),
      ('climb ends', ladder, 900, true, 2, true, true, 2, 38, 1, _l),
      ('after it', ladder, 5000, true, 2, true, true, 2, 38, 1, _l),
      // A snake: down its own curve.
      ('half-way down', snake, 780, true, 3, true, false, 87, 24, .5, _s),
      ('slid', snake, 990, true, 3, true, true, 87, 24, 1, _s),
      // A bounce: through 100, back to 98, then the snake.
      ('on 100', bounce, 370, true, 3, false, false, 100, 99, 0, _n),
      ('back on 98', bounce, 550, true, 5, false, false, 98, 78, 0, _s),
      ('bounce slid', bounce, 1170, true, 5, true, true, 98, 78, 1, _s),
      // One square.
      ('one, half', one, 145, true, 0, false, false, 40, 41, .5, _n),
      ('one, done', one, 190, true, 1, false, true, 40, 41, 1, _n),
      // A turn the board did not agree with: from its start to movedTo.
      ('lands, half', lands, 145, true, 0, false, false, 0, 40, .5, _n),
      ('lands, done', lands, 190, true, 1, false, true, 0, 40, 1, _n),
    ];

    test('the rows are there', () => expect(rows, hasLength(25)));

    for (final (
          name,
          path,
          ms,
          landed,
          steps,
          begun,
          done,
          from,
          to,
          progress,
          movement,
        )
        in rows) {
      test(name, () {
        final frame = snakesMoveFrame(path, _times, _ms * ms);
        expect(frame.landed, landed, reason: 'landed');
        expect(frame.stepsDone, steps, reason: 'stepsDone');
        expect(frame.featureBegun, begun, reason: 'featureBegun');
        expect(frame.done, done, reason: 'done');
        expect(frame.motion.from, from, reason: 'from');
        expect(frame.motion.to, to, reason: 'to');
        expect(frame.motion.progress, closeTo(progress, 1e-9));
        expect(frame.motion.movement, movement, reason: 'movement');
      });
    }

    test('done first reads true at the length of the move', () {
      for (final path in [walk, ladder, snake, bounce, one, lands]) {
        for (final times in [_times, SnakesMoveTimes.none]) {
          final length = times.lengthOf(path);
          if (length > Duration.zero) {
            expect(snakesMoveFrame(path, times, length - _ms).done, isFalse);
          }
          expect(snakesMoveFrame(path, times, length).done, isTrue);
          final end = snakesMoveFrame(path, times, length);
          expect(end.stepsDone, path.walk.length);
          expect(end.featureBegun, path.feature != SnakesFeature.none);
          expect(end.motion.progress, 1);
          expect(end.motion.to, path.landsOn);
        }
      }
    });

    test('a frame that jumps a long way counts every square it passed', () {
      // From the lead's end straight past three squares: three reached.
      expect(
        snakesMoveFrame(bounce, _times, _ms * (100 + 3 * 90 + 10)).stepsDone,
        3,
      );
      // Steps rise one square at a time between frames 1 ms apart, and
      // never fall, whatever the frame rate.
      for (final stride in [1, 7, 16, 33, 250]) {
        var last = 0;
        var landedAt = -1;
        for (var ms = 0; ms <= 1300; ms += stride) {
          final frame = snakesMoveFrame(bounce, _times, _ms * ms);
          expect(frame.stepsDone, greaterThanOrEqualTo(last));
          last = frame.stepsDone;
          if (frame.landed && landedAt < 0) landedAt = ms;
        }
        expect(last, 5);
        expect(landedAt, greaterThanOrEqualTo(100));
      }
    });

    test('times with a part at zero still add up', () {
      const noSteps = SnakesMoveTimes(
        lead: Duration(milliseconds: 100),
        step: Duration.zero,
        pause: Duration(milliseconds: 200),
        climb: Duration(milliseconds: 420),
      );
      final inLead = snakesMoveFrame(ladder, noSteps, _ms * 50);
      expect(inLead.landed, isFalse);
      expect(inLead.stepsDone, 0);
      final landed = snakesMoveFrame(ladder, noSteps, _ms * 100);
      expect(landed.landed, isTrue);
      expect(landed.stepsDone, 2);
      expect(landed.featureBegun, isFalse);
      expect(noSteps.lengthOf(ladder), const Duration(milliseconds: 720));
      expect(snakesMoveFrame(ladder, noSteps, _ms * 720).done, isTrue);
    });
  });

  test('with no time at all a move is done at once', () {
    for (final path in [
      snakesMovePath(from: 0, die: 2, board: _v1),
      snakesMovePath(from: 84, die: 3, board: _v1),
      snakesMovePath(from: 30, die: 3, board: _v1),
    ]) {
      final frame = snakesMoveFrame(path, SnakesMoveTimes.none, Duration.zero);
      expect(frame.done, isTrue);
      expect(frame.landed, isTrue);
      expect(frame.stepsDone, path.walk.length);
      expect(frame.featureBegun, path.feature != SnakesFeature.none);
      expect(frame.motion.to, path.landsOn);
      expect(frame.motion.progress, 1);
    }
  });
}
