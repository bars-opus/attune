import 'dart:ui' as ui;

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../support/en.dart';

/// The board in white tiles: its looks, how a drag becomes cells, what it
/// costs to draw, and the screen-reader path.
///
/// The looks are read from what the board's painter asks a canvas to do, so
/// a test sees the colour and the place of every face, not a widget that
/// stands for one.

const _grid = [
  'QHEARTZXCV', // HEART at row 0, columns 1 to 5
  'BNMLKJHGFD',
  'SAPOIUYTRE',
  'WQLKJHGFDS',
  'AZXCVBNMQW',
  'ERTYUIOPAS',
  'DFGHJKLZXC',
  'VBNMQWERTY',
  'UIOPASDFGH',
  'JKLZXCVBNM',
];

const _heart = [
  WordHuntCell(0, 1),
  WordHuntCell(0, 2),
  WordHuntCell(0, 3),
  WordHuntCell(0, 4),
  WordHuntCell(0, 5),
];

const _yellow = Color(0xFFFFC53D);

/// On a phone with 12 px each side, as on the hunt.
const double _side = 351;

List<WordHuntCell> _line(int row, int col, int dRow, int dCol, int n) => [
  for (var i = 0; i < n; i++) WordHuntCell(row + dRow * i, col + dCol * i),
];

/// What the board's painter asks a canvas to do.
class _Shapes implements Canvas {
  final rrects = <({RRect rrect, Color color})>[];
  final paragraphs = <Offset>[];
  final other = <String>[];

  @override
  void drawRRect(RRect rrect, Paint paint) =>
      rrects.add((rrect: rrect, color: paint.color));

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) =>
      paragraphs.add(offset);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    other.add(invocation.memberName.toString());
    return null;
  }
}

class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref);

  final said = <String>[];

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// The board, hosted so a test can hand it new values as its screen would.
class _Host {
  _Host(this.board, this.guesses);

  final ValueNotifier<WordHuntTileBoard> board;

  /// Every selection the board handed over, in order.
  final List<List<WordHuntCell>> guesses;
}

/// [style] round the board when given; a page that scrolls up and down
/// round it when [inVerticalScroll].
Widget _wrap(
  Widget board, {
  ValueNotifier<TextStyle>? style,
  bool inVerticalScroll = false,
  ValueNotifier<bool>? shown,
}) {
  var child = board;
  if (shown != null) {
    final inner = child;
    child = ValueListenableBuilder<bool>(
      valueListenable: shown,
      builder:
          (context, value, _) =>
              value ? inner : const SizedBox(width: _side, height: _side),
    );
  }
  if (style != null) {
    final inner = child;
    child = ValueListenableBuilder<TextStyle>(
      valueListenable: style,
      builder:
          (context, value, _) =>
              DefaultTextStyle.merge(style: value, child: inner),
    );
  }
  if (inVerticalScroll) {
    child = SizedBox(
      height: 600,
      child: SingleChildScrollView(
        child: Column(children: [child, const SizedBox(height: 900)]),
      ),
    );
  }
  return child;
}

Future<_Host> _pump(
  WidgetTester tester, {
  bool touch = true,
  int wordLength = 5,
  List<WordHuntCell>? word,
  String? wordText,
  bool reduceMotion = false,
  List<Override> overrides = const [],
  Map<String, Object> prefs = const {},
  Haptics? haptics,
  Size surface = phone,
  double width = _side,
  ValueNotifier<TextStyle>? style,
  bool inVerticalScroll = false,
  ValueNotifier<bool>? shown,
}) async {
  useSurface(tester, surface);
  final guesses = <List<WordHuntCell>>[];
  final notifier = ValueNotifier(
    WordHuntTileBoard(
      grid: _grid,
      wordLength: wordLength,
      onGuess: touch ? guesses.add : null,
      word: word,
      wordText: wordText,
    ),
  );
  addTearDown(notifier.dispose);
  await tester.pumpWidget(
    gameHost(
      Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _wrap(
            SizedBox(
              width: width,
              child: ValueListenableBuilder<WordHuntTileBoard>(
                valueListenable: notifier,
                builder: (context, board, _) => board,
              ),
            ),
            style: style,
            inVerticalScroll: inVerticalScroll,
            shown: shown,
          ),
        ),
      ),
      prefs: await testPrefs(prefs),
      haptics: haptics,
      reduceMotion: reduceMotion,
      overrides: overrides,
    ),
  );
  await tester.pump();
  return _Host(notifier, guesses);
}

WordHuntTileBoard _copy(
  WordHuntTileBoard b, {
  Object? onGuess = _same,
  Object? sent = _same,
  Object? missed = _same,
  int? misses,
  Object? word = _same,
  int? celebrate,
}) => WordHuntTileBoard(
  grid: b.grid,
  wordLength: b.wordLength,
  onGuess:
      identical(onGuess, _same)
          ? b.onGuess
          : onGuess as ValueChanged<List<WordHuntCell>>?,
  sent: identical(sent, _same) ? b.sent : sent as List<WordHuntCell>?,
  missed: identical(missed, _same) ? b.missed : missed as List<WordHuntCell>?,
  misses: misses ?? b.misses,
  word: identical(word, _same) ? b.word : word as List<WordHuntCell>?,
  wordText: b.wordText,
  celebrate: celebrate ?? b.celebrate,
);

const Object _same = Object();

Finder get _tiles => find.descendant(
  of: find.byType(WordHuntTileBoard),
  matching: find.byWidgetPredicate(
    (w) =>
        w is CustomPaint && w.painter != null && w.painter is! GameBurstPainter,
  ),
);

_Shapes _paint(WidgetTester tester) {
  expect(_tiles, findsOneWidget);
  final paint = tester.widget<CustomPaint>(_tiles);
  final shapes = _Shapes();
  paint.painter!.paint(shapes, tester.getSize(_tiles));
  return shapes;
}

/// Where a tile's face sits, from "The board"'s sizes.
({Rect raised, Rect pressed}) _place(int row, int col, {double side = _side}) {
  final p = side / 10;
  final inset = p * 0.04;
  final dy = p * 0.08;
  final dx = dy * GameTile.lean;
  final face = p - 2 * inset - dy;
  final raised = Rect.fromLTWH(col * p + inset, row * p + inset, face, face);
  return (raised: raised, pressed: raised.shift(Offset(dx, dy)));
}

