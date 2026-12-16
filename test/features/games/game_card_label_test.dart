import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';

import 'package:flutter_test/flutter_test.dart';

import 'platform/support/whose_move_rows.dart';

GameCardState _state({
  String status = 'active',
  String? turn,
  String? winner,
  int? round,
  int? total,
  bool? viewerAnswered,
  bool? partnerAnswered,
}) {
  return GameCardState(
    gameType: 'mirror',
    status: status,
    currentTurnUserId: turn,
    winnerUserId: winner,
    currentRound: round,
    totalRounds: total,
    viewerAnswered: viewerAnswered,
    partnerAnswered: partnerAnswered,
  );
}

void main() {
  const me = 'user-me';
  const them = 'user-them';

  group('gameCardLabel', () {
    test('an invite reads differently to each side', () {
      // The single most important property: one row, two readings. The
      // sender is waiting; the recipient is being asked to play. Getting
      // this backwards would tell the wrong person to take a turn.
      expect(
        gameCardLabel(
          state: _state(status: 'invited'),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        'Waiting for Ama',
      );
      expect(
        gameCardLabel(
          state: _state(status: 'invited'),
          viewerId: them,
          viewerIsSender: false,
        ),
        "Let's play!",
      );
    });

    test('an active turn reads from the viewer, not the sender', () {
      // viewerIsSender is deliberately the SAME in both calls: whose turn
      // it is must come from current_turn_user_id, never from who started
      // the game. A sender who moved first would otherwise permanently
      // read "Your move".
      expect(
        gameCardLabel(
          state: _state(turn: me),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Your move',
      );
      expect(
        gameCardLabel(
          state: _state(turn: them),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        "Ama's move",
      );
    });

    test('without a name it stays readable, never blank', () {
      // The name can be absent: still loading, or a profile with none.
      // A label with a hole in it ("Waiting for ") is worse than a
      // formal one, so the default has to read as a sentence.
      expect(
        gameCardLabel(
          state: _state(status: 'invited'),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Waiting for your partner',
      );
      expect(
        gameCardLabel(
          state: _state(turn: them),
          viewerId: me,
          viewerIsSender: true,
        ),
        "your partner's move",
      );
    });

    test('a win reads as a win only for the winner', () {
      expect(
        gameCardLabel(
          state: _state(status: 'completed', winner: me),
          viewerId: me,
          viewerIsSender: false,
        ),
        'You won!',
      );
      expect(
        gameCardLabel(
          state: _state(status: 'completed', winner: them),
          viewerId: me,
          viewerIsSender: false,
        ),
        'You lost',
      );
    });

    test('a completed game with no winner is finished, not lost', () {
      // 36 Questions and the session games simply end -- nobody wins. A
      // null winner must not read as a loss to both partners.
      expect(
        gameCardLabel(
          state: _state(status: 'completed'),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Finished',
      );
    });

    test('a turnless active game shows progress instead of a turn', () {
      // Games where both partners answer each round carry no
      // current_turn_user_id. "Their move" would be wrong for both.
      expect(
        gameCardLabel(
          state: _state(round: 3, total: 9),
          viewerId: me,
          viewerIsSender: false,
        ),
        'Round 3 of 9',
      );
    });

    test('a turnless game with no round data still says something', () {
      expect(
        gameCardLabel(state: _state(), viewerId: me, viewerIsSender: false),
        // "Tap to play", not "In progress": current_round defaults to 0
        // and the session games never update it, so this branch is what a
        // card falls back to -- and it should invite the next move rather
        // than describe a state.
        'Tap to play',
      );
    });

    test('an abandoned game reads as ended', () {
      expect(
        gameCardLabel(
          state: _state(status: 'abandoned'),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Ended',
      );
    });
  });

  group('a finished game with a winner', () {
    GameCardState finished(String gameType, String winner) => GameCardState(
      gameType: gameType,
      status: 'completed',
      currentTurnUserId: null,
      winnerUserId: winner,
      currentRound: null,
      totalRounds: null,
    );

    test('a finished chess card: You won!, You lost, or Draw', () {
      String label(String? winner) => gameCardLabel(
        state: GameCardState(
          gameType: 'chess',
          status: 'completed',
          currentTurnUserId: null,
          winnerUserId: winner,
          currentRound: null,
          totalRounds: null,
        ),
        viewerId: me,
        viewerIsSender: true,
        partnerName: 'Ama',
      );
      expect(label(me), 'You won!');
      expect(label(them), 'You lost');
      expect(label(null), 'Draw');
      expect(label(null), ChessStrings.cardDraw);
      // Pool's draw (the shot limit) reads the same way, in its own words.
      expect(
        gameCardLabel(
          state: const GameCardState(
            gameType: 'pool',
            status: 'completed',
            currentTurnUserId: null,
            winnerUserId: null,
            currentRound: null,
            totalRounds: null,
          ),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        PoolStrings.cardDraw,
      );
      // The control: another game with no winner is still Finished.
      expect(
        gameCardLabel(
          state: const GameCardState(
            gameType: 'word_hunt',
            status: 'completed',
            currentTurnUserId: null,
            winnerUserId: null,
            currentRound: null,
            totalRounds: null,
          ),

          viewerId: me,
          viewerIsSender: true,
        ),
        'Finished',
      );
    });

    test(
      'a finished Snakes and Ladders card says who reached 100, and never won or lost',
      () {
        final mine = gameCardLabel(
          state: finished('snakes_and_ladders', me),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        );
        final named = gameCardLabel(
          state: finished('snakes_and_ladders', them),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        );
        // The bubble's fallback when the name has not loaded.
        final unnamed = gameCardLabel(
          state: finished('snakes_and_ladders', them),
          viewerId: me,
          viewerIsSender: false,
        );

        expect(mine, 'You reached\u00A0100');
        expect(named, 'Ama reached\u00A0100');
        expect(unnamed, 'Your partner reached\u00A0100');
        // Word for word what the result's headline says.
        expect(mine, SnakesStrings.headlineMine);
        expect(named, SnakesStrings.headlineTheirs('Ama'));
        expect(unnamed, SnakesStrings.headlineTheirs(null));
        for (final label in [mine, named, unnamed]) {
          expect(label.toLowerCase(), isNot(contains('won')));
          expect(label.toLowerCase(), isNot(contains('lost')));
          expect(label.toLowerCase(), isNot(contains('beat')));
        }
      },
    );

    test('another game with a winner still reads as it did', () {
      expect(
        gameCardLabel(
          state: finished('paint_ball', me),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        'You won!',
      );
      expect(
        gameCardLabel(
          state: finished('paint_ball', them),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        'You lost',
      );
    });
  });

  group('session games, which have no turn order', () {
    // Mirror, Sliding Scale and Scenario have both partners answer the
    // SAME round independently, so current_turn_user_id is always null.
    // The card used to show only "Round 2 of 6" -- true, but it could not
    // tell you whether anything was waiting on you, which is the whole
    // reason a player had to sit on a blocking spinner instead.
    test('answered by the viewer reads as waiting', () {
      expect(
        gameCardLabel(
          state: _state(viewerAnswered: true, partnerAnswered: false),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        'Waiting for Ama',
      );
    });

    test('answered by the partner reads as your turn', () {
      expect(
        gameCardLabel(
          state: _state(viewerAnswered: false, partnerAnswered: true),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Your turn',
      );
    });

    test('the same round reads oppositely to each partner', () {
      // The property that matters: one round, two readings. If these ever
      // agree, one partner is being told to act when they already have.
      final mine = _state(viewerAnswered: true, partnerAnswered: false);
      final theirs = _state(viewerAnswered: false, partnerAnswered: true);

      expect(
        gameCardLabel(state: mine, viewerId: me, viewerIsSender: true),
        isNot(
          gameCardLabel(state: theirs, viewerId: them, viewerIsSender: false),
        ),
      );
    });

    test('neither answered falls back to the round count', () {
      expect(
        gameCardLabel(
          state: _state(
            viewerAnswered: false,
            partnerAnswered: false,
            round: 2,
            total: 6,
          ),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Round 2 of 6',
      );
    });

    test('unknown round state falls back rather than guessing', () {
      // The RPC can fail, and a card must not claim it is someone's turn
      // on no evidence.
      expect(
        gameCardLabel(
          state: _state(round: 3, total: 6),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Round 3 of 6',
      );
    });
  });

  group('whose move on the card', () {
    GameCardState cardOf({
      required String gameType,
      int? round,
      int? total,
      bool? viewerAnswered,
      bool? partnerAnswered,
    }) => GameCardState(
      gameType: gameType,
      status: 'active',
      currentTurnUserId: null,
      winnerUserId: null,
      currentRound: round,
      totalRounds: total,
      viewerAnswered: viewerAnswered,
      partnerAnswered: partnerAnswered,
    );

    test('a Word Hunt card in play does not say Round 1 of 1', () {
      // A hunt is one round: still hunting, or no row.
      for (final flags in const [(false, false), (null, null)]) {
        expect(
          gameCardLabel(
            state: cardOf(
              gameType: 'word_hunt',
              round: 1,
              total: 1,
              viewerAnswered: flags.$1,
              partnerAnswered: flags.$2,
            ),
            viewerId: me,
            viewerIsSender: true,
            partnerName: 'Ama',
          ),
          'Tap to play',
          reason: '$flags',
        );
      }
      // Finished, the partner still hunting.
      expect(
        gameCardLabel(
          state: cardOf(
            gameType: 'word_hunt',
            round: 1,
            total: 1,
            viewerAnswered: true,
            partnerAnswered: false,
          ),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        ),
        'Waiting for Ama',
      );
    });

    test('a card says Your turn only on (false, true), and Waiting only on '
        '(true, false)', () {
      expect(whoseMoveRows, isNotEmpty);
      final active = whoseMoveRows.where((r) => r.sessionStatus == 'active');
      expect(active, isNotEmpty);
      // Both readings are in the fixture.
      expect(active.where((r) => r.viewer == true && r.partner == false), isNotEmpty);
      expect(active.where((r) => r.viewer == false && r.partner == true), isNotEmpty);
      for (final row in active) {
        final label = gameCardLabel(
          state: cardOf(
            gameType: row.gameType,
            round: 2,
            total: 10,
            viewerAnswered: row.viewer,
            partnerAnswered: row.partner,
          ),
          viewerId: me,
          viewerIsSender: true,
          partnerName: 'Ama',
        );
        final why = '${row.block} (${row.viewer}, ${row.partner})';
        expect(
          label == 'Your turn',
          row.viewer == false && row.partner == true,
          reason: why,
        );
        expect(
          label == 'Waiting for Ama',
          row.viewer == true && row.partner == false,
          reason: why,
        );
      }
      // And for every pair, nulls included.
      const flags = [null, false, true];
      for (final viewer in flags) {
        for (final partner in flags) {
          final label = gameCardLabel(
            state: cardOf(
              gameType: 'this_or_that',
              round: 2,
              total: 10,
              viewerAnswered: viewer,
              partnerAnswered: partner,
            ),
            viewerId: me,
            viewerIsSender: true,
            partnerName: 'Ama',
          );
          expect(
            label,
            viewer == false && partner == true
                ? 'Your turn'
                : viewer == true && partner == false
                ? 'Waiting for Ama'
                : 'Round 2 of 10',
            reason: '($viewer, $partner)',
          );
        }
      }
    });

    test("another game's card with several rounds keeps its round label", () {
      expect(
        gameCardLabel(
          state: cardOf(
            gameType: 'this_or_that',
            round: 2,
            total: 10,
            viewerAnswered: false,
            partnerAnswered: false,
          ),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Round 2 of 10',
      );
      // Two rounds is several.
      expect(
        gameCardLabel(
          state: cardOf(gameType: 'this_or_that', round: 1, total: 2),
          viewerId: me,
          viewerIsSender: true,
        ),
        'Round 1 of 2',
      );
    });
  });

  group('This or That, all at once (2026-12-13)', () {
    GameCardState tot({
      String status = 'active',
      int? answered,
      int? partnerAnswered,
      bool? lockedIn,
      bool? revealUnseen,
    }) => GameCardState(
      gameType: 'this_or_that',
      status: status,
      currentTurnUserId: null,
      winnerUserId: null,
      currentRound: 1,
      totalRounds: 10,
      answeredCount: answered,
      partnerAnsweredCount: partnerAnswered,
      viewerLockedIn: lockedIn,
      revealUnseen: revealUnseen,
    );

    String label(GameCardState state) => gameCardLabel(
      state: state,
      viewerId: me,
      viewerIsSender: true,
      partnerName: 'Ama',
    );

    test('not locked in: your turn, with your count', () {
      expect(
        label(tot(answered: 4, partnerAnswered: 7, lockedIn: false)),
        'Your turn · 4 of 10',
      );
    });

    test('locked in: waiting for the partner, with no count of theirs '
        '(owner 2026-12-14)', () {
      expect(
        label(tot(answered: 10, partnerAnswered: 6, lockedIn: true)),
        'Waiting for Ama',
      );
    });

    test('finished and the reveal not watched: reveal ready', () {
      expect(
        label(tot(status: 'completed', revealUnseen: true)),
        'Reveal ready',
      );
    });

    test('finished and watched: finished', () {
      expect(label(tot(status: 'completed', revealUnseen: false)), 'Finished');
    });

    test('a play state that could not be read keeps the old labels', () {
      expect(label(tot()), 'Round 1 of 10');
      expect(label(tot(status: 'completed')), 'Finished');
    });
  });

  group('36 Questions, answer ahead (2026-12-13)', () {
    GameCardState card({int? unseen, String status = 'active'}) =>
        GameCardState(
          gameType: '36_questions',
          status: status,
          currentTurnUserId: null,
          winnerUserId: null,
          currentRound: 1,
          totalRounds: 12,
          viewerAnswered: true,
          partnerAnswered: false,
          unseenReveals: unseen,
        );

    String label(GameCardState state) => gameCardLabel(
      state: state,
      viewerId: me,
      viewerIsSender: true,
      partnerName: 'Ama',
    );

    test('answers to read come first', () {
      expect(label(card(unseen: 2)), '2 answers to read');
      expect(label(card(unseen: 1)), '1 answer to read');
      // An invited chapter is played through while still invited.
      expect(label(card(unseen: 1, status: 'invited')), '1 answer to read');
    });

    test('none to read, or not read: the usual label', () {
      expect(label(card(unseen: 0)), 'Waiting for Ama');
      expect(label(card()), 'Waiting for Ama');
    });
  });
}
