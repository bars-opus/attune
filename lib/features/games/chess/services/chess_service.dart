import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Every call chess makes to the server.
abstract class ChessGateway {
  /// `chess_create_session`: the new invitation's id, or the couple's open
  /// game's (the partner may have made one meanwhile).
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  });

  /// `chess_accept_session`. Joining an active game is success.
  Future<void> acceptSession(String sessionId);

  /// `chess_end_session`: ends the invitation or game only while it is
  /// [whileStatus] ('invited' or 'active'), else STATE_CHANGED; an active
  /// game two half-moves in answers RESIGN_INSTEAD.
  Future<void> endSession(String sessionId, {required String whileStatus});

  /// The `chess-move` edge function: [uci] played from [ply]. A refusal
  /// throws [ChessApiError]; anything else thrown (a lost reply, a reply
  /// with a field missing) is thrown as it is, and the same move may be
  /// sent again: the server answers a stored move with `existing: true`.
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  });

  /// `chess_resign`. Before ply 2: STATE_CHANGED.
  Future<void> resign(String sessionId);

  /// `chess_offer_draw` on the position at [ply].
  Future<void> offerDraw(String sessionId, {required int ply});

  /// `chess_answer_draw`.
  Future<void> answerDraw(String sessionId, {required bool accept});

  /// `get_chess_state`.
  Future<ChessSession> getState(String sessionId);

  /// `get_active_chess_session`: the couple's open invitation or game.
  Future<ChessSession?> getActiveSession(String relationshipId);
}

class ChessService implements ChessGateway {
  ChessService(this._supabase);

  final SupabaseClient _supabase;

  /// Checklist 1.2, as SnakesService: a stalled connection fails after the
  /// 30 s the rest of the app uses rather than leaving a move in flight
  /// forever.
  static const _timeout = Duration(seconds: 30);

  static final RegExp _uci = RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$');

  /// A jsonb reply: the payload, or its refusal thrown.
  static Map<String, dynamic> _unwrap(Object? response) {
    if (response is! Map) throw const ChessApiError.unknown();
    final data = Map<String, dynamic>.from(response);
    if (data['error'] == true) throw ChessApiError.fromJson(data);
    return data;
  }

  /// Calls [fn]. A Postgres error (a lock timeout, a guard's exception) is
  /// the server's answer, so nothing was written; its text is Postgres's
  /// and never reaches the app: it becomes [ChessApiError.unknown]. Any
  /// other failure is thrown as it is.
  Future<Map<String, dynamic>> _rpc(
    String fn,
    Map<String, dynamic> params,
  ) async {
    final Object? response;
    try {
      response = await _supabase.rpc(fn, params: params).timeout(_timeout);
    } on PostgrestException {
      throw const ChessApiError.unknown();
    }
    return _unwrap(response);
  }

  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) async {
    final data = await _rpc('chess_create_session', {
      'p_relationship_id': relationshipId,
      'p_idempotency_key': idempotencyKey,
    });
    return '${data['session_id']}';
  }

  @override
  Future<void> acceptSession(String sessionId) async {
    await _rpc('chess_accept_session', {'p_session_id': sessionId});
  }

  @override
  Future<void> endSession(
    String sessionId, {
    required String whileStatus,
  }) async {
    await _rpc('chess_end_session', {
      'p_session_id': sessionId,
      'p_expected_status': whileStatus,
    });
  }

  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) async {
    if (!_uci.hasMatch(uci)) {
      throw ArgumentError.value(uci, 'uci', 'not a move');
    }
    final FunctionResponse response;
    try {
      response = await _supabase.functions
          .invoke(
            'chess-move',
            body: {
              'session_id': sessionId,
              'from': uci.substring(0, 2),
              'to': uci.substring(2, 4),
              if (uci.length == 5) 'promotion': uci.substring(4),
              'ply': ply,
            },
          )
          .timeout(_timeout);
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['code'] != null) {
        throw ChessApiError.fromJson(Map<String, dynamic>.from(details));
      }
      rethrow;
    }
    final data = response.data;
    if (data is! Map) {
      throw FormatException('A move reply is not an object.', '$data');
    }
    final json = Map<String, dynamic>.from(data);
    if (json['error'] == true) throw ChessApiError.fromJson(json);
    return ChessMoveReply.fromJson(json);
  }

  @override
  Future<void> resign(String sessionId) async {
    await _rpc('chess_resign', {'p_session_id': sessionId});
  }

  @override
  Future<void> offerDraw(String sessionId, {required int ply}) async {
    await _rpc('chess_offer_draw', {'p_session_id': sessionId, 'p_ply': ply});
  }

  @override
  Future<void> answerDraw(String sessionId, {required bool accept}) async {
    await _rpc('chess_answer_draw', {
      'p_session_id': sessionId,
      'p_accept': accept,
    });
  }

  @override
  Future<ChessSession> getState(String sessionId) async {
    final data = await _rpc('get_chess_state', {'p_session_id': sessionId});
    return ChessSession.fromJson(data);
  }

  @override
  Future<ChessSession?> getActiveSession(String relationshipId) async {
    final data = await _rpc('get_active_chess_session', {
      'p_relationship_id': relationshipId,
    });
    if (data['session_id'] == null) return null;
    return ChessSession.fromJson(data);
  }
}
