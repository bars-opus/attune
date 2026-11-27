import 'dart:async';

import 'package:attune/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_test_support.dart';
import '../../platform/support/ink_where_it_sits.dart';
import '../../platform/support/shell_screen.dart';
import 'thirty_six_fakes.dart';

/// One of 36 Questions' screens, as a test pumps it.
typedef ThirtySixShellScreen = GameShellScreen;

/// The session router over [snapshot] (null: no such chapter), for
/// user-a (null: signed out), with the partner named [partnerName].
///
/// [calls] answers the reads (made over [snapshot] when left out), [live]
/// drives the live events (a silent one when left out), [repository]
/// answers the writes, [poll] the waiting screen's poll and watch (one that
/// never sees a round answered by each when left out). Under
/// ScreenUtilInit, as the app sets it up: the screens not yet redrawn still
/// size themselves through it.
ThirtySixShellScreen routerScreen(
  ThirtySixChapterSnapshot? snapshot, {
  String? partnerName = 'Ama',
  ControlledLive? live,
  FakeThirtySixSessionCalls? calls,
  ThirtySixQuestionRepository? repository,
  FakeThirtySixRoundPoll? poll,
  String? userId = 'user-a',
  String sessionId = 's1',
  Future<void> Function(WidgetTester tester)? then,
}) {
  final reading = calls ?? (FakeThirtySixSessionCalls());
  if (calls == null) reading.snapshots[sessionId] = snapshot;
  return (
    build:
        () => ScreenUtilInit(
          designSize: phone,
          builder:
              (_, __) => ThirtySixSessionRouterScreen(sessionId: sessionId),
        ),
    overrides:
        () => [
          ...thirtySixOverrides(
            repository: repository ?? MockThirtySixQuestionRepository(),
            calls: reading,
            userId: userId,
            partnerName: partnerName,
          ),
          (live ?? ControlledLive()).override,
          (poll ?? FakeThirtySixRoundPoll()).override,
        ],
    then: then,
  );
}

/// The screens the session router draws itself, settled under reduced
/// motion: a chapter ended, an invitation that ran out, a chapter not
/// found, a read that failed (with Try again), and signed out.
Map<String, ThirtySixShellScreen> thirtySixRouterScreens() => {
  'ended': routerScreen(
    thirtySixSnapshot(status: 'abandoned', abandonReason: 'user_initiated'),
  ),
  'expired': routerScreen(
    thirtySixSnapshot(
      status: 'abandoned',
      abandonReason: 'invite_expired',
      viewerStarted: false,
    ),
  ),
  'not_found': routerScreen(null),
  'error': routerScreen(
    thirtySixSnapshot(),
    calls: FakeThirtySixSessionCalls()..failReads = 1000,
    then: (tester) async {
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    },
  ),
  'signed_out': routerScreen(thirtySixSnapshot(), userId: null),
};

/// The router while its first read has not come back.
ThirtySixShellScreen thirtySixLoadingRouter() => routerScreen(
  thirtySixSnapshot(),
  calls:
      FakeThirtySixSessionCalls()
        ..snapshots['s1'] = thirtySixSnapshot()
        ..hold = Completer<void>(),
);

/// Pumps [screen] on [size], settled. [theme] is the app's theme, as
/// [gameHost] takes it.
Future<void> pumpThirtySixScreen(
  WidgetTester tester,
  ThirtySixShellScreen screen, {
  Size size = phone,
  bool reduceMotion = true,
  ThemeData? theme,
}) => pumpGameScreen(
  tester,
  screen,
  size: size,
  reduceMotion: reduceMotion,
  theme: theme,
);

/// Every word in a screen's body, and how well each can be read on what
/// it is drawn on, on 36 Questions' purple.
List<({String text, double contrast, double needed})> thirtySixInkWhereItSits(
  WidgetTester tester,
) => inkWhereItSits(tester, theme: thirtySixTheme);

/// The backdrop's colour at [y] on a screen [height] tall.
Color thirtySixBackdropAt(double y, double height) =>
    gameBackdropAt(thirtySixTheme, y, height);

/// A chapter-2 invitation as the partner it was sent to reads it.
ThirtySixChapterSnapshot thirtySixInvitedSnapshot() =>
    thirtySixSnapshot(chapter: 2, status: 'invited', viewerStarted: false);

