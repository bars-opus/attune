import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/state/pool_provider.dart';
import 'package:attune/features/games/pool/services/pool_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// `get_pool_state(session, 1)` as `attune_spec3a` answered it on
/// 2026-12-16 (20270113100900/100910, applied there; written in a
/// transaction that was rolled back): A invited, B accepted and broke with
/// the fixture's break, then A shot (the recording is the fixture's
/// jaw_rattle_soft, the verdict a hand-made scratch). Lesson 5: the parser
/// is checked field by field against the server's real reply.
const String stateLiteral = r'''
{"balls": [[1, 0, 5557], [2, 2438, -17181], [4, -1383, 10630], [5, 6901,
7373], [6, -6372, 181], [7, 0, 13831], [8, 0, 8733], [9, 6372, 181], [10,
-2438, -17181], [11, 6625, 6139], [12, -6901, 7373], [13, 1383, 10630],
[14, -4373, 6917], [15, 4373, 6917]], "phase": "open",
"shots": [{"rec": "UDgBAfQDAgABPAMCAAQP8wMDAAAKAA0AAACuAqTPaABz/Z/MzwBb+K7JMgGK8+bGowEj7sjDEwLi6L/AfgL14+e98ALP3u66OQOR2w+5PAN62/y4XgPX2yS4tAOE3Bq28wP93Ky0",
"input": {"aim": [120, 1000], "call": null, "spin": [0, -200],
"place": null, "power": 640}, "shot_no": 2,
"user_id": "00000000-0000-0000-0000-0000000b8901",
"verdict": {"turn": "other", "fouls": ["scratch"], "reason": null,
"result": null, "assigned": null, "pocketed": [[3, 4], [0, 1]],
"eight_spotted": false, "first_contact": 3}, "balls_after": [[1, 0, 5557],
[2, 2438, -17181], [4, -1383, 10630], [5, 6901, 7373], [6, -6372, 181], [7,
0, 13831], [8, 0, 8733], [9, 6372, 181], [10, -2438, -17181], [11, 6625,
6139], [12, -6901, 7373], [13, 1383, 10630], [14, -4373, 6917], [15, 4373,
6917]], "balls_before": [[0, 0, -13446], [1, 0, 5557], [2, 2438, -17181],
[3, -6625, 6139], [4, -1383, 10630], [5, 6901, 7373], [6, -6372, 181], [7,
0, 13831], [8, 0, 8733], [9, 6372, 181], [10, -2438, -17181], [11, 6625,
6139], [12, -6901, 7373], [13, 1383, 10630], [14, -4373, 6917], [15, 4373,
6917]]}], "status": "active",
"user_a": "00000000-0000-0000-0000-0000000b8901",
"user_b": "00000000-0000-0000-0000-0000000b8902", "shot_no": 2,
"created_at": "2026-12-16T05:43:35.5034+00:00",
"session_id": "ac43387c-826f-43b2-91e7-7c6c32b0e53c",
"started_at": "2026-12-16T05:43:35.5034+00:00", "ball_in_hand": true,
"completed_at": null,
"initiator_id": "00000000-0000-0000-0000-0000000b8901",
"last_shot_at": "2026-12-16T05:43:35.5034+00:00", "result_reason": null,
"abandon_reason": null, "solids_user_id": null, "winner_user_id": null,
"breaker_user_id": "00000000-0000-0000-0000-0000000b8902",
"relationship_id": "00000000-0000-0000-0000-0000000b89e1",
"stripes_user_id": null,
"current_turn_user_id": "00000000-0000-0000-0000-0000000b8902"}''';

/// `pool_apply_shot`'s reply to A's shot above (pool_shot_reply), as the
/// same run answered it.
const String replyLiteral = r'''
{"ok": true, "balls": [[1, 0, 5557], [2, 2438, -17181], [4, -1383, 10630],
[5, 6901, 7373], [6, -6372, 181], [7, 0, 13831], [8, 0, 8733], [9, 6372,
181], [10, -2438, -17181], [11, 6625, 6139], [12, -6901, 7373], [13, 1383,
10630], [14, -4373, 6917], [15, 4373, 6917]], "phase": "open",
"status": "active", "shot_no": 2, "verdict": {"turn": "other",
"fouls": ["scratch"], "reason": null, "result": null, "assigned": null,
"pocketed": [[3, 4], [0, 1]], "eight_spotted": false, "first_contact": 3},
"existing": false, "ball_in_hand": true, "result_reason": null,
"solids_user_id": null, "winner_user_id": null,
"current_turn_user_id": "00000000-0000-0000-0000-0000000b8902"}''';

