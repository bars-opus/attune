import 'dart:async';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/partner_watching_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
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

  /// The session router over round 3 of a game user-a started, so user-a
  /// is up; every read of the rounds answers [rounds].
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
            (_, __) async => truthOrDareSession(),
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
    expect(find.byType(TruthRevealScreen), findsOneWidget);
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
    expect(find.byType(TruthRevealScreen), findsOneWidget);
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
    expect(find.byType(PartnerWatchingScreen), findsOneWidget);
    expect(find.text('Ama is thinking.'), findsOneWidget);
    // The control: nothing moves it on by itself.
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(PartnerWatchingScreen), findsOneWidget);
    expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
    final readsBefore = roundsRead;

    // On the server, Ama answers: the round completes, and the channel says
    // something changed.
    answered = true;
    live.add(null);
    await tester.pumpAndSettle();

    expect(roundsRead, greaterThan(readsBefore));
    expect(find.byType(PartnerWatchingScreen), findsNothing);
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
    expect(find.byType(PartnerWatchingScreen), findsOneWidget);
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
      find.byType(PartnerWatchingScreen, skipOffstage: false),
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

  group('opening the game reads it again', () {
    // The server's game, which moves on while the player is away: round 3
    // of a game user-b started, so user-b ("Ama") is up, unless a test
    // moves it on.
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
      initiator = 'user-b';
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
      expect(find.text('Ama is up'), findsOneWidget);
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
      expect(find.text('Your turn'), findsOneWidget);
      expect(find.byType(CardFlipScreen), findsOneWidget);
      expect(find.text('Ama is up'), findsNothing);
    });

    testWidgets('while it is read again, the loading screen is drawn, not '
        'the last visit\'s screen', (tester) async {
      await pumpOpener(tester);
      await open(tester);
      expect(find.text('Ama is up'), findsOneWidget);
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
      expect(find.text('Ama is up'), findsNothing);
      expect(find.text('Your turn'), findsNothing);

      hold.complete();
      await tester.pumpAndSettle();
      expect(loading, findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('a refresh that fails once the game is on screen keeps the '
        'truth and what was typed', (tester) async {
      // Round 3 of user-a's game: user-a's truth, open.
      initiator = 'user-a';
      rounds = [truthOrDareRound()];
      await pumpOpener(tester);
      await open(tester);
      expect(find.byType(TruthRevealScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();

      // The partner does something; reading the game again fails.
      readsFail = true;
      final readsBefore = sessionReads;
      live.add(null);
      await tester.pumpAndSettle();
      expect(sessionReads, greaterThan(readsBefore));

      expect(find.byType(TruthRevealScreen), findsOneWidget);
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
      expect(find.text('Ama is up'), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
    });

    testWidgets('opened again, a read that fails is the error, not the last '
        'visit\'s game', (tester) async {
      await pumpOpener(tester);
      await open(tester);
      expect(find.text('Ama is up'), findsOneWidget);
      await leave(tester);

      readsFail = true;
      await open(tester);
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Ama is up'), findsNothing);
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
