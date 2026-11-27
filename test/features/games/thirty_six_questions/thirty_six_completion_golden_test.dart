import 'dart:io';

import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_completion_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_completion_support.dart';
import 'support/thirty_six_fakes.dart';

/// 36 Questions' two ends on a phone: Chapter 2's end through the router,
/// without and with its reflection, and the journey's end with its own.
///
/// For looking at: open the PNGs when they are regenerated. What they say
/// and how they behave is checked by the completion test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  const observation = 'Home came up in each of your answers, in its own way.';
  const journeyObservation =
      'You kept coming back to the small rituals that make a week feel '
      'like yours.';

  ThirtySixShellScreen chapterEnd({String? reflection}) {
    final repository = MockThirtySixQuestionRepository();
    final calls = FakeThirtySixSessionCalls();
    calls.snapshots['s1'] = thirtySixEndSnapshot();
    stubThirtySixClose(
      repository,
      then: () {
        calls.snapshots['s1'] = thirtySixEndSnapshot(status: 'completed');
      },
    );
    stubThirtySixReflections(repository, chapter: reflection);
    return routerScreen(null, calls: calls, repository: repository);
  }

  ThirtySixShellScreen journeyEnd() {
    final repository = MockThirtySixQuestionRepository();
    final calls = FakeThirtySixSessionCalls();
    calls.snapshots['s1'] = thirtySixEndSnapshot(
      chapter: 3,
      status: 'completed',
    );
    stubThirtySixReflections(repository, journey: journeyObservation);
    return (
      build: () => const ThirtySixJourneyCompletionScreen(sessionId: 's1'),
      overrides: () => thirtySixOverrides(repository: repository, calls: calls),
      then: null,
    );
  }

  final screens = <String, ThirtySixShellScreen Function()>{
    'chapter_complete': chapterEnd,
    'chapter_complete_reflection': () => chapterEnd(reflection: observation),
    'journey_complete': journeyEnd,
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} on a phone', (tester) async {
      await pumpThirtySixScreen(tester, entry.value());

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${entry.key}.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
