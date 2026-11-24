import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// The result of a round and the end of the game, through the session
/// router, on a phone, in a LIGHT app: the partner's truth, the dare as the
/// player who did it sees it, and a finished game.
///
/// For looking at: open the PNGs when they are regenerated.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made. What a machine can check -- ink where it
  // sits -- is checked everywhere by the end test.
  final comparedHere = Platform.isMacOS;

  final screens = truthOrDareEndScreens();
  for (final (name, file) in [
    ('result_truth', 'truth_or_dare_result_truth'),
    ('result_dare_self', 'truth_or_dare_result_dare_self'),
    ('end', 'truth_or_dare_end'),
  ]) {
    testWidgets('$name on a phone', (tester) async {
      final screen = screens[name];
      expect(screen, isNotNull);
      await pumpTruthOrDareScreen(tester, screen!);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$file.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
