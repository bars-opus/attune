import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_completed_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_introduction_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_account.dart';
import 'support/thirty_six_completion_support.dart';
import 'support/thirty_six_fakes.dart';
import 'support/thirty_six_journey_support.dart';

/// 36 Questions' chapter answers and Your journey: what each shows, how
/// they read again, removing an answer, opening and inviting from the
/// journey, and how they read and fit.
void main() {
  setUpAll(loadGameTestFonts);

  const removed = 'This answer was removed.';
  const hidden = 'Shown once you have each answered.';
  const binTooltip = 'Remove your answer';
  const removeTitle = 'Remove your answer?';
  const removeMessage =
      'It is removed from here. Ama sees "This answer was removed."';
  const removeFailed = 'Your answer could not be removed. Try again.';
  const inviteFailed = 'The invitation could not be sent. Try again.';
  final completedLine = MyDateFormat.join([
    'Completed',
    MyDateFormat.toDate(thirtySixFinishedOn.toLocal()),
  ]);

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late FakeThirtySixJourneyReads journey;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    journey = FakeThirtySixJourneyReads();
  });
  tearDown(() async {
    await live.close();
    await journey.close();
  });

  List<Override> overrides({String? partnerName = 'Ama'}) => [
    ...thirtySixOverrides(
      repository: repository,
      calls: calls,
      partnerName: partnerName,
    ),
    live.override,
    // The waiting screen's poll is answered, should a chapter reach it.
    FakeThirtySixRoundPoll().override,
    ...journey.overrides(),
  ];

  void stubRemove({int fail = 0, FutureOr<void> Function()? then}) {
    var failing = fail;
    when(
      () => repository.removeAnswer(
        answerId: any(named: 'answerId'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {
      if (failing > 0) {
        failing--;
        throw Exception('offline');
      }
      await then?.call();
    });
  }

  VerificationResult verifyRemove() => verify(
    () => repository.removeAnswer(
      answerId: any(named: 'answerId'),
      userId: any(named: 'userId'),
    ),
  );

  /// The chapter's answers for s1, chapter 1, alone; the live channel speaks
  /// just after the opening read, as on a phone.
  Future<void> pumpAnswers(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    Size size = phone,
    ThemeData? theme,
  }) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameHost(
        const ThirtySixChapterHistoryScreen(sessionId: 's1', chapter: 1),
        prefs: await testPrefs(),
        reduceMotion: true,
        theme: theme,
        overrides: overrides(partnerName: partnerName),
      ),
    );
    // The gate asks for its read after its first frame: the live event
    // lands just after that opening read.
    await tester.pump();
    live.fire();
    await tester.pumpAndSettle();
  }

  /// Your journey for j1, pushed over an opener (or the first page without
  /// [opener]), settled.
  Future<void> pumpJourney(
    WidgetTester tester, {
    bool opener = true,
    ThemeData? theme,
    String? partnerName = 'Ama',
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      thirtySixJourneyApp(
        prefs: await testPrefs(),
        overrides: overrides(partnerName: partnerName),
        opener: opener,
        theme: theme,
      ),
    );
    if (opener) {
      await tester.pumpAndSettle();
      await tester.tap(find.text(openYourJourneyLabel));
      await tester.pump();
    }
    // The gate asks for its reads after its first frame.
    await tester.pump();
    // As on a phone: the couple's events speak just after Your journey's
    // opening read.
    journey.event();
    await tester.pumpAndSettle();
  }

  Finder panelOf(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(ThirtySixAnswerPanel),
  );

  /// The text of round [number]'s panel labelled [label].
  Finder inPanel(int number, String label, String text) => find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byKey(ValueKey('thirty-six-answers-round-$number')),
    ),
    matching: find.text(text),
  );

  /// The answers' scrolling body.
  Finder body() =>
      find
          .descendant(
            of: find.byType(ThirtySixScaffold),
            matching: find.byType(SingleChildScrollView),
          )
          .first;

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable:
          find.descendant(of: body(), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
  }

  /// Rows of Your journey, by their chapter's title.
  Finder rowOf(String title) => find.ancestor(
    of: find.text(title),
    matching: find.byKey(ValueKey('thirty-six-journey-row-$title')),
  );

  group('the chapter\'s answers', () {
    testWidgets('each round shows the question and the two answers, by name', (
      tester,
    ) async {
      // Two revealed, a third answered by the viewer only, the rest not
      // reached.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 3, revealed: 2);
      await pumpAnswers(tester);

      // The header: the chapter's title.
      expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
      expect(find.text('Question 1'), findsOneWidget);
      expect(find.text('Question 1?'), findsOneWidget);
      expect(inPanel(1, 'You', 'My answer 1'), findsOneWidget);
      expect(inPanel(1, 'Ama', 'Their answer 1'), findsOneWidget);
      // Stacked: the viewer's answer above the partner's.
      final round = find.byKey(const ValueKey('thirty-six-answers-round-1'));
      final you = find.descendant(of: round, matching: panelOf('You'));
      final ama = find.descendant(of: round, matching: panelOf('Ama'));
      expect(tester.getRect(you).bottom, lessThan(tester.getRect(ama).top));
      expect(tester.getRect(you).left, tester.getRect(ama).left);
      // By name: never "Partner".
      expect(find.text('Partner'), findsNothing);
      expect(find.textContaining('Partner'), findsNothing);
      // The round the viewer answered is there; one nobody has reached is
      // not (its question is not given away).
      await scrollTo(tester, find.text('Question 3?'));
      expect(find.text('Question 3?'), findsOneWidget);
      expect(find.text('Question 4?'), findsNothing);
      expect(find.text('Question 12?'), findsNothing);

      // With no name: "Your partner".
      await tester.pumpWidget(const SizedBox());
      await pumpAnswers(tester, partnerName: null);
      expect(inPanel(1, 'Your partner', 'Their answer 1'), findsOneWidget);
      expect(find.text('Partner'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a partner\'s answer not yet revealed is not shown', (
      tester,
    ) async {
      // Review Focus 5. Round 2 carries words of the partner's although it
      // is not revealed: the screen shows what may be shown, never text the
      // server should not have sent.
      calls.snapshots['s1'] = thirtySixSnapshot(
        rounds: [
          thirtySixRoundView(number: 1, bothAnswered: true),
          const ThirtySixRoundView(
            id: 'r2',
            number: 2,
            question: 'Question 2?',
            bothAnswered: false,
            myAnswerId: 'a-me-2',
            myAnswer: 'My answer 2',
            partnerAnswer: 'Not for your eyes yet',
          ),
        ],
      );
      await pumpAnswers(tester);

      expect(inPanel(2, 'You', 'My answer 2'), findsOneWidget);
      expect(inPanel(2, 'Ama', hidden), findsOneWidget);
      expect(find.text('Not for your eyes yet'), findsNothing);
      // The control: a revealed round shows it.
      expect(inPanel(1, 'Ama', 'Their answer 1'), findsOneWidget);
      expect(inPanel(1, 'Ama', hidden), findsNothing);
    });

    testWidgets('opened a second time in the same app run, it shows the '
        'answers as they are now', (tester) async {
      // Review Focus 1.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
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
                                  (_) => const ThirtySixChapterHistoryScreen(
                                    sessionId: 's1',
                                    chapter: 1,
                                  ),
                            ),
                          ),
                      child: const Text('open the answers'),
                    ),
                  ),
                ),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: overrides(),
        ),
      );
      await tester.tap(find.text('open the answers'));
      await tester.pumpAndSettle();
      expect(inPanel(2, 'Ama', hidden), findsOneWidget);
      expect(calls.reads, ['s1']);

      Navigator.of(
        tester.element(find.byType(ThirtySixChapterHistoryScreen)),
      ).pop();
      await tester.pumpAndSettle();
      // Since then the partner answered Question 2.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 2);
      calls.hold = Completer<void>();
      await tester.tap(find.text('open the answers'));
      await tester.pumpAndSettle();
      // Read again, and until it is in: loading, never the last visit's.
      expect(calls.reads, ['s1', 's1']);
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.text(hidden), findsNothing);
      expect(find.text('My answer 1'), findsNothing);

      calls.hold!.complete();
      calls.hold = null;
      await tester.pumpAndSettle();
      expect(inPanel(2, 'Ama', 'Their answer 2'), findsOneWidget);
      expect(find.text(hidden), findsNothing);
    });

    testWidgets('a failed load says so plainly, and Try again loads', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 1, revealed: 1);
      // The opening read, and the one the live channel asks for just after.
      calls.failReads = 2;
      await pumpAnswers(tester);

      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.textContaining('network down'), findsNothing);
      expect(find.text('Question 1?'), findsNothing);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
      expect(inPanel(1, 'You', 'My answer 1'), findsOneWidget);
      expect(calls.reads.length, greaterThanOrEqualTo(2));
    });

    testWidgets('a chapter that is not there says so', (tester) async {
      // No such session: s1 reads as none.
      await pumpAnswers(tester);
      expect(find.text('This chapter could not be found.'), findsOneWidget);
      expect(find.text(GameStrings.backToGames), findsOneWidget);
      // The control: one that is there is its answers.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 1);
      await pumpAnswers(tester);
      expect(find.text('This chapter could not be found.'), findsNothing);
      expect(find.text('Question 1?'), findsOneWidget);
    });

    testWidgets('each bin says which answer it removes', (tester) async {
      final semantics = tester.ensureSemantics();
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 3, revealed: 2);
      await pumpAnswers(tester);
      await scrollTo(tester, find.text('Question 3?'));
      for (final number in [1, 2, 3]) {
        final bin = find.bySemanticsLabel(
          'Remove your answer to question $number',
        );
        expect(bin, findsOneWidget, reason: '$number');
        expect(
          tester
              .getSemantics(bin)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
      }
      // The tooltip stays short.
      expect(find.byTooltip(binTooltip), findsNWidgets(3));
      semantics.dispose();
    });

    testWidgets('a removal in flight shows it is working, until the chapter '
        'is back', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      final writing = Completer<void>();
      final rereading = Completer<void>();
      stubRemove(
        then: () async {
          await writing.future;
          calls.hold = rereading;
        },
      );
      await pumpAnswers(tester);
      Finder working() => find.descendant(
        of: find.byKey(const ValueKey('thirty-six-answers-round-1')),
        matching: find.byType(CircularProgressIndicator),
      );
      // The control: nothing working before.
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      // The write is held: working, by the round it is about.
      expect(working(), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('thirty-six-answers-round-2')),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );

      writing.complete();
      await tester.pumpAndSettle();
      // Written; the chapter is being read again: still working.
      expect(working(), findsOneWidget);

      rereading.complete();
      calls.hold = null;
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('with nothing answered yet, it says so', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot();
      await pumpAnswers(tester);
      expect(find.text('No answers yet.'), findsOneWidget);
      // The control: one answer is a list.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 1);
      await pumpAnswers(tester);
      expect(find.text('No answers yet.'), findsNothing);
      expect(find.text('Question 1?'), findsOneWidget);
    });

    for (final themed
        in <String, ThemeData>{
          'ThemeData.light()': ThemeData.light(),
          'app light theme': AppTheme.lightTheme,
        }.entries) {
      testWidgets('removing an answer asks first, readably in a light app '
          '(under ${themed.key})', (tester) async {
        // Review Focus 9.
        calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
        stubRemove();
        await pumpAnswers(tester, theme: themed.value);
        final reads = calls.reads.length;

        // Only the viewer's own answers carry a bin.
        expect(find.byTooltip(binTooltip), findsNWidgets(2));
        await tester.tap(find.byTooltip(binTooltip).first);
        await tester.pumpAndSettle();
        final title = find.text(removeTitle);
        expect(title, findsOneWidget);
        expect(find.text(removeMessage), findsOneWidget);
        final dialog = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Material),
        );
        expect(dialog, findsWidgets);
        final surface = tester.widget<Material>(dialog.first).color!;
        // Dark in a light app: the dialog took the game's theme.
        expect(surface.computeLuminance(), lessThan(0.05));
        expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
        for (final words in [removeTitle, removeMessage, 'Cancel', 'Remove']) {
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

        // Cancel removes nothing, and the bins work again.
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        verifyNever(
          () => repository.removeAnswer(
            answerId: any(named: 'answerId'),
            userId: any(named: 'userId'),
          ),
        );
        expect(find.text(removeTitle), findsNothing);
        expect(calls.reads.length, reads);
        await tester.tap(find.byTooltip(binTooltip).first);
        await tester.pumpAndSettle();
        expect(find.text(removeTitle), findsOneWidget);
      });
    }

    testWidgets('two taps on Remove remove once', (tester) async {
      // Review Focus 6.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      stubRemove(
        then:
            () =>
                calls.snapshots['s1'] = thirtySixSnapshot(
                  rounds: [
                    thirtySixRoundView(
                      number: 1,
                      bothAnswered: true,
                      myAnswerRemoved: true,
                    ),
                    thirtySixRoundView(number: 2, mine: true),
                  ],
                ),
      );
      await pumpAnswers(tester);

      // Two taps on the bin in one frame: one question.
      final bin = tester.widget<GameRoundButton>(
        find.descendant(
          of: find.byTooltip(binTooltip).first,
          matching: find.byType(GameRoundButton),
        ),
      );
      bin.onTap!();
      bin.onTap!();
      await tester.pumpAndSettle();
      expect(find.text(removeTitle), findsOneWidget);
      // Two taps on Remove in one frame: one removal, and the screen stays.
      final remove = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Remove'),
      );
      remove.onPressed!();
      remove.onPressed!();
      await tester.pumpAndSettle();
      verify(
        () => repository.removeAnswer(answerId: 'a-me-1', userId: 'user-a'),
      ).called(1);
      verifyNever(
        () => repository.removeAnswer(
          answerId: any(named: 'answerId'),
          userId: any(named: 'userId'),
        ),
      );
      expect(find.byType(ThirtySixChapterHistoryScreen), findsOneWidget);
      expect(inPanel(1, 'You', removed), findsOneWidget);
    });

    testWidgets('after an account switch, Remove removes the answer of the '
        'account signed in now', (tester) async {
      // The game's id providers at their production bodies: read while
      // user-a was signed in, then user-b signs in, in the same app run.
      final account = ThirtySixSwitchingAccount();
      when(
        () => repository.getPartnerName(any(), any()),
      ).thenAnswer((_) async => 'Ama');
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      stubRemove();
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          const ThirtySixChapterHistoryScreen(sessionId: 's1', chapter: 1),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [
            ...thirtySixOverrides(
              repository: repository,
              calls: calls,
              account: account,
            ),
            live.override,
            ...journey.overrides(),
          ],
        ),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byTooltip(binTooltip), findsWidgets);

      account.userId = 'user-b';
      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      verify(
        () => repository.removeAnswer(answerId: 'a-me-1', userId: 'user-b'),
      ).called(1);
      verifyNever(
        () => repository.removeAnswer(
          answerId: any(named: 'answerId'),
          userId: 'user-a',
        ),
      );
    });

    testWidgets('a removal that fails says so and re-reads nothing', (
      tester,
    ) async {
      // Review Focus 3.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      stubRemove(fail: 1);
      await pumpAnswers(tester);
      final reads = calls.reads.length;

      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(find.text(removeFailed), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(calls.reads.length, reads);
      // The answer is as it was, and its bin works again.
      expect(inPanel(1, 'You', 'My answer 1'), findsOneWidget);
      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      expect(find.text(removeTitle), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      verifyRemove().called(2);
      expect(find.text(removeFailed), findsNothing);
    });

    testWidgets('a removal that worked keeps the bins quiet until the '
        'chapter is back', (tester) async {
      // Rule 2.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      final rereading = Completer<void>();
      stubRemove(then: () => calls.hold = rereading);
      await pumpAnswers(tester);
      final reads = calls.reads.length;

      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      verifyRemove().called(1);
      // The chapter is being read again: the list stays, its bins quiet.
      expect(calls.reads.length, reads + 1);
      expect(find.byTooltip(binTooltip), findsNWidgets(2));
      await tester.tap(find.byTooltip(binTooltip).last);
      await tester.pumpAndSettle();
      expect(find.text(removeTitle), findsNothing);

      rereading.complete();
      calls.hold = null;
      await tester.pumpAndSettle();
      // Back: the bins take a tap again.
      await tester.tap(find.byTooltip(binTooltip).last);
      await tester.pumpAndSettle();
      expect(find.text(removeTitle), findsOneWidget);
    });

    testWidgets('a removal that worked and read again, on the same list: the '
        'bins take a tap again', (tester) async {
      // Rule 2's fourth: the write keeps the player on this screen.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      stubRemove(
        then:
            () =>
                calls.snapshots['s1'] = thirtySixSnapshot(
                  rounds: [
                    thirtySixRoundView(
                      number: 1,
                      bothAnswered: true,
                      myAnswerRemoved: true,
                    ),
                    thirtySixRoundView(number: 2, mine: true),
                  ],
                ),
      );
      await pumpAnswers(tester);
      final reads = calls.reads.length;

      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      // Read again, with data: the same screen, the answer removed.
      expect(calls.reads.length, reads + 1);
      expect(find.byType(ThirtySixChapterHistoryScreen), findsOneWidget);
      expect(inPanel(1, 'You', removed), findsOneWidget);
      // A removed answer has no bin; the one left takes a tap.
      expect(find.byTooltip(binTooltip), findsOneWidget);
      await tester.tap(find.byTooltip(binTooltip));
      await tester.pumpAndSettle();
      expect(find.text(removeTitle), findsOneWidget);
    });

    testWidgets('a removal that worked, read again and failing: the error '
        'with Try again, not the list with live bins', (tester) async {
      // Rule 2, Review Focus 2.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 2, revealed: 1);
      stubRemove(then: () => calls.failReads = 1);
      await pumpAnswers(tester);

      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.text(GameStrings.tryAgain), findsOneWidget);
      expect(find.byTooltip(binTooltip), findsNothing);
      expect(find.text('Question 1?'), findsNothing);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
      expect(find.byTooltip(binTooltip), findsNWidgets(2));
      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      expect(find.text(removeTitle), findsOneWidget);
    });

    testWidgets('a partner\'s answer arriving while the list is open shows '
        'up', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 3, revealed: 2);
      await pumpAnswers(tester);
      await scrollTo(tester, find.text('Question 3?'));
      expect(inPanel(3, 'Ama', hidden), findsOneWidget);
      final reads = calls.reads.length;

      // The partner answers Question 3.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 3, revealed: 3);
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads.length, reads + 1);
      await scrollTo(tester, find.text('Their answer 3'));
      expect(inPanel(3, 'Ama', 'Their answer 3'), findsOneWidget);
      expect(find.text(hidden), findsNothing);
    });

    for (final themed in fitThemes.entries) {
      testWidgets('a 400-character answer and its neighbour both fit at 320 '
          'wide${fitThemeSuffix(themed.key, themed.value)}', (tester) async {
        const small = Size(320, 568);
        final mine = thirtySixLongAnswer('I');
        final theirs = thirtySixLongAnswer('They');
        expect(mine.length, 400);
        calls.snapshots['s1'] = thirtySixSnapshot(
          rounds: [
            ThirtySixRoundView(
              id: 'r1',
              number: 1,
              question: 'Question 1?',
              bothAnswered: true,
              myAnswerId: 'a-me-1',
              myAnswer: mine,
              partnerAnswer: theirs,
            ),
            thirtySixRoundView(number: 2, bothAnswered: true),
          ],
        );
        await pumpAnswers(tester, size: small, theme: themed.value);

        expect(tester.takeException(), isNull);
        final you = panelOf('You');
        final ama = panelOf('Ama');
        expect(you, findsNWidgets(2));
        for (final panel in [you.first, ama.first]) {
          final rect = tester.getRect(panel);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(small.width));
        }
        expect(
          tester.getRect(you.first).bottom,
          lessThanOrEqualTo(tester.getRect(ama.first).top),
        );
        // Each answer whole inside its panel.
        for (final (panel, words) in [(you.first, mine), (ama.first, theirs)]) {
          final text = find.descendant(of: panel, matching: find.text(words));
          expect(text, findsOneWidget);
          final inside = tester.getRect(panel);
          final drawn = tester.getRect(text);
          expect(drawn.left, greaterThanOrEqualTo(inside.left));
          expect(drawn.right, lessThanOrEqualTo(inside.right));
          expect(drawn.bottom, lessThanOrEqualTo(inside.bottom));
        }
        // The neighbour scrolls into view, whole.
        await scrollTo(tester, find.text('Their answer 2'));
        final next = tester.getRect(ama.last);
        expect(next.top, greaterThanOrEqualTo(0));
        expect(next.bottom, lessThanOrEqualTo(small.height));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Your journey', () {
    void inPlayOnChapter2() => inPlayOnChapter2Reads(journey);

    void betweenChapters() {
      journey.journey = thirtySixJourneyWith(completed: 1);
      journey.chapters = [thirtySixJourneySession('s1', 1, 'completed')];
      journey.completed = {1: 's1'};
    }

    testWidgets('Your journey shows each chapter as it stands, with the date '
        'it was finished', (tester) async {
      inPlayOnChapter2();
      await pumpJourney(tester);

      expect(find.text('Your journey'), findsOneWidget);
      expect(find.text('Chapter 2 of 3'), findsOneWidget);
      final titles = [
        'Chapter 1: Warm Up',
        'Chapter 2: Deeper',
        'Chapter 3: Vulnerable',
      ];
      for (final title in titles) {
        expect(rowOf(title), findsOneWidget, reason: title);
      }
      // In order, top to bottom.
      for (var i = 1; i < titles.length; i++) {
        expect(
          tester.getRect(rowOf(titles[i])).top,
          greaterThan(tester.getRect(rowOf(titles[i - 1])).bottom),
        );
      }
      expect(
        find.descendant(
          of: rowOf('Chapter 1: Warm Up'),
          matching: find.text(completedLine),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rowOf('Chapter 1: Warm Up'),
          matching: find.text('View'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rowOf('Chapter 2: Deeper'),
          matching: find.text('In progress'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rowOf('Chapter 3: Vulnerable'),
          matching: find.text('After Chapter 2'),
        ),
        findsOneWidget,
      );
      // Each row is one control, at least 48 high.
      for (final title in titles) {
        expect(tester.getSize(rowOf(title)).height, greaterThanOrEqualTo(48));
      }
      // The community entry has moved to the landing page.
      expect(find.text('From the community'), findsNothing);
      expect(tester.takeException(), isNull);

      // Complete: the line says so, and every row was finished.
      await tester.pumpWidget(const SizedBox());
      journey.journey = thirtySixJourneyWith(completed: 3, status: 'completed');
      journey.chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'completed'),
        thirtySixJourneySession('s3', 3, 'completed'),
      ];
      journey.completed = {1: 's1', 2: 's2', 3: 's3'};
      await pumpJourney(tester);
      expect(find.text('Journey complete'), findsOneWidget);
      expect(find.text(completedLine), findsNWidgets(3));
      expect(find.text('Chapter 2 of 3'), findsNothing);
    });

    testWidgets('View opens a finished chapter\'s answers', (tester) async {
      // Decision 17. Chapter 1's newest session is a replay that was ended:
      // the row, its date and View come from the journey and the completed
      // session, not from the newest one.
      journey.journey = thirtySixJourneyWith(completed: 1);
      journey.chapters = [
        thirtySixJourneySession('s1-again', 1, 'abandoned'),
        thirtySixJourneySession('s2', 2, 'active'),
      ];
      journey.completed = {1: 's1'};
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
      );
      await pumpJourney(tester);
      expect(
        find.descendant(
          of: rowOf('Chapter 1: Warm Up'),
          matching: find.text(completedLine),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterHistoryScreen), findsOneWidget);
      // The completed session, never the newest one of the chapter.
      expect(calls.reads, isNotEmpty);
      expect(calls.reads.toSet(), {'s1'});
      expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
      expect(inPanel(1, 'Ama', 'Their answer 1'), findsOneWidget);
    });

    testWidgets('two taps on a row push one screen; back, it pushes again', (
      tester,
    ) async {
      inPlayOnChapter2();
      journey.completed = {1: 's1'};
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
      );
      calls.snapshots['s2'] = thirtySixSnapshot(sessionId: 's2', chapter: 2);
      await pumpJourney(tester);

      VoidCallback tapOf(String title) =>
          tester
              .widget<GestureDetector>(
                find.descendant(
                  of: rowOf(title),
                  matching: find.byType(GestureDetector),
                ),
              )
              .onTap!;

      for (final (title, screen) in [
        ('Chapter 1: Warm Up', ThirtySixChapterHistoryScreen),
        ('Chapter 2: Deeper', ThirtySixSessionRouterScreen),
      ]) {
        final tap = tapOf(title);
        // Both in one frame, before the first push has drawn.
        tap();
        tap();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: title);
        expect(
          find.byType(screen, skipOffstage: false),
          findsOneWidget,
          reason: title,
        );
        Navigator.of(tester.element(find.byType(screen))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);

        // The control: back on Your journey, the row opens it again.
        await tester.tap(rowOf(title));
        await tester.pumpAndSettle();
        expect(find.byType(screen), findsOneWidget, reason: title);
        Navigator.of(tester.element(find.byType(screen))).pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('after a chapter opened from here replaces its own route, the '
        'rows open again', (tester) async {
      // What Start Chapter, Continue Chapter, See your journey and Play
      // again do: the chapter's route replaced, whose push never completes.
      inPlayOnChapter2();
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
      );
      calls.snapshots['s2'] = thirtySixSnapshot(sessionId: 's2', chapter: 2);
      calls.snapshots['s3'] = thirtySixSnapshot(sessionId: 's3', chapter: 3);
      await pumpJourney(tester);

      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pushReplacementNamed('thirtySixSession', extra: 's3');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ThirtySixSessionRouterScreen>(
              find.byType(ThirtySixSessionRouterScreen),
            )
            .sessionId,
        's3',
      );
      Navigator.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);

      // The chapter in play opens again.
      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();

      // And View opens the finished chapter's answers.
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterHistoryScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the chapter in play opens the game; the next one asks '
        'before inviting', (tester) async {
      inPlayOnChapter2();
      calls.snapshots['s2'] = thirtySixSnapshot(sessionId: 's2', chapter: 2);
      await pumpJourney(tester);

      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(calls.reads, contains('s2'));
      // The journey is still behind it.
      Navigator.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);

      // Between chapters: Chapter 2 is the next one, and asks first.
      await tester.pumpWidget(const SizedBox());
      betweenChapters();
      final asked = stubThirtySixInvite(repository, sessionId: 's2');
      calls.snapshots['s2'] = thirtySixSnapshot(
        sessionId: 's2',
        chapter: 2,
        status: 'invited',
      );
      await pumpJourney(tester);
      final next = rowOf('Chapter 2: Deeper');
      expect(
        find.descendant(of: next, matching: find.text('Invite Ama')),
        findsOneWidget,
      );
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Invite Ama to Chapter 2?'), findsOneWidget);
      // Not now: nothing is sent, nothing opened.
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(asked, isEmpty);
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);

      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(asked, [2]);
      // The new chapter opens in the journey's place.
      expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsNothing);
      Navigator.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text(openYourJourneyLabel), findsOneWidget);
    });

    testWidgets('opened over the chapter\'s end and closed again: the end '
        'stays as it was, closed once', (tester) async {
      // Chapter 1 answered through, not yet closed: opened from Your
      // journey, its end closes it. View answers goes over the end, and
      // coming back closes nothing again.
      journey.journey = thirtySixJourneyWith();
      journey.chapters = [thirtySixJourneySession('s1', 1, 'active')];
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 12);
      final closes = stubThirtySixClose(
        repository,
        chapter: 1,
        then:
            () =>
                calls.snapshots['s1'] = thirtySixSnapshot(
                  status: 'completed',
                  mine: 12,
                  revealed: 12,
                ),
      );
      stubThirtySixReflections(repository);
      await pumpJourney(tester);
      await tester.tap(rowOf('Chapter 1: Warm Up'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterCompletionScreen), findsOneWidget);
      expect(closes.value, 1);

      await tester.tap(find.text('View answers'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterHistoryScreen), findsOneWidget);
      expect(inPanel(1, 'Ama', 'Their answer 1'), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(ThirtySixChapterHistoryScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterHistoryScreen), findsNothing);
      expect(find.byType(ThirtySixChapterCompletionScreen), findsOneWidget);
      expect(find.text('View answers'), findsOneWidget);
      expect(closes.value, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('while an invitation is sent, Your journey is busy and its '
        'rows take no tap', (tester) async {
      betweenChapters();
      final sending = Completer<void>();
      final asked = stubThirtySixInvite(
        repository,
        sessionId: 's2',
        then: () => sending.future,
      );
      calls.snapshots['s2'] = thirtySixSnapshot(
        sessionId: 's2',
        chapter: 2,
        status: 'invited',
      );
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
      );
      await pumpJourney(tester);
      // The control: nothing working before.
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(asked, [2]);
      // Being sent: the working ring, and View takes no tap.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterHistoryScreen), findsNothing);
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);

      sending.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
    });

    testWidgets('a removal over the chapter\'s end whose re-read fails: '
        'one Try again, and the end is there to go back to', (tester) async {
      journey.journey = thirtySixJourneyWith();
      journey.chapters = [thirtySixJourneySession('s1', 1, 'active')];
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 12);
      final closes = stubThirtySixClose(
        repository,
        chapter: 1,
        then:
            () =>
                calls.snapshots['s1'] = thirtySixSnapshot(
                  status: 'completed',
                  mine: 12,
                  revealed: 12,
                ),
      );
      stubThirtySixReflections(repository);
      // The one read of the chapter, the answers' and the game's under it.
      stubRemove(then: () => calls.failReads = 1);
      await pumpJourney(tester);
      await tester.tap(rowOf('Chapter 1: Warm Up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View answers'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(binTooltip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(calls.failReads, 0);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.byTooltip(binTooltip), findsWidgets);

      Navigator.of(
        tester.element(find.byType(ThirtySixChapterHistoryScreen)),
      ).pop();
      await tester.pumpAndSettle();
      // No second error screen: the game was read again by the same Try
      // again.
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
      expect(find.byType(ThirtySixChapterCompletionScreen), findsOneWidget);
      expect(closes.value, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('two taps on Invite ask once', (tester) async {
      // Review Focus 6.
      betweenChapters();
      final asked = stubThirtySixInvite(repository, sessionId: 's2');
      calls.snapshots['s2'] = thirtySixSnapshot(
        sessionId: 's2',
        chapter: 2,
        status: 'invited',
      );
      await pumpJourney(tester);

      // Two taps in one frame, before the question is drawn over the row.
      final row = tester.widget<GestureDetector>(
        find.descendant(
          of: rowOf('Chapter 2: Deeper'),
          matching: find.byType(GestureDetector),
        ),
      );
      row.onTap!();
      row.onTap!();
      await tester.pumpAndSettle();
      expect(find.text('Invite Ama to Chapter 2?'), findsOneWidget);
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(asked, [2]);
    });

    testWidgets('an invitation from Your journey that fails says so in '
        'place, re-reads nothing, and can be sent again', (tester) async {
      // Rule 1.
      betweenChapters();
      final asked = stubThirtySixInvite(repository, sessionId: 's2', fail: 1);
      calls.snapshots['s2'] = thirtySixSnapshot(
        sessionId: 's2',
        chapter: 2,
        status: 'invited',
      );
      await pumpJourney(tester);
      final reads = (
        journey.journeyReads.length,
        journey.chapterReads,
        journey.completedReads,
      );

      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(asked, [2]);
      expect(find.text(inviteFailed), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      // Nothing read again.
      expect((
        journey.journeyReads.length,
        journey.chapterReads,
        journey.completedReads,
      ), reads);
      // Under the rows.
      expect(
        tester.getRect(find.text(inviteFailed)).top,
        greaterThan(tester.getRect(rowOf('Chapter 3: Vulnerable')).bottom),
      );

      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(asked, [2, 2]);
      expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
    });

    testWidgets('an invitation that worked, and the new chapter cannot be '
        'read: its error with Try again', (tester) async {
      // Rule 2: the screen left; the router's first read failing is its
      // error screen, and Try again reads it.
      betweenChapters();
      stubThirtySixInvite(
        repository,
        sessionId: 's2',
        then: () => calls.failReads = 1,
      );
      calls.snapshots['s2'] = thirtySixSnapshot(
        sessionId: 's2',
        chapter: 2,
        status: 'invited',
      );
      await pumpJourney(tester);

      await tester.tap(rowOf('Chapter 2: Deeper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsNothing);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
    });

    testWidgets('a later chapter takes no tap', (tester) async {
      final semantics = tester.ensureSemantics();
      inPlayOnChapter2();
      await pumpJourney(tester);

      SemanticsData row(String title) =>
          tester
              .getSemantics(find.bySemanticsLabel(RegExp('^$title')))
              .getSemanticsData();
      // The control: the first row's action is there.
      expect(row('Chapter 1: Warm Up').hasAction(SemanticsAction.tap), isTrue);
      expect(row('Chapter 2: Deeper').hasAction(SemanticsAction.tap), isTrue);
      expect(
        row('Chapter 3: Vulnerable').hasAction(SemanticsAction.tap),
        isFalse,
      );
      // And a tap on it does nothing.
      await tester.tap(rowOf('Chapter 3: Vulnerable'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyOverviewScreen), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      semantics.dispose();
    });

    testWidgets('finished a chapter and come back: the journey has moved on', (
      tester,
    ) async {
      // Decision 20: both providers are read again on open, and again when
      // the player comes back from the chapter.
      journey.journey = thirtySixJourneyWith();
      journey.chapters = [thirtySixJourneySession('s1', 1, 'active')];
      calls.snapshots['s1'] = thirtySixSnapshot();
      await pumpJourney(tester);
      expect(find.text('Chapter 1 of 3'), findsOneWidget);
      final opened = (journey.journeyReads.length, journey.chapterReads);
      expect(opened.$1, greaterThanOrEqualTo(1));

      await tester.tap(rowOf('Chapter 1: Warm Up'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      // Chapter 1 is finished while the player is there.
      betweenChapters();
      Navigator.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(journey.journeyReads.length, opened.$1 + 1);
      expect(journey.chapterReads, opened.$2 + 1);
      expect(find.text('Chapter 2 of 3'), findsOneWidget);
      expect(find.text(completedLine), findsOneWidget);
      expect(find.text('Invite Ama'), findsOneWidget);

      // Opened again in the same app run: read again, and loading until it
      // is in, never the last visit's.
      Navigator.of(
        tester.element(find.byType(ThirtySixJourneyOverviewScreen)),
      ).pop();
      await tester.pumpAndSettle();
      journey.journey = thirtySixJourneyWith(completed: 2);
      journey.chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'completed'),
      ];
      journey.completed = {1: 's1', 2: 's2'};
      journey.hold = Completer<void>();
      await tester.tap(find.text(openYourJourneyLabel));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.text('Chapter 2 of 3'), findsNothing);
      journey.hold!.complete();
      journey.hold = null;
      await tester.pumpAndSettle();
      expect(find.text('Chapter 3 of 3'), findsOneWidget);
      expect(find.text(completedLine), findsNWidgets(2));
    });

    testWidgets('the partner moving reads the journey again', (tester) async {
      betweenChapters();
      await pumpJourney(tester);
      expect(find.text('Invite Ama'), findsOneWidget);
      final reads = journey.journeyReads.length;

      // Ama invited Chapter 2 from her phone.
      journey.chapters = [
        thirtySixJourneySession('s1', 1, 'completed'),
        thirtySixJourneySession('s2', 2, 'invited'),
      ];
      journey.event();
      await tester.pumpAndSettle();
      expect(journey.journeyReads.length, reads + 1);
      expect(find.text('Invite Ama'), findsNothing);
      expect(
        find.descendant(
          of: rowOf('Chapter 2: Deeper'),
          matching: find.text('In progress'),
        ),
        findsOneWidget,
      );

      // A re-read the player did not cause that fails keeps the journey.
      journey.failReads = 1;
      journey.event();
      await tester.pumpAndSettle();
      // It was read, and failed.
      expect(journey.failReads, 0);
      expect(journey.journeyReads.length, reads + 2);
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
      expect(find.text('Chapter 2 of 3'), findsOneWidget);
    });

    testWidgets('opened, it asks for its three reads together, not one after '
        'another', (tester) async {
      betweenChapters();
      final held = Completer<void>();
      journey.hold = held;
      useSurface(tester, phone);
      await tester.pumpWidget(
        thirtySixJourneyApp(
          prefs: await testPrefs(),
          overrides: overrides(),
          opener: false,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // The journey read is out and held: the other two are out with it.
      expect(journey.journeyReads, hasLength(1));
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(journey.chapterReads, 1);
      expect(journey.completedReads, 1);

      journey.hold = null;
      held.complete();
      await tester.pumpAndSettle();
      expect(find.text('Chapter 2 of 3'), findsOneWidget);
      // Each asked once.
      expect(journey.journeyReads, hasLength(1));
      expect(journey.chapterReads, 1);
      expect(journey.completedReads, 1);
    });

    testWidgets('a journey that cannot be read says so plainly, and Try '
        'again reads it; one that is not there says so', (tester) async {
      betweenChapters();
      // The opening read, and the one the couple's events ask for just
      // after.
      journey.failReads = 2;
      await pumpJourney(tester);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.textContaining('network down'), findsNothing);
      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text('Chapter 2 of 3'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      journey.journey = null;
      await pumpJourney(tester);
      expect(find.text('This journey could not be found.'), findsOneWidget);
      expect(find.text('Chapter 1 of 3'), findsNothing);
    });
  });

  test(
    'each chapter\'s completed session is the first of it, newest first',
    () {
      expect(thirtySixFirstPerChapter(const []), isEmpty);
      expect(
        thirtySixFirstPerChapter(const [
          {'id': 's1-again', 'chapter': 1},
          {'id': 's2', 'chapter': 2},
          {'id': 's1', 'chapter': 1},
          {'id': 'bad', 'chapter': '3'},
          {'id': null, 'chapter': 3},
        ]),
        {1: 's1-again', 2: 's2'},
      );
    },
  );

  group('everything on both can be read', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'app light theme': AppTheme.lightTheme,
    };

    void expectReadable(WidgetTester tester) {
      final ink = thirtySixInkWhereItSits(tester);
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
              (piece) => '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
            ),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    }

    for (final themed in lightApps.entries) {
      testWidgets('the answers, in a light app too (under ${themed.key})', (
        tester,
      ) async {
        calls.snapshots['s1'] = thirtySixSnapshot(
          rounds: [
            thirtySixRoundView(number: 1, bothAnswered: true),
            thirtySixRoundView(
              number: 2,
              bothAnswered: true,
              partnerAnswerRemoved: true,
            ),
            thirtySixRoundView(number: 3, mine: true),
          ],
        );
        await pumpAnswers(tester, theme: themed.value);
        expect(find.text(removed), findsOneWidget);
        expectReadable(tester);
      });

      testWidgets('Your journey, in a light app too (under ${themed.key})', (
        tester,
      ) async {
        inPlayOnChapter2Reads(journey);
        await pumpJourney(tester, theme: themed.value);
        expect(find.text('Chapter 2 of 3'), findsOneWidget);
        expectReadable(tester);
      });
    }
  });
}

/// Chapter 1 done, Chapter 2 in play.
void inPlayOnChapter2Reads(FakeThirtySixJourneyReads journey) {
  journey.journey = thirtySixJourneyWith(completed: 1);
  journey.chapters = [
    thirtySixJourneySession('s1', 1, 'completed'),
    thirtySixJourneySession('s2', 2, 'active'),
  ];
  journey.completed = {1: 's1'};
}
