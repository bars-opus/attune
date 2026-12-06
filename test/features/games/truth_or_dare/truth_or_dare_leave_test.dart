import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/dare_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/partner_watching_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// Leave game: in the gear's settings while a game is in play, asked in the
/// game's dark theme, and the game ended for both.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const leave = 'Leave game';
  const asked = 'Leave this game?';
  const failed = 'That did not go through. Try again.';

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;
  late int sessionReads;
  late bool abandoned;
  late int failLeaves;

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    sessionReads = 0;
    abandoned = false;
    failLeaves = 0;
    when(() => repository.abandonSession(any())).thenAnswer((_) async {
      if (failLeaves > 0) {
        failLeaves--;
        throw Exception('offline');
      }
      abandoned = true;
    });
    calls = FakeTruthOrDareRoundCalls();
  });
  tearDown(() => calls.close());

  /// The session router pushed over a host page, over [session] and
  /// [rounds], with the tutorial already seen.
  Future<void> pumpGame(
    WidgetTester tester, {
    required GameSession session,
    List<TruthOrDareRound> rounds = const [],
    ThemeData? theme,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed:
                        () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder:
                                (_) => const TruthOrDareSessionRouterScreen(
                                  sessionId: 's1',
                                ),
                          ),
                        ),
                    child: const Text('open the game'),
                  ),
                ),
              ),
        ),
        prefs: await testPrefs({GameCoachStore.key('truth_or_dare'): true}),
        reduceMotion: true,
        theme: theme,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith((_, __) async {
            sessionReads++;
            return session;
          }),
          truthOrDareSessionRoundsProvider.overrideWith(
            (_, __) async => rounds,
          ),
          // What the landing reads: the couple's game, until it is left.
          activeTruthOrDareSessionProvider.overrideWith(
            (ref) async => abandoned ? null : session,
          ),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open the game'));
    await tester.pumpAndSettle();
    expect(find.text('open the game'), findsNothing);
  }

  Future<void> openSupport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    // The control for every absence of Leave game: the support tab is open.
    expect(find.text('How to play'), findsOneWidget);
  }

  /// Leave game in the sheet, then its question.
  Future<void> askToLeave(WidgetTester tester) async {
    await openSupport(tester);
    await tester.tap(find.text(leave));
    await tester.pumpAndSettle();
    expect(find.text(asked), findsOneWidget);
    // The sheet closed first: the question is asked over the game.
    expect(find.text('How to play'), findsNothing);
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  void verifyLeftTimes(int times) {
    if (times == 0) {
      verifyNever(() => repository.abandonSession(any()));
    } else {
      verify(() => repository.abandonSession('s1')).called(times);
    }
  }

  // Round 3 of a game user-a started: user-a is up, with no card drawn.
  final upNow = truthOrDareSession();
  // The same round of a game user-b started: Ama is up.
  final amaUp = truthOrDareSession(initiatorId: 'user-b');

  group('offered while a game is in play', () {
    final screens = <
      String,
      ({GameSession session, List<TruthOrDareRound> rounds, Finder shows})
    >{
      'the flip': (
        session: upNow,
        rounds: const [],
        shows: find.byType(CardFlipScreen),
      ),
      'the partner up': (
        session: amaUp,
        rounds: const [],
        shows: find.text('Ama is up'),
      ),
      'the truth': (
        session: upNow,
        rounds: [truthOrDareRound()],
        shows: find.byType(TruthRevealScreen),
      ),
      'the dare': (
        session: upNow,
        rounds: [
          truthOrDareRound(
            questionType: 'dare',
            questionText: 'Do your best impression of me.',
          ),
        ],
        shows: find.byType(DareRevealScreen),
      ),
      'watching': (
        session: upNow,
        rounds: [truthOrDareRound(activePartnerId: 'user-b')],
        shows: find.byType(PartnerWatchingScreen),
      ),
      'the result': (
        session: upNow,
        rounds: [finishedRound()],
        shows: find.byType(TruthOrDareRoundResultScreen),
      ),
    };

    test('every screen of a game in play is checked', () {
      expect(screens, hasLength(6));
    });

    for (final MapEntry(key: name, value: play) in screens.entries) {
      testWidgets(name, (tester) async {
        await pumpGame(tester, session: play.session, rounds: play.rounds);
        expect(play.shows, findsOneWidget);
        await openSupport(tester);
        expect(find.text(leave), findsOneWidget);
      });
    }
  });

  group('not offered where no game is in play', () {
    final routed = <String, GameSession>{
      'the invitation': truthOrDareSession(
        initiatorId: 'user-b',
        status: 'invited',
        currentRound: 1,
      ),
      'the invitation sent': truthOrDareSession(
        status: 'invited',
        currentRound: 1,
      ),
      'an expired game': truthOrDareSession(status: 'abandoned'),
    };
    for (final MapEntry(key: name, value: session) in routed.entries) {
      testWidgets(name, (tester) async {
        await pumpGame(tester, session: session);
        await openSupport(tester);
        expect(find.text(leave), findsNothing);
      });
    }

    testWidgets('the end, which has no gear at all', (tester) async {
      await pumpGame(
        tester,
        session: truthOrDareSession(
          status: 'completed',
          totalRounds: 5,
          currentRound: 5,
        ),
        rounds: finishedGameRounds(),
      );
      expect(find.text('That was the game'), findsOneWidget);
      expect(find.bySemanticsLabel('Settings'), findsNothing);
      expect(find.text(leave), findsNothing);
    });

    final elsewhere = {
      for (final name in ['error', 'past_games', 'prompt_list', 'prompt_form'])
        name: truthOrDarePlayScreens()[name]!,
    };
    for (final MapEntry(key: name, value: screen) in elsewhere.entries) {
      testWidgets(name, (tester) async {
        await pumpTruthOrDareScreen(tester, screen);
        await openSupport(tester);
        expect(find.text(leave), findsNothing);
      });
    }
  });

  testWidgets('Stay keeps the game', (tester) async {
    await pumpGame(tester, session: amaUp);
    await askToLeave(tester);

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text(asked), findsNothing);
    expect(find.text('Ama is up'), findsOneWidget);
    expect(find.text('open the game'), findsNothing);
    verifyLeftTimes(0);
  });

  testWidgets('Leave game ends it once, goes back, and the landing no longer '
      'finds it', (tester) async {
    await pumpGame(tester, session: amaUp);
    // The landing's read, before: the game.
    expect(
      await containerOf(tester).read(activeTruthOrDareSessionProvider.future),
      isNotNull,
    );
    final readsBefore = sessionReads;

    // Two taps in one frame, on the sheet's row and then on the question's
    // Leave game: each reaching its control before the frame that takes the
    // sheet or the dialog away would stop the second.
    await openSupport(tester);
    final row = tester.widget<InkWell>(
      find.ancestor(of: find.text(leave), matching: find.byType(InkWell)).first,
    );
    row.onTap!();
    row.onTap!();
    await tester.pumpAndSettle();
    expect(find.text(asked), findsOneWidget);
    expect(find.text('How to play'), findsNothing);

    final confirm = find.widgetWithText(TextButton, leave);
    expect(confirm, findsOneWidget);
    // The leave is held, so what happens before it has gone through can be
    // seen.
    final held = Completer<void>();
    when(() => repository.abandonSession(any())).thenAnswer((_) async {
      await held.future;
      abandoned = true;
    });
    final button = tester.widget<TextButton>(confirm);
    button.onPressed!();
    button.onPressed!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // One question answered once: the game is still there until the leave
    // has gone through.
    expect(find.text(asked), findsNothing);
    expect(find.text('Ama is up'), findsOneWidget);
    expect(find.text('open the game'), findsNothing);

    held.complete();
    await tester.pumpAndSettle();
    verifyLeftTimes(1);
    expect(find.text('open the game'), findsOneWidget);
    expect(find.byType(TruthOrDareSessionRouterScreen), findsNothing);
    expect(find.text(failed), findsNothing);
    // Not read again on the way out.
    expect(sessionReads, readsBefore);
    // The landing's next read is not the old game.
    expect(
      await containerOf(tester).read(activeTruthOrDareSessionProvider.future),
      isNull,
    );
  });

  testWidgets('a leave that fails says so, the game stays, and it can be '
      'tried again', (tester) async {
    failLeaves = 1;
    await pumpGame(tester, session: amaUp);
    await askToLeave(tester);
    await tester.tap(find.widgetWithText(TextButton, leave));
    await tester.pumpAndSettle();

    verifyLeftTimes(1);
    expect(find.text(failed), findsOneWidget);
    expect(find.text('Ama is up'), findsOneWidget);
    expect(find.text('open the game'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);

    await askToLeave(tester);
    await tester.tap(find.widgetWithText(TextButton, leave));
    await tester.pumpAndSettle();
    verifyLeftTimes(1);
    expect(find.text('open the game'), findsOneWidget);
  });

  testWidgets('the screen behind the sheet changes: Leave game still asks, '
      'and asks again after Stay', (tester) async {
    // Ama is up; the rounds are read from this list, which the test changes.
    final liveRounds = <TruthOrDareRound>[];
    await pumpGame(tester, session: amaUp, rounds: liveRounds);
    expect(find.text('Ama is up'), findsOneWidget);
    await openSupport(tester);

    // While the sheet is open, Ama draws her card: read again, the screen
    // behind the sheet is now watching her round.
    liveRounds.add(truthOrDareRound(activePartnerId: 'user-b'));
    containerOf(tester).invalidate(truthOrDareSessionRoundsProvider('s1'));
    await tester.pumpAndSettle();
    expect(find.text('Ama is up', skipOffstage: false), findsNothing);
    expect(
      find.byType(PartnerWatchingScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('How to play'), findsOneWidget);

    await tester.tap(find.text(leave));
    await tester.pumpAndSettle();
    expect(find.text(asked), findsOneWidget);
    expect(find.text('How to play'), findsNothing);

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text(asked), findsNothing);
    expect(find.byType(PartnerWatchingScreen), findsOneWidget);

    // A second attempt works.
    await askToLeave(tester);
    await tester.tap(find.widgetWithText(TextButton, leave));
    await tester.pumpAndSettle();
    verifyLeftTimes(1);
    expect(find.text('open the game'), findsOneWidget);
  });

  group('the sheet opened again while the leave runs', () {
    late ControlledLive live;
    setUp(() => live = ControlledLive());
    tearDown(() => live.close());

    /// The session router, first or over a page, the game read as ended
    /// once the leave has gone through; the leave held in flight.
    Future<Completer<void>> pumpLeaving(
      WidgetTester tester, {
      required bool opener,
    }) async {
      useSurface(tester, phone);
      const router = TruthOrDareSessionRouterScreen(sessionId: 's1');
      await tester.pumpWidget(
        gameHost(
          opener
              ? Builder(
                builder:
                    (context) => Scaffold(
                      body: Center(
                        child: TextButton(
                          onPressed:
                              () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => router,
                                ),
                              ),
                          child: const Text('open the game'),
                        ),
                      ),
                    ),
              )
              : router,
          prefs: await testPrefs({GameCoachStore.key('truth_or_dare'): true}),
          reduceMotion: true,
          overrides: [
            ...roundOverrides(calls, repository: repository),
            truthOrDareSessionProvider.overrideWith((_, __) async {
              sessionReads++;
              return abandoned
                  ? truthOrDareSession(initiatorId: 'user-b', status: 'abandoned')
                  : amaUp;
            }),
            truthOrDareSessionRoundsProvider.overrideWith(
              (_, __) async => const <TruthOrDareRound>[],
            ),
            activeTruthOrDareSessionProvider.overrideWith(
              (ref) async => abandoned ? null : amaUp,
            ),
            live.override,
          ],
        ),
      );
      await tester.pumpAndSettle();
      if (opener) {
        await tester.tap(find.text('open the game'));
        await tester.pump();
      }
      // The gate asks for its read after its first frame.
      await tester.pump();
      // As on a phone: the channel speaks just after the opening read.
      live.fire();
      await tester.pumpAndSettle();
      expect(find.text('Ama is up'), findsOneWidget);

      final held = Completer<void>();
      when(() => repository.abandonSession(any())).thenAnswer((_) async {
        await held.future;
        abandoned = true;
      });
      await askToLeave(tester);
      await tester.tap(find.widgetWithText(TextButton, leave));
      await tester.pumpAndSettle();
      expect(find.text('Ama is up'), findsOneWidget);
      return held;
    }

    testWidgets('a second Leave tap while it runs closes the sheet and leaves '
        'once; with nowhere to go back to the game is read again and shows it '
        'has ended', (tester) async {
      final held = await pumpLeaving(tester, opener: false);

      await openSupport(tester);
      await tester.tap(find.text(leave));
      await tester.pumpAndSettle();
      expect(find.text(asked), findsNothing);
      expect(find.text('How to play'), findsNothing);

      // The sheet open again as the leave lands.
      await openSupport(tester);
      final reads = sessionReads;
      held.complete();
      await tester.pumpAndSettle();
      verifyLeftTimes(1);
      expect(find.text('How to play'), findsNothing);
      expect(sessionReads, reads + 1);
      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Ama is up'), findsNothing);
    });

    testWidgets('with somewhere to go back to: back on the opener', (
      tester,
    ) async {
      final held = await pumpLeaving(tester, opener: true);
      await openSupport(tester);
      final reads = sessionReads;
      held.complete();
      await tester.pumpAndSettle();
      verifyLeftTimes(1);
      expect(find.text('How to play'), findsNothing);
      expect(find.text('open the game'), findsOneWidget);
      expect(find.byType(TruthOrDareSessionRouterScreen), findsNothing);
      expect(sessionReads, reads);
    });
  });

  testWidgets('the question names the partner, and reads in a light app', (
    tester,
  ) async {
    await pumpGame(tester, session: amaUp, theme: AppTheme.lightTheme);
    // The control: the app behind is light.
    expect(
      Theme.of(
        tester.element(find.byType(Navigator)),
      ).scaffoldBackgroundColor.computeLuminance(),
      greaterThan(0.5),
    );
    await askToLeave(tester);
    expectDialogReadable(tester, [
      asked,
      'The game ends for you and Ama.',
      'Stay',
      leave,
    ]);
  });
}
