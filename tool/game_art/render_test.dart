// Throwaway: renders each game's artwork at the sizes it is shown at, to
// build/game_art/<game>.png, for looking at.
//
//   flutter test tool/game_art/render_test.dart --update-goldens
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/features/games/platform/support/game_test_support.dart'
    show loadGameTestFonts;

const _only = String.fromEnvironment('GAME');

void main() {
  setUpAll(loadGameTestFonts);

  final games = <String, GameDefinition>{
    'word_hunt': wordHuntGame,
    'thirty_six_questions': thirtySixGame,
    'truth_or_dare': truthOrDareGame,
    'this_or_that': thisOrThatGame,
    'snakes_and_ladders': snakesGame,
    'chess': chessGame,
    'pool': poolGame,
  };


  for (final entry in games.entries) {
    if (_only.isNotEmpty && _only != entry.key) continue;
    for (final moving in [false, true]) {
      testWidgets('${entry.key} ${moving ? 'moving' : 'still'}', (
        tester,
      ) async {
        final d = entry.value;
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(1010, 900) * 2;
        addTearDown(tester.view.reset);

        Widget box(double w, double h, Widget child) =>
            SizedBox(width: w, height: h, child: child);

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Roboto'),
            home: Scaffold(
              backgroundColor: GameTheme.ground,
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The phone carousel card.
                        box(
                          280,
                          322,
                          GameHubCard(
                            definition: d,
                            onTap: () {},
                            animate: moving,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // The brief's tall card.
                        box(
                          330,
                          430,
                          GameHubCard(
                            definition: d,
                            onTap: () {},
                            animate: moving,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            box(
                              64,
                              64,
                              GameArtwork(
                                definition: d,
                                animate: false,
                                flat: true,
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            const SizedBox(height: 16),
                            box(
                              120,
                              104,
                              GameArtwork(
                                definition: d,
                                animate: false,
                                flat: true,
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // The thumbnail again, large, to see it.
                            Transform.scale(
                              scale: 3,
                              alignment: Alignment.topLeft,
                              child: box(
                                64,
                                64,
                                GameArtwork(
                                  definition: d,
                                  animate: false,
                                flat: true,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The top of the game's page on a phone.
                        box(
                          390,
                          347,
                          GameArtwork(definition: d, animate: moving),
                        ),
                        const SizedBox(width: 16),
                        // Wide: a tablet's page, cut short.
                        box(
                          560,
                          347,
                          GameArtwork(definition: d, animate: moving),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        if (moving) await tester.pump(const Duration(seconds: 5));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../../build/game_art/${entry.key}${moving ? '_moving' : ''}.png',
          ),
        );
        // Stops the scenes' clocks before the test ends.
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
