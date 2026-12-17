import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_end_journey.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';
import '../support/en.dart';

/// The settings sheet's Support tab with each game's Leave row, on a small
/// phone: nothing overflows, and the row is one line.
void main() {
  setUpAll(loadGameTestFonts);

  final rows = {
    'Snakes and Ladders': (
      definition: snakesGame,
      label: SnakesStrings.endThisGame(en),
    ),
    'Word Hunt, Start': (
      definition: wordHuntGame,
      label: WordHuntStrings.endThisHunt(en),
    ),
    'Word Hunt, the hunt': (
      definition: wordHuntGame,
      label: WordHuntStrings.stopLooking(en),
    ),
    '36 Questions': (
      definition: thirtySixGame,
      label: thirtySixEndJourneyLabel(en),
    ),
    'Truth or Dare': (
      definition: truthOrDareGame,
      label: GameStrings.leaveGame,
    ),
  };

  test('there is something to fit', () {
    expect(fitThemes, isNotEmpty);
    expect(rows, isNotEmpty);
  });

  for (final themed in fitThemes.entries) {
    for (final size in const [Size(320, 568), Size(360, 640)]) {
      for (final row in rows.entries) {
        testWidgets('${row.key}: the Leave row fits ${size.width.toInt()} by '
            '${size.height.toInt()} on one line'
            '${fitThemeSuffix(themed.key, themed.value)}', (tester) async {
          useSurface(tester, size);
          await tester.pumpWidget(
            gameHost(
              Scaffold(
                body: Builder(
                  builder:
                      (context) => TextButton(
                        onPressed:
                            () => showGameSettingsSheet(
                              context,
                              definition: row.value.definition,
                              onHowToPlay: () {},
                              onLeaveGame: () {},
                              leaveLabel: row.value.label,
                            ),
                        child: const Text('open'),
                      ),
                ),
              ),
              prefs: await testPrefs(),
              reduceMotion: true,
              theme: themed.value,
            ),
          );
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.bySemanticsLabel('Support'));
          await tester.pumpAndSettle();
          await tester.tap(find.bySemanticsLabel('Support'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final label = find.text(row.value.label);
          final howToPlay = find.text(GameStrings.howToPlay);
          expect(label, findsOneWidget);
          expect(howToPlay, findsOneWidget);
          final screen = Offset.zero & size;
          final rect = tester.getRect(label);
          // Whole on screen.
          expect(screen.contains(rect.topLeft), isTrue);
          expect(
            screen.contains(rect.bottomRight - const Offset(1, 1)),
            isTrue,
          );
          // One line: as tall as How to play's row text, set the same way.
          expect(rect.height, tester.getRect(howToPlay).height);
          // Its icon and chevron are on the screen beside it.
          final chevron = tester.getRect(
            find.byIcon(Icons.chevron_right_rounded).last,
          );
          expect(chevron.right, lessThanOrEqualTo(size.width));
          expect(rect.right, lessThanOrEqualTo(chevron.left));
        });
      }
    }
  }
}