/// The viewer of every fake game, unless told otherwise: the relationship's
/// `user_b`.
const String poolMe = 'me';

/// The viewer's partner: the relationship's `user_a`.
const String poolPartner = 'partner';

/// Their relationship.
const String poolRelationship = 'rel-1';

/// `pool_error(code)` as it is sent, run through the app's parser.
PoolApiError poolRefusal(String code) => PoolApiError.fromJson({
  'error': true,
  'code': code,
  'message': 'The server sentence, never shown.',
});

/// One shot made by the real engine on [balls] (the cue ball placed at
/// `input.place` when given): the input and the bytes the app sends.
({PoolShotInput input, Uint8List bytes, PoolRecording recording})
poolEngineShot(List<PoolBallAt> balls, PoolShotInput input) {
  final shot = poolSimulate(balls: balls, input: input);
  return (
    input: input,
    bytes: poolEncode(shot.recording),
    recording: shot.recording,
  );
}

/// The break from the head spot, full power, straight up the table.
const PoolShotInput poolBreakInput = PoolShotInput(
  place: (0, -12000),
  aimX: 0,
  aimY: 1,
  power: 1000,
  spinA: 0,
  spinB: 0,
);

/// One row of `pool_shots`.
class PoolFakeShot {
  PoolFakeShot({
    required this.shotNo,
    required this.userId,
    required this.input,
    required this.rec,
    required this.ballsBefore,
    required this.ballsAfter,
    required this.verdict,
  });

  final int shotNo;
  final String userId;
  final Map<String, Object?> input;

  /// Base64; null once trimmed.
  String? rec;

  final List<PoolBallAt> ballsBefore;
  final List<PoolBallAt> ballsAfter;
  final Map<String, Object?> verdict;
}

List<List<int>> _wireBalls(List<PoolBallAt> balls) => [
  for (final b in [...balls]..sort((p, q) => p.id.compareTo(q.id)))
    [b.id, b.x, b.y],
];

/// A verdict as rules.ts writes it (Spec §5).
Map<String, Object?> poolVerdictJson(PoolVerdict v) => {
  'fouls': [...v.fouls],
  'first_contact': v.firstContact,
  'pocketed': [
    for (final (ball, pocket) in v.pocketed) [ball, pocket],
  ],
  'assigned': v.assigned?.name,
  'eight_spotted': v.eightSpotted,
  'turn': v.turnPasses ? 'other' : 'same',
  'result': v.result,
  'reason': v.reason,
};

/// One game as `game_sessions` holds it (20270113100900's columns).
class PoolFakeGame {
  PoolFakeGame({
    required this.sessionId,
    this.relationshipId = poolRelationship,
    this.status = 'active',
    this.abandonReason,
    this.initiatorId = poolPartner,
    this.breakerId = poolMe,
    this.phase = 'break',
    this.solidsId,
    this.ballInHand = true,
    List<PoolBallAt>? balls,
    this.shotNo = 0,
    String? turnId = poolMe,
    this.resultReason,
    this.winnerId,
  }) : balls = balls ?? PoolTable.sevenFoot.rack(),
       turnId = status == 'active' ? turnId : null;

  final String sessionId;
  final String relationshipId;
  String status;
  String? abandonReason;
  final String initiatorId;
  final String breakerId;
  String phase;
  String? solidsId;
  bool ballInHand;
  List<PoolBallAt> balls;
  int shotNo;
  String? turnId;
  String? resultReason;
  String? winnerId;

  /// 14 days with no shot have passed (`pool_inactivity()`).
  bool lapsed = false;
  final List<PoolFakeShot> shots = [];

  bool isMember(String userId, ({String userA, String userB}) pair) =>
      pair.userA == userId || pair.userB == userId;

