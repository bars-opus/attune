import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Each call goes to the RPC (20270113100800/820) or the edge function
/// (`chess-move`) with exactly the server's parameter names, and each kind
/// of failure leaves the service as the caller needs it: a refusal typed,
/// a lost reply as it was thrown.
void main() {
  late _Client client;
  late ChessService service;

  setUp(() {
    client = _Client();
    service = ChessService(client);
  });

  Map<String, dynamic> state({String? sessionId = 's1'}) => {
    'session_id': sessionId,
    'relationship_id': 'rel-1',
    'status': 'active',
    'abandon_reason': null,
    'initiator_id': 'a',
    'user_a': 'a',
    'user_b': 'b',
    'white_user_id': 'a',
    'black_user_id': 'b',
    'fen': 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
    'ply': 0,
    'current_turn_user_id': 'a',
    'result': null,
    'result_reason': null,
    'winner_user_id': null,
    'draw_offered_by': null,
    'draw_offer_ply': null,
    'created_at': '2026-12-14T10:00:00+00:00',
    'started_at': '2026-12-14T10:05:00+00:00',
    'completed_at': null,
    'last_move_at': null,
    'moves': <Object>[],
  };

  Map<String, dynamic> moveReply() => {
    'ok': true,
    'existing': false,
    'ply': 13,
    'uci': 'e7e8q',
    'san': 'e8=Q+',
    'fen': '4Q3/8/8/8/8/8/8/k1K5 b - - 0 7',
    'current_turn_user_id': 'b',
    'status': 'active',
    'result': null,
    'result_reason': null,
    'winner_user_id': null,
  };

  group('each method calls its RPC with exactly its parameters', () {
    test('createSession', () async {
      client.rpcAnswer = {'session_id': 's9', 'existing': false};
      final id = await service.createSession(
        relationshipId: 'rel-1',
        idempotencyKey: 'k1',
      );
      expect(id, 's9');
      expect(client.rpcs.single.fn, 'chess_create_session');
      expect(client.rpcs.single.params, {
        'p_relationship_id': 'rel-1',
        'p_idempotency_key': 'k1',
      });
    });

    test('acceptSession', () async {
      client.rpcAnswer = {'ok': true, 'existing': false};
      await service.acceptSession('s1');
      expect(client.rpcs.single.fn, 'chess_accept_session');
      expect(client.rpcs.single.params, {'p_session_id': 's1'});
    });

    test('endSession', () async {
      client.rpcAnswer = {'ok': true, 'existing': false};
      await service.endSession('s1', whileStatus: 'invited');
      expect(client.rpcs.single.fn, 'chess_end_session');
      expect(client.rpcs.single.params, {
        'p_session_id': 's1',
        'p_expected_status': 'invited',
      });
    });

    test('resign', () async {
      client.rpcAnswer = {'ok': true};
      await service.resign('s1');
      expect(client.rpcs.single.fn, 'chess_resign');
      expect(client.rpcs.single.params, {'p_session_id': 's1'});
    });

    test('offerDraw', () async {
      client.rpcAnswer = {'ok': true, 'existing': false};
      await service.offerDraw('s1', ply: 6);
      expect(client.rpcs.single.fn, 'chess_offer_draw');
      expect(client.rpcs.single.params, {'p_session_id': 's1', 'p_ply': 6});
    });

    test('answerDraw', () async {
      client.rpcAnswer = {'ok': true};
      await service.answerDraw('s1', accept: false);
      expect(client.rpcs.single.fn, 'chess_answer_draw');
      expect(client.rpcs.single.params, {
        'p_session_id': 's1',
        'p_accept': false,
      });
    });

    test('getState', () async {
      client.rpcAnswer = state();
      final session = await service.getState('s1');
      expect(session.sessionId, 's1');
      expect(client.rpcs.single.fn, 'get_chess_state');
      expect(client.rpcs.single.params, {'p_session_id': 's1'});
    });

    test('getActiveSession', () async {
      client.rpcAnswer = state();
      final session = await service.getActiveSession('rel-1');
      expect(session!.sessionId, 's1');
      expect(client.rpcs.single.fn, 'get_active_chess_session');
      expect(client.rpcs.single.params, {'p_relationship_id': 'rel-1'});
    });

    test('getActiveSession with none open is null', () async {
      client.rpcAnswer = {'session_id': null};
      expect(await service.getActiveSession('rel-1'), isNull);
    });

    test('no RPC calls the edge function', () async {
      client.rpcAnswer = {'ok': true};
      await service.resign('s1');
      expect(client.functions.calls, isEmpty);
    });
  });

  group('sendMove', () {
    test('a promotion invokes chess-move with its piece', () async {
      client.functions.answer =
          () async => FunctionResponse(status: 200, data: moveReply());
      final reply = await service.sendMove(
        sessionId: 's1',
        ply: 12,
        uci: 'e7e8q',
      );
      expect(reply.ply, 13);
      expect(reply.san, 'e8=Q+');
      expect(client.functions.calls.single.fn, 'chess-move');
      expect(client.functions.calls.single.body, {
        'session_id': 's1',
        'from': 'e7',
        'to': 'e8',
        'promotion': 'q',
        'ply': 12,
      });
      expect(client.rpcs, isEmpty);
    });

    test('an ordinary move sends no promotion', () async {
      client.functions.answer =
          () async => FunctionResponse(
            status: 200,
            data: {...moveReply(), 'ply': 1, 'uci': 'e2e4', 'san': 'e4'},
          );
      await service.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4');
      final body = client.functions.calls.single.body! as Map;
      expect(body, {'session_id': 's1', 'from': 'e2', 'to': 'e4', 'ply': 0});
      expect(body.containsKey('promotion'), isFalse);
    });

    test('an error body throws ChessApiError with its code', () async {
      client.functions.answer =
          () async => FunctionResponse(
            status: 200,
            data: {
              'error': true,
              'code': 'STALE_MOVE',
              'message': 'The board has changed.',
            },
          );
      await expectLater(
        service.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
        throwsA(
          isA<ChessApiError>().having((e) => e.code, 'code', 'STALE_MOVE'),
        ),
      );
    });

    test(
      'a FunctionException with a coded body is that ChessApiError',
      () async {
        client.functions.answer =
            () => Future.error(
              const FunctionException(
                status: 401,
                details: {
                  'error': true,
                  'code': 'UNAUTHORIZED',
                  'message': 'Please sign in to play games.',
                },
              ),
            );
        await expectLater(
          service.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
          throwsA(
            isA<ChessApiError>().having((e) => e.code, 'code', 'UNAUTHORIZED'),
          ),
        );
      },
    );

    test('a FunctionException with no code is rethrown as it is', () async {
      const thrown = FunctionException(status: 502, details: 'Bad gateway');
      client.functions.answer = () => Future.error(thrown);
      await expectLater(
        service.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
        throwsA(same(thrown)),
      );
    });

    test('a socket failure is rethrown, not wrapped', () async {
      const thrown = SocketException('offline');
      client.functions.answer = () => Future.error(thrown);
      await expectLater(
        service.sendMove(sessionId: 's1', ply: 0, uci: 'e2e4'),
        throwsA(same(thrown)),
      );
    });

    test('a reply with a field missing is a FormatException', () async {
      client.functions.answer =
          () async =>
              FunctionResponse(status: 200, data: moveReply()..remove('fen'));
      await expectLater(
        service.sendMove(sessionId: 's1', ply: 12, uci: 'e7e8q'),
        throwsFormatException,
      );
    });

    test('a move that is not UCI is refused before it is sent', () async {
      await expectLater(
        service.sendMove(sessionId: 's1', ply: 0, uci: 'e2'),
        throwsArgumentError,
      );
      expect(client.functions.calls, isEmpty);
    });
  });

  group('RPC failures', () {
    test('an error body throws ChessApiError with its code', () async {
      client.rpcAnswer = {
        'error': true,
        'code': 'RESIGN_INSTEAD',
        'message': 'This game has begun.',
      };
      await expectLater(
        service.endSession('s1', whileStatus: 'active'),
        throwsA(
          isA<ChessApiError>().having((e) => e.code, 'code', 'RESIGN_INSTEAD'),
        ),
      );
    });

    test('a Postgres error never carries its text to the app', () async {
      client.rpcError = const PostgrestException(
        message: 'canceling statement due to lock timeout',
        code: '55P03',
      );
      await expectLater(
        service.resign('s1'),
        throwsA(
          isA<ChessApiError>()
              .having((e) => e.code, 'code', ChessApiError.unknownCode)
              .having((e) => e.message, 'message', isNot(contains('lock')))
              .having((e) => '$e', 'toString', isNot(contains('lock'))),
        ),
      );
    });

    test('a socket failure is rethrown, not wrapped', () async {
      const thrown = SocketException('offline');
      client.rpcError = thrown;
      await expectLater(service.getState('s1'), throwsA(same(thrown)));
    });

    test('a reply that is not an object is UNKNOWN', () async {
      client.rpcAnswer = null;
      await expectLater(
        service.acceptSession('s1'),
        throwsA(
          isA<ChessApiError>().having(
            (e) => e.code,
            'code',
            ChessApiError.unknownCode,
          ),
        ),
      );
    });
  });
}

