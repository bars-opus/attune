import 'dart:io';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../support/en.dart';

/// The board in white tiles, on the game's backdrop under the header, at
/// three phone widths, and in each look.
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- the looks, the sizes, the ink -- is checked by
/// word_hunt_board_test.dart.

const _grid = [
  'RTOMEKSAPL',
  'NHGLUWEIDC',
  'AEBIRSTOMY',
  'KLVAOFNPUE',
  'DQSCTJLGHI',
  'WTIGERXARN', // TIGER at row 5, columns 1 to 5
  'YURZSNDBVT',
  'FIAKLOEMQC',
  'BVNDYGPWUS',
  'TEHUCARLOJ',
];

List<WordHuntCell> _line(int row, int col, int dRow, int dCol, int n) => [
  for (var i = 0; i < n; i++) WordHuntCell(row + dRow * i, col + dCol * i),
];

const _wordHuntTheme = GameTheme(primary: GameColors.wordHunt);

/// The hunt's frame: the header with the word, then the board with 12 px
/// on each side.
Widget _hunt(Widget board) => GameScaffold(
  theme: _wordHuntTheme,
  subtitle: WordHuntStrings.find(en),
  title: 'TIGER',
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

Offset _centre(WidgetTester tester, WordHuntCell cell) {
  final rect = tester.getRect(find.byType(WordHuntTileBoard));
  final p = rect.width / 10;
  return rect.topLeft + Offset((cell.col + 0.5) * p, (cell.row + 0.5) * p);
}

void main() {
  setUpAll(loadGameTestFonts);

  final comparedHere = Platform.isMacOS;

  // A five-letter diagonal, held mid-drag.
  final drag = _line(2, 2, 1, 1, 5);

  for (final MapEntry(key: name, value: size)
      in {
        'small': const Size(320, 568),
        'phone': phone,
        'wide': widePhone,
      }.entries) {
    testWidgets('the board mid-drag on a $name', (tester) async {
      await _pump(
        tester,
        size,
        _hunt(WordHuntTileBoard(grid: _grid, wordLength: 5, onGuess: (_) {})),
      );
      expect(
        tester.getSize(find.byType(WordHuntTileBoard)).width,
        size.width - 24,
      );

      final gesture = await tester.startGesture(_centre(tester, drag.first));
      await tester.pump();
      for (final cell in drag.skip(1)) {
        await gesture.moveTo(_centre(tester, cell));
        await tester.pump();
      }

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/board.$name.png'),
      );
      await gesture.up();
      await tester.pump();
    }, skip: !comparedHere);
  }

  testWidgets('a miss on a phone', (tester) async {
    await _pump(
      tester,
      phone,
      _hunt(
        WordHuntTileBoard(
          grid: _grid,
          wordLength: 5,
          onGuess: (_) {},
          missed: drag,
          misses: 0,
        ),
      ),
    );
    await tester.pumpWidget(
      gameHost(
        _hunt(
          WordHuntTileBoard(
            grid: _grid,
            wordLength: 5,
            onGuess: (_) {},
            missed: drag,
            misses: 1,
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_miss.phone.png'),
    );
    // Let the miss run out, so no timer is left behind.
    await tester.pump(const Duration(seconds: 2));
  }, skip: !comparedHere);

  testWidgets('the found word on a phone', (tester) async {
    await _pump(
      tester,
      phone,
      _hunt(
        WordHuntTileBoard(
          grid: _grid,
          wordLength: 5,
          word: _line(5, 1, 0, 1, 5),
          wordText: 'TIGER',
        ),
      ),
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_found.phone.png'),
    );
  }, skip: !comparedHere);

  testWidgets('the sample on a phone', (tester) async {
    await _pump(
      tester,
      phone,
      GameScaffold(
        theme: _wordHuntTheme,
        title: 'Word Hunt',
        body: const Padding(
          padding: EdgeInsets.only(top: 24),
          child: Align(alignment: Alignment.topCenter, child: WordHuntSample()),
        ),
      ),
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/sample.phone.png'),
    );
  }, skip: !comparedHere);
}
