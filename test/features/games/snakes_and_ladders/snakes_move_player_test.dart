import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_move.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_move_player.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';

/// The player that plays one move on the board: what it fires and when,
/// where the token is drawn on every frame, and that it is gone cleanly.
///
/// The host is what the play screen will be: a State that owns the player
/// (its vsync), hands it to the board as `moving`, and moves the resting
/// square in the player's onDone.

const _v1 = SnakesBoard(ladders: snakesV1Ladders, snakes: snakesV1Snakes);

const _ms = Duration(milliseconds: 1);

/// The game's own times, with no lead: the partner's move, or a reply that
/// came after the tumble.
const _times = SnakesMoveTimes(
  lead: Duration.zero,
  step: Duration(milliseconds: 90),
  pause: Duration(milliseconds: 200),
  climb: Duration(milliseconds: 420),
);

class _Host extends StatefulWidget {
  const _Host({required this.fired, required this.mine, required this.theirs});

  final List<GameEvent> fired;
  final int mine;
  final int theirs;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with SingleTickerProviderStateMixin {
  late final SnakesMovePlayer player = SnakesMovePlayer(
    vsync: this,
    fire: widget.fired.add,
  );
  late int mine = widget.mine;
  late int theirs = widget.theirs;
  int builds = 0;
  int dones = 0;

  /// Plays [path] for the viewer's token; when it is done the resting
  /// square moves in the same turn.
  void play(SnakesMovePath path, SnakesMoveTimes times, {bool isMine = true}) {
    player.play(
      path,
      mine: isMine,
      times: times,
      onDone: () {
        dones++;
        setState(() {
          if (isMine) {
            mine = path.landsOn;
          } else {
            theirs = path.landsOn;
          }
        });
      },
    );
  }

  /// Moves the resting squares, as the play screen does in onDone.
  void rest({int? mine, int? theirs}) => setState(() {
    this.mine = mine ?? this.mine;
    this.theirs = theirs ?? this.theirs;
  });

  /// The times as the play screen would ask for them.
  SnakesMoveTimes timesHere() => SnakesMoveTimes.of(context);

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    builds++;
    return SnakesTileBoard(
      board: _v1,
      mine: mine,
      theirs: theirs,
      moving: player,
    );
  }
}

Future<_HostState> _pump(
  WidgetTester tester,
  List<GameEvent> fired, {
  int mine = 30,
  int theirs = 51,
  bool reduceMotion = false,
  ValueNotifier<bool>? shown,
}) async {
  useSurface(tester, phone);
  final host = _Host(fired: fired, mine: mine, theirs: theirs);
  await tester.pumpWidget(
    gameHost(
      Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: 351,
              child:
                  shown == null
                      ? host
                      : ValueListenableBuilder<bool>(
                        valueListenable: shown,
                        builder:
                            (context, on, _) =>
                                on ? host : const SizedBox.square(dimension: 1),
                      ),
            ),
          ),
        ),
      ),
      prefs: await testPrefs(),
      reduceMotion: reduceMotion,
    ),
  );
  await tester.pump();
  return tester.state<_HostState>(find.byType(_Host));
}

/// Where the tokens' layer draws each token now: the disc's fill in the
/// viewer's colour, the diamond's in the partner's.
class _Fills implements Canvas {
  final discs = <Offset>[];
  final diamonds = <Rect>[];

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    if (paint.color.toARGB32() == SnakesColors.you.toARGB32()) discs.add(c);
  }

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.color.toARGB32() == SnakesColors.partner.toARGB32()) {
      diamonds.add(path.getBounds());
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

CustomPaint _tokenLayer(WidgetTester tester) {
  final layers =
      find
          .descendant(
            of: find.byType(SnakesTileBoard),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is CustomPaint &&
                  w.painter != null &&
                  w.painter is! GameBurstPainter,
            ),
          )
          .evaluate()
          .map((e) => e.widget as CustomPaint)
          .toList();
  // The still layer, then the tokens.
  expect(layers, hasLength(2));
  return layers.last;
}

Size _side(WidgetTester tester) => tester.getSize(find.byType(SnakesTileBoard));

