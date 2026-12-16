import 'dart:convert';

import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/foundation.dart';

/// What the referee decided about one shot (Spec §5, written by
/// `pool-shot`'s rules.ts and checked by `pool_verdict_ok`, 20270113100910).
@immutable
class PoolVerdict {
  const PoolVerdict({
    this.fouls = const [],
    this.firstContact,
    this.pocketed = const [],
    this.assigned,
    this.eightSpotted = false,
    this.turnPasses = true,
    this.result,
    this.reason,
  });

  /// `no_contact`, `wrong_ball_first`, `no_rail`, `scratch`, `soft_break`:
  /// every foul of the shot, in the referee's order.
  final List<String> fouls;

  /// The ball the cue ball touched first; null for none.
  final int? firstContact;

  /// (ball, pocket 0–5) in the order they fell; the cue ball included.
  final List<(int, int)> pocketed;

  /// The group this shot gave the shooter; null for none.
  final PoolGroup? assigned;

  /// The 8 fell on the break and was put back on its spot.
  final bool eightSpotted;

  /// The turn went to the partner (`turn: 'other'`).
  final bool turnPasses;

  /// `win` or `loss` for the shooter, `draw`, or null while the game goes on.
  final String? result;

  /// The game's result reason when [result] is set.
  final String? reason;

  bool get isFoul => fouls.isNotEmpty;

  /// The balls that fell, the cue ball left out.
  List<int> get pocketedBalls => [
    for (final (ball, _) in pocketed)
      if (ball != poolCue) ball,
  ];

  static const Set<String> wireKeys = {
    'fouls',
    'first_contact',
    'pocketed',
    'assigned',
    'eight_spotted',
    'turn',
    'result',
    'reason',
  };

  /// Every key in its type, or a [FormatException]: a verdict the app drew
  /// from a default would tell the couple something the referee never said.
  factory PoolVerdict.fromJson(Map<String, dynamic> json) {
    final read = _Strict(json, 'verdict');
    final fouls = read.list('fouls');
    final pocketed = read.list('pocketed');
    final assigned = read.typed<String?>('assigned');
    final turn = read.typed<String>('turn');
    if (turn != 'same' && turn != 'other') {
      throw FormatException('A verdict has no turn.', turn);
    }
    return PoolVerdict(
      fouls: [
        for (final foul in fouls)
          if (foul is String)
            foul
          else
            throw FormatException('A verdict has a mistyped foul.', '$foul'),
      ],
      firstContact: read.wholeOrNull('first_contact'),
      pocketed: [
        for (final pair in pocketed)
          if (pair is List && pair.length == 2)
            (_whole(pair[0], 'pocketed'), _whole(pair[1], 'pocketed'))
          else
            throw FormatException('A verdict has a mistyped pocket.', '$pair'),
      ],
      assigned: switch (assigned) {
        null => null,
        'solids' => PoolGroup.solids,
        'stripes' => PoolGroup.stripes,
        _ => throw FormatException('A verdict has an unknown group.', assigned),
      },
      eightSpotted: read.typed<bool>('eight_spotted'),
      turnPasses: turn == 'other',
      result: read.typed<String?>('result'),
      reason: read.typed<String?>('reason'),
    );
  }
}

/// One row of `pool_shots`, as `get_pool_state` sends it.
@immutable
class PoolShotRecord {
  const PoolShotRecord({
    required this.shotNo,
    required this.userId,
    required this.input,
    required this.recording,
    required this.ballsBefore,
    required this.ballsAfter,
    required this.verdict,
  });

  /// 1 for the break.
  final int shotNo;
  final String userId;
  final PoolShotInput input;

  /// Null once the hourly sweep has trimmed it (a game that ended more than
  /// 7 days ago), or when it does not decode: the shot is then shown by its
  /// table after and its sentence, with no motion.
  final PoolRecording? recording;

  /// The table as it was before the shot (the cue ball absent while it was
  /// in hand; the shooter's `input.place` puts it down).
  final List<PoolBallAt> ballsBefore;
  final List<PoolBallAt> ballsAfter;
  final PoolVerdict verdict;

