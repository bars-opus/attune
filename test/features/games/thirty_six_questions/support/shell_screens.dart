import 'dart:async';

import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_test_support.dart';
import '../../platform/support/ink_where_it_sits.dart';
import '../../platform/support/shell_screen.dart';
import 'quietly.dart';
import 'thirty_six_completion_support.dart';
import 'thirty_six_fakes.dart';
import 'thirty_six_journey_support.dart';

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
    build: () => thirtySixRouter(sessionId: sessionId),
    overrides:
        () => [
          ...thirtySixOverrides(
            repository: repository ?? MockThirtySixQuestionRepository(),
            calls: reading,
            userId: userId,
            partnerName: partnerName,
          ),
          (live ?? thirtySixSilentLive()).override,
          (poll ?? FakeThirtySixRoundPoll()).override,
        ],
    then: then,
  );
}

/// A live-event stream nobody fires, for one pump: closed when the test
/// ends. Made inside the test that pumps it.
ControlledLive thirtySixSilentLive() {
  final live = ControlledLive();
  addTearDown(live.close);
  return live;
}

/// The session router for [sessionId], under ScreenUtilInit as the app
/// sets it up.
Widget thirtySixRouter({String sessionId = 's1'}) => ScreenUtilInit(
  designSize: phone,
  builder: (_, __) => ThirtySixSessionRouterScreen(sessionId: sessionId),
);

/// This visit is looking at round [roundId], as the router holds it once
/// the player has answered that round.
Override thirtySixVisitOn(String roundId) => thirtySixVisitProvider.overrideWith(
  (ref, sessionId) => ThirtySixVisit(lookingAtRoundId: roundId),
);

/// [child] in [gameHost] over fresh preferences holding [stored], under
/// reduced motion unless told otherwise, with a test's [overrides].
Future<Widget> thirtySixHost(
  Widget child, {
  required List<Override> overrides,
  Map<String, Object> stored = const {},
  FakeSoundService? sound,
  bool reduceMotion = true,
  ThemeData? theme,
}) async => gameHost(
  child,
  prefs: await testPrefs(stored),
  sound: sound,
  reduceMotion: reduceMotion,
  theme: theme,
  overrides: overrides,
);

/// A page with one button, 'open the chapter', that pushes the session
/// router for s1 over it: so there is somewhere to go back to.
Widget thirtySixOpener() => Builder(
  builder:
      (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => thirtySixRouter()),
                ),
            child: const Text('open the chapter'),
          ),
        ),
      ),
);

