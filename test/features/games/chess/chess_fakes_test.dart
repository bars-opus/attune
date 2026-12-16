import 'dart:async';

import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chess_fakes.dart';

/// The fake stands in for the server in every later chess task: where it
/// could differ from the SQL or the edge function in a way a screen would
/// pass on, it is pinned here (lesson 5).
void main() {
  /// The code [call] was refused with, or null when it was answered.
  Future<String?> refusal(Future<Object?> Function() call) async {
    try {
      await call();
      return null;
    } on ChessApiError catch (error) {
      return error.code;
    }
  }

  /// A game [ucis] into it, the viewer White.
  FakeChessGateway playing([List<String> ucis = const []]) =>
      FakeChessGateway(game: const ChessFacts().after(ucis));

  group('the fake\'s state has the server\'s keys', () {
    test('get_chess_state (Task 6\'s list)', () async {
      final fake = playing(['e2e4']);
      await fake.getState('s1');
      expect(fake.stateReplies.single.keys.toSet(), {
        'session_id',
        'relationship_id',
        'status',
        'abandon_reason',
        'initiator_id',
        'user_a',
        'user_b',
        'white_user_id',
        'black_user_id',
        'fen',
        'ply',
        'current_turn_user_id',
        'result',
        'result_reason',
        'winner_user_id',
        'draw_offered_by',
        'draw_offer_ply',
        'created_at',
        'started_at',
        'completed_at',
        'last_move_at',
        'moves',
      });
      final move = (fake.stateReplies.single['moves'] as List).single as Map;
      expect(move.keys.toSet(), {'ply', 'user_id', 'uci', 'san', 'fen_after'});
    });

    test('get_active_chess_session sends the same state', () async {
      final fake = playing();
      await fake.getActiveSession(chessRelationship);
      expect(
        fake.stateReplies.single.keys.toSet(),
        const ChessFacts().payload.keys.toSet(),
      );
    });

    test('the move reply (Task 7\'s list)', () async {
      final fake = playing();
      await fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4');
      expect(fake.moveReplies.single.keys.toSet(), {
        'ok',
        'existing',
        'ply',
        'uci',
        'san',
        'fen',
        'current_turn_user_id',
        'status',
        'result',
        'result_reason',
        'winner_user_id',
      });
    });

    test(
      'the state is read back by the app\'s parser, field by field',
      () async {
        final fake = playing(['e2e4', 'e7e5']);
        final session = await fake.getState('s1');
        expect(session.sessionId, 's1');
        expect(session.relationshipId, chessRelationship);
        expect(session.status, 'active');
        expect(session.initiatorId, chessMe);
        expect(session.userA, chessPartner);
        expect(session.userB, chessMe);
        expect(session.whiteId, chessMe);
        expect(session.blackId, chessPartner);
        expect(
          session.fen,
          'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2',
        );
        expect(session.ply, 2);
        expect(session.turnId, chessMe);
        expect(session.moves.map((m) => m.san), ['e4', 'e5']);
        expect(session.moves.map((m) => m.playerId), [chessMe, chessPartner]);
        expect(session.lastMoveAt, isNotNull);
        expect(session.lastMoveAt!.isUtc, isTrue);
      },
    );

    test('a move reply reads as the server\'s', () async {
      final fake = playing();
      final reply = await fake.sendMove(sessionId: 's1', ply: 0, uci: 'g1f3');
      expect(reply.existing, isFalse);
      expect(reply.ply, 1);
      expect(reply.uci, 'g1f3');
      expect(reply.san, 'Nf3');
      expect(
        reply.fen,
        'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq - 1 1',
      );
      expect(reply.turnId, chessPartner);
      expect(reply.status, 'active');
    });
  });

  group('the fake refuses what the server refuses', () {
    test('STALE_MOVE: a move from another ply', () async {
      final fake = playing(['e2e4', 'e7e5']);
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 0, uci: 'd2d4'),
        ),
        'STALE_MOVE',
      );
    });

    test('STALE_MOVE: another move at a ply already played', () async {
      final fake = playing(['e2e4']);
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 0, uci: 'd2d4'),
        ),
        'STALE_MOVE',
      );
    });

    test('the same move resent at its ply is answered existing', () async {
      final fake = playing();
      await fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4');
      final again = await fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4');
      expect(again.existing, isTrue);
      expect(again.ply, 1);
      expect(fake.game!.moves, hasLength(1));
    });

    test('NOT_YOUR_TURN', () async {
      final fake = playing(['e2e4']);
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 1, uci: 'd2d4'),
        ),
        'NOT_YOUR_TURN',
      );
    });

    test('ILLEGAL_MOVE, and a promotion piece on an ordinary move', () async {
      final fake = playing();
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e5'),
        ),
        'ILLEGAL_MOVE',
      );
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4q'),
        ),
        'ILLEGAL_MOVE',
      );
      expect(fake.game!.ply, 0);
    });

    test('INVALID_INPUT: not UCI', () async {
      final fake = playing();
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e9'),
        ),
        'INVALID_INPUT',
      );
    });

    test('GAME_OVER: a move, resign and an offer after the end', () async {
      final fake = playing(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 4, uci: 'e1f2'),
        ),
        'GAME_OVER',
      );
      expect(await refusal(() => fake.resign('s1')), 'GAME_OVER');
      expect(await refusal(() => fake.offerDraw('s1', ply: 4)), 'GAME_OVER');
      expect(
        await refusal(() => fake.answerDraw('s1', accept: true)),
        'GAME_OVER',
      );
    });

    test(
      'SESSION_EXPIRED: a lapsed game; the move ends it (review Phase 3 '
      'I1), and so does resign',
      () async {
        final fake = playing(['e2e4', 'e7e5']);
        fake.lapse();
        expect(
          await refusal(
            () => fake.sendMove(sessionId: 's1', ply: 2, uci: 'g1f3'),
          ),
          'SESSION_EXPIRED',
        );
        // The context only reads; the handler's chess_lapse_session ends it.
        expect(fake.game!.status, 'abandoned');
        expect(fake.game!.abandonReason, 'inactivity');
        expect(fake.game!.ply, 2);

        // With the lapse writer down the move leaves it; resign ends it.
        final down = playing(['e2e4', 'e7e5'])..lapseWriterDown = true;
        down.lapse();
        expect(
          await refusal(
            () => down.sendMove(sessionId: 's1', ply: 2, uci: 'g1f3'),
          ),
          'SESSION_EXPIRED',
        );
        expect(down.game!.status, 'active');
        expect(await refusal(() => down.resign('s1')), 'SESSION_EXPIRED');
        expect(down.game!.status, 'abandoned');
        expect(down.game!.abandonReason, 'inactivity');
      },
    );

    test('SESSION_EXPIRED: an invitation past 48 hours', () async {
      final fake = FakeChessGateway(game: const ChessFacts.invited());
      fake.lapse();
      expect(await refusal(() => fake.acceptSession('s1')), 'SESSION_EXPIRED');
      expect(fake.game!.status, 'abandoned');
      expect(fake.game!.abandonReason, 'invite_expired');
    });

    test('SESSION_EXPIRED: the couple has gone', () async {
      final fake = playing(['e2e4']);
      fake.endedRelationships.add(chessRelationship);
      fake.actAs(chessPartner);
      expect(
        await refusal(
          () => fake.sendMove(sessionId: 's1', ply: 1, uci: 'e7e5'),
        ),
        'SESSION_EXPIRED',
      );
    });

    test('RESIGN_INSTEAD: ending a game two half-moves in', () async {
      final fake = playing(['e2e4', 'e7e5']);
      expect(
        await refusal(() => fake.endSession('s1', whileStatus: 'active')),
        'RESIGN_INSTEAD',
      );
      expect(fake.game!.status, 'active');
    });

    test('ending before two half-moves ends it with no result', () async {
      final fake = playing(['e2e4']);
      await fake.endSession('s1', whileStatus: 'active');
      expect(fake.game!.status, 'abandoned');
      expect(fake.game!.abandonReason, 'user_initiated');
      expect(fake.game!.result, isNull);
      await fake.endSession('s1', whileStatus: 'active');
    });

    test(
      'STATE_CHANGED: ending in the wrong state, resigning too early',
      () async {
        final fake = playing();
        expect(
          await refusal(() => fake.endSession('s1', whileStatus: 'invited')),
          'STATE_CHANGED',
        );
        expect(await refusal(() => fake.resign('s1')), 'STATE_CHANGED');
      },
    );

    test('DRAW_OFFER_OPEN: offering over the partner\'s offer', () async {
      final fake = playing(['e2e4', 'e7e5']);
      fake.partnerOffersDraw();
      expect(
        await refusal(() => fake.offerDraw('s1', ply: 2)),
        'DRAW_OFFER_OPEN',
      );
    });

    test('DRAW_OFFER_TOO_SOON: again within two half-moves', () async {
      final fake = playing(['e2e4', 'e7e5']);
      await fake.offerDraw('s1', ply: 2);
      fake.partnerAnswersDraw(accept: false);
      expect(
        await refusal(() => fake.offerDraw('s1', ply: 2)),
        'DRAW_OFFER_TOO_SOON',
      );
      await fake.sendMove(sessionId: 's1', ply: 2, uci: 'g1f3');
      fake.partnerMoves('b8c6');
      await fake.offerDraw('s1', ply: 4);
      expect(fake.game!.drawOfferedBy, chessMe);
    });

    test(
      'STALE_MOVE: an offer on a position the partner has moved from',
      () async {
        final fake = playing(['e2e4']);
        fake.partnerMoves('e7e5');
        expect(await refusal(() => fake.offerDraw('s1', ply: 1)), 'STALE_MOVE');
      },
    );

    test('NO_DRAW_OFFER: none open, or my own', () async {
      final fake = playing(['e2e4', 'e7e5']);
      expect(
        await refusal(() => fake.answerDraw('s1', accept: true)),
        'NO_DRAW_OFFER',
      );
      await fake.offerDraw('s1', ply: 2);
      await fake.offerDraw('s1', ply: 2); // existing: still success
      expect(
        await refusal(() => fake.answerDraw('s1', accept: true)),
        'NO_DRAW_OFFER',
      );
    });

    test('FORBIDDEN, NOT_FOUND, UNAUTHORIZED', () async {
      final fake = playing();
      fake.actAs('stranger');
      expect(await refusal(() => fake.getState('s1')), 'FORBIDDEN');
      fake.actAs(chessMe);
      expect(await refusal(() => fake.getState('nope')), 'NOT_FOUND');
      fake.actAs(null);
      expect(await refusal(() => fake.getState('s1')), 'UNAUTHORIZED');
    });

    test('the inviter cannot accept their own invitation', () async {
      final fake = FakeChessGateway(
        game: const ChessFacts.invited(from: chessMe),
      );
      expect(await refusal(() => fake.acceptSession('s1')), 'FORBIDDEN');
    });
  });

  group('the fake ends games as the server does', () {
    test('fool\'s mate', () async {
      final fake = playing(['f2f3', 'e7e5', 'g2g4']);
      fake.actAs(chessPartner);
      final reply = await fake.sendMove(sessionId: 's1', ply: 3, uci: 'd8h4');
      expect(reply.san, 'Qh4#');
      expect(reply.status, 'completed');
      expect(reply.reason, ChessEndReason.checkmate);
      expect(reply.winnerId, chessPartner);
      expect(reply.turnId, isNull);
      expect(reply.isDraw, isFalse);
      expect(fake.game!.result, 'black');
    });

    test('the knights\' repetition ends it at ply 8', () {
      final ucis = [
        'g1f3', 'g8f6', 'f3g1', 'f6g8', //
        'g1f3', 'g8f6', 'f3g1', 'f6g8',
      ];
      final seven = const ChessFacts().after(ucis.sublist(0, 7));
      expect(seven.status, 'active');
      final eight = const ChessFacts().after(ucis);
      expect(eight.status, 'completed');
      expect(eight.result, 'draw');
      expect(eight.reason, 'repetition');
      expect(eight.winner, isNull);
    });

    test('the kings\' repetition ends it at ply 12 and not at 10', () {
      final ucis = [
        'e2e4', 'e7e5', 'e1e2', 'e8e7', 'e2e1', 'e7e8', //
        'e1e2', 'e8e7', 'e2e1', 'e7e8', 'e1e2', 'e8e7',
      ];
      final ten = const ChessFacts().after(ucis.sublist(0, 10));
      expect(ten.status, 'active');
      final twelve = const ChessFacts().after(ucis);
      expect(twelve.status, 'completed');
      expect(twelve.reason, 'repetition');
    });

    test('stalemate is a draw', () async {
      final fake = FakeChessGateway(
        game: const ChessFacts(fen: 'k7/8/2K5/8/8/8/8/1Q6 w - - 0 1'),
      );
      final reply = await fake.sendMove(sessionId: 's1', ply: 0, uci: 'b1b6');
      expect(reply.reason, ChessEndReason.stalemate);
      expect(reply.isDraw, isTrue);
      expect(reply.winnerId, isNull);
    });

    test('kings alone are a draw by material', () async {
      final fake = FakeChessGateway(
        game: const ChessFacts(fen: 'k7/8/8/8/8/8/1p6/K7 w - - 0 1'),
      );
      final reply = await fake.sendMove(sessionId: 's1', ply: 0, uci: 'a1b2');
      expect(reply.reason, ChessEndReason.insufficientMaterial);
      expect(reply.isDraw, isTrue);
    });

    test('150 half-moves is a draw; 149 is not', () async {
      final at149 = FakeChessGateway(
        game: const ChessFacts(fen: 'k7/8/8/8/8/8/8/K6R w - - 148 100'),
      );
      final quiet = await at149.sendMove(sessionId: 's1', ply: 0, uci: 'h1h2');
      expect(quiet.status, 'active');
      final at150 = FakeChessGateway(
        game: const ChessFacts(fen: 'k7/8/8/8/8/8/8/K6R w - - 149 100'),
      );
      final drawn = await at150.sendMove(sessionId: 's1', ply: 0, uci: 'h1h2');
      expect(drawn.reason, ChessEndReason.seventyFiveMoves);
      expect(drawn.isDraw, isTrue);
    });

    test('resigning: the partner wins with their colour', () async {
      final fake = playing(['e2e4', 'e7e5']);
      await fake.resign('s1');
      final session = await fake.getState('s1');
      expect(session.status, 'completed');
      expect(session.winnerId, chessPartner);
      expect(session.reason, ChessEndReason.resignation);
      expect(fake.game!.result, 'black');
      expect(session.turnId, isNull);
    });

    test('an accepted draw is a draw by agreement', () async {
      final fake = playing(['e2e4', 'e7e5']);
      fake.partnerOffersDraw();
      await fake.answerDraw('s1', accept: true);
      final session = await fake.getState('s1');
      expect(session.isDraw, isTrue);
      expect(session.reason, ChessEndReason.agreement);
      expect(session.winnerId, isNull);
    });

    test(
      'a move by the partner declines my offer; my own move keeps it',
      () async {
        final fake = playing(['e2e4', 'e7e5']);
        await fake.offerDraw('s1', ply: 2);
        await fake.sendMove(sessionId: 's1', ply: 2, uci: 'g1f3');
        expect(fake.game!.drawOfferedBy, chessMe);
        fake.partnerMoves('b8c6');
        expect(fake.game!.drawOfferedBy, isNull);
        expect(fake.game!.drawOfferPly, 2);
      },
    );
  });

  group('sessions', () {
    test(
      'whoever accepts is White; joining gives White the move',
      () async {
        final fake = FakeChessGateway(game: null);
        final id = await fake.createSession(
          relationshipId: chessRelationship,
          idempotencyKey: 'k1',
        );
        expect(id, 's2');
        expect(fake.game!.whiteId, chessPartner);
        expect(fake.game!.status, 'invited');
        expect(
          await fake.createSession(
            relationshipId: chessRelationship,
            idempotencyKey: 'k1',
          ),
          's2',
        );
        fake.partnerAccepts();
        expect(fake.game!.status, 'active');
        expect(fake.game!.currentTurn, chessPartner);
      },
    );

    test(
      'the next game\'s White is whoever accepts, not the last game\'s '
      'Black',
      () async {
        // I was White in s1; I invite again, so Ama (accepting) is White.
        final fake = playing(['e2e4', 'e7e5']);
        await fake.resign('s1');
        final id = await fake.createSession(
          relationshipId: chessRelationship,
          idempotencyKey: 'k2',
        );
        expect(fake.games[id]!.whiteId, chessPartner);
        // Ama inviting instead: I accept, so I am White again.
        final other = playing(['e2e4', 'e7e5']);
        await other.resign('s1');
        other.signedIn = chessPartner;
        final theirs = await other.createSession(
          relationshipId: chessRelationship,
          idempotencyKey: 'k3',
        );
        expect(other.games[theirs]!.whiteId, chessMe);
      },
    );

    test('the partner creating meanwhile is handed the open game', () async {
      final fake = FakeChessGateway(game: const ChessFacts.invited());
      expect(
        await fake.createSession(
          relationshipId: chessRelationship,
          idempotencyKey: 'mine',
        ),
        's1',
      );
    });

    test('getActiveSession sweeps a lapsed game and finds none', () async {
      final fake = playing(['e2e4']);
      fake.lapse();
      expect(await fake.getActiveSession(chessRelationship), isNull);
      expect(fake.game!.abandonReason, 'inactivity');
    });
  });

  group('the switches', () {
    test('failNext throws before the server acts', () async {
      final fake = playing();
      fake.failNext(StateError('offline'));
      await expectLater(
        fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
        throwsStateError,
      );
      expect(fake.game!.ply, 0);
      fake.verifyAllUsed();
    });

    test('loseNextReplies: the server acts, the reply is lost', () async {
      final fake = playing();
      fake.loseNextReplies(2);
      await expectLater(
        fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
        throwsA(isA<TimeoutException>()),
      );
      expect(fake.game!.ply, 1);
      await expectLater(
        fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
        throwsA(isA<TimeoutException>()),
      );
      final third = await fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4');
      expect(third.existing, isTrue);
      expect(fake.game!.moves, hasLength(1));
      fake.verifyAllUsed();
    });

    test('hold: the server acts at once, the reply waits', () async {
      final fake = playing();
      final gate = Completer<void>();
      fake.hold(gate);
      var answered = false;
      final reply = fake
          .sendMove(sessionId: 's1', ply: 0, uci: 'e2e4')
          .then((value) => answered = true);
      await Future<void>.delayed(Duration.zero);
      expect(fake.game!.ply, 1);
      expect(answered, isFalse);
      gate.complete();
      await reply;
      expect(answered, isTrue);
    });

    test('a switch never used is reported', () {
      final fake = playing();
      fake.loseNextReplies(1);
      expect(fake.verifyAllUsed, throwsStateError);
    });

    test('calls are counted per method, with who made them', () async {
      final fake = playing();
      await fake.getState('s1');
      await fake.getState('s1');
      await fake.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4');
      expect(fake.count('getState'), 2);
      expect(fake.count('sendMove'), 1);
      expect(fake.count('resign'), 0);
      expect(fake.log.last.caller, chessMe);
      expect(() => fake.count('rollDie'), throwsArgumentError);
    });

    test('actAs switches who the server answers', () async {
      final fake = playing(['e2e4']);
      fake.actAs(chessPartner);
      final reply = await fake.sendMove(sessionId: 's1', ply: 1, uci: 'e7e5');
      expect(reply.turnId, chessMe);
    });

    test('the partner\'s actions are not calls, and are loud when refused', () {
      final fake = playing();
      expect(() => fake.partnerMoves('e7e5'), throwsStateError);
      fake.game = fake.game!.after(['e2e4']);
      final reply = fake.partnerMoves('e7e5');
      expect(reply.ply, 2);
      fake.partnerOffersDraw();
      expect(fake.game!.drawOfferedBy, chessPartner);
      fake.partnerResigns();
      expect(fake.game!.winner, chessMe);
      expect(fake.log, isEmpty);
    });
  });
}
