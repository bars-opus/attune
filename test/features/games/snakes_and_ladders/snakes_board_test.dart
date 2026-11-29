import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_board.dart'
    as old;
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/snakes_fakes.dart';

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

  /// Every call in order, by kind.
  final order = <String>[];
  final other = <String>[];

  @override
  void drawRRect(RRect rrect, Paint paint) {
    order.add('rrect');
    rrects.add((rrect: rrect, color: paint.color));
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

bool _same(Color a, Color b) => a.toARGB32() == b.toARGB32();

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

/// The tiles in paint order, each its two fills: the shadow, then the face.
List<({RRect shadow, RRect face, Color color})> _tiles(_Calls calls) {
  final tiles = <List<({RRect rrect, Color color})>>[];
  // The tiles are the fills before anything else is drawn; the numerals'
  // plates come later.
  final leading = calls.order.takeWhile((k) => k == 'rrect').length;
  for (final shape in calls.rrects.take(leading)) {
    if (_same(shape.color, GameTheme.tileShadow)) {
      tiles.add([shape]);
    } else {
      expect(tiles, isNotEmpty);
      tiles.last.add(shape);
    }
  }
  for (final (i, each) in tiles.indexed) {
    expect(each, hasLength(2), reason: 'tile $i has exactly two fills');
  }
  return [
    for (final each in tiles)
      (shadow: each[0].rrect, face: each[1].rrect, color: each[1].color),
  ];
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
      offsetMoreOrLessEquals(const Offset(71.336, 29.46125)),
    );
    // The old board still reaches the same functions through its export.
    expect(old.snakesCellCentre(37, size), snakesCellCentre(37, size));
    expect(old.kSnakesCells, 100);
    expect(old.kSnakesPerRow, 10);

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

  testWidgets('every square is a tile painted on a canvas, and none is a '
      'widget', (tester) async {
    await _pump(tester);
    final calls = _still(tester);
    expect(calls.other, isEmpty, reason: 'no layer, clip or blur');

    final tiles = _tiles(calls);
    expect(tiles, hasLength(100));
    for (var row = 0; row < 10; row++) {
      for (var col = 0; col < 10; col++) {
        final tile = tiles[row * 10 + col];
        expect(tile.color, isSameColorAs(GameTheme.tile));
        expect(tile.face.outerRect, rectMoreOrLessEquals(_face(row, col)));
        // The shadow: down by p * 0.08, right by that * GameTile.lean.
        const dy = _small / 10 * 0.08;
        expect(
          tile.shadow.outerRect,
          rectMoreOrLessEquals(
            _face(row, col).shift(const Offset(dy * GameTile.lean, dy)),
          ),
        );
        expect(tile.face.tlRadiusX, closeTo(_small / 10 * 0.2, 1e-3));
      }
    }
    // The tiles come first, then the numerals, then the features.
    final firstNotTile = calls.order.indexWhere((k) => k != 'rrect');
    expect(firstNotTile, 200);
    // Every fill after the tiles is a numeral's plate, followed by its
    // numeral.
    for (var i = 200; i < calls.order.length; i++) {
      if (calls.order[i] == 'rrect') expect(calls.order[i + 1], 'paragraph');
    }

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

  test('under 400 wide only 1, the tens and the ends of ladders and snakes '
      'are numbered', () {
    final expected = <int>{
      1,
      for (var i = 10; i <= 100; i += 10) i,
      ...snakesV1Ladders.keys,
      ...snakesV1Ladders.values,
      ...snakesV1Snakes.keys,
      ...snakesV1Snakes.values,
    };
    expect(expected, isNotEmpty);
    expect(expected.length, lessThan(100));
    for (final side in [296.0, 351.0, 399.9]) {
      expect(snakesNumberedSquares(_v1, side), expected, reason: '$side');
    }
    for (final side in [400.0, 406.0]) {
      expect(snakesNumberedSquares(_v1, side), {
        for (var i = 1; i <= 100; i++) i,
      });
    }
    // A table of boards.
    for (final (board, numbered) in [
      (SnakesBoard.empty, {1, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100}),
      (
        const SnakesBoard(ladders: {3: 22}, snakes: {}),
        {1, 3, 10, 20, 22, 30, 40, 50, 60, 70, 80, 90, 100},
      ),
      (
        const SnakesBoard(ladders: {}, snakes: {99: 41}),
        {1, 10, 20, 30, 40, 41, 50, 60, 70, 80, 90, 99, 100},
      ),
      // A square off the board is never numbered.
      (
        const SnakesBoard(ladders: {0: 5}, snakes: {104: 7}),
        {1, 5, 7, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100},
      ),
    ]) {
      expect(snakesNumberedSquares(board, 296), numbered);
    }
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

    // A real change: its new ends are laid out, and the layer repaints.
    const other = SnakesBoard(ladders: {3: 57}, snakes: {66: 45});
    host.value = _copy(_board(tester), board: other);
    await tester.pump();
    final kept = snakesNumberedSquares(_v1, _small);
    final added = snakesNumberedSquares(other, _small).difference(kept);
    expect(added, {3, 57, 66, 45});
    expect(SnakesTileBoard.debugNumeralLayouts, numbered + added.length);
    expect(SnakesTileBoard.debugStillPaints, stillPaints + 1);
    expect(
      _still(tester).paragraphs,
      hasLength(snakesNumberedSquares(other, _small).length),
    );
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
      offsetMoreOrLessEquals(snakesFeaturePoint(at(0.6).motion, size)),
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

  testWidgets('a ladder is two rails with rungs and a snake one curve with a '
      'head', (tester) async {
    // One ladder alone, from 3 to 57: told by what is drawn.
    final host = await _pump(
      tester,
      board: const SnakesBoard(ladders: {3: 57}, snakes: {}),
    );
    final ladder = _still(tester);
    expect(ladder.other, isEmpty);
    expect(ladder.paths, isEmpty, reason: 'a ladder has no curve');
    expect(ladder.circles, isEmpty, reason: 'a ladder has no head');
    expect(ladder.lines, isNotEmpty);
    expect(ladder.lines.length.isEven, isTrue);
    final half = ladder.lines.length ~/ 2;
    final size = _boardSize(tester);
    const p = _small / 10;
    final foot = snakesCellCentre(3, size);
    final top = snakesCellCentre(57, size);
    final length = (top - foot).distance;
    final rungs = math.max(1, (length / (p * 0.5)).floor() - 1);
    expect(rungs, greaterThanOrEqualTo(1));
    // Two rails and the rungs, each drawn twice.
    expect(half, 2 + rungs);
    final unit = (top - foot) / length;
    final normal = Offset(-unit.dy, unit.dx);
    for (final (i, line) in ladder.lines.take(half).indexed) {
      final along = line.to - line.from;
      if (i < 2) {
        // A rail: parallel to the ladder, p * 0.14 to one side.
        expect(along.distance, closeTo(length, 1e-3));
        final side =
            (line.from - foot).dx * normal.dx +
            (line.from - foot).dy * normal.dy;
        expect(side.abs(), closeTo(p * 0.14, 1e-3));
      } else {
        // A rung: across it, rail to rail.
        expect(along.distance, closeTo(p * 0.28, 1e-3));
        final dot = (along.dx * unit.dx + along.dy * unit.dy).abs();
        expect(dot, closeTo(0, 1e-3));
      }
    }
    // The rungs about half a square apart.
    final gap = (ladder.lines[3].from - ladder.lines[2].from).distance;
    expect(gap, inInclusiveRange(p * 0.5, p * 0.75));

    // One snake alone, from 66 to 45.
    host.value = _copy(
      _board(tester),
      board: const SnakesBoard(ladders: {}, snakes: {66: 45}),
    );
    await tester.pump();
    final snake = _still(tester);
    expect(snake.other, isEmpty);
    expect(snake.lines, isEmpty, reason: 'a snake has no straight line');
    expect(snake.paths, hasLength(2), reason: 'one curve, drawn twice');
    expect(snake.circles, hasLength(3), reason: 'a head, its colour, an eye');
    final head = snakesCellCentre(66, size);
    for (final c in snake.circles) {
      expect(c.c, head);
    }
    expect(snake.circles[0].radius, closeTo(p * 0.17, 1e-3));
    expect(snake.circles[2].radius, closeTo(p * 0.04, 1e-3));
    // The curve runs from the head to the tail and bends away from the
    // straight line between them.
    final bounds = snake.paths.first.path.getBounds();
    final tail = snakesCellCentre(45, size);
    expect(bounds.inflate(0.01).contains(head), isTrue);
    expect(bounds.inflate(0.01).contains(tail), isTrue);
    final mid = snakesFeaturePoint(
      const SnakesFeatureMotion(
        from: 66,
        to: 45,
        progress: 0.25,
        movement: SnakesMovement.snake,
      ),
      size,
    );
    expect((mid - Offset.lerp(head, tail, 0.25)!).distance, greaterThan(2.0));
  });

  testWidgets('every stroke has a dark edge under its colour', (tester) async {
    await _pump(tester);
    final calls = _still(tester);
    const p = _small / 10;
    final edge = math.max(1.0, p * 0.035);
    final core = math.max(2.0, p * 0.09);
    final body = math.max(3.0, p * 0.13);

    // Ladders: each one's lines in the edge colour, then the same lines in
    // green, narrower by an edge on each side.
    expect(calls.lines, isNotEmpty);
    final edges = calls.lines.where(
      (l) => _same(l.paint.color, SnakesColors.edge),
    );
    final greens = calls.lines.where(
      (l) => _same(l.paint.color, SnakesColors.ladder),
    );
    expect(edges.length, greens.length);
    expect(edges.length + greens.length, calls.lines.length);
    var i = 0;
    while (i < calls.lines.length) {
      final start = i;
      while (i < calls.lines.length &&
          _same(calls.lines[i].paint.color, SnakesColors.edge)) {
        i++;
      }
      final n = i - start;
      expect(n, greaterThan(0));
      for (var k = 0; k < n; k++) {
        final dark = calls.lines[start + k];
        final green = calls.lines[start + n + k];
        expect(green.paint.color, isSameColorAs(SnakesColors.ladder));
        expect(green.from, dark.from);
        expect(green.to, dark.to);
        expect(dark.paint.strokeWidth, closeTo(core + 2 * edge, 1e-3));
        expect(green.paint.strokeWidth, closeTo(core, 1e-3));
        expect(dark.paint.strokeCap, StrokeCap.round);
      }
      i = start + 2 * n;
    }

    // Snakes: the same curve in the edge colour, wider, then red.
    expect(calls.paths, hasLength(2 * snakesV1Snakes.length));
    for (var s = 0; s < calls.paths.length; s += 2) {
      final dark = calls.paths[s];
      final red = calls.paths[s + 1];
      expect(identical(dark.path, red.path), isTrue);
      expect(dark.paint.color, isSameColorAs(SnakesColors.edge));
      expect(red.paint.color, isSameColorAs(SnakesColors.snake));
      expect(dark.paint.strokeWidth, closeTo(body + 2 * edge, 1e-3));
      expect(red.paint.strokeWidth, closeTo(body, 1e-3));
      expect(dark.paint.style, PaintingStyle.stroke);
    }
    // Each head: the edge, then red inset by an edge, then a dark eye.
    expect(calls.circles, hasLength(3 * snakesV1Snakes.length));
    for (var h = 0; h < calls.circles.length; h += 3) {
      expect(calls.circles[h].color, isSameColorAs(SnakesColors.edge));
      expect(calls.circles[h + 1].color, isSameColorAs(SnakesColors.snake));
      expect(
        calls.circles[h + 1].radius,
        closeTo(calls.circles[h].radius - edge, 1e-3),
      );
      expect(calls.circles[h + 2].color, isSameColorAs(SnakesColors.edge));
    }
    // Ladders before snakes, every ladder whole before the next.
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
            snakesFeaturePoint(motion, size),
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
      (what: 'a ladder', fg: SnakesColors.ladder, bg: GameTheme.tile, bar: 3),
      (what: 'a snake', fg: SnakesColors.snake, bg: GameTheme.tile, bar: 3),
      (what: 'an edge', fg: SnakesColors.edge, bg: GameTheme.tile, bar: 3),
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
    expect(contrast(SnakesColors.ladder, GameTheme.tile), closeTo(4.4, 0.05));
    expect(contrast(SnakesColors.snake, GameTheme.tile), closeTo(3.9, 0.05));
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
    final label = SnakesStrings.boardLabel(34, 51, 'Sam');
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
    final arrived = SnakesStrings.boardLabel(38, 51, 'Sam');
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
    expect(
      calls.rrects,
      hasLength(200 + snakesNumberedSquares(_v1, _small).length),
    );
    for (final shape in calls.rrects) {
      expect(board.intersect(shape.rrect.outerRect), shape.rrect.outerRect);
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

  testWidgets('the numerals sit at the top left of their own tiles', (
    tester,
  ) async {
    await _pump(tester);
    final calls = _still(tester);
    final numbered = snakesNumberedSquares(_v1, _small);
    expect(calls.paragraphs, hasLength(numbered.length));
    final family =
        DefaultTextStyle.of(tester.element(find.byType(SnakesTileBoard))).style;
    final face = _face(0, 0).width;
    final size = face * 0.34;
    // Every numeral on a numbered square's tile, one per tile.
    final tilesWithNumerals = <int>{};
    for (final drawn in calls.paragraphs) {
      final at = drawn.offset;
      var found = false;
      for (var row = 0; row < 10 && !found; row++) {
        for (var col = 0; col < 10 && !found; col++) {
          final tile = _face(row, col);
          if (at.dx >= tile.left &&
              at.dx < tile.left + tile.width * 0.2 &&
              at.dy > tile.top - size &&
              at.dy < tile.top + tile.width * 0.2) {
            found = true;
            tilesWithNumerals.add(_squareAt(row, col));
          }
        }
      }
      expect(found, isTrue, reason: '$at');
      // Painted without text scaling, at face * 0.34.
      expect(drawn.paragraph.height, closeTo(size, 0.5));
    }
    expect(tilesWithNumerals, numbered);

    // Placed by the digits' ink: its top at face * 0.08 below the face's.
    final probe = TextPainter(
      text: TextSpan(
        text: '1',
        style: TextStyle(
          fontFamily: family.fontFamily,
          fontSize: size,
          fontWeight: FontWeight.w700,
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
    final square1 = _face(9, 0);
    final one = calls.paragraphs.firstWhere(
      (d) =>
          (d.offset.dx - (square1.left + face * 0.10)).abs() < 1e-6 &&
          d.offset.dy > square1.top - size,
    );
    expect(
      one.offset.dy + baseline - 0.71 * size,
      closeTo(square1.top + face * 0.08, 1e-3),
    );
  });

  testWidgets('every numeral is drawn after the ladders and snakes, on its '
      'own plate, inside its own tile', (tester) async {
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
      // The plates are the fills after the tiles, in order with the numerals.
      final plates = calls.rrects.skip(200).toList();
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
        // Inside its own tile's rounded face: the plate's corners included.
        final tile = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            (ink.left / p).floor() * p + inset,
            (ink.top / p).floor() * p + inset,
            face,
            face,
          ),
          Radius.circular(p * 0.2),
        );
        final box = plate.rrect.outerRect;
        final cut = 2 * (1 - math.sqrt1_2);
        for (final corner in [
          box.topLeft + Offset(cut, cut),
          box.topRight + Offset(-cut, cut),
          box.bottomLeft + Offset(cut, -cut),
          box.bottomRight + Offset(-cut, -cut),
        ]) {
          expect(tile.contains(corner), isTrue, reason: '$corner at $side');
        }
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
            label: SnakesStrings.tokenYou,
            child: const SnakesTokenMark(mine: true),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    expect(find.semantics.byLabel(SnakesStrings.tokenYou), findsOne);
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
    final node = find.semantics.byLabel(SnakesStrings.sampleLabel);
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
      // 25 tiles, each two fills, by the face formula at a fifth of the box.
      final tiles = _tiles(calls);
      expect(tiles, hasLength(25));
      final p = box / 5;
      final inset = p * 0.04;
      final face = p - 2 * inset - p * 0.08;
      expect(
        tiles.last.face.outerRect,
        rectMoreOrLessEquals(
          Rect.fromLTWH(4 * p + inset, 4 * p + inset, face, face),
        ),
      );
      final inside = Offset.zero & size;
      for (final t in tiles) {
        expect(inside.intersect(t.shadow.outerRect), t.shadow.outerRect);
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
      // One snake, its head on 22, its curve twice.
      expect(
        calls.paths.where((x) => x.paint.style == PaintingStyle.stroke),
        hasLength(2),
      );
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
