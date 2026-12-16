import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Every call Pool makes to the server.
abstract class PoolGateway {
  /// `pool_create_session`: the new invitation's id, or the couple's open
  /// game's (the partner may have made one meanwhile).
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  });

  /// `pool_accept_session`. Joining an active game is success.
  Future<void> acceptSession(String sessionId);

  /// `pool_end_session`: ends the invitation or game only while it is
  /// [whileStatus] ('invited' or 'active'), else STATE_CHANGED; an active
  /// game two shots in answers RESIGN_INSTEAD.
  Future<void> endSession(String sessionId, {required String whileStatus});

  /// `pool_resign`. Before shot 2: STATE_CHANGED.
  Future<void> resign(String sessionId);

  /// `get_pool_state`: the head and the shots numbered above [afterShot]
  /// (the newest 12 at most).
  Future<PoolSession> getState(String sessionId, {int afterShot = 0});

  /// `get_active_pool_session`: the couple's open invitation or game.
  Future<PoolSession?> getActiveSession(String relationshipId);

  /// The `pool-shot` edge function: [input] and [recording] (the engine's
  /// encoded bytes) taken at [shotNo]. A refusal throws [PoolApiError];
  /// anything else thrown is thrown as it is. The same bytes at the same
  /// number may always be sent again: the server answers a stored shot with
  /// `existing: true`.
  Future<PoolShotReply> sendShot({
    required String sessionId,
    required int shotNo,
    required PoolShotInput input,
    required Uint8List recording,
  });
}

class PoolService implements PoolGateway {
  PoolService(this._supabase);

  final SupabaseClient _supabase;

  /// Checklist 1.2, as ChessService: a stalled connection fails after the
  /// 30 s the rest of the app uses rather than leaving a shot in flight
  /// forever (Spec §7: the app waits 30 s and resends once).
  static const _timeout = Duration(seconds: 30);

  /// A jsonb reply: the payload, or its refusal thrown.
  static Map<String, dynamic> _unwrap(Object? response) {
    if (response is! Map) throw const PoolApiError.unknown();
    final data = Map<String, dynamic>.from(response);
    if (data['error'] == true) throw PoolApiError.fromJson(data);
    return data;
  }

  /// Calls [fn]. A Postgres error (a lock timeout, a guard's exception) is
  /// the server's answer, so nothing was written; its text is Postgres's
  /// and never reaches the app: it becomes [PoolApiError.unknown]. Any
  /// other failure is thrown as it is.
  Future<Map<String, dynamic>> _rpc(
    String fn,
    Map<String, dynamic> params,
  ) async {
    final Object? response;
    try {
      response = await _supabase.rpc(fn, params: params).timeout(_timeout);
    } on PostgrestException {
      throw const PoolApiError.unknown();
    }
    return _unwrap(response);
  }

  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) async {
    final data = await _rpc('pool_create_session', {
      'p_relationship_id': relationshipId,
      'p_idempotency_key': idempotencyKey,
    });
    return '${data['session_id']}';
  }

  @override
  Future<void> acceptSession(String sessionId) async {
    await _rpc('pool_accept_session', {'p_session_id': sessionId});
  }

  @override
  Future<void> endSession(
    String sessionId, {
    required String whileStatus,
  }) async {
    await _rpc('pool_end_session', {
      'p_session_id': sessionId,
      'p_expected_status': whileStatus,
    });
  }

  @override
  Future<void> resign(String sessionId) async {
    await _rpc('pool_resign', {'p_session_id': sessionId});
  }

  @override
  Future<PoolSession> getState(String sessionId, {int afterShot = 0}) async {
    final data = await _rpc('get_pool_state', {
      'p_session_id': sessionId,
      'p_after_shot': afterShot,
    });
    return PoolSession.fromJson(data);
  }

  @override
  Future<PoolSession?> getActiveSession(String relationshipId) async {
    final data = await _rpc('get_active_pool_session', {
      'p_relationship_id': relationshipId,
    });
    if (data['session_id'] == null) return null;
    return PoolSession.fromJson(data);
  }

  /// Sends the shot, and once more with the very same body when the reply
  /// is lost: a timeout, a transport failure, or INTERNAL_ERROR (the edge
  /// function gives up on its database call at 5 s, and the call may still
  /// commit). The resend is answered `existing: true` when the first one
  /// was taken. A refusal and a reply that does not read are never resent:
  /// the server answered, and would answer the same again. Lost twice, the
  /// second failure is thrown.
  @override
  Future<PoolShotReply> sendShot({
    required String sessionId,
    required int shotNo,
    required PoolShotInput input,
    required Uint8List recording,
  }) async {
    final problem = input.problem;
    if (problem != null) {
      throw ArgumentError.value(input, 'input', 'out of range: $problem');
    }
    // Built once: a resend is these bytes, not a second encoding.
    final body = <String, Object?>{
      'session_id': sessionId,
      'shot_no': shotNo,
      'input': input.toJson(),
      'rec': base64Encode(recording),
    };
    try {
      return await _sendOnce(body);
    } on PoolApiError catch (error) {
      if (error.code != 'INTERNAL_ERROR') rethrow;
    } on FormatException {
      rethrow;
    } catch (_) {
      // Lost: sent again below.
    }
    return _sendOnce(body);
  }

  Future<PoolShotReply> _sendOnce(Map<String, Object?> body) async {
    final FunctionResponse response;
    try {
      response = await _supabase.functions
          .invoke('pool-shot', body: body)
          .timeout(_timeout);
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['code'] != null) {
        throw PoolApiError.fromJson(Map<String, dynamic>.from(details));
      }
      rethrow;
    }
    final data = response.data;
    if (data is! Map) {
      throw FormatException('A shot reply is not an object.', '$data');
    }
    final json = Map<String, dynamic>.from(data);
    if (json['error'] == true) throw PoolApiError.fromJson(json);
    return PoolShotReply.fromJson(json);
  }
}