  /// `get_pool_state(session, after_shot)`, key for key (20270113100900):
  /// the newest 12 shots above [afterShot], ascending.
  Map<String, dynamic> stateJson({
    required ({String userA, String userB}) pair,
    int afterShot = 0,
  }) {
    final above = [
      for (final shot in shots)
        if (shot.shotNo > afterShot) shot,
    ];
    final newest = above.length > 12 ? above.sublist(above.length - 12) : above;
    String? stripes;
    if (solidsId == pair.userA) stripes = pair.userB;
    if (solidsId == pair.userB) stripes = pair.userA;
    const t = '2026-12-16T10:00:00+00:00';
    return {
      'session_id': sessionId,
      'relationship_id': relationshipId,
      'status': status,
      'abandon_reason': abandonReason,
      'initiator_id': initiatorId,
      'user_a': pair.userA,
      'user_b': pair.userB,
      'breaker_user_id': breakerId,
      'phase': phase,
      'solids_user_id': solidsId,
      'stripes_user_id': stripes,
      'ball_in_hand': ballInHand,
      'balls': _wireBalls(balls),
      'shot_no': shotNo,
      'current_turn_user_id': turnId,
      'result_reason': resultReason,
      'winner_user_id': winnerId,
      'created_at': t,
      'started_at': status == 'invited' ? null : t,
      'completed_at': status == 'completed' ? t : null,
      'last_shot_at': shots.isEmpty ? null : t,
      'shots': [
        for (final shot in newest)
          {
            'shot_no': shot.shotNo,
            'user_id': shot.userId,
            'input': shot.input,
            'rec': shot.rec,
            'balls_before': _wireBalls(shot.ballsBefore),
            'balls_after': _wireBalls(shot.ballsAfter),
            'verdict': shot.verdict,
          },
      ],
    };
  }

  /// `pool_shot_reply(session, shot_no, existing)` (20270113100910).
  Map<String, dynamic> replyJson(int no, {required bool existing}) {
    final shot = shots.firstWhere((s) => s.shotNo == no);
    return {
      'ok': true,
      'existing': existing,
      'shot_no': no,
      'verdict': shot.verdict,
      'phase': phase,
      'ball_in_hand': ballInHand,
      'balls': _wireBalls(balls),
      'solids_user_id': solidsId,
      'current_turn_user_id': turnId,
      'status': status,
      'result_reason': resultReason,
      'winner_user_id': winnerId,
    };
  }
}

/// A second implementation of the pool referee, written with the SQL and
/// the edge function open (20270113100900/100910, `pool-shot/handler.ts`).
/// It refuses what the server refuses, in the server's order and with its
/// codes; the rules are not judged here: each shot takes the next scripted
/// verdict ([verdicts]; none: no foul, the turn passes), and the table
/// after is the recording's end.
///
/// - Every answer, refusals included, is the server's JSON run through the
///   app's own `fromJson` ([stateReplies], [shotReplies] keep the JSON).
/// - Switches, each for the next call of any method: [failNext] throws
///   before the server acts (a send that never arrived); [loseNextReplies]
///   lets the server act and then loses the reply; [hold] answers once a
///   [Completer] completes (the server acts when the call is made).
/// - The partner acts with [partnerShoots], [partnerAccepts] and
///   [partnerResigns]: the server's own path, not recorded as calls.
/// - Not modelled: the 48-hour invitation lapse, the hourly sweep, the
///   recording trim (set a shot's `rec` to null), sanity checks
///   (BAD_RECORDING: [failNext] it), the pushes.
class FakePoolReferee implements PoolGateway {
  FakePoolReferee({PoolFakeGame? game}) {
    final first = game ?? PoolFakeGame(sessionId: 's1');
    games[first.sessionId] = first;
  }

  static const Set<String> names = {
    'createSession',
    'acceptSession',
    'endSession',
    'resign',
    'getState',
    'getActiveSession',
    'sendShot',
  };

  /// Every game, oldest first, by session id.
  final Map<String, PoolFakeGame> games = {};

  /// The newest game.
  PoolFakeGame get game => games.values.last;

  final Map<String, ({String userA, String userB})> relationships = {
    poolRelationship: (userA: poolPartner, userB: poolMe),
  };

  /// Relationships no longer active, or whose chat is archived.
  final Set<String> endedRelationships = {};

  /// Who is signed in on the phone: the server takes the caller to be them.
  String? signedIn = poolMe;
  void actAs(String? userId) => signedIn = userId;

  /// The verdicts the next shots get, in order.
  final List<PoolVerdict> verdicts = [];

  /// The lapse writer fails (pool_lapse_session): a lapsed game answers
  /// SESSION_EXPIRED and stays active until a sweep.
  bool lapseWriterDown = false;