/// Taps [thirtySixOpener]'s button and settles. With [live], the live
/// channel speaks just after the opening read, as on a phone.
Future<void> openThirtySixChapter(
  WidgetTester tester, {
  ControlledLive? live,
}) async {
  await tester.tap(find.text('open the chapter'));
  await tester.pump();
  // The gate asks for its read after its first frame.
  await tester.pump();
  live?.fire();
  await tester.pumpAndSettle();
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

/// The router while its first read has not come back: every read waits on
/// [hold], which the test makes and keeps.
ThirtySixShellScreen thirtySixLoadingRouter(Completer<void> hold) =>
    routerScreen(
      thirtySixSnapshot(),
      calls:
          FakeThirtySixSessionCalls()
            ..snapshots['s1'] = thirtySixSnapshot()
            ..hold = hold,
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
  overrides: () => [...screen.overrides(), thirtySixVisitOn(roundId)],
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
  // was before the partner's skip, with a live stream of its own.
  final swapping = reading();
  late ControlledLive live;
  final swappedScreen = (
    build: question().build,
    overrides: () {
      live = thirtySixSilentLive();
      return question(calls: swapping, live: live).overrides();
    },
    then: (WidgetTester tester) async {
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

/// [screens], each with user-a the account signed in now (the question's
/// draft is kept only for a known account).
Map<String, ThirtySixShellScreen> thirtySixWithSignedInNow(
  Map<String, ThirtySixShellScreen> screens,
) => {
  for (final entry in screens.entries)
    entry.key: (
      build: entry.value.build,
      overrides:
          () => [
            ...entry.value.overrides(),
            thirtySixSignedInNowProvider.overrideWithValue(() => 'user-a'),
          ],
      then: entry.value.then,
    ),
};

/// The invitation, its Join failing: the failure line over Join.
ThirtySixShellScreen thirtySixInvitationFailed({String? partnerName = 'Ama'}) {
  final failing = MockThirtySixQuestionRepository();
  when(
    () => failing.acceptChapterInvitation(sessionId: any(named: 'sessionId')),
  ).thenThrow(Exception('offline'));
  return routerScreen(
    thirtySixInvitedSnapshot(),
    partnerName: partnerName,
    repository: failing,
    then: (tester) async {
      // The control: nothing has failed yet.
      expect(find.text(GameStrings.notThrough), findsNothing);
      await quietly(() async {
        await tester.tap(find.text(GameStrings.join));
        await tester.pumpAndSettle();
      });
      expect(find.text(GameStrings.notThrough), findsOneWidget);
    },
  );
}

/// [waiting] once the poll has seen its round answered by each while the
/// chapter, read again, still says it is not (an older read): See the
/// answers over See answers so far.
ThirtySixShellScreen thirtySixSeenAnsweredByEach(
  ThirtySixShellScreen waiting, {
  String roundId = 'r6',
}) => (
  build: waiting.build,
  overrides:
      () => [
        ...waiting.overrides(),
        (FakeThirtySixRoundPoll()..answeredByEach(roundId)).override,
      ],
  then: (tester) async {
    await waiting.then?.call(tester);
    // The control: not yet seen.
    expect(find.text('See the answers'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('See the answers'), findsOneWidget);
  },
);

/// The chapter's answers for s1, chapter 1, over [snapshot]: [stub] answers
/// the writes on its repository.
ThirtySixShellScreen thirtySixAnswersScreen(
  ThirtySixChapterSnapshot snapshot, {
  String? partnerName = 'Ama',
  void Function(MockThirtySixQuestionRepository repository)? stub,
  Future<void> Function(WidgetTester tester)? then,
}) => (
  build: () => const ThirtySixChapterHistoryScreen(sessionId: 's1', chapter: 1),
  overrides: () {
    final repository = MockThirtySixQuestionRepository();
    stub?.call(repository);
    return [
      ...thirtySixOverrides(
        repository: repository,
        calls: FakeThirtySixSessionCalls()..snapshots['s1'] = snapshot,
        partnerName: partnerName,
      ),
      thirtySixSilentLive().override,
    ];
  },
  then: then,
);

/// The chapter's answers in each of their states: rows (one of the
/// partner's removed), part of the way through, nothing answered yet, and a
/// removal of the viewer's in flight (it never comes back).
Map<String, ThirtySixShellScreen> thirtySixAnswersScreens({
  String? partnerName = 'Ama',
}) => {
  'answers': thirtySixAnswersScreen(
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
    partnerName: partnerName,
  ),
  'answers_mid_chapter': thirtySixAnswersScreen(
    thirtySixSnapshot(mine: 2, revealed: 1),
    partnerName: partnerName,
  ),
  'answers_empty': thirtySixAnswersScreen(
    thirtySixSnapshot(),
    partnerName: partnerName,
    then: (tester) async {
      expect(find.text('No answers yet.'), findsOneWidget);
    },
  ),
  'answers_removing': thirtySixAnswersScreen(
    thirtySixSnapshot(mine: 2, revealed: 1),
    partnerName: partnerName,
    stub: (repository) {
      // Never answered: the removal stays in flight.
      final writing = Completer<void>();
      when(
        () => repository.removeAnswer(
          answerId: any(named: 'answerId'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer((_) => writing.future);
    },
    then: (tester) async {
      await tester.tap(find.byTooltip('Remove your answer').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('thirty-six-answers-round-1')),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
    },
  ),
};

/// Your journey for j1, its reads answered by [reads].
ThirtySixShellScreen thirtySixJourneyScreen(
  void Function(FakeThirtySixJourneyReads journey) reads, {
  String? partnerName = 'Ama',
}) => (
  build: () => const ThirtySixJourneyOverviewScreen(journeyId: 'j1'),
  overrides: () {
    final journey = FakeThirtySixJourneyReads();
    addTearDown(journey.close);
    reads(journey);
    return [
      ...thirtySixOverrides(
        repository: MockThirtySixQuestionRepository(),
        calls: FakeThirtySixSessionCalls(),
        partnerName: partnerName,
      ),
      thirtySixSilentLive().override,
      ...journey.overrides(),
    ];
  },
  then: null,
);

/// Your journey in progress (Chapter 2 in play), complete, and ended (by
/// Leave game, after Chapter 1).
Map<String, ThirtySixShellScreen> thirtySixJourneyScreens({
  String? partnerName = 'Ama',
}) => {
  'journey': thirtySixJourneyScreen((journey) {
    journey
      ..journey = thirtySixJourneyWith(completed: 1)
      ..chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'active'),
      ]
      ..completed = {1: 's1'};
  }, partnerName: partnerName),
  'journey_complete_list': thirtySixJourneyScreen((journey) {
    journey
      ..journey = thirtySixJourneyWith(completed: 3, status: 'completed')
      ..chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'completed'),
        thirtySixJourneySession('s3', 3, 'completed'),
      ]
      ..completed = {1: 's1', 2: 's2', 3: 's3'};
  }, partnerName: partnerName),
  'journey_ended': thirtySixJourneyScreen((journey) {
    journey
      ..journey = thirtySixJourneyWith(completed: 1, status: 'abandoned')
      ..chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'abandoned'),
      ]
      ..completed = {1: 's1'};
  }, partnerName: partnerName),
};

/// What Chapter 2's end says of the chapter's answers, when it has one.
const String thirtySixChapterObservation =
    'Home came up in each of your answers, in its own way.';

/// What the journey's end says of the journey, when it has one.
const String thirtySixJourneyObservation =
    'You kept coming back to the small rituals that make a week feel '
    'like yours.';

/// What a completion's start says when it does not go through.
const String thirtySixInviteFailed =
    'The invitation could not be sent. Try again.';

/// Chapter 2's end through the router, closed by it: with [reflection]
/// when there is one; with [closeFails], every close fails (the chapter
/// could not be closed); with [inviteFails], Start Chapter 3 has been
/// asked for and failed.
ThirtySixShellScreen thirtySixChapterEnd({
  String? reflection,
  String? partnerName = 'Ama',
  bool closeFails = false,
  bool inviteFails = false,
}) => (
  build: () => thirtySixRouter(),
  overrides: () {
    final repository = MockThirtySixQuestionRepository();
    final calls =
        FakeThirtySixSessionCalls()..snapshots['s1'] = thirtySixEndSnapshot();
    stubThirtySixClose(
      repository,
      fail: closeFails ? 1000 : 0,
      then: () {
        calls.snapshots['s1'] = thirtySixEndSnapshot(status: 'completed');
      },
    );
    stubThirtySixReflections(repository, chapter: reflection);
    if (inviteFails) stubThirtySixInvite(repository, fail: 1000);
    return [
      ...routerScreen(
        null,
        calls: calls,
        repository: repository,
        partnerName: partnerName,
      ).overrides(),
      currentLocaleProvider.overrideWithValue(const Locale('en')),
    ];
  },
  then: (tester) async {
    if (closeFails) {
      expect(find.text('This chapter could not be closed.'), findsOneWidget);
    }
    if (!inviteFails) return;
    // The control: nothing has failed yet.
    expect(find.text(thirtySixInviteFailed), findsNothing);
    await quietly(() async {
      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
    });
    expect(find.text(thirtySixInviteFailed), findsOneWidget);
  },
);

/// The journey's end for s1: with [reflection] when there is one; with
/// [startFails], Play again has been asked for and failed.
ThirtySixShellScreen thirtySixJourneyEnd({
  String? reflection,
  String? partnerName = 'Ama',
  bool startFails = false,
}) => (
  build: () => const ThirtySixJourneyCompletionScreen(sessionId: 's1'),
  overrides: () {
    final repository = MockThirtySixQuestionRepository();
    final calls =
        FakeThirtySixSessionCalls()
          ..snapshots['s1'] = thirtySixEndSnapshot(
            chapter: 3,
            status: 'completed',
          );
    stubThirtySixReflections(repository, journey: reflection);
    if (startFails) {
      when(
        () => repository.getActiveJourney(any()),
      ).thenAnswer((_) async => null);
      when(
        () => repository.createJourney(
          relationshipId: any(named: 'relationshipId'),
        ),
      ).thenAnswer((_) async => thirtySixJourney(id: 'j2'));
      stubThirtySixInvite(repository, fail: 1000);
    }
    return [
      ...thirtySixOverrides(
        repository: repository,
        calls: calls,
        partnerName: partnerName,
      ),
      currentLocaleProvider.overrideWithValue(const Locale('en')),
    ];
  },
  then: (tester) async {
    if (!startFails) return;
    // The control: nothing has failed yet.
    expect(find.text(thirtySixInviteFailed), findsNothing);
    await quietly(() async {
      await tester.tap(find.text(GameStrings.playAgain));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
    });
    expect(find.text(thirtySixInviteFailed), findsOneWidget);
  },
);

/// Both ends, with and without a reflection, with a start that failed, and
/// a chapter that could not be closed.
Map<String, ThirtySixShellScreen> thirtySixCompletionScreens({
  String? partnerName = 'Ama',
}) => {
  'chapter_complete': thirtySixChapterEnd(partnerName: partnerName),
  'chapter_complete_reflection': thirtySixChapterEnd(
    reflection: thirtySixChapterObservation,
    partnerName: partnerName,
  ),
  'chapter_complete_failed': thirtySixChapterEnd(
    partnerName: partnerName,
    inviteFails: true,
  ),
  'chapter_not_closed': thirtySixChapterEnd(
    partnerName: partnerName,
    closeFails: true,
  ),
  'journey_complete': thirtySixJourneyEnd(
    reflection: thirtySixJourneyObservation,
    partnerName: partnerName,
  ),
  'journey_complete_plain': thirtySixJourneyEnd(partnerName: partnerName),
  'journey_complete_failed': thirtySixJourneyEnd(
    reflection: thirtySixJourneyObservation,
    partnerName: partnerName,
    startFails: true,
  ),
};

/// 36 Questions' landing page with Chapter 1 done and Chapter 2 in play,
/// every question answered by the player and five revealed: waiting on the
/// partner, Open game first among the rows.
ThirtySixShellScreen thirtySixLandingWaiting({String? partnerName = 'Ama'}) => (
  build: () => const GameLandingPage(gameType: '36_questions'),
  overrides: () {
    final repository = MockThirtySixQuestionRepository();
    when(
      () => repository.getActiveJourney(any()),
    ).thenAnswer((_) async => thirtySixJourney(completed: 1));
    when(() => repository.getJourneyChapters(any())).thenAnswer(
      (_) async => [
        thirtySixChapter(
          sessionId: 'done-1',
          chapterNumber: 1,
          status: 'completed',
        ),
        thirtySixChapter(chapterNumber: 2),
      ],
    );
    final events = StreamController<void>.broadcast();
    addTearDown(events.close);
    return [
      ...thirtySixOverrides(
        repository: repository,
        calls:
            FakeThirtySixSessionCalls()
              ..snapshots['s1'] = thirtySixSnapshot(
                chapter: 2,
                mine: 12,
                revealed: 5,
              ),
        partnerName: partnerName,
      ),
      thirtySixSilentLive().override,
      hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
    ];
  },
  then: (tester) async {
    expect(find.text('CHAPTER 2 · ALL 12 ANSWERED'), findsOneWidget);
    expect(find.text('Open game'), findsOneWidget);
  },
);

/// The play screen that shows each step of a chapter, by name in
/// [thirtySixPlayScreens].
const Map<ThirtySixStepKind, String> thirtySixStepScreens = {
  ThirtySixStepKind.notFound: 'not_found',
  ThirtySixStepKind.ended: 'ended',
  ThirtySixStepKind.invitation: 'invitation',
  ThirtySixStepKind.invitationSent: 'invitation_sent',
  ThirtySixStepKind.introduction: 'introduction',
  ThirtySixStepKind.question: 'question_empty',
  ThirtySixStepKind.waiting: 'waiting',
  ThirtySixStepKind.reveal: 'reveal',
  ThirtySixStepKind.completion: 'chapter_complete',
};

/// The step the router on screen is on, as it works it out itself: from
/// the chapter as last read and the visit.
({ThirtySixStep step, ThirtySixChapterSnapshot? chapter}) thirtySixStepOn(
  WidgetTester tester, {
  String sessionId = 's1',
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ThirtySixSessionRouterScreen)),
  );
  final chapter =
      container.read(thirtySixChapterSnapshotProvider(sessionId)).valueOrNull;
  return (
    step: thirtySixStepFor(
      chapter,
      container.read(thirtySixVisitProvider(sessionId)),
    ),
    chapter: chapter,
  );
}

