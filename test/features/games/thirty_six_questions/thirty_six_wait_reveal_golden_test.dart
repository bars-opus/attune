import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// 36 Questions' wait and reveal, through the router, on a phone: the wait
/// on Question 6 with five revealed, the reveal of Question 5, and the
/// same reveal with the partner's answer removed.
///
/// For looking at: open the PNGs when they are regenerated. The ink and
/// the fit are checked by the wait and reveal test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  final screens = thirtySixWaitRevealScreens();
  for (final name in ['waiting', 'reveal', 'reveal_removed']) {
    testWidgets('$name on a phone', (tester) async {
      final screen = screens[name];
      expect(screen, isNotNull);
      await pumpThirtySixScreen(tester, screen!);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
