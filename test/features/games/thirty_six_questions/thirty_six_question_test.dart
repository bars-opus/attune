import 'dart:async';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_answer_field.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_answer.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import '../platform/support/route_recorder.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_account.dart';
import 'support/thirty_six_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// 36 Questions' question: what it says, Submit answer and Skip question
/// through the write gate, what is known about the partner, the partner
/// moving while an answer is half typed, the tutorial, the sounds, the
/// older route, and how it reads and fits with the keyboard up.
void main() {
  setUpAll(loadGameTestFonts);

  const answer = 'I would, but only for a day.';
  const sendFailed = 'Your answer could not be sent. Try again.';
  const skipFailed = 'The question could not be skipped. Try again.';
  const amaSees = 'Ama sees your answer once you have each answered.';
  const amaAnswered = 'Ama has answered this one.';
  const amaAlready = 'Ama has already answered this one.';
  const swapped = 'This question was swapped. Your words are still here.';
  const noSkips = 'No skips left. You share two per chapter.';
  const shortTitle = 'Short answer';
  const shortMessage =
      'Your answer is quite short. A sentence or two is enough.\n\n'
      'Do you want to submit it anyway?';
  const skipTitle = 'Skip this question?';
  const stepOne = 'Read the question. There is no clock.';
  const stepTwo = 'Write your answer. A sentence or two is enough.';
  const stepThree =
      'Ama answers the same question. You see each other\'s answers once '
      'you have each answered.';
  final seenCoach = <String, Object>{GameCoachStore.key('36_questions'): true};

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late FakeThirtySixRoundPoll poll;
  late int submitCalls;
  late int skipCalls;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    poll = FakeThirtySixRoundPoll();
    submitCalls = 0;
    skipCalls = 0;
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
  });
  tearDown(() => live.close());

  /// [signedInNow]: user-a is the account signed in now (the clients
  /// these tests use have no account of their own to ask).
  List<Override> overrides({
    String? partnerName = 'Ama',
    String locale = 'en',
    bool signedInNow = true,
    List<Override> extra = const [],
  }) => [
    ...thirtySixOverrides(
      repository: repository,
      calls: calls,
      partnerName: partnerName,
      signedInNow: signedInNow,
    ),
    live.override,
    // The wait's poll is answered: the client above fails every read.
    poll.override,
    currentLocaleProvider.overrideWithValue(Locale(locale)),
    if (signedInNow) _signedInNow,
    ...extra,
  ];

  Widget router() => ScreenUtilInit(
    designSize: phone,
    builder: (_, __) => const ThirtySixSessionRouterScreen(sessionId: 's1'),
  );

  /// The router alone, settled. [stored] is what the phone has kept: the
  /// tutorial seen, unless told otherwise.
  Future<void> pumpRouter(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    FakeSoundService? sound,
    Map<String, Object>? stored,
    String locale = 'en',
    ThemeData? theme,
    Size size = phone,
    bool reduceMotion = true,
  }) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameHost(
        router(),
        prefs: await testPrefs(stored ?? seenCoach),
        sound: sound,
        reduceMotion: reduceMotion,
        theme: theme,
        overrides: overrides(partnerName: partnerName, locale: locale),
      ),
    );
    // The gate asks for its read after its first frame.
    await tester.pump();
    // As on a phone: the live channel speaks just after the opening read.
    live.fire();
    await tester.pumpAndSettle();
  }

  /// Submit answer: counted, then [answer] (which may throw).
  void submitAnswers([FutureOr<void> Function()? answer]) {
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        answerText: any(named: 'answerText'),
      ),
    ).thenAnswer((invocation) async {
      submitCalls++;
      await answer?.call();
      return ThirtySixQuestionAnswer(
        id: 'a-new',
        roundId: invocation.namedArguments[#roundId] as String,
        userId: 'user-a',
        answerText: invocation.namedArguments[#answerText] as String,
        submittedAt: DateTime.utc(2026, 11, 27),
      );
    });
  }

  /// Skip question: counted, then [answer] (which may throw).
  void skipAnswers([FutureOr<void> Function()? answer]) {
    when(
      () => repository.useSkip(
        sessionId: any(named: 'sessionId'),
        roundId: any(named: 'roundId'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async {
      skipCalls++;
      await answer?.call();
      return {
        'canonical_question_id': 'q-new',
        'question_text': thirtySixSwappedQuestion,
        'skips_used': 1,
      };
    });
  }

  /// The chapter as the server has it after the viewer answered round 5:
  /// first ([revealed] false) or second.
  ThirtySixChapterSnapshot answered({bool revealed = false}) =>
      thirtySixSnapshot(mine: 5, revealed: revealed ? 5 : 0);

  /// Round 5 skipped: a new question on it, one skip used.
  ThirtySixChapterSnapshot skipped() => thirtySixChanged(
    thirtySixQuestionSnapshot(),
    number: 5,
    question: thirtySixSwappedQuestion,
    skipsUsed: 1,
  );

  Finder field() => find.byType(TextField);
  String typed(WidgetTester tester) =>
      tester.widget<TextField>(field()).controller!.text;
  GamePrimaryButton submit(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(
        find.widgetWithText(GamePrimaryButton, 'Submit answer'),
      );
  GameSecondaryButton skip(WidgetTester tester) =>
      tester.widget<GameSecondaryButton>(
        find.widgetWithText(GameSecondaryButton, 'Skip question'),
      );
  ProviderContainer routerContainer(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      );

  Future<void> type(WidgetTester tester, [String text = answer]) async {
    await tester.enterText(field(), text);
    await tester.pump();
  }

  /// Skip question, then the dialog's Skip.
  Future<void> skipAndConfirm(WidgetTester tester) async {
    await tester.tap(find.text('Skip question'));
    await tester.pumpAndSettle();
    expect(find.text(skipTitle), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump();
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

  group('what it shows', () {
    testWidgets('the question, the field and both buttons, under the header', (
      tester,
    ) async {
      await pumpRouter(tester);

      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      // The header: the chapter small above, the question bold below.
      expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
      expect(find.text('Question 5 of 12'), findsOneWidget);
      expect(
        tester.getRect(find.text('Chapter 1: Warm Up')).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Question 5 of 12')).top),
      );
      expect(find.text('Question 5?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ThirtySixQuestionCard),
          matching: find.text('Question 5?'),
        ),
        findsOneWidget,
      );
      expect(find.text('Your answer'), findsOneWidget);
      expect(find.text('A sentence or two is enough...'), findsOneWidget);
      expect(find.text('0/400'), findsOneWidget);
      expect(find.text(amaSees), findsOneWidget);
      expect(find.text('Submit answer'), findsOneWidget);
      expect(find.text('Skip question'), findsOneWidget);
      // Submit over Skip.
      expect(
        tester.getRect(find.text('Submit answer')).bottom,
        lessThan(tester.getRect(find.text('Skip question')).top),
      );
      // The way out.
      expect(find.bySemanticsLabel(GameStrings.back), findsOneWidget);
      // Never the old lines: "waiting" meant the opposite, and "both".
      expect(find.textContaining('waiting'), findsNothing);
      expect(find.textContaining('both'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an unknown partner is "your partner" in every sentence here', (
      tester,
    ) async {
      for (final name in <String?>[null, '', 'Partner']) {
        await tester.pumpWidget(const SizedBox());
        calls.snapshots['s1'] = thirtySixQuestionSnapshot();
        calls.partnerAnswered = true;
        await pumpRouter(tester, partnerName: name, stored: const {});
        expect(
          find.text(
            'Your partner sees your answer once you have each answered.',
          ),
          findsOneWidget,
          reason: '$name',
        );
        expect(
          find.text('Your partner has answered this one.'),
          findsOneWidget,
          reason: '$name',
        );
        // The tutorial's last step names the partner too.
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Your partner answers the same question. You see each other\'s '
            'answers once you have each answered.',
          ),
          findsOneWidget,
          reason: '$name',
        );
        expect(find.textContaining('Partner'), findsNothing, reason: '$name');
      }

      // The server's refusal of a skip, too.
      await tester.pumpWidget(const SizedBox());
      calls.partnerAnswered = null;
      skipAnswers(
        () =>
            throw const PostgrestException(
              message: 'partner_answered',
              code: '22023',
            ),
      );
      await pumpRouter(tester, partnerName: 'Partner');
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('Your partner has already answered this one.'),
        findsOneWidget,
      );
      expect(find.textContaining('Partner'), findsNothing);
    });
  });

  group('Submit answer', () {
    testWidgets('Submit answer enables as the player types', (tester) async {
      await pumpRouter(tester);
      // The control: nothing typed, nothing to send.
      expect(submit(tester).onTap, isNull);

      await type(tester, 'Yes, I would.');
      expect(submit(tester).onTap, isNotNull);
      expect(find.text('13/400'), findsOneWidget);

      // Spaces alone are nothing to send.
      await type(tester, '   ');
      expect(submit(tester).onTap, isNull);
    });

    testWidgets('a short answer asks first, readably in a light app', (
      tester,
    ) async {
      submitAnswers();
      await pumpRouter(tester, theme: AppTheme.lightTheme);
      await type(tester, 'Yes.');

      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expectDialogReadable(tester, [
        shortTitle,
        shortMessage,
        'Keep writing',
        'Submit anyway',
      ]);

      await tester.tap(find.text('Keep writing'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      verifyNoWrite();
      expect(typed(tester), 'Yes.');
      expect(submit(tester).onTap, isNotNull);
      expect(find.text(sendFailed), findsNothing);

      // The control: Submit anyway sends it.
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit anyway'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
    });

    testWidgets('a partner\'s skip while Short answer is up: Submit anyway '
        'sends nothing', (tester) async {
      submitAnswers();
      await pumpRouter(tester);
      await type(tester, 'Yes.');
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(find.text(shortTitle), findsOneWidget);

      // The partner's skip lands while the dialog is up: the question
      // behind it is a new one.
      calls.snapshots['s1'] = skipped();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(find.text(shortTitle), findsOneWidget);

      await tester.tap(find.text('Submit anyway'));
      await tester.pumpAndSettle();
      verifyNoWrite();
      // The player is on the new question, with their words and the notice.
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(typed(tester), 'Yes.');
      expect(find.text(swapped), findsOneWidget);
      expect(submit(tester).onTap, isNotNull);

      // The control: the same tap with no swap sends once.
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit anyway'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
    });

    testWidgets('an answer of twenty characters or more is sent without '
        'asking', (tester) async {
      submitAnswers();
      await pumpRouter(tester);
      await type(tester, 'Twenty characters ok');
      expect('Twenty characters ok'.length, 20);

      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      expect(find.text(shortTitle), findsNothing);
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
    });

    testWidgets('sending saves the answer once and re-reads the chapter, '
        'without navigating', (tester) async {
      submitAnswers(() => calls.snapshots['s1'] = answered());
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(seenCoach),
          overrides: overrides(),
          home: _still(router()),
        ),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      final before = calls.reads.length;

      await type(tester, '  $answer  ');
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();

      verify(
        () => repository.submitAnswer(
          roundId: 'r5',
          userId: 'user-a',
          answerText: answer,
        ),
      ).called(1);
      expect(calls.reads, hasLength(before + 1));
      // The router drew the wait; nothing was pushed.
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(find.textContaining('opened:'), findsNothing);
      final goRouter = GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      );
      expect(goRouter.routerDelegate.currentConfiguration.uri.toString(), '/');
      expect(goRouter.canPop(), isFalse);
    });

    testWidgets('two taps on Submit send once', (tester) async {
      final sending = Completer<void>();
      submitAnswers(() => sending.future);
      await pumpRouter(tester);
      await type(tester);

      // In the same frame: only the gate refuses the second.
      await tester.tap(find.text('Submit answer'));
      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      expect(submitCalls, 1);
      expect(submit(tester).busy, isTrue);

      calls.snapshots['s1'] = answered();
      sending.complete();
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
    });

    testWidgets('a send that fails says so, re-reads nothing, keeps the '
        'words, and can be sent again', (tester) async {
      var fail = true;
      submitAnswers(() {
        if (fail) throw Exception('offline');
        calls.snapshots['s1'] = answered();
      });
      await pumpRouter(tester);
      await type(tester);
      // The control: nothing has failed yet.
      expect(find.text(sendFailed), findsNothing);
      final before = calls.reads.length;
      final landed = routerContainer(
        tester,
      ).read(gameWriteLandedProvider('s1'));

      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
      expect(find.text(sendFailed), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.text('Something went wrong.'), findsNothing);
      // Nothing the router watches was read again or marked.
      expect(calls.reads, hasLength(before));
      expect(
        routerContainer(tester).read(gameWriteLandedProvider('s1')),
        landed,
      );
      // The words are still there, and Submit works again.
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(typed(tester), answer);
      expect(submit(tester).busy, isFalse);
      expect(submit(tester).onTap, isNotNull);
      expect(skip(tester).onTap, isNotNull);

      fail = false;
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 2);
      // The control: after a success the chapter is read again.
      expect(calls.reads, hasLength(before + 1));
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
    });

    testWidgets('a send that worked keeps the field and both buttons quiet '
        'until the chapter is back', (tester) async {
      final reread = Completer<void>();
      submitAnswers(() {
        calls.snapshots['s1'] = answered();
        calls.hold = reread;
      });
      skipAnswers();
      await pumpRouter(tester);
      await type(tester);

      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      await tester.pump();
      expect(submitCalls, 1);
      // In, and the chapter is being read again: still the question.
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(submit(tester).busy, isTrue);
      expect(skip(tester).onTap, isNull);
      expect(tester.widget<TextField>(field()).readOnly, isTrue);

      // Nothing takes a tap.
      await tester.tap(find.text('Skip question'));
      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      await tester.pump();
      expect(find.text(skipTitle), findsNothing);
      expect(submitCalls, 1);
      expect(skipCalls, 0);

      calls.hold = null;
      reread.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(submitCalls, 1);
    });

    testWidgets('a send that worked, read again and failing: the error, not '
        'the question', (tester) async {
      submitAnswers(() {
        calls.snapshots['s1'] = answered();
        calls.failReads = 1;
      });
      await pumpRouter(tester);
      await type(tester);

      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(ThirtySixQuestionScreen), findsNothing);
      expect(find.text('Submit answer'), findsNothing);
      expect(find.text('Skip question'), findsNothing);

      // The visit survived: the wait for the round just answered.
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(find.text('Question 5 of 12'), findsOneWidget);
      expect(submitCalls, 1);
    });

    testWidgets('a send that worked, read again and still the question: '
        'Submit takes a tap again', (tester) async {
      // The server took it and the read does not show it yet: the screen
      // is the player's again.
      submitAnswers();
      await pumpRouter(tester);
      await type(tester);

      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(submit(tester).busy, isFalse);
      expect(skip(tester).onTap, isNotNull);

      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 2);
    });

    testWidgets('sending plays the answer sound, and respects the switch', (
      tester,
    ) async {
      submitAnswers(() => calls.snapshots['s1'] = answered());
      final sound = FakeSoundService();
      await pumpRouter(tester, sound: sound);
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(sound.played, [AppSound.gameAnswer]);

      // The control: with sound switched off, the same send is silent.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixQuestionSnapshot();
      final silent = FakeSoundService();
      await pumpRouter(
        tester,
        sound: silent,
        stored: {...seenCoach, GamePrefsNotifier.soundKey: false},
      );
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 2);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(silent.played, isEmpty);
    });

    testWidgets('a send that fails plays nothing', (tester) async {
      submitAnswers(() => throw Exception('offline'));
      final sound = FakeSoundService();
      await pumpRouter(tester, sound: sound);
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
      expect(find.text(sendFailed), findsOneWidget);
      expect(sound.played, isEmpty);
    });
  });

  group('the partner', () {
    testWidgets('the partner\'s answer is read from the round state, and '
        're-read on return', (tester) async {
      calls.partnerAnswered = false;
      await pumpRouter(tester);
      expect(calls.partnerReads, isNotEmpty);
      expect(calls.partnerReads, everyElement('s1'));
      // False says nothing: the player may be ahead of the partner.
      expect(find.text(amaAnswered), findsNothing);
      expect(find.textContaining('has not answered'), findsNothing);
      // The control: Skip is offered.
      expect(find.text('Skip question'), findsOneWidget);
      // Nothing was thrown out of the screen.
      expect(tester.takeException(), isNull);

      // Away; the partner answers.
      final asked = calls.partnerReads.length;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      calls.partnerAnswered = true;
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(calls.partnerReads.length, greaterThan(asked));
      expect(find.text(amaAnswered), findsOneWidget);
      expect(find.text('Skip question'), findsNothing);
    });

    testWidgets('the partner\'s answer is read again when the chapter is', (
      tester,
    ) async {
      calls.partnerAnswered = null;
      await pumpRouter(tester);
      expect(find.text(amaAnswered), findsNothing);

      calls.partnerAnswered = true;
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(amaAnswered), findsOneWidget);
    });

    testWidgets('Skip is not offered once the partner is known to have '
        'answered', (tester) async {
      // The control: not known (the read failed), Skip is offered and
      // nothing is said about the partner.
      calls.partnerAnswered = null;
      await pumpRouter(tester);
      expect(find.text('Skip question'), findsOneWidget);
      expect(find.text(amaAnswered), findsNothing);

      await tester.pumpWidget(const SizedBox());
      calls.partnerAnswered = true;
      await pumpRouter(tester);
      expect(find.text(amaAnswered), findsOneWidget);
      expect(find.text('Skip question'), findsNothing);
      // Submit is still there.
      expect(find.text('Submit answer'), findsOneWidget);
    });

    testWidgets('a partner\'s move while an answer is half typed keeps the '
        'words', (tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          router(),
          prefs: await testPrefs(seenCoach),
          reduceMotion: true,
          overrides: overrides(),
        ),
      );
      // The live event straight after the first pump.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);

      await tester.tap(field());
      await tester.pump();
      await type(tester, 'I would like to be');
      final controller = tester.widget<TextField>(field()).controller!;
      controller.selection = const TextSelection.collapsed(offset: 7);
      await tester.pump();
      final before = calls.reads.length;

      // A move of the partner's that changes nothing about this round.
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 1));
      expect(typed(tester), 'I would like to be');
      expect(
        tester.widget<TextField>(field()).controller!.selection,
        const TextSelection.collapsed(offset: 7),
      );
      expect(tester.widget<TextField>(field()).focusNode!.hasFocus, isTrue);
      expect(find.text(swapped), findsNothing);
      verifyNoWrite();
    });

    testWidgets('a partner\'s move whose read fails keeps the question, the '
        'words and both buttons', (tester) async {
      await pumpRouter(tester);
      await type(tester, 'Half typed');
      final before = calls.reads.length;

      calls.failReads = 1;
      live.fire();
      await tester.pumpAndSettle();
      // The control: the chapter was asked for, and the read failed.
      expect(calls.reads, hasLength(before + 1));
      expect(calls.failReads, 0);
      expect(find.text('Something went wrong.'), findsNothing);
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(find.text('Question 5?'), findsOneWidget);
      expect(typed(tester), 'Half typed');
      expect(submit(tester).onTap, isNotNull);
      expect(skip(tester).onTap, isNotNull);
    });

    testWidgets('the partner skipping while an answer is typed keeps the '
        'words, says the question changed, and sends nothing', (tester) async {
      submitAnswers();
      await pumpRouter(tester);
      await type(tester, 'Half of what I wanted to say');
      // The control: before the skip, no notice.
      expect(find.text(swapped), findsNothing);

      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        number: 5,
        question: thirtySixSwappedQuestion,
        skipsUsed: 1,
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(find.text('Question 5?'), findsNothing);
      expect(typed(tester), 'Half of what I wanted to say');
      expect(find.text(swapped), findsOneWidget);
      verifyNoWrite();
      // Submit stays: the player decides.
      expect(submit(tester).onTap, isNotNull);

      // Sent once they have seen it: to this round, the words as typed.
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      verify(
        () => repository.submitAnswer(
          roundId: 'r5',
          userId: 'user-a',
          answerText: 'Half of what I wanted to say',
        ),
      ).called(1);
    });

    testWidgets('after the partner\'s skip, typing again clears the notice', (
      tester,
    ) async {
      await pumpRouter(tester);
      await type(tester, 'Half of what I wanted to say');
      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        number: 5,
        question: thirtySixSwappedQuestion,
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(swapped), findsOneWidget);

      await type(tester, 'Half of what I wanted to say, and more');
      expect(find.text(swapped), findsNothing);
    });

    testWidgets('a partner\'s skip with nothing typed says nothing', (
      tester,
    ) async {
      await pumpRouter(tester);
      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        number: 5,
        question: thirtySixSwappedQuestion,
      );
      live.fire();
      await tester.pumpAndSettle();
      // The control: the question did change.
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(find.text(swapped), findsNothing);
      expect(typed(tester), isEmpty);
    });
  });

  group('Skip question', () {
    testWidgets('a skipped question is replaced, and the field is empty', (
      tester,
    ) async {
      skipAnswers(() => calls.snapshots['s1'] = skipped());
      final sound = FakeSoundService();
      await pumpRouter(tester, sound: sound);
      await type(tester);
      final before = calls.reads.length;

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      verify(
        () => repository.useSkip(sessionId: 's1', roundId: 'r5', locale: 'en'),
      ).called(1);
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(find.text('Question 5?'), findsNothing);
      // Still Question 5: the round is the same, its question new.
      expect(find.text('Question 5 of 12'), findsOneWidget);
      expect(typed(tester), isEmpty);
      // The player's own skip is no surprise to them.
      expect(find.text(swapped), findsNothing);
      expect(find.text('Question replaced'), findsNothing);
      expect(sound.played, [AppSound.gameTap]);
    });

    testWidgets('a skip the server refuses because the partner answered says '
        'so, and is not called a failure', (tester) async {
      submitAnswers();
      skipAnswers(
        () =>
            throw const PostgrestException(
              message: 'partner_answered',
              code: '22023',
            ),
      );
      await pumpRouter(tester);
      // The control: before, Skip is offered and nothing said.
      expect(find.text('Skip question'), findsOneWidget);
      expect(find.text(amaAnswered), findsNothing);
      await type(tester);
      final before = calls.reads.length;
      final asked = calls.partnerReads.length;

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text(amaAlready), findsOneWidget);
      expect(find.text(amaAnswered), findsOneWidget);
      expect(find.text('Skip question'), findsNothing);
      expect(find.text(skipFailed), findsNothing);
      expect(find.textContaining('partner_answered'), findsNothing);
      // Nothing was read again.
      expect(calls.reads, hasLength(before));
      expect(calls.partnerReads, hasLength(asked));
      expect(typed(tester), answer);

      // Submit still works.
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
    });

    testWidgets('a skip the server refuses because none are left says no '
        'skips are left, and is not called a failure', (tester) async {
      // The partner used the last skip since this chapter was read.
      skipAnswers(
        () => throw const PostgrestException(message: 'No skips remaining'),
      );
      await pumpRouter(tester);
      await type(tester);
      final before = calls.reads.length;

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text(noSkips), findsOneWidget);
      expect(find.text(skipFailed), findsNothing);
      expect(find.textContaining('remaining'), findsNothing);
      // Skip stays as it is for no skips left; nothing was read again.
      expect(find.text('Skip question'), findsOneWidget);
      expect(calls.reads, hasLength(before));
      expect(typed(tester), answer);
    });

    testWidgets('after the server said no skips are left, a second Skip says '
        'so without asking or calling it', (tester) async {
      skipAnswers(
        () => throw const PostgrestException(message: 'No skips remaining'),
      );
      await pumpRouter(tester);
      // The control: before the refusal, Skip asks.
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text(noSkips), findsOneWidget);

      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expect(find.text(skipTitle), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(skipCalls, 1);
      expect(find.text(noSkips), findsOneWidget);
    });

    testWidgets('another refusal of the skip is still a failure', (
      tester,
    ) async {
      skipAnswers(
        () =>
            throw const PostgrestException(
              message: 'Active 36 Questions chapter not found',
            ),
      );
      await pumpRouter(tester);
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(find.text(skipFailed), findsOneWidget);
      expect(find.text(noSkips), findsNothing);
      expect(find.textContaining('not found'), findsNothing);
    });

    testWidgets('a skip works before the partner has joined', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'invited',
        viewerStarted: true,
        mine: 4,
      );
      skipAnswers();
      await pumpRouter(tester);
      expect(find.text('Question 5?'), findsOneWidget);

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      verify(
        () => repository.useSkip(sessionId: 's1', roundId: 'r5', locale: 'en'),
      ).called(1);
    });

    testWidgets('two taps on Skip ask once and skip once', (tester) async {
      final skipping = Completer<void>();
      skipAnswers(() => skipping.future);
      await pumpRouter(tester);

      // In the same frame. The first tap puts the dialog up over the
      // button, so a second pointer tap cannot reach it in that frame: the
      // button's own handler is called twice instead, as a second tap
      // landing before the dialog is drawn would.
      final onTap = skip(tester).onTap!;
      onTap();
      onTap();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('Skip'));
      // The skip is held; the dialog has gone.
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);

      calls.snapshots['s1'] = skipped();
      skipping.complete();
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
    });

    testWidgets('Cancel in the skip question writes nothing, and both '
        'buttons stay live', (tester) async {
      skipAnswers();
      await pumpRouter(tester, theme: AppTheme.lightTheme);
      await type(tester);
      final before = calls.reads.length;

      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expectDialogReadable(tester, [
        skipTitle,
        'A replacement question will be selected. You have 2 skips remaining.',
        'Cancel',
        'Skip',
      ]);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNoWrite();
      expect(calls.reads, hasLength(before));
      expect(find.text(skipFailed), findsNothing);
      expect(typed(tester), answer);
      expect(submit(tester).onTap, isNotNull);
      expect(submit(tester).busy, isFalse);
      expect(skip(tester).onTap, isNotNull);

      // The control: asked again, Skip goes through.
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
    });

    testWidgets('a partner\'s skip while Skip this question? is up: '
        'confirming skips nothing', (tester) async {
      skipAnswers();
      await pumpRouter(tester);
      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expect(find.text(skipTitle), findsOneWidget);

      calls.snapshots['s1'] = skipped();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(find.text(skipTitle), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(skipCalls, 0);
      verifyNoWrite();
      expect(skip(tester).onTap, isNotNull);

      // The control: asked again on the new question, Skip goes through.
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
    });

    testWidgets('with no skips left after a failed send, it says so in place '
        'of the old failure', (tester) async {
      submitAnswers(() => throw Exception('offline'));
      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        skipsUsed: 2,
      );
      await pumpRouter(tester);
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      // The control: the send's failure is said first.
      expect(find.text(sendFailed), findsOneWidget);

      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expect(find.text(noSkips), findsOneWidget);
      expect(find.text(sendFailed), findsNothing);
      expect(find.text(skipTitle), findsNothing);
      verifyNever(
        () => repository.useSkip(
          sessionId: any(named: 'sessionId'),
          roundId: any(named: 'roundId'),
          locale: any(named: 'locale'),
        ),
      );
    });

    testWidgets('one skip left says so', (tester) async {
      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        skipsUsed: 1,
      );
      await pumpRouter(tester);
      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'A replacement question will be selected. You have 1 skip remaining.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('with no skips left it says so and asks nothing', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        skipsUsed: 2,
      );
      skipAnswers();
      await pumpRouter(tester);
      // The control: nothing said before the tap.
      expect(find.text(noSkips), findsNothing);
      final before = calls.reads.length;

      await tester.tap(find.text('Skip question'));
      await tester.pumpAndSettle();
      expect(find.text(noSkips), findsOneWidget);
      expect(find.text(skipTitle), findsNothing);
      verifyNoWrite();
      expect(calls.reads, hasLength(before));
      expect(submit(tester).busy, isFalse);
    });

    testWidgets('a skip sends the app\'s language', (tester) async {
      skipAnswers();
      await pumpRouter(tester, locale: 'fr');
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      verify(
        () => repository.useSkip(sessionId: 's1', roundId: 'r5', locale: 'fr'),
      ).called(1);
    });

    testWidgets('a skip that fails says so, re-reads nothing, and can be '
        'tried again', (tester) async {
      var fail = true;
      skipAnswers(() {
        if (fail) throw Exception('offline');
        calls.snapshots['s1'] = skipped();
      });
      await pumpRouter(tester);
      await type(tester);
      expect(find.text(skipFailed), findsNothing);
      final before = calls.reads.length;
      final landed = routerContainer(
        tester,
      ).read(gameWriteLandedProvider('s1'));

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text(skipFailed), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.text('Question 5?'), findsOneWidget);
      expect(calls.reads, hasLength(before));
      expect(
        routerContainer(tester).read(gameWriteLandedProvider('s1')),
        landed,
      );
      expect(typed(tester), answer);
      expect(skip(tester).onTap, isNotNull);
      expect(submit(tester).onTap, isNotNull);
      expect(tester.takeException(), isNull);

      fail = false;
      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 2);
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
    });

    testWidgets('a skip that worked keeps the field and both buttons quiet '
        'until the chapter is back', (tester) async {
      final reread = Completer<void>();
      submitAnswers();
      skipAnswers(() {
        calls.snapshots['s1'] = skipped();
        calls.hold = reread;
      });
      await pumpRouter(tester);
      await type(tester);

      await skipAndConfirm(tester);
      // The re-read is held; the dialog has gone.
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text('Question 5?'), findsOneWidget);
      expect(submit(tester).onTap, isNull);
      expect(skip(tester).onTap, isNull);
      expect(tester.widget<TextField>(field()).readOnly, isTrue);
      // The quieter button's write shows its ring above the buttons.
      expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);

      await tester.tap(find.text('Submit answer'));
      await tester.tap(find.text('Skip question'));
      await tester.pump();
      await tester.pump();
      expect(find.text(skipTitle), findsNothing);
      expect(submitCalls, 0);
      expect(skipCalls, 1);

      calls.hold = null;
      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(skip(tester).onTap, isNotNull);
    });

    testWidgets('a skip that worked, read again and failing: the error, not '
        'the question', (tester) async {
      skipAnswers(() {
        calls.snapshots['s1'] = skipped();
        calls.failReads = 1;
      });
      await pumpRouter(tester);

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Skip question'), findsNothing);
      expect(find.text('Submit answer'), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(thirtySixSwappedQuestion), findsOneWidget);
      expect(skipCalls, 1);
    });

    testWidgets('a skip that worked, read again and still the same question: '
        'the buttons take a tap again', (tester) async {
      skipAnswers();
      await pumpRouter(tester);

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 1);
      expect(find.text('Question 5?'), findsOneWidget);
      expect(find.bySemanticsLabel(GameStrings.working), findsNothing);
      expect(skip(tester).onTap, isNotNull);

      await skipAndConfirm(tester);
      await tester.pumpAndSettle();
      expect(skipCalls, 2);
    });
  });

  group('a second account on the same phone', () {
    testWidgets('after an account switch, Submit sends as the account signed '
        'in now', (tester) async {
      // The game's id providers at their production bodies: the cached id
      // is read while user-a is signed in; then user-b signs in, in the same
      // app run, and opens the same chapter.
      final account = ThirtySixSwitchingAccount();
      when(
        () => repository.getPartnerName(any(), any()),
      ).thenAnswer((_) async => 'Ama');
      submitAnswers();
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          router(),
          prefs: await testPrefs(seenCoach),
          reduceMotion: true,
          overrides: [
            ...thirtySixOverrides(
              repository: repository,
              calls: calls,
              account: account,
            ),
            live.override,
            currentLocaleProvider.overrideWithValue(const Locale('en')),
          ],
        ),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(routerContainer(tester).read(currentUserIdProvider), 'user-a');

      account.userId = 'user-b';
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      verify(
        () => repository.submitAnswer(
          roundId: 'r5',
          userId: 'user-b',
          answerText: answer,
        ),
      ).called(1);
      verifyNever(
        () => repository.submitAnswer(
          roundId: any(named: 'roundId'),
          userId: 'user-a',
          answerText: any(named: 'answerText'),
        ),
      );
    });
  });

  group('the words kept while typing', () {
    testWidgets('words typed by one account are never shown to another on '
        'the same phone', (tester) async {
      useSurface(tester, phone);
      // The client's account changes, as Supabase's does on a sign-out and
      // a sign-in. The game's two id providers keep their production
      // bodies: each reads the account once and keeps it for the app run.
      final auth = _SwitchingAuth();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await testPrefs(seenCoach),
          ),
          soundServiceProvider.overrideWithValue(FakeSoundService()),
          hapticsProvider.overrideWithValue(FakeHaptics()),
          // Who is signed in now is asked of the client, as in production.
          ...overrides(signedInNow: false),
          // The last override of a provider is the one kept.
          supabaseClientProvider.overrideWithValue(_SwitchingClient(auth)),
          currentUserIdProvider.overrideWith(
            (ref) => ref.read(supabaseClientProvider).auth.currentUser?.id,
          ),
          hub.currentUserIdProvider.overrideWith(
            (ref) => ref.read(supabaseClientProvider).auth.currentUser?.id,
          ),
        ],
      );
      addTearDown(container.dispose);
      Widget host(Widget child) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(fontFamily: 'Roboto'),
          builder:
              (context, app) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: app!,
              ),
          home: child,
        ),
      );
      Future<void> open() async {
        await tester.pumpWidget(host(router()));
        // The gate asks for its read after its first frame.
        await tester.pump();
        live.fire();
        await tester.pumpAndSettle();
        expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      }

      Future<void> leave() async {
        await tester.pumpWidget(host(const SizedBox()));
        await tester.pumpAndSettle();
      }

      await open();
      await type(tester, 'Words only user-a typed, never sent');
      await leave();

      // The control: user-a coming back to the round finds their words.
      await open();
      expect(typed(tester), 'Words only user-a typed, never sent');
      await leave();

      // user-a signs out and their partner signs in, in the same app run:
      // the same session, the same round open. The game's cached id still
      // says user-a; the client says user-b.
      auth.userId = 'user-b';
      expect(container.read(currentUserIdProvider), 'user-a');
      await open();
      // The router, opening, follows the account signed in now.
      expect(container.read(currentUserIdProvider), 'user-b');
      expect(find.text('Question 5?'), findsOneWidget);
      expect(typed(tester), isEmpty);
      expect(find.text(swapped), findsNothing);
    });

    testWidgets('words typed on one question are kept when another question '
        'of the chapter is typed on', (tester) async {
      // Five answered: Question 6 is open.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 5);
      await pumpRouter(tester);
      expect(find.text('Question 6?'), findsOneWidget);
      await type(tester, 'Words for Question 6, not yet sent');

      // The answer to Question 4 removed (from See answers so far): the
      // game reopens Question 4, and the player types there.
      calls.snapshots['s1'] = thirtySixSnapshot(
        rounds: [
          for (var number = 1; number <= 12; number++)
            thirtySixRoundView(
              number: number,
              mine: number <= 5 && number != 4,
              myAnswerRemoved: number == 4,
            ),
        ],
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('Question 4?'), findsOneWidget);
      expect(typed(tester), isEmpty);
      await type(tester, 'Words for Question 4');

      // Question 4 answered again: back on Question 6, its words are there.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 5);
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('Question 6?'), findsOneWidget);
      expect(typed(tester), 'Words for Question 6, not yet sent');
      expect(find.text(swapped), findsNothing);
    });

    testWidgets('a chapter that has ended drops the words kept for it', (
      tester,
    ) async {
      await pumpRouter(tester);
      await type(tester);
      final container = routerContainer(tester);
      // The control: the words are kept while the chapter is in play.
      expect(
        container.read(thirtySixAnswerDraftProvider('s1'))?['r5']?.text,
        answer,
      );

      calls.snapshots['s1'] = thirtySixChanged(
        thirtySixQuestionSnapshot(),
        status: 'abandoned',
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('This chapter has ended'), findsOneWidget);
      expect(container.read(thirtySixAnswerDraftProvider('s1')), isNull);
    });
  });

  group('See answers so far', () {
    testWidgets('See answers so far shows once a round is revealed, and opens '
        'the chapter\'s answers', (tester) async {
      // The control: none revealed, nothing to open.
      await pumpRouter(tester);
      expect(find.text('Question 5?'), findsOneWidget);
      expect(find.text('See answers so far'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 4, revealed: 3);
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(seenCoach),
          overrides: overrides(),
          home: _still(router()),
          routes: [
            GoRoute(
              path: RouteNames.thirtySixChapterHistory,
              name: 'thirtySixChapterHistory',
              builder: (_, state) {
                final args = state.extra! as ({String sessionId, int chapter});
                return Scaffold(
                  body: Text(
                    'opened:thirtySixChapterHistory:'
                    '${args.sessionId}:${args.chapter}',
                  ),
                );
              },
            ),
          ],
        ),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('Question 5?'), findsOneWidget);

      await tester.ensureVisible(find.text('See answers so far'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('See answers so far'));
      await tester.pumpAndSettle();
      expect(find.text('opened:thirtySixChapterHistory:s1:1'), findsOneWidget);
      verifyNoWrite();
    });

    testWidgets('two taps on See answers so far push one screen; back, it '
        'pushes again', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 4, revealed: 3);
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(seenCoach),
          overrides: overrides(),
          home: _still(router()),
          routes: [
            GoRoute(
              path: RouteNames.thirtySixChapterHistory,
              name: 'thirtySixChapterHistory',
              builder:
                  (_, state) => Scaffold(
                    appBar: AppBar(),
                    body: const Text('opened:thirtySixChapterHistory'),
                  ),
            ),
          ],
        ),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      final soFar = tester.widget<GameSecondaryButton>(
        find.widgetWithText(GameSecondaryButton, 'See answers so far'),
      );
      // Both in one frame, before the first push has drawn.
      soFar.onTap!();
      soFar.onTap!();
      await tester.pumpAndSettle();
      expect(
        find.text('opened:thirtySixChapterHistory', skipOffstage: false),
        findsOneWidget,
      );

      // The control: back on the question, it opens them again.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Question 5?'), findsOneWidget);
      await tester.ensureVisible(find.text('See answers so far'));
      await tester.tap(find.text('See answers so far'));
      await tester.pumpAndSettle();
      expect(find.text('opened:thirtySixChapterHistory'), findsOneWidget);
    });
  });

  group('the card leaving (owner 2026-12-14)', () {
    final leaving = find.byKey(const Key('thirty-six-card-leaving'));

    testWidgets('an answer sent: the card lifts away over what comes next, '
        'then is gone', (tester) async {
      submitAnswers(() => calls.snapshots['s1'] = answered());
      await pumpRouter(tester, reduceMotion: false);
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(submitCalls, 1);
      expect(leaving, findsOneWidget);
      expect(
        find.descendant(
          of: leaving,
          matching: find.byType(ThirtySixQuestionCard),
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(leaving, findsNothing);
    });

    testWidgets('a skip: the old question lifts away too', (tester) async {
      skipAnswers(() => calls.snapshots['s1'] = skipped());
      await pumpRouter(tester, reduceMotion: false);
      await skipAndConfirm(tester);
      await tester.pump(const Duration(milliseconds: 50));
      expect(skipCalls, 1);
      expect(leaving, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 800));
      expect(leaving, findsNothing);
    });

    testWidgets('an answer that could not be sent stays put', (tester) async {
      submitAnswers(() => throw Exception('offline'));
      await pumpRouter(tester, reduceMotion: false);
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(leaving, findsNothing);
      }
    });

    testWidgets('under reduce motion nothing lifts away', (tester) async {
      submitAnswers(() => calls.snapshots['s1'] = answered());
      await pumpRouter(tester);
      await type(tester);
      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(submitCalls, 1);
      expect(leaving, findsNothing);
    });
  });

  testWidgets('the question is laid down as the screen opens '
      '(owner 2026-12-14)', (tester) async {
    await pumpRouter(tester);
    expect(
      find.ancestor(
        of: find.byType(ThirtySixQuestionCard),
        matching: find.byType(ThirtySixLaidDown),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a tap outside the field puts the keyboard away '
      '(owner 2026-12-14)', (tester) async {
    await pumpRouter(tester);
    await tester.tap(field());
    await tester.pump();
    bool focused() =>
        tester.widget<TextField>(field()).focusNode!.hasFocus;
    expect(focused(), isTrue);

    await tester.tap(find.text('Your answer'));
    await tester.pump();
    expect(focused(), isFalse);
  });

  group('the tutorial', () {
    testWidgets('a first-time player is shown how, and can still type', (
      tester,
    ) async {
      submitAnswers();
      await pumpRouter(tester, stored: const {});

      expect(find.text(stepOne), findsOneWidget);
      final ring = find.byKey(const ValueKey('game-coach-ring'));
      expect(ring, findsOneWidget);
      final card = tester.getRect(find.byType(ThirtySixQuestionCard));
      expect(tester.getRect(ring), rectMoreOrLessEquals(card.inflate(5)));

      // Never over the question, the field or the buttons.
      void clear(String step) {
        final bubble = tester.getRect(find.byType(GameCoachBubble));
        for (final (what, finder) in [
          ('the question', find.byType(ThirtySixQuestionCard)),
          ('the field', field()),
          ('Submit', find.widgetWithText(GamePrimaryButton, 'Submit answer')),
          ('Skip', find.widgetWithText(GameSecondaryButton, 'Skip question')),
        ]) {
          expect(finder, findsOneWidget, reason: '$step: $what');
          expect(
            bubble.overlaps(tester.getRect(finder)),
            isFalse,
            reason: '$step: the bubble is over $what',
          );
        }
        expect(field().hitTestable(), findsOneWidget, reason: step);
      }

      clear('step one');
      // Under the answer box (owner 2026-12-14), not between it and the
      // question.
      expect(
        tester.getRect(find.byType(GameCoachBubble)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(GameAnswerField)).bottom,
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(stepTwo), findsOneWidget);
      expect(
        tester.getRect(ring),
        rectMoreOrLessEquals(
          tester.getRect(find.byType(GameAnswerField)).inflate(5),
        ),
      );
      clear('step two');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(stepThree), findsOneWidget);
      clear('step three');

      // The player can still type, and send.
      await tester.tap(field());
      await type(tester);
      expect(typed(tester), answer);
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();
      expect(submitCalls, 1);
    });

    testWidgets('Got it ends it, and it is not shown again', (tester) async {
      await pumpRouter(tester, stored: const {});
      for (final _ in [1, 2]) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(GameStrings.gotIt));
      await tester.pumpAndSettle();
      expect(find.byType(GameCoachBubble), findsNothing);
      // The room it took is given back: the field sits under the question.
      expect(
        tester.getRect(find.text('Your answer')).top -
            tester.getRect(find.byType(ThirtySixQuestionCard)).bottom,
        lessThan(40),
      );

      // Kept on this phone.
      expect(
        routerContainer(tester)
            .read(sharedPreferencesProvider)
            .getBool(GameCoachStore.key('36_questions')),
        isTrue,
      );
    });

    testWidgets('typing counts as having seen the tutorial', (tester) async {
      await pumpRouter(tester, stored: const {});
      // The control: a first-time player is shown it.
      expect(find.text(stepOne), findsOneWidget);

      await type(tester, 'I');
      expect(find.byType(GameCoachBubble), findsNothing);
      expect(typed(tester), 'I');

      // Their next question: a fresh screen, nothing shown.
      expect(
        routerContainer(tester)
            .read(sharedPreferencesProvider)
            .getBool(GameCoachStore.key('36_questions')),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 5);
      await pumpRouter(
        tester,
        stored: {GameCoachStore.key('36_questions'): true},
      );
      expect(find.text('Question 6?'), findsOneWidget);
      expect(find.byType(GameCoachBubble), findsNothing);
    });

    testWidgets('How to play replays the tutorial', (tester) async {
      await pumpRouter(tester);
      // The control: a player who has seen it is not shown it.
      expect(find.text(stepOne), findsNothing);
      expect(find.byType(GameCoachBubble), findsNothing);

      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Support'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('How to play'));
      await tester.pumpAndSettle();

      expect(find.byType(GameSettingsSheet), findsNothing);
      expect(find.text(stepOne), findsOneWidget);
      expect(find.byKey(const ValueKey('game-coach-ring')), findsOneWidget);
    });
  });

  group('the tutorial on a small phone', () {
    final rings = find.byKey(const ValueKey('game-coach-ring'));
    Finder submitButton() =>
        find.widgetWithText(GamePrimaryButton, 'Submit answer');

    /// The field whole on screen and above the pinned buttons; [tappable],
    /// taking a tap too.
    void fieldClear(WidgetTester tester, String step, {bool tappable = true}) {
      final rect = tester.getRect(field());
      expect(rect.top, greaterThanOrEqualTo(0), reason: step);
      expect(
        rect.bottom,
        lessThanOrEqualTo(tester.getRect(submitButton()).top),
        reason: '$step: the field is under Submit',
      );
      if (tappable) {
        expect(field().hitTestable(), findsOneWidget, reason: step);
      }
    }

    for (final size in const [Size(320, 568), Size(360, 640)]) {
      for (final themed in fitThemes.entries) {
        final name = '${size.width.toInt()}x${size.height.toInt()}';
        testWidgets('on $name every step shows its target and the field, and '
            'Next takes a tap${fitThemeSuffix(themed.key, themed.value)}', (
          tester,
        ) async {
          await pumpRouter(
            tester,
            stored: const {},
            size: size,
            theme: themed.value,
          );
          expect(tester.takeException(), isNull);

          // Step one: the question.
          expect(find.text(stepOne), findsOneWidget);
          final card = find.byType(ThirtySixQuestionCard);
          expect(card.hitTestable(), findsOneWidget);
          expect(tester.getRect(card).top, greaterThanOrEqualTo(0));
          expect(
            tester.getRect(rings),
            rectMoreOrLessEquals(tester.getRect(card).inflate(5)),
          );
          // On a small phone no space misses both the question and the
          // field: the first bubble is over the field, never the question.
          fieldClear(tester, 'step one', tappable: false);
          expect(
            tester
                .getRect(find.byType(GameCoachBubble))
                .overlaps(tester.getRect(card)),
            isFalse,
          );
          expect(find.text('Next').hitTestable(), findsOneWidget);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          // Step two: the field, on screen and taking a tap.
          expect(find.text(stepTwo), findsOneWidget);
          expect(
            tester.getRect(rings),
            rectMoreOrLessEquals(
              tester.getRect(find.byType(GameAnswerField)).inflate(5),
            ),
          );
          fieldClear(tester, 'step two');
          final bubble = tester.getRect(find.byType(GameCoachBubble));
          expect(bubble.overlaps(tester.getRect(field())), isFalse);
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();

          // Step three, and out.
          expect(find.text(stepThree), findsOneWidget);
          fieldClear(tester, 'step three');
          await tester.tap(find.text(GameStrings.gotIt));
          await tester.pumpAndSettle();
          expect(find.byType(GameCoachBubble), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('placed on a tall phone, then the screen gets shorter: it is '
        'placed again, and the field stays above Submit', (tester) async {
      await pumpRouter(tester, stored: const {}, size: const Size(375, 812));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(stepTwo), findsOneWidget);
      // The control: on the tall phone the field is clear.
      fieldClear(tester, 'before');

      // The phone turns, or the window is split.
      tester.view.physicalSize = const Size(375, 600);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Still the step it was on, pointing at the field.
      expect(find.text(stepTwo), findsOneWidget);
      expect(
        tester.getRect(rings),
        rectMoreOrLessEquals(
          tester.getRect(find.byType(GameAnswerField)).inflate(5),
        ),
      );
      fieldClear(tester, 'after');
      expect(find.text('Next').hitTestable(), findsOneWidget);
    });

    testWidgets('on 320x568 with the keyboard up nothing is stuck under it, '
        'and the tutorial is back with its Next when it goes down', (
      tester,
    ) async {
      const size = Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await pumpRouter(tester, stored: const {}, size: size);
      expect(tester.takeException(), isNull);
      // The body has no room for a bubble: none is drawn over it.
      expect(find.byType(GameCoachBubble), findsNothing);
      for (final finder in [
        submitButton(),
        find.widgetWithText(GameSecondaryButton, 'Skip question'),
      ]) {
        expect(finder.hitTestable(), findsOneWidget);
        expect(tester.getRect(finder).bottom, lessThanOrEqualTo(568 - 260));
      }

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(find.text(stepOne), findsOneWidget);
      expect(find.text('Next').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(stepTwo), findsOneWidget);
    });
  });

  group('the older route', () {
    testWidgets('opened by its older route, it becomes the game', (
      tester,
    ) async {
      final sound = FakeSoundService();
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(seenCoach),
          overrides: [
            ...overrides(),
            soundServiceProvider.overrideWithValue(sound),
          ],
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed:
                          () => GoRouter.of(context).pushNamed(
                            'thirtySixQuestion',
                            extra: (sessionId: 's1', chapter: 1),
                          ),
                      child: const Text('open the question'),
                    ),
                  ),
                ),
          ),
          routes: [
            GoRoute(
              path: RouteNames.thirtySixQuestion,
              name: 'thirtySixQuestion',
              builder: (_, state) {
                final args = state.extra! as ({String sessionId, int chapter});
                return _still(
                  ThirtySixQuestionScreen(
                    sessionId: args.sessionId,
                    chapter: args.chapter,
                  ),
                );
              },
            ),
            GoRoute(
              path: RouteNames.thirtySixSession,
              name: 'thirtySixSession',
              builder:
                  (_, state) => _still(
                    ScreenUtilInit(
                      designSize: phone,
                      builder:
                          (_, __) => ThirtySixSessionRouterScreen(
                            sessionId: state.extra! as String,
                          ),
                    ),
                  ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('open the question'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ThirtySixSessionRouterScreen),
          matching: find.byType(ThirtySixQuestionScreen),
        ),
        findsOneWidget,
      );
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(find.text('Question 5?'), findsOneWidget);
      verifyNoWrite();
      expect(sound.played, isEmpty);
      expect(tester.takeException(), isNull);
      // In its place, not over it: back is where it was opened.
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text('open the question'), findsOneWidget);
    });
  });

  group('everything written can be read where it sits', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'app light theme': AppTheme.lightTheme,
    };
    final screens = thirtySixWithSignedInNow(thirtySixQuestionScreens());
    const inked = [
      'question_empty',
      'question_typed',
      'question_partner_answered',
      'question_failed',
      'question_swapped',
    ];
    test('there is something to check', () {
      expect(screens.keys, containsAll(inked));
    });

    for (final (themeName, theme, name) in [
      for (final themed in lightApps.entries)
        for (final name in inked) (themed.key, themed.value, name),
    ]) {
      testWidgets('$name is readable in a light app (under $themeName)', (
        tester,
      ) async {
        await pumpThirtySixScreen(tester, screens[name]!, theme: theme);

        expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
        // What each state is about is on screen.
        final shows = switch (name) {
          'question_partner_answered' => find.text(amaAnswered),
          'question_failed' => find.text(sendFailed),
          'question_swapped' => find.text(swapped),
          'question_typed' => find.text('28/400'),
          _ => find.text('0/400'),
        };
        expect(shows, findsOneWidget);
        // Submit answer before anything is typed is a control that cannot
        // be used, drawn dimmed by the platform's pill, and WCAG 1.4.3
        // leaves the text of an inactive control out. Only then: once it
        // can be used (typed, failed, swapped) its label is checked.
        final dimmed = {if (submit(tester).onTap == null) 'Submit answer'};
        expect(
          dimmed.isEmpty,
          name != 'question_empty' && name != 'question_partner_answered',
        );
        final ink = thirtySixInkWhereItSits(
          tester,
        ).where((piece) => !dimmed.contains(piece.text));
        expect(ink, isNotEmpty);
        // The control: the top of the body is on the purple, where the
        // ground's contrast would not hold.
        expect(
          thirtySixBackdropAt(0, phone.height).computeLuminance(),
          greaterThan(GameTheme.ground.computeLuminance() * 10),
        );
        expect(
          ink
              .where((piece) => piece.contrast < piece.needed)
              .map(
                (piece) =>
                    '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
              ),
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      });
    }

    // An SE-class phone with its keyboard up.
    const small = Size(320, 568);
    const keyboard = 260.0;
    final long = thirtySixWithSignedInNow(
      thirtySixQuestionScreens(partnerName: 'Bartholomew-James', long: true),
    );
    const fitted = ['question_typed', 'question_swapped', 'question_failed'];
    test('the long screens are there', () {
      expect(long.keys, containsAll(fitted));
    });
    for (final themed in fitThemes.entries) {
      for (final name in fitted) {
        testWidgets('$name with a 400-character answer and a long name fits '
            'a small phone with the keyboard up'
            '${fitThemeSuffix(themed.key, themed.value)}', (tester) async {
          tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
          await pumpThirtySixScreen(
            tester,
            long[name]!,
            size: small,
            theme: themed.value,
          );
          expect(tester.takeException(), isNull);
          expect(
            find.text(
              'Bartholomew-James sees your answer once you have each '
              'answered.',
            ),
            findsOneWidget,
          );
          expect(typed(tester), thirtySixLongAnswer('I'));
          final visible = Rect.fromLTRB(
            0,
            0,
            small.width,
            small.height - keyboard,
          );
          for (final (label, finder) in [
            ('Submit', find.widgetWithText(GamePrimaryButton, 'Submit answer')),
            ('Skip', find.widgetWithText(GameSecondaryButton, 'Skip question')),
          ]) {
            expect(finder, findsOneWidget, reason: label);
            final rect = tester.getRect(finder);
            expect(rect.top, greaterThanOrEqualTo(visible.top), reason: label);
            expect(
              rect.left,
              greaterThanOrEqualTo(visible.left),
              reason: label,
            );
            expect(rect.right, lessThanOrEqualTo(visible.right), reason: label);
            expect(
              rect.bottom,
              lessThanOrEqualTo(visible.bottom),
              reason: '$label is under the keyboard',
            );
            expect(finder.hitTestable(), findsOneWidget, reason: label);
          }
          // The line above the buttons is whole on screen too.
          final line = switch (name) {
            'question_swapped' => find.text(swapped),
            'question_failed' => find.text(sendFailed),
            _ => null,
          };
          if (line != null) {
            expect(line, findsOneWidget);
            final rect = tester.getRect(line);
            expect(rect.top, greaterThanOrEqualTo(visible.top));
            expect(rect.bottom, lessThanOrEqualTo(visible.bottom));
          }
          // The body above them scrolls: the question is in it.
          expect(find.byType(ThirtySixQuestionCard), findsOneWidget);
        });
      }
    }
  });
}

/// [child] under reduced motion: a page of a router host, whose app sets
/// none, settles.
Widget _still(Widget child) => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
);

/// A client whose signed-in account can change, as Supabase's does on a
/// sign-out and a sign-in.
class _SwitchingClient extends Fake implements SupabaseClient {
  _SwitchingClient(this._auth);

  final _SwitchingAuth _auth;

  @override
  GoTrueClient get auth => _auth;
}

class _SwitchingAuth extends Fake implements GoTrueClient {
  String? userId = 'user-a';

  @override
  User? get currentUser =>
      userId == null
          ? null
          : User(
            id: userId!,
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: '2026-11-01T00:00:00Z',
          );
}

/// user-a is the account signed in now.
final Override _signedInNow = thirtySixSignedInNowProvider.overrideWithValue(
  () => 'user-a',
);