/// Records every rpc and answers each with [rpcAnswer], or fails it with
/// [rpcError] when the reply is awaited (as a real request fails).
class _Client extends Fake implements SupabaseClient {
  final List<({String fn, Map<String, dynamic>? params})> rpcs = [];
  Object? rpcAnswer;
  Object? rpcError;

  @override
  final _Functions functions = _Functions();

  @override
  PostgrestFilterBuilder<T> rpc<T>(
    String fn, {
    Map<String, dynamic>? params,
    get = false,
  }) {
    rpcs.add((fn: fn, params: params));
    final error = rpcError;
    return _Rpc<T>(
      error == null ? Future.value(rpcAnswer as T) : Future<T>.error(error),
    );
  }
}

class _Rpc<T> extends Fake implements PostgrestFilterBuilder<T> {
  _Rpc(this._reply);

  final Future<T> _reply;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(T value) onValue, {
    Function? onError,
  }) => _reply.then(onValue, onError: onError);

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) =>
      _reply.timeout(timeLimit, onTimeout: onTimeout);
}

class _Functions extends Fake implements FunctionsClient {
  final List<({String fn, Object? body})> calls = [];
  Future<FunctionResponse> Function() answer =
      () async => FunctionResponse(status: 200, data: {'ok': true});

  @override
  Future<FunctionResponse> invoke(
    String functionName, {
    Map<String, String>? headers,
    Object? body,
    Iterable<MultipartFile>? files,
    Map<String, dynamic>? queryParameters,
    HttpMethod method = HttpMethod.post,
    String? region,
  }) {
    calls.add((fn: functionName, body: body));
    return answer();
  }
}
