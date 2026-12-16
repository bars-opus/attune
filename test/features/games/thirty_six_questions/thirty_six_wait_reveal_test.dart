import 'dart:async';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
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
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/quietly.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_fakes.dart';

/// 36 Questions' wait and reveal: drawn from the chapter as read, the
/// partner's answer arriving while the wait is open, Next, Back, the older
/// routes that open them, and how they read and fit.
void main() {
  setUpAll(loadGameTestFonts);

  const waitingForAma = 'Waiting for Ama';
  const amaSees = 'Ama sees your answer once they have answered.';
  const removed = 'This answer was removed.';
  const leaveTitle = 'Leave for now?';
  const leaveMessage =
      'Your progress is saved. The game stays in your chat, and you can '
      'pick it up from there.';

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
    // The waiting screen's poll is answered (the client the overrides above
    // give fails every read).
    poll.override,
    ...extra,
  ];

  Future<Widget> host(
    Widget child, {
    String? partnerName = 'Ama',
    FakeSoundService? sound,
    bool reduceMotion = true,
    ThemeData? theme,
    List<Override> extra = const [],
  }) => thirtySixHost(
    child,
    sound: sound,
    reduceMotion: reduceMotion,
    theme: theme,
    overrides: overrides(partnerName: partnerName, extra: extra),
  );

  /// The router alone, settled.
  Future<void> pumpRouter(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    FakeSoundService? sound,
    List<Override> extra = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        thirtySixRouter(),
        partnerName: partnerName,
        sound: sound,
        extra: extra,
      ),
    );
    // The gate asks for its read after its first frame.
    await tester.pump();
    // As on a phone: the live channel speaks just after the opening read.
    live.fire();
    await tester.pumpAndSettle();
  }

  /// The router pushed over a page, so there is somewhere to go back to.
  Future<void> pumpOpener(WidgetTester tester, {ThemeData? theme}) async {
    useSurface(tester, phone);
    await tester.pumpWidget(await host(thirtySixOpener(), theme: theme));
    await tester.pumpAndSettle();
    await openThirtySixChapter(tester, live: live);
  }

  ProviderContainer routerContainer(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixSessionRouterScreen)),
      );

  Finder panelOf(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(ThirtySixAnswerPanel),
  );

  /// The waiting screen alone, with its two seams, over [snapshot].
  Future<void> pumpWaitingAlone(
    WidgetTester tester, {
    required ThirtySixChapterSnapshot snapshot,
    required Future<Map<String, dynamic>> Function(String roundId) readRound,
    VoidCallback Function(String roundId, VoidCallback onBothAnswered)?
    watchRound,
  }) async {
    calls.snapshots['s1'] = snapshot;
    final round = snapshot.round('r6')!;
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        ThirtySixWaitingScreen(
          sessionId: 's1',
          roundId: round.id,
          roundNumber: round.number,
          totalRounds: thirtySixQuestionsPerChapter,
          chapter: snapshot.chapter,
          questionText: round.question,
          answerText: round.myAnswer ?? '',
          readRound: readRound,
          watchRound: watchRound ?? (_, __) => () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('the wait', () {
    testWidgets('all answered and the partner behind: the wait, with a way '
        'out', (tester) async {
      // Decision 15: the viewer has answered all twelve; the partner is on
      // Question 6.
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester);

      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      // The header: the chapter small above, the question bold below.
      expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
      expect(find.text('Question 6 of 12'), findsOneWidget);
      expect(
        tester.getRect(find.text('Chapter 1: Warm Up')).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Question 6 of 12')).top),
      );
      // From the chapter: the question and the viewer's own answer.
      expect(find.text('Question 6?'), findsOneWidget);
      expect(panelOf('Your answer'), findsOneWidget);
      expect(
        find.descendant(
          of: panelOf('Your answer'),
          matching: find.text('My answer 6'),
        ),
        findsOneWidget,
      );
      expect(find.text(waitingForAma), findsOneWidget);
      expect(find.text(amaSees), findsOneWidget);
      // The way out.
      expect(find.bySemanticsLabel(GameStrings.back), findsOneWidget);
      // Five rounds are revealed: the answers so far can be read.
      expect(
        find.widgetWithText(GameSecondaryButton, 'See answers so far'),
        findsOneWidget,
      );
      // Nothing to see yet: See the answers is not offered.
      expect(find.text('See the answers'), findsNothing);
      // The visit now waits on this round.
      expect(
        routerContainer(
          tester,
        ).read(thirtySixVisitProvider('s1')).lookingAtRoundId,
        'r6',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('See answers so far shows once a round is revealed, and '
        'opens the chapter\'s answers', (tester) async {
      // The control: none revealed, nothing to open.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12);
      await pumpRouter(tester);
      expect(find.text(waitingForAma), findsOneWidget);
      expect(find.text('Question 1 of 12'), findsOneWidget);
      expect(find.text('See answers so far'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(),
          overrides: overrides(),
          home: _still(thirtySixRouter()),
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
      expect(find.text(waitingForAma), findsOneWidget);

      await tester.tap(find.text('See answers so far'));
      await tester.pumpAndSettle();
      expect(find.text('opened:thirtySixChapterHistory:s1:1'), findsOneWidget);
    });

    testWidgets('the partner answering shows the reveal, once', (tester) async {
      // Review Focus 4: the live update and the poll both see it.
      final sound = FakeSoundService();
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester, sound: sound);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      final before = calls.reads.length;
      final pollsBefore = poll.reads.length;

      // The partner answers Question 6: the round closes, and the live
      // update has the chapter read again. The read is slow.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      poll.answeredByEach('r6');
      final reading = Completer<void>();
      calls.hold = reading;
      live.fire();
      for (var i = 0; i < 5 && calls.reads.length == before; i++) {
        await tester.pump();
      }
      // The live update's read is on its way.
      expect(calls.reads, hasLength(before + 1));
      // While it is read, the poll sees the round answered by each too.
      await tester.pump(const Duration(seconds: 2));
      expect(poll.reads.length, greaterThan(pollsBefore));
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);

      calls.hold = null;
      reading.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.byType(ThirtySixWaitingScreen), findsNothing);
      expect(find.text('Their answer 6'), findsOneWidget);
      // Asked once more, not twice.
      expect(calls.reads, hasLength(before + 1));
      expect(sound.played.where((s) => s == AppSound.gameReveal), hasLength(1));

      // Nothing more follows: no second reveal, no second read.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 1));
      expect(sound.played.where((s) => s == AppSound.gameReveal), hasLength(1));
      expect(tester.takeException(), isNull);
    });

    Future<void> awayAndBack(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    }

    testWidgets('opening the wait asks the server to mark its round, once', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester, extra: [poll.markOverride]);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(poll.marks, ['r6']);
      // The poll ticking and a live event's re-read ask nothing more.
      await tester.pump(const Duration(seconds: 6));
      live.fire();
      await tester.pumpAndSettle();
      expect(poll.reads, isNotEmpty);
      expect(poll.marks, ['r6']);
    });

    testWidgets('coming back to the foreground asks again', (tester) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester, extra: [poll.markOverride]);
      expect(poll.marks, ['r6']);
      await awayAndBack(tester);
      expect(poll.marks, ['r6', 'r6']);
      await awayAndBack(tester);
      expect(poll.marks, ['r6', 'r6', 'r6']);
      // The poll read each return asks for comes back.
      await tester.pumpAndSettle();
    });

    testWidgets('a round both have answered that was never marked: after the '
        'mark and the next poll, the reveal shows', (tester) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      // The server finds both answers and marks the round.
      poll.onMark = (roundId) {
        poll.answeredByEach(roundId);
        calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      };
      await pumpRouter(tester, extra: [poll.markOverride]);
      expect(poll.marks, ['r6']);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Their answer 6'), findsOneWidget);
    });

    testWidgets('a mark that fails shows nothing, and the poll carries on', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      poll.marksFail = true;
      late int polled;
      final said = await quietly(() async {
        await pumpRouter(tester, extra: [poll.markOverride]);
        expect(poll.marks, ['r6']);
        expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
        expect(find.byType(GameFailureLine), findsNothing);
        expect(find.textContaining('offline'), findsNothing);
        expect(find.text(waitingForAma), findsOneWidget);
        polled = poll.reads.length;
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      });
      expect(poll.reads.length, greaterThan(polled));
      // The failure went to the log (the control), never to the screen.
      expect(said.where((line) => line.contains('mark')), isNotEmpty);

      // And the poll still sees the round when it is answered by each.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      poll.answeredByEach('r6');
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    });

    for (final name in ['Ama', null]) {
      testWidgets('seen answered by each, the wait says so, with See the '
          'answers alone (${name ?? 'no name'})', (tester) async {
        calls.snapshots['s1'] = thirtySixWaitSnapshot();
        await pumpRouter(tester, partnerName: name);
        final partner = name ?? 'Your partner';
        // The control: waiting, with the answers so far.
        expect(find.text('Waiting for ${name ?? 'your partner'}'), findsOneWidget);
        expect(find.text('See answers so far'), findsOneWidget);
        expect(find.text('$partner has answered'), findsNothing);

        // Seen by the poll; the chapter read again is still the wait (an
        // older read).
        poll.answeredByEach('r6');
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
        expect(find.text('$partner has answered'), findsOneWidget);
        expect(find.text('Your answers are ready.'), findsOneWidget);
        expect(
          find.widgetWithText(GamePrimaryButton, 'See the answers'),
          findsOneWidget,
        );
        expect(find.text('See answers so far'), findsNothing);
        expect(find.textContaining('Waiting for'), findsNothing);
        expect(find.textContaining('sees your answer'), findsNothing);
      });
    }

    testWidgets('the poll alone is enough when the live event is missed', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester);
      final before = calls.reads.length;

      // The control: the poll reads a round not yet answered by each, and
      // nothing is read again.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(poll.reads, isNotEmpty);
      expect(calls.reads, hasLength(before));

      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      poll.answeredByEach('r6');
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Their answer 6'), findsOneWidget);
      expect(calls.reads, hasLength(before + 1));
    });

    testWidgets('the poll\'s re-read failing keeps the wait, and the next '
        'poll moves on', (tester) async {
      // Review: the wait's own re-read is not a write. A failed one keeps
      // the wait, as a live update's does.
      final sound = FakeSoundService();
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester, sound: sound);
      final before = calls.reads.length;

      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      poll.answeredByEach('r6');
      calls.failReads = 1;
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      // The control: the re-read was asked for, and it failed.
      expect(calls.reads, hasLength(before + 1));
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      // Seen answered by each: the wait says so (final review, F10).
      expect(find.text('Ama has answered'), findsOneWidget);
      expect(find.text('Your answers are ready.'), findsOneWidget);
      expect(find.text(GameStrings.somethingWentWrong), findsNothing);
      expect(find.text(GameStrings.tryAgain), findsNothing);

      // The next tick asks again, and the reveal follows.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 2));
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Their answer 6'), findsOneWidget);
      expect(sound.played.where((s) => s == AppSound.gameReveal), hasLength(1));
    });

    testWidgets('a stale read in flight when the poll sees it is asked again, '
        'with no tap', (tester) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester);
      final before = calls.reads.length;

      // A live update (a reconnect) starts a read: slow, and from before the
      // round closed.
      final reading = Completer<void>();
      calls.hold = reading;
      live.fire();
      for (var i = 0; i < 5 && calls.reads.length == before; i++) {
        await tester.pump();
      }
      expect(calls.reads, hasLength(before + 1));
      // The round closes, this phone's live update for it is missed, and
      // the poll sees it while the old read is out.
      poll.answeredByEach('r6');
      await tester.pump(const Duration(seconds: 2));
      expect(poll.reads.last, 'r6');
      expect(calls.reads, hasLength(before + 1));
      // The old read comes back as it was asked: not revealed.
      calls.hold = null;
      reading.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);

      // The next tick asks for the chapter again, by itself.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 2));
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
    });

    testWidgets('the watch and the poll both seeing it read the chapter '
        'once; the wait keeps asking, and See the answers asks at once', (
      tester,
    ) async {
      VoidCallback? answered;
      final polls = <Completer<Map<String, dynamic>>>[];
      await pumpWaitingAlone(
        tester,
        snapshot: thirtySixWaitSnapshot(),
        readRound: (_) {
          final read = Completer<Map<String, dynamic>>();
          polls.add(read);
          return read.future;
        },
        watchRound: (_, onBothAnswered) {
          answered = onBothAnswered;
          return () {};
        },
      );
      expect(answered, isNotNull);
      // A poll read is out when the watch speaks.
      await tester.pump(const Duration(seconds: 2));
      expect(polls, hasLength(1));
      final before = calls.reads.length;
      // The control: not yet seen.
      expect(find.text('See the answers'), findsNothing);

      answered!();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 1));
      expect(find.text('See the answers'), findsOneWidget);
      // The poll's read comes back answered by each too: nothing more.
      polls.single.complete({
        'both_answered': true,
        'reveal_triggered_at': 'now',
      });
      await tester.pump();
      await tester.pumpAndSettle();
      answered!();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 1));

      // The chapter came back unchanged (an older read). The next tick reads
      // no round, and asks for the chapter again.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(polls, hasLength(1));
      expect(calls.reads, hasLength(before + 2));
      // See the answers asks at once. The screen itself goes nowhere.
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      await tester.tap(find.text('See the answers'));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('on the wait alone, the watch\'s re-read failing keeps the '
        'wait, and the next tick asks again', (tester) async {
      VoidCallback? answered;
      await pumpWaitingAlone(
        tester,
        snapshot: thirtySixWaitSnapshot(),
        readRound: (_) async => {
          'both_answered': false,
          'reveal_triggered_at': null,
        },
        watchRound: (_, onBothAnswered) {
          answered = onBothAnswered;
          return () {};
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixWaitingScreen)),
      );
      final before = calls.reads.length;

      calls.failReads = 1;
      answered!();
      await tester.pumpAndSettle();
      // The control: asked, and it failed.
      expect(calls.reads, hasLength(before + 1));
      expect(container.read(thirtySixChapterSnapshotProvider('s1')).hasError,
          isTrue);
      // Not a write: nothing marked for the gate.
      expect(container.read(gameWriteLandedProvider('s1')), 0);
      // Seen answered by each: the wait says so (final review, F10).
      expect(find.text('Ama has answered'), findsOneWidget);
      expect(find.text('Question 6?'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 2));
      expect(container.read(thirtySixChapterSnapshotProvider('s1')).hasValue,
          isTrue);
      expect(find.text('Ama has answered'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a poll that fails is tried again on the next tick', (
      tester,
    ) async {
      var pollReads = 0;
      final said = await quietly(() async {
        await pumpWaitingAlone(
          tester,
          snapshot: thirtySixWaitSnapshot(),
          readRound: (_) async {
            pollReads++;
            if (pollReads == 1) throw Exception('network down');
            return {'both_answered': true, 'reveal_triggered_at': 'now'};
          },
        );
        final before = calls.reads.length;

        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(pollReads, 1);
        expect(calls.reads, hasLength(before));

        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(pollReads, 2);
        expect(calls.reads, hasLength(before + 1));
      });
      // The failure went to the log (the control), never to the screen.
      expect(said.where((line) => line.contains('network down')), hasLength(1));
      expect(find.textContaining('network'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the watch is opened on the game\'s client and closed on it', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester);
      expect(poll.opened, ['36q_round_r6']);
      // The control: open while the wait is.
      expect(poll.removed, isEmpty);

      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(poll.removed, ['36q_round_r6']);
    });

    testWidgets('a watch that cannot subscribe is closed again, and the poll '
        'carries on', (tester) async {
      poll.subscribeFails = true;
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      final said = await quietly(() async {
        await pumpRouter(tester);
        expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
        expect(poll.opened, ['36q_round_r6']);
        expect(poll.removed, ['36q_round_r6']);

        final before = poll.reads.length;
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(poll.reads.length, greaterThan(before));
      });
      expect(said.where((line) => line.contains('could not be watched')),
          hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a poll that comes back after the wait has gone does nothing', (
      tester,
    ) async {
      final answer = Completer<Map<String, dynamic>>();
      var pollReads = 0;
      await pumpWaitingAlone(
        tester,
        snapshot: thirtySixWaitSnapshot(),
        readRound: (_) {
          pollReads++;
          return answer.future;
        },
      );
      await tester.pump(const Duration(seconds: 2));
      expect(pollReads, 1);
      final before = calls.reads.length;

      await tester.pumpWidget(const SizedBox());
      answer.complete({'both_answered': true, 'reveal_triggered_at': 'now'});
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(calls.reads, hasLength(before));
    });

    testWidgets('the wait shows what was answered, however long, without '
        'overflowing', (tester) async {
      const small = Size(320, 568);
      final answer = thirtySixLongAnswer('I');
      expect(answer, hasLength(400));
      final screen =
          thirtySixWaitRevealScreens(
            partnerName: 'Bartholomew-James',
            long: true,
          )['waiting']!;
      await pumpThirtySixScreen(tester, screen, size: small);

      expect(find.text(answer), findsOneWidget);
      expect(find.text('Waiting for Bartholomew-James'), findsOneWidget);
      final pinned = find.widgetWithText(
        GameSecondaryButton,
        'See answers so far',
      );
      expectFits(
        tester,
        surface: small,
        pinned: [pinned],
        lead: find.byType(ThirtySixQuestionCard),
      );
      // It scrolls: the last line comes into view above the pinned button.
      final last = find.text(
        'Bartholomew-James sees your answer once they have answered.',
      );
      expect(
        tester.getRect(last).bottom,
        greaterThan(tester.getRect(pinned).top),
      );
      await tester.drag(_body(), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(last).bottom,
        lessThanOrEqualTo(tester.getRect(pinned).top),
      );
    });

    for (final themed
        in <String, ThemeData>{
          'ThemeData.light()': ThemeData.light(),
          'app light theme': AppTheme.lightTheme,
        }.entries) {
      testWidgets('leaving the wait asks first, readably in a light app '
          '(under ${themed.key})', (tester) async {
        calls.snapshots['s1'] = thirtySixWaitSnapshot();
        await pumpOpener(tester, theme: themed.value);
        expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);

        await tester.tap(find.bySemanticsLabel(GameStrings.back));
        await tester.pumpAndSettle();
        final title = find.text(leaveTitle);
        expect(title, findsOneWidget);
        expect(find.text(leaveMessage), findsOneWidget);
        final dialog = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Material),
        );
        expect(dialog, findsWidgets);
        final surface = tester.widget<Material>(dialog.first).color!;
        // Dark in a light app: the dialog took the game's theme.
        expect(surface.computeLuminance(), lessThan(0.05));
        expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
        for (final words in [leaveTitle, leaveMessage, 'Stay', 'Leave']) {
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

        // Stay stays.
        await tester.tap(find.text('Stay'));
        await tester.pumpAndSettle();
        expect(find.text(leaveTitle), findsNothing);
        expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
        expect(find.text('open the chapter'), findsNothing);

        // Leave leaves the game.
        await tester.tap(find.bySemanticsLabel(GameStrings.back));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Leave'));
        await tester.pumpAndSettle();
        expect(find.text('open the chapter'), findsOneWidget);
        expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
      });
    }
  });

  group('answer ahead (2026-12-13)', () {
    testWidgets('with another question open, the wait offers Next question, '
        'and it opens that question', (tester) async {
      // Answered 1-6, the partner on 6: question 7 is open.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 6, revealed: 5);
      final container = await () async {
        await pumpRouter(tester);
        return routerContainer(tester);
      }();
      // Open r6's wait as a player who has just answered it.
      container.read(thirtySixVisitProvider('s1').notifier).state =
          const ThirtySixVisit(begun: true, lookingAtRoundId: 'r6');
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(
        find.widgetWithText(GamePrimaryButton, 'Next question'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next question'));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(find.text('Question 7 of 12'), findsOneWidget);
    });

    testWidgets('with nothing left to answer, the wait has no Next question', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpRouter(tester);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(find.text('Next question'), findsNothing);
    });

    testWidgets('reveals not yet seen open one at a time, each marked seen '
        'once, then the next question', (tester) async {
      when(
        () => repository.markRevealSeen(any()),
      ).thenAnswer((_) async => true);
      calls.snapshots['s1'] = thirtySixSnapshot(
        mine: 5,
        revealed: 3,
        unseen: {2, 3},
      );
      await pumpRouter(tester);

      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Question 2?'), findsOneWidget);
      verify(() => repository.markRevealSeen('r2')).called(1);

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Question 3?'), findsOneWidget);
      verify(() => repository.markRevealSeen('r3')).called(1);

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(find.text('Question 6 of 12'), findsOneWidget);
      verifyNever(() => repository.markRevealSeen('r2'));
    });

    testWidgets('a reveal not yet seen stays on screen when the chapter is '
        'read again after the mark', (tester) async {
      when(
        () => repository.markRevealSeen(any()),
      ).thenAnswer((_) async => true);
      calls.snapshots['s1'] = thirtySixSnapshot(
        mine: 5,
        revealed: 3,
        unseen: {2},
      );
      await pumpRouter(tester);
      expect(find.text('Question 2?'), findsOneWidget);

      // The mark moved the session row: the chapter is read again, and now
      // says round 2 is seen.
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 5, revealed: 3);
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Question 2?'), findsOneWidget);

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
    });

    testWidgets('a question being written is not replaced when an earlier '
        'round reveals', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 5, revealed: 3);
      await pumpRouter(tester);
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(find.text('Question 6 of 12'), findsOneWidget);

      // The partner answers round 4 meanwhile.
      calls.snapshots['s1'] = thirtySixSnapshot(
        mine: 5,
        revealed: 4,
        unseen: {4},
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(find.text('Question 6 of 12'), findsOneWidget);
    });

    testWidgets('a mark that fails still shows the reveal and moves on', (
      tester,
    ) async {
      when(
        () => repository.markRevealSeen(any()),
      ).thenThrow(Exception('offline'));
      calls.snapshots['s1'] = thirtySixSnapshot(
        mine: 5,
        revealed: 3,
        unseen: {2},
      );
      await pumpRouter(tester);
      expect(find.text('Question 2?'), findsOneWidget);
      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixQuestionScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('the partner moving while Leave for now? is open', () {
    testWidgets('the reveal arriving behind the dialog: Leave still leaves', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      await pumpOpener(tester);
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(find.text(leaveTitle), findsOneWidget);

      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 6);
      live.fire();
      await tester.pumpAndSettle();
      // The wait has gone behind the dialog.
      expect(
        find.byType(ThirtySixRevealScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(ThirtySixWaitingScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.text(leaveTitle), findsOneWidget);

      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(leaveTitle), findsNothing);
      expect(find.text('open the chapter'), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
    });
  });

  group('the reveal', () {
    testWidgets('the reveal shows each answer under its owner, stacked', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixRevealSnapshot();
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);

      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
      expect(find.text('Question 5 of 12'), findsOneWidget);
      expect(find.text('Question 5?'), findsOneWidget);
      // Read from the chapter: no spinner, no read of its own.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      final you = panelOf('You');
      final ama = panelOf('Ama');
      expect(you, findsOneWidget);
      expect(ama, findsOneWidget);
      expect(
        find.descendant(of: you, matching: find.text('My answer 5')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: ama, matching: find.text('Their answer 5')),
        findsOneWidget,
      );
      // Stacked: one above the other, each the body's full width.
      final mine = tester.getRect(you);
      final theirs = tester.getRect(ama);
      final card = tester.getRect(find.byType(ThirtySixQuestionCard));
      expect(mine.bottom, lessThanOrEqualTo(theirs.top));
      expect(mine.width, card.width);
      expect(theirs.width, card.width);
      expect(mine.left, card.left);
      expect(theirs.left, card.left);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a removed answer says so', (tester) async {
      calls.snapshots['s1'] = thirtySixRevealSnapshot(removed: true);
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);
      expect(
        find.descendant(of: panelOf('Ama'), matching: find.text(removed)),
        findsOneWidget,
      );
      expect(find.text('Their answer 5'), findsNothing);
      // The control: the viewer's own answer is still there.
      expect(
        find.descendant(of: panelOf('You'), matching: find.text('My answer 5')),
        findsOneWidget,
      );

      // None read at all: said, not left blank.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixRevealSnapshot(missing: true);
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);
      expect(
        find.descendant(
          of: panelOf('Ama'),
          matching: find.text('Ama has not answered yet.'),
        ),
        findsOneWidget,
      );
      expect(find.text(removed), findsNothing);
    });

    testWidgets('the viewer\'s own removed answer says so; none read draws '
        'no empty panel', (tester) async {
      calls.snapshots['s1'] = thirtySixRevealSnapshot(mineRemoved: true);
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);
      expect(
        find.descendant(of: panelOf('You'), matching: find.text(removed)),
        findsOneWidget,
      );
      expect(find.text('My answer 5'), findsNothing);
      // The control: the partner's answer is still there.
      expect(
        find.descendant(
          of: panelOf('Ama'),
          matching: find.text('Their answer 5'),
        ),
        findsOneWidget,
      );

      // None of the viewer's read: no panel with nothing in it.
      await tester.pumpWidget(const SizedBox());
      calls.snapshots['s1'] = thirtySixRevealSnapshot(mineMissing: true);
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.text('You'), findsNothing);
      expect(find.byType(ThirtySixAnswerPanel), findsOneWidget);
      expect(panelOf('Ama'), findsOneWidget);
    });

    testWidgets('the chapter completing under an open reveal: it sounds and '
        'rises once', (tester) async {
      // The partner's Next completes the chapter while this player still
      // reads the last reveal.
      final sound = FakeSoundService();
      calls.snapshots['s1'] = thirtySixSnapshot(mine: 12, revealed: 12);
      await pumpRouter(tester, sound: sound, extra: [thirtySixVisitOn('r12')]);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      // The control: in play, the router wraps it in Leave game.
      expect(find.byType(GameLeaveScope), findsOneWidget);
      final first = tester.state(find.byType(ThirtySixRevealScreen));
      expect(sound.played, [AppSound.gameReveal]);

      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
      );
      live.fire();
      await tester.pumpAndSettle();
      // The wrapper has gone, and the reveal is the same one.
      expect(find.byType(GameLeaveScope), findsNothing);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(
        identical(tester.state(find.byType(ThirtySixRevealScreen)), first),
        isTrue,
      );
      expect(sound.played, [AppSound.gameReveal]);
    });

    testWidgets('the reveal sound plays once, and not again on a re-read', (
      tester,
    ) async {
      final sound = FakeSoundService();
      calls.snapshots['s1'] = thirtySixRevealSnapshot();
      await pumpRouter(tester, sound: sound, extra: [thirtySixVisitOn('r5')]);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(sound.played, [AppSound.gameReveal]);
      final before = calls.reads.length;

      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 1));
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(sound.played, [AppSound.gameReveal]);
    });

    testWidgets('Next clears the round being looked at, so the data decides '
        'what is next', (tester) async {
      // The hop to the question through the router is pumped in Task 8:
      // until then the router's question is the older screen.
      final sound = FakeSoundService();
      final snapshot = thirtySixRevealSnapshot();
      calls.snapshots['s1'] = snapshot;
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(
          ThirtySixRevealScreen(
            sessionId: 's1',
            roundId: 'r5',
            roundNumber: 5,
            totalRounds: thirtySixQuestionsPerChapter,
            chapter: 1,
            questionText: 'Question 5?',
            userAnswer: 'My answer 5',
          ),
          sound: sound,
          extra: [thirtySixVisitOn('r5')],
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ThirtySixRevealScreen)),
      );
      // Held, as the router holds it.
      final visit = container.listen(thirtySixVisitProvider('s1'), (_, __) {});
      addTearDown(visit.close);
      // The control: before the tap, this reveal.
      expect(
        thirtySixStepFor(snapshot, visit.read()),
        ThirtySixStep(ThirtySixStepKind.reveal, snapshot.round('r5')),
      );

      // Two taps in one frame: one tap sound.
      await tester.tap(find.text(GameStrings.next));
      await tester.tap(find.text(GameStrings.next));
      await tester.pump();
      expect(visit.read().lookingAtRoundId, isNull);
      expect(
        thirtySixStepFor(snapshot, visit.read()),
        ThirtySixStep(ThirtySixStepKind.question, snapshot.round('r6')),
      );
      expect(sound.played, [AppSound.gameReveal, AppSound.gameTap]);
    });

    testWidgets('Next leads to the wait when the viewer has no question left '
        'and the partner does', (tester) async {
      calls.snapshots['s1'] = thirtySixRevealSnapshot(answered: 12);
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      final before = calls.reads.length;

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixRevealScreen), findsNothing);
      expect(find.byType(ThirtySixWaitingScreen), findsOneWidget);
      expect(find.text('Question 6 of 12'), findsOneWidget);
      expect(find.text(waitingForAma), findsOneWidget);
      // A change of the visit, not of the chapter: nothing read again.
      expect(calls.reads, hasLength(before));
      expect(
        routerContainer(
          tester,
        ).read(thirtySixVisitProvider('s1')).lookingAtRoundId,
        'r6',
      );
    });

    testWidgets('there is no Previous', (tester) async {
      calls.snapshots['s1'] = thirtySixRevealSnapshot();
      await pumpRouter(tester, extra: [thirtySixVisitOn('r5')]);
      // The control: the reveal's one button.
      expect(find.widgetWithText(GamePrimaryButton, 'Next'), findsOneWidget);
      expect(find.text('Previous'), findsNothing);
      expect(find.textContaining('Finish chapter'), findsNothing);
    });

    testWidgets('under reduce motion the answers are there on the next frame', (
      tester,
    ) async {
      Iterable<double> risen() => tester
          .widgetList<FadeTransition>(
            find.ancestor(
              of: find.byType(ThirtySixAnswerPanel),
              matching: find.descendant(
                of: find.byType(ThirtySixRevealScreen),
                matching: find.byType(FadeTransition),
              ),
            ),
          )
          .map((fade) => fade.opacity.value);

      Future<void> firstFrame(bool reduceMotion) async {
        calls.snapshots['s1'] = thirtySixRevealSnapshot();
        useSurface(tester, phone);
        await tester.pumpWidget(
          await host(
            thirtySixRouter(),
            reduceMotion: reduceMotion,
            extra: [thirtySixVisitOn('r5')],
          ),
        );
        for (
          var i = 0;
          i < 10 && find.byType(ThirtySixAnswerPanel).evaluate().isEmpty;
          i++
        ) {
          await tester.pump();
        }
        expect(find.byType(ThirtySixAnswerPanel), findsNWidgets(2));
      }

      // The control: with motion, they rise in.
      await firstFrame(false);
      expect(risen(), hasLength(2));
      expect(risen().every((value) => value < 1), isTrue);
      await tester.pumpAndSettle();
      expect(risen().every((value) => value == 1), isTrue);

      await tester.pumpWidget(const SizedBox());
      await firstFrame(true);
      expect(risen(), hasLength(2));
      expect(risen().every((value) => value == 1), isTrue);
    });
  });

  group('both', () {
    testWidgets('opened by their older routes, both become the game', (
      tester,
    ) async {
      final sound = FakeSoundService();
      // The viewer has answered all twelve: the data says wait, whatever
      // the older route was opened for.
      calls.snapshots['s1'] = thirtySixWaitSnapshot();
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          prefs: await testPrefs(),
          overrides: [
            ...overrides(),
            soundServiceProvider.overrideWithValue(sound),
          ],
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final name in [
                        'thirtySixWaiting',
                        'thirtySixReveal',
                      ])
                        ElevatedButton(
                          onPressed: () => GoRouter.of(context).pushNamed(name),
                          child: Text('open $name'),
                        ),
                    ],
                  ),
                ),
          ),
          routes: [
            GoRoute(
              path: RouteNames.thirtySixWaiting,
              name: 'thirtySixWaiting',
              builder:
                  (_, __) => _still(
                    const ThirtySixWaitingScreen(
                      sessionId: 's1',
                      roundId: 'r2',
                      roundNumber: 2,
                      totalRounds: 12,
                      chapter: 1,
                      questionText: 'An older question',
                      answerText: 'An older answer',
                    ),
                  ),
            ),
            GoRoute(
              path: RouteNames.thirtySixReveal,
              name: 'thirtySixReveal',
              builder:
                  (_, __) => _still(
                    const ThirtySixRevealScreen(
                      sessionId: 's1',
                      roundId: 'r2',
                      roundNumber: 2,
                      totalRounds: 12,
                      chapter: 1,
                      questionText: 'An older question',
                      userAnswer: 'An older answer',
                    ),
                  ),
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

      Finder underRouter(Type type) => find.descendant(
        of: find.byType(ThirtySixSessionRouterScreen),
        matching: find.byType(type),
      );

      for (final name in ['thirtySixWaiting', 'thirtySixReveal']) {
        await tester.tap(find.text('open $name'));
        await tester.pumpAndSettle();
        expect(
          find.byType(ThirtySixSessionRouterScreen),
          findsOneWidget,
          reason: name,
        );
        // The game, drawn from the chapter: the wait on Question 6.
        expect(
          underRouter(ThirtySixWaitingScreen),
          findsOneWidget,
          reason: name,
        );
        expect(
          find.byType(ThirtySixWaitingScreen),
          findsOneWidget,
          reason: name,
        );
        expect(find.byType(ThirtySixRevealScreen), findsNothing, reason: name);
        expect(find.text('Question 6?'), findsOneWidget, reason: name);
        expect(find.text('An older question'), findsNothing, reason: name);
        expect(find.text('An older answer'), findsNothing, reason: name);
        // The door played nothing.
        expect(sound.played, isEmpty, reason: name);
        // In its place, not over it: back is where it was opened.
        GoRouter.of(
          tester.element(find.byType(ThirtySixSessionRouterScreen)),
        ).pop();
        await tester.pumpAndSettle();
        expect(find.text('open $name'), findsOneWidget, reason: name);
        expect(
          find.byType(ThirtySixSessionRouterScreen),
          findsNothing,
          reason: name,
        );
      }
    });

    testWidgets('an unknown partner is "your partner" on both', (tester) async {
      for (final name in <String?>[null, '', 'Partner']) {
        await tester.pumpWidget(const SizedBox());
        calls.snapshots['s1'] = thirtySixWaitSnapshot();
        await pumpRouter(tester, partnerName: name);
        expect(
          find.text('Waiting for your partner'),
          findsOneWidget,
          reason: '$name',
        );
        expect(
          find.text('Your partner sees your answer once they have answered.'),
          findsOneWidget,
          reason: '$name',
        );
        expect(find.textContaining('Partner'), findsNothing, reason: '$name');

        await tester.pumpWidget(const SizedBox());
        calls.snapshots['s1'] = thirtySixRevealSnapshot(missing: true);
        await pumpRouter(tester, partnerName: name, extra: [thirtySixVisitOn('r5')]);
        expect(panelOf('Your partner'), findsOneWidget, reason: '$name');
        expect(
          find.text('Your partner has not answered yet.'),
          findsOneWidget,
          reason: '$name',
        );
        expect(find.textContaining('Partner'), findsNothing, reason: '$name');
      }
    });
  });

  group('everything written can be read where it sits', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'app light theme': AppTheme.lightTheme,
    };
    final screens = thirtySixWaitRevealScreens();
    test('there is something to check', () {
      expect(
        screens.keys,
        containsAll(['waiting', 'reveal', 'reveal_removed']),
      );
    });

    for (final (themeName, theme, name, screen) in [
      for (final themed in lightApps.entries)
        for (final screen in screens.entries)
          (themed.key, themed.value, screen.key, screen.value),
    ]) {
      testWidgets('$name is readable in a light app (under $themeName)', (
        tester,
      ) async {
        await pumpThirtySixScreen(tester, screen, theme: theme);

        expect(find.byType(ThirtySixAnswerPanel), findsWidgets);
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
                (piece) =>
                    '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
              ),
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      });
    }

    const small = Size(320, 568);
    final long = thirtySixWaitRevealScreens(
      partnerName: 'Bartholomew-James',
      long: true,
    );
    final pinned = <String, Finder Function()>{
      'waiting':
          () => find.widgetWithText(GameSecondaryButton, 'See answers so far'),
      'reveal': () => find.widgetWithText(GamePrimaryButton, 'Next'),
      'reveal_removed': () => find.widgetWithText(GamePrimaryButton, 'Next'),
    };

    /// The last words of each, which scrolling brings above its button.
    final last = <String, Finder Function()>{
      'waiting':
          () => find.text(
            'Bartholomew-James sees your answer once they have answered.',
          ),
      'reveal': () => find.text(thirtySixLongAnswer('They')),
      'reveal_removed': () => find.text(removed),
    };
    test('every screen has its button and its end named', () {
      expect(long.keys, isNotEmpty);
      expect(pinned.keys.toSet(), long.keys.toSet());
      expect(last.keys.toSet(), long.keys.toSet());
    });
    for (final themed in fitThemes.entries) {
      for (final screen in long.entries) {
        testWidgets('${screen.key} fits a small phone with long answers and '
            'a long name${fitThemeSuffix(themed.key, themed.value)}', (
          tester,
        ) async {
          await pumpThirtySixScreen(
            tester,
            screen.value,
            size: small,
            theme: themed.value,
          );
          expect(find.textContaining('Bartholomew-James'), findsWidgets);
          expect(find.text(thirtySixLongAnswer('I')), findsOneWidget);
          final button = pinned[screen.key]!();
          expectFits(
            tester,
            surface: small,
            pinned: [button],
            lead: find.byType(ThirtySixQuestionCard),
          );
          await tester.drag(_body(), const Offset(0, -3000));
          await tester.pumpAndSettle();
          final end = last[screen.key]!();
          expect(end, findsOneWidget);
          expect(
            tester.getRect(end).bottom,
            lessThanOrEqualTo(tester.getRect(button).top),
          );
          expect(tester.getRect(end).top, greaterThanOrEqualTo(0));
        });
      }
    }
  });
}

/// The scrolling body of the screen on show.
Finder _body() =>
    find
        .descendant(
          of: find.byType(ThirtySixScaffold),
          matching: find.byType(SingleChildScrollView),
        )
        .first;

/// [child] under reduced motion: a page of a router host, whose app sets
/// none, settles.
Widget _still(Widget child) => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
);
