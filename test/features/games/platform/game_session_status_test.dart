import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_session_status.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';
import 'support/whose_move_rows.dart';
import '../support/en.dart';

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
      // Nobody is named, so nothing may say it is the viewer's turn.
      expect(state.moveKnown, isFalse);

      // Only the partner's answer unknown: still not certain they owe a move.
      final half = map(card(status: 'active', viewerAnswered: true));
      expect(half.status, GameLandingStatus.yourTurn);
      expect(half.moveKnown, isFalse);
    });

    test('round zero is not shown as a round', () {
      expect(
        map(card(status: 'active', currentRound: 0, totalRounds: 10)).captionFor(en),
        isNull,
      );
      expect(
        map(card(status: 'active', currentRound: 3, totalRounds: 10)).captionFor(en),
        'Round 3 of 10',
      );
    });

    test('nobody is locked out before either has answered', () {
      // Waiting only when the viewer HAS answered and the partner has not.
      // Without the viewer's half, both players would wait at the start of
      // every round and neither could move.
      for (final pair in const [(false, false), (null, false), (true, true)]) {
        final state = map(
          card(
            status: 'active',
            viewerAnswered: pair.$1,
            partnerAnswered: pair.$2,
          ),
        );
        expect(
          state.status,
          GameLandingStatus.yourTurn,
          reason: 'viewerAnswered ${pair.$1}, partnerAnswered ${pair.$2}',
        );
        // Only (false, false) names the viewer: neither has done their part.
        expect(
          state.moveKnown,
          pair == (false, false),
          reason: 'viewerAnswered ${pair.$1}, partnerAnswered ${pair.$2}',
        );
      }
    });
  });

  group('whose move, as the server says it', () {
    GameCardState cardOf(WhoseMoveRow row) => GameCardState(
      gameType: row.gameType,
      status: row.sessionStatus,
      currentTurnUserId: null,
      winnerUserId: null,
      currentRound: 2,
      totalRounds: 10,
      viewerAnswered: row.viewer,
      partnerAnswered: row.partner,
    );

    GameLandingState mapRow(WhoseMoveRow row) => map(cardOf(row));

    test('the fixture has a row for every block of the contract file that '
        'answers a member', () {
      final ids = [
        for (final line in File(whoseMoveContractFile).readAsLinesSync())
          if (line.startsWith('-- BLOCK ')) line.substring(9).trim(),
      ];
      expect(ids, isNotEmpty);
      // Every block the fixture leaves out is a block of the file.
      for (final id in whoseMoveBlocksWithNoMemberRow) {
        expect(ids, contains(id), reason: id);
      }
      final answering = [
        for (final id in ids)
          if (!whoseMoveBlocksWithNoMemberRow.contains(id)) id,
      ];
      expect(answering, isNotEmpty);
      // In the file's order, each block once.
      final inFixture = <String>[];
      for (final row in whoseMoveRows) {
        if (inFixture.isEmpty || inFixture.last != row.block) {
          inFixture.add(row.block);
        }
      }
      expect(inFixture, answering);
      // Both partners' rows: at least two entries a block.
      for (final id in answering) {
        expect(
          whoseMoveRows.where((r) => r.block == id).length,
          greaterThanOrEqualTo(2),
          reason: id,
        );
      }
    });

    test('what the app makes of each row the server can answer', () {
      expect(whoseMoveRows, isNotEmpty);
      for (final row in whoseMoveRows) {
        final state = mapRow(row);
        final why = '${row.block} ${row.gameType} ${row.sessionStatus} '
            '(${row.viewer}, ${row.partner})';
        expect(state.status, row.status, reason: why);
        expect(state.moveKnown, row.moveKnown, reason: why);
        expect(state.sessionId, 's1', reason: why);
        expect(state.partnerName, 'Ama', reason: why);
      }
    });

    test('a waiting status is given only on (true, false)', () {
      expect(whoseMoveRows, isNotEmpty);
      // The positive control: the fixture holds rows that wait.
      expect(
        whoseMoveRows.where((r) => r.status == GameLandingStatus.waiting),
        isNotEmpty,
      );
      for (final row in whoseMoveRows) {
        final waits = mapRow(row).status == GameLandingStatus.waiting;
        expect(
          waits,
          row.sessionStatus == 'active' &&
              row.viewer == true &&
              row.partner == false,
          reason: '${row.block} (${row.viewer}, ${row.partner})',
        );
      }
      // Every pair the server could send, nulls included, in every game.
      const flags = [null, false, true];
      const games = [
        'this_or_that',
        'truth_or_dare',
        '36_questions',
        'word_hunt',
        'snakes_and_ladders',
        'mirror',
      ];
      for (final game in games) {
        for (final viewer in flags) {
          for (final partner in flags) {
            final state = map(
              GameCardState(
                gameType: game,
                status: 'active',
                currentTurnUserId: null,
                winnerUserId: null,
                currentRound: 1,
                totalRounds: 10,
                viewerAnswered: viewer,
                partnerAnswered: partner,
              ),
            );
            expect(
              state.status == GameLandingStatus.waiting,
              viewer == true && partner == false,
              reason: '$game ($viewer, $partner)',
            );
          }
        }
      }
    });

    test('where the server names nobody, the player is still let in', () {
      // A missing flag, both missing (no row or a failed read: the card
      // carries no flags), and (true, true).
      const nobody = [(null, null), (true, null), (null, true), (false, null),
        (null, false), (true, true)];
      for (final pair in nobody) {
        final state = map(
          card(
            status: 'active',
            currentRound: 2,
            totalRounds: 10,
            viewerAnswered: pair.$1,
            partnerAnswered: pair.$2,
          ),
        );
        expect(state.status, GameLandingStatus.yourTurn, reason: '$pair');
        expect(state.moveKnown, isFalse, reason: '$pair');
        expect(state.sessionId, 's1', reason: '$pair');
        // Not shut: the button can be pressed, and says Open game.
        final action = landingAction(state, en);
        expect(action.enabled, isTrue, reason: '$pair');
        expect(action.label, 'Open game', reason: '$pair');
      }
      // The control: a row that names the viewer says Your turn.
      final named = map(
        card(status: 'active', viewerAnswered: false, partnerAnswered: true),
      );
      expect(named.moveKnown, isTrue);
      expect(landingAction(named, en).label, 'Your turn');
    });

    test("This or That's (false, false) is read as every game's: your turn", () {
      final games = {
        for (final row in whoseMoveRows)
          if (row.viewer == false && row.partner == false) row.gameType,
      };
      // This or That's and 36 Questions' among them.
      expect(games, containsAll(['this_or_that', '36_questions']));
      for (final game in ['this_or_that', '36_questions', 'word_hunt']) {
        final state = map(
          GameCardState(
            gameType: game,
            status: 'active',
            currentTurnUserId: null,
            winnerUserId: null,
            currentRound: 1,
            totalRounds: 10,
            viewerAnswered: false,
            partnerAnswered: false,
          ),
        );
        expect(state.status, GameLandingStatus.yourTurn, reason: game);
        expect(state.moveKnown, isTrue, reason: game);
        expect(landingAction(state, en).label, 'Your turn', reason: game);
      }
    });

    test('a session that names a turn, an invitation and a finished game are '
        'as before', () {
      final cases = {
        'my turn': (
          map(card(status: 'active', currentTurnUserId: 'me')),
          GameLandingStatus.yourTurn,
        ),
        "the partner's turn": (
          map(card(status: 'active', currentTurnUserId: 'partner')),
          GameLandingStatus.waiting,
        ),
        // A turn named by the session outranks flags that name nobody.
        'my turn, flags that name nobody': (
          map(
            card(
              status: 'active',
              currentTurnUserId: 'me',
              viewerAnswered: true,
              partnerAnswered: true,
            ),
          ),
          GameLandingStatus.yourTurn,
        ),
        'my invitation': (
          map(card(status: 'invited'), viewerStarted: true),
          GameLandingStatus.waiting,
        ),
        "the partner's invitation": (
          map(card(status: 'invited'), viewerStarted: false),
          GameLandingStatus.invited,
        ),
        'finished': (
          map(card(status: 'completed')),
          GameLandingStatus.finished,
        ),
      };
      for (final MapEntry(key: name, value: (state, status)) in cases.entries) {
        expect(state.status, status, reason: name);
        expect(state.moveKnown, isTrue, reason: name);
      }
    });

    test('a game of one round has no round caption', () {
      expect(
        map(card(status: 'active', currentRound: 1, totalRounds: 1)).captionFor(en),
        isNull,
      );
      // The control.
      expect(
        map(card(status: 'active', currentRound: 3, totalRounds: 10)).captionFor(en),
        'Round 3 of 10',
      );
      expect(
        map(card(status: 'active', currentRound: 1, totalRounds: 2)).captionFor(en),
        'Round 1 of 2',
      );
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
      expect(seen.moveKnown, isFalse);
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
        expect(seen.moveKnown, isFalse);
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
      expect(seen.moveKnown, isFalse);
      expect(seen.sessionId, 's1');
      expect(seen.partnerName, 'Ama');
    });

    testWidgets('a card that fails with nothing before it ends the wait at '
        'once, and names nobody', (tester) async {
      await pumpLanding(tester);

      // Well inside the wait: only the error can end it.
      await tester.pump(const Duration(milliseconds: 100));
      expect(seen.status, GameLandingStatus.loading);
      cards.addError(Exception('offline'));
      // The error, then the frame that draws it: still well inside the wait.
      await tester.pump();
      await tester.pump();

      expect(seen.status, GameLandingStatus.yourTurn);
      expect(seen.moveKnown, isFalse);
      expect(landingAction(seen, en).label, 'Open game');
      expect(landingAction(seen, en).enabled, isTrue);
    });
  });
}
