import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// 36 Questions' router screens in the games shell, on a phone.
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- ink on the purple and on the ground -- is checked
/// everywhere by the router test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  final screens = {
    ...thirtySixRouterScreens(),
    'loading': thirtySixLoadingRouter(),
  };
  for (final name in ['ended', 'error', 'loading']) {
    testWidgets('$name on a phone', (tester) async {
      final screen = screens[name];
      expect(screen, isNotNull);
      await pumpThirtySixScreen(tester, screen!);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/thirty_six_$name.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
