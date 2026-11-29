import 'dart:io';
import 'dart:ui' as ui;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';

/// The board in white tiles, on the game's backdrop under the header, at
/// three phone widths; two tokens on one square, both at the start, the
/// top rows on the blue (and the same in grey), and the landing page's
/// sample.
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- the shapes, the sizes, the contrast -- is checked by
/// snakes_board_test.dart; what can only be measured in pixels (where a
/// numeral's ink lands) is measured here, with the real font.

const _v1 = SnakesBoard(ladders: snakesV1Ladders, snakes: snakesV1Snakes);

/// One ladder and one snake, both in the top two rows, where the board sits
/// on the header's blue: the worst place for anything crossing a gap.
const _top = SnakesBoard(ladders: {81: 97}, snakes: {95: 88});

const _theme = GameTheme(primary: GameColors.snakesAndLadders);

/// Luminance only: what the frame looks like without its hues.
const _grey = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

/// The play screen's frame: the header, then the board with 12 px on each
/// side.
Widget _frame(Widget board) => GameScaffold(
  theme: _theme,
  title: 'Snakes and Ladders',
  body: Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Align(alignment: Alignment.topCenter, child: board),
  ),
);

Future<void> _pump(WidgetTester tester, Size size, Widget child) async {
  useSurface(tester, size);
  await tester.pumpWidget(gameHost(child, prefs: await testPrefs()));
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadGameTestFonts);

  final comparedHere = Platform.isMacOS;

  const sizes = {'small': Size(320, 568), 'phone': phone, 'wide': widePhone};

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('the board at rest on a $name', (tester) async {
      await _pump(
        tester,
        size,
        _frame(const SnakesTileBoard(board: _v1, mine: 34, theirs: 51)),
      );
      expect(
        tester.getSize(find.byType(SnakesTileBoard)).width,
        size.width - 24,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/board.$name.png'),
      );
    }, skip: !comparedHere);
  }

  testWidgets('both tokens on one square, on a phone', (tester) async {
    await _pump(
      tester,
      phone,
      _frame(const SnakesTileBoard(board: _v1, mine: 28, theirs: 28)),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_shared.phone.png'),
    );
  }, skip: !comparedHere);

  testWidgets('both tokens at the start, on a phone', (tester) async {
    await _pump(
      tester,
      phone,
      _frame(const SnakesTileBoard(board: _v1, mine: 0, theirs: 0)),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_start.phone.png'),
    );
  }, skip: !comparedHere);

  testWidgets('a ladder and a snake in the top rows, on a small phone', (
    tester,
  ) async {
    await _pump(
      tester,
      sizes['small']!,
      _frame(const SnakesTileBoard(board: _top, mine: 99, theirs: 100)),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_top.small.png'),
    );
  }, skip: !comparedHere);

  testWidgets('the same in grey, on a small phone', (tester) async {
    await _pump(
      tester,
      sizes['small']!,
      ColorFiltered(
        colorFilter: _grey,
        child: _frame(
          const SnakesTileBoard(board: _top, mine: 99, theirs: 100),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_grey.small.png'),
    );
  }, skip: !comparedHere);

  testWidgets('the sample on a phone', (tester) async {
    await _pump(
      tester,
      phone,
      GameScaffold(
        theme: _theme,
        title: 'Snakes and Ladders',
        body: const Padding(
          padding: EdgeInsets.only(top: 24),
          child: Align(alignment: Alignment.topCenter, child: SnakesSample()),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/sample.phone.png'),
    );
  }, skip: !comparedHere);

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('a numeral\'s ink sits at the top left of its face, with the '
        'real font, on a $name', (tester) async {
      await _pump(
        tester,
        size,
        _frame(const SnakesTileBoard(board: _v1, mine: 50, theirs: 50)),
      );
      final rect = tester.getRect(find.byType(SnakesTileBoard));
      final side = rect.width;
      final p = side / 10;
      final inset = p * 0.04;
      final face = p - 2 * inset - p * 0.08;

      // Square 1's face, at the bottom left: the ink of its "1".
      final faceRect = Rect.fromLTWH(
        rect.left + inset,
        rect.top + 9 * p + inset,
        face,
        face,
      );
      final ink = await tester.runAsync(() async {
        final image = await captureImage(
          tester.element(find.byType(MaterialApp)),
        );
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final width = image.width;
        final tile = RRect.fromRectAndRadius(
          faceRect,
          Radius.circular(p * 0.2),
        ).deflate(1);
        final left = faceRect.left.floor();
        final top = faceRect.top.floor();
        // The whole screen, one pixel a logical pixel. The top left half of
        // the face holds the numeral and nothing else dark (the tokens are
        // on 50).
        var minX = 1 << 30, minY = 1 << 30, maxY = -1;
        for (var y = top; y < top + face ~/ 2; y++) {
          for (var x = left; x < left + face ~/ 2; x++) {
            final i = (y * width + x) * 4;
            final dark = bytes!.getUint8(i) < 128;
            // Outside the face's rounded corner is the backdrop, not ink.
            final inFace = tile.contains(Offset(x + 0.5, y + 0.5));
            if (!dark || !inFace) continue;
            if (x < minX) minX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
        image.dispose();
        return (
          left: minX - faceRect.left,
          top: minY - faceRect.top,
          height: maxY - minY + 1,
        );
      });
      // Its ink's top within a pixel of face * 0.08 below the face's top.
      expect(ink!.top, closeTo(face * 0.08, 1.0));
      // And about 0.71 of the font size tall.
      expect(ink.height, closeTo(face * 0.34 * 0.71, 1.5));
      expect(snakesCellCentre(1, Size.square(side)).dx, closeTo(p / 2, 1e-9));
    }, skip: !comparedHere);
  }

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('no ladder or snake crosses a numeral, with the real font, on '
        'a $name', (tester) async {
      await _pump(
        tester,
        size,
        _frame(const SnakesTileBoard(board: _v1, mine: 34, theirs: 51)),
      );
      final rect = tester.getRect(find.byType(SnakesTileBoard));
      final side = rect.width;
      final p = side / 10;
      final inset = p * 0.04;
      final face = p - 2 * inset - p * 0.08;
      final fontSize = face * 0.34;
      final family =
          DefaultTextStyle.of(
            tester.element(find.byType(SnakesTileBoard)),
          ).style;

      // The worst cases the review named: features entering the numeral's
      // corner of their own end square, and their neighbours.
      const worst = [91, 71, 21, 28, 11, 36, 6, 80, 51, 47, 42];
      final inks = <int, Rect>{};
      for (final square in worst) {
        final centre = snakesCellCentre(square, Size.square(side));
        final col = (centre.dx / p).floor();
        final row = (centre.dy / p).floor();
        final numeral = TextPainter(
          text: TextSpan(
            text: '$square',
            style: TextStyle(
              fontFamily: family.fontFamily,
              fontFamilyFallback: family.fontFamilyFallback,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        inks[square] = Rect.fromLTWH(
          rect.left + col * p + inset + face * 0.10,
          rect.top + row * p + inset + face * 0.08,
          numeral.width,
          fontSize * 0.71,
        );
        numeral.dispose();
      }
      final crossed = await tester.runAsync(() async {
        final image = await captureImage(
          tester.element(find.byType(MaterialApp)),
        );
        final bytes =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        final width = image.width;
        final out = <int>[];
        for (final MapEntry(key: square, value: ink) in inks.entries) {
          var hit = false;
          for (var y = ink.top.ceil(); y < ink.bottom.floor(); y++) {
            for (var x = ink.left.ceil(); x < ink.right.floor(); x++) {
              final i = (y * width + x) * 4;
              final r = bytes.getUint8(i);
              final g = bytes.getUint8(i + 1);
              final b = bytes.getUint8(i + 2);
              final green = g > r + 40 && g > b + 20;
              final red = r > 120 && r > g + 60;
              if (green || red) hit = true;
            }
          }
          if (hit) out.add(square);
        }
        image.dispose();
        return out;
      });
      expect(crossed, isEmpty, reason: 'numerals crossed by a feature');
    });
  }
}
