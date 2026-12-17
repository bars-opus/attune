import '../support/en.dart';
import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_end_journey.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/shell_screen.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_completion_support.dart';
import 'support/thirty_six_fakes.dart';
import 'support/thirty_six_journey_support.dart';

/// Ending the journey (decision 23): Leave game in the gear's settings, on
/// every step of a chapter in play and on Your journey while it is in
/// progress; what End journey does, with somewhere to go back to and
/// without; and what it does when it fails.
void main() {
  setUpAll(loadGameTestFonts);

  const endTitle = 'End this journey?';
  const endMessage =
      'The journey ends for you and Ama, and the chapter in play with it. '
      'A new journey starts again from Chapter 1.';
  const chapterEnded = 'This chapter has ended';
  const openLabel = 'open the chapter';

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late FakeThirtySixJourneyReads journey;

  /// Where the couple stands, read: how many times.
  late int standingReads;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    journey = FakeThirtySixJourneyReads();
    standingReads = 0;
  });
  tearDown(() async {
    await live.close();
    await journey.close();
  });

  List<Override> overrides({
    String? partnerName = 'Ama',
    List<Override> extra = const [],
  }) => [
    ...thirtySixOverrides(
      repository: repository,
      calls: calls,
      partnerName: partnerName,
    ),
    live.override,
    FakeThirtySixRoundPoll().override,
    ...journey.overrides(),
    thirtySixStandingProvider.overrideWith((ref) async {
      standingReads++;
      return const ThirtySixStanding();
    }),
    tutorialsSeen(),
    ...extra,
  ];

  /// abandonJourney answers; [then] runs as the server takes it. [fail] of
  /// them throw first. Returns how many were asked for.
  ValueNotifier<int> stubEnd({int fail = 0, FutureOr<void> Function()? then}) {
    final asked = ValueNotifier<int>(0);
    var failing = fail;
    when(
      () => repository.abandonJourney(journeyId: any(named: 'journeyId')),
    ).thenAnswer((_) async {
      asked.value++;
      if (failing > 0) {
        failing--;
        throw Exception('offline');
      }
      await then?.call();
    });
    return asked;
  }

  Widget router() => ScreenUtilInit(
    designSize: phone,
    builder: (_, __) => const ThirtySixSessionRouterScreen(sessionId: 's1'),
  );

  /// The router over a page ([opener]) or alone, settled, the live channel
  /// speaking just after the opening read.
  Future<void> pumpChapter(
    WidgetTester tester, {
    bool opener = true,
    String? partnerName = 'Ama',
    ThemeData? theme,
    List<Override> extra = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        opener
            ? Builder(
              builder:
                  (context) => Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed:
                            () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => router()),
                            ),
                        child: const Text(openLabel),
                      ),
                    ),
                  ),
            )
            : router(),
        prefs: await testPrefs(),
        reduceMotion: true,
        theme: theme,
        overrides: overrides(partnerName: partnerName, extra: extra),
      ),
    );
    if (opener) {
      await tester.pumpAndSettle();
      await tester.tap(find.text(openLabel));
      await tester.pump();
    }
    // The gate asks for its read after its first frame.
    await tester.pump();
    live.fire();
    await tester.pumpAndSettle();
  }

  /// Your journey for j1, over an opener or alone, settled.
  Future<void> pumpJourney(WidgetTester tester, {bool opener = true}) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      thirtySixJourneyApp(
        prefs: await testPrefs(),
        overrides: overrides(),
        opener: opener,
      ),
    );
    if (opener) {
      await tester.pumpAndSettle();
      await tester.tap(find.text(openYourJourneyLabel));
      await tester.pump();
    }
    // The gate asks for its read after its first frame.
    await tester.pump();
    // As on a phone: the couple's events speak just after Your journey's
    // opening read.
    journey.event();
    await tester.pumpAndSettle();
  }

  /// Two taps on End journey in one frame.
  void endTwice(WidgetTester tester) {
    final end = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'End journey'),
    );
    end.onPressed!();
    end.onPressed!();
  }

  /// Opens the gear's settings at Support, where Leave game is.
  Future<void> openSupport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.howToPlay), findsOneWidget);
  }

  /// Through the gear: Leave game.
  Future<void> leaveGame(WidgetTester tester) async {
    await openSupport(tester);
    await tester.tap(find.text(thirtySixEndJourneyLabel(en)));
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester, Type screen) =>
      ProviderScope.containerOf(tester.element(find.byType(screen)));

  const draft = ThirtySixAnswerDraft(
    userId: 'user-a',
    roundId: 'r5',
    question: 'Question 5?',
    text: 'I would, but only',
  );

  group('where it is offered', () {
    final screens = <ThirtySixStepKind, ThirtySixShellScreen>{};
    setUp(() {
      stubThirtySixClose(repository, chapter: 1);
      stubThirtySixReflections(repository);
      ThirtySixShellScreen on(
        ThirtySixChapterSnapshot? chapter, [
        String? lookingAt,
      ]) {
        final screen = routerScreen(
          chapter,
          live: live,
          repository: repository,
        );
        final shown =
            lookingAt == null ? screen : thirtySixLookingAt(screen, lookingAt);
        return thirtySixTutorialsSeen(shown);
      }

      screens
        ..clear()
        ..[ThirtySixStepKind.invitationSent] = on(thirtySixSentSnapshot())
        ..[ThirtySixStepKind.introduction] = on(thirtySixJoinedSnapshot())
        ..[ThirtySixStepKind.question] = on(thirtySixQuestionSnapshot())
        ..[ThirtySixStepKind.waiting] = on(thirtySixWaitSnapshot())
        ..[ThirtySixStepKind.reveal] = on(thirtySixRevealSnapshot(), 'r5')
        ..[ThirtySixStepKind.invitation] = on(thirtySixInvitedSnapshot())
        ..[ThirtySixStepKind.ended] = on(
          thirtySixSnapshot(
            status: 'abandoned',
            abandonReason: 'user_initiated',
          ),
        )
        ..[ThirtySixStepKind.notFound] = on(null)
        ..[ThirtySixStepKind.completion] = on(
          thirtySixSnapshot(mine: 12, revealed: 12),
        );
    });

    const offered = {
      ThirtySixStepKind.invitationSent,
      ThirtySixStepKind.introduction,
      ThirtySixStepKind.question,
      ThirtySixStepKind.waiting,
      ThirtySixStepKind.reveal,
    };

    test('every step is here', () {
      expect(offered, isNotEmpty);
      expect(ThirtySixStepKind.values, isNotEmpty);
      for (final kind in ThirtySixStepKind.values) {
        expect(thirtySixOffersLeave(kind), offered.contains(kind));
      }
    });

    for (final kind in ThirtySixStepKind.values) {
      testWidgets('Leave game is offered on every step of a chapter in play, '
          'and on no other: ${kind.name}', (tester) async {
        expect(screens.keys.toSet(), ThirtySixStepKind.values.toSet());
        await pumpThirtySixScreen(tester, screens[kind]!);
        expect(tester.takeException(), isNull);
        final gear = find.bySemanticsLabel(GameStrings.settings);
        if (offered.contains(kind)) {
          await openSupport(tester);
          expect(find.text(thirtySixEndJourneyLabel(en)), findsOneWidget);
          return;
        }
        // The completion has no gear; every other screen does, without
        // Leave game. (Its presence on the steps above is the control.)
        expect(find.byType(GameLeaveScope), findsNothing);
        if (kind == ThirtySixStepKind.completion) {
          expect(gear, findsNothing);
          expect(find.text(thirtySixEndJourneyLabel(en)), findsNothing);
          return;
        }
        await openSupport(tester);
        expect(find.text(thirtySixEndJourneyLabel(en)), findsNothing);
      });
    }
  });

  testWidgets('Keep going keeps the journey', (tester) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    final asked = stubEnd();
    await pumpChapter(tester);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    containerOf(tester, ThirtySixSessionRouterScreen)
        .read(thirtySixAnswerDraftProvider('s1').notifier)
        .state = {draft.roundId: draft};
    final reads = calls.reads.length;

    await leaveGame(tester);
    expect(find.text(endTitle), findsOneWidget);
    expect(find.text(endMessage), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();

    expect(asked.value, 0);
    expect(find.text(endTitle), findsNothing);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    expect(calls.reads.length, reads);
    // Nothing typed is lost.
    expect(
      containerOf(
        tester,
        ThirtySixSessionRouterScreen,
      ).read(thirtySixAnswerDraftProvider('s1'))?[draft.roundId],
      draft,
    );
  });

  testWidgets('End journey ends it once and goes back', (tester) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    final asked = stubEnd();
    // The opener is itself over a first page: going back one page too many
    // would show it.
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed:
                        () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder:
                                (context) => Scaffold(
                                  body: Center(
                                    child: ElevatedButton(
                                      onPressed:
                                          () => Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => router(),
                                            ),
                                          ),
                                      child: const Text(openLabel),
                                    ),
                                  ),
                                ),
                          ),
                        ),
                    child: const Text(openOpenerLabel),
                  ),
                ),
              ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: overrides(),
      ),
    );
    await tester.tap(find.text(openOpenerLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(openLabel));
    await tester.pump();
    // The gate asks for its read after its first frame.
    await tester.pump();
    live.fire();
    await tester.pumpAndSettle();
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);

    await leaveGame(tester);
    // Two taps in one frame: one end, and one way back.
    endTwice(tester);
    await tester.pumpAndSettle();
    expect(asked.value, 1);
    verify(() => repository.abandonJourney(journeyId: 'j1')).called(1);
    // Back one page: the opener, not the page under it.
    expect(find.text(openLabel), findsOneWidget);
    expect(find.text(openOpenerLabel), findsNothing);
    expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
  });

  testWidgets('a draft typed before End journey is gone after it', (
    tester,
  ) async {
    // Gone back: the question screen never hears the chapter end, so the
    // router drops it.
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    stubEnd();
    await pumpChapter(tester);
    final container = containerOf(tester, ThirtySixSessionRouterScreen);
    container.read(thirtySixAnswerDraftProvider('s1').notifier).state = {
      draft.roundId: draft,
    };

    await leaveGame(tester);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    expect(find.text(openLabel), findsOneWidget);
    expect(container.read(thirtySixAnswerDraftProvider('s1')), isNull);
  });

  testWidgets('after End journey, where the couple stands is read again', (
    tester,
  ) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    stubEnd();
    await pumpChapter(tester);
    final container = containerOf(tester, ThirtySixSessionRouterScreen);
    await container.read(thirtySixStandingProvider.future);
    expect(standingReads, 1);

    await leaveGame(tester);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    await container.read(thirtySixStandingProvider.future);
    expect(standingReads, 2);
  });

  testWidgets('with nowhere to go back to, the chapter shows it has ended', (
    tester,
  ) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    stubEnd(
      then:
          () =>
              calls.snapshots['s1'] = thirtySixSnapshot(
                status: 'abandoned',
                abandonReason: 'user_initiated',
                mine: 4,
              ),
    );
    await pumpChapter(tester, opener: false);
    final reads = calls.reads.length;

    await leaveGame(tester);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    expect(calls.reads.length, reads + 1);
    expect(find.text(chapterEnded), findsOneWidget);
    expect(find.byType(ThirtySixQuestionScreen), findsNothing);
  });

  group('a second Leave tap, and the sheet opened again while the end runs',
      () {
    /// End journey asked and confirmed, held in flight: returns the hold.
    Future<(Completer<void>, ValueNotifier<int>)> endHeld(
      WidgetTester tester, {
      required bool opener,
    }) async {
      calls.snapshots['s1'] = thirtySixQuestionSnapshot();
      final held = Completer<void>();
      final asked = stubEnd(
        then: () async {
          await held.future;
          calls.snapshots['s1'] = thirtySixSnapshot(
            status: 'abandoned',
            abandonReason: 'user_initiated',
            mine: 4,
          );
        },
      );
      await pumpChapter(tester, opener: opener);
      await leaveGame(tester);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      return (held, asked);
    }

    testWidgets('while the end runs, a second Leave tap closes the sheet and '
        'ends nothing more', (tester) async {
      final (held, asked) = await endHeld(tester, opener: true);

      await leaveGame(tester);
      // Nothing asked, and the sheet is not left open over the game.
      expect(find.text(endTitle), findsNothing);
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(asked.value, 1);

      held.complete();
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      expect(find.text(openLabel), findsOneWidget);
    });

    testWidgets('the sheet opened again, the end works with nowhere to go back '
        'to: the chapter is read again and shows it has ended', (tester) async {
      final (held, _) = await endHeld(tester, opener: false);
      await openSupport(tester);
      final reads = calls.reads.length;

      held.complete();
      await tester.pumpAndSettle();
      // The sheet popping was not taken for the way back.
      expect(calls.reads.length, reads + 1);
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.text(chapterEnded), findsOneWidget);
      expect(find.byType(ThirtySixQuestionScreen), findsNothing);
    });

    testWidgets('the sheet opened again, the end works with somewhere to go '
        'back to: back on the opener', (tester) async {
      final (held, _) = await endHeld(tester, opener: true);
      await openSupport(tester);

      held.complete();
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.text(openLabel), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
    });
  });

  testWidgets('an ending that fails says so, the game stays, nothing is '
      're-read, and it can be tried again', (tester) async {
    // Rule 1.
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    final asked = stubEnd(fail: 1);
    await pumpChapter(tester);
    final reads = calls.reads.length;

    await leaveGame(tester);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    expect(asked.value, 1);
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    expect(calls.reads.length, reads);
    expect(standingReads, 0);

    // Asked again, it ends.
    await leaveGame(tester);
    expect(find.text(endTitle), findsOneWidget);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    expect(asked.value, 2);
    expect(find.text(openLabel), findsOneWidget);
  });

  testWidgets('with nowhere to go back to, Leave game takes no second tap '
      'until the chapter is back', (tester) async {
    // Rule 2, the re-read held.
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    final rereading = Completer<void>();
    final asked = stubEnd(
      then: () {
        calls.snapshots['s1'] = thirtySixSnapshot(
          status: 'abandoned',
          abandonReason: 'user_initiated',
          mine: 4,
        );
        calls.hold = rereading;
      },
    );
    await pumpChapter(tester, opener: false);

    await leaveGame(tester);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    // Being read again: the question is still drawn, and Leave game asks
    // nothing more.
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    await leaveGame(tester);
    expect(find.text(endTitle), findsNothing);
    expect(asked.value, 1);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.howToPlay), findsNothing);

    rereading.complete();
    calls.hold = null;
    await tester.pumpAndSettle();
    expect(find.text(chapterEnded), findsOneWidget);
  });

  testWidgets('with nowhere to go back to and the re-read failing: the error '
      'with Try again', (tester) async {
    // Rule 2.
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    stubEnd(
      then: () {
        calls.snapshots['s1'] = thirtySixSnapshot(
          status: 'abandoned',
          abandonReason: 'user_initiated',
          mine: 4,
        );
        calls.failReads = 1;
      },
    );
    await pumpChapter(tester, opener: false);

    await leaveGame(tester);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.byType(ThirtySixQuestionScreen), findsNothing);

    await tester.tap(find.text(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text(chapterEnded), findsOneWidget);
  });

  testWidgets('the screen behind the sheet changes: Leave game still asks, '
      'over the new screen', (tester) async {
    // All twelve answered; the partner is on Question 6.
    calls.snapshots['s1'] = thirtySixWaitSnapshot();
    final asked = stubEnd();
    await pumpChapter(tester);
    expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);

    await openSupport(tester);
    // The partner answers Question 6 while the sheet is open.
    calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
    live.fire();
    await tester.pumpAndSettle();
    expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    expect(find.byType(ThirtySixWaitingScreen), findsNothing);

    await tester.tap(find.text(thirtySixEndJourneyLabel(en)));
    await tester.pumpAndSettle();
    // Asked over the new screen, with the sheet closed.
    expect(find.text(endTitle), findsOneWidget);
    expect(find.text(GameStrings.howToPlay), findsNothing);
    expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    await tester.tap(find.text('End journey'));
    await tester.pumpAndSettle();
    expect(asked.value, 1);
    expect(find.text(openLabel), findsOneWidget);
  });

  testWidgets('How to play from a settings sheet that outlived its screen '
      'opens the rules', (tester) async {
    // All twelve answered; the partner is on Question 6.
    calls.snapshots['s1'] = thirtySixWaitSnapshot();
    await pumpChapter(tester);
    expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);

    await openSupport(tester);
    // The partner answers Question 6 while the sheet is open: the event
    // landed, the reveal replaced the wait under the sheet.
    calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
    live.fire();
    await tester.pumpAndSettle();
    expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    expect(find.byType(ThirtySixWaitingScreen), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.tap(find.text(GameStrings.howToPlay));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The rules sheet, over the settings sheet.
    expect(
      find.textContaining('There is no clock. A chapter can wait for days.'),
      findsOneWidget,
    );
    expect(find.byType(BottomSheet), findsNWidgets(2));
  });

  testWidgets('the gear\'s Leave row says End journey', (tester) async {
    calls.snapshots['s1'] = thirtySixQuestionSnapshot();
    await pumpChapter(tester);
    expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    await openSupport(tester);
    expect(thirtySixEndJourneyLabel(en), 'End journey');
    expect(find.text(thirtySixEndJourneyLabel(en)), findsOneWidget);
    // The control: the row above is in the same sheet.
    expect(find.text(GameStrings.leaveGame), findsNothing);
    await tester.tap(find.text(thirtySixEndJourneyLabel(en)));
    await tester.pumpAndSettle();
    expect(find.text(endTitle), findsOneWidget);
  });

  final lightApps = <String, ThemeData>{
    'ThemeData.light()': ThemeData.light(),
    'app light theme': AppTheme.lightTheme,
  };
  for (final themed in lightApps.entries) {
    for (final name in ['Ama', null]) {
      testWidgets('the question names the partner, or "your partner", and '
          'reads in a light app (${name ?? 'no name'}, under ${themed.key})', (
        tester,
      ) async {
        calls.snapshots['s1'] = thirtySixQuestionSnapshot();
        await pumpChapter(tester, partnerName: name, theme: themed.value);
        await leaveGame(tester);

        final message =
            'The journey ends for you and ${name ?? 'your partner'}, and the '
            'chapter in play with it. A new journey starts again from '
            'Chapter 1.';
        final title = find.text(endTitle);
        expect(title, findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(find.textContaining('Partner'), findsNothing);
        final dialog = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Material),
        );
        expect(dialog, findsWidgets);
        final surface = tester.widget<Material>(dialog.first).color!;
        expect(surface.computeLuminance(), lessThan(0.05));
        expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
        for (final words in [endTitle, message, 'Keep going', 'End journey']) {
          final ink =
              tester
                  .widget<RichText>(
                    find.descendant(
                      of: find.text(words),
                      matching: find.byType(RichText),
                    ),
                  )
                  .text
                  .style!
                  .color!;
          expect(
            contrast(ink, surface),
            greaterThanOrEqualTo(4.5),
            reason: words,
          );
        }
      });
    }
  }

  group('Your journey', () {
    void inPlay() {
      journey.journey = thirtySixJourneyWith(completed: 1);
      journey.chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'active'),
      ];
      journey.completed = {1: 's1'};
    }

    testWidgets('Your journey offers it while the journey is in progress, and '
        'not once it is complete', (tester) async {
      inPlay();
      await pumpJourney(tester);
      await openSupport(tester);
      expect(find.text(thirtySixEndJourneyLabel(en)), findsOneWidget);

      // The control: complete, and ended.
      for (final status in ['completed', 'abandoned']) {
        await tester.pumpWidget(const SizedBox());
        journey.journey = thirtySixJourneyWith(
          completed: status == 'completed' ? 3 : 1,
          status: status,
        );
        await pumpJourney(tester);
        expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
        await openSupport(tester);
        expect(find.text(thirtySixEndJourneyLabel(en)), findsNothing, reason: status);
      }
    });

    testWidgets('End journey from Your journey asks, ends it once and goes '
        'back', (tester) async {
      inPlay();
      final asked = stubEnd();
      // The opener is itself over a first page: going back one page too
      // many would show it.
      useSurface(tester, phone);
      await tester.pumpWidget(
        thirtySixJourneyApp(
          prefs: await testPrefs(),
          overrides: overrides(),
          underOpener: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(openOpenerLabel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(openYourJourneyLabel));
      await tester.pump();
      // The gate asks for its read after its first frame.
      await tester.pump();
      journey.event();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      final container = containerOf(tester, ThirtySixJourneyOverviewScreen);
      container.read(thirtySixAnswerDraftProvider('s2').notifier).state = {
        draft.roundId: draft,
      };
      await container.read(thirtySixStandingProvider.future);

      await leaveGame(tester);
      expect(find.text(endTitle), findsOneWidget);
      expect(find.text(endMessage), findsOneWidget);
      endTwice(tester);
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      verify(() => repository.abandonJourney(journeyId: 'j1')).called(1);
      // Back one page: the opener, not the page under it.
      expect(find.text(openYourJourneyLabel), findsOneWidget);
      expect(find.text(openOpenerLabel), findsNothing);
      // The chapter in play keeps nothing typed, and the landing page reads
      // where the couple stands again.
      expect(container.read(thirtySixAnswerDraftProvider('s2')), isNull);
      await container.read(thirtySixStandingProvider.future);
      expect(standingReads, 2);
    });

    testWidgets('Keep going on Your journey keeps it; an ending that fails '
        'says so and reads nothing again', (tester) async {
      inPlay();
      final asked = stubEnd(fail: 1);
      await pumpJourney(tester);
      final reads = (journey.journeyReads.length, journey.chapterReads);

      await leaveGame(tester);
      await tester.tap(find.text('Keep going'));
      await tester.pumpAndSettle();
      expect(asked.value, 0);
      expect(find.text('Chapter 2 of 3'), findsOneWidget);

      await leaveGame(tester);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      expect((journey.journeyReads.length, journey.chapterReads), reads);
      expect(standingReads, 0);

      // Asked again, it ends.
      await leaveGame(tester);
      expect(find.text(endTitle), findsOneWidget);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(asked.value, 2);
      expect(find.text(openYourJourneyLabel), findsOneWidget);
    });

    for (final name in ['Ama', null]) {
      testWidgets('between chapters, End journey names no chapter in play '
          '(${name ?? 'no name'})', (tester) async {
        journey.journey = thirtySixJourneyWith(completed: 1);
        journey.chapters = [thirtySixJourneySession('s1', 1, 'completed')];
        journey.completed = {1: 's1'};
        useSurface(tester, phone);
        await tester.pumpWidget(
          thirtySixJourneyApp(
            prefs: await testPrefs(),
            overrides: overrides(partnerName: name),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(openYourJourneyLabel));
        await tester.pumpAndSettle();
        expect(find.textContaining('Invite'), findsOneWidget);

        await leaveGame(tester);
        expect(find.text(endTitle), findsOneWidget);
        expect(
          find.text(
            'The journey ends for you and ${name ?? 'your partner'}. A new '
            'journey starts again from Chapter 1.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('chapter in play'), findsNothing);
      });
    }

    test('End journey\'s words, with a chapter in play and without', () {
      expect(
        thirtySixEndJourneyMessage(en, 'Ama', chapterInPlay: true),
        endMessage,
      );
      expect(
        thirtySixEndJourneyMessage(en, null, chapterInPlay: true),
        'The journey ends for you and your partner, and the chapter in play '
        'with it. A new journey starts again from Chapter 1.',
      );
      expect(
        thirtySixEndJourneyMessage(en, 'Ama', chapterInPlay: false),
        'The journey ends for you and Ama. A new journey starts again from '
        'Chapter 1.',
      );
      expect(
        thirtySixEndJourneyMessage(en, '', chapterInPlay: false),
        'The journey ends for you and your partner. A new journey starts '
        'again from Chapter 1.',
      );
    });

    testWidgets('ended from Your journey with nowhere to go back to: the '
        'journey is read again and shown as ended', (tester) async {
      inPlay();
      final rereading = Completer<void>();
      final asked = stubEnd(
        then: () {
          journey.journey = thirtySixJourneyWith(
            completed: 1,
            status: 'abandoned',
          );
          journey.chapters = [
            thirtySixJourneySession('s1', 1, 'completed'),
            thirtySixJourneySession('s2', 2, 'abandoned'),
          ];
          journey.hold = rereading;
        },
      );
      await pumpJourney(tester, opener: false);
      final reads = journey.journeyReads.length;

      await leaveGame(tester);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      expect(journey.journeyReads.length, reads + 1);
      // Being read again: the old rows take no tap, and Leave game is not
      // offered (no dead row, no sheet left open).
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      expect(find.text('Chapter 2 of 3'), findsOneWidget);
      expect(find.byType(GameLeaveScope), findsNothing);
      await openSupport(tester);
      expect(find.text(thirtySixEndJourneyLabel(en)), findsNothing);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.howToPlay), findsNothing);

      rereading.complete();
      journey.hold = null;
      await tester.pumpAndSettle();
      expect(find.text('This journey has ended'), findsOneWidget);
      expect(find.text('Chapter 2 of 3'), findsNothing);
      expect(find.text('In progress'), findsNothing);
      await openSupport(tester);
      expect(find.text(thirtySixEndJourneyLabel(en)), findsNothing);
    });

    testWidgets('ended from Your journey with the sheet opened again and '
        'nowhere to go back to: the journey is read again and shown as ended', (
      tester,
    ) async {
      inPlay();
      final held = Completer<void>();
      final asked = stubEnd(
        then: () async {
          await held.future;
          journey.journey = thirtySixJourneyWith(
            completed: 1,
            status: 'abandoned',
          );
          journey.chapters = [
            thirtySixJourneySession('s1', 1, 'completed'),
            thirtySixJourneySession('s2', 2, 'abandoned'),
          ];
        },
      );
      await pumpJourney(tester, opener: false);

      await leaveGame(tester);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      // While the end runs: a second Leave tap closes the sheet.
      await leaveGame(tester);
      expect(find.text(endTitle), findsNothing);
      expect(find.text(GameStrings.howToPlay), findsNothing);
      // And the sheet opened again when the end lands.
      await openSupport(tester);
      final reads = journey.journeyReads.length;

      held.complete();
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      expect(journey.journeyReads.length, reads + 1);
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.text('This journey has ended'), findsOneWidget);
      expect(find.text('Chapter 2 of 3'), findsNothing);
    });

    testWidgets('ended from Your journey with nowhere to go back to and the '
        're-read failing: the error with Try again', (tester) async {
      inPlay();
      stubEnd(
        then: () {
          journey.journey = thirtySixJourneyWith(
            completed: 1,
            status: 'abandoned',
          );
          journey.failReads = 1;
        },
      );
      await pumpJourney(tester, opener: false);

      await leaveGame(tester);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.text('Chapter 2 of 3'), findsNothing);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text('This journey has ended'), findsOneWidget);
    });

    testWidgets('ended from Your journey with nowhere to go back to, and the '
        'session event\'s re-read failing while the end\'s is still out: '
        'the error with Try again, never quiet rows', (tester) async {
      inPlay();
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
      );
      final heldCompleted = Completer<void>();
      final asked = stubEnd(
        then: () {
          journey.journey = thirtySixJourneyWith(
            completed: 1,
            status: 'abandoned',
          );
          journey.chapters = [
            thirtySixJourneySession('s1', 1, 'completed'),
            thirtySixJourneySession('s2', 2, 'abandoned'),
          ];
          journey.holdCompleted = heldCompleted;
        },
      );
      await pumpJourney(tester, opener: false);

      await leaveGame(tester);
      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      expect(asked.value, 1);
      // The journey and its chapters are back; the third read is out, and
      // nothing takes a tap meanwhile.
      expect(find.text('This journey has ended'), findsOneWidget);

      // The end changes the couple's sessions: their event comes, and this
      // time the journey and the chapters do not read.
      journey.holdCompleted = null;
      journey.failReads = 1;
      journey.failChapters = 1;
      final journeyReads = journey.journeyReads.length;
      final chapterReads = journey.chapterReads;
      journey.event();
      await tester.pumpAndSettle();
      heldCompleted.complete();
      await tester.pumpAndSettle();
      // The event landed: both were read again, and both failed.
      expect(journey.journeyReads.length, journeyReads + 1);
      expect(journey.chapterReads, chapterReads + 1);
      expect(journey.failReads, 0);
      expect(journey.failChapters, 0);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.text(GameStrings.tryAgain), findsOneWidget);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
      expect(find.text('This journey has ended'), findsOneWidget);
      // The rows take a tap again.
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterHistoryScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