  factory PoolShotRecord.fromJson(Map<String, dynamic> json) {
    final read = _Strict(json, 'shot');
    final rawInput = read.typed<Map<dynamic, dynamic>>('input');
    final rec = read.typed<String?>('rec');
    return PoolShotRecord(
      shotNo: read.whole('shot_no'),
      userId: read.typed<String>('user_id'),
      input: PoolShotInput.fromJson(Map<String, Object?>.from(rawInput)),
      recording: rec == null ? null : _decodeOrNull(rec),
      ballsBefore: poolBallsFromJson(read.list('balls_before')),
      ballsAfter: poolBallsFromJson(read.list('balls_after')),
      verdict: PoolVerdict.fromJson(
        Map<String, dynamic>.from(read.typed<Map<dynamic, dynamic>>('verdict')),
      ),
    );
  }
}

PoolRecording? _decodeOrNull(String rec) {
  try {
    return poolDecode(base64Decode(rec));
  } on FormatException {
    return null;
  }
}

/// `[[id, x, y], …]` in id order, or a [FormatException].
List<PoolBallAt> poolBallsFromJson(List<Object?> raw) {
  final balls = [
    for (final ball in raw)
      if (ball is List && ball.length == 3)
        PoolBallAt(
          _whole(ball[0], 'balls'),
          _whole(ball[1], 'balls'),
          _whole(ball[2], 'balls'),
        )
      else
        throw FormatException('A table has a mistyped ball.', '$ball'),
  ]..sort((a, b) => a.id.compareTo(b.id));
  return List.unmodifiable(balls);
}

const Object _keep = Object();

/// A pool session as `get_pool_state` sends it, the same to both partners
/// (20270113100900).
@immutable
class PoolSession {
  PoolSession({
    required this.sessionId,
    required this.relationshipId,
    required this.status,
    required this.abandonReason,
    required this.initiatorId,
    required this.userA,
    required this.userB,
    required this.breakerId,
    required this.phase,
    required this.solidsId,
    required this.stripesId,
    required this.ballInHand,
    required List<PoolBallAt> balls,
    required this.shotNo,
    required this.turnId,
    required this.resultReason,
    required this.winnerId,
    required this.createdAt,
    required this.startedAt,
    required this.completedAt,
    required this.lastShotAt,
    required List<PoolShotRecord> shots,
  }) : balls = List.unmodifiable(
         [...balls]..sort((a, b) => a.id.compareTo(b.id)),
       ),
       shots = List.unmodifiable(
         [...shots]..sort((a, b) => a.shotNo.compareTo(b.shotNo)),
       );

  /// Every key `get_pool_state` sends.
  static const Set<String> wireKeys = {
    'session_id',
    'relationship_id',
    'status',
    'abandon_reason',
    'initiator_id',
    'user_a',
    'user_b',
    'breaker_user_id',
    'phase',
    'solids_user_id',
    'stripes_user_id',
    'ball_in_hand',
    'balls',
    'shot_no',
    'current_turn_user_id',
    'result_reason',
    'winner_user_id',
    'created_at',
    'started_at',
    'completed_at',
    'last_shot_at',
    'shots',
  };

  final String sessionId;
  final String relationshipId;

  /// invited, active, completed, abandoned.
  final String status;

  /// Why an abandoned game ended (user_initiated, invite_expired,
  /// inactivity); null otherwise.
  final String? abandonReason;
  final String initiatorId;
  final String userA;
  final String userB;

  /// Who takes the break: whoever accepted the invitation. '' when gone.
  final String breakerId;

  /// break, open or groups.
  final String phase;
  final String? solidsId;
  final String? stripesId;

  /// The player to shoot places the cue ball first; it is not in [balls].
  final bool ballInHand;

  /// The balls on the table, in id order. Unmodifiable.
  final List<PoolBallAt> balls;

  /// Shots taken.
  final int shotNo;

  /// Whose shot it is; null while invited and once over.
  final String? turnId;

  /// eight_ball, eight_early, eight_wrong_pocket, eight_foul, resignation,
  /// shot_limit; null while the game goes on.
  final String? resultReason;

  /// Null for a draw and for a game that did not finish.
  final String? winnerId;

  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? lastShotAt;

  /// The shots the read asked for (above its `after_shot`, the newest 12 at
  /// most), oldest first. Unmodifiable.
  final List<PoolShotRecord> shots;

  bool get isInvited => status == 'invited';
  bool get isActive => status == 'active';
  bool get isFinished => status == 'completed';
  bool get isAbandoned => status == 'abandoned';
  bool get isDraw => isFinished && resultReason == 'shot_limit';
  bool isMyTurn(String? userId) => userId != null && turnId == userId;

