import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// Truth or Dare on a phone under the app's own light theme, as it ships:
/// the flip landed on a truth, the truth with an answer typed, the result
/// of a truth, and the end. The app's text styles carry taller lines than
/// the tests' own theme, so these are the screens as a player's phone
/// draws them.
///
/// For looking at: open the PNGs when they are regenerated.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made. What a machine can check -- ink where it
  // sits, and the fit -- is checked everywhere by the fit test.
  final comparedHere = Platform.isMacOS;

  final appLight = fitThemes['app light theme'];
  final screens = truthOrDarePlayScreens();
  for (final (name, file) in [
    ('flip_truth', 'truth_or_dare_flip_truth'),
    ('truth', 'truth_or_dare_round_truth'),
    ('result_truth', 'truth_or_dare_result_truth'),
    ('end', 'truth_or_dare_end'),
  ]) {
    testWidgets('$name on a phone, under the app light theme', (tester) async {
      expect(appLight, isNotNull);
      final screen = screens[name];
      expect(screen, isNotNull);
      await pumpTruthOrDareScreen(tester, screen!, theme: appLight);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$file.app_light.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
