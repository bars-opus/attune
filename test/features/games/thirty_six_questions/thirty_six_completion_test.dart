import 'dart:async';

import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import 'support/thirty_six_completion_support.dart';
import 'support/thirty_six_fakes.dart';

/// A chapter's end and the journey's, on the shell's completion screen:
/// the chapter closed once through its write gate, the reflection, View
/// answers, the next chapter or the journey's end, Play again, Back to
/// games, and the rules of a write on each.
void main() {
  setUpAll(loadGameTestFonts);

  const cannotClose = 'This chapter could not be closed.';
  const inviteFailed = 'The invitation could not be sent. Try again.';
  const summary = 'You and Ama showed up for Deeper.';
  const thread = 'One thread in your answers';
  const observation = 'Home came up in each of your answers, in its own way.';
  const journeyObservation =
      'You kept coming back to the small rituals that make a week feel '
      'like yours.';
  const inviteTitle = 'Invite Ama to Chapter 3?';
  const inviteBody = 'Chapter 3: Vulnerable. 12 questions, about 20 minutes.';

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late FakeThirtySixRoundPoll poll;
  late FakeSoundService sound;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    poll = FakeThirtySixRoundPoll();
    sound = FakeSoundService();
    stubThirtySixReflections(repository);
  });
  tearDown(() => live.close());

  /// The chapter's end of chapter [chapter], closed on the server by the
  /// close: it reads completed from then on.
  ValueNotifier<int> endOf({
    int chapter = 2,
    bool journeyCompleted = false,
    int fail = 0,
    FutureOr<void> Function()? before,
    FutureOr<void> Function()? then,
  }) {
    calls.snapshots['s1'] = thirtySixEndSnapshot(chapter: chapter);
    return stubThirtySixClose(
      repository,
      chapter: chapter,
      journeyCompleted: journeyCompleted,
      fail: fail,
      before: before,
      then: () async {
        calls.snapshots['s1'] = thirtySixEndSnapshot(
          chapter: chapter,
          status: 'completed',
        );
        await then?.call();
      },
    );
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    List<Override> extra = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      thirtySixCompletionApp(
        prefs: await testPrefs(),
        sound: sound,
        overrides: [
          ...thirtySixOverrides(
            repository: repository,
            calls: calls,
            partnerName: partnerName,
          ),
          live.override,
          poll.override,
          currentLocaleProvider.overrideWithValue(const Locale('en')),
          ...extra,
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens [label] from the first page. As on a phone, the live channel
  /// speaks just after the opening read.
  Future<void> open(
    WidgetTester tester, [
    String label = openChapterLabel,
  ]) async {
    await tester.tap(find.text(label));
    await tester.pump();
    // The older route's door hands over to the session router after its
    // first frame.
    if (label == openOldRouteLabel) await tester.pump();
    // The gate asks for its read after its first frame.
    await tester.pump();
    live.fire();
    await tester.pumpAndSettle();
  }

  /// Keeps debugPrint off the test's output until [restoreLog], and
  /// returns what it said. Restored inside the test: the binding checks it
  /// before any tear-down runs.
  DebugPrintCallback? savedLog;
  List<String> quietLog() {
    final said = <String>[];
    savedLog = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => said.add('$message');
    return said;
  }

  void restoreLog() => debugPrint = savedLog!;

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  int writesLanded(WidgetTester tester) =>
      container(tester).read(gameWriteLandedProvider('s1'));

  GameCompleteScreen complete(WidgetTester tester) =>
      tester.widget<GameCompleteScreen>(find.byType(GameCompleteScreen));

  GamePrimaryButton primary(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton));

  GameSecondaryButton secondary(WidgetTester tester, String label) =>
      tester.widget<GameSecondaryButton>(
        find.widgetWithText(GameSecondaryButton, label),
      );

  /// Every word on screen.
  List<String> words(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(find.byType(Text)))
      text.data ?? text.textSpan?.toPlainText() ?? '',
  ];

  /// The invitation to chapter 3 as its sender reads it: s2.
  void nextChapterReads() {
    calls.snapshots['s2'] = thirtySixSnapshot(
      sessionId: 's2',
      chapter: 3,
      status: 'invited',
    );
  }

  group('the chapter\'s end', () {
    testWidgets('after the last reveal, Next shows the chapter\'s end', (
      tester,
    ) async {
      final closes = endOf();
      await pumpApp(
        tester,
        extra: [
          thirtySixVisitProvider.overrideWith(
            (ref, sessionId) =>
                const ThirtySixVisit(begun: true, lookingAtRoundId: 'r12'),
          ),
        ],
      );
      await open(tester);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Question 12 of 12'), findsOneWidget);
      expect(closes.value, 0);

      await tester.tap(
        find.widgetWithText(GamePrimaryButton, GameStrings.next),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsNothing);
      expect(find.byType(ThirtySixChapterCompletionScreen), findsOneWidget);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(find.text('Chapter 2: Deeper'), findsOneWidget);
      expect(find.text(summary), findsOneWidget);
      expect(closes.value, 1);
      verify(() => repository.completeChapter('s1')).called(1);
      // The reveal, Next's tap, and the win, once each.
      expect(sound.played, [
        AppSound.gameReveal,
        AppSound.gameTap,
        AppSound.gameComplete,
      ]);
      expect(complete(tester).busy, isFalse);
    });

    testWidgets('the chapter is closed once, and named', (tester) async {
      final closes = endOf();
      await pumpApp(tester);
      await open(tester);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      // The chapter's title, never the widget's own name.
      expect(find.text('Chapter 2: Deeper'), findsOneWidget);
      expect(find.textContaining('ThirtySix'), findsNothing);
      expect(find.textContaining('Instance of'), findsNothing);
      expect(find.textContaining('widget'), findsNothing);
      expect(closes.value, 1);
      final screen = tester.state(
        find.byType(ThirtySixChapterCompletionScreen),
      );

      // The chapter read again (the partner's phone, a reconnect), and the
      // router drawing it again from what it reads now: completed.
      live.fire();
      await tester.pumpAndSettle();
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.snapshots['s1']!.status, 'completed');
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(
        tester.state(find.byType(ThirtySixChapterCompletionScreen)),
        same(screen),
      );
      expect(closes.value, 1);
      // Opened at its end, every question already revealed: an old result,
      // silent (decision 30). Reached by playing, it sounds once: 'after
      // the last reveal, Next shows the chapter's end'.
      expect(sound.played, isEmpty);
      expect(complete(tester).busy, isFalse);
    });

    testWidgets('a live event straight after it opens closes nothing twice '
        'and opens no button early', (tester) async {
      final close = Completer<void>();
      final reread = Completer<void>();
      final closes = endOf(
        before: () => close.future,
        then: () => calls.hold = reread,
      );
      await pumpApp(tester);
      final readsBefore = calls.reads.length;
      await tester.tap(find.text(openChapterLabel));
      await tester.pump();
      // The gate asks for its read after its first frame: the first event
      // lands while that opening read is out.
      await tester.pump();
      final readsAtOpen = calls.reads.length;
      expect(readsAtOpen, readsBefore + 1);
      live.fire();
      await tester.pump();
      // It landed: the chapter was read again.
      expect(calls.reads.length, greaterThan(readsAtOpen));
      live.fire();
      await tester.pumpAndSettle();
      // Closing: the loading mark, and one close however often it is read.
      expect(closes.value, 1);
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.byType(GameCompleteScreen), findsNothing);

      close.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(complete(tester).busy, isTrue);
      // A live event while the chapter is read again: still quiet.
      live.fire();
      await tester.pump();
      await tester.pump();
      expect(complete(tester).busy, isTrue);
      expect(closes.value, 1);

      calls.hold = null;
      reread.complete();
      await tester.pumpAndSettle();
      expect(complete(tester).busy, isFalse);
      expect(closes.value, 1);
      // Opened at its end: silent (decision 30).
      expect(sound.played, isEmpty);
    });

    testWidgets('opened by its older route, the door closes nothing and the '
        'router closes it once', (tester) async {
      final closes = endOf();
      await pumpApp(tester);
      await open(tester, openOldRouteLabel);
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(closes.value, 1);
      // Opened at its end: silent (decision 30).
      expect(sound.played, isEmpty);
      // In its place, not over it: back is the first page.
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text(openChapterLabel), findsOneWidget);
    });

    testWidgets('a chapter that cannot be closed says so in place, re-reads '
        'nothing, and Try again closes it', (tester) async {
      final close = Completer<void>();
      final closes = endOf(fail: 1, before: () => close.future);
      // Reached by playing (decision 30): the last reveal, then Next.
      await pumpApp(
        tester,
        extra: [
          thirtySixVisitProvider.overrideWith(
            (ref, sessionId) =>
                const ThirtySixVisit(begun: true, lookingAtRoundId: 'r12'),
          ),
        ],
      );
      await open(tester);
      await tester.tap(
        find.widgetWithText(GamePrimaryButton, GameStrings.next),
      );
      await tester.pump();
      await tester.pump();
      // The reveal's sound and Next's tap; the end's is still to come.
      expect(sound.played, [AppSound.gameReveal, AppSound.gameTap]);
      sound.played.clear();
      expect(closes.value, 1);
      final reads = calls.reads.length;

      close.complete();
      await tester.pumpAndSettle();
      expect(find.text(cannotClose), findsOneWidget);
      expect(find.text(GameStrings.tryAgain), findsOneWidget);
      expect(find.byType(GameCompleteScreen), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('not complete'), findsNothing);
      // Nothing read again, and nothing told the router a write landed.
      expect(calls.reads, hasLength(reads));
      expect(writesLanded(tester), 0);
      expect(sound.played, isEmpty);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(closes.value, 2);
      expect(find.text(cannotClose), findsNothing);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(find.text(summary), findsOneWidget);
      expect(writesLanded(tester), 1);
      expect(calls.reads.length, greaterThan(reads));
      expect(sound.played, [AppSound.gameComplete]);
    });

    testWidgets('a chapter just closed keeps its buttons quiet until the '
        'chapter is back', (tester) async {
      final reread = Completer<void>();
      final closes = endOf(then: () => calls.hold = reread);
      await pumpApp(tester);
      await tester.tap(find.text(openChapterLabel));
      await tester.pump();
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      // Settles with the chapter's re-read still out.
      await tester.pumpAndSettle();
      expect(closes.value, 1);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(complete(tester).busy, isTrue);
      expect(primary(tester).busy, isTrue);
      expect(secondary(tester, GameStrings.backToGames).onTap, isNull);
      expect(secondary(tester, 'View answers').onTap, isNull);

      await tester.tap(find.text('Start Chapter 3'));
      await tester.tap(find.text('View answers'));
      await tester.tap(find.text(GameStrings.backToGames));
      await tester.pump();
      expect(find.byType(Dialog), findsNothing);
      expect(find.textContaining('opened:'), findsNothing);
      expect(find.text(openChapterLabel), findsNothing);

      calls.hold = null;
      reread.complete();
      await tester.pumpAndSettle();
      // Closed, read again and still this screen: its buttons take a tap.
      expect(complete(tester).busy, isFalse);
      expect(primary(tester).busy, isFalse);
      await tester.tap(find.text('View answers'));
      await tester.pumpAndSettle();
      expect(find.text('opened:thirtySixChapterHistory:s1:2'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      expect(find.text(inviteTitle), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(closes.value, 1);
    });

    testWidgets('a chapter just closed, read again and failing: the error '
        'with Try again', (tester) async {
      final closes = endOf(then: () => calls.failReads = 1);
      await pumpApp(tester);
      await open(tester);
      expect(closes.value, 1);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.text(GameStrings.tryAgain), findsOneWidget);
      expect(find.byType(GameCompleteScreen), findsNothing);
      expect(find.text('Start Chapter 3'), findsNothing);
      expect(find.text('View answers'), findsNothing);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(complete(tester).busy, isFalse);
      expect(find.text('Start Chapter 3'), findsOneWidget);
      // Closed already: drawn again, it is not closed a second time.
      expect(closes.value, 1);
    });

    testWidgets('the reflection shows when there is one, and its absence '
        'breaks nothing', (tester) async {
      final said = quietLog();
      endOf();
      stubThirtySixReflections(repository, chapter: observation);
      await pumpApp(tester);
      await open(tester);
      expect(find.text(thread), findsOneWidget);
      expect(find.text(observation), findsOneWidget);

      // None read: one is generated.
      await tester.pumpWidget(const SizedBox());
      endOf();
      stubThirtySixReflections(repository, chapterGenerated: observation);
      await pumpApp(tester);
      await open(tester);
      expect(find.text(observation), findsOneWidget);

      // None at all, and a read that fails: the screen without it.
      for (final fail in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        endOf();
        stubThirtySixReflections(repository, fail: fail);
        await pumpApp(tester);
        await open(tester);
        expect(find.text(thread), findsNothing);
        // The control: the rest of the screen is there.
        expect(find.text(summary), findsOneWidget);
        expect(find.text('Start Chapter 3'), findsOneWidget);
        expect(find.textContaining('offline'), findsNothing);
        expect(tester.takeException(), isNull);
      }
      // The failure went to the log (the control), never to the screen.
      expect(said.where((line) => line.contains('did not load')), isNotEmpty);
      restoreLog();
    });

    testWidgets('View answers opens the chapter\'s answers', (tester) async {
      final closes = endOf();
      await pumpApp(tester);
      await open(tester);

      await tester.tap(find.text('View answers'));
      await tester.pumpAndSettle();
      expect(find.text('opened:thirtySixChapterHistory:s1:2'), findsOneWidget);
      // Over the chapter's end, not in its place.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(closes.value, 1);
    });

    testWidgets('Start Chapter 3 asks, invites and opens the new chapter', (
      tester,
    ) async {
      endOf();
      final invited = stubThirtySixInvite(repository);
      nextChapterReads();
      await pumpApp(tester);
      await open(tester);
      expect(
        find.descendant(
          of: find.byType(GamePrimaryButton),
          matching: find.byIcon(Icons.arrow_forward_rounded),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      expect(find.text(inviteTitle), findsOneWidget);
      expect(find.text(inviteBody), findsOneWidget);
      expect(invited, isEmpty);

      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(invited, [3]);
      expect(find.byType(ThirtySixChapterCompletionScreen), findsNothing);
      expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
      expect(calls.reads, contains('s2'));
      // In the chapter's end's place: back is the first page.
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text(openChapterLabel), findsOneWidget);
    });

    testWidgets('two taps on Start Chapter 3 ask once', (tester) async {
      endOf();
      final invited = stubThirtySixInvite(repository);
      nextChapterReads();
      await pumpApp(tester);
      await open(tester);

      // Two taps in one frame: the second lands before the dialog is drawn.
      final start = complete(tester).onPlayAgain!;
      start();
      start();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(invited, [3]);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('Not now leaves both buttons live, and nothing has failed', (
      tester,
    ) async {
      endOf();
      final invited = stubThirtySixInvite(repository);
      await pumpApp(tester);
      await open(tester);
      final landed = writesLanded(tester);

      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(invited, isEmpty);
      expect(find.byType(GameFailureLine), findsNothing);
      expect(find.text(inviteFailed), findsNothing);
      expect(complete(tester).busy, isFalse);
      expect(primary(tester).busy, isFalse);
      expect(secondary(tester, GameStrings.backToGames).onTap, isNotNull);
      expect(secondary(tester, 'View answers').onTap, isNotNull);
      expect(writesLanded(tester), landed);

      // The control: asked again, it is asked.
      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      expect(find.text(inviteTitle), findsOneWidget);
    });

    testWidgets('an invitation that fails says so in place, re-reads nothing, '
        'and can be sent again', (tester) async {
      endOf();
      final invited = stubThirtySixInvite(repository, fail: 1);
      nextChapterReads();
      await pumpApp(tester);
      await open(tester);
      final reads = calls.reads.length;
      final landed = writesLanded(tester);

      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(invited, [3]);
      expect(find.text(inviteFailed), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(calls.reads, hasLength(reads));
      expect(writesLanded(tester), landed);
      expect(primary(tester).busy, isFalse);

      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(invited, [3, 3]);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('an invitation that worked takes no second tap while the new '
        'chapter opens', (tester) async {
      endOf();
      final invited = stubThirtySixInvite(repository);
      nextChapterReads();
      await pumpApp(tester);
      await open(tester);

      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(invited, [3]);
      // Still on its way out, under the new chapter: quiet.
      final leaving = find.byType(GameCompleteScreen, skipOffstage: false);
      expect(leaving, findsOneWidget);
      final screen = tester.widget<GameCompleteScreen>(leaving);
      expect(screen.busy, isTrue);
      screen.onPlayAgain!();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(invited, [3]);
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('an invitation that worked, and the new chapter cannot be '
        'read: its error with Try again', (tester) async {
      endOf();
      stubThirtySixInvite(repository, then: () => calls.failReads = 1);
      nextChapterReads();
      await pumpApp(tester);
      await open(tester);

      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(find.byType(GameCompleteScreen), findsNothing);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.text('Start Chapter 3'), findsNothing);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('opened again on a new visit, it closes nothing and reads '
        'the journey again', (tester) async {
      final first = endOf();
      await pumpApp(tester);
      await open(tester);
      expect(find.text('Start Chapter 3'), findsOneWidget);
      await tester.tap(find.text(GameStrings.backToGames));
      await tester.pumpAndSettle();
      expect(find.text(aloneHub), findsOneWidget);
      // Back from the hub: where the game was opened from.
      await tester.tap(find.text(aloneHubBack));
      await tester.pumpAndSettle();
      expect(find.text(openChapterLabel), findsOneWidget);

      // Chapter 3 was finished since: read now, the journey is complete.
      // What the first visit was told is not shown again, and the chapter,
      // completed, is not closed again.
      final read = stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(status: 'completed'),
      );
      await open(tester);
      expect(first.value, 1);
      expect(read, ['j1']);
      expect(find.text('See your journey'), findsOneWidget);
      expect(find.text('Start Chapter 3'), findsNothing);
    });

    testWidgets('the older route on an ended chapter with every round '
        'revealed closes nothing', (tester) async {
      calls.snapshots['s1'] = thirtySixEndSnapshot(status: 'abandoned');
      final closes = stubThirtySixClose(repository);
      await pumpApp(tester);
      await open(tester, openOldRouteLabel);
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.text('This chapter has ended'), findsOneWidget);
      expect(closes.value, 0);
    });

    testWidgets('a close tried again and still out is waited for by the next '
        'visit, not asked a third time', (tester) async {
      final retried = Completer<void>();
      late final ValueNotifier<int> closes;
      closes = endOf(
        fail: 1,
        before: () => closes.value >= 2 ? retried.future : null,
      );
      await pumpApp(tester);
      await open(tester);
      expect(find.text(cannotClose), findsOneWidget);

      await tester.tap(find.text(GameStrings.tryAgain));
      await tester.pump();
      await tester.pump();
      expect(closes.value, 2);
      // Gone while it is out, and opened again.
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      await open(tester);
      expect(closes.value, 2);

      retried.complete();
      await tester.pumpAndSettle();
      expect(closes.value, 2);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(find.text('Start Chapter 3'), findsOneWidget);
    });

    testWidgets('the last chapter leads to the journey\'s end', (tester) async {
      // Where the couple stands, as the landing page read it: the journey
      // in progress. Closing the last chapter completes it.
      var inProgress = true;
      when(() => repository.getActiveJourney(any())).thenAnswer(
        (_) async => inProgress ? thirtySixJourney(completed: 2) : null,
      );
      when(
        () => repository.getJourneyChapters(any()),
      ).thenAnswer((_) async => const []);
      final closes = endOf(
        chapter: 3,
        journeyCompleted: true,
        then: () => inProgress = false,
      );
      stubThirtySixReflections(repository, journey: journeyObservation);
      await pumpApp(tester);
      final before = await container(
        tester,
      ).read(thirtySixStandingProvider.future);
      expect(before.journey, isNotNull);
      await open(tester);
      // Dropped once the chapter closed: read now, the journey is done.
      final after = await container(
        tester,
      ).read(thirtySixStandingProvider.future);
      expect(after.journey, isNull);
      expect(find.text('Chapter 3: Vulnerable'), findsOneWidget);
      expect(find.text('Start Chapter 4'), findsNothing);
      expect(find.text('See your journey'), findsOneWidget);

      await tester.tap(find.text('See your journey'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyCompletionScreen), findsOneWidget);
      expect(find.byType(ThirtySixChapterCompletionScreen), findsNothing);
      expect(find.text('36 Questions'), findsOneWidget);
      expect(find.text(journeyObservation), findsOneWidget);
      verifyNever(
        () => repository.sendContinuationInvite(
          journeyId: any(named: 'journeyId'),
          relationshipId: any(named: 'relationshipId'),
          initiatorId: any(named: 'initiatorId'),
          chapter: any(named: 'chapter'),
          locale: any(named: 'locale'),
        ),
      );
      expect(closes.value, 1);
      // The hub in the journey's place; back from it is the first page.
      await tester.tap(find.text(GameStrings.backToGames));
      await tester.pumpAndSettle();
      expect(find.text(aloneHub), findsOneWidget);
      await tester.tap(find.text(aloneHubBack));
      await tester.pumpAndSettle();
      expect(find.text(openChapterLabel), findsOneWidget);

      // The control: a journey not yet complete leads to the next chapter.
      await tester.pumpWidget(const SizedBox());
      endOf(chapter: 1);
      await pumpApp(tester);
      await open(tester);
      expect(find.text('Start Chapter 2'), findsOneWidget);
      expect(find.text('See your journey'), findsNothing);
    });

    testWidgets('a finished game opened later is silent; played to its end '
        'with the route open, it sounds once', (tester) async {
      int completions() =>
          sound.played.where((s) => s == AppSound.gameComplete).length;

      // Opened later: every question already revealed when the route
      // opened, so it only ever read the chapter at its end.
      endOf();
      await pumpApp(tester);
      await open(tester);
      expect(find.byType(ThirtySixChapterCompletionScreen), findsOneWidget);
      expect(find.text(summary), findsOneWidget);
      expect(completions(), 0);

      // Played to its end with the route open: the last reveal, then Next.
      await tester.pumpWidget(const SizedBox());
      sound.played.clear();
      endOf();
      await pumpApp(
        tester,
        extra: [
          thirtySixVisitProvider.overrideWith(
            (ref, sessionId) =>
                const ThirtySixVisit(begun: true, lookingAtRoundId: 'r12'),
          ),
        ],
      );
      await open(tester);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(completions(), 0);
      await tester.tap(
        find.widgetWithText(GamePrimaryButton, GameStrings.next),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterCompletionScreen), findsOneWidget);
      expect(completions(), 1);
    });

    testWidgets('Chapter 3\'s end sounds once: the chapter\'s, and the '
        'journey\'s screen is silent', (tester) async {
      var inProgress = true;
      when(() => repository.getActiveJourney(any())).thenAnswer(
        (_) async => inProgress ? thirtySixJourney(completed: 2) : null,
      );
      when(
        () => repository.getJourneyChapters(any()),
      ).thenAnswer((_) async => const []);
      endOf(chapter: 3, journeyCompleted: true, then: () => inProgress = false);
      stubThirtySixReflections(repository, journey: journeyObservation);
      await pumpApp(
        tester,
        extra: [
          thirtySixVisitProvider.overrideWith(
            (ref, sessionId) =>
                const ThirtySixVisit(begun: true, lookingAtRoundId: 'r12'),
          ),
        ],
      );
      await open(tester);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      await tester.tap(
        find.widgetWithText(GamePrimaryButton, GameStrings.next),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chapter 3: Vulnerable'), findsOneWidget);
      expect(
        sound.played.where((s) => s == AppSound.gameComplete),
        hasLength(1),
        reason: 'the chapter\'s end, reached by playing',
      );

      await tester.tap(find.text('See your journey'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixJourneyCompletionScreen), findsOneWidget);
      expect(find.text(journeyObservation), findsOneWidget);
      expect(
        sound.played.where((s) => s == AppSound.gameComplete),
        hasLength(1),
        reason: 'the journey\'s end does not sound a second time',
      );
    });
  });

  group('what the chapter\'s end offers next, from the journey as it is now',
      () {
    void verifyNothingSent() => verifyNever(
      () => repository.sendContinuationInvite(
        journeyId: any(named: 'journeyId'),
        relationshipId: any(named: 'relationshipId'),
        initiatorId: any(named: 'initiatorId'),
        chapter: any(named: 'chapter'),
        locale: any(named: 'locale'),
      ),
    );

    /// No primary: Back to games and View answers remain, nothing failed.
    void expectNoPrimary(WidgetTester tester) {
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(complete(tester).onPlayAgain, isNull);
      expect(find.byType(GamePrimaryButton), findsNothing);
      expect(find.textContaining('Start Chapter'), findsNothing);
      expect(find.textContaining('Continue Chapter'), findsNothing);
      expect(find.text('See your journey'), findsNothing);
      expect(secondary(tester, GameStrings.backToGames).onTap, isNotNull);
      expect(secondary(tester, 'View answers').onTap, isNotNull);
      expect(find.byType(GameFailureLine), findsNothing);
    }

    testWidgets('the journey completed: See your journey', (tester) async {
      // The close did not say so (Chapter 3 was finished on the other
      // phone since): the journey read says it.
      final closes = endOf();
      final read = stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(status: 'completed'),
      );
      await pumpApp(tester);
      await open(tester);
      expect(closes.value, 1);
      expect(read, ['j1']);
      expect(find.text('See your journey'), findsOneWidget);
      expect(find.textContaining('Start Chapter'), findsNothing);
    });

    testWidgets('in progress, its next chapter this one\'s next, none in '
        'play: Start Chapter 3', (tester) async {
      endOf();
      final read = stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(completed: 2),
        chapters: [
          thirtySixChapter(sessionId: 'done-1', status: 'completed'),
          thirtySixChapter(
            sessionId: 's1',
            chapterNumber: 2,
            status: 'completed',
          ),
        ],
      );
      await pumpApp(tester);
      await open(tester);
      expect(read, ['j1']);
      expect(find.text('Start Chapter 3'), findsOneWidget);
      await tester.tap(find.text('Start Chapter 3'));
      await tester.pumpAndSettle();
      expect(find.text(inviteTitle), findsOneWidget);
    });

    for (final playing in [3, 1]) {
      testWidgets('a chapter in play (Chapter $playing): Continue Chapter '
          '$playing opens it, with no question and nothing sent', (
        tester,
      ) async {
        endOf();
        stubThirtySixInvite(repository);
        stubThirtySixJourneyNow(
          repository,
          journey: thirtySixJourney(completed: 2),
          chapters: [
            thirtySixChapter(
              sessionId: 's9',
              chapterNumber: playing,
              status: 'invited',
            ),
          ],
        );
        calls.snapshots['s9'] = thirtySixSnapshot(
          sessionId: 's9',
          chapter: playing,
          status: 'invited',
        );
        await pumpApp(tester);
        await open(tester);
        expect(find.text('Continue Chapter $playing'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(GamePrimaryButton),
            matching: find.byIcon(Icons.arrow_forward_rounded),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Start Chapter'), findsNothing);

        await tester.tap(find.text('Continue Chapter $playing'));
        await tester.pump();
        expect(find.byType(Dialog), findsNothing);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(find.textContaining('Invite Ama'), findsNothing);
        verifyNothingSent();
        expect(find.byType(ThirtySixChapterCompletionScreen), findsNothing);
        expect(find.byType(ThirtySixChapterInvitationScreen), findsOneWidget);
        expect(find.text('Invitation sent'), findsOneWidget);
        expect(calls.reads, contains('s9'));
        // In the chapter's end's place: back is the first page.
        GoRouter.of(
          tester.element(find.byType(ThirtySixSessionRouterScreen)),
        ).pop();
        await tester.pumpAndSettle();
        expect(find.text(openChapterLabel), findsOneWidget);
      });
    }

    testWidgets('the journey was ended: no primary, and no invitation that '
        'can only fail', (tester) async {
      endOf();
      stubThirtySixInvite(repository);
      stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(completed: 2, status: 'abandoned'),
      );
      await pumpApp(tester);
      await open(tester);
      expectNoPrimary(tester);
      verifyNothingSent();
    });

    testWidgets('the next chapter already completed and none in play: no '
        'primary; no new session, nobody notified', (tester) async {
      // Chapter 1's end, reopened from its chat card while the journey is
      // on Chapter 3, not yet started.
      calls.snapshots['s1'] = thirtySixEndSnapshot(
        chapter: 1,
        status: 'completed',
      );
      final closes = stubThirtySixClose(repository, chapter: 1);
      stubThirtySixInvite(repository);
      final read = stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(completed: 2),
        chapters: [
          thirtySixChapter(sessionId: 's1', status: 'completed'),
          thirtySixChapter(
            sessionId: 's2',
            chapterNumber: 2,
            status: 'completed',
          ),
        ],
      );
      await pumpApp(tester);
      await open(tester);
      expect(closes.value, 0);
      expect(read, ['j1']);
      expectNoPrimary(tester);
      verifyNothingSent();
    });

    testWidgets('the journey read fails: no primary, and nothing said as a '
        'failure', (tester) async {
      final said = quietLog();
      final closes = endOf();
      stubThirtySixJourneyNow(repository, journey: null, fail: true);
      await pumpApp(tester);
      await open(tester);
      expect(closes.value, 1);
      expectNoPrimary(tester);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.text(summary), findsOneWidget);
      // The control: it did fail, to the log.
      expect(said.where((line) => line.contains('journey')), isNotEmpty);
      restoreLog();
    });

    testWidgets('while the journey is read, no primary is offered', (
      tester,
    ) async {
      final reading = Completer<void>();
      endOf();
      when(() => repository.getJourney(any())).thenAnswer((_) async {
        await reading.future;
        return thirtySixJourney(completed: 2);
      });
      await pumpApp(tester);
      await open(tester);
      // Closed and read again: the rest of the screen takes taps.
      expect(complete(tester).busy, isFalse);
      expect(secondary(tester, 'View answers').onTap, isNotNull);
      expect(complete(tester).onPlayAgain, isNull);
      expect(find.byType(GamePrimaryButton), findsNothing);

      reading.complete();
      await tester.pumpAndSettle();
      expect(find.text('Start Chapter 3'), findsOneWidget);
    });

    testWidgets('a finished chapter reopened closes nothing, and the journey '
        'is read once', (tester) async {
      // Opened from its chat card: it reads completed as the end opens.
      calls.snapshots['s1'] = thirtySixEndSnapshot(status: 'completed');
      final closes = stubThirtySixClose(repository);
      final read = stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(completed: 2),
      );
      await pumpApp(tester);
      await open(tester);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(find.text(summary), findsOneWidget);
      expect(closes.value, 0);
      verifyNever(() => repository.completeChapter(any()));
      expect(read, ['j1']);
      expect(find.text('Start Chapter 3'), findsOneWidget);
      // Read again (a live event): still nothing closed, nothing read more.
      live.fire();
      await tester.pumpAndSettle();
      expect(closes.value, 0);
      expect(read, ['j1']);
    });
  });

  group('the result seen', () {
    late List<String> seen;
    late Override record;

    setUp(() {
      seen = [];
      record = gameResultSeenProvider.overrideWithValue((sessionId) {
        seen.add(sessionId);
        return Future<void>.value();
      });
    });

    testWidgets('a chapter this phone closes is told seen only once its close '
        'has come back', (tester) async {
      final close = Completer<void>();
      final closes = endOf(before: () => close.future);
      await pumpApp(tester, extra: [record]);
      await open(tester);
      // Every round revealed, the close still out: nothing told.
      expect(closes.value, 1);
      expect(find.byType(GameCompleteScreen), findsNothing);
      expect(seen, isEmpty);

      close.complete();
      await tester.pumpAndSettle();

      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(complete(tester).sessionId, 's1');
      expect(seen, ['s1']);
    });

    testWidgets('a chapter found completed is told seen at once, and once', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixEndSnapshot(status: 'completed');
      final closes = stubThirtySixClose(repository);
      stubThirtySixJourneyNow(
        repository,
        journey: thirtySixJourney(completed: 2),
      );
      await pumpApp(tester, extra: [record]);
      await open(tester);

      expect(closes.value, 0);
      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(seen, ['s1']);

      // Read again (a live event): nothing more.
      live.fire();
      await tester.pumpAndSettle();
      expect(seen, ['s1']);
    });

    testWidgets('the journey\'s end tells nothing', (tester) async {
      // The control: the chapter's end above, which tells.
      calls.snapshots['s1'] = thirtySixEndSnapshot(
        chapter: 3,
        status: 'completed',
      );
      await pumpApp(tester, extra: [record]);
      await open(tester, openJourneyLabel);

      expect(find.byType(ThirtySixJourneyCompletionScreen), findsOneWidget);
      expect(complete(tester).sessionId, isNull);
      expect(seen, isEmpty);
    });
  });

  group('View answers on the chapter\'s end', () {
    testWidgets('two taps push one screen; back, it pushes again', (
      tester,
    ) async {
      endOf();
      await pumpApp(tester);
      await open(tester);
      final view = secondary(tester, 'View answers').onTap!;
      view();
      view();
      await tester.pumpAndSettle();
      expect(
        find.text(
          'opened:thirtySixChapterHistory:s1:2',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      // The control: back on the end, it opens them again.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('View answers'));
      await tester.pumpAndSettle();
      expect(find.text('opened:thirtySixChapterHistory:s1:2'), findsOneWidget);
    });

    testWidgets('back from the answers, the reflection is asked for again: '
        'one drawn from an answer removed there is gone', (tester) async {
      endOf();
      stubThirtySixReflections(repository, chapter: observation);
      await pumpApp(tester);
      await open(tester);
      expect(find.text(observation), findsOneWidget);

      await tester.tap(find.text('View answers'));
      await tester.pumpAndSettle();
      // An answer was removed there: the server now has no reflection.
      stubThirtySixReflections(repository);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(observation), findsNothing);
      expect(find.text(thread), findsNothing);
      // The control: the rest of the screen is there.
      expect(find.text(summary), findsOneWidget);
      verify(
        () => repository.getChapterReflection(
          journeyId: 'j1',
          chapter: 2,
        ),
      ).called(2);
    });
  });

  group('the journey\'s end', () {
    void journeyReads() {
      calls.snapshots['s1'] = thirtySixEndSnapshot(
        chapter: 3,
        status: 'completed',
      );
    }

    /// No journey in progress: Play again makes j2 and invites to its
    /// Chapter 1, s2.
    void freshStanding() {
      when(
        () => repository.getActiveJourney(any()),
      ).thenAnswer((_) async => null);
      when(
        () => repository.createJourney(
          relationshipId: any(named: 'relationshipId'),
        ),
      ).thenAnswer((_) async => thirtySixJourney(id: 'j2'));
      calls.snapshots['s2'] = thirtySixSnapshot(
        sessionId: 's2',
        journeyId: 'j2',
        status: 'invited',
      );
    }

    testWidgets('Play again asks, then starts a journey and opens it', (
      tester,
    ) async {
      journeyReads();
      freshStanding();
      final invited = stubThirtySixInvite(repository);
      await pumpApp(tester);
      await open(tester, openJourneyLabel);
      expect(find.text('36 questions. 3 chapters.'), findsOneWidget);
      expect(find.text('You and Ama showed up for all of it.'), findsOneWidget);

      await tester.tap(find.text(GameStrings.playAgain));
      await tester.pumpAndSettle();
      expect(find.text('Start a new journey?'), findsOneWidget);
      verifyNever(
        () => repository.createJourney(
          relationshipId: any(named: 'relationshipId'),
        ),
      );

      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      verify(() => repository.createJourney(relationshipId: 'rel-1')).called(1);
      expect(invited, [1]);
      expect(find.byType(ThirtySixJourneyCompletionScreen), findsNothing);
      expect(find.byType(ThirtySixSessionRouterScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
      GoRouter.of(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text(openChapterLabel), findsOneWidget);
    });

    testWidgets('a Play again that fails says so in place and can be tried '
        'again', (tester) async {
      journeyReads();
      freshStanding();
      final invited = stubThirtySixInvite(repository, fail: 1);
      await pumpApp(tester);
      await open(tester, openJourneyLabel);

      await tester.tap(find.text(GameStrings.playAgain));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(invited, [1]);
      expect(find.text(inviteFailed), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(complete(tester).busy, isFalse);
      expect(primary(tester).busy, isFalse);

      await tester.tap(find.text(GameStrings.playAgain));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(invited, [1, 1]);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('Play again: two taps ask once, Not now leaves it live, and '
        'it is quiet while the new journey opens', (tester) async {
      journeyReads();
      freshStanding();
      final invited = stubThirtySixInvite(repository);
      await pumpApp(tester);
      await open(tester, openJourneyLabel);

      // Two taps in one frame: the second lands before the dialog is drawn.
      final again = complete(tester).onPlayAgain!;
      again();
      again();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.byType(GameFailureLine), findsNothing);
      expect(complete(tester).busy, isFalse);
      expect(secondary(tester, GameStrings.backToGames).onTap, isNotNull);

      await tester.tap(find.text(GameStrings.playAgain));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      // Still on its way out, under the new chapter: quiet.
      final leaving = find.byType(GameCompleteScreen, skipOffstage: false);
      expect(leaving, findsOneWidget);
      final screen = tester.widget<GameCompleteScreen>(leaving);
      expect(screen.busy, isTrue);
      screen.onPlayAgain!();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(invited, [1]);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('with no relationship, Play again says why', (tester) async {
      journeyReads();
      useSurface(tester, phone);
      await tester.pumpWidget(
        thirtySixCompletionApp(
          prefs: await testPrefs(),
          sound: sound,
          overrides: [
            ...thirtySixOverrides(
              repository: repository,
              calls: calls,
              relationshipId: () => null,
            ),
            live.override,
          ],
        ),
      );
      await tester.pumpAndSettle();
      await open(tester, openJourneyLabel);

      await tester.tap(find.text(GameStrings.playAgain));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(
        find.text('Games unlock only for an active relationship.'),
        findsOneWidget,
      );
      expect(primary(tester).busy, isFalse);
    });

    testWidgets('the journey\'s reflection shows when there is one; a read '
        'that fails shows the screen without it', (tester) async {
      final said = quietLog();
      journeyReads();
      stubThirtySixReflections(repository, journey: journeyObservation);
      await pumpApp(tester);
      await open(tester, openJourneyLabel);
      expect(find.text('Your journey reflection'), findsOneWidget);
      expect(find.text(journeyObservation), findsOneWidget);

      // None kept: one is generated.
      await tester.pumpWidget(const SizedBox());
      stubThirtySixReflections(
        repository,
        journeyGenerated: journeyObservation,
      );
      await pumpApp(tester);
      await open(tester, openJourneyLabel);
      expect(find.text(journeyObservation), findsOneWidget);

      for (final fail in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        stubThirtySixReflections(repository, fail: fail);
        await pumpApp(tester);
        await open(tester, openJourneyLabel);
        expect(find.text('Your journey reflection'), findsNothing);
        expect(find.text('36 questions. 3 chapters.'), findsOneWidget);
        expect(find.text(GameStrings.playAgain), findsOneWidget);
        expect(find.textContaining('offline'), findsNothing);
      }

      // The chapter cannot be read: the screen still opens.
      await tester.pumpWidget(const SizedBox());
      stubThirtySixReflections(repository, journey: journeyObservation);
      calls.failReads = 1000;
      await pumpApp(tester);
      await open(tester, openJourneyLabel);
      expect(find.text('Your journey reflection'), findsNothing);
      expect(find.text('36 questions. 3 chapters.'), findsOneWidget);
      expect(said.where((line) => line.contains('did not load')), isNotEmpty);
      restoreLog();
    });
  });

  testWidgets('Back to games puts the hub in the end\'s place, over where the '
      'player came from, from both', (tester) async {
    endOf();
    await pumpApp(tester);
    await open(tester);
    expect(find.byType(GameCompleteScreen), findsOneWidget);
    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    expect(find.byType(GameCompleteScreen), findsNothing);
    // Back from the hub: where the game was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();

    await open(tester, openJourneyLabel);
    expect(find.byType(ThirtySixJourneyCompletionScreen), findsOneWidget);
    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    expect(find.byType(GameCompleteScreen), findsNothing);
    // Back from the hub: where the player came from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    expect(find.text(openChapterLabel), findsOneWidget);
  });

  testWidgets('the win sound plays once at a chapter\'s end reached by '
      'playing; the journey\'s end opened on its own is silent', (
    tester,
  ) async {
    // Reached by playing (decision 30): the last reveal, then Next.
    endOf();
    stubThirtySixReflections(repository, chapter: observation);
    await pumpApp(
      tester,
      extra: [
        thirtySixVisitProvider.overrideWith(
          (ref, sessionId) =>
              const ThirtySixVisit(begun: true, lookingAtRoundId: 'r12'),
        ),
      ],
    );
    await open(tester);
    sound.played.clear();
    await tester.tap(find.widgetWithText(GamePrimaryButton, GameStrings.next));
    await tester.pumpAndSettle();
    // Closed, read again, the reflection in, and a live event since.
    live.fire();
    await tester.pumpAndSettle();
    expect(find.text(observation), findsOneWidget);
    expect(sound.played, [AppSound.gameTap, AppSound.gameComplete]);

    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    // Back from the hub: where the game was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    sound.played.clear();
    stubThirtySixReflections(repository, journey: journeyObservation);
    await open(tester, openJourneyLabel);
    expect(find.text(journeyObservation), findsOneWidget);
    // Chapter 3's end, which leads here, already sounded (decision 30).
    expect(sound.played, isEmpty);
  });

  testWidgets('neither ranks the players', (tester) async {
    endOf();
    stubThirtySixReflections(
      repository,
      chapter: observation,
      journey: journeyObservation,
    );
    await pumpApp(tester);
    final ranking = RegExp(
      r'\b(won|lost|beat|more than)\b',
      caseSensitive: false,
    );

    await open(tester);
    expect(find.text(summary), findsOneWidget);
    final chapterWords = words(tester);
    expect(chapterWords, isNotEmpty);
    expect(chapterWords.where(ranking.hasMatch), isEmpty);

    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    // Back from the hub: where the game was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    await open(tester, openJourneyLabel);
    expect(find.text('You and Ama showed up for all of it.'), findsOneWidget);
    final journeyWords = words(tester);
    expect(journeyWords, isNotEmpty);
    expect(journeyWords.where(ranking.hasMatch), isEmpty);
  });

  testWidgets('neither says "both"', (tester) async {
    endOf();
    stubThirtySixReflections(
      repository,
      chapter: observation,
      journey: journeyObservation,
    );
    await pumpApp(tester);
    final both = RegExp(r'\bboth\b', caseSensitive: false);

    await open(tester);
    expect(find.textContaining('You and Ama showed up'), findsOneWidget);
    expect(words(tester), isNotEmpty);
    expect(words(tester).where(both.hasMatch), isEmpty);

    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    // Back from the hub: where the game was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    await open(tester, openJourneyLabel);
    expect(find.textContaining('You and Ama showed up'), findsOneWidget);
    expect(words(tester).where(both.hasMatch), isEmpty);

    // An unknown partner is "your partner", on each.
    await tester.pumpWidget(const SizedBox());
    endOf();
    await pumpApp(tester, partnerName: null);
    await open(tester);
    expect(
      find.text('You and your partner showed up for Deeper.'),
      findsOneWidget,
    );
    expect(find.text('You & your partner'), findsOneWidget);
    expect(words(tester).where(both.hasMatch), isEmpty);
    expect(find.textContaining('Partner'), findsNothing);

    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    // Back from the hub: where the game was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    await open(tester, openJourneyLabel);
    expect(
      find.text('You and your partner showed up for all of it.'),
      findsOneWidget,
    );
    expect(find.text('You & your partner'), findsOneWidget);
    expect(words(tester).where(both.hasMatch), isEmpty);
    expect(find.textContaining('Partner'), findsNothing);
  });
}
