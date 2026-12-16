import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// The chess pictures of its screens, through the real router: the landing
/// page in Play and Your move; both invitations; the board on my move (on a
/// phone, at 320x568, on a tablet and under the app's light theme), from
/// Black's side, with a piece picked up, with a reason under it, in check
/// and with the partner's draw offer; the promotion picker; the pieces
/// sheet; the move list; the result for checkmate and for a draw; the
/// ended screen; and Past games.
///
/// Taken elsewhere, and not again here: the board itself in each of its
/// marks (chess_board_golden_test) and the six pieces
/// (chess_pieces_golden_test).
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- the fit and the ink -- is checked by chess_fit_test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  // The loading screen's read waits on this, made and kept here.
  final play = chessPlayScreens(loadingHold: Completer<void>());
  final appLight = fitThemes['app light theme'];

  final shots = <String, ({String screen, Size size, bool appTheme})>{
    'landing_play.phone': (
      screen: 'landing_fresh',
      size: phone,
      appTheme: false,
    ),
    'landing_your_move.phone': (
      screen: 'landing_your_move',
      size: phone,
      appTheme: false,
    ),
    'invitation.phone': (screen: 'invitation', size: phone, appTheme: false),
    'invitation_sent.phone': (
      screen: 'invitation_sent',
      size: phone,
      appTheme: false,
    ),
    'play_my_move.phone': (
      screen: 'play_my_move',
      size: phone,
      appTheme: false,
    ),
    'play_my_move.small': (
      screen: 'play_my_move',
      size: const Size(320, 568),
      appTheme: false,
    ),
    'play_my_move.tablet': (
      screen: 'play_my_move',
      size: tablet,
      appTheme: false,
    ),
    'play_my_move.app_light.phone': (
      screen: 'play_my_move',
      size: phone,
      appTheme: true,
    ),
    // I play Black: the board from my side, Ama to move.
    'play_black.phone': (
      screen: 'play_their_move',
      size: phone,
      appTheme: false,
    ),
    'play_selected.phone': (
      screen: 'play_selected',
      size: phone,
      appTheme: false,
    ),
    'play_reason.phone': (screen: 'play_reason', size: phone, appTheme: false),
    'play_check.phone': (screen: 'play_check', size: phone, appTheme: false),
    'play_draw_offer.phone': (
      screen: 'play_draw_offer',
      size: phone,
      appTheme: false,
    ),
    'promotion.phone': (screen: 'promotion', size: phone, appTheme: false),
    'pieces_sheet.phone': (
      screen: 'pieces_sheet',
      size: phone,
      appTheme: false,
    ),
    'moves_sheet.phone': (screen: 'moves_sheet', size: phone, appTheme: false),
    'result_checkmate.phone': (
      screen: 'result_checkmate',
      size: phone,
      appTheme: false,
    ),
    'result_draw.phone': (
      screen: 'result_agreement',
      size: phone,
      appTheme: false,
    ),
    'ended.phone': (screen: 'ended', size: phone, appTheme: false),
    // Dates at local noon, drawn in the machine's local time.
    'past_games.phone': (screen: 'past_games', size: phone, appTheme: false),
  };

  test('every picture is of a screen in the list', () {
    expect(shots, hasLength(20));
    expect(appLight, isNotNull);
    for (final shot in shots.values) {
      expect(play.keys, contains(shot.screen));
    }
  });

  for (final MapEntry(key: file, value: shot) in shots.entries) {
    testWidgets('the picture $file', (tester) async {
      final screen = play[shot.screen];
      expect(screen, isNotNull, reason: shot.screen);
      await pumpChessScreen(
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
    }, skip: !comparedHere);
  }
}