/// The same invitation as its sender reads it.
ThirtySixChapterSnapshot thirtySixSentSnapshot() =>
    thirtySixSnapshot(chapter: 2, status: 'invited', viewerStarted: true);

/// Chapter 2 joined, nothing answered: the introduction.
ThirtySixChapterSnapshot thirtySixJoinedSnapshot({bool viewerStarted = false}) =>
    thirtySixSnapshot(
      chapter: 2,
      status: 'active',
      viewerStarted: viewerStarted,
    );

/// The invitation's two faces and the introduction, through the router,
/// with the partner named [partnerName].
Map<String, ThirtySixShellScreen> thirtySixInvitationScreens({
  String? partnerName = 'Ama',
}) => {
  'invitation': routerScreen(
    thirtySixInvitedSnapshot(),
    partnerName: partnerName,
  ),
  'invitation_sent': routerScreen(
    thirtySixSentSnapshot(),
    partnerName: partnerName,
  ),
  'introduction': routerScreen(
    thirtySixJoinedSnapshot(),
    partnerName: partnerName,
  ),
};

/// [screen], with the visit looking at [roundId], as the router holds it
/// once the player has answered that round.
ThirtySixShellScreen thirtySixLookingAt(
  ThirtySixShellScreen screen,
  String roundId,
) => (
  build: screen.build,
  overrides:
      () => [
        ...screen.overrides(),
        thirtySixVisitProvider.overrideWith(
          (ref, sessionId) => ThirtySixVisit(lookingAtRoundId: roundId),
        ),
      ],
  then: screen.then,
);

/// [who]'s answer, [length] characters long: the most a card is asked to
/// hold.
String thirtySixLongAnswer(String who, [int length = 400]) {
  final words = StringBuffer();
  while (words.length < length) {
    words.write('$who wrote this, and kept going. ');
  }
  return words.toString().substring(0, length);
}

/// Chapter 1, every question answered by the viewer and the first five
/// revealed: the wait on Question 6. [answer] is the viewer's answer to it.
ThirtySixChapterSnapshot thirtySixWaitSnapshot({String? answer}) {
  final chapter = thirtySixSnapshot(mine: 12, revealed: 5);
  if (answer == null) return chapter;
  return thirtySixSnapshot(
    rounds: [
      for (final round in chapter.rounds)
        round.number == 6
            ? ThirtySixRoundView(
              id: round.id,
              number: round.number,
              question: round.question,
              bothAnswered: false,
              myAnswerId: round.myAnswerId,
              myAnswer: answer,
            )
            : round,
    ],
  );
}

/// Chapter 1 with the first five revealed and Question 6 open: the reveal
/// of Question 5 while it is looked at. [mine] and [theirs] replace its
/// answers; [removed] is the partner's taken back, [missing] none read;
/// [mineRemoved] and [mineMissing] the same of the viewer's.
ThirtySixChapterSnapshot thirtySixRevealSnapshot({
  String? mine,
  String? theirs,
  bool removed = false,
  bool missing = false,
  bool mineRemoved = false,
  bool mineMissing = false,
  int answered = 5,
}) {
  final chapter = thirtySixSnapshot(mine: answered, revealed: 5);
  return thirtySixSnapshot(
    rounds: [
      for (final round in chapter.rounds)
        round.number == 5
            ? ThirtySixRoundView(
              id: round.id,
              number: round.number,
              question: round.question,
              bothAnswered: true,
              myAnswerId: mineMissing ? null : round.myAnswerId,
              myAnswer:
                  mineRemoved || mineMissing ? null : mine ?? round.myAnswer,
              myAnswerRemoved: mineRemoved,
              partnerAnswer:
                  removed || missing ? null : theirs ?? round.partnerAnswer,
              partnerAnswerRemoved: removed,
            )
            : round,
    ],
  );
}

