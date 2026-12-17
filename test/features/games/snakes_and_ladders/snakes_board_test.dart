import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_move.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/snakes_fakes.dart';
import '../support/en.dart';

/// The board in white tiles: where each square sits, what each layer draws
/// and what it costs, how a token in motion is drawn, and what a screen
/// reader is told.
///
/// What is drawn is read from what the board's painters ask a canvas to do,
/// so a test sees the colour, the shape and the place of every piece, and
/// any other call (a layer, a clip) is named and fails the test.

const _v1 = SnakesBoard(ladders: snakesV1Ladders, snakes: snakesV1Snakes);

/// On a phone 320 wide with 12 px each side, as on the play screen.
const double _small = 296;

/// What a painter asks a canvas to do. Every call not modelled here is
/// named in [other].
class _Calls implements Canvas {
  final rrects = <({RRect rrect, Color color})>[];
  final paragraphs = <({ui.Paragraph paragraph, Offset offset})>[];
  final lines = <({Offset from, Offset to, Paint paint})>[];
  final paths = <({Path path, Paint paint})>[];
  final circles = <({Offset c, double radius, Color color})>[];
  final rects = <({Rect rect, Color color})>[];

  /// Every call in order, by kind.
  final order = <String>[];
  final other = <String>[];

  @override
  void drawRRect(RRect rrect, Paint paint) {
    order.add('rrect');
    rrects.add((rrect: rrect, color: paint.color));
  }

  @override
  void drawRect(Rect rect, Paint paint) {
    order.add('rect');
    rects.add((rect: rect, color: paint.color));
  }

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    order.add('paragraph');
    paragraphs.add((paragraph: paragraph, offset: offset));
  }

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) {
    order.add('line');
    lines.add((from: p1, to: p2, paint: paint));
  }

  @override
  void drawPath(Path path, Paint paint) {
    order.add('path');
    paths.add((path: path, paint: paint));
  }

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    order.add('circle');
    circles.add((c: c, radius: radius, color: paint.color));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    other.add(invocation.memberName.toString());
    return null;
  }
}

/// The board, hosted so a test can hand it new values as its screen would.
Future<ValueNotifier<Widget>> _pump(
  WidgetTester tester, {
  SnakesBoard board = _v1,
  int mine = 34,
  int theirs = 51,
  ValueListenable<SnakesMovingToken?>? moving,
  String? label,
  double width = _small,
  Size surface = const Size(320, 568),
  bool reduceMotion = false,
  double textScale = 1,
}) async {
  useSurface(tester, surface);
  final host = ValueNotifier<Widget>(
    SnakesTileBoard(
      board: board,
      mine: mine,
      theirs: theirs,
      moving: moving,
      label: label,
    ),
  );
  addTearDown(host.dispose);
  await tester.pumpWidget(
    gameHost(
      // A Material, as on a screen: the board's numerals take its font.
      Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: width,
              child: ValueListenableBuilder<Widget>(
                valueListenable: host,
                builder: (context, board, _) => board,
              ),
            ),
          ),
        ),
      ),
      prefs: await testPrefs(),
      reduceMotion: reduceMotion,
      textScale: textScale,
    ),
  );
  await tester.pump();
  return host;
}

SnakesTileBoard _board(WidgetTester tester) =>
    tester.widget<SnakesTileBoard>(find.byType(SnakesTileBoard));

/// A copy of the board on screen with what is given changed.
SnakesTileBoard _copy(
  SnakesTileBoard b, {
  SnakesBoard? board,
  int? mine,
  int? theirs,
  Object? moving = _keep,
  Object? label = _keep,
  int? burstAt,
  int? burst,
  Color? burstColor,
}) => SnakesTileBoard(
  board: board ?? b.board,
  mine: mine ?? b.mine,
  theirs: theirs ?? b.theirs,
  moving:
      identical(moving, _keep)
          ? b.moving
          : moving as ValueListenable<SnakesMovingToken?>?,
  label: identical(label, _keep) ? b.label : label as String?,
  burstAt: burstAt ?? b.burstAt,
  burst: burst ?? b.burst,
  burstColor: burstColor ?? b.burstColor,
);

const Object _keep = Object();

/// The board's two painters: the still layer, then the tokens.
List<CustomPaint> _layers(WidgetTester tester) {
  final found =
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
  expect(found, hasLength(2));
  return found;
}

Size _boardSize(WidgetTester tester) =>
    tester.getSize(find.byType(SnakesTileBoard));

/// What a layer draws, painted on a recorder; the board's paint counts are
/// left as they were, so a test's own look is not counted as a paint.
_Calls _record(WidgetTester tester, CustomPaint layer) {
  final still = SnakesTileBoard.debugStillPaints;
  final tokens = SnakesTileBoard.debugTokenPaints;
  final calls = _Calls();
  layer.painter!.paint(calls, _boardSize(tester));
  SnakesTileBoard.debugStillPaints = still;
  SnakesTileBoard.debugTokenPaints = tokens;
  return calls;
}

_Calls _still(WidgetTester tester) => _record(tester, _layers(tester).first);

_Calls _tokens(WidgetTester tester) => _record(tester, _layers(tester).last);

/// Where a tile's face sits, from "The board"'s sizes: row 0 is the top.
Rect _face(int row, int col, {double side = _small}) {
  final p = side / 10;
  final inset = p * 0.04;
  final dy = p * 0.08;
  final face = p - 2 * inset - dy;
  return Rect.fromLTWH(col * p + inset, row * p + inset, face, face);
}

/// The square [rowFromTop], [col] holds, counted as the plan counts.
int _squareAt(int rowFromTop, int col) {
  final rowFromBottom = 9 - rowFromTop;
  return rowFromBottom * 10 + (rowFromBottom.isEven ? col + 1 : 10 - col);
}

double _r(double side) => side / 10 * 0.27;

/// The tokens drawn, in order: what each is, where its centre is, and how
/// far it reaches (a disc's radius, a diamond's half-diagonal).
List<({bool mine, Offset centre, Rect bounds})> _drawnTokens(_Calls calls) {
  final out = <({bool mine, Offset centre, Rect bounds})>[];
  // A disc is three circles: shadow, rim, colour. A diamond three paths.
  for (var i = 0; i + 2 < calls.circles.length; i += 3) {
    final rim = calls.circles[i + 1];
    out.add((
      mine: true,
      centre: rim.c,
      bounds: Rect.fromCircle(center: rim.c, radius: rim.radius),
    ));
  }
  for (var i = 0; i + 2 < calls.paths.length; i += 3) {
    final rim = calls.paths[i + 1].path.getBounds();
    out.add((mine: false, centre: rim.center, bounds: rim));
  }
  return out;
}

/// Whether a disc (circles: shadow, rim) and a diamond (paths: shadow, rim)
/// overlap: any point of the disc or its shadow inside the diamond's rim, or
/// any point of the diamond's outline inside the disc.
bool _overlaps(_Calls calls) {
  final diamond = calls.paths[1].path;
  for (final c in calls.circles.take(2)) {
    for (var a = 0; a < 720; a++) {
      final angle = a * math.pi / 360;
      final point = c.c + Offset(math.cos(angle), math.sin(angle)) * c.radius;
      if (diamond.contains(point)) return true;
    }
    if (diamond.contains(c.c)) return true;
  }
  final disc = calls.circles[1];
  for (final metric in diamond.computeMetrics()) {
    for (var d = 0.0; d <= metric.length; d += 0.1) {
      final at = metric.getTangentForOffset(d)!.position;
      if ((at - disc.c).distance < disc.radius) return true;
    }
  }
  return false;
}

/// The token layer's disc (three circles) and diamond (three paths) do not
/// overlap.
void _expectApart(_Calls calls, {String? reason}) {
  expect(calls.circles, hasLength(3));
  expect(calls.paths, hasLength(3));
  expect(_overlaps(calls), isFalse, reason: reason);
}