  /// Other games of the couple created in the last hour.
  int otherGamesThisHour = 0;
  String nextSessionId = 's2';
  final Map<String, String> _keys = {};

  final List<Map<String, dynamic>> stateReplies = [];
  final List<Map<String, dynamic>> shotReplies = [];

  final List<({String name, String? caller, Map<String, Object?> args})> log =
      [];
  List<String> get calls => [for (final call in log) call.name];
  int count(String name) {
    if (!names.contains(name)) {
      throw ArgumentError.value(name, 'name', 'not a PoolGateway call');
    }
    return calls.where((call) => call == name).length;
  }

  /// The bodies of every sendShot, in order.
  List<({int shotNo, PoolShotInput input, Uint8List recording})> get sent => [
    for (final call in log)
      if (call.name == 'sendShot')
        (
          shotNo: call.args['shotNo']! as int,
          input: call.args['input']! as PoolShotInput,
          recording: call.args['recording']! as Uint8List,
        ),
  ];

  Object? _failure;
  int _lose = 0;
  Completer<void>? _hold;

  /// The next call throws [error] before the server acts.
  void failNext(Object error) {
    if (_failure != null) throw StateError('A failure is already set.');
    _failure = error;
  }

  /// The next [count] calls are acted on, and their replies lost (a
  /// [TimeoutException] each).
  void loseNextReplies(int count) {
    if (count < 1) throw ArgumentError.value(count, 'count');
    _lose += count;
  }

  /// The next call is acted on at once and answered when [completer]
  /// completes.
  void hold(Completer<void> completer) {
    if (_hold != null) throw StateError('A hold is already set.');
    _hold = completer;
  }

  /// Throws when a switch was set and never used.
  void verifyAllUsed() {
    if (_failure == null && _lose == 0 && _hold == null) return;
    throw StateError(
      'Never used: failure $_failure, lost replies $_lose, hold '
      '${_hold != null}.',
    );
  }

  Future<T> _call<T>(
    String name,
    Map<String, Object?> args,
    T Function(String? caller) answer,
  ) async {
    final caller = signedIn;
    log.add((name: name, caller: caller, args: args));
    final failure = _failure;
    _failure = null;
    final held = _hold;
    _hold = null;
    final lost = failure == null && _lose > 0;
    if (lost) _lose -= 1;
    T? result;
    Object? refusal;
    if (failure == null) {
      try {
        result = answer(caller);
      } on PoolApiError catch (error) {
        refusal = error;
      }
    }
    if (held != null) await held.future;
    if (failure != null) throw failure;
    if (lost) throw TimeoutException('The reply to $name was lost.');
    if (refusal != null) throw refusal;
    return result as T;
  }

  // ------------------------------------------------------------------
  // The server's checks.
  // ------------------------------------------------------------------

  bool _activeMember(String caller, String relationshipId) {
    if (endedRelationships.contains(relationshipId)) return false;
    final pair = relationships[relationshipId];
    return pair != null && (pair.userA == caller || pair.userB == caller);
  }

  ({String userA, String userB}) _pair(PoolFakeGame g) =>
      relationships[g.relationshipId]!;

  PoolFakeGame _member(String? caller, String sessionId) {
    if (caller == null) throw poolRefusal('UNAUTHORIZED');
    final g = games[sessionId];
    if (g == null) throw poolRefusal('NOT_FOUND');
    if (!g.isMember(caller, _pair(g))) throw poolRefusal('FORBIDDEN');
    return g;
  }

  String _partnerOf(PoolFakeGame g, String userId) {
    final pair = _pair(g);
    return pair.userA == userId ? pair.userB : pair.userA;
  }

  void _abandon(PoolFakeGame g, String reason) {
    g
      ..status = 'abandoned'
      ..abandonReason = reason
      ..turnId = null;
  }

  // ------------------------------------------------------------------
  // The calls.
  // ------------------------------------------------------------------

