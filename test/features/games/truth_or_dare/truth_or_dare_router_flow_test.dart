import 'dart:async';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// A round through the session router when the server took the answer but
/// did not close the round.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const answer = 'The way you laughed at breakfast.';
  const notSent = 'Your answer could not be sent. Try again.';

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;
  late int roundReads;

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    calls = FakeTruthOrDareRoundCalls();
    roundReads = 0;
  });
  tearDown(() => calls.close());

  /// The session router over round 3 of a game user-b started, so user-a
  /// (who accepted) is up; every read of the rounds answers [rounds].
  Future<void> pumpSession(
    WidgetTester tester, {
    required List<TruthOrDareRound> Function() rounds,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(initiatorId: 'user-b'),
          ),
          truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
            roundReads++;
            return rounds();
          }),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  GamePrimaryButton sendIt(WidgetTester tester) =>
      tester.widget(find.widgetWithText(GamePrimaryButton, 'Send it'));

  testWidgets('a truth sent, and read back as the same round still open: '
      'the prompt stays, and Send it is live again', (tester) async {
    // The server took the answer but did not close the round: every read
    // hands back round 3 as it was, open, with no answer on it.
    await pumpSession(tester, rounds: () => [truthOrDareRound()]);
    expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
    final readsBefore = roundReads;

    await tester.enterText(find.byType(TextField), answer);
    await tester.pump();
    // The control: Send it is live once there is something to send.
    expect(sendIt(tester).onTap, isNotNull);
    await tester.tap(find.text('Send it'));
    // The send is in and the round is being read again: nothing here takes
    // a tap until the read has landed.
    await tester.pump();
    expect(calls.sent, [(roundId: 'r3', answer: answer)]);
    expect(sendIt(tester).busy, isTrue);

    await tester.pumpAndSettle();

    // Read again, and the same round, still open: the router keeps the
    // prompt, and the player can send again.
    expect(roundReads, greaterThan(readsBefore));
    expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
    expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
    expect(find.text('What made you smile today?'), findsOneWidget);
    expect(find.text(notSent), findsNothing);
    final button = sendIt(tester);
    expect(button.busy, isFalse);
    expect(button.onTap, isNotNull);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isFalse);

    // Live, not only drawn so: a second tap sends again.
    await tester.tap(find.text('Send it'));
    await tester.pumpAndSettle();
    expect(calls.sent, hasLength(2));
    expect(calls.sent.last, (roundId: 'r3', answer: answer));
  });

  testWidgets('the player watching reaches the result when the live update '
      'says the partner has answered', (tester) async {
    // Round 3 of user-a's game is Ama's truth: user-a watches.
    var answered = false;
    var roundsRead = 0;
    final live = StreamController<void>.broadcast();
    addTearDown(live.close);
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(),
          ),
          truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
            roundsRead++;
            return [
              answered
                  ? finishedRound(answer: 'The way you hum when you cook.')
                  : truthOrDareRound(activePartnerId: 'user-b'),
            ];
          }),
          // The game's own live channel, in the test's hands: nothing from
          // the watched round's own stream reaches this screen.
          gameSessionLiveProvider.overrideWith((_, __) => live.stream),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    expect(find.text("Waiting for Ama's answer"), findsOneWidget);
    // The control: nothing moves it on by itself.
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
    final readsBefore = roundsRead;

    // On the server, Ama answers: the round completes, and the channel says
    // something changed.
    answered = true;
    live.add(null);
    await tester.pumpAndSettle();

    expect(roundsRead, greaterThan(readsBefore));
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsNothing);
    expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
    expect(find.text('The way you hum when you cook.'), findsOneWidget);
    // user-a is the one reading: moving on is theirs.
    expect(find.text('Next round'), findsOneWidget);
  });

  testWidgets('the result arriving behind "Leave for now?": Leave still '
      'leaves', (tester) async {
    // Round 3 of user-a's game is Ama's truth: user-a watches.
    var answered = false;
    var roundsRead = 0;
    final live = StreamController<void>.broadcast();
    addTearDown(live.close);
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
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(),
          ),
          truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
            roundsRead++;
            return [
              answered
                  ? finishedRound(answer: 'The way you hum when you cook.')
                  : truthOrDareRound(activePartnerId: 'user-b'),
            ];
          }),
          gameSessionLiveProvider.overrideWith((_, __) => live.stream),
        ],
      ),
    );
    await tester.tap(find.text('open the game'));
    await tester.pumpAndSettle();
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.text('Leave for now?'), findsOneWidget);

    // Ama answers behind the dialog: the wait is replaced by the result.
    final readsBefore = roundsRead;
    answered = true;
    live.add(null);
    await tester.pumpAndSettle();
    expect(roundsRead, greaterThan(readsBefore));
    expect(
      find.byType(TruthOrDareWatcherTurnScreen, skipOffstage: false),
      findsNothing,
    );
    expect(
      find.byType(TruthOrDareRoundResultScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Leave for now?'), findsOneWidget);

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Leave for now?'), findsNothing);
    expect(find.byType(TruthOrDareSessionRouterScreen), findsNothing);
    expect(find.text('open the game'), findsOneWidget);
  });

  group('turns and the confirmed dare (the envelope game)', () {
    late int round;
    late String status;
    late int totalRounds;
    late List<TruthOrDareRound> rounds;
    late StreamController<void> live;

    setUp(() {
      round = 1;
      status = 'active';
      totalRounds = 10;
      rounds = const [];
      live = StreamController<void>.broadcast();
    });
    tearDown(() => live.close());

    /// A game user-b started (user-a accepted), seen by [userId].
    Future<void> pumpTurn(
      WidgetTester tester, {
      String userId = 'user-a',
      String initiator = 'user-b',
    }) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          const TruthOrDareSessionRouterScreen(sessionId: 's1'),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [
            ...roundOverrides(calls, repository: repository),
            currentUserIdProvider.overrideWithValue(userId),
            truthOrDareSessionProvider.overrideWith(
              (_, __) async => truthOrDareSession(
                initiatorId: initiator,
                currentRound: round,
                totalRounds: totalRounds,
                status: status,
              ),
            ),
            truthOrDareSessionRoundsProvider.overrideWith(
              (_, __) async => rounds,
            ),
            gameSessionLiveProvider.overrideWith((_, __) => live.stream),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    TruthOrDareRound myDare({required int number, bool confirmed = false}) =>
        truthOrDareRound(
          id: 'r$number',
          roundNumber: number,
          activePartnerId: 'user-a',
          questionType: 'dare',
          questionText: 'Do your best impression of me.',
          dareDoneAt: DateTime(2026, 12, 13),
          bothAnswered: confirmed,
          dareConfirmedAt: confirmed ? DateTime(2026, 12, 13) : null,
        );

    testWidgets('the player who accepted plays round 1; the starter watches', (
      tester,
    ) async {
      await pumpTurn(tester);
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      expect(find.text('Choose an envelope'), findsOneWidget);

      await pumpTurn(tester, userId: 'user-b');
      expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    });

    testWidgets('round 2 is the starter\'s', (tester) async {
      round = 2;
      await pumpTurn(tester);
      expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
      expect(find.text('Ama is choosing…'), findsOneWidget);

      await pumpTurn(tester, userId: 'user-b');
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
    });

    testWidgets('my dare confirmed: "Ama confirmed your dare", then the '
        'next round, which I watch', (tester) async {
      round = 3;
      rounds = [myDare(number: 3)];
      await pumpTurn(tester);
      expect(find.text('Waiting for Ama to confirm'), findsOneWidget);

      // Ama taps Yes: the round closes and the game moves to round 4.
      round = 4;
      rounds = [myDare(number: 3, confirmed: true)];
      live.add(null);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tod-dare-confirmed')), findsOneWidget);
      expect(find.text('Ama confirmed your dare'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tod-dare-confirmed')), findsNothing);
      expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
      expect(find.text('Ama is choosing…'), findsOneWidget);
    });

    for (final userId in ['user-a', 'user-b']) {
      testWidgets('a confirmed dare read before the game has moved on is '
          'never shown as a result ($userId; owner 2026-12-14: the paper '
          'crumpled twice)', (tester) async {
        round = 3;
        rounds = [myDare(number: 3)];
        await pumpTurn(tester, userId: userId);

        // The round's Yes is read before the move to round 4 is.
        rounds = [myDare(number: 3, confirmed: true)];
        live.add(null);
        await tester.pumpAndSettle();
        expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);

        round = 4;
        live.add(null);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();
        expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
      });
    }

    testWidgets('the moment keeps its time when the partner picks at once', (
      tester,
    ) async {
      round = 3;
      rounds = [myDare(number: 3)];
      await pumpTurn(tester);

      // Yes, and Ama's next envelope, arrive in the same read.
      round = 4;
      rounds = [
        myDare(number: 3, confirmed: true),
        truthOrDareRound(id: 'r4', roundNumber: 4, activePartnerId: 'user-b'),
      ];
      live.add(null);
      await tester.pumpAndSettle();
      expect(find.text('Ama confirmed your dare'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tod-dare-confirmed')), findsNothing);
      expect(find.text("Waiting for Ama's answer"), findsOneWidget);
    });

    testWidgets('a round saved under the old order is played by the player '
        'it names', (tester) async {
      // user-a started: by the new order round 3 is Ama's, but the saved
      // round names user-a, and the server checks the saved round.
      round = 3;
      rounds = [truthOrDareRound(id: 'r3', roundNumber: 3)];
      await pumpTurn(tester, initiator: 'user-a');
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
    });

    testWidgets('the round after a saved one is the other partner\'s, '
        'whatever the order says (20270113100200)', (tester) async {
      // user-a started an old game: the old order gave round 2 to the
      // acceptor, user-b. By the new order round 3 would be user-b's
      // again; it is user-a's, as the server says.
      round = 3;
      rounds = [
        truthOrDareRound(
          id: 'r2',
          roundNumber: 2,
          activePartnerId: 'user-b',
          bothAnswered: true,
        ),
      ];
      await pumpTurn(tester, userId: 'user-b', initiator: 'user-a');
      expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsNothing);
    });

    testWidgets('a confirmed dare opened later shows no moment', (
      tester,
    ) async {
      round = 4;
      rounds = [myDare(number: 3, confirmed: true)];
      await pumpTurn(tester);
      expect(find.byKey(const Key('tod-dare-confirmed')), findsNothing);
      expect(find.text('Ama is choosing…'), findsOneWidget);
    });

    testWidgets('the last dare confirmed ends on the end screen', (
      tester,
    ) async {
      totalRounds = 5;
      round = 5;
      rounds = [myDare(number: 5)];
      await pumpTurn(tester);
      expect(find.text('Waiting for Ama to confirm'), findsOneWidget);

      status = 'completed';
      rounds = [myDare(number: 5, confirmed: true)];
      live.add(null);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(find.text('You did the dare'), findsOneWidget);
    });
  });

  group('opening the game reads it again', () {
    // The server's game, which moves on while the player is away: round 3
    // of a game user-a started, so user-b ("Ama", who accepted) is up,
    // unless a test moves it on.
    late int round;
    late String initiator;
    late List<TruthOrDareRound> rounds;
    late int sessionReads;
    late int roundsReads;
    late bool readsFail;
    // A read held until the test lets it land; null: answered at once.
    Completer<void>? holdSession;
    late StreamController<void> live;
    // The channel's subscription has been acknowledged.
    late bool subscribed;

    setUp(() {
      round = 3;
      initiator = 'user-a';
      rounds = const [];
      sessionReads = 0;
      roundsReads = 0;
      readsFail = false;
      holdSession = null;
      live = StreamController<void>.broadcast();
      subscribed = false;
    });
    tearDown(() => live.close());

    /// A page with a way into the game, in one app run: the game can be
    /// opened, left and opened again in the same container.
    Future<void> pumpOpener(WidgetTester tester) async {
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
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [
            ...roundOverrides(calls, repository: repository),
            truthOrDareSessionProvider.overrideWith((_, __) async {
              sessionReads++;
              // The channel's subscription is a round trip: as on a phone,
              // its acknowledgement arrives once the screen has asked for
              // its read (the gate asks after its first frame), while that
              // read is out.
              if (!subscribed) {
                subscribed = true;
                live.add(null);
              }
              final hold = holdSession;
              if (hold != null) await hold.future;
              if (readsFail) throw Exception('offline');
              return truthOrDareSession(
                initiatorId: initiator,
                currentRound: round,
              );
            }),
            truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
              roundsReads++;
              if (readsFail) throw Exception('offline');
              return rounds;
            }),
            // As production, and not dropped when the screen goes: one emit
            // when the channel subscribes (sent with the first read, above),
            // then one per change, none of which reaches a screen that is
            // not there.
            gameSessionLiveProvider.overrideWith((_, __) => live.stream),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('open the game'));
      await tester.pumpAndSettle();
    }

    Future<void> leave(WidgetTester tester) async {
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('open the game'), findsOneWidget);
    }

    /// The router's own loading screen: the waiting mark alone.
    final loading = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_LoadingScreen',
    );

    testWidgets('left and opened again in the same app run, the game shows '
        'where it stands now', (tester) async {
      await pumpOpener(tester);
      await open(tester);
      expect(find.text('Ama is choosing…'), findsOneWidget);
      final sessionReadsFirstVisit = sessionReads;
      final roundsReadsFirstVisit = roundsReads;

      // Away, the partner plays round 3 and moves on: it is round 4, this
      // player's turn. The change arrives while nobody is listening.
      await leave(tester);
      round = 4;
      live.add(null);
      await tester.pumpAndSettle();

      await open(tester);
      expect(sessionReads, greaterThan(sessionReadsFirstVisit));
      expect(roundsReads, greaterThan(roundsReadsFirstVisit));
      expect(find.text('Choose an envelope'), findsOneWidget);
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      expect(find.text('Ama is choosing…'), findsNothing);
    });

    testWidgets('while it is read again, the loading screen is drawn, not '
        'the last visit\'s screen', (tester) async {
      await pumpOpener(tester);
      await open(tester);
      expect(find.text('Ama is choosing…'), findsOneWidget);
      // The control: the loading screen is not what a settled game shows.
      expect(loading, findsNothing);
      await leave(tester);
      round = 4;

      final hold = Completer<void>();
      holdSession = hold;
      await tester.tap(find.text('open the game'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(loading, findsOneWidget);
      expect(find.byType(TruthOrDareWaitingMark), findsOneWidget);
      expect(find.text('Ama is choosing…'), findsNothing);
      expect(find.text('Choose an envelope'), findsNothing);

      hold.complete();
      await tester.pumpAndSettle();
      expect(loading, findsNothing);
      expect(find.text('Choose an envelope'), findsOneWidget);
    });

    testWidgets('a refresh that fails once the game is on screen keeps the '
        'truth and what was typed', (tester) async {
      // Round 3 of user-b's game: user-a's truth, open.
      initiator = 'user-b';
      rounds = [truthOrDareRound()];
      await pumpOpener(tester);
      await open(tester);
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();

      // The partner does something; reading the game again fails.
      readsFail = true;
      final readsBefore = sessionReads;
      live.add(null);
      await tester.pumpAndSettle();
      expect(sessionReads, greaterThan(readsBefore));

      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        answer,
      );
      // The router's error sentence, shown for a first read that fails
      // (below), is not what this player meets.
      expect(find.text('Something went wrong.'), findsNothing);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a first read that fails shows the error, with Try again', (
      tester,
    ) async {
      readsFail = true;
      await pumpOpener(tester);
      await open(tester);
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      // Try again reads it once more, and the game is there.
      readsFail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Ama is choosing…'), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
    });

    testWidgets('opened again, a read that fails is the error, not the last '
        'visit\'s game', (tester) async {
      await pumpOpener(tester);
      await open(tester);
      expect(find.text('Ama is choosing…'), findsOneWidget);
      await leave(tester);

      readsFail = true;
      await open(tester);
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Ama is choosing…'), findsNothing);
    });
  });

  testWidgets('opened with nothing behind it, the header\'s back opens home '
      'and Back to games opens the hub', (tester) async {
    // An expired session: the router's own screen, with the header and
    // Back to games.
    Future<GoRouter> openAlone() async {
      useSurface(tester, phone);
      final router = await pumpGameAlone(
        tester,
        // The app's route for the session router; the only route it has.
        game: GoRoute(
          path: RouteNames.truthOrDareSessionRouter,
          name: 'truthOrDareSessionRouter',
          builder:
              (context, state) =>
                  const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        ),
        location: RouteNames.truthOrDareSessionRouter,
        prefs: await testPrefs(),
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(status: 'abandoned'),
          ),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('Session expired'), findsOneWidget);
      expect(routerPages(router), 1);
      return router;
    }

    await openAlone();
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(TruthOrDareSessionRouterScreen), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final router = await openAlone();
    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.byType(TruthOrDareSessionRouterScreen), findsNothing);
    expect(find.text(aloneHub), findsOneWidget);
    expect(routerPages(router), 1);
  });
}
