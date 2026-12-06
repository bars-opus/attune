import 'dart:async';

import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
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
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// A write that worked, then a re-read of the game that failed: the player
/// meets the router's error with Try again, never the screen they wrote
/// from with its controls handed back (where they would act on a game that
/// has moved on). A refresh the player did not cause (a live event) that
/// fails still keeps the screen: the router flow test's F1 case.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const routerError = 'Something went wrong.';
  const tryAgain = 'Try again';
  const swap = 'Swap this for a truth';
  const done = 'Done — I did it';

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;

  // The server's game, as each read finds it; [readsFail] makes every read
  // of the session and the rounds fail.
  late GameSession session;
  late List<TruthOrDareRound> rounds;
  late bool readsFail;

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    when(
      () => repository.advanceSession(
        sessionId: any(named: 'sessionId'),
        nextRound: any(named: 'nextRound'),
        isCompleted: any(named: 'isCompleted'),
      ),
    ).thenAnswer((invocation) async {
      session = truthOrDareSession(
        currentRound: invocation.namedArguments[#nextRound] as int,
      );
    });
    when(
      () => repository.acceptSession(
        sessionId: any(named: 'sessionId'),
        userId: any(named: 'userId'),
        intimateConsent: any(named: 'intimateConsent'),
        fallbackTone: any(named: 'fallbackTone'),
      ),
    ).thenAnswer((_) async {
      // Round 1 of Ama's game: Ama is up.
      session = truthOrDareSession(initiatorId: 'user-b', currentRound: 1);
      return session;
    });
    calls = FakeTruthOrDareRoundCalls();
    session = truthOrDareSession();
    rounds = const [];
    readsFail = false;
  });
  tearDown(() => calls.close());

  Future<void> pumpRouter(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        prefs: await testPrefs({GameCoachStore.key('truth_or_dare'): true}),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith((_, __) async {
            if (readsFail) throw Exception('offline');
            return session;
          }),
          truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
            if (readsFail) throw Exception('offline');
            return rounds;
          }),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // The control for every error below: nothing has failed yet.
    expect(find.text(routerError), findsNothing);
  }

  /// The router's error with Try again, and none of [stale] on screen.
  void expectRouterError(List<Finder> stale) {
    expect(find.text(routerError), findsOneWidget);
    expect(find.text(tryAgain), findsOneWidget);
    expect(stale, isNotEmpty);
    for (final finder in stale) {
      expect(finder, findsNothing);
    }
  }

  /// Try again, with the reads working again: the game as it stands.
  Future<void> tryAgainShows(WidgetTester tester, Finder game) async {
    readsFail = false;
    await tester.tap(find.text(tryAgain));
    await tester.pumpAndSettle();
    expect(find.text(routerError), findsNothing);
    expect(game, findsOneWidget);
  }

  group('accepting the invitation', () {
    setUp(() {
      session = truthOrDareSession(
        initiatorId: 'user-b',
        status: 'invited',
        currentRound: 1,
      );
    });

    testWidgets('the control: read again, the game', (tester) async {
      await pumpRouter(tester);
      await tester.tap(find.text('Let’s play!'));
      await tester.pumpAndSettle();
      expect(find.text('Ama is up'), findsOneWidget);
      expect(find.text('Maybe later'), findsNothing);
    });

    testWidgets('read again and failing: the error, not the invitation', (
      tester,
    ) async {
      await pumpRouter(tester);
      expect(find.text('Maybe later'), findsOneWidget);
      readsFail = true;
      await tester.tap(find.text('Let’s play!'));
      await tester.pumpAndSettle();

      expectRouterError([
        find.text('Maybe later'),
        find.text('Let’s play!'),
        find.text('Ama invited you to play'),
      ]);
      await tryAgainShows(tester, find.text('Ama is up'));
    });
  });

  testWidgets('a swap that worked, read again and failing: no live Done on '
      'the old dare', (tester) async {
    rounds = [
      truthOrDareRound(
        questionType: 'dare',
        questionText: 'Do your best impression of me.',
      ),
    ];
    calls.onSwapped = () => rounds = [truthOrDareRound()];
    await pumpRouter(tester);
    expect(find.byType(DareRevealScreen), findsOneWidget);
    readsFail = true;
    await tester.tap(find.text(swap));
    await tester.pumpAndSettle();

    expect(calls.swaps, hasLength(1));
    expectRouterError([
      find.byType(DareRevealScreen),
      find.text(done),
      find.text('Do your best impression of me.'),
    ]);
    await tryAgainShows(tester, find.byType(TruthRevealScreen));
  });

  testWidgets('a Done that worked, read again and failing: no live swap on '
      'the finished round', (tester) async {
    rounds = [
      truthOrDareRound(
        questionType: 'dare',
        questionText: 'Do your best impression of me.',
      ),
    ];
    calls.onSent =
        () =>
            rounds = [
              finishedRound(
                questionType: 'dare',
                activePartnerId: 'user-a',
                answer: 'completed',
              ),
            ];
    await pumpRouter(tester);
    readsFail = true;
    await tester.tap(find.text(done));
    await tester.pumpAndSettle();

    expect(calls.sent, hasLength(1));
    expectRouterError([
      find.byType(DareRevealScreen),
      find.text(swap),
      find.text(done),
    ]);
    await tryAgainShows(tester, find.byType(TruthOrDareRoundResultScreen));
  });

  testWidgets('an advance that worked, read again and failing: no live Next '
      'round on the old result', (tester) async {
    rounds = [finishedRound()];
    await pumpRouter(tester);
    expect(find.text('Next round'), findsOneWidget);
    readsFail = true;
    await tester.tap(find.text('Next round'));
    await tester.pumpAndSettle();

    verify(
      () => repository.advanceSession(
        sessionId: 's1',
        nextRound: 4,
        isCompleted: false,
      ),
    ).called(1);
    expectRouterError([
      find.byType(TruthOrDareRoundResultScreen),
      find.text('Next round'),
    ]);
    // Round 4, no card yet: Ama is up.
    await tryAgainShows(tester, find.text('Ama is up'));
  });

  testWidgets('the flip\'s save that worked, read again and failing: the '
      'error, not an inert card', (tester) async {
    await pumpRouter(tester);
    expect(find.byType(CardFlipScreen), findsOneWidget);
    when(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).thenAnswer((_) async {
      rounds = [truthOrDareRound()];
      readsFail = true;
      return rounds.single;
    });
    final card = find.descendant(
      of: find.byType(CardFlipScreen),
      matching: find.byType(GameTile),
    );
    expect(card, findsOneWidget);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expectRouterError([find.byType(CardFlipScreen)]);
    await tryAgainShows(tester, find.byType(TruthRevealScreen));
  });

  testWidgets('the watcher\'s refresh on a finished round, failing: the '
      'error, not "is thinking" for ever', (tester) async {
    rounds = [truthOrDareRound(activePartnerId: 'user-b')];
    await pumpRouter(tester);
    expect(find.byType(PartnerWatchingScreen), findsOneWidget);

    rounds = [finishedRound()];
    readsFail = true;
    calls.roundChanged({'id': 'r3', 'both_answered': true});
    await tester.pumpAndSettle();

    expectRouterError([
      find.byType(PartnerWatchingScreen),
      find.text('Ama is thinking.'),
    ]);
    await tryAgainShows(tester, find.byType(TruthOrDareRoundResultScreen));
  });

  group('a write\'s gate stays shut on a re-read that failed', () {
    test('the rounds', () async {
      final container = ProviderContainer(
        overrides: [
          truthOrDareSessionRoundsProvider.overrideWith(
            (_, __) async => throw Exception('offline'),
          ),
        ],
      );
      addTearDown(container.dispose);
      await expectLater(
        container.read(truthOrDareSessionRoundsProvider('s1').future),
        throwsException,
      );
      final read = container.read(truthOrDareSessionRoundsProvider('s1'));
      expect(read.isLoading, isFalse);
      expect(read.hasError, isTrue);
      expect(truthOrDareRoundRereading(container, 's1'), isTrue);
    });

    test('the control: settled with data, it opens', () async {
      final container = ProviderContainer(
        overrides: [
          truthOrDareSessionRoundsProvider.overrideWith(
            (_, __) async => const [],
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(truthOrDareSessionRoundsProvider('s1').future);
      expect(truthOrDareRoundRereading(container, 's1'), isFalse);
    });
  });
}