  /// `pool_create_session` (100900): the key's game; the couple's open
  /// game; RATE_LIMITED at five games in the hour; else a new invitation by
  /// the caller, the other member to break, the rack, ball in hand.
  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) => _call(
    'createSession',
    {'relationshipId': relationshipId, 'idempotencyKey': idempotencyKey},
    (caller) {
      if (caller == null) throw poolRefusal('UNAUTHORIZED');
      if (!_activeMember(caller, relationshipId)) {
        throw poolRefusal('FORBIDDEN');
      }
      final keyed = _keys[idempotencyKey];
      if (keyed != null) return keyed;
      for (final g in games.values.toList().reversed) {
        if (g.relationshipId == relationshipId &&
            (g.status == 'invited' || g.status == 'active')) {
          return g.sessionId;
        }
      }
      if (otherGamesThisHour >= 5) throw poolRefusal('RATE_LIMITED');
      final id = nextSessionId;
      nextSessionId = 's${int.parse(id.substring(1)) + 1}';
      final pair = relationships[relationshipId]!;
      games[id] = PoolFakeGame(
        sessionId: id,
        relationshipId: relationshipId,
        status: 'invited',
        initiatorId: caller,
        breakerId: pair.userA == caller ? pair.userB : pair.userA,
        turnId: null,
      );
      _keys[idempotencyKey] = id;
      otherGamesThisHour++;
      return id;
    },
  );

  void _accept(String? caller, String sessionId) {
    final g = _member(caller, sessionId);
    if (g.status == 'active') return;
    if (g.status != 'invited' ||
        endedRelationships.contains(g.relationshipId)) {
      if (g.status == 'invited') _abandon(g, 'user_initiated');
      throw poolRefusal('SESSION_EXPIRED');
    }
    if (g.initiatorId == caller) throw poolRefusal('FORBIDDEN');
    g
      ..status = 'active'
      ..turnId = g.breakerId;
  }

  /// `pool_accept_session` (100900): joining an active game is success; a
  /// game that is not an invitation SESSION_EXPIRED; the inviter FORBIDDEN;
  /// else active with the breaker to shoot.
  @override
  Future<void> acceptSession(String sessionId) => _call('acceptSession', {
    'sessionId': sessionId,
  }, (caller) => _accept(caller, sessionId));

  /// `pool_end_session` (100900): abandoned already is success; another
  /// status STATE_CHANGED; active from shot 2 RESIGN_INSTEAD.
  @override
  Future<void> endSession(String sessionId, {required String whileStatus}) =>
      _call(
        'endSession',
        {'sessionId': sessionId, 'whileStatus': whileStatus},
        (caller) {
          if (caller == null) throw poolRefusal('UNAUTHORIZED');
          if (whileStatus != 'invited' && whileStatus != 'active') {
            throw poolRefusal('INVALID_INPUT');
          }
          final g = _member(caller, sessionId);
          if (g.status == 'abandoned') return;
          if (g.status != whileStatus) throw poolRefusal('STATE_CHANGED');
          if (whileStatus == 'active' && g.shotNo >= 2) {
            throw poolRefusal('RESIGN_INSTEAD');
          }
          _abandon(g, 'user_initiated');
        },
      );

  void _resign(String? caller, String sessionId) {
    final g = _member(caller, sessionId);
    _playing(g);
    if (g.shotNo < 2) throw poolRefusal('STATE_CHANGED');
    g
      ..status = 'completed'
      ..winnerId = _partnerOf(g, caller!)
      ..resultReason = 'resignation'
      ..turnId = null;
  }

  /// The checks every write in play makes, in the server's order: the
  /// couple's chapter, completed, not active, lapsed (abandoned here).
  void _playing(PoolFakeGame g) {
    if (endedRelationships.contains(g.relationshipId)) {
      throw poolRefusal('SESSION_EXPIRED');
    }
    if (g.status == 'completed') throw poolRefusal('GAME_OVER');
    if (g.status != 'active') throw poolRefusal('SESSION_EXPIRED');
    if (g.lapsed) {
      if (!lapseWriterDown) _abandon(g, 'inactivity');
      throw poolRefusal('SESSION_EXPIRED');
    }
  }

  /// `pool_resign` (100910): before shot 2 STATE_CHANGED; else completed,
  /// the partner the winner, `resignation`.
  @override
  Future<void> resign(String sessionId) => _call('resign', {
    'sessionId': sessionId,
  }, (caller) => _resign(caller, sessionId));

  /// `get_pool_state` (100900).
  @override
  Future<PoolSession> getState(String sessionId, {int afterShot = 0}) => _call(
    'getState',
    {'sessionId': sessionId, 'afterShot': afterShot},
    (caller) {
      if (caller == null) throw poolRefusal('UNAUTHORIZED');
      if (afterShot < 0) throw poolRefusal('INVALID_INPUT');
      final g = games[sessionId];
      if (g == null) throw poolRefusal('NOT_FOUND');
      if (!g.isMember(caller, _pair(g)) ||
          endedRelationships.contains(g.relationshipId)) {
        throw poolRefusal('FORBIDDEN');
      }
      final json = g.stateJson(pair: _pair(g), afterShot: afterShot);
      stateReplies.add(json);
      return PoolSession.fromJson(json);
    },
  );

  /// `get_active_pool_session` (100900): lapsed games are ended first.
  @override
  Future<PoolSession?> getActiveSession(String relationshipId) =>
      _call('getActiveSession', {'relationshipId': relationshipId}, (caller) {
        if (caller == null) throw poolRefusal('UNAUTHORIZED');
        if (!_activeMember(caller, relationshipId)) {
          throw poolRefusal('FORBIDDEN');
        }
        for (final g in games.values) {
          if (g.relationshipId == relationshipId &&
              g.status == 'active' &&
              g.lapsed) {
            _abandon(g, 'inactivity');
          }
        }
        for (final g in games.values.toList().reversed) {
          if (g.relationshipId == relationshipId &&
              (g.status == 'invited' || g.status == 'active')) {
            final json = g.stateJson(pair: _pair(g));
            stateReplies.add(json);
            return PoolSession.fromJson(json);
          }
        }
        return null;
      });

  /// `pool-shot` (handler.ts, then pool_shot_context and pool_apply_shot):
  /// the body (INVALID_INPUT) → UNAUTHORIZED → NOT_FOUND → FORBIDDEN → the
  /// same bytes at the same number by the same player: `existing` → the
  /// playing checks → STALE_SHOT → NOT_YOUR_TURN → place exactly with ball
  /// in hand, legal where it lands, call exactly on the 8 (INVALID_INPUT)
  /// → written.
  @override
  Future<PoolShotReply> sendShot({
    required String sessionId,
    required int shotNo,
    required PoolShotInput input,
    required Uint8List recording,
  }) => _call(
    'sendShot',
    {
      'sessionId': sessionId,
      'shotNo': shotNo,
      'input': input,
      'recording': recording,
    },
    (caller) {
      final json = _shoot(caller, sessionId, shotNo, input, recording);
      shotReplies.add(json);
      return PoolShotReply.fromJson(json);
    },
  );

  Map<String, dynamic> _shoot(
    String? caller,
    String sessionId,
    int shotNo,
    PoolShotInput input,
    Uint8List bytes,
  ) {
    if (shotNo < 0 || shotNo > 10000 || input.problem != null) {
      throw poolRefusal('INVALID_INPUT');
    }
    final PoolRecording recording;
    try {
      recording = poolDecode(bytes);
    } on FormatException {
      throw poolRefusal('INVALID_INPUT');
    }
    final rec = base64Encode(bytes);
    final g = _member(caller, sessionId);
    for (final stored in g.shots) {
      if (stored.shotNo == shotNo + 1 &&
          stored.userId == caller &&
          stored.rec == rec) {
        return g.replyJson(shotNo + 1, existing: true);
      }
    }
    _playing(g);
    if (g.shotNo != shotNo) throw poolRefusal('STALE_SHOT');
    if (g.turnId != caller) throw poolRefusal('NOT_YOUR_TURN');
    final place = input.place;
    if ((place != null) != g.ballInHand) throw poolRefusal('INVALID_INPUT');
    var before = g.balls;
    if (place != null) {
      if (PoolTable.sevenFoot.placementProblem(
            place,
            before,
            headOnly: g.phase == 'break',
          ) !=
          null) {
        throw poolRefusal('INVALID_INPUT');
      }
      before = [
        for (final b in before)
          if (b.id != poolCue) b,
        PoolBallAt(poolCue, place.$1, place.$2),
      ];
    }
    final session = PoolSession.fromJson(g.stateJson(pair: _pair(g)));
    final onEight = session.onEight(caller!);
    if (onEight && input.call == null) throw poolRefusal('INVALID_INPUT');
    final stored = PoolShotInput(
      place: input.place,
      aimX: input.aimX,
      aimY: input.aimY,
      power: input.power,
      spinA: input.spinA,
      spinB: input.spinB,
      call: onEight ? input.call : null,
    );

    final verdict =
        verdicts.isEmpty ? const PoolVerdict() : verdicts.removeAt(0);
    final after = recording.ballsAfter(before);
    final partner = _partnerOf(g, caller);
    g.shots.add(
      PoolFakeShot(
        shotNo: shotNo + 1,
        userId: caller,
        input: stored.toJson(),
        rec: rec,
        ballsBefore: g.balls,
        ballsAfter: after,
        verdict: poolVerdictJson(verdict),
      ),
    );
    g
      ..balls = after
      ..shotNo = shotNo + 1
      ..ballInHand = verdict.isFoul
      ..phase =
          verdict.assigned != null
              ? 'groups'
              : (g.phase == 'break' ? 'open' : g.phase);
    if (verdict.assigned != null) {
      g.solidsId = verdict.assigned == PoolGroup.solids ? caller : partner;
    }
    final result = verdict.result;
    if (result != null) {
      g
        ..status = 'completed'
        ..resultReason = verdict.reason
        ..winnerId = switch (result) {
          'win' => caller,
          'loss' => partner,
          _ => null,
        }
        ..turnId = null;
    } else {
      g.turnId = verdict.turnPasses ? partner : caller;
    }
    return g.replyJson(shotNo + 1, existing: false);
  }

  T _asPartner<T>(String action, T Function(String partner) run) {
    final partner = _partnerOf(game, poolMe);
    try {
      return run(partner);
    } on PoolApiError catch (error) {
      throw StateError(
        'The server refused the partner\'s $action: '
        '${error.code}',
      );
    }
  }

  /// The partner takes [input] with the real engine on the table as it is,
  /// and the next scripted verdict ([verdict] first when given).
  PoolShotReply partnerShoots(PoolShotInput input, {PoolVerdict? verdict}) {
    final g = game;
    if (verdict != null) verdicts.insert(0, verdict);
    final shot = poolEngineShot(g.balls, input);
    return _asPartner(
      'shot',
      (partner) => PoolShotReply.fromJson(
        _shoot(partner, g.sessionId, g.shotNo, input, shot.bytes),
      ),
    );
  }

  /// The partner joins the newest game.
  void partnerAccepts() =>
      _asPartner('accept', (partner) => _accept(partner, game.sessionId));

  /// The partner resigns the newest game.
  void partnerResigns() =>
      _asPartner('resignation', (partner) => _resign(partner, game.sessionId));
}

