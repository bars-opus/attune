import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:flutter/foundation.dart';

/// How a finished game ended (`game_sessions.chess_result_reason`,
/// 20270113100800).
enum ChessEndReason {
  checkmate,
  resignation,
  stalemate,
  agreement,
  repetition,
  seventyFiveMoves,
  insufficientMaterial;

  /// The reason the server wrote, or null for none or one this app does
  /// not know (a newer server): never a crash.
  static ChessEndReason? fromWire(String? raw) => switch (raw) {
    'checkmate' => ChessEndReason.checkmate,
    'resignation' => ChessEndReason.resignation,
    'stalemate' => ChessEndReason.stalemate,
    'agreement' => ChessEndReason.agreement,
    'repetition' => ChessEndReason.repetition,
    'seventy_five_moves' => ChessEndReason.seventyFiveMoves,
    'insufficient_material' => ChessEndReason.insufficientMaterial,
    _ => null,
  };
}

/// One move of `chess_moves`, as `get_chess_state` sends it.
@immutable
class ChessMoveRecord {
  const ChessMoveRecord({
    required this.ply,
    required this.playerId,
    required this.uci,
    required this.san,
    required this.fenAfter,
  });

  /// 1 for White's first move.
  final int ply;
  final String playerId;

  /// 'e2e4', 'e7e8q'; castling is the king's move.
  final String uci;

  /// 'e4', 'Nf3', 'O-O', 'e8=Q+'.
  final String san;
  final String fenAfter;

  factory ChessMoveRecord.fromJson(Map<String, dynamic> json) =>
      ChessMoveRecord(
        ply: _asInt(json['ply']),
        playerId: '${json['user_id'] ?? ''}',
        uci: '${json['uci'] ?? ''}',
        san: '${json['san'] ?? ''}',
        fenAfter: '${json['fen_after'] ?? ''}',
      );
}

const Object _keep = Object();

/// A chess session as `get_chess_state` sends it, the same to both
/// partners.
@immutable
class ChessSession {
  ChessSession({
    required this.sessionId,
    required this.relationshipId,
    required this.status,
    required this.abandonReason,
    required this.initiatorId,
    required this.userA,
    required this.userB,
    required this.whiteId,
    required this.blackId,
    required this.fen,
    required this.ply,
    required this.turnId,
    required this.winnerId,
    required this.reason,
    required this.isDraw,
    required this.drawOfferedBy,
    required this.drawOfferPly,
    required this.createdAt,
    required this.startedAt,
    required this.completedAt,
    required this.lastMoveAt,
    required List<ChessMoveRecord> moves,
  }) : moves = List.unmodifiable(
         [...moves]..sort((a, b) => a.ply.compareTo(b.ply)),
       );

  final String sessionId;
  final String relationshipId;

  /// invited, active, completed, abandoned.
  final String status;

  /// Why an abandoned game ended (user_initiated, invite_expired,
  /// inactivity, …); null otherwise.
  final String? abandonReason;
  final String initiatorId;
  final String userA;
  final String userB;

  /// '' when that account is gone (the column is ON DELETE SET NULL).
  final String whiteId;
  final String blackId;

  /// The position now.
  final String fen;

  /// Half-moves played.
  final int ply;

  /// Whose move it is; null while invited and once over.
  final String? turnId;

  /// Null for a draw and for a game that did not finish.
  final String? winnerId;
  final ChessEndReason? reason;
  final bool isDraw;

  /// The open draw offer's maker, or null.
  final String? drawOfferedBy;

  /// The ply the latest offer was made on, kept after it closes.
  final int? drawOfferPly;

  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  /// The newest move's time; null before the first move.
  final DateTime? lastMoveAt;

  /// Every move, by ply. Unmodifiable.
  final List<ChessMoveRecord> moves;

  bool get isInvited => status == 'invited';
  bool get isActive => status == 'active';
  bool get isFinished => status == 'completed';
  bool get isAbandoned => status == 'abandoned';
  bool isMyTurn(String? userId) => userId != null && turnId == userId;