/// Every 36 Questions screen a player can reach, settled under reduced
/// motion, by name, with the partner named [partnerName]: the router's
/// own (ended, expired, not found, the gate's error, signed out, loading);
/// the invitation's two faces, with Join failed, and the introduction; the
/// question in each of its states (the tutorial among them); the wait, and
/// once the round is seen; the reveal, and with the partner's answer
/// removed; the chapter's answers; Your journey in progress, complete and
/// ended; both completions, with and without a reflection and with a start
/// that failed, and a chapter that could not be closed; the landing page
/// waiting on the partner.
///
/// One list, so a check meant for every screen cannot miss one that a later
/// task adds to only one of the maps above. Each screen's fakes are made
/// when it is pumped, inside the test, and closed with it. The loading
/// router's read waits on [loadingHold], which the test makes and keeps.
Map<String, ThirtySixShellScreen> thirtySixPlayScreens({
  String? partnerName = 'Ama',
  required Completer<void> loadingHold,
}) => {
  ...thirtySixRouterScreens(),
  'loading': (
    build: () => thirtySixRouter(),
    overrides: () => thirtySixLoadingRouter(loadingHold).overrides(),
    then: null,
  ),
  ...thirtySixInvitationScreens(partnerName: partnerName),
  'invitation_failed': thirtySixInvitationFailed(partnerName: partnerName),
  ...thirtySixWithSignedInNow(
    thirtySixQuestionScreens(partnerName: partnerName),
  ),
  ...thirtySixWaitRevealScreens(partnerName: partnerName),
  'waiting_see_answers': thirtySixSeenAnsweredByEach(
    thirtySixWaitRevealScreens(partnerName: partnerName)['waiting']!,
  ),
  ...thirtySixAnswersScreens(partnerName: partnerName),
  ...thirtySixJourneyScreens(partnerName: partnerName),
  ...thirtySixCompletionScreens(partnerName: partnerName),
  'landing_waiting': thirtySixLandingWaiting(partnerName: partnerName),
};
