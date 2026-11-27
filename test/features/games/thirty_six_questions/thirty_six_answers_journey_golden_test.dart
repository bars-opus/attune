import 'dart:io';

import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_fakes.dart';
import 'support/thirty_six_journey_support.dart';

/// 36 Questions' chapter answers and Your journey, on a phone: a finished
/// chapter's answers, a chapter's answers part of the way through, a
/// journey with a chapter in play, and a journey complete.
///
/// For looking at: open the PNGs when they are regenerated. The ink and
/// the fit are checked by the answers and journey test.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  late ControlledLive live;
  late FakeThirtySixJourneyReads journey;
  setUp(() {
    live = ControlledLive();
    journey = FakeThirtySixJourneyReads();
  });
  tearDown(() async {
    await live.close();
    await journey.close();
  });

  ThirtySixShellScreen answers(ThirtySixChapterSnapshot snapshot) {
    final calls = FakeThirtySixSessionCalls()..snapshots['s1'] = snapshot;
    return (
      build:
          () =>
              const ThirtySixChapterHistoryScreen(sessionId: 's1', chapter: 1),
      overrides:
          () => [
            ...thirtySixOverrides(
              repository: MockThirtySixQuestionRepository(),
              calls: calls,
            ),
            live.override,
          ],
      then: null,
    );
  }

  ThirtySixShellScreen yourJourney() => (
    build: () => const ThirtySixJourneyOverviewScreen(journeyId: 'j1'),
    overrides:
        () => [
          ...thirtySixOverrides(
            repository: MockThirtySixQuestionRepository(),
            calls: FakeThirtySixSessionCalls(),
          ),
          live.override,
          ...journey.overrides(),
        ],
    then: null,
  );

  final pictures = <String, ThirtySixShellScreen Function()>{
    'answers':
        () => answers(
          thirtySixSnapshot(
            status: 'completed',
            rounds: [
              thirtySixRoundView(number: 1, bothAnswered: true),
              thirtySixRoundView(
                number: 2,
                bothAnswered: true,
                partnerAnswerRemoved: true,
              ),
              thirtySixRoundView(number: 3, bothAnswered: true),
            ],
          ),
        ),
    'answers_mid_chapter':
        () => answers(thirtySixSnapshot(mine: 2, revealed: 1)),
    'journey': () {
      journey
        ..journey = thirtySixJourneyWith(completed: 1)
        ..chapters = [
          thirtySixJourneySession('s1', 1, 'completed'),
          thirtySixJourneySession('s2', 2, 'active'),
        ]
        ..completed = {1: 's1'};
      return yourJourney();
    },
    'journey_complete_list': () {
      journey
        ..journey = thirtySixJourneyWith(completed: 3, status: 'completed')
        ..chapters = [
          thirtySixJourneySession('s1', 1, 'completed'),
          thirtySixJourneySession('s2', 2, 'completed'),
          thirtySixJourneySession('s3', 3, 'completed'),
        ]
        ..completed = {1: 's1', 2: 's2', 3: 's3'};
      return yourJourney();
    },
  };

  for (final name in [
    'answers',
    'answers_mid_chapter',
    'journey',
    'journey_complete_list',
  ]) {
    testWidgets('$name on a phone', (tester) async {
      final screen = pictures[name];
      expect(screen, isNotNull);
      await pumpThirtySixScreen(tester, screen!());
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.phone.png'),
      );
    }, skip: !comparedHere);
  }
}