  factory ChessSession.fromJson(Map<String, dynamic> json) => ChessSession(
    sessionId: '${json['session_id'] ?? ''}',
    relationshipId: '${json['relationship_id'] ?? ''}',
    status: '${json['status'] ?? 'invited'}',
    abandonReason: json['abandon_reason'] as String?,
    initiatorId: '${json['initiator_id'] ?? ''}',
    userA: '${json['user_a'] ?? ''}',
    userB: '${json['user_b'] ?? ''}',
    whiteId: '${json['white_user_id'] ?? ''}',
    blackId: '${json['black_user_id'] ?? ''}',
    fen: '${json['fen'] ?? ''}',
    ply: _asInt(json['ply']),
    turnId: json['current_turn_user_id'] as String?,
    winnerId: json['winner_user_id'] as String?,
    reason: ChessEndReason.fromWire(json['result_reason'] as String?),
    isDraw: json['result'] == 'draw',
    drawOfferedBy: json['draw_offered_by'] as String?,
    drawOfferPly:
        json['draw_offer_ply'] == null ? null : _asInt(json['draw_offer_ply']),
    createdAt:
        _asTime(json['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    startedAt: _asTime(json['started_at']),
    completedAt: _asTime(json['completed_at']),
    lastMoveAt: _asTime(json['last_move_at']),
    moves:
        (json['moves'] as List?)
            ?.whereType<Map>()
            .map((e) => ChessMoveRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        const [],
  );

  /// A copy with the fields given; a nullable field given null is cleared.
  ChessSession copyWith({
    String? status,
    Object? abandonReason = _keep,
    String? fen,
    int? ply,
    Object? turnId = _keep,
    Object? winnerId = _keep,
    Object? reason = _keep,
    bool? isDraw,
    Object? drawOfferedBy = _keep,
    Object? drawOfferPly = _keep,
    Object? startedAt = _keep,
    Object? completedAt = _keep,
    Object? lastMoveAt = _keep,
    List<ChessMoveRecord>? moves,
  }) {
    T pick<T>(Object? value, T current) =>
        identical(value, _keep) ? current : value as T;
    return ChessSession(
      sessionId: sessionId,
      relationshipId: relationshipId,
      status: status ?? this.status,
      abandonReason: pick<String?>(abandonReason, this.abandonReason),
      initiatorId: initiatorId,
      userA: userA,
      userB: userB,
      whiteId: whiteId,
      blackId: blackId,
      fen: fen ?? this.fen,
      ply: ply ?? this.ply,
      turnId: pick<String?>(turnId, this.turnId),
      winnerId: pick<String?>(winnerId, this.winnerId),
      reason: pick<ChessEndReason?>(reason, this.reason),
      isDraw: isDraw ?? this.isDraw,
      drawOfferedBy: pick<String?>(drawOfferedBy, this.drawOfferedBy),
      drawOfferPly: pick<int?>(drawOfferPly, this.drawOfferPly),
      createdAt: createdAt,
      startedAt: pick<DateTime?>(startedAt, this.startedAt),
      completedAt: pick<DateTime?>(completedAt, this.completedAt),
      lastMoveAt: pick<DateTime?>(lastMoveAt, this.lastMoveAt),
      moves: moves ?? this.moves,
    );
  }
}

/// The referee's answer to a move (`chess_move_reply`, 20270113100810).
///
/// A new move's reply carries the session as the move left it. A repeated
/// move's (`existing`) carries the stored move with the session as it is
/// now -- perhaps several moves later.
@immutable
class ChessMoveReply {
  const ChessMoveReply({
    required this.existing,
    required this.ply,
    required this.uci,
    required this.san,
    required this.fen,
    required this.turnId,
    required this.status,
    required this.winnerId,
    required this.reason,
    required this.isDraw,
  });

  final bool existing;
  final int ply;
  final String uci;
  final String san;

  /// The position after this move.
  final String fen;
  final String? turnId;
  final String status;
  final String? winnerId;
  final ChessEndReason? reason;
  final bool isDraw;

  static final RegExp _uci = RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$');

  /// Every key the server builds must be there with its type: a missing or
  /// mistyped field throws [FormatException], never a default (a move the
  /// app drew from a default would be a move nobody made). `ok` must be
  /// true; an unknown `result_reason` reads as null.
  factory ChessMoveReply.fromJson(Map<String, dynamic> json) {
    Object? field(String key) {
      if (!json.containsKey(key)) {
        throw FormatException('A move reply has no $key.');
      }
      return json[key];
    }

    T typed<T>(String key) {
      final value = field(key);
      if (value is! T) {
        throw FormatException('A move reply has a mistyped $key.', '$value');
      }
      return value;
    }

    if (field('ok') != true) {
      throw const FormatException('A move reply is not ok.');
    }
    final ply = field('ply');
    final whole =
        ply is int
            ? ply
            : (ply is double && ply == ply.truncateToDouble()
                ? ply.toInt()
                : null);
    if (whole == null || whole < 1) {
      throw FormatException('A move reply has no whole ply.', '$ply');
    }
    final uci = typed<String>('uci');
    if (!_uci.hasMatch(uci)) {
      throw FormatException('A move reply has no move.', uci);
    }
    final result = typed<String?>('result');
    return ChessMoveReply(
      existing: typed<bool>('existing'),
      ply: whole,
      uci: uci,
      san: typed<String>('san'),
      fen: typed<String>('fen'),
      turnId: typed<String?>('current_turn_user_id'),
      status: typed<String>('status'),
      winnerId: typed<String?>('winner_user_id'),
      reason: ChessEndReason.fromWire(typed<String?>('result_reason')),
      isDraw: result == 'draw',
    );
  }
}

/// A refusal from the chess server.
///
/// [message] is always the app's own sentence for [code], never the text
/// the server sent: a server message can be a raw Postgres error (a lock
/// timeout on resign, offer or answer). A code this app does not know is
/// [unknownCode].
@immutable
class ChessApiError implements Exception {
  const ChessApiError({required this.code, required this.message});

  /// A refusal with no code this app knows.
  const ChessApiError.unknown()
    : code = unknownCode,
      message = ChessStrings.somethingWentWrong;

  static const String unknownCode = 'UNKNOWN';

  final String code;
  final String message;

  factory ChessApiError.fromJson(Map<String, dynamic> json) {
    final code = json['code'];
    final sentence = code is String ? ChessStrings.serverRefusal(code) : null;
    if (sentence == null) return const ChessApiError.unknown();
    return ChessApiError(code: code as String, message: sentence);
  }

  @override
  String toString() => message;
}

int _asInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? fallback;
}

DateTime? _asTime(Object? value) {
  if (value is! String) return null;
  return DateTime.tryParse(value)?.toUtc();
}
