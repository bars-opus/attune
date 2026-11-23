import 'dart:async';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_session_status.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';

GameCardState card({
  required String status,
  String? currentTurnUserId,
  int? currentRound,
  int? totalRounds,
  bool? viewerAnswered,
  bool? partnerAnswered,
}) {
  return GameCardState(
    gameType: 'this_or_that',
    status: status,
    currentTurnUserId: currentTurnUserId,
    winnerUserId: null,
    currentRound: currentRound,
    totalRounds: totalRounds,
    viewerAnswered: viewerAnswered,
    partnerAnswered: partnerAnswered,
  );
}

GameLandingState map(GameCardState c, {bool viewerStarted = true}) {
  return landingStateFromCard(
    card: c,
    sessionId: 's1',
    viewerId: 'me',
    viewerStarted: viewerStarted,
    partnerName: 'Ama',
  );
}

void expectState(GameLandingState state, GameLandingStatus status) {
  expect(state.status, status);
  expect(state.sessionId, 's1');
  expect(state.partnerName, 'Ama');
}

void main() {
  group('landingStateFromCard', () {
    test('an invitation you sent is waiting on your partner', () {
      expectState(
        map(card(status: 'invited'), viewerStarted: true),
        GameLandingStatus.waiting,
      );
    });

    test('an invitation your partner sent is yours to join', () {
      expectState(
        map(card(status: 'invited'), viewerStarted: false),
        GameLandingStatus.invited,
      );
    });

    test('a turn that is yours is your turn', () {
      expectState(
        map(card(status: 'active', currentTurnUserId: 'me')),
        GameLandingStatus.yourTurn,
      );
    });

    test("a turn that is your partner's is waiting", () {
      expectState(
        map(card(status: 'active', currentTurnUserId: 'partner')),
        GameLandingStatus.waiting,
      );
    });

    test('with no turn, having answered before your partner is waiting', () {
      expectState(
        map(
          card(status: 'active', viewerAnswered: true, partnerAnswered: false),
        ),
        GameLandingStatus.waiting,
      );
    });

    test('with no turn, a round you have not answered is your turn', () {
      expectState(
        map(
          card(status: 'active', viewerAnswered: false, partnerAnswered: true),
        ),
        GameLandingStatus.yourTurn,
      );
    });

    test('a completed game is finished', () {
      expectState(map(card(status: 'completed')), GameLandingStatus.finished);
    });

    test('any other status is a fresh start', () {
      expectState(map(card(status: 'abandoned')), GameLandingStatus.fresh);
    });

    test('unknown answers still let the player in', () {
      // The round-state read can fail; a wrong "waiting" would lock the game shut.
      final state = landingStateFromCard(
        card: card(status: 'active'),
        sessionId: 's1',
        viewerId: 'me',
        viewerStarted: true,
      );
      expect(state.status, GameLandingStatus.yourTurn);

      // Only the partner's answer unknown: still not certain they owe a move.
      expect(
        map(card(status: 'active', viewerAnswered: true)).status,
        GameLandingStatus.yourTurn,
      );
    });

    test('round zero is not shown as a round', () {
      expect(
        map(card(status: 'active', currentRound: 0, totalRounds: 10)).caption,
        isNull,
      );
      expect(
        map(card(status: 'active', currentRound: 3, totalRounds: 10)).caption,
        'Round 3 of 10',
      );
    });

    test('nobody is locked out before either has answered', () {
      // Waiting only when the viewer HAS answered and the partner has not.
      // Without the viewer's half, both players would wait at the start of
      // every round and neither could move.
      for (final pair in const [(false, false), (null, false), (true, true)]) {
        expect(
          map(
            card(
              status: 'active',
              viewerAnswered: pair.$1,
              partnerAnswered: pair.$2,
            ),
          ).status,
          GameLandingStatus.yourTurn,
          reason: 'viewerAnswered ${pair.$1}, partnerAnswered ${pair.$2}',
        );
      }
    });
  });

  group('watchSessionLanding', () {
    late StreamController<GameCardState?> cards;
    late GameLandingState seen;

    Future<void> pumpLanding(WidgetTester tester) async {
      useSurface(tester, phone);
      cards = StreamController<GameCardState?>();
      addTearDown(cards.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('me'),
            gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
            gameCardProvider.overrideWith((ref, id) => cards.stream),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              seen = watchSessionLanding(
                ref,
                sessionId: 's1',
                initiatorId: 'me',
              );
              return const SizedBox();
            },
          ),
        ),
      );
      // The control for every test here: a card still on its way is loading.
      expect(seen.status, GameLandingStatus.loading);
      expect(seen.sessionId, 's1');
    }

    testWidgets('is loading until the card arrives', (tester) async {
      await pumpLanding(tester);

      cards.add(card(status: 'invited'));
      await tester.pump();

      // The viewer is the initiator, so their own invitation waits on Ama.
      expect(seen.status, GameLandingStatus.waiting);
      expect(seen.sessionId, 's1');
      expect(seen.partnerName, 'Ama');
    });

    testWidgets('a session with no row still lets the player in', (
      tester,
    ) async {
      await pumpLanding(tester);

      cards.add(null);
      await tester.pump();

      // Not a dead button: the game's own screen handles a missing session.
      expect(seen.status, GameLandingStatus.yourTurn);
      expect(seen.sessionId, 's1');
      expect(seen.partnerName, 'Ama');
    });

    group('a card that never arrives', () {
      // Offline, the card's stream reports nothing at all: no value and no
      // error. A disabled Play forever would shut the player out.
      testWidgets('lets the player in once the wait is over', (tester) async {
        await pumpLanding(tester);
        expect(sessionCardPatience, const Duration(seconds: 6));

        await tester.pump(const Duration(seconds: 5));
        expect(seen.status, GameLandingStatus.loading);
        expect(seen.sessionId, 's1');

        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(seen.status, GameLandingStatus.yourTurn);
        expect(seen.sessionId, 's1');
        expect(seen.partnerName, 'Ama');
      });

      testWidgets('a card in time is the state, and nothing flips later', (
        tester,
      ) async {
        // The control for the test above: the wait only stands in for a
        // card that has not come.
        await pumpLanding(tester);

        await tester.pump(const Duration(seconds: 2));
        cards.add(card(status: 'invited'));
        // The card, then the frame that draws it.
        await tester.pump();
        await tester.pump();
        expect(seen.status, GameLandingStatus.waiting);

        await tester.pump(const Duration(seconds: 10));
        await tester.pump();
        expect(seen.status, GameLandingStatus.waiting);
        expect(seen.sessionId, 's1');
      });

      testWidgets('a card that comes after the wait replaces it at once', (
        tester,
      ) async {
        await pumpLanding(tester);

        await tester.pump(const Duration(seconds: 7));
        await tester.pump();
        expect(seen.status, GameLandingStatus.yourTurn);

        await tester.pump(const Duration(seconds: 1));
        cards.add(card(status: 'invited'));
        // The card, then the frame that draws it.
        await tester.pump();
        await tester.pump();
        expect(seen.status, GameLandingStatus.waiting);
        expect(seen.sessionId, 's1');
      });

      testWidgets('a signed-out viewer stays loading', (tester) async {
        useSurface(tester, phone);
        cards = StreamController<GameCardState?>();
        addTearDown(cards.close);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserIdProvider.overrideWithValue(null),
              gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
              gameCardProvider.overrideWith((ref, id) => cards.stream),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                seen = watchSessionLanding(
                  ref,
                  sessionId: 's1',
                  initiatorId: 'me',
                );
                return const SizedBox();
              },
            ),
          ),
        );

        await tester.pump(const Duration(seconds: 10));
        await tester.pump();
        // The control is "lets the player in once the wait is over".
        expect(seen.status, GameLandingStatus.loading);
      });
    });

    testWidgets('a card that fails to load still lets the player in', (
      tester,
    ) async {
      await pumpLanding(tester);

      cards.addError(Exception('offline'));
      await tester.pump();

      expect(seen.status, GameLandingStatus.yourTurn);
      expect(seen.sessionId, 's1');
      expect(seen.partnerName, 'Ama');
    });
  });
}