  /// [userId]'s group, or null on an open table (or for a stranger).
  PoolGroup? groupOf(String userId) {
    if (userId.isEmpty) return null;
    if (userId == solidsId) return PoolGroup.solids;
    if (userId == stripesId) return PoolGroup.stripes;
    return null;
  }

  /// [userId] is on the 8 (Spec §6): groups are set and none of theirs is
  /// on the table.
  bool onEight(String userId) {
    final group = groupOf(userId);
    if (phase != 'groups' || group == null) return false;
    return ballsLeft(group).isEmpty;
  }

  /// The balls of [group] still on the table, by number.
  List<int> ballsLeft(PoolGroup group) => [
    for (final ball in balls)
      if (poolGroupOf(ball.id) == group) ball.id,
  ];

  factory PoolSession.fromJson(Map<String, dynamic> json) => PoolSession(
    sessionId: '${json['session_id'] ?? ''}',
    relationshipId: '${json['relationship_id'] ?? ''}',
    status: '${json['status'] ?? 'invited'}',
    abandonReason: json['abandon_reason'] as String?,
    initiatorId: '${json['initiator_id'] ?? ''}',
    userA: '${json['user_a'] ?? ''}',
    userB: '${json['user_b'] ?? ''}',
    breakerId: '${json['breaker_user_id'] ?? ''}',
    phase: '${json['phase'] ?? 'break'}',
    solidsId: json['solids_user_id'] as String?,
    stripesId: json['stripes_user_id'] as String?,
    ballInHand: json['ball_in_hand'] == true,
    balls: poolBallsFromJson((json['balls'] as List?) ?? const []),
    shotNo: _asInt(json['shot_no']),
    turnId: json['current_turn_user_id'] as String?,
    resultReason: json['result_reason'] as String?,
    winnerId: json['winner_user_id'] as String?,
    createdAt:
        _asTime(json['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    startedAt: _asTime(json['started_at']),
    completedAt: _asTime(json['completed_at']),
    lastShotAt: _asTime(json['last_shot_at']),
    shots: [
      for (final shot in (json['shots'] as List?) ?? const [])
        if (shot is Map)
          PoolShotRecord.fromJson(Map<String, dynamic>.from(shot)),
    ],
  );

  /// A copy with the fields given; a nullable field given null is cleared.
  PoolSession copyWith({
    String? status,
    Object? abandonReason = _keep,
    String? phase,
    Object? solidsId = _keep,
    Object? stripesId = _keep,
    bool? ballInHand,
    List<PoolBallAt>? balls,
    int? shotNo,
    Object? turnId = _keep,
    Object? resultReason = _keep,
    Object? winnerId = _keep,
    Object? startedAt = _keep,
    Object? completedAt = _keep,
    Object? lastShotAt = _keep,
    List<PoolShotRecord>? shots,
  }) {
    T pick<T>(Object? value, T current) =>
        identical(value, _keep) ? current : value as T;
    return PoolSession(
      sessionId: sessionId,
      relationshipId: relationshipId,
      status: status ?? this.status,
      abandonReason: pick<String?>(abandonReason, this.abandonReason),
      initiatorId: initiatorId,
      userA: userA,
      userB: userB,
      breakerId: breakerId,
      phase: phase ?? this.phase,
      solidsId: pick<String?>(solidsId, this.solidsId),
      stripesId: pick<String?>(stripesId, this.stripesId),
      ballInHand: ballInHand ?? this.ballInHand,
      balls: balls ?? this.balls,
      shotNo: shotNo ?? this.shotNo,
      turnId: pick<String?>(turnId, this.turnId),
      resultReason: pick<String?>(resultReason, this.resultReason),
      winnerId: pick<String?>(winnerId, this.winnerId),
      createdAt: createdAt,
      startedAt: pick<DateTime?>(startedAt, this.startedAt),
      completedAt: pick<DateTime?>(completedAt, this.completedAt),
      lastShotAt: pick<DateTime?>(lastShotAt, this.lastShotAt),
      shots: shots ?? this.shots,
    );
  }
}

/// The referee's answer to a shot (`pool_shot_reply`, 20270113100910).
///
/// A new shot's reply carries the head as the shot left it. A repeated
/// shot's (`existing`) carries the stored verdict with the head as it is
/// now -- perhaps several shots later, perhaps after the game ended.
@immutable
class PoolShotReply {
  const PoolShotReply({
    required this.existing,
    required this.shotNo,
    required this.verdict,
    required this.phase,
    required this.ballInHand,
    required this.balls,
    required this.solidsId,
    required this.turnId,
    required this.status,
    required this.resultReason,
    required this.winnerId,
  });

  /// Every key `pool_shot_reply` builds.
  static const Set<String> wireKeys = {
    'ok',
    'existing',
    'shot_no',
    'verdict',
    'phase',
    'ball_in_hand',
    'balls',
    'solids_user_id',
    'current_turn_user_id',
    'status',
    'result_reason',
    'winner_user_id',
  };

  final bool existing;

  /// The shot's number: the one sent plus one.
  final int shotNo;
  final PoolVerdict verdict;
  final String phase;
  final bool ballInHand;
  final List<PoolBallAt> balls;
  final String? solidsId;
  final String? turnId;
  final String status;
  final String? resultReason;
  final String? winnerId;

  /// Every key the server builds must be there with its type: a missing or
  /// mistyped field throws [FormatException], never a default. `ok` must be
  /// true.
  factory PoolShotReply.fromJson(Map<String, dynamic> json) {
    final read = _Strict(json, 'shot reply');
    if (read.field('ok') != true) {
      throw const FormatException('A shot reply is not ok.');
    }
    final shotNo = read.whole('shot_no');
    if (shotNo < 1) {
      throw FormatException('A shot reply has no shot.', '$shotNo');
    }
    return PoolShotReply(
      existing: read.typed<bool>('existing'),
      shotNo: shotNo,
      verdict: PoolVerdict.fromJson(
        Map<String, dynamic>.from(read.typed<Map<dynamic, dynamic>>('verdict')),
      ),
      phase: read.typed<String>('phase'),
      ballInHand: read.typed<bool>('ball_in_hand'),
      balls: poolBallsFromJson(read.list('balls')),
      solidsId: read.typed<String?>('solids_user_id'),
      turnId: read.typed<String?>('current_turn_user_id'),
      status: read.typed<String>('status'),
      resultReason: read.typed<String?>('result_reason'),
      winnerId: read.typed<String?>('winner_user_id'),
    );
  }
}

/// A refusal from the pool server.
///
/// [message] is always the app's own sentence for [code], never the text
/// the server sent: a server message can be a raw Postgres error. A code
/// this app does not know is [unknownCode].
@immutable
class PoolApiError implements Exception {
  const PoolApiError({required this.code, required this.message});

  /// A refusal with no code this app knows.
  const PoolApiError.unknown()
    : code = unknownCode,
      message = PoolStrings.somethingWentWrong;

  static const String unknownCode = 'UNKNOWN';

  final String code;
  final String message;

  factory PoolApiError.fromJson(Map<String, dynamic> json) {
    final code = json['code'];
    final sentence = code is String ? PoolStrings.serverRefusal(code) : null;
    if (sentence == null) return const PoolApiError.unknown();
    return PoolApiError(code: code as String, message: sentence);
  }

  @override
  String toString() => message;
}

/// Reads one server object strictly: a missing or mistyped key is a
/// [FormatException] naming [what].
class _Strict {
  _Strict(this.json, this.what);

  final Map<String, dynamic> json;
  final String what;

  Object? field(String key) {
    if (!json.containsKey(key)) {
      throw FormatException('A $what has no $key.');
    }
    return json[key];
  }

  T typed<T>(String key) {
    final value = field(key);
    if (value is! T) {
      throw FormatException('A $what has a mistyped $key.', '$value');
    }
    return value;
  }

  List<Object?> list(String key) => typed<List<dynamic>>(key);

  int whole(String key) => _whole(field(key), key);

  int? wholeOrNull(String key) {
    final value = field(key);
    return value == null ? null : _whole(value, key);
  }
}

/// An integer, or a double with no fraction (JSON from some clients);
/// anything else is a [FormatException].
int _whole(Object? value, String key) {
  if (value is int) return value;
  if (value is double && value == value.truncateToDouble()) {
    return value.toInt();
  }
  throw FormatException('$key is not a whole number.', '$value');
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