/// The wait and the reveal, through the router, with the partner named
/// [partnerName]; [long] gives every answer on them 400 characters.
Map<String, ThirtySixShellScreen> thirtySixWaitRevealScreens({
  String? partnerName = 'Ama',
  bool long = false,
}) => {
  'waiting': routerScreen(
    thirtySixWaitSnapshot(answer: long ? thirtySixLongAnswer('I') : null),
    partnerName: partnerName,
  ),
  'reveal': thirtySixLookingAt(
    routerScreen(
      thirtySixRevealSnapshot(
        mine: long ? thirtySixLongAnswer('I') : null,
        theirs: long ? thirtySixLongAnswer('They') : null,
      ),
      partnerName: partnerName,
    ),
    'r5',
  ),
  'reveal_removed': thirtySixLookingAt(
    routerScreen(
      thirtySixRevealSnapshot(
        mine: long ? thirtySixLongAnswer('I') : null,
        removed: true,
      ),
      partnerName: partnerName,
    ),
    'r5',
  ),
};

/// Chapter 1 with four answered by the viewer and none revealed: the
/// question for round 5.
ThirtySixChapterSnapshot thirtySixQuestionSnapshot() =>
    thirtySixSnapshot(mine: 4);

/// The question a partner's skip puts on round 5 of
/// [thirtySixQuestionSnapshot].
const String thirtySixSwappedQuestion =
    'Would you like to be famous? In what way?';

/// [screen] with every tutorial seen, as for a player who has played.
ThirtySixShellScreen thirtySixTutorialsSeen(ThirtySixShellScreen screen) => (
  build: screen.build,
  overrides: () => [...screen.overrides(), tutorialsSeen()],
  then: screen.then,
);

/// The question, through the router, in each of its states, with the
/// partner named [partnerName]; [long] types a 400-character answer.
///
/// question_empty: nothing typed. question_typed: an answer typed.
/// question_partner_answered: the partner is known to have answered.
/// question_failed: the send did not go through. question_swapped: the
/// partner's skip changed the question under the words. question_coach:
/// a first-time player's tutorial, its first step.
Map<String, ThirtySixShellScreen> thirtySixQuestionScreens({
  String? partnerName = 'Ama',
  bool long = false,
}) {
  final typed = long ? thirtySixLongAnswer('I') : 'I would, but only for a day.';
  Future<void> type(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), typed);
    await tester.pumpAndSettle();
  }

  ThirtySixShellScreen question({
    FakeThirtySixSessionCalls? calls,
    ThirtySixQuestionRepository? repository,
    ControlledLive? live,
    Future<void> Function(WidgetTester tester)? then,
  }) => routerScreen(
    calls == null ? thirtySixQuestionSnapshot() : null,
    partnerName: partnerName,
    calls: calls,
    repository: repository,
    live: live,
    then: then,
  );

  FakeThirtySixSessionCalls reading() =>
      FakeThirtySixSessionCalls()
        ..snapshots['s1'] = thirtySixQuestionSnapshot();

  final failing = MockThirtySixQuestionRepository();
  when(
    () => failing.submitAnswer(
      roundId: any(named: 'roundId'),
      userId: any(named: 'userId'),
      answerText: any(named: 'answerText'),
    ),
  ).thenThrow(Exception('offline'));

  // Shared by every test that pumps it: each starts on the question as it
  // was before the partner's skip.
  final swapping = reading();
  final live = ControlledLive();
  final swappedScreen = question(
    calls: swapping,
    live: live,
    then: (tester) async {
      await type(tester);
      swapping.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        number: 5,
        question: thirtySixSwappedQuestion,
      );
      live.fire();
      await tester.pumpAndSettle();
    },
  );

  return {
    'question_empty': thirtySixTutorialsSeen(question()),
    'question_typed': thirtySixTutorialsSeen(question(then: type)),
    'question_partner_answered': thirtySixTutorialsSeen(
      question(calls: reading()..partnerAnswered = true),
    ),
    'question_failed': thirtySixTutorialsSeen(
      question(
        repository: failing,
        then: (tester) async {
          await type(tester);
          await tester.tap(find.text('Submit answer'));
          await tester.pumpAndSettle();
        },
      ),
    ),
    'question_swapped': thirtySixTutorialsSeen((
      build: swappedScreen.build,
      overrides: () {
        swapping.snapshots['s1'] = thirtySixQuestionSnapshot();
        return swappedScreen.overrides();
      },
      then: swappedScreen.then,
    )),
    'question_coach': question(),
  };
}
