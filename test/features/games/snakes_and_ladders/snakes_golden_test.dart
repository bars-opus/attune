import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// The Snakes and Ladders pictures of its screens, through the real router:
/// both invitations; the board on my roll, on their roll, mid-walk, with a
/// failed roll and with the tutorial; the result for each partner; the
/// ended screen; the landing page in Play, Your turn and Play again; Past
/// games; under the app's light theme, the board and the result; and the
/// board at 320x568, at 430 wide and on a tablet.
///
/// Taken elsewhere, and not again here: the board itself, its pictures at
/// three widths and across the top rows (snakes_board_golden_test), the die
/// (snakes_die_test) and a move at its walk, climb and slide
/// (snakes_move_golden_test).
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- the fit and the ink -- is checked by snakes_fit_test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  // The loading screens' reads wait on this, made and kept here.
  final play = snakesPlayScreens(loadingHold: Completer<void>());
  final appLight = fitThemes['app light theme'];

  final shots = <String, ({String screen, Size size, bool appTheme})>{
    'invitation.phone': (screen: 'invitation', size: phone, appTheme: false),
    'invitation_sent.phone': (
      screen: 'invitation_sent',
      size: phone,
      appTheme: false,
    ),
    'play_my_roll.phone': (
      screen: 'play_my_roll',
      size: phone,
      appTheme: false,
    ),
    'play_their_roll.phone': (
      screen: 'play_their_roll',
      size: phone,
      appTheme: false,
    ),
    // My 6 from the start, a step and a half in.
    'play_mid_walk.phone': (
      screen: 'play_mid_walk',
      size: phone,
      appTheme: false,
    ),
    'play_roll_failed.phone': (
      screen: 'play_roll_failed',
      size: phone,
      appTheme: false,
    ),
    'play_tutorial.phone': (
      screen: 'play_tutorial',
      size: phone,
      appTheme: false,
    ),
    'result_mine.phone': (screen: 'result_mine', size: phone, appTheme: false),
    'result_theirs.phone': (
      screen: 'result_theirs',
      size: phone,
      appTheme: false,
    ),
    'ended.phone': (screen: 'ended', size: phone, appTheme: false),
    'landing_play.phone': (
      screen: 'landing_fresh',
      size: phone,
      appTheme: false,
    ),
    'landing_your_turn.phone': (
      screen: 'landing_your_turn',
      size: phone,
      appTheme: false,
    ),
    'landing_play_again.phone': (
      screen: 'landing_finished',
      size: phone,
      appTheme: false,
    ),
    // Dates at local noon, drawn in the machine's local time.
    'past_games.phone': (screen: 'past_games', size: phone, appTheme: false),
    'play_my_roll.app_light.phone': (
      screen: 'play_my_roll',
      size: phone,
      appTheme: true,
    ),
    'result_mine.app_light.phone': (
      screen: 'result_mine',
      size: phone,
      appTheme: true,
    ),
    'play_my_roll.small': (
      screen: 'play_my_roll',
      size: const Size(320, 568),
      appTheme: false,
    ),
    'play_my_roll.wide': (
      screen: 'play_my_roll',
      size: widePhone,
      appTheme: false,
    ),
    'play_my_roll.tablet': (
      screen: 'play_my_roll',
      size: tablet,
      appTheme: false,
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
      final screen = play[shot.screen];
      expect(screen, isNotNull, reason: shot.screen);
      await pumpSnakesScreen(
        tester,
        shot.screen,
        screen!,
        size: shot.size,
        theme: shot.appTheme ? appLight : null,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$file.png'),
      );
      // A move caught part-way is let run to its end.
      if (snakesMovingScreens.contains(shot.screen)) {
        await tester.pump(const Duration(seconds: 3));
        expect(tester.takeException(), isNull);
      }
    }, skip: !comparedHere);
  }
}
