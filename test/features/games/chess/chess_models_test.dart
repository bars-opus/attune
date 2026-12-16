import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// The models read what the server sends (`get_chess_state`,
/// 20270113100800; `chess_move_reply`, 20270113100810) and nothing else.
void main() {
  const fenAfterE4 =
      'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1';
  const fenAfterE5 =
      'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

  /// Every key `get_chess_state` builds, in its order.
  Map<String, dynamic> stateJson() => {
    'session_id': 's1',
    'relationship_id': 'rel-1',
    'status': 'completed',
    'abandon_reason': null,
    'initiator_id': 'a',
    'user_a': 'a',
    'user_b': 'b',
    'white_user_id': 'a',
    'black_user_id': 'b',
    'fen': fenAfterE5,
    'ply': 2,
    'current_turn_user_id': null,
    'result': 'white',
    'result_reason': 'resignation',
    'winner_user_id': 'a',
    'draw_offered_by': 'b',
    'draw_offer_ply': 1,
    'created_at': '2026-12-14T10:00:00+00:00',
    'started_at': '2026-12-14T10:05:00.5+00:00',
    'completed_at': '2026-12-14T11:00:00+00:00',
    'last_move_at': '2026-12-14T10:30:00.123456+00:00',
    // Out of order on purpose: the model keeps them by ply.
    'moves': [
      {
        'ply': 2,
        'user_id': 'b',
        'uci': 'e7e5',
        'san': 'e5',
        'fen_after': fenAfterE5,
      },
      {
        'ply': 1,
        'user_id': 'a',
        'uci': 'e2e4',
        'san': 'e4',
        'fen_after': fenAfterE4,
      },
    ],
  };

  /// Every key `chess_move_reply` builds.
  Map<String, dynamic> replyJson() => {
    'ok': true,
    'existing': false,
    'ply': 1,
    'uci': 'e2e4',
    'san': 'e4',
    'fen': fenAfterE4,
    'current_turn_user_id': 'b',
    'status': 'active',
    'result': null,
    'result_reason': null,
    'winner_user_id': null,
  };

  group('ChessSession', () {
    test('a state reply is read whole', () {
      final session = ChessSession.fromJson(stateJson());
      expect(session.sessionId, 's1');
      expect(session.relationshipId, 'rel-1');
      expect(session.status, 'completed');
      expect(session.abandonReason, isNull);
      expect(session.initiatorId, 'a');
      expect(session.userA, 'a');
      expect(session.userB, 'b');
      expect(session.whiteId, 'a');
      expect(session.blackId, 'b');
      expect(session.fen, fenAfterE5);
      expect(session.ply, 2);
      expect(session.turnId, isNull);
      expect(session.winnerId, 'a');
      expect(session.reason, ChessEndReason.resignation);
      expect(session.isDraw, isFalse);
      expect(session.drawOfferedBy, 'b');
      expect(session.drawOfferPly, 1);
      expect(session.createdAt, DateTime.utc(2026, 12, 14, 10));
      expect(session.startedAt, DateTime.utc(2026, 12, 14, 10, 5, 0, 500));
      expect(session.completedAt, DateTime.utc(2026, 12, 14, 11));
      expect(
        session.lastMoveAt,
        DateTime.utc(2026, 12, 14, 10, 30, 0, 123, 456),
      );
      expect(session.moves, hasLength(2));
      final first = session.moves.first;
      expect(first.ply, 1);
      expect(first.playerId, 'a');
      expect(first.uci, 'e2e4');
      expect(first.san, 'e4');
      expect(first.fenAfter, fenAfterE4);
    });

    test('an invitation reads with its nulls', () {
      final session = ChessSession.fromJson({
        ...stateJson(),
        'status': 'invited',
        'fen': 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
        'ply': 0,
        'result': null,
        'result_reason': null,
        'winner_user_id': null,
        'draw_offered_by': null,
        'draw_offer_ply': null,
        'started_at': null,
        'completed_at': null,
        'last_move_at': null,
        'moves': <Object>[],
      });
      expect(session.isInvited, isTrue);
      expect(session.reason, isNull);
      expect(session.isDraw, isFalse);
      expect(session.drawOfferedBy, isNull);
      expect(session.drawOfferPly, isNull);
      expect(session.startedAt, isNull);
      expect(session.completedAt, isNull);
      expect(session.lastMoveAt, isNull);
      expect(session.moves, isEmpty);
    });

    test('a draw is a draw, with no winner', () {
      final session = ChessSession.fromJson({
        ...stateJson(),
        'result': 'draw',
        'result_reason': 'agreement',
        'winner_user_id': null,
      });
      expect(session.isDraw, isTrue);
      expect(session.winnerId, isNull);
      expect(session.reason, ChessEndReason.agreement);
    });

    test('moves are by ply', () {
      final session = ChessSession.fromJson(stateJson());
      expect([for (final move in session.moves) move.ply], [1, 2]);
      expect(
        () => session.moves.add(session.moves.first),
        throwsUnsupportedError,
      );
    });

    test('an unknown reason is null, not a crash', () {
      final session = ChessSession.fromJson({
        ...stateJson(),
        'result_reason': 'fifty_moves',
      });
      expect(session.reason, isNull);
    });

    test('times are UTC', () {
      final session = ChessSession.fromJson({
        ...stateJson(),
        'created_at': '2026-12-14T12:00:00+02:00',
      });
      expect(session.createdAt.isUtc, isTrue);
      expect(session.createdAt, DateTime.utc(2026, 12, 14, 10));
      expect(session.startedAt!.isUtc, isTrue);
      expect(session.completedAt!.isUtc, isTrue);
      expect(session.lastMoveAt!.isUtc, isTrue);
    });

    test('copyWith changes what it is given and can clear a field', () {
      final session = ChessSession.fromJson(stateJson());
      final next = session.copyWith(ply: 3, turnId: 'b', winnerId: null);
      expect(next.ply, 3);
      expect(next.turnId, 'b');
      expect(next.winnerId, isNull);
      expect(next.reason, ChessEndReason.resignation);
      expect(next.moves, session.moves);
    });
  });

  group('ChessEndReason', () {
    test('every wire name the server writes is read', () {
      expect(ChessEndReason.fromWire('checkmate'), ChessEndReason.checkmate);
      expect(
        ChessEndReason.fromWire('resignation'),
        ChessEndReason.resignation,
      );
      expect(ChessEndReason.fromWire('stalemate'), ChessEndReason.stalemate);
      expect(ChessEndReason.fromWire('agreement'), ChessEndReason.agreement);
      expect(ChessEndReason.fromWire('repetition'), ChessEndReason.repetition);
      expect(
        ChessEndReason.fromWire('seventy_five_moves'),
        ChessEndReason.seventyFiveMoves,
      );
      expect(
        ChessEndReason.fromWire('insufficient_material'),
        ChessEndReason.insufficientMaterial,
      );
      expect(ChessEndReason.fromWire(null), isNull);
      expect(ChessEndReason.fromWire('nonsense'), isNull);
    });
  });

  group('ChessMoveReply', () {
    test('a whole reply is read', () {
      final reply = ChessMoveReply.fromJson(replyJson());
      expect(reply.existing, isFalse);
      expect(reply.ply, 1);
      expect(reply.uci, 'e2e4');
      expect(reply.san, 'e4');
      expect(reply.fen, fenAfterE4);
      expect(reply.turnId, 'b');
      expect(reply.status, 'active');
      expect(reply.winnerId, isNull);
      expect(reply.reason, isNull);
      expect(reply.isDraw, isFalse);
    });

    test('a mating reply carries the end', () {
      final reply = ChessMoveReply.fromJson({
        ...replyJson(),
        'existing': true,
        'current_turn_user_id': null,
        'status': 'completed',
        'result': 'black',
        'result_reason': 'checkmate',
        'winner_user_id': 'b',
      });
      expect(reply.existing, isTrue);
      expect(reply.turnId, isNull);
      expect(reply.status, 'completed');
      expect(reply.winnerId, 'b');
      expect(reply.reason, ChessEndReason.checkmate);
      expect(reply.isDraw, isFalse);
    });

    test('a drawing reply is a draw', () {
      final reply = ChessMoveReply.fromJson({
        ...replyJson(),
        'current_turn_user_id': null,
        'status': 'completed',
        'result': 'draw',
        'result_reason': 'repetition',
      });
      expect(reply.isDraw, isTrue);
      expect(reply.reason, ChessEndReason.repetition);
    });

    group('a move reply with a field missing throws', () {
      for (final key in [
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
      ]) {
        test(key, () {
          final json = replyJson()..remove(key);
          expect(() => ChessMoveReply.fromJson(json), throwsFormatException);
        });
      }
    });

    group('a move reply with a field mistyped throws', () {
      for (final entry
          in <String, Object?>{
            'ok': false,
            'existing': 'no',
            'ply': '1',
            'uci': 7,
            'san': null,
            'fen': null,
            'current_turn_user_id': 3,
            'status': null,
            'result': 1,
            'result_reason': true,
            'winner_user_id': 2,
          }.entries) {
        test(entry.key, () {
          final json = replyJson()..[entry.key] = entry.value;
          expect(() => ChessMoveReply.fromJson(json), throwsFormatException);
        });
      }

      test('a ply under 1', () {
        expect(
          () => ChessMoveReply.fromJson({...replyJson(), 'ply': 0}),
          throwsFormatException,
        );
      });

      test('a uci that is not a move', () {
        expect(
          () => ChessMoveReply.fromJson({...replyJson(), 'uci': 'e2e9'}),
          throwsFormatException,
        );
      });
    });
  });

  group('ChessApiError', () {
    test('a known code is kept, with the app\'s own sentence', () {
      final error = ChessApiError.fromJson({
        'error': true,
        'code': 'STALE_MOVE',
        'message': 'whatever the server wrote',
      });
      expect(error.code, 'STALE_MOVE');
      expect(error.message, isNot(contains('whatever')));
      expect(error.message, isNotEmpty);
    });

    test('an unknown code is UNKNOWN and says nothing of the server', () {
      final error = ChessApiError.fromJson({
        'error': true,
        'code': '55P03',
        'message': 'canceling statement due to lock timeout',
      });
      expect(error.code, ChessApiError.unknownCode);
      expect(error.message, isNot(contains('lock')));
      expect(error.toString(), isNot(contains('lock')));
    });

    test('no code at all is UNKNOWN', () {
      final error = ChessApiError.fromJson({'error': true});
      expect(error.code, ChessApiError.unknownCode);
      expect(error.message, isNotEmpty);
    });

    test('every code the server words is known', () {
      for (final code in [
        'UNAUTHORIZED',
        'INVALID_INPUT',
        'NOT_FOUND',
        'FORBIDDEN',
        'RATE_LIMITED',
        'SESSION_EXPIRED',
        'GAME_OVER',
        'NOT_YOUR_TURN',
        'STALE_MOVE',
        'ILLEGAL_MOVE',
        'STATE_CHANGED',
        'RESIGN_INSTEAD',
        'NO_DRAW_OFFER',
        'DRAW_OFFER_OPEN',
        'DRAW_OFFER_TOO_SOON',
        'INTERNAL_ERROR',
      ]) {
        expect(
          ChessApiError.fromJson({'error': true, 'code': code}).code,
          code,
        );
      }
    });
  });
}
