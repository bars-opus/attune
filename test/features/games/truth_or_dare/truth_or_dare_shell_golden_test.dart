import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// Truth or Dare's screens in the games shell, on a phone, in a LIGHT app.
///
/// For looking at: open the PNGs when they are regenerated. A light app is
/// the case that shows a screen which forgot the games are dark.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made. What a machine can check -- ink on the
  // red and on the ground -- is checked everywhere by the shell test.
  final comparedHere = Platform.isMacOS;

  final screens = truthOrDareShellScreens();
  for (final name in [
    'invitation_intimate',
    'invite_sent',
    'partner_up',
    'past_games',
    'prompt_list',
    'prompt_form',
  ]) {
    testWidgets('$name on a phone', (tester) async {
      final screen = screens[name];
      expect(screen, isNotNull);
      await pumpTruthOrDareScreen(tester, screen!);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/truth_or_dare_shell_$name.phone.png'),
      );
    }, skip: !comparedHere);
  }

  // Under the app's own light theme, as it ships: the form's fields and
  // chips stay dark inside a light app, and its taller lines still fit.
  final appLight = fitThemes['app light theme'];
  testWidgets('prompt_form on a phone, under the app light theme', (
    tester,
  ) async {
    expect(appLight, isNotNull);
    await pumpTruthOrDareScreen(
      tester,
      screens['prompt_form']!,
      theme: appLight,
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        'goldens/truth_or_dare_shell_prompt_form.app_light.phone.png',
      ),
    );
  }, skip: !comparedHere);
}