/// The tile at [row], [col], row by row: its shadow, then its face; a
/// word's tile then its green, inset on the white face. [color] is what
/// shows at the face's centre (the green on a word's tile), [edge] the
/// face's own colour, [inner] the inset green.
({RRect shadow, RRect face, Color color, Color edge, RRect? inner}) _tile(
  _Shapes shapes,
  int row,
  int col,
) {
  // Each tile begins with its shadow, the one fill in the shadow's colour
  // (compared as 8-bit channels: a paint keeps its colour in floats).
  final tiles = <List<({RRect rrect, Color color})>>[];
  for (final shape in shapes.rrects) {
    if (shape.color.toARGB32() == GameTheme.tileShadow.toARGB32()) {
      tiles.add([shape]);
    } else {
      expect(tiles, isNotEmpty);
      tiles.last.add(shape);
    }
  }
  expect(tiles, hasLength(100));
  // Two fills on every tile, a third only on a word's: its green.
  for (final (i, each) in tiles.indexed) {
    final wordTile =
        each.last.color.toARGB32() == GameColors.wordHunt.toARGB32();
    expect(each, hasLength(wordTile ? 3 : 2), reason: 'tile $i');
  }
  final tile = tiles[row * 10 + col];
  return (
    shadow: tile[0].rrect,
    face: tile[1].rrect,
    color: tile.last.color,
    edge: tile[1].color,
    inner: tile.length == 3 ? tile[2].rrect : null,
  );
}

Color _faceOf(WidgetTester tester, WordHuntCell cell) =>
    _tile(_paint(tester), cell.row, cell.col).color;

Offset _centre(WidgetTester tester, int row, int col) {
  final origin = tester.getTopLeft(find.byType(WordHuntTileBoard));
  const p = _side / 10;
  return origin + Offset((col + 0.5) * p, (row + 0.5) * p);
}

/// A finger put down on the first cell and moved through each of [path]'s
/// centres in [steps] moves each. Left down unless [release].
Future<TestGesture> _drag(
  WidgetTester tester,
  List<WordHuntCell> path, {
  int steps = 4,
  bool release = true,
}) async {
  expect(path, isNotEmpty);
  var at = _centre(tester, path.first.row, path.first.col);
  final gesture = await tester.startGesture(at);
  await tester.pump();
  for (final cell in path.skip(1)) {
    final to = _centre(tester, cell.row, cell.col);
    for (var s = 1; s <= steps; s++) {
      await gesture.moveTo(Offset.lerp(at, to, s / steps)!);
      await tester.pump();
    }
    at = to;
  }
  if (release) {
    await gesture.up();
    await tester.pump();
  }
  return gesture;
}

