import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// 36 Questions' router screens in the games shell, on a phone; four play
/// screens under the app's own light theme; the question on a large phone
/// and a tablet; and the wait once its round is seen.
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- ink on the purple and on the ground, and the fit -- is
/// checked everywhere by the router test and the fit test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  final screens = thirtySixRouterScreens();
  for (final name in ['ended', 'error', 'loading']) {
    testWidgets('$name on a phone', (tester) async {
      // The loading router's read waits on a hold this test makes, and
      // never lets go.
      final screen =
          name == 'loading'
              ? thirtySixLoadingRouter(Completer<void>())
              : screens[name];
      expect(screen, isNotNull);
      await pumpThirtySixScreen(tester, screen!);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/thirty_six_$name.phone.png'),
      );
    }, skip: !comparedHere);
  }

  // The loading router's read waits on this, made and kept here.
  final play = thirtySixPlayScreens(loadingHold: Completer<void>());

  // Under the app's own light theme, as it ships: the app's text styles
  // carry taller lines than the tests' own theme, so these are the screens
  // as a player's phone draws them.
  final appLight = fitThemes['app light theme'];
  for (final name in [
    'question_typed',
    'reveal',
    'answers',
    'chapter_complete',
  ]) {
    testWidgets('$name on a phone, under the app light theme', (tester) async {
      expect(appLight, isNotNull);
      final screen = play[name];
      expect(screen, isNotNull);
      await pumpThirtySixScreen(tester, screen!, theme: appLight);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.app_light.phone.png'),
      );
    }, skip: !comparedHere);
  }

  // The question on a large phone and a tablet: the column holds its
  // width, the pinned buttons under it.
  for (final MapEntry(key: surface, value: size) in {
    'wide': widePhone,
    'tablet': tablet,
  }.entries) {
    testWidgets('question_typed on a $surface', (tester) async {
      final screen = play['question_typed'];
      expect(screen, isNotNull);
      await pumpThirtySixScreen(tester, screen!, size: size);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/question_typed.$surface.png'),
      );
    }, skip: !comparedHere);
  }

  // The wait once the round is seen answered by each: its headline says so,
  // and See the answers is its one button.
  testWidgets('waiting_see_answers on a phone', (tester) async {
    final screen = play['waiting_see_answers'];
    expect(screen, isNotNull);
    await pumpThirtySixScreen(tester, screen!);
    expect(find.text('See the answers'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/waiting_see_answers.phone.png'),
    );
  }, skip: !comparedHere);
}
