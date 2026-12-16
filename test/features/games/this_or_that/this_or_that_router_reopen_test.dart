import 'dart:async';

import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// The session router opened, left and opened again in one app run: the
/// session and its rounds are kept for the app run, and the live update
/// reaches only a screen that is there.
void main() {
  setUpAll(loadGameTestFonts);

  // The server's game, which moves on while the player is away: user-a has
  // invited Ama, until a test has Ama accept and answer the one round.
  late String status;
  late int sessionReads;
  late int roundsReads;
  Completer<void>? holdSession;
  late StreamController<void> live;

  setUp(() {
    status = 'invited';
    sessionReads = 0;
    roundsReads = 0;
    holdSession = null;
    live = StreamController<void>.broadcast();
  });
  tearDown(() => live.close());

  final answered = GameRound(
    id: 'r1',
    sessionId: 's1',
    roundNumber: 1,
    answerA: 'a',
    answerB: 'b',
    bothAnswered: true,
    questionText: 'Sunrise or sunset?',
    optionA: 'Sunrise',
    optionB: 'Sunset',
  );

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
                                (_) => const ThisOrThatSessionRouterScreen(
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
          thisOrThatRepositoryProvider.overrideWithValue(
            MockThisOrThatRepository(),
          ),
          currentUserIdProvider.overrideWithValue('user-a'),
          sessionProvider.overrideWith((_, __) async {
            sessionReads++;
            final hold = holdSession;
            if (hold != null) await hold.future;
            return thisOrThatSession(
              status: status,
              totalRounds: 1,
              currentRound: 1,
            );
          }),
          sessionRoundsProvider.overrideWith((_, __) async {
            roundsReads++;
            return [answered];
          }),
          // Both locked in, and the reveal not watched yet.
          thisOrThatPlayStateProvider.overrideWith(
            (_, __) async => const ThisOrThatPlayState(
              myAnsweredCount: 1,
              partnerAnsweredCount: 1,
            ),
          ),
          partnerNameProvider.overrideWith((_) async => 'Ama'),
          relationshipMembersProvider.overrideWith(
            (_, __) async => (userA: 'user-a', userB: 'user-b'),
          ),
          // As production, and not dropped when the screen goes: one emit
          // when the channel subscribes, then one per change.
          gameSessionLiveProvider.overrideWith((_, __) async* {
            yield null;
            yield* live.stream;
          }),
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

  testWidgets('left and opened again in the same app run, the game shows '
      'where it stands now', (tester) async {
    await pumpOpener(tester);
    await open(tester);
    expect(find.text('Ama has the next move'), findsOneWidget);
    expect(find.text('Cancel invitation'), findsOneWidget);
    final sessionReadsFirstVisit = sessionReads;

    // Away, Ama accepts and both lock their answers in. The change arrives
    // while nobody is listening.
    await leave(tester);
    status = 'completed';
    live.add(null);
    await tester.pumpAndSettle();

    await open(tester);
    expect(sessionReads, greaterThan(sessionReadsFirstVisit));
    expect(roundsReads, greaterThan(0));
    expect(find.byType(RevealScreen), findsOneWidget);
    expect(find.text('See our result'), findsOneWidget);
    // Not the invitation the game no longer is, with a Cancel that would
    // end the game Ama just accepted.
    expect(find.text('Ama has the next move'), findsNothing);
    expect(find.text('Cancel invitation'), findsNothing);
  });

  testWidgets('while it is read again, the loading screen is drawn, not the '
      'last visit\'s screen', (tester) async {
    await pumpOpener(tester);
    await open(tester);
    expect(find.text('Ama has the next move'), findsOneWidget);
    // The control: the loading screen is not what a settled game shows.
    expect(find.text('Setting the cards'), findsNothing);
    await leave(tester);
    status = 'completed';

    final hold = Completer<void>();
    holdSession = hold;
    await tester.tap(find.text('open the game'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Setting the cards'), findsOneWidget);
    expect(find.text('Ama has the next move'), findsNothing);
    expect(find.text('Cancel invitation'), findsNothing);

    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text('Setting the cards'), findsNothing);
    expect(find.text('See our result'), findsOneWidget);
  });
}