/// What the screen announced to a screen reader.
List<String> _announcements(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  final said = <String>[];
  messenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (message) async {
      final event = message as Map<Object?, Object?>;
      if (event['type'] == 'announce') {
        said.add((event['data'] as Map<Object?, Object?>)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return said;
}

final _cellLabel = RegExp(r'^[A-Z], row \d+, column \d+$');

SemanticsFinder get _cellNodes =>
    find.semantics.byPredicate((n) => _cellLabel.hasMatch(n.label));

SemanticsFinder _cellNode(WordHuntCell cell) {
  final label = WordHuntStrings.cellLabel(en, 
    _grid[cell.row][cell.col],
    cell.row + 1,
    cell.col + 1,
  );
  return find.semantics.byPredicate((n) => n.label == label);
}

void main() {
  setUp(() => WordHuntTileBoard.debugLetterLayouts = 0);

  test('the look of a tile: the word, then the selection, then a miss', () {
    const cell = WordHuntCell(3, 3);
    const elsewhere = [WordHuntCell(9, 9)];
    const here = [cell];

    expect(wordHuntTileLook(cell), WordHuntTileLook.plain);
    expect(
      wordHuntTileLook(
        cell,
        dragging: elsewhere,
        sent: elsewhere,
        missed: elsewhere,
        word: elsewhere,
      ),
      WordHuntTileLook.plain,
    );
    expect(wordHuntTileLook(cell, missed: here), WordHuntTileLook.missed);
    expect(wordHuntTileLook(cell, dragging: here), WordHuntTileLook.selected);
    expect(wordHuntTileLook(cell, sent: here), WordHuntTileLook.selected);
    expect(
      wordHuntTileLook(cell, dragging: here, missed: here),
      WordHuntTileLook.selected,
    );
    expect(
      wordHuntTileLook(cell, sent: here, missed: here),
      WordHuntTileLook.selected,
    );
    expect(
      wordHuntTileLook(
        cell,
        dragging: here,
        sent: here,
        missed: here,
        word: here,
      ),
      WordHuntTileLook.word,
    );
    expect(wordHuntTileLook(cell, word: here), WordHuntTileLook.word);
  });

  test('the ink is readable on every face', () {
    // The board's own faces, every look.
    expect(WordHuntTileLook.values, hasLength(4));
    for (final look in WordHuntTileLook.values) {
      expect(
        contrast(GameTheme.tileInk, wordHuntTileFace(look)),
        greaterThanOrEqualTo(4.5),
        reason: look.name,
      );
    }
    // And they are the plan's colours.
    expect(wordHuntTileFace(WordHuntTileLook.plain), GameTheme.tile);
    expect(wordHuntTileFace(WordHuntTileLook.selected), _yellow);
    expect(wordHuntTileFace(WordHuntTileLook.missed), GameTheme.mutedOnGround);
    expect(wordHuntTileFace(WordHuntTileLook.word), GameColors.wordHunt);
  });

  testWidgets('the word\'s tile against the backdrop at row 0 is at least '
      '3:1', (tester) async {
    // HEART lies in row 0, where the backdrop is the header's green at its
    // lightest: the worst case for anything white on it.
    await _pump(tester, touch: false, word: _heart, wordText: 'HEART');
    final shapes = _paint(tester);
    // Fills and letters only: no layer, clip or other call, a found tile
    // included.
    expect(shapes.paragraphs, isNotEmpty);
    expect(shapes.other, isEmpty);
    final backdrop = wordHuntTheme.backdrop.colors.first;
    expect(backdrop, isSameColorAs(GameColors.wordHunt));
    const p = _side / 10;
    for (final cell in _heart) {
      final tile = _tile(shapes, cell.row, cell.col);
      // Its edge, which meets the backdrop, holds 3:1 against it.
      expect(
        contrast(tile.edge, backdrop),
        greaterThanOrEqualTo(3),
        reason: '$cell',
      );
      expect(tile.edge, isSameColorAs(GameTheme.tile));
      // The green is kept, inset by pitch * 0.07 on each side.
      expect(tile.color, isSameColorAs(GameColors.wordHunt));
      expect(tile.inner, isNotNull);
      expect(
        tile.inner!.outerRect,
        rectMoreOrLessEquals(
          _place(cell.row, cell.col).raised.deflate(p * 0.07),
        ),
      );
      // And the ink still sits on the green.
      expect(
        contrast(GameTheme.tileInk, tile.color),
        greaterThanOrEqualTo(4.5),
      );
    }
    // The control: a tile that is not the word has no inset.
    expect(_tile(shapes, 0, 0).inner, isNull);
    expect(_tile(shapes, 0, 0).color, isSameColorAs(GameTheme.tile));
  });

  testWidgets('a horizontal drag hands over the cells it crossed', (
    tester,
  ) async {
    final host = await _pump(tester);

    await _drag(tester, _heart);

    expect(host.guesses, [_heart]);
  });

  testWidgets('a drag shorter than the word is handed over as it is: the '
      'screen, not the board, judges its length', (tester) async {
    final host = await _pump(tester);

    await _drag(tester, _line(4, 2, 0, 1, 2));

    expect(host.guesses, [_line(4, 2, 0, 1, 2)]);
  });

  testWidgets('a crooked drag is handed over as a straight line', (
    tester,
  ) async {
    final host = await _pump(tester);

    // East for two cells, which locks the line; a wobble down a row; back.
    await _drag(tester, const [
      WordHuntCell(4, 2),
      WordHuntCell(4, 3),
      WordHuntCell(4, 4),
      WordHuntCell(5, 5),
      WordHuntCell(4, 6),
    ]);

    expect(host.guesses, [_line(4, 2, 0, 1, 5)]);
  });

  testWidgets('a diagonal drag makes a diagonal path', (tester) async {
    final host = await _pump(tester);

    await _drag(tester, _line(1, 1, 1, 1, 5));

    expect(host.guesses, [_line(1, 1, 1, 1, 5)]);
  });

  testWidgets('a drag longer than the word stops at the word\'s length', (
    tester,
  ) async {
    final host = await _pump(tester);

    await _drag(tester, _line(3, 0, 0, 1, 9));

    expect(host.guesses, [_line(3, 0, 0, 1, 5)]);
  });

  testWidgets('a drag past the edge holds the edge', (tester) async {
    final host = await _pump(tester);
    final gesture = await _drag(tester, _line(6, 6, 0, 1, 4), release: false);
    // Well past the right edge, on the same row.
    await gesture.moveTo(_centre(tester, 6, 9) + const Offset(60, 0));
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(host.guesses, [_line(6, 6, 0, 1, 4)]);
  });

  testWidgets('a single tap and release is not a guess', (tester) async {
    final host = await _pump(tester);

    await tester.tapAt(_centre(tester, 2, 2));
    await tester.pump();
    // A touch that moves within its own cell is a tap too.
    await _drag(tester, const [WordHuntCell(2, 2), WordHuntCell(2, 2)]);

    expect(host.guesses, isEmpty);
    expect(
      _faceOf(tester, const WordHuntCell(2, 2)),
      isSameColorAs(GameTheme.tile),
    );
    // The control: a drag of two cells from the same place is one.
    await _drag(tester, _line(2, 2, 0, 1, 2));
    expect(host.guesses, [_line(2, 2, 0, 1, 2)]);
  });

  testWidgets('with no onGuess the board ignores drags', (tester) async {
    final host = await _pump(tester, touch: false);

    final gesture = await _drag(tester, _heart, release: false);
    expect(_faceOf(tester, _heart[2]), isSameColorAs(GameTheme.tile));
    await gesture.up();
    await tester.pump();
    expect(host.guesses, isEmpty);
    expect(
      find.descendant(
        of: find.byType(WordHuntTileBoard),
        matching: find.byType(GestureDetector),
      ),
      findsNothing,
    );

    // The control: with one, the same drag is handed over.
    host.board.value = _copy(host.board.value, onGuess: host.guesses.add);
    await tester.pump();
    await _drag(tester, _heart);
    expect(host.guesses, [_heart]);
  });

  testWidgets('a drag in progress is drawn selected: yellow, and sitting on '
      'its shadow', (tester) async {
    await _pump(tester);
    final gesture = await _drag(tester, _line(2, 2, 1, 1, 3), release: false);

    final shapes = _paint(tester);
    // Every call is a rounded rectangle or a letter: no layer, clip or blur.
    expect(shapes.other, isEmpty);
    expect(shapes.paragraphs, hasLength(100));

    final crossed = _tile(shapes, 3, 3);
    expect(crossed.color, isSameColorAs(_yellow));
    expect(crossed.face.outerRect, rectMoreOrLessEquals(_place(3, 3).pressed));
    // Its shadow is under it, so none is seen.
    expect(
      crossed.shadow.outerRect,
      rectMoreOrLessEquals(crossed.face.outerRect),
    );

    final neighbour = _tile(shapes, 3, 4);
    expect(neighbour.color, isSameColorAs(GameTheme.tile));
    expect(neighbour.face.outerRect, rectMoreOrLessEquals(_place(3, 4).raised));
    expect(
      neighbour.shadow.outerRect,
      rectMoreOrLessEquals(_place(3, 4).pressed),
    );
    expect(
      shapes.rrects[(3 * 10 + 4) * 2].color,
      isSameColorAs(GameTheme.tileShadow),
    );

    // A lone first cell is drawn selected too.
    await gesture.up();
    await tester.pump();
    final lone = await tester.startGesture(_centre(tester, 7, 7));
    await tester.pump();
    expect(_faceOf(tester, const WordHuntCell(7, 7)), isSameColorAs(_yellow));
    await lone.up();
    await tester.pump();
    expect(
      _faceOf(tester, const WordHuntCell(7, 7)),
      isSameColorAs(GameTheme.tile),
    );
  });

  testWidgets('the guess handed back as sent stays drawn selected', (
    tester,
  ) async {
    final host = await _pump(tester);
    await _drag(tester, _heart);
    expect(host.guesses, [_heart]);
    // The control: released and not handed back, it is plain again.
    expect(_faceOf(tester, _heart[2]), isSameColorAs(GameTheme.tile));

    host.board.value = _copy(host.board.value, sent: host.guesses.single);
    await tester.pump();

    final shapes = _paint(tester);
    for (final cell in _heart) {
      final tile = _tile(shapes, cell.row, cell.col);
      expect(tile.color, isSameColorAs(_yellow));
      expect(
        tile.face.outerRect,
        rectMoreOrLessEquals(_place(cell.row, cell.col).pressed),
      );
    }
    expect(_tile(shapes, 0, 6).color, isSameColorAs(GameTheme.tile));
  });

  testWidgets('a miss is marked grey for 700 ms and then plain, with motion', (
    tester,
  ) async {
    final said = _announcements(tester);
    final host = await _pump(tester);
    final miss = _line(5, 1, 0, 1, 5);

    host.board.value = _copy(host.board.value, missed: miss, misses: 1);
    await tester.pump();
    for (final cell in miss) {
      expect(_faceOf(tester, cell), isSameColorAs(GameTheme.mutedOnGround));
    }
    expect(
      _faceOf(tester, const WordHuntCell(5, 6)),
      isSameColorAs(GameTheme.tile),
    );
    expect(said, [WordHuntStrings.missAnnounced(en)]);

    await tester.pump(const Duration(milliseconds: 699));
    expect(_faceOf(tester, miss.first), isSameColorAs(GameTheme.mutedOnGround));

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(GameMotion.settle);
    await tester.pump();
    for (final cell in miss) {
      expect(_faceOf(tester, cell), isSameColorAs(GameTheme.tile));
    }
    // The fade's ticker starts on the frame after the hold ends: one more
    // frame of margin, and then nothing is left to draw.
    await tester.pump(GameMotion.settle);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a miss still shows under reduce motion', (tester) async {
    final host = await _pump(tester, reduceMotion: true);
    final miss = _line(5, 1, 1, 1, 4);
    // The control: before misses moved, white.
    host.board.value = _copy(host.board.value, missed: miss);
    await tester.pump();
    expect(_faceOf(tester, miss.first), isSameColorAs(GameTheme.tile));

    host.board.value = _copy(host.board.value, misses: 1);
    await tester.pump();
    expect(_faceOf(tester, miss.first), isSameColorAs(GameTheme.mutedOnGround));

    await tester.pump(const Duration(milliseconds: 699));
    expect(_faceOf(tester, miss.last), isSameColorAs(GameTheme.mutedOnGround));

    await tester.pump(const Duration(milliseconds: 1));
    for (final cell in miss) {
      expect(_faceOf(tester, cell), isSameColorAs(GameTheme.tile));
    }
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  group('the shake and the wave (owner 2026-12-14)', () {
    double left(_Shapes shapes, int row, int col) =>
        _tile(shapes, row, col).face.outerRect.left -
        _place(row, col).raised.left;
    double lift(_Shapes shapes, int row, int col) =>
        _place(row, col).raised.top - _tile(shapes, row, col).face.outerRect.top;

    testWidgets('a miss shakes its head: the shake travels down the dragged '
        'word, damped, and comes to rest', (tester) async {
      final host = await _pump(tester);
      final miss = _line(5, 1, 0, 1, 5);

      host.board.value = _copy(host.board.value, missed: miss, misses: 1);
      await tester.pump();
      // At its start, every tile is in place.
      expect(left(_paint(tester), 5, 1).abs(), lessThan(0.01));

      await tester.pump(const Duration(milliseconds: 70));
      final mid = _paint(tester);
      // The first letter dragged is already swaying...
      expect(left(mid, 5, 1).abs(), greaterThan(0.5));
      // ...the shake has not reached the last yet...
      expect(left(mid, 5, 5).abs(), lessThan(0.01));
      // ...a tile not in the guess never moves, and nothing moves up.
      expect(left(mid, 5, 6).abs(), lessThan(0.001));
      expect(lift(mid, 5, 1).abs(), lessThan(0.001));

      // Done: back exactly in place while the grey still shows.
      await tester.pump(const Duration(milliseconds: 360));
      final done = _paint(tester);
      for (final cell in miss) {
        expect(left(done, cell.row, cell.col).abs(), lessThan(0.01));
      }
      expect(_faceOf(tester, miss.first), isSameColorAs(GameTheme.mutedOnGround));
    });

    testWidgets('under reduce motion a miss goes grey without moving', (
      tester,
    ) async {
      final host = await _pump(tester, reduceMotion: true);
      final miss = _line(5, 1, 0, 1, 5);
      host.board.value = _copy(host.board.value, missed: miss, misses: 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      expect(left(_paint(tester), 5, 1).abs(), lessThan(0.001));
      expect(_faceOf(tester, miss.first), isSameColorAs(GameTheme.mutedOnGround));
    });

    testWidgets('the found word hops along its letters as the green lands', (
      tester,
    ) async {
      final host = await _pump(tester);

      host.board.value = _copy(host.board.value, word: _heart, celebrate: 1);
      await tester.pump();
      expect(lift(_paint(tester), 0, 1).abs(), lessThan(0.01));

      await tester.pump(const Duration(milliseconds: 160));
      final mid = _paint(tester);
      // The first letter is up in its hop; the wave has not reached the
      // last; the rest of the board is still.
      expect(lift(mid, 0, 1), greaterThan(1));
      expect(lift(mid, 0, 5).abs(), lessThan(0.01));
      expect(lift(mid, 1, 1).abs(), lessThan(0.001));
      expect(left(mid, 0, 1).abs(), lessThan(0.001));

      await tester.pump(const Duration(milliseconds: 180));
      final late_ = _paint(tester);
      // The first has landed; the last is up now.
      expect(lift(late_, 0, 1).abs(), lessThan(0.01));
      expect(lift(late_, 0, 5), greaterThan(1));

      await tester.pump(const Duration(milliseconds: 260));
      final done = _paint(tester);
      for (final cell in _heart) {
        expect(lift(done, cell.row, cell.col).abs(), lessThan(0.01));
      }
      // Idle once the hop and the burst are over.
      await tester.pump(GameMotion.burst);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a miss is heard and felt: the wrong sound as the shake '
        'starts, a second beat on its return swing', (tester) async {
      late _RecordingFeedback feedback;
      final host = await _pump(
        tester,
        overrides: [
          gameFeedbackProvider.overrideWith(
            (ref) => feedback = _RecordingFeedback(ref),
          ),
        ],
      );
      host.board.value = _copy(
        host.board.value,
        missed: _line(5, 1, 0, 1, 5),
        misses: 1,
      );
      await tester.pump();
      expect(feedback.said, ['wrong']);
      await tester.pump(const Duration(milliseconds: 120));
      expect(feedback.said, ['wrong']);
      await tester.pump(const Duration(milliseconds: 100));
      expect(feedback.said, ['wrong', 'tick']);
      await tester.pump(GameMotion.burst);
      expect(feedback.said, ['wrong', 'tick']);
    });

    testWidgets('under reduce motion a miss is still heard and felt, once', (
      tester,
    ) async {
      late _RecordingFeedback feedback;
      final host = await _pump(
        tester,
        reduceMotion: true,
        overrides: [
          gameFeedbackProvider.overrideWith(
            (ref) => feedback = _RecordingFeedback(ref),
          ),
        ],
      );
      host.board.value = _copy(
        host.board.value,
        missed: _line(5, 1, 0, 1, 5),
        misses: 1,
      );
      await tester.pump();
      await tester.pump(GameMotion.burst);
      expect(feedback.said, ['wrong']);
    });

    testWidgets('the found word ripples under the finger: a tick as each '
        'letter after the first hops', (tester) async {
      _RecordingFeedback? feedback;
      final host = await _pump(
        tester,
        overrides: [
          gameFeedbackProvider.overrideWith(
            (ref) => feedback = _RecordingFeedback(ref),
          ),
        ],
      );
      host.board.value = _copy(host.board.value, word: _heart, celebrate: 1);
      await tester.pump();
      // The first letter's beat is the screen's found sound.
      expect(feedback?.said ?? const <String>[], isEmpty);
      await tester.pump(const Duration(milliseconds: 50));
      expect(feedback!.said, ['tick']);
      await tester.pump(const Duration(milliseconds: 150));
      expect(feedback!.said, ['tick', 'tick', 'tick', 'tick']);
      await tester.pump(GameMotion.burst);
      expect(feedback!.said, ['tick', 'tick', 'tick', 'tick']);
    });

    testWidgets('under reduce motion the found word does not ripple', (
      tester,
    ) async {
      _RecordingFeedback? feedback;
      final host = await _pump(
        tester,
        reduceMotion: true,
        overrides: [
          gameFeedbackProvider.overrideWith(
            (ref) => feedback = _RecordingFeedback(ref),
          ),
        ],
      );
      host.board.value = _copy(host.board.value, word: _heart, celebrate: 1);
      await tester.pump();
      await tester.pump(GameMotion.burst);
      // Nothing fired means nothing built it.
      expect(feedback?.said ?? const <String>[], isEmpty);
    });

    testWidgets('under reduce motion the word simply lands', (tester) async {
      final host = await _pump(tester, reduceMotion: true);
      host.board.value = _copy(host.board.value, word: _heart, celebrate: 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(lift(_paint(tester), 0, 1).abs(), lessThan(0.001));
      expect(_faceOf(tester, _heart.first), isSameColorAs(GameColors.wordHunt));
    });
  });

  testWidgets('the same cells missed twice are marked twice', (tester) async {
    final host = await _pump(tester);
    final miss = _line(8, 0, 0, 1, 5);

    for (var n = 1; n <= 2; n++) {
      host.board.value = _copy(host.board.value, missed: miss, misses: n);
      await tester.pump();
      expect(
        _faceOf(tester, miss.first),
        isSameColorAs(GameTheme.mutedOnGround),
        reason: 'miss $n',
      );
      await tester.pump(WordHuntTiming.missShown);
      await tester.pump(GameMotion.settle);
      await tester.pump();
      expect(_faceOf(tester, miss.first), isSameColorAs(GameTheme.tile));
    }
  });

  testWidgets('the word is drawn green, and the burst plays once when asked', (
    tester,
  ) async {
    final host = await _pump(tester);

    host.board.value = _copy(host.board.value, word: _heart);
    await tester.pump();
    final shapes = _paint(tester);
    for (final cell in _heart) {
      final tile = _tile(shapes, cell.row, cell.col);
      expect(tile.color, isSameColorAs(GameColors.wordHunt));
      expect(
        tile.face.outerRect,
        rectMoreOrLessEquals(_place(cell.row, cell.col).raised),
      );
    }
    expect(_tile(shapes, 0, 0).color, isSameColorAs(GameTheme.tile));
    // Green at once, and nothing moving until asked.
    expect(tester.binding.hasScheduledFrame, isFalse);

    host.board.value = _copy(host.board.value, celebrate: 1);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);
    final burst = tester.widget<GameBurst>(find.byType(GameBurst));
    expect(burst.color, isSameColorAs(_yellow));
    expect(burst.size, closeTo(_side / 10 * 4, 0.001));
    // Centred between the word's first and last cell.
    final mid =
        Rect.fromPoints(
          _place(0, 1).raised.center,
          _place(0, 5).raised.center,
        ).center;
    final origin = tester.getTopLeft(find.byType(WordHuntTileBoard));
    expect(
      tester.getCenter(find.byType(GameBurst)) - origin,
      offsetMoreOrLessEquals(mid),
    );

    // Its ticker starts on a later frame than the one that asked: two
    // bursts' time is past its end whichever frame that was.
    await tester.pump(GameMotion.burst);
    await tester.pump(GameMotion.burst);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(_faceOf(tester, _heart.first), isSameColorAs(GameColors.wordHunt));
  });

  testWidgets('under reduce motion a find moves nothing', (tester) async {
    final host = await _pump(tester, reduceMotion: true);

    host.board.value = _copy(host.board.value, word: _heart, celebrate: 1);
    await tester.pump();

    expect(_faceOf(tester, _heart.last), isSameColorAs(GameColors.wordHunt));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a selection begins with a tap sound; each further letter is a '
      'tick, once', (tester) async {
    late _RecordingFeedback feedback;
    await _pump(
      tester,
      overrides: [
        gameFeedbackProvider.overrideWith(
          (ref) => feedback = _RecordingFeedback(ref),
        ),
      ],
    );

    final gesture = await tester.startGesture(_centre(tester, 2, 0));
    await tester.pump();
    expect(feedback.said, ['tap']);

    // Four more cells, eight moves to each.
    var at = _centre(tester, 2, 0);
    var moves = 0;
    for (var col = 1; col <= 4; col++) {
      final to = _centre(tester, 2, col);
      for (var s = 1; s <= 8; s++) {
        await gesture.moveTo(Offset.lerp(at, to, s / 8)!);
        await tester.pump();
        moves++;
      }
      at = to;
    }
    // Back a letter: a letter left is not a letter crossed.
    await gesture.moveTo(_centre(tester, 2, 3));
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(moves, 32);
    expect(feedback.said, ['tap', 'tick', 'tick', 'tick', 'tick']);
  });

  testWidgets('with Vibration off nothing ticks', (tester) async {
    final off = FakeHaptics();
    await _pump(
      tester,
      prefs: {GamePrefsNotifier.hapticsKey: false},
      haptics: off,
    );
    await _drag(tester, _line(2, 0, 0, 1, 5));
    expect(off.selectionCount + off.lightCount + off.mediumCount, 0);
  });

  testWidgets('with Vibration on the same drag ticks (the control)', (
    tester,
  ) async {
    final on = FakeHaptics();
    await _pump(tester, haptics: on);
    await _drag(tester, _line(2, 0, 0, 1, 5));
    // The tap that began it, and a tick for each of four more letters.
    expect(on.selectionCount, 5);
  });

  testWidgets('the letters are laid out once per size, not once per paint', (
    tester,
  ) async {
    await _pump(tester);
    final distinct = _grid.join().split('').toSet().length;

    final first = WordHuntTileBoard.debugLetterLayouts;
    expect(first, greaterThan(0));
    expect(first, lessThanOrEqualTo(distinct));

    final gesture = await _drag(tester, _line(1, 1, 1, 1, 5), release: false);
    // The drag repainted: its path is drawn.
    expect(_faceOf(tester, const WordHuntCell(5, 5)), isSameColorAs(_yellow));
    await gesture.up();
    await tester.pump();
    expect(WordHuntTileBoard.debugLetterLayouts, first);
  });

  testWidgets('every cell is a node with its letter, row and column, and can '
      'be tapped by a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    final host = await _pump(tester);

    final nodes = _cellNodes.evaluate().toList();
    expect(nodes, hasLength(100));
    for (final node in nodes) {
      expect(node.hasFlag(SemanticsFlag.isButton), isTrue, reason: node.label);
      expect(node.hint, WordHuntStrings.firstLetterHint(en), reason: node.label);
      expect(node.hasFlag(SemanticsFlag.isSelected), isFalse);
    }
    expect(find.semantics.byLabel(WordHuntStrings.gridLabel(en)), findsOne);
    // No widget per cell: the board draws them, under its one container.
    expect(
      find.descendant(
        of: find.byType(WordHuntTileBoard),
        matching: find.byType(Semantics),
      ),
      findsOneWidget,
    );

    tester.semantics.tap(_cellNode(_heart.first));
    await tester.pump();
    final first = _cellNode(_heart.first).evaluate().single;
    expect(first.hasFlag(SemanticsFlag.isSelected), isTrue);
    expect(
      _cellNode(_heart.last).evaluate().single.hint,
      WordHuntStrings.lastLetterHint(en),
    );
    expect(_faceOf(tester, _heart.first), isSameColorAs(_yellow));
    expect(host.guesses, isEmpty);

    tester.semantics.tap(_cellNode(_heart.last));
    await tester.pump();
    expect(host.guesses, [_heart]);
    expect(
      _cellNode(_heart.first).evaluate().single.hint,
      WordHuntStrings.firstLetterHint(en),
    );
    semantics.dispose();
  });

  for (final (what, last) in [
    ('off every line from the first', const WordHuntCell(1, 4)),
    ('further than the word is long', const WordHuntCell(0, 8)),
  ]) {
    testWidgets('a last letter $what hands nothing over: the first stays '
        'marked and the last-letter hint is said', (tester) async {
      final semantics = tester.ensureSemantics();
      final said = _announcements(tester);
      final host = await _pump(tester);
      const first = WordHuntCell(0, 1);

      tester.semantics.tap(_cellNode(first));
      await tester.pump();
      expect(
        _cellNode(first).evaluate().single.hasFlag(SemanticsFlag.isSelected),
        isTrue,
      );

      tester.semantics.tap(_cellNode(last));
      await tester.pump();
      expect(host.guesses, isEmpty);
      expect(
        _cellNode(first).evaluate().single.hasFlag(SemanticsFlag.isSelected),
        isTrue,
      );
      expect(
        _cellNode(last).evaluate().single.hint,
        WordHuntStrings.lastLetterHint(en),
      );
      expect(_faceOf(tester, first), isSameColorAs(_yellow));
      expect(_faceOf(tester, last), isSameColorAs(GameTheme.tile));
      expect(said, [WordHuntStrings.lastLetterHint(en)]);

      // The control: a last letter on the line, within the word's length,
      // hands its cells over.
      tester.semantics.tap(_cellNode(_heart.last));
      await tester.pump();
      expect(host.guesses, [_heart]);
      expect(
        _cellNode(first).evaluate().single.hasFlag(SemanticsFlag.isSelected),
        isFalse,
      );
      semantics.dispose();
    });
  }

  testWidgets('tapping the first letter again clears it', (tester) async {
    final semantics = tester.ensureSemantics();
    final host = await _pump(tester);
    const cell = WordHuntCell(4, 4);

    tester.semantics.tap(_cellNode(cell));
    await tester.pump();
    expect(
      _cellNode(cell).evaluate().single.hasFlag(SemanticsFlag.isSelected),
      isTrue,
    );
    expect(_faceOf(tester, cell), isSameColorAs(_yellow));

    tester.semantics.tap(_cellNode(cell));
    await tester.pump();
    final node = _cellNode(cell).evaluate().single;
    expect(node.hasFlag(SemanticsFlag.isSelected), isFalse);
    expect(node.hint, WordHuntStrings.firstLetterHint(en));
    expect(_faceOf(tester, cell), isSameColorAs(GameTheme.tile));
    expect(host.guesses, isEmpty);
    semantics.dispose();
  });

  testWidgets('the board that takes no touch is one node that says where the '
      'word was', (tester) async {
    final semantics = tester.ensureSemantics();
    final host = await _pump(
      tester,
      touch: false,
      word: _heart,
      wordText: 'HEART',
    );

    final label = WordHuntStrings.placementLabel(en, 'HEART', _heart);
    expect(
      label,
      'The word was HEART, from row 1, column 2 to row 1, column 6.',
    );
    expect(find.semantics.byLabel(label), findsOne);
    expect(_cellNodes, findsNothing);

    // Without the word, it is the grid.
    host.board.value = _copy(host.board.value, word: null);
    await tester.pump();
    expect(find.semantics.byLabel(WordHuntStrings.gridLabel(en)), findsOne);
    expect(_cellNodes, findsNothing);

    // The control: taking touch, it is a hundred cells.
    host.board.value = _copy(host.board.value, onGuess: host.guesses.add);
    await tester.pump();
    expect(_cellNodes, findsExactly(100));
    semantics.dispose();
  });

  testWidgets('at 296 wide the board is whole and square', (tester) async {
    await _pump(tester, surface: const Size(320, 568), width: 296);
    expect(tester.takeException(), isNull);

    final rect = tester.getRect(find.byType(WordHuntTileBoard));
    expect(rect.size, const Size(296, 296));
    expect(rect.right, lessThanOrEqualTo(320));
    expect(rect.bottom, lessThanOrEqualTo(568));

    final shapes = _paint(tester);
    expect(shapes.rrects, hasLength(200));
    final board = Offset.zero & const Size(296, 296);
    for (final shape in shapes.rrects) {
      expect(board.intersect(shape.rrect.outerRect), shape.rrect.outerRect);
    }
    // Ten whole faces across, each where "The board" puts it.
    for (var col = 0; col < 10; col++) {
      final face = _tile(shapes, 4, col).face.outerRect;
      expect(face, rectMoreOrLessEquals(_place(4, col, side: 296).raised));
      expect(face.width, closeTo(24.864, 0.01));
    }
  });

  testWidgets('the sample is still, and says what it shows', (tester) async {
    final semantics = tester.ensureSemantics();
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(const Center(child: WordHuntSample()), prefs: await testPrefs()),
    );
    await tester.pump();

    expect(tester.getSize(find.byType(WordHuntSample)), const Size(168, 168));
    expect(find.semantics.byLabel(WordHuntStrings.sampleLabel(en)), findsOne);
    expect(_cellNodes, findsNothing);
    expect(
      find.descendant(
        of: find.byType(WordHuntSample),
        matching: find.byType(GestureDetector),
      ),
      findsNothing,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(WordHuntSample),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      ),
    );
    final shapes = _Shapes();
    paint.painter!.paint(shapes, const Size(168, 168));
    expect(shapes.other, isEmpty);
    expect(shapes.rrects, hasLength(32));
    expect(shapes.paragraphs, hasLength(16));
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 4; col++) {
        expect(
          shapes.rrects[(row * 4 + col) * 2 + 1].color,
          isSameColorAs(row == col ? _yellow : GameTheme.tile),
          reason: '($row,$col)',
        );
      }
    }
    semantics.dispose();
  });
  group('fix round 1', () {
    Future<bool> playsWhen(
      WidgetTester tester, {
      required bool lockedBefore,
      required bool lockedInTheSameBuild,
    }) async {
      final host = await _pump(tester, touch: !lockedBefore);
      host.board.value = _copy(
        host.board.value,
        word: _heart,
        onGuess: lockedBefore ? null : host.guesses.add,
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);

      host.board.value = _copy(
        host.board.value,
        celebrate: 1,
        onGuess: lockedBefore || lockedInTheSameBuild ? null : host.guesses.add,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      return tester.hasRunningAnimations;
    }

    testWidgets('the burst plays when the board is locked in the same build', (
      tester,
    ) async {
      expect(
        await playsWhen(
          tester,
          lockedBefore: false,
          lockedInTheSameBuild: true,
        ),
        isTrue,
      );
      // The find's tiles are green, and the board takes no more touch.
      expect(_faceOf(tester, _heart.first), isSameColorAs(GameColors.wordHunt));
      expect(_cellNodes, findsNothing);
    });

    testWidgets('the burst plays on a live board (control)', (tester) async {
      expect(
        await playsWhen(
          tester,
          lockedBefore: false,
          lockedInTheSameBuild: false,
        ),
        isTrue,
      );
    });

    testWidgets('the burst plays on a board already locked (control)', (
      tester,
    ) async {
      expect(
        await playsWhen(tester, lockedBefore: true, lockedInTheSameBuild: true),
        isTrue,
      );
    });

    testWidgets('a touch the system cancels is dropped, not handed over', (
      tester,
    ) async {
      final host = await _pump(tester);
      final four = _line(6, 1, 0, 1, 4);

      final gesture = await _drag(tester, four, release: false);
      for (final cell in four) {
        expect(_faceOf(tester, cell), isSameColorAs(_yellow));
      }
      await gesture.cancel();
      await tester.pump();

      expect(host.guesses, isEmpty);
      for (final cell in four) {
        expect(_faceOf(tester, cell), isSameColorAs(GameTheme.tile));
      }

      // The control: the same drag lifted normally hands the four.
      await _drag(tester, four);
      expect(host.guesses, [four]);
    });

    testWidgets('a second finger does not take the selection over', (
      tester,
    ) async {
      final host = await _pump(tester);
      final three = _line(4, 2, 0, 1, 3);

      final first = await _drag(tester, three, release: false);
      // A second finger lands elsewhere and moves along a row.
      final second = await tester.startGesture(
        _centre(tester, 8, 8),
        pointer: 7,
      );
      await tester.pump();
      for (var col = 7; col >= 3; col--) {
        await second.moveTo(_centre(tester, 8, col));
        await tester.pump();
      }
      // The selection is still the first finger's.
      for (final cell in three) {
        expect(_faceOf(tester, cell), isSameColorAs(_yellow));
      }
      expect(
        _faceOf(tester, const WordHuntCell(8, 8)),
        isSameColorAs(GameTheme.tile),
      );
      expect(
        _faceOf(tester, const WordHuntCell(4, 5)),
        isSameColorAs(GameTheme.tile),
      );

      // The first finger moves on: the selection follows it, not the second.
      await first.moveTo(_centre(tester, 4, 5));
      await tester.pump();
      await first.up();
      await tester.pump();
      expect(host.guesses, [_line(4, 2, 0, 1, 4)]);

      // The second finger moving and lifting hands nothing more.
      await second.moveTo(_centre(tester, 8, 1));
      await tester.pump();
      await second.up();
      await tester.pump();
      expect(host.guesses, [_line(4, 2, 0, 1, 4)]);
    });

    testWidgets('in a page that scrolls up and down, a drag along a row starts '
        'on the cell touched', (tester) async {
      final host = await _pump(tester, inVerticalScroll: true);

      // Small steps east: the pan is sure only about a cell later.
      await _drag(tester, _line(3, 1, 0, 1, 4), steps: 8);

      expect(host.guesses, [_line(3, 1, 0, 1, 4)]);
    });

    testWidgets('the letters are centred by their capitals', (tester) async {
      await _pump(tester);
      final shapes = _paint(tester);
      expect(shapes.paragraphs, hasLength(100));

      final family =
          DefaultTextStyle.of(
            tester.element(find.byType(WordHuntTileBoard)),
          ).style;
      const metrics = WordHuntTileMetrics(_side / 10);
      final style = wordHuntLetterStyle(metrics.letterSize, family);
      for (final (row, col) in [(0, 0), (4, 7), (9, 9)]) {
        final letter = TextPainter(
          text: TextSpan(text: _grid[row][col], style: style),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        final baseline = letter.computeDistanceToActualBaseline(
          TextBaseline.alphabetic,
        );
        final face = _place(row, col).raised;
        // A capital is about 0.7 em tall: its middle sits on the face's.
        final expected = Offset(
          face.center.dx - letter.width / 2,
          face.center.dy - baseline + 0.35 * metrics.letterSize,
        );
        expect(
          shapes.paragraphs[row * 10 + col],
          offsetMoreOrLessEquals(expected),
          reason: '($row,$col)',
        );
        letter.dispose();
      }
    });

    testWidgets('a style that keeps the font lays nothing out again', (
      tester,
    ) async {
      final style = ValueNotifier(const TextStyle(color: Color(0xFFFFFFFF)));
      addTearDown(style.dispose);
      await _pump(tester, style: style);
      final first = WordHuntTileBoard.debugLetterLayouts;
      expect(first, greaterThan(0));

      // The colour, the size, the weight: none is what a letter is drawn in.
      style.value = const TextStyle(
        color: Color(0xFF000000),
        fontSize: 40,
        fontWeight: FontWeight.w300,
      );
      await tester.pump();
      expect(WordHuntTileBoard.debugLetterLayouts, first);
    });

    testWidgets('a change of font lays the letters out again and repaints', (
      tester,
    ) async {
      final style = ValueNotifier(const TextStyle(fontFamily: 'Roboto'));
      addTearDown(style.dispose);
      await _pump(tester, style: style);
      final first = WordHuntTileBoard.debugLetterLayouts;
      final before = tester.widget<CustomPaint>(_tiles).painter!;

      style.value = const TextStyle(fontFamily: 'Another');
      await tester.pump();
      final after = tester.widget<CustomPaint>(_tiles).painter!;

      expect(WordHuntTileBoard.debugLetterLayouts, first * 2);
      expect(after.shouldRepaint(before), isTrue);
      // The control: a build with nothing changed does not repaint.
      style.value = const TextStyle(fontFamily: 'Another');
      await tester.pump();
      final again = tester.widget<CustomPaint>(_tiles).painter!;
      expect(again.shouldRepaint(after), isFalse);
    });

    testWidgets('the sample lays its letters out once and repaints alone', (
      tester,
    ) async {
      useSurface(tester, phone);
      WordHuntSample.debugLetterLayouts = 0;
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
                    child: WordHuntSample(),
                  ),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      await tester.pump();
      expect(WordHuntSample.debugLetterLayouts, 16);

      final paint = find.descendant(
        of: find.byType(WordHuntSample),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      );
      expect(
        find.descendant(
          of: find.byType(WordHuntSample),
          matching: find.byType(RepaintBoundary),
        ),
        findsOneWidget,
      );

      // Moved, rebuilt and painted again: nothing laid out again.
      final before = tester.widget<CustomPaint>(paint).painter!;
      tick.value = 20;
      await tester.pump();
      final after = tester.widget<CustomPaint>(paint).painter!;
      final shapes = _Shapes();
      after.paint(shapes, const Size(168, 168));
      after.paint(shapes, const Size(168, 168));
      expect(shapes.paragraphs, hasLength(32));
      expect(WordHuntSample.debugLetterLayouts, 16);
      expect(after.shouldRepaint(before), isFalse);
    });
  });
  group('fix round 2', () {
    Future<void> takenAway(
      WidgetTester tester, {
      required bool dragging,
    }) async {
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      final host = await _pump(tester, shown: shown);

      final gesture =
          dragging
              ? await _drag(tester, _line(2, 1, 0, 1, 3), release: false)
              : await tester.startGesture(_centre(tester, 2, 1));
      await tester.pump();
      expect(_faceOf(tester, const WordHuntCell(2, 1)), isSameColorAs(_yellow));

      // Where the finger goes next, read while the board is there.
      final elsewhere = _centre(tester, 2, 5);
      shown.value = false;
      await tester.pump();
      expect(find.byType(WordHuntTileBoard), findsNothing);
      expect(tester.takeException(), isNull);

      await gesture.moveTo(elsewhere);
      await tester.pump();
      expect(tester.takeException(), isNull);

      await gesture.up();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(host.guesses, isEmpty);
    }

    testWidgets('a board taken away mid-drag forgets the finger', (
      tester,
    ) async {
      await takenAway(tester, dragging: true);
    });

    testWidgets('a board taken away under a resting finger forgets it', (
      tester,
    ) async {
      await takenAway(tester, dragging: false);
    });

    testWidgets('the sample paints to its box', (tester) async {
      useSurface(tester, phone);
      for (final box in [120.0, 168.0]) {
        await tester.pumpWidget(
          gameHost(
            Center(
              child: SizedBox.square(
                dimension: box,
                child: const WordHuntSample(),
              ),
            ),
            prefs: await testPrefs(),
          ),
        );
        await tester.pump();
        final finder = find.descendant(
          of: find.byType(WordHuntSample),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter != null,
          ),
        );
        final size = tester.getSize(finder);
        expect(size, Size(box, box));
        final shapes = _Shapes();
        tester.widget<CustomPaint>(finder).painter!.paint(shapes, size);
        expect(shapes.rrects, hasLength(32));
        final inside = Offset.zero & size;
        for (final shape in shapes.rrects) {
          expect(
            inside.intersect(shape.rrect.outerRect),
            shape.rrect.outerRect,
            reason: 'in a box of $box',
          );
        }
        // The last tile is where a sample of this size puts it.
        final metrics = WordHuntTileMetrics(box / 4);
        expect(
          shapes.rrects.last.rrect.outerRect,
          rectMoreOrLessEquals(
            metrics
                .faceAt(3, 3)
                .shift(Offset(metrics.depth * GameTile.lean, metrics.depth)),
          ),
        );
      }
    });
  });
}