/// A Supabase client nothing may use: a read that slips past the overrides
/// fails rather than reaching Supabase.
class _NoClient extends Fake implements SupabaseClient {}

/// The pool providers, answered by [referee] (or by [via], a test's
/// stand-in that passes through to it); signs the fake in as [signedIn].
/// The couple, the partner's name ([partnerName]) and Past games are read
/// from the fake; [prefs] is the phone's storage (the seen number, the
/// switches).
List<Override> poolOverrides({
  required FakePoolReferee referee,
  required SharedPreferences prefs,
  String? signedIn = poolMe,
  String? partnerName = 'Ama',
  PoolGateway? via,
}) {
  referee.signedIn = signedIn;
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    poolClientProvider.overrideWithValue(_NoClient()),
    poolGatewayProvider.overrideWithValue(via ?? referee),
    poolSignedInNowProvider.overrideWithValue(() => referee.signedIn),
    poolCoupleProvider.overrideWith((ref, userId) async {
      for (final entry in referee.relationships.entries) {
        if (referee.endedRelationships.contains(entry.key)) continue;
        final pair = entry.value;
        if (pair.userA == userId) {
          return PoolCouple(relationshipId: entry.key, partnerId: pair.userB);
        }
        if (pair.userB == userId) {
          return PoolCouple(relationshipId: entry.key, partnerId: pair.userA);
        }
      }
      return null;
    }),
    poolPartnerNameProvider.overrideWith((ref, partnerId) async => partnerName),
    poolPastGamesReaderProvider.overrideWithValue((
      relationshipId, {
      int limit = PoolTiming.pastGames,
    }) async {
      final done = [
        for (final g in referee.games.values.toList().reversed)
          if (g.relationshipId == relationshipId && g.status == 'completed')
            PoolPastGame(
              sessionId: g.sessionId,
              completedAt: DateTime.utc(2026, 12, 16),
              winnerId: g.winnerId,
              reason: g.resultReason,
            ),
      ];
      return done.take(limit).toList();
    }),
  ];
}
