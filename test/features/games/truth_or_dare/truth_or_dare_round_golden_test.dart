import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// A round of Truth or Dare in play, on a phone, in a LIGHT app: the
/// truth with an answer typed, the dare with its swap, the dare once the
/// swap is used, and watching the partner's truth.
///
/// For looking at: open the PNGs when they are regenerated.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made. What a machine can check -- ink where it
  // sits -- is checked everywhere by the round test.
  final comparedHere = Platform.isMacOS;

  final screens = truthOrDareRoundScreens();
  for (final name in ['truth', 'dare', 'dare_swapped', 'watching']) {
    testWidgets('$name on a phone', (tester) async {
      final screen = screens[name];
      expect(screen, isNotNull);
      await pumpTruthOrDareScreen(tester, screen!);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/truth_or_dare_round_$name.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