void main() {
  // The real font: a numeral's plate is sized to its ink, and the test
  // font's square glyphs are wider than any digit.
  setUpAll(loadGameTestFonts);

  setUp(() {
    SnakesTileBoard.debugNumeralLayouts = 0;
    SnakesTileBoard.debugStillPaints = 0;
    SnakesTileBoard.debugTokenPaints = 0;
  });

  test('where a square\'s tile sits', () {
    // The moved numbering, pinned at 296 so the move cannot change it.
    const size = Size(_small, _small);
    const p = _small / 10;
    expect(
      snakesCellCentre(1, size),
      offsetMoreOrLessEquals(const Offset(p / 2, _small - p / 2)),
    );
    expect(
      snakesCellCentre(10, size),
      offsetMoreOrLessEquals(const Offset(9 * p + p / 2, _small - p / 2)),
    );
    expect(
      snakesCellCentre(11, size),
      offsetMoreOrLessEquals(const Offset(9 * p + p / 2, _small - p - p / 2)),
    );
    expect(
      snakesCellCentre(100, size),
      offsetMoreOrLessEquals(const Offset(p / 2, p / 2)),
    );
    expect(
      snakesCellCentre(0, size),
      offsetMoreOrLessEquals(const Offset(p * 0.30, _small - p * 0.28)),
    );
    // The feature curve, pinned: a ladder straight, a snake bent.
    expect(
      snakesFeaturePoint(
        const SnakesFeatureMotion(
          from: 2,
          to: 38,
          progress: 0.5,
          movement: SnakesMovement.ladder,
        ),
        size,
      ),
      offsetMoreOrLessEquals(
        Offset.lerp(snakesCellCentre(2, size), snakesCellCentre(38, size), .5)!,
      ),
    );
    expect(
      snakesFeaturePoint(
        const SnakesFeatureMotion(
          from: 98,
          to: 78,
          progress: 0.25,
          movement: SnakesMovement.snake,
        ),
        size,
      ),
      // The deeper S of 2026-12-14: wave = min(length * 0.22, side * 0.12).
      offsetMoreOrLessEquals(const Offset(70.337, 29.46125), epsilon: 1e-3),
    );

    // Each square's face is the one its centre falls in, by the face formula.
    for (final (square, row, col) in [
      (1, 9, 0),
      (10, 9, 9),
      (11, 8, 9),
      (100, 0, 0),
    ]) {
      final face = _face(row, col);
      expect(face.contains(snakesCellCentre(square, size)), isTrue);
      expect(_squareAt(row, col), square);
    }
    expect(_face(0, 0).width, closeTo(24.864, 0.001));
  });

  testWidgets('the board is flat: one white sheet ruled into squares by '
      'straight lines, with no tile and no rounded corner (owner 2026-12-14)', (
    tester,
  ) async {
    await _pump(tester);
    final calls = _still(tester);
    expect(calls.other, isEmpty, reason: 'no layer, clip or blur');
    const side = _small;
    const p = side / 10;
    final w = math.max(1.0, p * 0.03);

    // First the sheet: the whole board, white, square-cornered.
    expect(calls.order.first, 'rect');
    expect(calls.rects.first.rect, rectMoreOrLessEquals(Offset.zero & const Size.square(side)));
    expect(calls.rects.first.color, isSameColorAs(GameTheme.tile));

    // Then eleven lines down and eleven across, the whole board long, on
    // the square edges and kept inside the sheet.
    final ruled = calls.rects.skip(1).take(22).toList();
    expect(calls.order.take(23), everyElement('rect'));
    for (final line in ruled) {
      expect(line.color, isSameColorAs(SnakesColors.grid));
    }
    final down = ruled.take(11).toList();
    final across = ruled.skip(11).toList();
    for (var i = 0; i <= 10; i++) {
      final at = (i * p - w / 2).clamp(0.0, side - w);
      expect(down[i].rect, rectMoreOrLessEquals(Rect.fromLTWH(at, 0, w, side)));
      expect(across[i].rect, rectMoreOrLessEquals(Rect.fromLTWH(0, at, side, w)));
    }
    expect(calls.rects, hasLength(23), reason: 'nothing else is a plain fill');

    // No tile: every rounded fill is a numeral's plate, followed by its
    // numeral, and there is one per numeral.
    for (var i = 0; i < calls.order.length; i++) {
      if (calls.order[i] == 'rrect') expect(calls.order[i + 1], 'paragraph');
    }
    expect(calls.rrects, hasLength(calls.paragraphs.length));

    // No square is a widget.
    expect(
      find.descendant(
        of: find.byType(SnakesTileBoard),
        matching: find.byType(GameTile),
      ),
      findsNothing,
    );
    // Two painters and the burst's: nothing per square.
    expect(
      find.descendant(
        of: find.byType(SnakesTileBoard),
        matching: find.byType(CustomPaint),
      ),
      findsNWidgets(3),
    );
    expect(
      find.descendant(
        of: find.byType(SnakesTileBoard),
        matching: find.byType(RepaintBoundary),
      ),
      findsAtLeastNWidgets(2),
    );

    // The control: a GameTile pumped beside the board is found.
    await tester.pumpWidget(
      gameHost(
        Column(
          children: [
            const SizedBox(
              width: _small,
              child: SnakesTileBoard(board: _v1, mine: 0, theirs: 0),
            ),
            GameTile(onTap: () {}, child: const Text('6')),
          ],
        ),
        prefs: await testPrefs(),
      ),
    );
    expect(find.byType(GameTile), findsOneWidget);
  });

  testWidgets('the board sits in a thick frame, like a chess or ludo board: '
      'a thin white rim, then a black band, then the squares '
      '(owner 2026-12-14)', (tester) async {
    for (final outer in [320.0, 406.0]) {
      useSurface(tester, Size(outer + 40, 900));
      await tester.pumpWidget(
        gameHost(
          Center(
            child: SizedBox.square(
              dimension: outer,
              child: const SnakesBoardFrame(
                child: SnakesTileBoard(board: _v1, mine: 0, theirs: 0),
              ),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      final band = outer * 0.035;
      expect(SnakesBoardFrame.thickness(outer), band);
      final frame = tester.getRect(find.byType(SnakesBoardFrame));
      final board = tester.getRect(find.byType(SnakesTileBoard));
      expect(frame.size, Size(outer, outer));
      // The squares inside, square, the band all round.
      expect(board, rectMoreOrLessEquals(frame.deflate(band)));
      // White rim outside, black band inside it, square-cornered.
      final boxes = tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(SnakesBoardFrame),
              matching: find.byType(ColoredBox),
            ),
          )
          .toList();
      expect(boxes.map((b) => b.color.toARGB32()).take(2), [
        GameTheme.tile.toARGB32(),
        GameTheme.tileInk.toARGB32(),
      ]);
      final rim = tester.getRect(find.byWidget(boxes[0]));
      final ink = tester.getRect(find.byWidget(boxes[1]));
      expect(rim, rectMoreOrLessEquals(frame));
      expect(ink, rectMoreOrLessEquals(frame.deflate(SnakesBoardFrame.rim)));
      expect(tester.takeException(), isNull);
    }
    // Where the room is tight the band gives way first, so the squares
    // keep the 280 a small phone needs; never under 4.
    expect(SnakesBoardFrame.thickness(299.9), closeTo((299.9 - 281) / 2, 1e-9));
    expect(299.9 - 2 * SnakesBoardFrame.thickness(299.9), greaterThan(280));
    expect(SnakesBoardFrame.thickness(282), 4);
    expect(SnakesBoardFrame.thickness(100), 4);
  });

    group('a token moves square by square (owner 2026-12-14)', () {
    const size = Size(_small, _small);
    const p = _small / 10;
    SnakesFeatureMotion step(int from, int to, double progress) =>
        SnakesFeatureMotion(
          from: from,
          to: to,
          progress: progress,
          movement: SnakesMovement.normal,
        );

    test('each square is a hop: it waits on its square, lifts off, and '
        'comes down on the next one', () {
      final from = snakesCellCentre(3, size);
      final to = snakesCellCentre(4, size);
      // The beat on the square it stands on.
      expect(snakesTokenPoint(step(3, 4, 0), size), from);
      expect(snakesTokenPoint(step(3, 4, 0.2), size), from);
      expect(snakesTokenPoint(step(3, 4, 1), size), to);
      var before = from.dx;
      var highest = 0.0;
      for (var k = 21; k < 100; k++) {
        final at = snakesTokenPoint(step(3, 4, k / 100), size);
        expect(at.dx, greaterThan(before), reason: 'onward: $k');
        before = at.dx;
        // In the air: above the straight line between the two squares.
        expect(at.dy, lessThan(from.dy), reason: 'off the ground: $k');
        highest = math.max(highest, from.dy - at.dy);
      }
      expect(highest, inInclusiveRange(p * 0.2, p * 0.45));
    });

    test('1 to 5 goes to 2, then 3, then 4, then 5: it comes down on every '
        'square on the way, and up a row at a row\'s end', () {
      const board = SnakesBoard(ladders: {}, snakes: {});
      const times = SnakesMoveTimes(
        lead: Duration.zero,
        step: Duration(milliseconds: 220),
        pause: Duration.zero,
        climb: Duration.zero,
      );
      for (final (from, die) in [(1, 4), (8, 5)]) {
        final path = snakesMovePath(from: from, die: die, board: board);
        final landed = <int>[];
        var inAir = 0;
        for (var ms = 0; ms <= 220 * die; ms += 5) {
          final frame = snakesMoveFrame(
            path,
            times,
            Duration(milliseconds: ms),
          );
          final at = snakesTokenPoint(frame.motion, size);
          var on = 0;
          for (var square = 1; square <= 100; square++) {
            if ((snakesCellCentre(square, size) - at).distance < 1e-6) {
              on = square;
            }
          }
          if (on == 0) {
            inAir++;
          } else if (landed.isEmpty || landed.last != on) {
            landed.add(on);
          }
        }
        expect(landed, [for (var i = 0; i <= die; i++) from + i]);
        expect(inAir, greaterThan(die * 20), reason: 'most of it is hopping');
      }
    });

    test('up a ladder it climbs: on the ladder all the way, rung by rung', () {
      for (final (foot, top) in [(3, 57), (28, 84), (71, 91)]) {
        final a = snakesCellCentre(foot, size);
        final b = snakesCellCentre(top, size);
        final length = (b - a).distance;
        SnakesFeatureMotion at(double progress) => SnakesFeatureMotion(
          from: foot,
          to: top,
          progress: progress,
          movement: SnakesMovement.ladder,
        );
        expect(snakesTokenPoint(at(0), size), a);
        expect(snakesTokenPoint(at(1), size), offsetMoreOrLessEquals(b));
        var before = 0.0;
        var pauses = 0;
        var pausing = false;
        for (var k = 1; k <= 400; k++) {
          final point = snakesTokenPoint(at(k / 400), size);
          final along = (point - a).distance;
          // On the line from foot to top.
          expect(
            (point - Offset.lerp(a, b, along / length)!).distance,
            lessThan(1e-6),
          );
          expect(along, greaterThanOrEqualTo(before - 1e-9));
          final slow = along - before < length / 400 * 0.15;
          if (slow && !pausing) pauses++;
          pausing = slow;
          before = along;
        }
        // A rung for about every square of the ladder's length.
        expect(pauses, greaterThanOrEqualTo(math.max(2, (length / p).floor())));
      }
    });

    test('down a snake it slides through the snake: on its body all the way '
        'from head to tail, slowly at first, and smaller while inside', () {
      for (final (head, tail) in [(87, 24), (66, 45), (99, 7)]) {
        SnakesFeatureMotion at(double progress) => SnakesFeatureMotion(
          from: head,
          to: tail,
          progress: progress,
          movement: SnakesMovement.snake,
        );
        final body = [
          for (var k = 0; k <= 400; k++) snakesFeaturePoint(at(k / 400), size),
        ];
        expect(snakesTokenPoint(at(0), size), body.first);
        expect(snakesTokenPoint(at(1), size), body.last);
        var reached = 0;
        for (var k = 1; k < 100; k++) {
          final point = snakesTokenPoint(at(k / 100), size);
          var nearest = 0;
          for (var i = 1; i < body.length; i++) {
            if ((body[i] - point).distance <
                (body[nearest] - point).distance) {
              nearest = i;
            }
          }
          expect((body[nearest] - point).distance, lessThan(0.5));
          expect(nearest, greaterThanOrEqualTo(reached), reason: 'onward');
          reached = nearest;
          if (k == 25) {
            expect(nearest, lessThan(80), reason: 'slow at first: under 20%');
            expect(nearest, greaterThan(20), reason: 'but moving');
          }
        }
        expect(snakesTokenScale(at(0)), 1);
        expect(snakesTokenScale(at(1)), 1);
        expect(snakesTokenScale(at(0.5)), inInclusiveRange(0.6, 0.8));
      }
      // Walking and climbing it is its own size.
      expect(snakesTokenScale(step(3, 4, 0.5)), 1);
    });

    test('a move takes its time: 220 ms a square, and a ladder or a snake '
        'longer the longer it is', () {
      expect(SnakesTiming.step, const Duration(milliseconds: 220));
      final short = SnakesTiming.featureFor(44, 36);
      final long = SnakesTiming.featureFor(3, 97);
      expect(short, greaterThanOrEqualTo(const Duration(milliseconds: 520)));
      expect(long, greaterThan(short * 2));
      expect(long, lessThanOrEqualTo(const Duration(milliseconds: 1600)));
    });
  });

  group('a snake crawls like a snake (owner 2026-12-14)', () {
    const size = Size(_small, _small);
    const p = _small / 10;
    List<Offset> restOf(int head, int tail) => [
      for (var k = 0; k < 24; k++)
        snakesFeaturePoint(
          SnakesFeatureMotion(
            from: head,
            to: tail,
            progress: k / 23,
            movement: SnakesMovement.snake,
          ),
          size,
        ),
    ];
    double lengthOf(List<Offset> points) {
      var sum = 0.0;
      for (var i = 1; i < points.length; i++) {
        sum += (points[i] - points[i - 1]).distance;
      }
      return sum;
    }

    double farFrom(Offset point, List<Offset> line) {
      var best = double.infinity;
      for (var i = 1; i < line.length; i++) {
        final a = line[i - 1];
        final ab = line[i] - a;
        final t = (((point - a).dx * ab.dx + (point - a).dy * ab.dy) /
                (ab.distanceSquared == 0 ? 1 : ab.distanceSquared))
            .clamp(0.0, 1.0);
        best = math.min(best, (point - (a + ab * t)).distance);
      }
      return best;
    }

    const snakes = [(70, 41), (66, 45), (99, 7), (25, 4), (98, 79)];

    test('it starts wholly under the bottom edge and ends exactly in its '
        'place', () {
      for (final (head, tail) in snakes) {
        final rest = restOf(head, tail);
        for (final point in snakesCrawling(rest, 0, size)) {
          expect(point.dy, greaterThan(_small), reason: '$head');
        }
        expect(snakesCrawling(rest, 1, size), rest);
        final nearly = snakesCrawling(rest, 0.999, size);
        for (var i = 0; i < rest.length; i++) {
          expect((nearly[i] - rest[i]).distance, lessThan(1.5));
        }
      }
    });

    test('its body is never stretched or squashed: the same length all the '
        'way', () {
      for (final (head, tail) in snakes) {
        final rest = restOf(head, tail);
        final whole = lengthOf(rest);
        for (var c = 0.0; c <= 1; c += 0.05) {
          expect(
            lengthOf(snakesCrawling(rest, c, size)),
            closeTo(whole, whole * 0.04),
            reason: '$head at $c',
          );
        }
      }
    });

    test('the body follows the head: where the head was, the body passes', () {
      for (final (head, tail) in snakes) {
        final rest = restOf(head, tail);
        for (var c = 0.1; c < 0.6; c += 0.1) {
          final was = snakesCrawling(rest, c, size).first;
          // A little later the head has moved on and the body lies there.
          final later = snakesCrawling(rest, c + 0.08, size);
          expect((later.first - was).distance, greaterThan(1));
          expect(farFrom(was, later), lessThan(2), reason: '$head at $c');
        }
      }
    });

    test('it moves in small steps the whole way: never thrown', () {
      for (final (head, tail) in snakes) {
        final rest = restOf(head, tail);
        var before = snakesCrawling(rest, 0, size);
        for (var k = 1; k <= 100; k++) {
          final now = snakesCrawling(rest, k / 100, size);
          for (var i = 0; i < rest.length; i++) {
            expect(
              (now[i] - before[i]).distance,
              lessThan(p * 0.5),
              reason: '$head, point $i at $k',
            );
          }
          before = now;
        }
      }
    });

    test('it winds on its way: the head swings from side to side', () {
      // Tail high up, so a long way in: 98 down to 79.
      final rest = restOf(98, 79);
      final xs = [
        for (var k = 0; k <= 60; k++)
          snakesCrawling(rest, k / 100, size).first.dx,
      ];
      var turns = 0;
      for (var i = 2; i < xs.length; i++) {
        final a = xs[i - 1] - xs[i - 2];
        final b = xs[i] - xs[i - 1];
        if (a * b < 0 && a.abs() > 0.05 && b.abs() > 0.05) turns++;
      }
      expect(turns, greaterThanOrEqualTo(2));
    });
  });

group('the board lands (owner 2026-12-14)', () {
    late AnimationController intro;

    Future<void> pumpAt(
      WidgetTester tester,
      double at, {
      SnakesBoard board = _v1,
      bool framed = false,
    }) async {
      useSurface(tester, const Size(320, 568));
      intro = AnimationController(
        vsync: tester,
        duration: SnakesBoardIntro.length,
      )..value = at;
      addTearDown(intro.dispose);
      final squares = SnakesTileBoard(
        board: board,
        mine: 3,
        theirs: 5,
        intro: intro,
      );
      await tester.pumpWidget(
        gameHost(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: framed ? 320 - 24 : _small,
                child:
                    framed
                        ? SnakesBoardFrame(intro: intro, child: squares)
                        : squares,
              ),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      await tester.pump();
    }

    // The timeline is in milliseconds; the controller runs 0 to 1.
    double ms(double at) => at / SnakesBoardIntro.length.inMilliseconds;

    Future<_Calls> at(WidgetTester tester, double value) async {
      intro.value = value;
      await tester.pump();
      return _still(tester);
    }

    testWidgets('it takes 2.6 s, and at its end the board is drawn exactly '
        'as one that never moved', (tester) async {
      expect(SnakesBoardIntro.length, const Duration(milliseconds: 2600));
      await pumpAt(tester, 1);
      final landed = _still(tester);
      expect(landed.other, isEmpty, reason: 'no layer or clip at rest');
      await _pump(tester);
      final rest = _still(tester);
      expect(landed.order, rest.order);
      expect(
        landed.rects.map((r) => r.rect).toList(),
        rest.rects.map((r) => r.rect).toList(),
      );
      expect(
        landed.lines.map((l) => (l.from, l.to)).toList(),
        rest.lines.map((l) => (l.from, l.to)).toList(),
      );
      expect(
        landed.paths.map((x) => x.path.getBounds()).toList(),
        rest.paths.map((x) => x.path.getBounds()).toList(),
      );
    });

    testWidgets('first the bare sheet; then the lines rule themselves across '
        'it, one after another', (tester) async {
      await pumpAt(tester, 0);
      final bare = _still(tester);
      expect(bare.rects, hasLength(1), reason: 'the white sheet alone');
      expect(bare.lines, isEmpty);
      expect(bare.paths, isEmpty);
      expect(bare.paragraphs, isEmpty);

      // Part-way through the ruling: the lines down are growing from the
      // top, the first further along than the last; none is whole and
      // nothing else is on the sheet yet.
      final ruling = await at(tester, ms(380));
      final lines = ruling.rects.skip(1).toList();
      expect(lines, isNotEmpty);
      final down = lines.where((l) => l.rect.height > l.rect.width).toList();
      final across = lines.where((l) => l.rect.width > l.rect.height).toList();
      expect(down, isNotEmpty);
      expect(across, isNotEmpty);
      for (final line in down) {
        expect(line.rect.top, 0);
        expect(line.rect.height, lessThan(_small));
      }
      for (final line in across) {
        expect(line.rect.left, 0);
        expect(line.rect.width, lessThan(_small));
      }
      expect(down.first.rect.height, greaterThan(down.last.rect.height));
      expect(across.first.rect.width, greaterThan(across.last.rect.width));
      expect(ruling.lines, isEmpty);
      expect(ruling.paths, isEmpty);

      // Ruled: all twenty-two, whole.
      final ruled = await at(tester, ms(760));
      expect(ruled.rects, hasLength(23));
      for (final line in ruled.rects.skip(1)) {
        expect(line.rect.longestSide, closeTo(_small, 1e-6));
      }
    });

    testWidgets('then the numbers count in from 1, along the path', (
      tester,
    ) async {
      await pumpAt(tester, ms(437));
      expect(_still(tester).paragraphs, isEmpty);
      const p = _small / 10;
      var last = 0;
      for (final t in [ms(570), ms(760), ms(950), ms(1007)]) {
        final calls = await at(tester, t);
        double baselineOf(ui.Paragraph paragraph) =>
            paragraph.alphabeticBaseline;
        final squares = {
          for (final drawn in calls.paragraphs)
            _squareAt(
              ((drawn.offset.dy + baselineOf(drawn.paragraph) + p * 0.08) / p)
                      .round() -
                  1,
              ((drawn.offset.dx - p * 0.08) / p).round(),
            ),
        };
        // Always 1 up to some square, never one out of turn.
        expect(squares, {for (var i = 1; i <= squares.length; i++) i});
        expect(squares.length, greaterThan(last), reason: '$t');
        last = squares.length;
      }
      expect(last, 100);
    });

    testWidgets('then each ladder grows from its foot to its top', (
      tester,
    ) async {
      const board = SnakesBoard(ladders: {3: 57}, snakes: {});
      await pumpAt(tester, ms(779), board: board);
      expect(_still(tester).lines, isEmpty);
      const size = Size(_small, _small);
      final foot = snakesCellCentre(3, size);
      final top = snakesCellCentre(57, size);
      final length = (top - foot).distance;

      final growing = await at(tester, ms(950));
      expect(growing.lines.length, greaterThanOrEqualTo(2));
      final rail = growing.lines.first;
      expect((rail.to - rail.from).distance, inExclusiveRange(0, length));
      // From the foot: the rail's start is beside it.
      expect((rail.from - foot).distance, closeTo(_small / 10 * 0.13, 1e-3));
      final whole = await at(tester, ms(1330));
      expect(
        (whole.lines.first.to - whole.lines.first.from).distance,
        closeTo(length, 1e-3),
      );
      // Rungs only where the rails have reached.
      expect(growing.lines.length, lessThan(whole.lines.length));
    });

    testWidgets('then each snake crawls in from the bottom edge, head '
        'first, under where its tail will lie, and on to its place (owner '
        '2026-12-14)', (tester) async {
      // Head far to the right of its tail: a snake dropped in from above its
      // own place would show up on the right; one that crawls shows up on
      // the left, under its tail.
      const board = SnakesBoard(ladders: {}, snakes: {70: 41});
      await pumpAt(tester, ms(890), board: board);
      expect(_still(tester).paths, isEmpty, reason: 'not yet');
      expect(_still(tester).circles, isEmpty);

      const size = Size(_small, _small);
      const p = _small / 10;
      final tail = snakesCellCentre(41, size);
      final place = snakesCellCentre(70, size);
      final rest = (await at(tester, 1)).paths[1].path.getBounds();

      final early = await at(tester, ms(960));
      expect(early.other, contains(contains('clipRect')));
      final entering = early.circles.first.c;
      expect((entering.dx - tail.dx).abs(), lessThan(p));
      expect(entering.dy, greaterThan(_small - p * 1.5));
      // The body is still under the edge behind it.
      expect(early.paths[1].path.getBounds().bottom, greaterThan(_small));

      // The head makes for the tail's place first, then along its own body
      // to its square: never closer to its square by a straight drop.
      var before = entering;
      var passedTail = false;
      for (var at_ = 1000.0; at_ <= 2000; at_ += 50) {
        final head = (await at(tester, ms(at_))).circles.first.c;
        expect((head - before).distance, lessThan(p * 2), reason: '$at_');
        if ((head - tail).distance < p * 0.5) passedTail = true;
        before = head;
      }
      expect(passedTail, isTrue);
      expect((before - place).distance, lessThan(0.5));
      final there = (await at(tester, ms(2010))).paths[1].path.getBounds();
      expect(there, rectMoreOrLessEquals(rest, epsilon: 0.5));
    });

    testWidgets('the tokens come last, and the frame first', (tester) async {
      await pumpAt(tester, ms(950), framed: true);
      double opacityOf(Finder inside) =>
          tester
              .widget<FadeTransition>(
                find
                    .ancestor(of: inside, matching: find.byType(FadeTransition))
                    .first,
              )
              .opacity
              .value;
      final tokens = find.byWidget(_layers(tester).last);
      final frame = find.byType(ColoredBox).first;
      expect(opacityOf(tokens), 0);
      expect(
        find.ancestor(of: frame, matching: find.byType(ScaleTransition)),
        findsWidgets,
      );
      expect(opacityOf(frame), 1, reason: 'the frame is in by now');
      intro.value = ms(95);
      await tester.pump();
      expect(opacityOf(frame), inExclusiveRange(0, 1));
      intro.value = 1;
      await tester.pump();
      expect(opacityOf(tokens), 1);
    });

    testWidgets('while it lands the still layer repaints with it; once '
        'landed, never again', (tester) async {
      await pumpAt(tester, 0);
      final before = SnakesTileBoard.debugStillPaints;
      intro.value = 0.3;
      await tester.pump();
      expect(SnakesTileBoard.debugStillPaints, before + 1);
      intro.value = 1;
      await tester.pump();
      final landed = SnakesTileBoard.debugStillPaints;
      await tester.pump(const Duration(seconds: 1));
      expect(SnakesTileBoard.debugStillPaints, landed);
    });
  });

  test('every square is numbered, at every width (owner 2026-12-14)', () {
    final all = {for (var i = 1; i <= 100; i++) i};
    for (final side in [296.0, 351.0, 399.9, 400.0, 406.0]) {
      expect(snakesNumberedSquares(_v1, side), all, reason: '$side');
    }
    expect(snakesNumberedSquares(SnakesBoard.empty, 296), all);
  });

  testWidgets('the numerals are laid out once per size, not once per paint', (
    tester,
  ) async {
    final moving = ValueNotifier<SnakesMovingToken?>(null);
    addTearDown(moving.dispose);
    final host = await _pump(tester, moving: moving);
    final numbered = snakesNumberedSquares(_v1, _small).length;
    expect(SnakesTileBoard.debugNumeralLayouts, numbered);
    expect(_still(tester).paragraphs, hasLength(numbered));

    // Five token moves: the tokens repaint, nothing is laid out.
    final tokenPaints = SnakesTileBoard.debugTokenPaints;
    for (var i = 1; i <= 5; i++) {
      moving.value = SnakesMovingToken(
        mine: true,
        motion: SnakesFeatureMotion(
          from: 34,
          to: 35,
          progress: i / 5,
          movement: SnakesMovement.normal,
        ),
      );
      await tester.pump();
    }
    expect(SnakesTileBoard.debugTokenPaints, tokenPaints + 5);
    expect(SnakesTileBoard.debugNumeralLayouts, numbered);

    // A resting token moved: rebuilt, nothing laid out.
    host.value = _copy(_board(tester), mine: 40);
    await tester.pump();
    expect(SnakesTileBoard.debugNumeralLayouts, numbered);

    // A new board object, equal to the old: neither laid out nor repainted.
    final before = _layers(tester).first.painter!;
    final stillPaints = SnakesTileBoard.debugStillPaints;
    host.value = _copy(
      _board(tester),
      board: SnakesBoard(
        ladders: Map.of(snakesV1Ladders),
        snakes: Map.of(snakesV1Snakes),
      ),
    );
    await tester.pump();
    expect(SnakesTileBoard.debugNumeralLayouts, numbered);
    expect(_layers(tester).first.painter!.shouldRepaint(before), isFalse);
    expect(SnakesTileBoard.debugStillPaints, stillPaints);

    // A real change: the layer repaints; every square was numbered
    // already, so nothing is laid out.
    const other = SnakesBoard(ladders: {3: 57}, snakes: {66: 45});
    host.value = _copy(_board(tester), board: other);
    await tester.pump();
    expect(SnakesTileBoard.debugNumeralLayouts, numbered);
    expect(SnakesTileBoard.debugStillPaints, stillPaints + 1);
    expect(_still(tester).paragraphs, hasLength(100));
  });

  testWidgets('a style that keeps the font lays nothing out again; a new '
      'font lays the numerals out again', (tester) async {
    useSurface(tester, const Size(320, 568));
    final style = ValueNotifier(const TextStyle(color: Color(0xFFFFFFFF)));
    addTearDown(style.dispose);
    await tester.pumpWidget(
      gameHost(
        Align(
          alignment: Alignment.topLeft,
          child: ValueListenableBuilder<TextStyle>(
            valueListenable: style,
            builder:
                (context, value, _) => DefaultTextStyle.merge(
                  style: value,
                  child: const SizedBox(
                    width: _small,
                    child: SnakesTileBoard(board: _v1, mine: 1, theirs: 2),
                  ),
                ),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    final first = SnakesTileBoard.debugNumeralLayouts;
    expect(first, snakesNumberedSquares(_v1, _small).length);

    style.value = const TextStyle(
      color: Color(0xFF000000),
      fontSize: 40,
      fontWeight: FontWeight.w300,
    );
    await tester.pump();
    expect(SnakesTileBoard.debugNumeralLayouts, first);

    final before = _layers(tester).first.painter!;
    style.value = const TextStyle(fontFamily: 'Another');
    await tester.pump();
    expect(SnakesTileBoard.debugNumeralLayouts, first * 2);
    expect(_layers(tester).first.painter!.shouldRepaint(before), isTrue);
  });

  testWidgets('a token moving repaints the tokens, not the tiles', (
    tester,
  ) async {
    final moving = ValueNotifier<SnakesMovingToken?>(null);
    addTearDown(moving.dispose);
    final host = await _pump(tester, moving: moving);
    final still = SnakesTileBoard.debugStillPaints;
    final tokens = SnakesTileBoard.debugTokenPaints;
    expect(still, greaterThan(0));
    expect(tokens, greaterThan(0));

    for (var i = 1; i <= 60; i++) {
      moving.value = SnakesMovingToken(
        mine: false,
        motion: SnakesFeatureMotion(
          from: 51,
          to: 57,
          progress: i / 60,
          movement: SnakesMovement.normal,
        ),
      );
      await tester.pump();
    }
    expect(SnakesTileBoard.debugTokenPaints, tokens + 60);
    expect(SnakesTileBoard.debugStillPaints, still);

    // The control: another board repaints the tiles, once.
    host.value = _copy(
      _board(tester),
      board: const SnakesBoard(ladders: {3: 57}, snakes: {}),
    );
    await tester.pump();
    expect(SnakesTileBoard.debugStillPaints, still + 1);
  });

  testWidgets('a moving token swapped for another, or for none, is followed '
      'from then on', (tester) async {
    final first = ValueNotifier<SnakesMovingToken?>(null);
    final second = ValueNotifier<SnakesMovingToken?>(null);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final host = await _pump(tester, moving: first);

    SnakesMovingToken at(double progress) => SnakesMovingToken(
      mine: true,
      motion: SnakesFeatureMotion(
        from: 34,
        to: 40,
        progress: progress,
        movement: SnakesMovement.normal,
      ),
    );

    first.value = at(0.2);
    await tester.pump();
    final paints = SnakesTileBoard.debugTokenPaints;

    // Swapped mid-move: the token is where the new one says.
    second.value = at(0.6);
    host.value = _copy(_board(tester), moving: second);
    await tester.pump();
    expect(SnakesTileBoard.debugTokenPaints, paints + 1);
    final size = _boardSize(tester);
    final moved = _drawnTokens(_tokens(tester)).where((t) => t.mine).single;
    expect(
      moved.centre,
      offsetMoreOrLessEquals(snakesTokenPoint(at(0.6).motion, size)),
    );

    // The old one firing schedules nothing; the new one repaints.
    first.value = at(0.9);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump();
    expect(SnakesTileBoard.debugTokenPaints, paints + 1);
    second.value = at(0.8);
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump();
    expect(SnakesTileBoard.debugTokenPaints, paints + 2);

    // Set to none: the token rests where the board says, and the old
    // listenable is no longer heard.
    host.value = _copy(_board(tester), moving: null, mine: 40);
    await tester.pump();
    final resting = _drawnTokens(_tokens(tester)).where((t) => t.mine).single;
    expect(resting.centre, offsetMoreOrLessEquals(snakesCellCentre(40, size)));
    final after = SnakesTileBoard.debugTokenPaints;
    second.value = at(1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump();
    expect(SnakesTileBoard.debugTokenPaints, after);
  });

  testWidgets('a board taken away while its moving token keeps changing '
      'throws nothing and paints nothing', (tester) async {
    final moving = ValueNotifier<SnakesMovingToken?>(null);
    addTearDown(moving.dispose);
    final host = await _pump(tester, moving: moving);
    moving.value = const SnakesMovingToken(
      mine: true,
      motion: SnakesFeatureMotion(
        from: 34,
        to: 36,
        progress: 0.5,
        movement: SnakesMovement.normal,
      ),
    );
    await tester.pump();
    // The control: while it is there, a change paints.
    final painted = SnakesTileBoard.debugTokenPaints;
    expect(painted, greaterThan(0));

    host.value = const SizedBox(width: _small, height: _small);
    await tester.pump();
    expect(find.byType(SnakesTileBoard), findsNothing);
    final gone = SnakesTileBoard.debugTokenPaints;

    for (var i = 0; i < 10; i++) {
      moving.value = SnakesMovingToken(
        mine: true,
        motion: SnakesFeatureMotion(
          from: 34,
          to: 36,
          progress: i / 10,
          movement: SnakesMovement.normal,
        ),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
    expect(SnakesTileBoard.debugTokenPaints, gone);
  });

  testWidgets('a ladder is two thin black rails with close rungs '
      '(owner 2026-12-14)', (tester) async {
    await _pump(tester, board: const SnakesBoard(ladders: {3: 57}, snakes: {}));
    final ladder = _still(tester);
    expect(ladder.other, isEmpty);
    expect(ladder.paths, isEmpty, reason: 'a ladder has no curve');
    expect(ladder.circles, isEmpty, reason: 'a ladder has no head');
    final size = _boardSize(tester);
    const p = _small / 10;
    final foot = snakesCellCentre(3, size);
    final top = snakesCellCentre(57, size);
    final length = (top - foot).distance;
    final rungs = math.max(1, (length / (p * 0.18)).floor() - 1);
    // Two rails and the rungs, each drawn once, all black.
    expect(ladder.lines, hasLength(2 + rungs));
    final unit = (top - foot) / length;
    final normal = Offset(-unit.dy, unit.dx);
    for (final (i, line) in ladder.lines.indexed) {
      expect(line.paint.color, isSameColorAs(GameTheme.tileInk));
      expect(line.paint.strokeCap, StrokeCap.butt);
      final along = line.to - line.from;
      if (i < 2) {
        expect(along.distance, closeTo(length, 1e-3));
        final side =
            (line.from - foot).dx * normal.dx +
            (line.from - foot).dy * normal.dy;
        expect(side.abs(), closeTo(p * 0.13, 1e-3));
        expect(line.paint.strokeWidth, closeTo(math.max(1.0, p * 0.05), 1e-3));
      } else {
        expect(along.distance, closeTo(p * 0.26, 1e-3));
        final dot = (along.dx * unit.dx + along.dy * unit.dy).abs();
        expect(dot, closeTo(0, 1e-3));
        expect(line.paint.strokeWidth, closeTo(math.max(1.0, p * 0.035), 1e-3));
      }
    }
    // The rungs close together: under a fifth of a square apart.
    final gap = (ladder.lines[3].from - ladder.lines[2].from).distance;
    expect(gap, lessThan(p * 0.2));
  });

  testWidgets('a snake is a black body, thick at the head and tapering to '
      'its tail, with a head, two white eyes and a forked tongue '
      '(owner 2026-12-14)', (tester) async {
    await _pump(tester, board: const SnakesBoard(ladders: {}, snakes: {66: 45}));
    final snake = _still(tester);
    expect(snake.other, isEmpty);
    expect(snake.lines, isEmpty, reason: 'a snake has no straight line');
    final size = _boardSize(tester);
    const p = _small / 10;
    final head = snakesCellCentre(66, size);
    final tail = snakesCellCentre(45, size);
    Offset at(double t) => snakesFeaturePoint(
      SnakesFeatureMotion(
        from: 66,
        to: 45,
        progress: t,
        movement: SnakesMovement.snake,
      ),
      size,
    );

    // The tongue, a stroke, under the body, a fill.
    expect(snake.paths, hasLength(2));
    final tongue = snake.paths[0];
    final body = snake.paths[1];
    expect(tongue.paint.style, PaintingStyle.stroke);
    expect(tongue.paint.color, isSameColorAs(GameTheme.tileInk));
    expect(body.paint.style, PaintingStyle.fill);
    expect(body.paint.color, isSameColorAs(GameTheme.tileInk));

    // Thick near the head, thin near the tail: a point a little off the
    // curve is inside the body near the head and outside it near the tail.
    Offset off(double t, double by) {
      final d = at(t + 0.01) - at(t);
      final n = Offset(-d.dy, d.dx) / d.distance;
      return at(t) + n * by;
    }

    // Thinner 2026-12-14 (owner): about a fifth of a square at the head.
    expect(body.path.contains(off(0.15, p * 0.07)), isTrue);
    expect(body.path.contains(off(0.15, -p * 0.07)), isTrue);
    expect(body.path.contains(off(0.15, p * 0.11)), isFalse);
    expect(body.path.contains(off(0.9, p * 0.08)), isFalse);
    expect(body.path.contains(at(0.5)), isTrue);
    final bounds = body.path.getBounds().inflate(0.5);
    expect(bounds.contains(head), isTrue);
    expect(bounds.contains(tail), isTrue);

    // The head: a black disc on the head square, then two white eyes either
    // side of the line the snake comes from.
    expect(snake.circles, hasLength(3));
    expect(snake.circles[0].c, head);
    expect(snake.circles[0].radius, closeTo(p * 0.13, 1e-3));
    expect(snake.circles[0].color, isSameColorAs(GameTheme.tileInk));
    final eyes = snake.circles.skip(1).toList();
    for (final eye in eyes) {
      expect(eye.color, isSameColorAs(GameTheme.tile));
      expect(eye.radius, closeTo(p * 0.028, 1e-3));
      expect((eye.c - head).distance, lessThan(p * 0.13));
    }
    expect(
      ((eyes[0].c - head).distance - (eyes[1].c - head).distance).abs(),
      lessThan(1e-6),
    );
    // The tongue sticks out of the head, away from the body.
    final back = at(0.05) - head;
    final tip = tongue.path.getBounds();
    final far = [tip.topLeft, tip.topRight, tip.bottomLeft, tip.bottomRight]
        .map((c) => (c - head).distance)
        .reduce(math.max);
    expect(far, greaterThan(p * 0.13));
    final mid = tip.center - head;
    expect(mid.dx * back.dx + mid.dy * back.dy, lessThan(0));
  });

  testWidgets('the ladders and snakes are drawn in black alone, ladders '
      'first', (tester) async {
    await _pump(tester);
    final calls = _still(tester);
    for (final line in calls.lines) {
      expect(line.paint.color, isSameColorAs(GameTheme.tileInk));
    }
    for (final path in calls.paths) {
      expect(path.paint.color, isSameColorAs(GameTheme.tileInk));
    }
    // A head is black; its eyes are the only white on a snake.
    for (var h = 0; h < calls.circles.length; h += 3) {
      expect(calls.circles[h].color, isSameColorAs(GameTheme.tileInk));
      expect(calls.circles[h + 1].color, isSameColorAs(GameTheme.tile));
      expect(calls.circles[h + 2].color, isSameColorAs(GameTheme.tile));
    }
    expect(calls.paths, hasLength(2 * snakesV1Snakes.length));
    expect(calls.circles, hasLength(3 * snakesV1Snakes.length));
    expect(
      calls.order.lastIndexOf('line'),
      lessThan(calls.order.indexOf('path')),
    );
  });

  testWidgets('my token is a disc and the partner\'s a diamond, each with a '
      'dark rim', (tester) async {
    for (final side in [_small, 351.0, 406.0]) {
      await _pump(tester, width: side, surface: Size(side + 24, 900));
      final calls = _tokens(tester);
      expect(calls.other, isEmpty);
      final p = side / 10;
      final r = _r(side);
      final rim = math.max(1.5, p * 0.06);
      final shadow = Offset(r * 0.11, r * 0.18);

      // The disc: three circles -- shadow, rim, yellow inset by the rim.
      expect(calls.circles, hasLength(3));
      final c = snakesCellCentre(34, Size.square(side));
      expect(calls.circles[0].color, isSameColorAs(GameTheme.tileShadow));
      expect(calls.circles[0].c, offsetMoreOrLessEquals(c + shadow));
      expect(calls.circles[0].radius, closeTo(r, 1e-3));
      expect(calls.circles[1].color, isSameColorAs(SnakesColors.edge));
      expect(calls.circles[1].c, offsetMoreOrLessEquals(c));
      expect(calls.circles[1].radius, closeTo(r, 1e-3));
      expect(calls.circles[2].color, isSameColorAs(SnakesColors.you));
      expect(calls.circles[2].radius, closeTo(r - rim, 1e-3));

      // The diamond: three paths -- shadow, rim, blue inset by the rim --
      // each a turned square, as tall as it is wide, and pointed: its
      // corners on its axes, so it fills about half its box, not a disc's
      // three quarters.
      expect(calls.paths, hasLength(3));
      final d = snakesCellCentre(51, Size.square(side));
      expect(calls.paths[0].paint.color, isSameColorAs(GameTheme.tileShadow));
      expect(calls.paths[1].paint.color, isSameColorAs(SnakesColors.edge));
      expect(calls.paths[2].paint.color, isSameColorAs(SnakesColors.partner));
      final rimBox = calls.paths[1].path.getBounds();
      expect(rimBox.center, offsetMoreOrLessEquals(d, epsilon: 1e-3));
      expect(
        calls.paths[0].path.getBounds().center,
        offsetMoreOrLessEquals(d + shadow, epsilon: 1e-3),
      );
      // Rounded corners shorten the reach a little from r * 1.1.
      expect(rimBox.width / 2, closeTo(r * 1.1, p * 0.04));
      expect(rimBox.height, closeTo(rimBox.width, 1e-3));
      final path = calls.paths[1].path;
      // The middle of each side of the box is outside a diamond, inside a
      // disc of the same reach.
      for (final probe in [
        rimBox.topLeft + Offset(rimBox.width * 0.15, rimBox.height * 0.15),
        rimBox.bottomRight - Offset(rimBox.width * 0.15, rimBox.height * 0.15),
      ]) {
        expect(path.contains(probe), isFalse, reason: 'at $side');
        expect((probe - d).distance, lessThan(rimBox.width / 2));
      }
      expect(path.contains(d + Offset(rimBox.width * 0.45, 0)), isTrue);
      final inner = calls.paths[2].path.getBounds();
      expect(inner.width, lessThan(rimBox.width - 2 * rim));
    }
  });

  testWidgets('two tokens on one square are both seen whole: smaller, the '
      'disc low left, the diamond high right', (tester) async {
    const board = Rect.fromLTWH(0, 0, _small, _small);
    final r = _r(_small);
    for (final square in [28, 0, 100]) {
      await _pump(tester, mine: square, theirs: square);
      final calls = _tokens(tester);
      expect(calls.other, isEmpty);
      // Theirs first, mine after: three paths, then three circles.
      expect(calls.order, [
        'path',
        'path',
        'path',
        'circle',
        'circle',
        'circle',
      ]);
      final drawn = _drawnTokens(calls);
      final mine = drawn.firstWhere((t) => t.mine);
      final theirs = drawn.firstWhere((t) => !t.mine);
      // At 0.8 of their size.
      expect(calls.circles[1].radius, closeTo(r * 0.8, 1e-3));
      expect(
        theirs.bounds.width / 2,
        closeTo(r * 0.8 * 1.1, _small / 10 * 0.04),
      );
      // Placed diagonally, the pair moved together if an edge is near.
      expect(
        theirs.centre - mine.centre,
        offsetMoreOrLessEquals(Offset(r * 1.15, -r), epsilon: 1e-3),
        reason: 'on $square',
      );
      if (square == 28) {
        final centre = snakesCellCentre(28, _boardSize(tester));
        expect(
          mine.centre,
          offsetMoreOrLessEquals(centre + Offset(-r * 0.55, r * 0.5)),
        );
      }
      _expectApart(calls, reason: 'on $square');
      // Every fill, shadows included, inside the board.
      for (final c in calls.circles) {
        final box = Rect.fromCircle(center: c.c, radius: c.radius);
        expect(board.intersect(box), rectMoreOrLessEquals(box));
      }
      for (final path in calls.paths) {
        final box = path.path.getBounds();
        expect(board.intersect(box), rectMoreOrLessEquals(box, epsilon: 1e-3));
      }
    }

    // The control: on two squares, each is full size on its centre.
    await _pump(tester, mine: 28, theirs: 29);
    final calls = _tokens(tester);
    final apart = _drawnTokens(calls);
    expect(
      apart.firstWhere((t) => t.mine).centre,
      offsetMoreOrLessEquals(snakesCellCentre(28, _boardSize(tester))),
    );
    expect(calls.circles[1].radius, closeTo(r, 1e-3));
  });

  test('the overlap check catches the side-by-side layout it replaced', () {
    // The control for _expectApart: the old layout, both full size and
    // 0.55 r either side of the centre, has the disc over the diamond.
    const p = _small / 10;
    final r = _r(_small);
    const centre = Offset(5 * p, 5 * p);
    final diamondCentre = centre + Offset(r * 0.55, 0);
    final side = r * 1.1 * math.sqrt2;
    final turn = Matrix4.translationValues(
      diamondCentre.dx,
      diamondCentre.dy,
      0,
    )..rotateZ(math.pi / 4);
    final diamond = (Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: side, height: side),
            const Radius.circular(p * 0.04),
          ),
        ))
        .transform(turn.storage);
    final calls =
        _Calls()
          ..paths.addAll([
            (path: diamond, paint: Paint()),
            (path: diamond, paint: Paint()),
          ])
          ..circles.addAll([
            (
              c: centre - Offset(r * 0.55, 0),
              radius: r,
              color: GameTheme.tileShadow,
            ),
            (
              c: centre - Offset(r * 0.55, 0),
              radius: r,
              color: SnakesColors.edge,
            ),
          ]);
    expect(_overlaps(calls), isTrue);
  });

  testWidgets('a token leaving a shared square leaves the other where it was '
      'until the move ends', (tester) async {
    final moving = ValueNotifier<SnakesMovingToken?>(null);
    addTearDown(moving.dispose);
    final host = await _pump(tester, mine: 28, theirs: 28, moving: moving);
    Offset theirsAt() =>
        _drawnTokens(_tokens(tester)).firstWhere((t) => !t.mine).centre;
    final before = theirsAt();

    for (final progress in [0.0, 0.3, 1.0]) {
      moving.value = SnakesMovingToken(
        mine: true,
        motion: SnakesFeatureMotion(
          from: 28,
          to: 31,
          progress: progress,
          movement: SnakesMovement.normal,
        ),
      );
      await tester.pump();
      expect(theirsAt(), offsetMoreOrLessEquals(before, epsilon: 1e-3));
    }
    // The move ends: the resting squares change, and the partner's token is
    // alone, full size on its centre.
    moving.value = null;
    host.value = _copy(_board(tester), mine: 31);
    await tester.pump();
    expect(
      theirsAt(),
      offsetMoreOrLessEquals(
        snakesCellCentre(28, _boardSize(tester)),
        epsilon: 1e-3,
      ),
    );
  });

  testWidgets('the recorder names a layer, a save or a clip', (tester) async {
    // The control for every "other is empty": a painter that reaches for
    // one is caught by name.
    final calls = _Calls();
    calls.save();
    calls.saveLayer(null, Paint());
    calls.clipRect(Rect.zero);
    calls.restore();
    expect(
      calls.other,
      [#save, #saveLayer, #clipRect, #restore].map((s) => s.toString()),
    );
  });

  testWidgets('a token not yet on the board sits inside square 1', (
    tester,
  ) async {
    const p = _small / 10;
    const board = Rect.fromLTWH(0, 0, _small, _small);
    final square1 = Rect.fromLTWH(0, _small - p, p, p);
    for (final (mine, theirs) in [(0, 0), (0, 51), (34, 0)]) {
      await _pump(tester, mine: mine, theirs: theirs);
      final calls = _tokens(tester);
      final drawn = _drawnTokens(calls);
      expect(drawn, hasLength(2));
      final atStart = drawn.where((t) => (t.mine ? mine : theirs) == 0);
      expect(atStart, isNotEmpty);
      for (final token in atStart) {
        expect(square1.contains(token.centre), isTrue, reason: '$token');
      }
      // Every fill, shadows included, inside the board: nothing to clip.
      for (final c in calls.circles) {
        final box = Rect.fromCircle(center: c.c, radius: c.radius);
        expect(board.intersect(box), rectMoreOrLessEquals(box));
      }
      for (final path in calls.paths) {
        final box = path.path.getBounds();
        expect(board.intersect(box), rectMoreOrLessEquals(box));
      }
    }
    // Both at the start: as on any shared square, the disc low left and the
    // diamond high right, moved in together so neither leaves the board.
    await _pump(tester, mine: 0, theirs: 0);
    final both = _drawnTokens(_tokens(tester));
    final disc = both.firstWhere((t) => t.mine);
    final diamond = both.firstWhere((t) => !t.mine);
    expect(
      diamond.centre - disc.centre,
      offsetMoreOrLessEquals(
        Offset(_r(_small) * 1.15, -_r(_small)),
        epsilon: 1e-3,
      ),
    );
  });

  testWidgets('a token on 100 sits on square 100', (tester) async {
    await _pump(tester, mine: 100, theirs: 99);
    final drawn = _drawnTokens(_tokens(tester));
    final size = _boardSize(tester);
    expect(
      drawn.firstWhere((t) => t.mine).centre,
      offsetMoreOrLessEquals(snakesCellCentre(100, size)),
    );
    expect(
      drawn.firstWhere((t) => !t.mine).centre,
      offsetMoreOrLessEquals(snakesCellCentre(99, size), epsilon: 1e-3),
    );
  });

  testWidgets('a token in motion is drawn where its motion says, unshifted '
      'and last', (tester) async {
    final moving = ValueNotifier<SnakesMovingToken?>(null);
    addTearDown(moving.dispose);
    // Both resting on 28, so the one at rest keeps its shared place.
    await _pump(tester, mine: 28, theirs: 28, moving: moving);
    final size = _boardSize(tester);

    for (final mine in [true, false]) {
      for (final movement in [
        SnakesMovement.normal,
        SnakesMovement.ladder,
        SnakesMovement.snake,
      ]) {
        final motion = SnakesFeatureMotion(
          from: movement == SnakesMovement.snake ? 87 : 28,
          to: movement == SnakesMovement.snake ? 24 : 84,
          progress: 0.4,
          movement: movement,
        );
        moving.value = SnakesMovingToken(mine: mine, motion: motion);
        await tester.pump();
        final calls = _tokens(tester);
        final drawn = _drawnTokens(calls);
        // Two tokens, no more: the moving one in place of its resting self.
        expect(drawn, hasLength(2));
        final mover = drawn.firstWhere((t) => t.mine == mine);
        final rester = drawn.firstWhere((t) => t.mine != mine);
        expect(
          mover.centre,
          offsetMoreOrLessEquals(
            snakesTokenPoint(motion, size),
            epsilon: 1e-3,
          ),
        );
        // The other keeps its place on the square they share until the
        // resting squares change.
        final r = _r(_small);
        final shared =
            snakesCellCentre(28, size) +
            (mine ? Offset(r * 0.6, -r * 0.5) : Offset(-r * 0.55, r * 0.5));
        expect(rester.centre, offsetMoreOrLessEquals(shared, epsilon: 1e-3));
        // Last: the mover's three fills end the list.
        expect(calls.order.skip(3).toSet(), {mine ? 'circle' : 'path'});
      }
    }
  });

  test('everything on the board can be told from what it sits on', () {
    const theme = GameTheme(primary: GameColors.snakesAndLadders);
    final checks = <({String what, Color fg, Color bg, double bar})>[];
    for (final surface in [const Size(320, 568), phone]) {
      // The tile against the backdrop all the way down: from the very top
      // (the game's blue, the worst place, above where the board begins)
      // to the ground.
      for (var y = 0.0; y <= surface.height; y += 4) {
        checks.add((
          what: 'a tile at y $y on ${surface.width.toInt()}',
          fg: GameTheme.tile,
          bg: gameBackdropAt(theme, y, surface.height),
          bar: 3,
        ));
      }
    }
    checks.addAll([
      (what: 'a numeral', fg: GameTheme.tileInk, bg: GameTheme.tile, bar: 4.5),
      // Ladders and snakes are black on the white sheet (owner 2026-12-14).
      (what: 'a ladder or snake', fg: GameTheme.tileInk, bg: GameTheme.tile, bar: 3),
      (what: 'my token', fg: SnakesColors.you, bg: SnakesColors.edge, bar: 3),
      (
        what: 'their token on its rim',
        fg: SnakesColors.partner,
        bg: SnakesColors.edge,
        bar: 3,
      ),
      (
        what: 'their token on a tile',
        fg: SnakesColors.partner,
        bg: GameTheme.tile,
        bar: 3,
      ),
    ]);
    expect(checks, isNotEmpty);
    for (final check in checks) {
      expect(
        contrast(check.fg, check.bg),
        greaterThanOrEqualTo(check.bar),
        reason: check.what,
      );
    }
    // The worst place for a tile is the blue itself: the plan's 3.9.
    expect(
      contrast(GameTheme.tile, gameBackdropAt(theme, 0, 568)),
      closeTo(3.9, 0.05),
    );
    // And the plan's figures, to one decimal.
    expect(contrast(SnakesColors.you, SnakesColors.edge), closeTo(12.0, 0.05));
    expect(
      contrast(SnakesColors.partner, SnakesColors.edge),
      closeTo(4.9, 0.05),
    );
    expect(contrast(GameTheme.tileInk, GameTheme.tile), closeTo(18.9, 0.05));
  });

  testWidgets('the board is one node that says what its label says, and '
      'nothing under it', (tester) async {
    final semantics = tester.ensureSemantics();
    final label = SnakesStrings.boardLabel(en, 34, 51, 'Sam');
    final host = await _pump(tester, label: label);

    final node = find.semantics.byLabel(label);
    expect(node, findsOne);
    final data = node.evaluate().single;
    expect(data.hasFlag(ui.SemanticsFlag.isImage), isTrue);
    expect(data.childrenCount, 0);
    expect(
      find.semantics.byPredicate((n) => RegExp(r'^\d+$').hasMatch(n.label)),
      findsNothing,
    );

    // A token arriving: the label it is given now.
    final arrived = SnakesStrings.boardLabel(en, 38, 51, 'Sam');
    host.value = _copy(_board(tester), mine: 38, label: arrived);
    await tester.pump();
    expect(find.semantics.byLabel(arrived), findsOne);
    expect(find.semantics.byLabel(label), findsNothing);

    // The control: no label, no node.
    host.value = _copy(_board(tester), label: null);
    await tester.pump();
    expect(find.semantics.byLabel(arrived), findsNothing);
    expect(
      find.semantics.byPredicate((n) => n.hasFlag(ui.SemanticsFlag.isImage)),
      findsNothing,
    );
    semantics.dispose();
  });

  testWidgets('a burst plays on the square asked for, once each time it is '
      'raised', (tester) async {
    final host = await _pump(tester);
    final size = _boardSize(tester);
    final origin = tester.getTopLeft(find.byType(SnakesTileBoard));
    expect(tester.hasRunningAnimations, isFalse);

    host.value = _copy(
      _board(tester),
      burstAt: 38,
      burst: 1,
      burstColor: SnakesColors.ladder,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isTrue);
    final burst = tester.widget<GameBurst>(find.byType(GameBurst));
    expect(burst.color, isSameColorAs(SnakesColors.ladder));
    expect(burst.size, closeTo(_small / 10 * 4, 1e-3));
    expect(
      tester.getCenter(find.byType(GameBurst)) - origin,
      offsetMoreOrLessEquals(snakesCellCentre(38, size)),
    );

    // Raised again half-way: it starts again from the beginning.
    await tester.pump(GameMotion.burst ~/ 2);
    final state = tester.state(find.byType(GameBurst));
    host.value = _copy(_board(tester), burst: 2);
    await tester.pump();
    expect(tester.state(find.byType(GameBurst)), same(state));
    await tester.pump(GameMotion.burst * 0.75);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(GameMotion.burst);
    await tester.pump(GameMotion.burst);
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);

    // Raised in the same build that moves a token, relabels the board and
    // moves the burst: it still plays, on the new square, in the new colour.
    host.value = _copy(
      _board(tester),
      mine: 100,
      label: 'arrived',
      burstAt: 100,
      burst: 3,
      burstColor: GameColors.snakesAndLadders,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isTrue);
    expect(
      tester.getCenter(find.byType(GameBurst)) - origin,
      offsetMoreOrLessEquals(snakesCellCentre(100, size)),
    );
    expect(
      tester.widget<GameBurst>(find.byType(GameBurst)).color,
      isSameColorAs(GameColors.snakesAndLadders),
    );
    await tester.pump(GameMotion.burst);
    await tester.pump(GameMotion.burst);

    // The control: a build that does not raise it plays nothing.
    host.value = _copy(_board(tester), theirs: 52, label: null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('under reduce motion a burst moves nothing', (tester) async {
    final host = await _pump(tester, reduceMotion: true);
    host.value = _copy(_board(tester), burstAt: 100, burst: 1, mine: 100);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);
    // The token is there all the same.
    expect(
      _drawnTokens(_tokens(tester)).firstWhere((t) => t.mine).centre,
      offsetMoreOrLessEquals(snakesCellCentre(100, _boardSize(tester))),
    );
  });

  testWidgets('a board taken away mid-burst throws nothing', (tester) async {
    final host = await _pump(tester);
    host.value = _copy(_board(tester), burstAt: 38, burst: 1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);
    host.value = const SizedBox.shrink();
    await tester.pump();
    await tester.pump(GameMotion.burst);
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('at 296 wide the board is whole and square', (tester) async {
    await _pump(tester);
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.byType(SnakesTileBoard));
    expect(rect.size, const Size(_small, _small));
    expect(rect.right, lessThanOrEqualTo(320));
    expect(rect.bottom, lessThanOrEqualTo(568));

    // Everything the still layer draws is inside the board, shadows and
    // the strokes' round caps included.
    final calls = _still(tester);
    const board = Rect.fromLTWH(0, 0, _small, _small);
    expect(calls.rrects, hasLength(snakesNumberedSquares(_v1, _small).length));
    for (final shape in calls.rrects) {
      expect(board.intersect(shape.rrect.outerRect), shape.rrect.outerRect);
    }
    for (final fill in calls.rects) {
      expect(board.intersect(fill.rect), rectMoreOrLessEquals(fill.rect));
    }
    for (final line in calls.lines) {
      final reach = line.paint.strokeWidth / 2;
      for (final end in [line.from, line.to]) {
        expect(board.deflate(reach).contains(end), isTrue);
      }
    }
    for (final path in calls.paths) {
      final box = path.path.getBounds().inflate(path.paint.strokeWidth / 2);
      expect(board.intersect(box), rectMoreOrLessEquals(box));
    }
    // A taller box than wide: still square, the width.
    await _pump(tester, width: _small, surface: const Size(320, 900));
    expect(_boardSize(tester), const Size(_small, _small));
  });

  testWidgets('every square has its numeral at its bottom left, in a plain '
      'weight (owner 2026-12-14)', (tester) async {
    await _pump(tester);
    final calls = _still(tester);
    expect(calls.paragraphs, hasLength(100));
    final family =
        DefaultTextStyle.of(tester.element(find.byType(SnakesTileBoard))).style;
    const p = _small / 10;
    final size = _face(0, 0).width * 0.34;
    final probe = TextPainter(
      text: TextSpan(
        text: '1',
        style: TextStyle(
          fontFamily: family.fontFamily,
          fontSize: size,
          fontWeight: FontWeight.w400,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    final baseline = probe.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    probe.dispose();
    // Placed by the digits' ink: its left p * 0.08 in from the square's,
    // sitting on a line p * 0.08 above the square's bottom.
    final squares = <int>{};
    for (final drawn in calls.paragraphs) {
      final col = ((drawn.offset.dx - p * 0.08) / p).round();
      final row = ((drawn.offset.dy + baseline + p * 0.08) / p).round() - 1;
      expect(drawn.offset.dx, closeTo(col * p + p * 0.08, 1e-3));
      expect(drawn.offset.dy + baseline, closeTo((row + 1) * p - p * 0.08, 1e-3));
      expect(drawn.paragraph.height, closeTo(size, 0.5));
      squares.add(_squareAt(row, col));
    }
    expect(squares, {for (var i = 1; i <= 100; i++) i});
  });

  testWidgets('every numeral is drawn after the ladders and snakes, on its '
      'own plate, inside its own square', (tester) async {
    for (final side in [_small, 351.0, 406.0]) {
      await _pump(tester, width: side, surface: Size(side + 24, 900));
      final calls = _still(tester);
      expect(calls.other, isEmpty);
      final numbered = snakesNumberedSquares(_v1, side);
      expect(numbered, isNotEmpty);
      expect(calls.paragraphs, hasLength(numbered.length));
      final lastFeature = math.max(
        calls.order.lastIndexOf('path'),
        calls.order.lastIndexOf('line'),
      );
      expect(lastFeature, greaterThan(0));
      final p = side / 10;
      final inset = p * 0.04;
      final face = p - 2 * inset - p * 0.08;
      final size = face * 0.34;
      // Every rounded fill is a plate, in order with the numerals.
      final plates = calls.rrects.toList();
      expect(plates, hasLength(numbered.length));
      var n = 0;
      for (var i = 0; i < calls.order.length; i++) {
        if (calls.order[i] != 'paragraph') continue;
        expect(i, greaterThan(lastFeature), reason: 'after every feature');
        expect(calls.order[i - 1], 'rrect', reason: 'on its plate');
        final plate = plates[n];
        final drawn = calls.paragraphs[n];
        n++;
        expect(plate.color, isSameColorAs(GameTheme.tile));
        expect(plate.rrect.tlRadiusX, closeTo(2, 1e-3));
        // The ink: the box's width, from face * 0.08 down, 0.71 em tall.
        final baseline = drawn.paragraph.alphabeticBaseline;
        final ink = Rect.fromLTWH(
          drawn.offset.dx,
          drawn.offset.dy + baseline - 0.71 * size,
          drawn.paragraph.maxIntrinsicWidth,
          0.71 * size,
        );
        expect(
          plate.rrect.outerRect,
          rectMoreOrLessEquals(ink.inflate(1), epsilon: 1e-3),
        );
        // Inside its own square, clear of the lines that rule it.
        final line = math.max(1.0, p * 0.03);
        final square = Rect.fromLTWH(
          (ink.left / p).floor() * p,
          (ink.top / p).floor() * p,
          p,
          p,
        ).deflate(line / 2);
        final box = plate.rrect.outerRect;
        expect(square.intersect(box), rectMoreOrLessEquals(box), reason: '$box at $side');
      }
      expect(n, numbered.length);
    }
  });

  testWidgets('the numerals keep their size whatever the text size', (
    tester,
  ) async {
    final face = _face(0, 0).width;
    for (final scale in [1.0, 2.0]) {
      await _pump(tester, textScale: scale);
      final calls = _still(tester);
      expect(calls.paragraphs, isNotEmpty);
      for (final drawn in calls.paragraphs) {
        expect(
          drawn.paragraph.height,
          closeTo(face * 0.34, 0.5),
          reason: 'text at $scale',
        );
      }
    }
  });

  testWidgets('the token marks are a disc and a diamond', (tester) async {
    final semantics = tester.ensureSemantics();
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SnakesTokenMark(mine: true),
              SnakesTokenMark(mine: false),
            ],
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    final marks = find.byType(SnakesTokenMark);
    expect(marks, findsNWidgets(2));
    for (final (i, mine) in [true, false].indexed) {
      final mark = marks.at(i);
      expect(tester.getSize(mark), const Size(16, 16));
      final paint = tester.widget<CustomPaint>(
        find.descendant(of: mark, matching: find.byType(CustomPaint)),
      );
      final calls = _Calls();
      paint.painter!.paint(calls, const Size(16, 16));
      expect(calls.other, isEmpty);
      if (mine) {
        expect(calls.order, ['circle', 'circle', 'circle']);
        expect(calls.circles[2].color, isSameColorAs(SnakesColors.you));
        expect(calls.circles[1].color, isSameColorAs(SnakesColors.edge));
      } else {
        expect(calls.order, ['path', 'path', 'path']);
        expect(calls.paths[2].paint.color, isSameColorAs(SnakesColors.partner));
        expect(calls.paths[1].paint.color, isSameColorAs(SnakesColors.edge));
      }
      // Whole inside its box, its shadow included.
      const box = Rect.fromLTWH(0, 0, 16, 16);
      for (final c in calls.circles) {
        final r = Rect.fromCircle(center: c.c, radius: c.radius);
        expect(box.intersect(r), rectMoreOrLessEquals(r));
      }
      for (final p in calls.paths) {
        final r = p.path.getBounds();
        expect(box.intersect(r), rectMoreOrLessEquals(r, epsilon: 1e-3));
      }
    }
    // No node of their own: the caller labels them.
    expect(
      find.semantics.byPredicate(
        (n) => n.hasFlag(ui.SemanticsFlag.isImage) || n.label.isNotEmpty,
      ),
      findsNothing,
    );
    // The control: labelled by a caller, the label is one node.
    await tester.pumpWidget(
      gameHost(
        Center(
          child: Semantics(
            container: true,
            label: SnakesStrings.tokenYou(en),
            child: const SnakesTokenMark(mine: true),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    expect(find.semantics.byLabel(SnakesStrings.tokenYou(en)), findsOne);
    semantics.dispose();
  });

  testWidgets('the sample is still, and says what it shows', (tester) async {
    final semantics = tester.ensureSemantics();
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(const Center(child: SnakesSample()), prefs: await testPrefs()),
    );
    await tester.pump();
    expect(tester.getSize(find.byType(SnakesSample)), const Size(168, 168));
    final node = find.semantics.byLabel(SnakesStrings.sampleLabel(en));
    expect(node, findsOne);
    expect(node.evaluate().single.childrenCount, 0);
    expect(
      find.descendant(
        of: find.byType(SnakesSample),
        matching: find.byType(GestureDetector),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(SnakesSample),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);

    final paint = find.descendant(
      of: find.byType(SnakesSample),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter != null,
      ),
    );
    for (final box in [120.0, 168.0]) {
      await tester.pumpWidget(
        gameHost(
          Center(
            child: SizedBox.square(dimension: box, child: const SnakesSample()),
          ),
          prefs: await testPrefs(),
        ),
      );
      final size = tester.getSize(paint);
      expect(size, Size(box, box));
      final calls = _Calls();
      tester.widget<CustomPaint>(paint).painter!.paint(calls, size);
      expect(calls.other, isEmpty);
      expect(calls.paragraphs, isEmpty, reason: 'no numerals');
      // Flat like the board: a white sheet ruled six lines down and six
      // across, a fifth of the box apart, all inside it.
      final p = box / 5;
      expect(calls.rrects, isEmpty, reason: 'no tile');
      expect(calls.rects, hasLength(13));
      expect(calls.rects.first.rect, rectMoreOrLessEquals(Offset.zero & size));
      expect(calls.rects.first.color, isSameColorAs(GameTheme.tile));
      final inside = Offset.zero & size;
      for (final line in calls.rects.skip(1)) {
        expect(line.color, isSameColorAs(SnakesColors.grid));
        expect(inside.intersect(line.rect), rectMoreOrLessEquals(line.rect));
      }
      // One ladder (two rails, a rung or more, each twice), from 3 to 14.
      Offset at(int row, int col) =>
          Offset(col * p + p / 2, box - (row * p + p / 2));
      expect(calls.lines, isNotEmpty);
      final rail = calls.lines.first;
      final foot = at(0, 2);
      final top = at(2, 3);
      expect(
        ((rail.from + calls.lines[1].from) / 2),
        offsetMoreOrLessEquals(foot),
      );
      expect(((rail.to + calls.lines[1].to) / 2), offsetMoreOrLessEquals(top));
      // One snake, its head on 22: its tongue (a stroke), then its body
      // (a fill), before the tokens.
      expect(calls.paths[0].paint.style, PaintingStyle.stroke);
      expect(calls.paths[1].paint.style, PaintingStyle.fill);
      expect(calls.paths[1].paint.color, isSameColorAs(GameTheme.tileInk));
      expect(calls.circles.first.c, offsetMoreOrLessEquals(at(4, 1)));
      // The partner's diamond on 17, then my disc on 7.
      final drawn = _drawnTokens(
        _Calls()
          ..circles.addAll(calls.circles.skip(3))
          ..paths.addAll(calls.paths.skip(2)),
      );
      expect(drawn, hasLength(2));
      expect(
        drawn.firstWhere((t) => t.mine).centre,
        offsetMoreOrLessEquals(at(1, 3)),
      );
      expect(
        drawn.firstWhere((t) => !t.mine).centre,
        offsetMoreOrLessEquals(at(3, 3), epsilon: 1e-3),
      );
      expect(calls.order.last, 'circle');
    }
    semantics.dispose();
  });

  testWidgets('the sample paints once and repaints alone', (tester) async {
    useSurface(tester, phone);
    final tick = ValueNotifier(0);
    addTearDown(tick.dispose);
    await tester.pumpWidget(
      gameHost(
        Center(
          child: ValueListenableBuilder<int>(
            valueListenable: tick,
            builder:
                (context, value, _) => Padding(
                  padding: EdgeInsets.only(top: value.toDouble()),
                  // A new widget each build, as a parent's would be.
                  // ignore: prefer_const_constructors
                  child: SnakesSample(),
                ),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    final paint = find.descendant(
      of: find.byType(SnakesSample),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter != null,
      ),
    );
    final before = tester.widget<CustomPaint>(paint).painter!;
    tick.value = 20;
    await tester.pump();
    final after = tester.widget<CustomPaint>(paint).painter!;
    expect(after.shouldRepaint(before), isFalse);
  });
}
