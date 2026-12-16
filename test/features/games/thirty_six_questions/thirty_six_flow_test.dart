import 'dart:async';

import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_answer.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_introduction_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_fakes.dart';

/// A chapter played through the session router: from the introduction and
/// the sent invitation to the first question, from a question to the wait
/// or the reveal, from a reveal to the next question, and back in after
/// leaving -- each step drawn from the chapter as read and the visit.
void main() {
  setUpAll(loadGameTestFonts);

  const answer = 'I would, but only for a day.';
  final seenCoach = <String, Object>{GameCoachStore.key('36_questions'): true};

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late FakeThirtySixRoundPoll poll;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    poll = FakeThirtySixRoundPoll();
  });
  tearDown(() => live.close());

  Widget router() => ScreenUtilInit(
    designSize: phone,
    builder: (_, __) => const ThirtySixSessionRouterScreen(sessionId: 's1'),
  );

  /// [visit] is where this visit already stands, as the router holds it.
  Future<void> pumpRouter(
    WidgetTester tester, {
    FakeSoundService? sound,
    ThirtySixVisit? visit,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        router(),
        prefs: await testPrefs(seenCoach),
        sound: sound,
        reduceMotion: true,
        overrides: [
          ...thirtySixOverrides(repository: repository, calls: calls),
          live.override,
          poll.override,
          currentLocaleProvider.overrideWithValue(const Locale('en')),
          if (visit != null)
            thirtySixVisitProvider.overrideWith((ref, sessionId) => visit),
        ],
      ),
    );
    // The gate asks for its read after its first frame.
    await tester.pump();
    // As on a phone: the live channel speaks just after the opening read.
    live.fire();
    await tester.pumpAndSettle();
  }

  /// Submit answer: [then] runs as the server takes it.
  void submitAnswers([FutureOr<void> Function()? then]) {
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        answerText: any(named: 'answerText'),
      ),
    ).thenAnswer((invocation) async {
      await then?.call();
      return ThirtySixQuestionAnswer(
        id: 'a-new',
        roundId: invocation.namedArguments[#roundId] as String,
        userId: 'user-a',
        answerText: answer,
        submittedAt: DateTime.utc(2026, 11, 27),
      );
    });
  }

  Future<void> send(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), answer);
    await tester.pump();
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();
  }

  void verifyNoWrite() {
    verifyNever(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        answerText: any(named: 'answerText'),
      ),
    );
    verifyNever(
      () => repository.useSkip(
        sessionId: any(named: 'sessionId'),
        roundId: any(named: 'roundId'),
        locale: any(named: 'locale'),
      ),
    );
  }

  testWidgets('Begin, and Start answering, lead to the first question', (
    tester,
  ) async {
    calls.snapshots['s1'] = thirtySixJoinedSnapshot();
    await pumpRouter(tester);
    expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);

    await tester.tap(find.text('Begin'));
    await tester.pumpAndSettle();
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    expect(find.text('Question 1 of 12'), findsOneWidget);
    expect(find.text('Question 1?'), findsOneWidget);
    verifyNoWrite();

    await tester.pumpWidget(const SizedBox());
    calls.snapshots['s1'] = thirtySixSentSnapshot();
    final sound = FakeSoundService();
    await pumpRouter(tester, sound: sound);
    expect(find.text('Invitation sent'), findsOneWidget);

    await tester.tap(find.text('Start answering'));
    await tester.pumpAndSettle();
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    expect(find.text('Question 1 of 12'), findsOneWidget);
    expect(find.text('Question 1?'), findsOneWidget);
    expect(sound.played, [AppSound.gameTap]);
    verifyNoWrite();
  });

  testWidgets('a sender with one answer who reopens sees the question, with '
      'no Cancel invitation', (tester) async {
    // Sent, not yet joined, and one question already answered.
    calls.snapshots['s1'] = thirtySixSnapshot(
      chapter: 2,
      status: 'invited',
      viewerStarted: true,
      mine: 1,
    );
    await pumpRouter(tester);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    expect(find.text('Question 2 of 12'), findsOneWidget);
    expect(find.byType(ThirtySixChapterInvitationScreen), findsNothing);
    expect(find.text('Cancel invitation'), findsNothing);
    // The control: the screen's own buttons are there.
    expect(find.text('Submit answer'), findsOneWidget);
  });

  testWidgets('answering first leads to the wait; answering second leads to '
      'the reveal', (tester) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    submitAnswers(() => calls.snapshots['s1'] = thirtySixSnapshot(mine: 5));
    await pumpRouter(tester);
    await send(tester);
    expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
    expect(find.text('Question 5 of 12'), findsOneWidget);
    expect(find.text('Waiting for Ama'), findsOneWidget);
    expect(
      routerContainer(
        tester,
      ).read(thirtySixVisitProvider('s1')).lookingAtRoundId,
      'r5',
    );

    await tester.pumpWidget(const SizedBox());
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    // The partner had already answered: the server reveals it on this one.
    submitAnswers(
      () => calls.snapshots['s1'] = thirtySixSnapshot(mine: 5, revealed: 5),
    );
    final sound = FakeSoundService();
    await pumpRouter(tester, sound: sound);
    await send(tester);
    expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    expect(find.text('Question 5 of 12'), findsOneWidget);
    expect(find.text('Their answer 5'), findsOneWidget);
    // The answer going in, then the reveal, once.
    expect(sound.played, [AppSound.gameAnswer, AppSound.gameReveal]);
  });

  testWidgets('after a reveal, Next shows the next question', (tester) async {
    calls.snapshots['s1'] = thirtySixSnapshot(mine: 5, revealed: 5);
    final sound = FakeSoundService();
    await pumpRouter(
      tester,
      sound: sound,
      visit: const ThirtySixVisit(begun: true, lookingAtRoundId: 'r5'),
    );
    expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    final before = calls.reads.length;

    await tester.tap(find.widgetWithText(GamePrimaryButton, GameStrings.next));
    await tester.pumpAndSettle();
    expect(find.byType(ThirtySixRevealScreen), findsNothing);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    // Next writes nothing and reads nothing: the visit moved on.
    expect(calls.reads, hasLength(before));
    final visit = routerContainer(tester).read(thirtySixVisitProvider('s1'));
    expect(visit.lookingAtRoundId, isNull);
    // Answer ahead: the reveal left is read, and the question now on
    // screen is the one being written.
    expect(visit.readRoundIds, contains('r5'));
    expect(visit.writingRoundId, 'r6');
    expect(visit.begun, isTrue);
    expect(sound.played, [AppSound.gameReveal, AppSound.gameTap]);
    verifyNoWrite();
    expect(find.text('Question 6 of 12'), findsOneWidget);
    expect(find.text('Question 6?'), findsOneWidget);
    // A new question, nothing carried over.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('coming back after leaving the wait lands on the next question, '
      'with the answers one tap away', (tester) async {
    // Round 5 is answered by each now; the player left on its wait.
    calls.snapshots['s1'] = thirtySixSnapshot(mine: 5, revealed: 5);
    await pumpRouter(tester);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    expect(find.text('Question 6 of 12'), findsOneWidget);
    expect(find.text('See answers so far'), findsOneWidget);
  });

  testWidgets('a chapter reopened lands on the viewer\'s first unanswered '
      'question', (tester) async {
    // Answered 1 to 3, none revealed, and a fresh visit: not the
    // introduction, not the wait for 3, but the first not answered.
    final chapter = thirtySixSnapshot(mine: 3);
    calls.snapshots['s1'] = chapter;
    await pumpRouter(tester);
    expect(find.text('Question 4 of 12'), findsOneWidget);
    expect(find.text('Question 4?'), findsOneWidget);
  });

  testWidgets('a player with twelve answers and the partner behind sees the '
      'wait, with Back, never a bare spinner', (tester) async {
    calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 7);
    await pumpRouter(tester);
    expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
    expect(find.text('Question 8 of 12'), findsOneWidget);
    expect(find.bySemanticsLabel(GameStrings.back), findsOneWidget);
    expect(find.byType(ThirtySixQuestionScreen), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('the visit survives the error screen and Try again', (
    tester,
  ) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    submitAnswers(() {
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 5);
      calls.failReads = 1;
    });
    await pumpRouter(tester);
    await send(tester);
    expect(find.text('Something went wrong.'), findsOneWidget);
    expect(find.byType(ThirtySixQuestionScreen), findsNothing);
    expect(
      routerContainer(
        tester,
      ).read(thirtySixVisitProvider('s1')).lookingAtRoundId,
      'r5',
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    // Where the visit says: the wait for the round just answered, not the
    // next question.
    expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
    expect(find.text('Question 5 of 12'), findsOneWidget);
    expect(find.byType(ThirtySixStatusScreen), findsNothing);
  });
}

ProviderContainer routerContainer(WidgetTester tester) =>
    ProviderScope.containerOf(
      tester.element(find.byType(ThirtySixSessionRouterScreen)),
    );