/// Where the viewer's disc is drawn on the frame just pumped.
Offset _disc(WidgetTester tester) {
  final fills = _Fills();
  final before = SnakesTileBoard.debugTokenPaints;
  _tokenLayer(tester).painter!.paint(fills, _side(tester));
  SnakesTileBoard.debugTokenPaints = before;
  expect(fills.discs, hasLength(1));
  return fills.discs.single;
}

/// Where the partner's diamond is drawn on the frame just pumped.
Offset _diamond(WidgetTester tester) {
  final fills = _Fills();
  final before = SnakesTileBoard.debugTokenPaints;
  _tokenLayer(tester).painter!.paint(fills, _side(tester));
  SnakesTileBoard.debugTokenPaints = before;
  expect(fills.diamonds, hasLength(1));
  return fills.diamonds.single.center;
}

Offset _centre(WidgetTester tester, int square) =>
    snakesCellCentre(square, _side(tester));

Matcher _at(Offset point) => offsetMoreOrLessEquals(point, epsilon: 0.01);

void main() {
  testWidgets('a move walks square by square, then climbs', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 26);
    final path = snakesMovePath(from: 26, die: 2, board: _v1); // 27, 28 -> 84
    expect(path.feature, SnakesFeature.ladder);

    host.play(path, _times);
    // With no lead the die has landed at once.
    expect(fired, [GameEvent.roll]);
    expect(host.player.playing, isTrue);
    expect(host.player.landed, isTrue);
    await tester.pump(); // the ticker's first frame: elapsed zero

    await tester.pump(_ms * 45);
    expect(fired, [GameEvent.roll]);
    expect(
      _disc(tester),
      // Half-way through the step: in its hop (owner 2026-12-14).
      _at(
        snakesTokenPoint(
          const SnakesFeatureMotion(
            from: 26,
            to: 27,
            progress: 0.5,
            movement: SnakesMovement.normal,
          ),
          _side(tester),
        ),
      ),
    );
    await tester.pump(_ms * 45); // 90: the first square
    expect(fired, [GameEvent.roll, GameEvent.step]);
    expect(_disc(tester), _at(_centre(tester, 27)));
    await tester.pump(_ms * 90); // 180: the second
    expect(fired, [GameEvent.roll, GameEvent.step, GameEvent.step]);
    expect(_disc(tester), _at(_centre(tester, 28)));
    await tester.pump(_ms * 100); // in the pause: still on 28, no climb yet
    expect(fired, [GameEvent.roll, GameEvent.step, GameEvent.step]);
    expect(_disc(tester), _at(_centre(tester, 28)));
    await tester.pump(_ms * 100); // 380: the climb begins
    expect(fired, [
      GameEvent.roll,
      GameEvent.step,
      GameEvent.step,
      GameEvent.climb,
    ]);
    await tester.pump(_ms * 210); // half-way up the ladder
    expect(
      _disc(tester),
      _at(Offset.lerp(_centre(tester, 28), _centre(tester, 84), 0.5)!),
    );
    expect(host.dones, 0);
    await tester.pump(_ms * 210); // 800: done
    expect(host.dones, 1);
    expect(host.player.playing, isFalse);
    expect(host.player.value, isNull);
    expect(host.mine, 84);
    expect(_disc(tester), _at(_centre(tester, 84)));

    // Once each, and nothing more on later frames.
    await tester.pump(const Duration(seconds: 2));
    expect(fired, [
      GameEvent.roll,
      GameEvent.step,
      GameEvent.step,
      GameEvent.climb,
    ]);
    expect(host.dones, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a bounce that lands on a snake walks to 100 and back, then '
      'slides', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 97);
    final path = snakesMovePath(from: 97, die: 5, board: _v1);
    expect(path.walk, [98, 99, 100, 99, 98]);
    expect(path.feature, SnakesFeature.snake);

    host.play(path, _times);
    await tester.pump();
    // Square by square: a frame fires one step at most (decision 31).
    for (var i = 0; i < 3; i++) {
      await tester.pump(_ms * 90);
    } // the third square: 100
    expect(_disc(tester), _at(_centre(tester, 100)));
    for (var i = 0; i < 2; i++) {
      await tester.pump(_ms * 90);
    } // back on 98
    expect(_disc(tester), _at(_centre(tester, 98)));
    await tester.pump(_ms * 200); // the slide begins
    await tester.pump(_ms * 210); // half-way down the snake's own curve
    final half = snakesTokenPoint(
      const SnakesFeatureMotion(
        from: 98,
        to: 78,
        progress: 0.5,
        movement: SnakesMovement.snake,
      ),
      _side(tester),
    );
    expect(_disc(tester), _at(half));
    await tester.pump(_ms * 210);

    expect(fired, [
      GameEvent.roll,
      for (var i = 0; i < 5; i++) GameEvent.step,
      GameEvent.slide,
    ]);
    expect(host.mine, 78);
    expect(host.dones, 1);
  });

  testWidgets('nothing steps before the die has landed', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    final path = snakesMovePath(from: 30, die: 3, board: _v1);
    const lead = SnakesMoveTimes(
      lead: Duration(milliseconds: 300),
      step: Duration(milliseconds: 90),
      pause: Duration(milliseconds: 200),
      climb: Duration(milliseconds: 420),
    );

    host.play(path, lead);
    await tester.pump();
    for (var ms = 0; ms < 290; ms += 29) {
      await tester.pump(_ms * 29);
      expect(fired, isEmpty);
      expect(host.player.landed, isFalse);
      expect(host.player.playing, isTrue);
      // The token waits at rest while the die tumbles.
      expect(host.player.value, isNull);
      expect(_disc(tester), _at(_centre(tester, 30)));
    }
    await tester.pump(_ms * 10); // 300: the lead is over
    expect(host.player.landed, isTrue);
    expect(fired, [GameEvent.roll]);
    await tester.pump(_ms * 90);
    expect(fired, [GameEvent.roll, GameEvent.step]);

    // The control: nothing playing reads as landed.
    host.player.finishNow();
    expect(host.player.playing, isFalse);
    expect(host.player.landed, isTrue);
  });

  testWidgets('a slow frame that passes three squares steps once, and a frame '
      'on a boundary steps once', (tester) async {
    // Decision 31: one step sound a frame, so a phone coming back mid-move
    // (one long frame) does not burst a clip and a buzz per square.
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    final path = snakesMovePath(from: 0, die: 6, board: SnakesBoard.empty);
    host.play(path, _times);
    await tester.pump();

    await tester.pump(_ms * (3 * 90 + 10)); // one frame, three squares
    expect(fired.where((e) => e == GameEvent.step), hasLength(1));
    await tester.pump(_ms * 80); // exactly on the fourth square
    expect(fired.where((e) => e == GameEvent.step), hasLength(2));
    await tester.pump(Duration.zero); // the same moment again
    await tester.pump(Duration.zero);
    expect(fired.where((e) => e == GameEvent.step), hasLength(2));
    await tester.pump(const Duration(seconds: 1));
    expect(fired, [
      GameEvent.roll,
      GameEvent.step,
      GameEvent.step,
      GameEvent.step,
    ]);
    expect(host.dones, 1);
  });

  testWidgets('a slow frame that also lands the die and reaches a ladder fires '
      'a roll, one step and a climb', (tester) async {
    // The roll, the climb and the slide still fire once each: only the
    // steps are folded into one a frame.
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 26);
    final path = snakesMovePath(from: 26, die: 2, board: _v1); // 27, 28 -> 84
    expect(path.feature, SnakesFeature.ladder);
    const lead = SnakesMoveTimes(
      lead: Duration(milliseconds: 300),
      step: Duration(milliseconds: 90),
      pause: Duration(milliseconds: 200),
      climb: Duration(milliseconds: 420),
    );
    host.play(path, lead);
    await tester.pump();
    expect(fired, isEmpty, reason: 'the die is still tumbling');

    // One frame past the tumble, both squares and the pause.
    await tester.pump(_ms * (300 + 2 * 90 + 200 + 10));
    expect(fired, [GameEvent.roll, GameEvent.step, GameEvent.climb]);
    expect(host.player.playing, isTrue, reason: 'still climbing');

    await tester.pump(const Duration(seconds: 1));
    expect(fired, [GameEvent.roll, GameEvent.step, GameEvent.climb]);
    expect(host.mine, 84);
    expect(host.dones, 1);
  });

  testWidgets('no frame shows the token back on its old square once it has '
      'set off, and the last one shows it where it landed', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    final path = snakesMovePath(from: 30, die: 3, board: _v1);
    host.play(path, _times);
    await tester.pump();

    final old = _centre(tester, 30);
    final drawn = <Offset>[];
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(_ms * 16);
      drawn.add(_disc(tester));
    }
    expect(host.dones, 1);
    // It stood its beat on the old square (the first fifth of a step:
    // owner 2026-12-14), set off, and was never drawn there again.
    expect(drawn, isNotEmpty);
    final setOff = drawn.indexWhere((at) => (at - old).distance > 1);
    expect(setOff, inInclusiveRange(0, 2));
    for (final (i, at) in drawn.indexed.skip(setOff)) {
      expect((at - old).distance, greaterThan(1), reason: 'frame $i');
    }
    // From the frame the move ended, on the square it landed on.
    final end = _centre(tester, 33);
    final firstAtEnd = drawn.indexWhere((at) => (at - end).distance < 0.01);
    expect(firstAtEnd, greaterThan(0));
    for (final at in drawn.skip(firstAtEnd)) {
      expect(at, _at(end));
    }
    expect(host.mine, 33);
  });

  testWidgets('finished now, the token is at its end, nothing more sounds, and '
      'done is called once', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 26);
    final path = snakesMovePath(from: 26, die: 2, board: _v1); // -> 84
    host.play(path, _times);
    await tester.pump();
    await tester.pump(_ms * 100); // one square in
    expect(fired, [GameEvent.roll, GameEvent.step]);
    final paints = SnakesTileBoard.debugTokenPaints;

    host.player.finishNow();
    expect(host.dones, 1);
    expect(host.player.playing, isFalse);
    expect(host.player.value, isNull);
    await tester.pump();
    expect(host.mine, 84);
    expect(_disc(tester), _at(_centre(tester, 84)));
    // The control: the tokens did repaint for the move's end.
    expect(SnakesTileBoard.debugTokenPaints, greaterThan(paints));

    host.player.finishNow(); // nothing playing: nothing
    await tester.pump(const Duration(seconds: 2));
    expect(host.dones, 1);
    expect(fired, [GameEvent.roll, GameEvent.step]);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a move started while one plays is refused, and the one '
      'playing goes on', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    final first = snakesMovePath(from: 30, die: 3, board: _v1);
    host.play(first, _times);
    await tester.pump();
    await tester.pump(_ms * 100);

    expect(
      () => host.play(snakesMovePath(from: 51, die: 1, board: _v1), _times),
      throwsAssertionError,
    );
    // Square by square: a frame fires one step at most (decision 31).
    for (var i = 0; i < 12; i++) {
      await tester.pump(_ms * 90);
    }
    expect(fired, [GameEvent.roll, for (var i = 0; i < 3; i++) GameEvent.step]);
    expect(host.dones, 1);
    expect(host.mine, 33);

    // The control: once it is done, the next one plays.
    host.play(
      snakesMovePath(from: 51, die: 1, board: _v1),
      _times,
      isMine: false,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(host.dones, 2);
    expect(host.theirs, 52);
    expect(_diamond(tester), _at(_centre(tester, 52)));
  });

  testWidgets('a move that ends on a tick moves the resting square in '
      'onDone and starts the next move there: one frame, no jump back, each '
      'event once', (tester) async {
    // The play screen's every move (decision 22): the move ends inside the
    // ticker's callback; onDone moves the resting square with one
    // synchronous setState and asks again, which plays the partner's move.
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 26, theirs: 51);
    final log = <String>[];
    host.player.play(
      snakesMovePath(from: 26, die: 2, board: _v1), // 27, 28 -> 84
      mine: true,
      times: _times,
      onDone: () {
        log.add(
          'done value=${host.player.value} playing=${host.player.playing} '
          'phase=${tester.binding.schedulerPhase}',
        );
        host.rest(mine: 84);
        host.player.play(
          snakesMovePath(from: 51, die: 1, board: _v1), // 52
          mine: false,
          times: _times,
          onDone: () {
            log.add('done2');
            host.rest(theirs: 52);
          },
        );
      },
    );
    await tester.pump();

    final discs = <Offset>[];
    final diamonds = <Offset>[];
    for (var frame = 0; frame < 70; frame++) {
      await tester.pump(_ms * 16);
      discs.add(_disc(tester));
      diamonds.add(_diamond(tester));
    }
    expect(log, [
      'done value=null playing=false '
          'phase=${SchedulerPhase.transientCallbacks}',
      'done2',
    ]);

    // The disc: on 84 from the frame the first move ended, every frame
    // after, and never back on 26.
    final c26 = _centre(tester, 26);
    final c84 = _centre(tester, 84);
    expect(discs, isNotEmpty);
    // After its beat on 26 (the first fifth of a step: owner 2026-12-14).
    final setOff = discs.indexWhere((at) => (at - c26).distance > 1);
    expect(setOff, inInclusiveRange(0, 2));
    for (final (i, at) in discs.indexed.skip(setOff)) {
      expect((at - c26).distance, greaterThan(1), reason: 'frame $i');
    }
    final firstAt84 = discs.indexWhere((at) => (at - c84).distance < 0.5);
    expect(firstAt84, greaterThan(0));
    for (final (i, at) in discs.indexed.skip(firstAt84)) {
      expect(at, _at(c84), reason: 'frame $i');
    }

    // The diamond: at rest on 51 until the first move ended, then it sets
    // off and is never back on 51; it ends on 52.
    final c51 = _centre(tester, 51);
    final c52 = _centre(tester, 52);
    for (final (i, at) in diamonds.indexed.take(firstAt84)) {
      expect(at, _at(c51), reason: 'frame $i');
    }
    final leftAt = diamonds.indexWhere((at) => (at - c51).distance > 0.5);
    expect(leftAt, greaterThan(firstAt84));
    for (final (i, at) in diamonds.indexed.skip(leftAt)) {
      expect((at - c51).distance, greaterThan(0.5), reason: 'frame $i');
    }
    expect(diamonds.last, _at(c52));

    expect(fired, [
      GameEvent.roll,
      GameEvent.step,
      GameEvent.step,
      GameEvent.climb,
      GameEvent.roll,
      GameEvent.step,
    ]);
    expect(host.mine, 84);
    expect(host.theirs, 52);
    expect(host.player.playing, isFalse);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('while the die tumbles the token layer does not repaint; it '
      'repaints once the walk begins', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    var notices = 0;
    host.player.addListener(() => notices++);
    const lead = SnakesMoveTimes(
      lead: Duration(milliseconds: 300),
      step: Duration(milliseconds: 90),
      pause: Duration(milliseconds: 200),
      climb: Duration(milliseconds: 420),
    );
    host.play(snakesMovePath(from: 30, die: 3, board: _v1), lead);
    await tester.pump();
    final paints = SnakesTileBoard.debugTokenPaints;
    for (var frame = 0; frame < 18; frame++) {
      await tester.pump(_ms * 16); // to 288 ms: still in the lead
    }
    expect(host.player.landed, isFalse);
    // The control: it is playing, and its ticker is running.
    expect(host.player.playing, isTrue);
    expect(tester.hasRunningAnimations, isTrue);
    expect(notices, 0);
    expect(SnakesTileBoard.debugTokenPaints, paints);

    await tester.pump(_ms * 16); // 304: the walk has begun
    expect(host.player.landed, isTrue);
    expect(notices, 1);
    expect(SnakesTileBoard.debugTokenPaints, paints + 1);
    await tester.pump(_ms * 16);
    expect(notices, 2);
    expect(SnakesTileBoard.debugTokenPaints, paints + 2);
    expect(fired, [GameEvent.roll]);

    // Square by square: a frame fires one step at most (decision 31).
    for (var i = 0; i < 12; i++) {
      await tester.pump(_ms * 90);
    }
    expect(fired, [GameEvent.roll, for (var i = 0; i < 3; i++) GameEvent.step]);
    expect(host.dones, 1);
  });

  testWidgets('a move begun from onDone plays', (tester) async {
    // The play screen asks again when a move ends (decision 22): the next
    // move may start inside onDone.
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    var second = 0;
    host.player.play(
      snakesMovePath(from: 30, die: 1, board: _v1),
      mine: true,
      times: SnakesMoveTimes.none,
      onDone: () {
        host.player.play(
          snakesMovePath(from: 51, die: 1, board: _v1),
          mine: false,
          times: _times,
          onDone: () => second++,
        );
      },
    );
    expect(host.player.playing, isTrue);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(second, 1);
    expect(fired, [GameEvent.roll, GameEvent.roll, GameEvent.step]);
  });

  testWidgets('under reduce motion a move is at its end at once, and still '
      'sounds its roll and its climb', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 26, reduceMotion: true);
    final times = host.timesHere();
    expect(
      times.lengthOf(snakesMovePath(from: 26, die: 2, board: _v1)),
      Duration.zero,
    );
    final paints = SnakesTileBoard.debugTokenPaints;

    host.play(snakesMovePath(from: 26, die: 2, board: _v1), times);
    // Done before play returned: the roll and the climb, no step.
    expect(host.dones, 1);
    expect(fired, [GameEvent.roll, GameEvent.climb]);
    expect(host.player.playing, isFalse);
    expect(host.player.value, isNull);
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pump();
    expect(host.mine, 84);
    expect(_disc(tester), _at(_centre(tester, 84)));
    expect(SnakesTileBoard.debugTokenPaints, greaterThan(paints));
    expect(tester.hasRunningAnimations, isFalse);

    // A slide says its slide; a plain walk says its roll alone.
    host.play(snakesMovePath(from: 84, die: 3, board: _v1), times);
    host.play(snakesMovePath(from: 24, die: 6, board: _v1), times);
    expect(fired, [
      GameEvent.roll,
      GameEvent.climb,
      GameEvent.roll,
      GameEvent.slide,
      GameEvent.roll,
    ]);
    expect(host.dones, 3);
    await tester.pump();
    expect(host.mine, 30);
  });

  group('disposed mid-move: no callback runs, no ticker is left, nothing '
      'throws', () {
    // A lead of 300 ms, then 27 -> 28 and up the ladder to 84.
    const times = SnakesMoveTimes(
      lead: Duration(milliseconds: 300),
      step: Duration(milliseconds: 90),
      pause: Duration(milliseconds: 200),
      climb: Duration(milliseconds: 420),
    );
    final path = snakesMovePath(from: 26, die: 2, board: _v1);
    final length = times.lengthOf(path); // 1100 ms
    final moments = {
      'mid-lead': 150,
      'mid-walk': 345,
      'in the pause': 580,
      'mid-climb': 890,
      'at the last frame': length.inMilliseconds - 1,
    };

    for (final MapEntry(key: name, value: ms) in moments.entries) {
      testWidgets(name, (tester) async {
        final fired = <GameEvent>[];
        final shown = ValueNotifier<bool>(true);
        addTearDown(shown.dispose);
        final host = await _pump(tester, fired, mine: 26, shown: shown);
        host.play(path, times);
        await tester.pump();
        await tester.pump(_ms * ms);
        final before = List<GameEvent>.of(fired);
        final player = host.player;
        // The control: it is playing when it goes.
        expect(player.playing, isTrue);
        expect(tester.hasRunningAnimations, isTrue);

        shown.value = false;
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        expect(tester.takeException(), isNull);
        expect(fired, before);
        expect(host.dones, 0);
        expect(tester.hasRunningAnimations, isFalse);
        // Gone, it fires nothing even when asked to finish.
        player.finishNow();
        expect(fired, before);
        expect(host.dones, 0);
      });
    }
  });

  testWidgets('a tick repaints the tokens and rebuilds nothing above the '
      'board', (tester) async {
    final fired = <GameEvent>[];
    final host = await _pump(tester, fired, mine: 30);
    host.play(snakesMovePath(from: 30, die: 6, board: _v1), _times);
    await tester.pump();
    final builds = host.builds;
    final paints = SnakesTileBoard.debugTokenPaints;
    final still = SnakesTileBoard.debugStillPaints;

    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(_ms * 16);
    }
    expect(host.player.playing, isTrue);
    expect(host.builds, builds);
    // Every frame repainted the tokens, and only the tokens.
    expect(SnakesTileBoard.debugTokenPaints, greaterThanOrEqualTo(paints + 20));
    expect(SnakesTileBoard.debugStillPaints, still);

    // The control: the move's end is one rebuild, the owner's own.
    await tester.pump(const Duration(seconds: 1));
    expect(host.dones, 1);
    expect(host.builds, builds + 1);
  });
}
