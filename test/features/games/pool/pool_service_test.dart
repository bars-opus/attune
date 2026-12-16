import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/services/pool_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/pool_fakes.dart' show replyLiteral, stateLiteral;

/// Each call goes to the RPC (20270113100900/100910) or the edge function
/// (`pool-shot`, handler.ts) with exactly the server's parameter names, and
/// each kind of failure leaves the service as the caller needs it: a
/// refusal typed, a lost reply resent once with the same bytes.
void main() {
  late _Client client;
  late PoolService service;

  setUp(() {
    client = _Client();
    service = PoolService(client);
  });

  Map<String, dynamic> state() =>
      Map<String, dynamic>.from(jsonDecode(stateLiteral) as Map);
  Map<String, dynamic> reply() =>
      Map<String, dynamic>.from(jsonDecode(replyLiteral) as Map);

  const input = PoolShotInput(
    place: null,
    aimX: 120,
    aimY: 1000,
    power: 640,
    spinA: 0,
    spinB: -200,
  );
  final bytes = Uint8List.fromList([0x50, 0x38, 1, 1, 0, 0, 0, 0, 0]);
  const sid = 'ac43387c-826f-43b2-91e7-7c6c32b0e53c';

  Future<PoolShotReply> send({PoolShotInput shot = input, int shotNo = 1}) =>
      service.sendShot(
        sessionId: sid,
        shotNo: shotNo,
        input: shot,
        recording: bytes,
      );

  FunctionResponse ok() => FunctionResponse(status: 200, data: reply());

  group('each method calls its RPC with exactly its parameters', () {
    test('createSession', () async {
      client.rpcAnswer = {'session_id': 's9', 'existing': false};
      final id = await service.createSession(
        relationshipId: 'rel-1',
        idempotencyKey: 'k1',
      );
      expect(id, 's9');
      expect(client.rpcs.single.fn, 'pool_create_session');
      expect(client.rpcs.single.params, {
        'p_relationship_id': 'rel-1',
        'p_idempotency_key': 'k1',
      });
    });

    test('acceptSession', () async {
      client.rpcAnswer = {'ok': true, 'existing': false};
      await service.acceptSession('s1');
      expect(client.rpcs.single.fn, 'pool_accept_session');
      expect(client.rpcs.single.params, {'p_session_id': 's1'});
    });

    test('endSession', () async {
      client.rpcAnswer = {'ok': true, 'existing': false};
      await service.endSession('s1', whileStatus: 'invited');
      expect(client.rpcs.single.fn, 'pool_end_session');
      expect(client.rpcs.single.params, {
        'p_session_id': 's1',
        'p_expected_status': 'invited',
      });
    });

    test('resign', () async {
      client.rpcAnswer = {'ok': true};
      await service.resign('s1');
      expect(client.rpcs.single.fn, 'pool_resign');
      expect(client.rpcs.single.params, {'p_session_id': 's1'});
    });

    test('getState asks for the shots above the one given', () async {
      client.rpcAnswer = state();
      final session = await service.getState('s1', afterShot: 4);
      expect(session.sessionId, sid);
      expect(client.rpcs.single.fn, 'get_pool_state');
      expect(client.rpcs.single.params, {
        'p_session_id': 's1',
        'p_after_shot': 4,
      });
    });

    test('getState asks for every shot by default', () async {
      client.rpcAnswer = state();
      await service.getState('s1');
      expect(client.rpcs.single.params!['p_after_shot'], 0);
    });

    test('getActiveSession', () async {
      client.rpcAnswer = state();
      final session = await service.getActiveSession('rel-1');
      expect(session!.sessionId, sid);
      expect(client.rpcs.single.fn, 'get_active_pool_session');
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

  group('sendShot', () {
    test('sendShot posts {session_id, shot_no, input, rec} and nothing '
        'else', () async {
      client.functions.answers.add(() async => ok());
      final got = await send();
      expect(got.shotNo, 2);
      final call = client.functions.calls.single;
      expect(call.fn, 'pool-shot');
      final body = call.body! as Map;
      expect(body.keys.toSet(), {'session_id', 'shot_no', 'input', 'rec'});
      expect(body['session_id'], sid);
      expect(body['shot_no'], 1);
      expect(body['rec'], base64Encode(bytes));
      // Exactly the five keys, integers; place and call sent as null.
      expect(body['input'], {
        'place': null,
        'aim': [120, 1000],
        'power': 640,
        'spin': [0, -200],
        'call': null,
      });
      // As JSON: what the function's parseInput reads.
      expect(
        jsonEncode(body['input']),
        '{"place":null,"aim":[120,1000],"power":640,"spin":[0,-200],'
        '"call":null}',
      );
      expect(client.rpcs, isEmpty);
    });

    test('a placed cue ball and a called pocket are sent', () async {
      client.functions.answers.add(() async => ok());
      await send(
        shot: const PoolShotInput(
          place: (0, -12000),
          aimX: 0,
          aimY: 1,
          power: 1000,
          spinA: 0,
          spinB: 0,
          call: 5,
        ),
      );
      final body = client.functions.calls.single.body! as Map;
      expect((body['input'] as Map)['place'], [0, -12000]);
      expect((body['input'] as Map)['call'], 5);
    });

    test('an input out of range is refused before it is sent', () async {
      await expectLater(
        send(
          shot: const PoolShotInput(
            place: null,
            aimX: 0,
            aimY: 0,
            power: 500,
            spinA: 0,
            spinB: 0,
          ),
        ),
        throwsArgumentError,
      );
      expect(client.functions.calls, isEmpty);
    });

    test('a lost reply is resent once with the same bytes', () async {
      client.functions.answers
        ..add(() => Future.error(TimeoutException('lost')))
        ..add(
          () async => FunctionResponse(
            status: 200,
            data: {...reply(), 'existing': true},
          ),
        );
      final got = await send();
      expect(got.existing, isTrue);
      expect(client.functions.calls, hasLength(2));
      expect(
        jsonEncode(client.functions.calls[1].body),
        jsonEncode(client.functions.calls[0].body),
      );
    });

    test('a reply that never comes is given up after 30 s and resent once', () {
      fakeAsync((async) {
        client.functions.answers
          ..add(() => Completer<FunctionResponse>().future)
          ..add(() async => ok());
        PoolShotReply? got;
        unawaited(send().then((r) => got = r));
        async.elapse(const Duration(seconds: 29));
        expect(client.functions.calls, hasLength(1));
        async.elapse(const Duration(seconds: 2));
        async.flushMicrotasks();
        expect(client.functions.calls, hasLength(2));
        expect(got, isNotNull);
      });
    });

    test('INTERNAL_ERROR is resent once; twice it is thrown', () async {
      Future<FunctionResponse> internal() => Future.error(
        const FunctionException(
          status: 500,
          details: {'error': true, 'code': 'INTERNAL_ERROR'},
        ),
      );
      client.functions.answers
        ..add(internal)
        ..add(internal);
      await expectLater(
        send(),
        throwsA(
          isA<PoolApiError>().having((e) => e.code, 'code', 'INTERNAL_ERROR'),
        ),
      );
      expect(client.functions.calls, hasLength(2));
    });

    test('lost twice, the second failure is thrown as it is', () async {
      const thrown = SocketException('offline');
      client.functions.answers
        ..add(() => Future.error(TimeoutException('lost')))
        ..add(() => Future.error(thrown));
      await expectLater(send(), throwsA(same(thrown)));
      expect(client.functions.calls, hasLength(2));
    });

    test('a refusal is thrown with its code and never resent', () async {
      for (final status in [200, 401]) {
        client.functions.calls.clear();
        client.functions.answers.add(() {
          const body = {
            'error': true,
            'code': 'STALE_SHOT',
            'message': 'The table has changed.',
          };
          return status == 200
              ? Future.value(FunctionResponse(status: 200, data: body))
              : Future.error(
                const FunctionException(status: 401, details: body),
              );
        });
        await expectLater(
          send(),
          throwsA(
            isA<PoolApiError>().having((e) => e.code, 'code', 'STALE_SHOT'),
          ),
        );
        expect(client.functions.calls, hasLength(1), reason: '$status');
      }
    });

    test(
      'a reply with a field missing is a FormatException, not resent',
      () async {
        client.functions.answers.add(
          () async =>
              FunctionResponse(status: 200, data: reply()..remove('balls')),
        );
        await expectLater(send(), throwsFormatException);
        expect(client.functions.calls, hasLength(1));
      },
    );
  });

  group('RPC failures', () {
    test('an error body throws PoolApiError with its code', () async {
      client.rpcAnswer = {
        'error': true,
        'code': 'RESIGN_INSTEAD',
        'message': 'This game has begun.',
      };
      await expectLater(
        service.endSession('s1', whileStatus: 'active'),
        throwsA(
          isA<PoolApiError>().having((e) => e.code, 'code', 'RESIGN_INSTEAD'),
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
          isA<PoolApiError>()
              .having((e) => e.code, 'code', PoolApiError.unknownCode)
              .having((e) => '$e', 'toString', isNot(contains('lock'))),
        ),
      );
    });

    test('a socket failure is rethrown, not wrapped', () async {
      const thrown = SocketException('offline');
      client.rpcError = thrown;
      await expectLater(service.getState('s1'), throwsA(same(thrown)));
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

/// Answers each invoke with the next of [answers], in order.
class _Functions extends Fake implements FunctionsClient {
  final List<({String fn, Object? body})> calls = [];
  final List<Future<FunctionResponse> Function()> answers = [];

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
    return answers.removeAt(0)();
  }
}
