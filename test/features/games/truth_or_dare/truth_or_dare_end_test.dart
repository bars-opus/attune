import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';
import 'support/written.dart';

/// Truth or Dare's round result and end, and where the session router's
/// buttons lead.
void main() {
  setUpAll(loadGameTestFonts);

  const failed = 'That did not go through. Try again.';
  const pickTile = ValueKey('truth-or-dare-end-pick');

  late MockTruthOrDareRepository repository;

  setUp(() {
    repository = MockTruthOrDareRepository();
    createSessionAnswers(repository);
    when(() => repository.abandonSession(any())).thenAnswer((_) async {});
    when(
      () => repository.advanceRound(any()),
    ).thenAnswer((_) async {});
  });

  /// Every advance asked of the repository: the round ids moved on from.
  List<String> advances() =>
      verify(
        () => repository.advanceRound(captureAny()),
      ).captured.cast<String>();

  void verifyNoAdvance() =>
      verifyNever(() => repository.advanceRound(any()));

  /// What the router reads: [session] and [rounds] are asked again on every
  /// read, so a test can move the game on between reads.
  List<Override> overrides({
    required FutureOr<GameSession?> Function() session,
    List<TruthOrDareRound> Function()? rounds,
    String? partnerName = 'Ama',
    String userId = 'user-a',
    String? relationshipId = 'rel-1',
  }) => [
    truthOrDareRepositoryProvider.overrideWithValue(repository),
    currentUserIdProvider.overrideWithValue(userId),
    currentRelationshipIdProvider.overrideWith((_) async => relationshipId),
    truthOrDareSessionProvider.overrideWith((_, __) async => session()),
    truthOrDareSessionRoundsProvider.overrideWith(
      (_, __) async => rounds?.call() ?? const [],
    ),
    partnerNameProvider.overrideWith((_) async => partnerName),
    relationshipMembersProvider.overrideWith(
      (_, __) async => (userA: 'user-a', userB: 'user-b'),
    ),
    gameSessionLiveProvider.overrideWith((_, __) => const Stream<void>.empty()),
  ];

  /// The router, pushed over a page that says where the player was, under
  /// reduced motion.
  Future<void> pumpRouter(
    WidgetTester tester, {
    required FutureOr<GameSession?> Function() session,
    List<TruthOrDareRound> Function()? rounds,
    String? partnerName = 'Ama',
    String userId = 'user-a',
    String? relationshipId = 'rel-1',
    List<Override> more = const [],
    bool still = true,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      gameRouterHost(
        home: Builder(
          builder:
              (context) => Scaffold(
                body: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('came from here'),
                    TextButton(
                      onPressed: () => context.pushNamed('routerUnderTest'),
                      child: const Text('open the game'),
                    ),
                  ],
                ),
              ),
        ),
        prefs: await testPrefs(),
        overrides: overrides(
          session: session,
          rounds: rounds,
          partnerName: partnerName,
          userId: userId,
          relationshipId: relationshipId,
        ) +
            more,
        routes: [
          ...truthOrDareStandIns(),
          GoRoute(
            path: '/router-under-test',
            name: 'routerUnderTest',
            builder:
                (context, state) => MediaQuery(
                  // Still: the waiting marks would never settle.
                  data: MediaQuery.of(
                    context,
                  ).copyWith(disableAnimations: still),
                  child: const TruthOrDareSessionRouterScreen(sessionId: 's1'),
                ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open the game'));
    if (still) {
      await tester.pumpAndSettle();
    } else {
      // Moving: the waiting marks never settle. In frames, long enough
      // for the route and the result to be in.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    // Control for every "came from here" below: it is out of sight now.
    expect(find.text('came from here'), findsNothing);
  }

  GamePrimaryButton primary(WidgetTester tester, String label) => tester
      .widget<GamePrimaryButton>(find.widgetWithText(GamePrimaryButton, label));

  Finder ring() => find.descendant(
    of: find.byType(GamePrimaryButton),
    matching: find.byType(CircularProgressIndicator),
  );

  group('the result', () {
    testWidgets('the result names whoever answered', (tester) async {
      // Round 3 is user-a's: a truth they answered.
      final truth = finishedRound(
        activePartnerId: 'user-a',
        answer: 'The way you laughed at breakfast.',
      );
      // A dare has no result screen: its Yes moves the game on in the
      // same step (owner 2026-12-14).
      for (final (viewer, round, name, said) in [
        ('user-a', truth, 'YOU', 'The way you laughed at breakfast.'),
        ('user-b', truth, 'AMA', 'The way you laughed at breakfast.'),
      ]) {
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(),
          rounds: () => [round],
          userId: viewer,
        );
        final reason = '$viewer, ${round.questionType}';
        expect(
          find.byType(TruthOrDareRoundResultScreen),
          findsOneWidget,
          reason: reason,
        );
        expect(find.text(name), findsOneWidget, reason: reason);
        expect(find.text(said), findsOneWidget, reason: reason);
        // The other name is not over the answer.
        expect(
          find.text(name == 'YOU' ? 'AMA' : 'YOU'),
          findsNothing,
          reason: reason,
        );
      }
    });

    testWidgets('a truth kept back reads right for both players', (
      tester,
    ) async {
      final round = finishedRound(activePartnerId: 'user-a', answer: '   ');
      for (final (viewer, said) in [
        ('user-a', 'You kept this one to yourself.'),
        ('user-b', 'Ama kept this one to themselves.'),
      ]) {
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(),
          rounds: () => [round],
          userId: viewer,
        );
        expect(find.text(said), findsOneWidget, reason: viewer);
      }
    });

    testWidgets('the answer is written on the paper, under the question', (
      tester,
    ) async {
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(),
        rounds: () => [finishedRound()],
      );
      final sheet = find.byKey(const Key('tod-paper-sheet'));
      final answer = find.text('The way you hum when you cook.');
      expect(answer, findsOneWidget);
      expect(find.ancestor(of: answer, matching: sheet), findsOneWidget);
      expect(
        find.ancestor(of: find.text('AMA'), matching: sheet),
        findsOneWidget,
      );
      // Read, not written: the result has no field.
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('the answer arriving sounds once, as a reveal', (tester) async {
      final sound = FakeSoundService();
      final haptics = FakeHaptics();
      Widget result(String type) => TruthOrDareRoundResultScreen(
        questionType: type,
        questionText: 'What made you smile today?',
        partnerName: 'Ama',
        answerText: 'Your note on the fridge.',
        roundNumber: 3,
        totalRounds: 10,
        tone: 'connecting',
        onNext: () {},
      );
      useSurface(tester, phone);
      final prefs = await testPrefs();
      Widget host(Widget child) => gameHost(
        child,
        prefs: prefs,
        sound: sound,
        haptics: haptics,
        reduceMotion: true,
      );
      await tester.pumpWidget(host(result('truth')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      expect(sound.played, [AppSound.gameReveal]);
      expect(haptics.lightCount, 1);

      // A rebuild is not a second reveal.
      await tester.pumpWidget(host(result('truth')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Your note on the fridge.'), findsOneWidget);
      expect(sound.played, [AppSound.gameReveal]);
      expect(haptics.lightCount, 1);
    });

    group('the answer is written out for its reader (owner 2026-12-13)', () {
      const said = 'Your note on the fridge, the one with the little drawing.';
      late FakeSoundService sound;

      Future<void> pumpResult(
        WidgetTester tester, {
        String type = 'truth',
        String? answer = said,
        bool byYou = false,
        bool reduceMotion = false,
      }) async {
        sound = FakeSoundService();
        useSurface(tester, phone);
        await tester.pumpWidget(
          gameHost(
            TruthOrDareRoundResultScreen(
              questionType: type,
              questionText: 'What made you smile today?',
              partnerName: 'Ama',
              answerText: answer,
              roundNumber: 3,
              totalRounds: 10,
              tone: 'connecting',
              byYou: byYou,
              onNext: () {},
            ),
            prefs: await testPrefs(),
            sound: sound,
            reduceMotion: reduceMotion,
          ),
        );
      }

      int pens() =>
          sound.played.where((clip) => clip == AppSound.gamePenWrite).length;

      testWidgets('letter by letter, with the pen heard, and done within '
          'two seconds', (tester) async {
        await pumpResult(tester);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(truthOrDareWritten(tester), isEmpty);
        expect(pens(), 0);

        var last = 0;
        var grew = 0;
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          final key = find.byKey(const Key('tod-paper-said'));
          if (tester.widget<Text>(key).textSpan == null) break;
          final now = truthOrDareWritten(tester).length;
          expect(now, greaterThanOrEqualTo(last));
          if (now > last) grew++;
          last = now;
        }
        expect(grew, greaterThan(8), reason: 'it came in steps');
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text(said), findsOneWidget);
        expect(pens(), inInclusiveRange(2, 6));
        // Written: the pen is down.
        final heard = pens();
        await tester.pump(const Duration(seconds: 2));
        expect(pens(), heard);
        // Next round was there throughout.
        expect(find.text('Next round'), findsOneWidget);
      });

      testWidgets('a tap on the paper finishes it', (tester) async {
        await pumpResult(tester);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(truthOrDareWritten(tester).length, lessThan(said.length));
        await tester.tap(find.byKey(const Key('tod-paper-sheet')));
        await tester.pump();
        final heard = pens();
        await tester.pump(const Duration(seconds: 2));
        expect(
          tester
              .widget<Text>(find.byKey(const Key('tod-paper-said')))
              .textSpan,
          isNull,
        );
        expect(find.text(said), findsOneWidget);
        expect(pens(), heard);
      });

      for (final (name, type, answer, byYou, reduce) in [
        ('whoever wrote it', 'truth', said, true, false),
        ('a dare done', 'dare', 'completed', false, false),
        ('a truth kept back', 'truth', '  ', false, false),
        ('Reduce Motion', 'truth', said, false, true),
      ]) {
        testWidgets('not written out for $name', (tester) async {
          await pumpResult(
            tester,
            type: type,
            answer: answer,
            byYou: byYou,
            reduceMotion: reduce,
          );
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 50));
            expect(
              tester
                  .widget<Text>(find.byKey(const Key('tod-paper-said')))
                  .textSpan,
              isNull,
            );
          }
          expect(pens(), 0);
        });
      }
    });

    group('Next round crumples the paper and throws it out '
        '(owner 2026-12-13)', () {
      late FakeSoundService sound;
      late int moved;
      final crumple = find.byKey(const Key('tod-crumple'));
      bool paperShown(WidgetTester tester) =>
          tester
              .widget<Visibility>(find.byKey(const Key('tod-result-paper')))
              .visible;
      int crumples() =>
          sound.played
              .where((clip) => clip == AppSound.gamePaperCrumple)
              .length;

      Future<void> pumpResult(
        WidgetTester tester, {
        bool reduceMotion = false,
        bool fails = false,
      }) async {
        sound = FakeSoundService();
        moved = 0;
        useSurface(tester, phone);
        await tester.pumpWidget(
          gameHost(
            TruthOrDareRoundResultScreen(
              questionType: 'truth',
              questionText: 'What made you smile today?',
              partnerName: 'Ama',
              answerText: 'Your note.',
              roundNumber: 3,
              totalRounds: 10,
              tone: 'connecting',
              onNext: () async {
                moved++;
                if (fails) throw Exception('offline');
              },
            ),
            prefs: await testPrefs(),
            sound: sound,
            reduceMotion: reduceMotion,
          ),
        );
        // In, and written out.
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      testWidgets('the paper is balled up, heard, then the game moves on '
          'as it is thrown out', (tester) async {
        await pumpResult(tester);
        expect(crumple, findsNothing);
        expect(paperShown(tester), isTrue);

        await tester.tap(find.text('Next round'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        // The sheet itself is in the hand now: its place is kept, empty.
        expect(crumple, findsOneWidget);
        expect(paperShown(tester), isFalse);
        expect(crumples(), 1);
        expect(moved, 0, reason: 'not before it is balled up');
        expect(primary(tester, 'Next round').busy, isTrue);

        for (var i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(moved, 1);
        expect(crumple, findsOneWidget, reason: 'still in the air');

        for (var i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(crumple, findsNothing);
        expect(crumples(), 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a second tap while it crumples moves on once', (
        tester,
      ) async {
        await pumpResult(tester);
        await tester.tap(find.text('Next round'));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.text('Next round'), warnIfMissed: false);
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(moved, 1);
        expect(crumples(), 1);
      });

      testWidgets('a move that fails puts the paper back', (tester) async {
        await pumpResult(tester, fails: true);
        await tester.tap(find.text('Next round'));
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(moved, 1);
        expect(find.text(failed), findsOneWidget);
        expect(paperShown(tester), isTrue);
        expect(find.text('Your note.'), findsOneWidget);
        expect(primary(tester, 'Next round').busy, isFalse);
      });

      testWidgets('under Reduce Motion it moves on at once, with no crumple', (
        tester,
      ) async {
        await pumpResult(tester, reduceMotion: true);
        await tester.tap(find.text('Next round'));
        await tester.pump();
        expect(moved, 1);
        expect(crumple, findsNothing);
        expect(paperShown(tester), isTrue);
        expect(crumples(), 0);
      });

      testWidgets('the partner who answered sees it too, when the reader '
          'moves the game on', (tester) async {
        final sound = FakeSoundService();
        var current = 3;
        // Round 3 is user-a's, and user-a is looking: the reader is Ama.
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(currentRound: current),
          rounds: () => [finishedRound(activePartnerId: 'user-a')],
          more: [soundServiceProvider.overrideWithValue(sound)],
          still: false,
        );
        expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
        expect(find.text('Next round'), findsNothing);
        expect(crumple, findsNothing);

        // Ama taps Next round on her phone: the game is read again here.
        current = 4;
        final container = ProviderScope.containerOf(
          tester.element(find.byType(TruthOrDareRoundResultScreen)),
        );
        container.invalidate(truthOrDareSessionProvider('s1'));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(crumple, findsOneWidget);
        expect(
          sound.played.where((clip) => clip == AppSound.gamePaperCrumple),
          hasLength(1),
        );
        verifyNoAdvance();

        // Thrown out, and the next turn is there.
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(crumple, findsNothing);
        expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
        expect(
          sound.played.where((clip) => clip == AppSound.gamePaperCrumple),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('a game that only reads again, on the same round, keeps '
          'its paper', (tester) async {
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(),
          rounds: () => [finishedRound(activePartnerId: 'user-a')],
          still: false,
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(TruthOrDareRoundResultScreen)),
        );
        container.invalidate(truthOrDareSessionProvider('s1'));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(crumple, findsNothing);
        expect(paperShown(tester), isTrue);
      });

      testWidgets('the screen going while it is in the air leaves nothing '
          'behind', (tester) async {
        await pumpResult(tester);
        await tester.tap(find.text('Next round'));
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(moved, 1);
        // The router shows the next turn in the result's place.
        await tester.pumpWidget(
          gameHost(
            const Scaffold(body: Text('next turn')),
            prefs: await testPrefs(),
            sound: sound,
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(crumple, findsNothing);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('Next round moves on, and a failure can be tried again', (
      tester,
    ) async {
      var current = 3;
      var calls = 0;
      when(
        () => repository.advanceRound(any()),
      ).thenAnswer((invocation) async {
        calls++;
        if (calls == 1) throw Exception('offline');
        current = 4;
      });
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(currentRound: current),
        rounds: () => [finishedRound()],
      );
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      // The control: nothing has failed yet.
      expect(find.text(failed), findsNothing);

      await tester.tap(find.text('Next round'));
      await tester.pumpAndSettle();

      // The failure is said in place, on the result: not the router's error.
      expect(find.text(failed), findsOneWidget);
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
      expect(primary(tester, 'Next round').busy, isFalse);

      await tester.tap(find.text('Next round'));
      await tester.pumpAndSettle();

      expect(advances(), ['r3', 'r3']);
      // Round 4 has no round yet; even rounds are the starter's (user-a).
      expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('two taps on Next round advance once', (tester) async {
      final advancing = Completer<void>();
      when(
        () => repository.advanceRound(any()),
      ).thenAnswer((_) => advancing.future);
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(),
        rounds: () => [finishedRound()],
      );
      // The control: before the tap, nothing is running.
      expect(primary(tester, 'Next round').busy, isFalse);
      expect(ring(), findsNothing);

      // Both in the same frame: the button has not been drawn busy yet, so
      // only the screen's own guard refuses the second.
      await tester.tap(find.text('Next round'));
      await tester.tap(find.text('Next round'));
      await tester.pump();

      expect(primary(tester, 'Next round').busy, isTrue);
      expect(ring(), findsOneWidget);
      expect(advances(), ['r3']);

      advancing.complete();
      await tester.pumpAndSettle();
      verifyNoAdvance();
    });

    testWidgets('after Next round goes through, it stays quiet until the '
        'game has been read again', (tester) async {
      // The session's re-read is held, made here in the test's own time.
      Completer<GameSession>? held;
      await pumpRouter(
        tester,
        session: () => held?.future ?? truthOrDareSession(),
        rounds: () => [finishedRound()],
      );
      held = Completer<GameSession>();

      // The control: before the first tap, a tap writes.
      await tester.tap(find.text('Next round'));
      await tester.pump();
      await tester.pump();
      expect(advances(), ['r3']);

      // In, and the game is being read again: busy, and a tap writes
      // nothing.
      expect(primary(tester, 'Next round').busy, isTrue);
      await tester.tap(find.text('Next round'));
      await tester.pump();
      await tester.pump();
      verifyNoAdvance();
      expect(find.text(failed), findsNothing);

      // Read again, and still this round: the button is the player's again.
      final reread = held;
      held = null;
      reread.complete(truthOrDareSession());
      await tester.pumpAndSettle();
      expect(primary(tester, 'Next round').busy, isFalse);
      await tester.tap(find.text('Next round'));
      await tester.pumpAndSettle();
      expect(advances(), ['r3']);
    });

    group('Next round is the reader\'s', () {
      // Round 3, a truth user-a answered.
      final answeredByA = finishedRound(
        activePartnerId: 'user-a',
        answer: 'The way you laughed at breakfast.',
      );

      testWidgets('the player who answered has no button: the partner is '
          'reading it', (tester) async {
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(),
          rounds: () => [answeredByA],
        );
        expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
        // Still the answer, named for who gave it.
        expect(find.text('YOU'), findsOneWidget);
        expect(find.text('The way you laughed at breakfast.'), findsOneWidget);
        expect(find.byType(GamePrimaryButton), findsNothing);
        expect(find.text('Next round'), findsNothing);
        expect(find.text('Ama is reading it.'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TruthOrDareRoundResultScreen),
            matching: find.byType(TruthOrDareWaitingMark),
          ),
          findsOneWidget,
        );
      });

      testWidgets('with no name for the partner, your partner is reading it', (
        tester,
      ) async {
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(),
          rounds: () => [answeredByA],
          partnerName: null,
        );
        expect(find.text('Your partner is reading it.'), findsOneWidget);
        expect(find.textContaining('Partner is'), findsNothing);
        expect(find.text('Next round'), findsNothing);
      });

      testWidgets('the player reading has the button, and it moves the game '
          'on', (tester) async {
        await pumpRouter(
          tester,
          session: () => truthOrDareSession(),
          rounds: () => [answeredByA],
          userId: 'user-b',
        );
        expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
        expect(find.text('The way you laughed at breakfast.'), findsOneWidget);
        expect(find.textContaining('is reading it.'), findsNothing);
        expect(primary(tester, 'Next round').busy, isFalse);

        await tester.tap(find.text('Next round'));
        await tester.pumpAndSettle();
        expect(advances(), ['r3']);
      });

      testWidgets('on the last round, See how it went is the reader\'s too', (
        tester,
      ) async {
        final last = finishedRound(
          id: 'r5',
          roundNumber: 5,
          activePartnerId: 'user-a',
        );
        for (final (viewer, hasButton) in [
          ('user-a', false),
          ('user-b', true),
        ]) {
          await pumpRouter(
            tester,
            session: () => truthOrDareSession(totalRounds: 5, currentRound: 5),
            rounds: () => [last],
            userId: viewer,
          );
          expect(
            find.text('See how it went'),
            hasButton ? findsOneWidget : findsNothing,
            reason: viewer,
          );
          expect(
            find.textContaining('is reading it.'),
            hasButton ? findsNothing : findsOneWidget,
            reason: viewer,
          );
        }
      });

      testWidgets('a round with no turn player (older games) keeps the '
          'button for both', (tester) async {
        const old = TruthOrDareRound(
          id: 'r3',
          sessionId: 's1',
          roundNumber: 3,
          questionId: 'q-r3',
          questionType: 'truth',
          questionText: 'What made you smile today?',
          answerB: 'Your note on the fridge.',
          bothAnswered: true,
        );
        for (final viewer in ['user-a', 'user-b']) {
          await pumpRouter(
            tester,
            session: () => truthOrDareSession(),
            rounds: () => [old],
            userId: viewer,
          );
          expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
          expect(find.text('Next round'), findsOneWidget, reason: viewer);
          expect(find.textContaining('is reading it.'), findsNothing);
        }
      });
    });

    testWidgets('the last round leads to the end', (tester) async {
      var completed = false;
      when(
        () => repository.advanceRound(any()),
      ).thenAnswer((_) async => completed = true);
      await pumpRouter(
        tester,
        session:
            () => truthOrDareSession(
              totalRounds: 5,
              currentRound: completed ? 6 : 5,
              status: completed ? 'completed' : 'active',
            ),
        rounds:
            () => [
              ...finishedGameRounds().take(4),
              finishedRound(
                id: 'r5',
                roundNumber: 5,
                activePartnerId: 'user-a',
                answer: 'Your note on the fridge.',
              ),
            ],
        // The reader: user-a answered, and moving on is user-b's.
        userId: 'user-b',
      );
      expect(find.text('Next round'), findsNothing);

      await tester.tap(find.text('See how it went'));
      await tester.pumpAndSettle();

      expect(advances(), ['r5']);
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(find.text('That was the game'), findsOneWidget);
    });
  });

  group('the end', () {
    TruthOrDareEndScreen end({
      Key? key,
      int userTruths = 3,
      int userDares = 2,
      int partnerTruths = 1,
      int partnerDares = 4,
      Map<String, dynamic>? pick,
      VoidCallback? onPlayAgain,
      VoidCallback? onTryAnotherGame,
      String? partnerName = 'Ama',
    }) => TruthOrDareEndScreen(
      key: key,
      userTruths: userTruths,
      userDares: userDares,
      partnerTruths: partnerTruths,
      partnerDares: partnerDares,
      mostInterestingPick:
          pick ??
          const {
            'text': 'What is a habit of mine you secretly like?',
            'answer': 'How you read the last page first.',
          },
      onPlayAgain: onPlayAgain ?? () {},
      onTryAnotherGame: onTryAnotherGame ?? () {},
      tone: 'connecting',
      partnerName: partnerName,
    );

    Future<void> pumpEnd(
      WidgetTester tester,
      Widget screen, {
      FakeSoundService? sound,
      FakeHaptics? haptics,
    }) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          screen,
          prefs: await testPrefs(),
          sound: sound,
          haptics: haptics,
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the end names the two players and says the tallies in '
        'words', (tester) async {
      await pumpEnd(tester, end());

      expect(find.byType(GameCompleteScreen), findsOneWidget);
      expect(find.text('That was the game'), findsOneWidget);
      expect(find.text('You & Ama'), findsOneWidget);
      expect(find.text('You: 3 truths, 2 dares.'), findsOneWidget);
      expect(find.text('Ama: 1 truth, 4 dares.'), findsOneWidget);

      final tiles = find.descendant(
        of: find.byType(GameLetterTiles),
        matching: find.byType(GameTile),
      );
      expect(tiles, findsNWidgets(8));
      final letters = [
        for (final element in tiles.evaluate())
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byWidget(element.widget),
                  matching: find.byType(Text),
                ),
              )
              .data,
      ];
      expect(letters.join(), 'COMPLETE');

      // The one that stayed with us, on a tile.
      expect(tester.widget(find.byKey(pickTile)), isA<GameTile>());
      for (final text in [
        'THE ONE THAT STAYED WITH US',
        'What is a habit of mine you secretly like?',
        'How you read the last page first.',
      ]) {
        expect(
          find.descendant(of: find.byKey(pickTile), matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
    });

    testWidgets('one of each is said in the singular', (tester) async {
      await pumpEnd(
        tester,
        end(userTruths: 1, userDares: 0, partnerTruths: 0, partnerDares: 1),
      );
      expect(find.text('You: 1 truth, 0 dares.'), findsOneWidget);
      expect(find.text('Ama: 0 truths, 1 dare.'), findsOneWidget);
    });

    testWidgets('with no pick there is no tile for one', (tester) async {
      // Control: the first test, where the same lookup finds it.
      await pumpEnd(tester, end(pick: const {}));
      expect(find.text('You: 3 truths, 2 dares.'), findsOneWidget);
      expect(find.byKey(pickTile), findsNothing);
    });

    testWidgets('a dare as the pick says who did it', (tester) async {
      await pumpEnd(
        tester,
        end(pick: const {'text': 'Sing me a song.', 'dareBy': 'Ama'}),
      );
      expect(
        find.descendant(
          of: find.byKey(pickTile),
          matching: find.text('Ama did the dare'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the end does not rank the players', (tester) async {
      // One player far ahead of the other: where a ranking would show.
      await pumpEnd(
        tester,
        end(userTruths: 5, userDares: 5, partnerTruths: 0, partnerDares: 0),
      );
      // Control: the tallies are found by the same kind of lookup.
      expect(
        find.textContaining(RegExp('5 truths', caseSensitive: false)),
        findsOneWidget,
      );
      expect(find.text('Ama: 0 truths, 0 dares.'), findsOneWidget);
      for (final word in ['won', 'lost', 'beat', 'more than', 'winner']) {
        expect(
          find.textContaining(RegExp(word, caseSensitive: false)),
          findsNothing,
          reason: '"$word" ranks one player against the other',
        );
      }
    });

    testWidgets('the win sound plays once', (tester) async {
      final sound = FakeSoundService();
      final haptics = FakeHaptics();
      await pumpEnd(tester, end(), sound: sound, haptics: haptics);

      expect(sound.played, [AppSound.gameComplete]);
      expect(haptics.mediumCount, 1);

      // A rebuild is not a second win.
      await tester.pumpWidget(
        gameHost(
          end(userTruths: 4),
          prefs: await testPrefs(),
          sound: sound,
          haptics: haptics,
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('You: 4 truths, 2 dares.'), findsOneWidget);
      expect(sound.played, [AppSound.gameComplete]);
      expect(haptics.mediumCount, 1);
    });

    testWidgets('the buttons are the shell\'s pills and do what they say', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpEnd(
        tester,
        end(
          onPlayAgain: () => taps.add('again'),
          onTryAnotherGame: () => taps.add('back'),
        ),
      );
      expect(
        find.widgetWithText(GamePrimaryButton, 'Play again'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(GameSecondaryButton, 'Back to games'),
        findsOneWidget,
      );
      await tester.tap(find.text('Play again'));
      await tester.tap(find.text('Back to games'));
      expect(taps, ['again', 'back']);
    });
  });

  group('the router\'s end', () {
    final finished = truthOrDareSession(
      tone: 'spicy',
      status: 'completed',
      totalRounds: 5,
      currentRound: 5,
    );

    Future<void> pumpFinished(
      WidgetTester tester, {
      String? relationshipId = 'rel-1',
    }) => pumpRouter(
      tester,
      session: () => finished,
      rounds: finishedGameRounds,
      relationshipId: relationshipId,
    );

    testWidgets('the end names who did a confirmed dare, and counts only '
        'confirmed dares', (tester) async {
      TruthOrDareRound dare(int n, String doer, {bool confirmed = true}) =>
          TruthOrDareRound(
            id: 'r$n',
            sessionId: 's1',
            roundNumber: n,
            questionId: 'q-r$n',
            questionType: 'dare',
            questionText: 'Dare $n',
            activePartnerId: doer,
            bothAnswered: confirmed,
            dareDoneAt: DateTime(2026, 12, 13),
            dareConfirmedAt: confirmed ? DateTime(2026, 12, 13) : null,
          );
      await pumpRouter(
        tester,
        session: () => finished,
        rounds:
            () => [
              dare(1, 'user-b'),
              dare(2, 'user-a', confirmed: false),
            ],
      );
      expect(find.text('You: 0 truths, 0 dares.'), findsOneWidget);
      expect(find.text('Ama: 0 truths, 1 dare.'), findsOneWidget);
      expect(find.text('Ama did the dare'), findsOneWidget);

      await pumpRouter(
        tester,
        session: () => finished,
        rounds: () => [dare(1, 'user-b')],
        userId: 'user-b',
      );
      expect(find.text('You did the dare'), findsOneWidget);
    });

    testWidgets('a finished game ends on the completion screen, with the '
        'tallies for whoever is looking', (tester) async {
      await pumpFinished(tester);
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(find.text('You: 2 truths, 1 dare.'), findsOneWidget);
      expect(find.text('Ama: 1 truth, 1 dare.'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(pickTile),
          matching: find.text('What is a habit of mine you secretly like?'),
        ),
        findsOneWidget,
      );

      await pumpRouter(
        tester,
        session: () => finished,
        rounds: finishedGameRounds,
        userId: 'user-b',
      );
      expect(find.text('You: 1 truth, 1 dare.'), findsOneWidget);
      expect(find.text('Ama: 2 truths, 1 dare.'), findsOneWidget);
    });

    testWidgets('a finished game tells the server its result is on screen, '
        'for its own session; only once the server reads it completed', (
      tester,
    ) async {
      final seen = <String>[];
      final record = gameResultSeenProvider.overrideWithValue((sessionId) {
        seen.add(sessionId);
        return Future<void>.value();
      });

      // The control: a game in play tells nothing.
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(totalRounds: 5, currentRound: 3),
        rounds: finishedGameRounds,
        more: [record],
      );
      expect(find.byType(TruthOrDareEndScreen), findsNothing);
      expect(seen, isEmpty);

      // Past its last round, but not yet read completed: the end is drawn,
      // and nothing is told yet.
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(totalRounds: 5, currentRound: 6),
        rounds: finishedGameRounds,
        more: [record],
      );
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(seen, isEmpty);

      await pumpRouter(
        tester,
        session: () => finished,
        rounds: finishedGameRounds,
        more: [record],
      );
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(seen, ['s1']);
    });

    testWidgets('a finished game opened later is silent; played to its end '
        'with the route open, it sounds once', (tester) async {
      int completions() =>
          (ProviderScope.containerOf(
                    tester.element(find.byType(TruthOrDareSessionRouterScreen)),
                  ).read(soundServiceProvider)
                  as FakeSoundService)
              .played
              .where((s) => s == AppSound.gameComplete)
              .length;

      // An old result: the route only ever read it finished.
      await pumpFinished(tester);
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(completions(), 0);

      // Played to its end with the route open: the last round's See how it
      // went, then the end.
      var completed = false;
      when(
        () => repository.advanceRound(any()),
      ).thenAnswer((_) async => completed = true);
      await pumpRouter(
        tester,
        session:
            () => truthOrDareSession(
              totalRounds: 5,
              currentRound: completed ? 6 : 5,
              status: completed ? 'completed' : 'active',
            ),
        rounds:
            () => [
              ...finishedGameRounds().take(4),
              finishedRound(
                id: 'r5',
                roundNumber: 5,
                activePartnerId: 'user-a',
                answer: 'Your note on the fridge.',
              ),
            ],
        userId: 'user-b',
      );
      expect(find.byType(TruthOrDareEndScreen), findsNothing);
      expect(completions(), 0);
      await tester.tap(find.text('See how it went'));
      await tester.pumpAndSettle();
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(completions(), 1);

      // Read again (a live event): no second sound.
      ProviderScope.containerOf(
        tester.element(find.byType(TruthOrDareSessionRouterScreen)),
      ).invalidate(truthOrDareSessionProvider('s1'));
      await tester.pumpAndSettle();
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(completions(), 1);
    });

    testWidgets('Play again starts a new game in the same tone', (
      tester,
    ) async {
      await pumpFinished(tester);

      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();

      expect(createdTones(repository), ['spicy']);
      expect(
        find.text('opened:truthOrDareSessionRouter:new-session'),
        findsOneWidget,
      );
      // It replaced the finished game: Back leads to where the player was.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('came from here'), findsOneWidget);
    });

    group('while Play again is starting', () {
      // Made in each test, inside its fake time: a completer made in setUp
      // belongs to the real zone, and what awaits it would never run.
      late Completer<GameSession> creating;

      setUp(() {
        when(
          () => repository.createSession(
            relationshipId: any(named: 'relationshipId'),
            initiatorId: any(named: 'initiatorId'),
            tone: any(named: 'tone'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ),
        ).thenAnswer((_) => creating.future);
      });

      testWidgets('Play again shows it is working, and a failure lets go', (
        tester,
      ) async {
        creating = Completer<GameSession>();
        await pumpFinished(tester);
        // The control: before the tap, nothing is running.
        expect(primary(tester, 'Play again').busy, isFalse);
        expect(ring(), findsNothing);

        // A second tap in the same frame is refused: the button has not
        // been drawn busy yet, so only the screen's own guard stops it.
        await tester.tap(find.text('Play again'));
        await tester.tap(find.text('Play again'));
        await tester.pump();
        await tester.pump();

        expect(createdTones(repository), ['spicy']);
        expect(primary(tester, 'Play again').busy, isTrue);
        expect(ring(), findsOneWidget);
        // Back to games waits.
        await tester.tap(find.text('Back to games'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
        expect(find.text('came from here'), findsNothing);

        creating.completeError(Exception('offline'));
        await tester.pumpAndSettle();

        expect(
          find.text('Could not start Truth or Dare right now.'),
          findsOneWidget,
        );
        expect(find.textContaining('opened:'), findsNothing);
        expect(primary(tester, 'Play again').busy, isFalse);
        expect(ring(), findsNothing);

        // Play again answers a tap again...
        creating = Completer<GameSession>();
        await tester.tap(find.text('Play again'));
        await tester.pump();
        await tester.pump();
        // One more start: a verify counts only the calls since the last.
        expect(createdTones(repository), ['spicy']);
        creating.complete(truthOrDareSession(id: 'new-session', tone: 'spicy'));
        await tester.pumpAndSettle();
        expect(
          find.text('opened:truthOrDareSessionRouter:new-session'),
          findsOneWidget,
        );
      });
    });

    testWidgets('Play again that cannot start stays on the end', (
      tester,
    ) async {
      // Control: 'Play again starts a new game in the same tone'.
      await pumpFinished(tester, relationshipId: null);

      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();

      verifyNoSessionCreated(repository);
      // The tap landed: the start said why it could not.
      expect(
        find.text('Games unlock only for an active relationship.'),
        findsOneWidget,
      );
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(find.textContaining('opened:'), findsNothing);
      expect(primary(tester, 'Play again').busy, isFalse);
    });

    testWidgets('Back to games puts the hub in the game\'s place, over where '
        'the player came from', (tester) async {
      // From the end.
      await pumpFinished(tester);
      await tester.tap(find.text('Back to games'));
      await tester.pumpAndSettle();
      // Decision 9: the hub in the game's place, the opener under it.
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      expect(find.text('came from here'), findsNothing);
      // Back from the hub: where the player came from.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('came from here'), findsOneWidget);

      // From the expired screen.
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(status: 'abandoned'),
      );
      expect(find.text('Session expired'), findsOneWidget);
      await tester.tap(find.text('Back to games'));
      await tester.pumpAndSettle();
      // Decision 9: the hub in the game's place, the opener under it.
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      expect(find.text('came from here'), findsNothing);
      // Back from the hub: where the player came from.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('came from here'), findsOneWidget);

      // After Cancel invitation: the invitation is ended first.
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(status: 'invited', currentRound: 1),
      );
      expect(find.text('Invitation sent to Ama'), findsOneWidget);
      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      verify(() => repository.abandonSession('s1')).called(1);
      expect(find.text('came from here'), findsOneWidget);
      expect(find.textContaining('opened:'), findsNothing);
    });

    testWidgets('a cancel that fails says so, and can be tried again', (
      tester,
    ) async {
      var calls = 0;
      when(() => repository.abandonSession(any())).thenAnswer((_) async {
        if (calls++ == 0) throw Exception('offline');
      });
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(status: 'invited', currentRound: 1),
      );
      // The control: nothing has failed yet.
      expect(find.text(failed), findsNothing);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      expect(find.text(failed), findsOneWidget);
      expect(find.text('Invitation sent to Ama'), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      verify(() => repository.abandonSession('s1')).called(2);
      expect(find.text('came from here'), findsOneWidget);
    });

    testWidgets('a cancel with nowhere to go back to reads the game again '
        'and shows the invitation has ended', (tester) async {
      var cancelled = false;
      when(() => repository.abandonSession(any())).thenAnswer((_) async {
        cancelled = true;
      });
      useSurface(tester, phone);
      final router = await pumpGameAlone(
        tester,
        // The router is the first route: nothing to go back to.
        game: GoRoute(
          path: '/router-under-test',
          builder:
              (context, state) =>
                  const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        ),
        location: '/router-under-test',
        prefs: await testPrefs(),
        overrides: overrides(
          session:
              () =>
                  cancelled
                      ? truthOrDareSession(status: 'abandoned')
                      : truthOrDareSession(status: 'invited', currentRound: 1),
        ),
      );
      await tester.pumpAndSettle();
      expect(routerPages(router), 1);
      expect(find.text('Invitation sent to Ama'), findsOneWidget);

      await tester.tap(find.text('Cancel invitation'));
      await tester.pumpAndSettle();
      verify(() => repository.abandonSession('s1')).called(1);
      // Read again: the ended invitation, here, not the app's home.
      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Invitation sent to Ama'), findsNothing);
      expect(find.text(aloneHome), findsNothing);
      expect(routerPages(router), 1);
    });

    testWidgets('a cancel that lands with a sheet open over the game, and a '
        'page under it, goes back to that page, not just the sheet', (
      tester,
    ) async {
      final held = Completer<void>();
      when(
        () => repository.abandonSession(any()),
      ).thenAnswer((_) => held.future);
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(status: 'invited', currentRound: 1),
      );
      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();
      // A sheet opened over the game while the cancel runs.
      unawaited(
        showModalBottomSheet<void>(
          context: tester.element(find.byType(TruthOrDareSessionRouterScreen)),
          builder: (_) => const SizedBox(height: 80, child: Text('a sheet')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('a sheet'), findsOneWidget);

      held.complete();
      await tester.pumpAndSettle();
      // Popping the sheet alone (what maybePop did) would leave the game.
      expect(find.text('a sheet'), findsNothing);
      expect(find.byType(TruthOrDareSessionRouterScreen), findsNothing);
      expect(find.text('came from here'), findsOneWidget);
    });
  });

  group('an invitation', () {
    final invited = truthOrDareSession(
      initiatorId: 'user-b',
      status: 'invited',
      currentRound: 1,
    );
    final invitedIntimate = truthOrDareSession(
      initiatorId: 'user-b',
      tone: 'intimate',
      status: 'invited',
      currentRound: 1,
    );

    void acceptAnswers({required void Function() onAccepted, int fail = 0}) {
      var calls = 0;
      when(
        () => repository.acceptSession(
          sessionId: any(named: 'sessionId'),
          userId: any(named: 'userId'),
          intimateConsent: any(named: 'intimateConsent'),
          fallbackTone: any(named: 'fallbackTone'),
        ),
      ).thenAnswer((_) async {
        if (calls++ < fail) throw Exception('offline');
        onAccepted();
        return truthOrDareSession(initiatorId: 'user-b', currentRound: 1);
      });
    }

    testWidgets('accepting an invitation can be retried after a failure', (
      tester,
    ) async {
      var accepted = false;
      acceptAnswers(onAccepted: () => accepted = true, fail: 1);
      await pumpRouter(
        tester,
        session:
            () =>
                accepted
                    ? truthOrDareSession(initiatorId: 'user-b', currentRound: 1)
                    : invited,
      );
      expect(find.text('Ama invited you to play'), findsOneWidget);
      // The control: nothing has failed yet.
      expect(find.text(failed), findsNothing);

      await tester.tap(find.text('Let’s play!'));
      await tester.pumpAndSettle();

      expect(find.text(failed), findsOneWidget);
      expect(find.text('Ama invited you to play'), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
      expect(primary(tester, 'Let’s play!').busy, isFalse);

      await tester.tap(find.text('Let’s play!'));
      await tester.pumpAndSettle();

      verify(
        () => repository.acceptSession(
          sessionId: 's1',
          userId: 'user-a',
          intimateConsent: false,
          fallbackTone: null,
        ),
      ).called(2);
      // The game began: whoever accepted (you) plays round 1.
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('accepting shows it is working', (tester) async {
      final accepting = Completer<GameSession>();
      when(
        () => repository.acceptSession(
          sessionId: any(named: 'sessionId'),
          userId: any(named: 'userId'),
          intimateConsent: any(named: 'intimateConsent'),
          fallbackTone: any(named: 'fallbackTone'),
        ),
      ).thenAnswer((_) => accepting.future);
      await pumpRouter(tester, session: () => invited);
      // The control: before the tap, nothing is running.
      expect(ring(), findsNothing);

      // Both in the same frame: only the screen's own guard refuses the
      // second.
      await tester.tap(find.text('Let’s play!'));
      await tester.tap(find.text('Let’s play!'));
      await tester.pump();

      expect(primary(tester, 'Let’s play!').busy, isTrue);
      expect(ring(), findsOneWidget);
      verify(
        () => repository.acceptSession(
          sessionId: any(named: 'sessionId'),
          userId: any(named: 'userId'),
          intimateConsent: any(named: 'intimateConsent'),
          fallbackTone: any(named: 'fallbackTone'),
        ),
      ).called(1);

      accepting.complete(invited);
      await tester.pumpAndSettle();
    });

    /// Every accept asked of the repository since the last look.
    int accepts() =>
        verify(
          () => repository.acceptSession(
            sessionId: any(named: 'sessionId'),
            userId: any(named: 'userId'),
            intimateConsent: any(named: 'intimateConsent'),
            fallbackTone: any(named: 'fallbackTone'),
          ),
        ).callCount;

    void verifyNoAccept() => verifyNever(
      () => repository.acceptSession(
        sessionId: any(named: 'sessionId'),
        userId: any(named: 'userId'),
        intimateConsent: any(named: 'intimateConsent'),
        fallbackTone: any(named: 'fallbackTone'),
      ),
    );

    /// The ring a quieter button's write shows, outside the primary pill.
    Finder quietRing() => find.byWidgetPredicate(
      (widget) =>
          widget is CircularProgressIndicator &&
          find
              .ancestor(
                of: find.byWidget(widget),
                matching: find.byType(GamePrimaryButton),
              )
              .evaluate()
              .isEmpty,
    );

    testWidgets('after an accept goes through, nothing on the invitation '
        'answers until it has been read again', (tester) async {
      acceptAnswers(onAccepted: () {});
      Completer<GameSession>? held;
      await pumpRouter(tester, session: () => held?.future ?? invited);
      held = Completer<GameSession>();

      // The control: before the first tap, a tap writes.
      await tester.tap(find.text('Let’s play!'));
      await tester.pump();
      await tester.pump();
      expect(accepts(), 1);

      // In, and the game is being read again: Maybe later would end the
      // game just started, and a second accept would start it over.
      expect(primary(tester, 'Let’s play!').busy, isTrue);
      await tester.tap(find.text('Maybe later'));
      await tester.tap(find.text('Let’s play!'));
      await tester.pump();
      await tester.pump();
      verifyNoAccept();
      verifyNever(() => repository.abandonSession(any()));

      // Read again, and still the invitation: the buttons come back.
      final reread = held;
      held = null;
      reread.complete(invited);
      await tester.pumpAndSettle();
      expect(primary(tester, 'Let’s play!').busy, isFalse);
      await tester.tap(find.text('Maybe later'));
      await tester.pumpAndSettle();
      verify(() => repository.abandonSession('s1')).called(1);
    });

    testWidgets('after Maybe later goes through, nothing on the invitation '
        'answers until it has been read again', (tester) async {
      acceptAnswers(onAccepted: () {});
      Completer<GameSession>? held;
      await pumpRouter(tester, session: () => held?.future ?? invited);
      held = Completer<GameSession>();

      // The control: before the first tap, a tap writes.
      await tester.tap(find.text('Maybe later'));
      await tester.pump();
      await tester.pump();
      verify(() => repository.abandonSession('s1')).called(1);

      expect(primary(tester, 'Let’s play!').busy, isTrue);
      await tester.tap(find.text('Let’s play!'));
      await tester.tap(find.text('Maybe later'));
      await tester.pump();
      await tester.pump();
      verifyNoAccept();
      verifyNever(() => repository.abandonSession(any()));

      final reread = held;
      held = null;
      reread.complete(invited);
      await tester.pumpAndSettle();
      expect(primary(tester, 'Let’s play!').busy, isFalse);
      await tester.tap(find.text('Let’s play!'));
      await tester.pumpAndSettle();
      expect(accepts(), 1);
    });

    testWidgets('while Maybe later runs, a still ring says it is working, '
        'and a second tap is refused', (tester) async {
      final semantics = tester.ensureSemantics();
      final ending = Completer<void>();
      when(
        () => repository.abandonSession(any()),
      ).thenAnswer((_) => ending.future);
      await pumpRouter(tester, session: () => invited);
      // The control: before the tap, nothing is running.
      expect(quietRing(), findsNothing);
      expect(find.bySemanticsLabel('Working'), findsNothing);

      await tester.tap(find.text('Maybe later'));
      await tester.tap(find.text('Maybe later'));
      await tester.pump();

      verify(() => repository.abandonSession('s1')).called(1);
      expect(quietRing(), findsOneWidget);
      expect(ring(), findsNothing);
      // Said once as "Working", never as a percentage.
      expect(find.bySemanticsLabel('Working'), findsOneWidget);
      expect(find.semantics.byValue('75%'), findsNothing);

      ending.complete();
      await tester.pumpAndSettle();
      semantics.dispose();
    });

    testWidgets('while Cancel invitation runs, a still ring says it is '
        'working, and a second tap is refused', (tester) async {
      final semantics = tester.ensureSemantics();
      final ending = Completer<void>();
      when(
        () => repository.abandonSession(any()),
      ).thenAnswer((_) => ending.future);
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(status: 'invited', currentRound: 1),
      );
      expect(quietRing(), findsNothing);

      await tester.tap(find.text('Cancel invitation'));
      await tester.tap(find.text('Cancel invitation'));
      await tester.pump();

      verify(() => repository.abandonSession('s1')).called(1);
      expect(quietRing(), findsOneWidget);
      expect(find.bySemanticsLabel('Working'), findsOneWidget);
      expect(find.semantics.byValue('75%'), findsNothing);

      ending.complete();
      await tester.pumpAndSettle();
      expect(find.text('came from here'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a Maybe later that fails says so in place, and can be tried '
        'again', (tester) async {
      var calls = 0;
      var ended = false;
      when(() => repository.abandonSession(any())).thenAnswer((_) async {
        if (calls++ == 0) throw Exception('offline');
        ended = true;
      });
      await pumpRouter(
        tester,
        session:
            () => ended ? truthOrDareSession(status: 'abandoned') : invited,
      );
      // The control: nothing has failed yet.
      expect(find.text(failed), findsNothing);

      await tester.tap(find.text('Maybe later'));
      await tester.pumpAndSettle();
      expect(find.text(failed), findsOneWidget);
      expect(find.text('Ama invited you to play'), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
      expect(quietRing(), findsNothing);

      await tester.tap(find.text('Maybe later'));
      await tester.pumpAndSettle();
      verify(() => repository.abandonSession('s1')).called(2);
      expect(find.text('Session expired'), findsOneWidget);
    });

    testWidgets('an accept that goes through after the player left: coming '
        'back reads the game again', (tester) async {
      final accepting = Completer<GameSession>();
      when(
        () => repository.acceptSession(
          sessionId: any(named: 'sessionId'),
          userId: any(named: 'userId'),
          intimateConsent: any(named: 'intimateConsent'),
          fallbackTone: any(named: 'fallbackTone'),
        ),
      ).thenAnswer((_) => accepting.future);
      await pumpRouter(
        tester,
        session:
            () =>
                accepting.isCompleted
                    ? truthOrDareSession(initiatorId: 'user-b', currentRound: 1)
                    : invited,
      );
      await tester.tap(find.text('Let’s play!'));
      await tester.pump();

      // Gone before the accept came back.
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('came from here'), findsOneWidget);
      accepting.complete(
        truthOrDareSession(initiatorId: 'user-b', currentRound: 1),
      );
      await tester.pumpAndSettle();

      // Back in: the game as it is now, not the invitation it was.
      await tester.tap(find.text('open the game'));
      await tester.pumpAndSettle();
      expect(find.text('Ama invited you to play'), findsNothing);
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('declining Intimate still starts the game in Spicy', (
      tester,
    ) async {
      var accepted = false;
      acceptAnswers(onAccepted: () => accepted = true);
      await pumpRouter(
        tester,
        session:
            () =>
                accepted
                    ? truthOrDareSession(
                      initiatorId: 'user-b',
                      tone: 'spicy',
                      currentRound: 1,
                    )
                    : invitedIntimate,
      );
      expect(find.text('Ama invited you to play'), findsOneWidget);

      await tester.tap(find.text('Decline — play at Spicy instead'));
      await tester.pumpAndSettle();

      verify(
        () => repository.acceptSession(
          sessionId: 's1',
          userId: 'user-a',
          intimateConsent: false,
          fallbackTone: 'spicy',
        ),
      ).called(1);
      verifyNever(() => repository.abandonSession(any()));
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('Maybe later still ends the invitation', (tester) async {
      var ended = false;
      when(() => repository.abandonSession(any())).thenAnswer((_) async {
        ended = true;
      });
      await pumpRouter(
        tester,
        session:
            () => ended ? truthOrDareSession(status: 'abandoned') : invited,
      );

      await tester.tap(find.text('Maybe later'));
      await tester.pumpAndSettle();

      verify(() => repository.abandonSession('s1')).called(1);
      expect(find.text('Session expired'), findsOneWidget);
    });
  });

  group('the router', () {
    testWidgets('a read that failed can be tried again', (tester) async {
      var reads = 0;
      await pumpRouter(
        tester,
        session: () {
          if (reads++ == 0) throw Exception('offline');
          return truthOrDareSession(initiatorId: 'user-b');
        },
      );
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      // The control: the game is not shown yet.
      expect(find.text('Choose an envelope'), findsNothing);

      await tester.tap(find.widgetWithText(GamePrimaryButton, 'Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong.'), findsNothing);
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('Try again shows it is working while the game is read '
        'again', (tester) async {
      var reads = 0;
      late Completer<GameSession> held;
      await pumpRouter(
        tester,
        session: () {
          if (reads++ == 0) throw Exception('offline');
          return held.future;
        },
      );
      // The control: before the tap, nothing is running.
      expect(primary(tester, 'Try again').busy, isFalse);

      held = Completer<GameSession>();
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(primary(tester, 'Try again').busy, isTrue);
      expect(ring(), findsOneWidget);

      // Failed again: said again, and the button works.
      held.completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(primary(tester, 'Try again').busy, isFalse);

      held = Completer<GameSession>();
      await tester.tap(find.text('Try again'));
      await tester.pump();
      held.complete(truthOrDareSession(initiatorId: 'user-b'));
      await tester.pumpAndSettle();
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('from a failed read, Back still leaves', (tester) async {
      await pumpRouter(tester, session: () => throw Exception('offline'));
      expect(find.text('Something went wrong.'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('came from here'), findsOneWidget);
    });

    testWidgets('a round left open by the old rule shows the turn player '
        'the prompt, not the result', (tester) async {
      // The turn player's answer is in, but the round is not closed.
      // Ama started, so round 3 is user-a's.
      final open = TruthOrDareRound(
        id: 'r3',
        sessionId: 's1',
        roundNumber: 3,
        questionId: 'q-r3',
        questionType: 'truth',
        questionText: 'What made you smile today?',
        activePartnerId: 'user-a',
        answerA: 'Your note on the fridge.',
      );
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(initiatorId: 'user-b'),
        rounds: () => [open],
      );
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);

      // The control: the same round, closed, is the result.
      await pumpRouter(
        tester,
        session: () => truthOrDareSession(initiatorId: 'user-b'),
        rounds:
            () => [
              finishedRound(
                activePartnerId: 'user-a',
                answer: 'Your note on the fridge.',
              ),
            ],
      );
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsNothing);
    });

    testWidgets('a partner whose name is not known is never "Partner"', (
      tester,
    ) async {
      // What each screen says of them, exactly: the capital where a
      // sentence starts with them, and none where it does not.
      const said = <String, List<String>>{
        'the result': ['YOUR PARTNER'],
        'the end': ['You & your partner', 'Your partner: 1 truth, 1 dare.'],
        'their turn': ['Your partner is choosing…'],
        'the invitation': ['Your partner invited you to play'],
        'the invitation sent': ['Invitation sent to your partner'],
      };
      final screens = <String, (GameSession, List<TruthOrDareRound>)>{
        'the result': (truthOrDareSession(), [finishedRound()]),
        'the end': (
          truthOrDareSession(
            status: 'completed',
            totalRounds: 5,
            currentRound: 5,
          ),
          finishedGameRounds(),
        ),
        // user-a started, so round 3 is the partner's.
        'their turn': (truthOrDareSession(), const []),
        'the invitation': (
          truthOrDareSession(
            initiatorId: 'user-b',
            status: 'invited',
            currentRound: 1,
          ),
          const [],
        ),
        'the invitation sent': (
          truthOrDareSession(status: 'invited', currentRound: 1),
          const [],
        ),
      };
      expect(screens, isNotEmpty);
      for (final MapEntry(key: label, value: (session, rounds))
          in screens.entries) {
        // The control: a known name is shown.
        await pumpRouter(tester, session: () => session, rounds: () => rounds);
        expect(
          find.textContaining(RegExp('Ama|AMA')),
          findsWidgets,
          reason: label,
        );

        await pumpRouter(
          tester,
          session: () => session,
          rounds: () => rounds,
          partnerName: null,
        );
        expect(find.textContaining('Partner'), findsNothing, reason: label);
        expect(find.textContaining('PARTNER '), findsNothing, reason: label);
        expect(find.text('PARTNER'), findsNothing, reason: label);
        expect(
          find.textContaining(RegExp('your partner', caseSensitive: false)),
          findsWidgets,
          reason: label,
        );
        expect(said[label], isNotEmpty, reason: label);
        for (final sentence in said[label]!) {
          expect(find.text(sentence), findsOneWidget, reason: label);
        }
      }
    });
  });

  group('everything written can be read where it sits', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'AppTheme.lightTheme': AppTheme.lightTheme,
    };
    final screens = truthOrDareEndScreens();
    test('every screen is judged', () {
      expect(
        screens.keys,
        containsAll(['result_truth', 'end']),
      );
    });
    for (final (themeName, theme, name, screen) in [
      for (final themed in lightApps.entries)
        for (final screen in screens.entries)
          (themed.key, themed.value, screen.key, screen.value),
    ]) {
      testWidgets('$name, in a light app (under $themeName)', (tester) async {
        await pumpTruthOrDareScreen(tester, screen, theme: theme);

        final ink = truthOrDareInkWhereItSits(tester);
        expect(ink, isNotEmpty);
        // The control: the top of the body is on the red, where only white
        // reads.
        expect(
          truthOrDareBackdropAt(0, phone.height).computeLuminance(),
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
  });
}
