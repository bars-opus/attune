import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/shell_screen.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// The Word Hunt pictures no other test takes, through the real router:
/// the hunt mid-drag, under the app's light theme, at 430 wide and on a
/// tablet; Stop looking's question at 320x568; the result under the app's
/// light theme, and at 320x568 scrolled to its end; the hunt that ended
/// before it was played; the landing page in Play, Join, Your turn and
/// waiting on the partner; Past games; and the found word in the board's
/// top row and in its bottom row, for comparison.
///
/// Taken elsewhere, and not again here: the board (word_hunt_board_golden_test),
/// both invitations (word_hunt_invitation_test), Start and its tutorial
/// (word_hunt_start_test), the hunt at rest, at 320x568, in its last minute,
/// with a guess in flight, at zero and with a failed guess
/// (word_hunt_hunt_test), the wait and the result
/// (word_hunt_wait_result_test), and the landing page's Play again
/// (platform/games_hub_golden_test, landing_word_hunt.phone.png).
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- the fit and the ink -- is checked by word_hunt_fit_test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  // The loading screens' reads wait on this, made and kept here.
  final play = wordHuntPlayScreens(loadingHold: Completer<void>());

  Future<void> picture(
    WidgetTester tester,
    String screen,
    String file, {
    Size size = phone,
    ThemeData? theme,
    Future<void> Function(WidgetTester tester)? then,
  }) async {
    final shown = play[screen];
    expect(shown, isNotNull, reason: screen);
    await pumpGameScreen(tester, shown!, size: size, theme: theme);
    await then?.call(tester);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$file.png'),
    );
  }

  final appLight = fitThemes['app light theme'];

  final shots = <
    String,
    ({
      String screen,
      Size size,
      bool appTheme,
      Future<void> Function(WidgetTester tester)? then,
    })
  >{
    // A five-letter diagonal under the finger.
    'hunt_drag.phone': (
      screen: 'hunt_drag',
      size: phone,
      appTheme: false,
      then: null,
    ),
    'hunt.app_light.phone': (
      screen: 'hunt',
      size: phone,
      appTheme: true,
      then: null,
    ),
    'hunt.wide': (screen: 'hunt', size: widePhone, appTheme: false, then: null),
    'hunt.tablet': (screen: 'hunt', size: tablet, appTheme: false, then: null),
    'stop_dialog.small': (
      screen: 'hunt_stop_dialog',
      size: const Size(320, 568),
      appTheme: false,
      then: null,
    ),
    'result_together.app_light.phone': (
      screen: 'result_together',
      size: phone,
      appTheme: true,
      then: null,
    ),
    // The board whole: the summary scrolled to its end.
    'result.small_end': (
      screen: 'result_together',
      size: const Size(320, 568),
      appTheme: false,
      then: (tester) async {
        final scrollable = find.descendant(
          of: find.byType(GameCompleteScreen),
          matching: find.byType(Scrollable),
        );
        expect(scrollable, findsOneWidget);
        final position = tester.state<ScrollableState>(scrollable).position;
        expect(position.maxScrollExtent, greaterThan(0));
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
      },
    ),
    'ended_unplayed.phone': (
      screen: 'ended_unplayed',
      size: phone,
      appTheme: false,
      then: null,
    ),
    'landing_play.phone': (
      screen: 'landing_fresh',
      size: phone,
      appTheme: false,
      then: null,
    ),
    'landing_join.phone': (
      screen: 'landing_invited',
      size: phone,
      appTheme: false,
      then: null,
    ),
    'landing_your_turn.phone': (
      screen: 'landing_your_turn',
      size: phone,
      appTheme: false,
      then: null,
    ),
    'landing_waiting.phone': (
      screen: 'landing_waiting',
      size: phone,
      appTheme: false,
      then: null,
    ),
    // Dates at 12:00 UTC, drawn in the machine's local time.
    'past_games.phone': (
      screen: 'past_games',
      size: phone,
      appTheme: false,
      then: null,
    ),
  };

  test('every picture is of a screen in the list', () {
    expect(shots, isNotEmpty);
    expect(appLight, isNotNull);
    for (final shot in shots.values) {
      expect(play.keys, contains(shot.screen));
    }
  });

  for (final MapEntry(key: file, value: shot) in shots.entries) {
    testWidgets('the picture $file', (tester) async {
      await picture(
        tester,
        shot.screen,
        file,
        size: shot.size,
        theme: shot.appTheme ? appLight : null,
        then: shot.then,
      );
    }, skip: !comparedHere);
  }

  // The found word in the board's top row, where the game's green is
  // strongest behind it, and in its bottom row, on the ground, for the
  // owner to compare. The board sits right under the header, as in
  // board_found.phone.png: the hunt puts its clock between them, so this is
  // the top row on its greenest.
  for (final MapEntry(key: row, value: grid) in _foundGrids.entries) {
    testWidgets('the found word in the $row row on a phone', (tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          GameScaffold(
            theme: const GameTheme(primary: GameColors.wordHunt),
            subtitle: WordHuntStrings.find(en),
            title: 'TIGER',
            body: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Align(
                alignment: Alignment.topCenter,
                child: WordHuntTileBoard(
                  grid: grid,
                  wordLength: 5,
                  word: wordHuntLine(row == 'top' ? 0 : 9, 2, 0, 1, 5),
                  wordText: 'TIGER',
                ),
              ),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/found_${row}_row.phone.png'),
      );
    }, skip: !comparedHere);
  }

  // End hunt on Start (task 11): its question, and its refusal's line over
  // Start, at 320x568 with the longest name.
  for (final (file, confirm) in [
    ('end_hunt_dialog.small', false),
    ('start_end_refused.small', true),
  ]) {
    testWidgets('the picture $file', (tester) async {
      await pumpGameScreen(
        tester,
        wordHuntEndHunt(confirm: confirm, partnerName: 'Bartholomew-James'),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$file.png'),
      );
    }, skip: !comparedHere);
  }
}

/// Grids with TIGER once, from column 2 of the top row and of the bottom
/// row.
const Map<String, List<String>> _foundGrids = {
  'top': [
    'RTTIGERAPL',
    'NHGLUWEIDC',
    'AEBIRSTOMY',
    'KLVAOFNPUE',
    'DQSCTJLGHI',
    'WTOMBRXARN',
    'YURZSNDBVT',
    'FIAKLOEMQC',
    'BVNDYGPWUS',
    'TEHUCARLOJ',
  ],
  'bottom': [
    'RTOMEKSAPL',
    'NHGLUWEIDC',
    'AEBIRSTOMY',
    'KLVAOFNPUE',
    'DQSCTJLGHI',
    'WTOMBRXARN',
    'YURZSNDBVT',
    'FIAKLOEMQC',
    'BVNDYGPWUS',
    'TETIGERLOJ',
  ],
};
