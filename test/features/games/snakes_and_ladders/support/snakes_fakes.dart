import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/state/snakes_provider.dart';
import 'package:attune/features/games/snakes_and_ladders/services/snakes_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../platform/support/controlled_live.dart';

/// A second implementation of the server, written with the SQL open.
///
/// The shorthands, as the research names them:
/// - `schema`: `20260935100000_snakes_and_ladders_schema.sql`
/// - `rpcs`: `20260935110000_snakes_and_ladders_rpcs.sql`
/// - `bounce`: `20260935150000_snakes_bounce_fidelity.sql`
/// - `final`: `20260935160000_snakes_final_hardening.sql`
/// - `chapter_reads`: `20261018110200_chapter_reads.sql`

/// The viewer of every fake game, unless told otherwise: the relationship's
/// `user_b`.
const String snakesMe = 'me';

/// The viewer's partner: the relationship's `user_a`.
const String snakesPartner = 'ama-id';

/// Their relationship.
const String snakesRelationship = 'rel-1';

/// Board `v1` (`schema:36-50`), as `snakes_boards.features` holds it.
const Map<int, int> snakesV1Ladders = {
  2: 38,
  4: 14,
  9: 31,
  21: 42,
  28: 84,
  36: 44,
  51: 67,
  71: 91,
  80: 99,
};
const Map<int, int> snakesV1Snakes = {
  16: 6,
  47: 26,
  49: 11,
  56: 53,
  62: 19,
  64: 60,
  87: 24,
  93: 73,
  95: 75,
  98: 78,
};

/// When the fake's clock reads zero: what `created_at` is written against.
final DateTime snakesEpoch = DateTime.utc(2026, 11, 28, 12);

/// One row of `game_session_rounds` (`schema:141-163`, `bounce:11-12`), and
/// when it was written on the fake's clock.
@immutable
class SnakesFactRoll {
  const SnakesFactRoll({
    required this.round,
    required this.player,
    required this.die,
    required this.from,
    required this.rolledTo,
    required this.movedTo,
    required this.kind,
    this.bounced = false,
    this.at = const Duration(minutes: -10),
  });

  final int round;
  final String player;
  final int die;
  final int from;
  final int rolledTo;
  final int movedTo;

  /// `movement_kind`: normal, bounce, ladder or snake.
  final String kind;
  final bool bounced;

  /// On the fake's clock ([FakeSnakesGateway.now]).
  final Duration at;

  /// The row as `get_snakes_session_state` sends it (`bounce:265-275`).
  Map<String, dynamic> get json => {
    'round_number': round,
    'active_partner_id': player,
    'die_roll': die,
    'moved_from': from,
    'rolled_to': rolledTo,
    'moved_to': movedTo,
    'movement_kind': kind,
    'did_bounce': bounced,
    'created_at': snakesEpoch.add(at).toIso8601String(),
  };
}

/// The fake's own port of `snakes_resolve_move` (`bounce:14-60`), never a
/// function in `lib/`: past 100 the token turns back by the excess and the
/// kind is `bounce`; then at most one feature at the square reached, which
/// overwrites the kind (did_bounce stays).
({int rolledTo, int movedTo, String kind, bool bounced}) snakesResolve(
  int from,
  int die,
) {
  final target = from + die;
  var kind = 'normal';
  var bounced = false;
  final int rolled;
  if (target > 100) {
    rolled = 100 - (target - 100);
    bounced = true;
    kind = 'bounce';
  } else {
    rolled = target;
  }
  var dest = rolled;
  if (snakesV1Ladders.containsKey(rolled)) {
    dest = snakesV1Ladders[rolled]!;
    kind = 'ladder';
  } else if (snakesV1Snakes.containsKey(rolled)) {
    dest = snakesV1Snakes[rolled]!;
    kind = 'snake';
  }
  return (rolledTo: rolled, movedTo: dest, kind: kind, bounced: bounced);
}

const Object _keep = Object();

/// What has happened to one game, as `game_sessions` and
/// `game_session_rounds` hold it.
///
/// [userA] and [userB] are the relationship's own (`bounce:290-291`), sent
/// to both partners alike: left out, the partner is `user_a` and the viewer
/// `user_b`, so a screen that takes `userA` for the viewer fails its tests.
/// Times are on the fake's clock ([FakeSnakesGateway.now]): [createdAt]
/// minus that clock is how long ago it was created; the last roll's
/// [SnakesFactRoll.at] (or [startedAt]) is its last activity.
@immutable
class SnakesFacts {
  const SnakesFacts({
    this.sessionId = 's1',
    this.relationshipId = snakesRelationship,
    this.userA = snakesPartner,
    this.userB = snakesMe,
    this.initiatorId = snakesPartner,
    this.status = 'active',
    this.positionA = 0,
    this.positionB = 0,
    this.boardVersion = 'v1',
    this.currentRound = 1,
    this.currentTurn = snakesMe,
    this.winner,
    this.rolls = const [],
    this.createdAt = const Duration(hours: -1),
    this.startedAt = const Duration(minutes: -30),
    this.completedAt,
  });

  /// An invitation of [from]'s, as `snakes_create_session` makes it
  /// (`final:208-224`): both at 0, round 1, no turn, no start.
  const SnakesFacts.invited({
    String from = snakesPartner,
    this.sessionId = 's1',
    this.relationshipId = snakesRelationship,
    this.userA = snakesPartner,
    this.userB = snakesMe,
    this.boardVersion = 'v1',
    this.createdAt = const Duration(hours: -1),
  }) : initiatorId = from,
       status = 'invited',
       positionA = 0,
       positionB = 0,
       currentRound = 1,
       currentTurn = null,
       winner = null,
       rolls = const [],
       startedAt = null,
       completedAt = null;

  final String sessionId;
  final String relationshipId;
  final String userA;
  final String userB;

  /// Who sent the invitation.
  final String initiatorId;

  /// invited, active, completed, abandoned.
  final String status;
  final int positionA;
  final int positionB;

  /// `game_sessions.board_version`. Null: no board -- a game the generic
  /// invite made (D15). It still reads with `v1` (`bounce:292`).
  final String? boardVersion;

  /// The next roll's number.
  final int currentRound;
  final String? currentTurn;
  final String? winner;

  /// Every roll, oldest first.
  final List<SnakesFactRoll> rolls;
  final Duration createdAt;
  final Duration? startedAt;
  final Duration? completedAt;

  bool get isOver => status == 'completed' || status == 'abandoned';
  bool get isOpen => status == 'invited' || status == 'active';

  /// `COALESCE(max(rounds.created_at), started_at, created_at)`
  /// (`final:114-125`, `:401-405`).
  Duration get lastActivity {
    if (rolls.isNotEmpty) {
      return rolls.map((roll) => roll.at).reduce((a, b) => a > b ? a : b);
    }
    return startedAt ?? createdAt;
  }

  bool isMember(String? account) =>
      account != null && (account == userA || account == userB);

  SnakesFacts copyWith({
    String? sessionId,
    String? initiatorId,
    String? status,
    int? positionA,
    int? positionB,
    int? currentRound,
    Object? currentTurn = _keep,
    Object? winner = _keep,
    List<SnakesFactRoll>? rolls,
    Duration? createdAt,
    Object? startedAt = _keep,
    Object? completedAt = _keep,
  }) => SnakesFacts(
    sessionId: sessionId ?? this.sessionId,
    relationshipId: relationshipId,
    userA: userA,
    userB: userB,
    initiatorId: initiatorId ?? this.initiatorId,
    status: status ?? this.status,
    positionA: positionA ?? this.positionA,
    positionB: positionB ?? this.positionB,
    boardVersion: boardVersion,
    currentRound: currentRound ?? this.currentRound,
    currentTurn:
        identical(currentTurn, _keep)
            ? this.currentTurn
            : currentTurn as String?,
    winner: identical(winner, _keep) ? this.winner : winner as String?,
    rolls: rolls ?? this.rolls,
    createdAt: createdAt ?? this.createdAt,
    startedAt:
        identical(startedAt, _keep) ? this.startedAt : startedAt as Duration?,
    completedAt:
        identical(completedAt, _keep)
            ? this.completedAt
            : completedAt as Duration?,
  );

  /// The same game with each die of [dice] rolled in turn, as the server
  /// would move it (`final:441-480`), each roll [spacing] after the last
  /// from [startAt]. Rolls stop at a win.
  SnakesFacts after(
    List<int> dice, {
    Duration startAt = const Duration(minutes: -20),
    Duration spacing = const Duration(seconds: 5),
  }) {
    var facts = this;
    var at = startAt;
    for (final die in dice) {
      if (facts.status != 'active') break;
      facts = facts.rolled(facts.currentTurn ?? userB, die, at);
      at += spacing;
    }
    return facts;
  }

  /// [player] rolls [die] at [at]: one rounds row, the token moved, then
  /// the turn passed and the round moved on, or the game completed
  /// (`final:441-480`). No check: the gateway checks.
  SnakesFacts rolled(String player, int die, Duration at) {
    final isA = player == userA;
    final from = isA ? positionA : positionB;
    final move = snakesResolve(from, die);
    final round = currentRound < 1 ? 1 : currentRound;
    final row = SnakesFactRoll(
      round: round,
      player: player,
      die: die,
      from: from,
      rolledTo: move.rolledTo,
      movedTo: move.movedTo,
      kind: move.kind,
      bounced: move.bounced,
      at: at,
    );
    final won = move.movedTo == 100;
    final partner = isA ? userB : userA;
    return copyWith(
      positionA: isA ? move.movedTo : positionA,
      positionB: isA ? positionB : move.movedTo,
      rolls: [...rolls, row],
      status: won ? 'completed' : status,
      winner: won ? player : winner,
      currentTurn: won ? null : partner,
      currentRound: won ? round : round + 1,
      completedAt: won ? at : completedAt,
    );
  }

  /// What `get_snakes_session_state` sends (`bounce:283-299`), the same for
  /// either partner: no key says who asked. The board is `v1`'s features
  /// even with no board version (`bounce:259-260`, `:292`); `rounds` is the
  /// last twenty, oldest first (`bounce:262-281`); `current_round` at least
  /// 1 (`bounce:294`).
  Map<String, dynamic> get payload {
    final sorted = [...rolls]..sort((a, b) => a.round.compareTo(b.round));
    final recent =
        sorted.length > 20 ? sorted.sublist(sorted.length - 20) : sorted;
    return {
      'session_id': sessionId,
      'relationship_id': relationshipId,
      'initiator_id': initiatorId,
      'status': status,
      'user_a': userA,
      'user_b': userB,
      'position_a': positionA,
      'position_b': positionB,
      'board_version': boardVersion ?? 'v1',
      'board': {
        'ladders': {
          for (final entry in snakesV1Ladders.entries)
            '${entry.key}': entry.value,
        },
        'snakes': {
          for (final entry in snakesV1Snakes.entries)
            '${entry.key}': entry.value,
        },
      },
      'current_round': currentRound < 1 ? 1 : currentRound,
      'current_turn_user_id': currentTurn,
      'winner_user_id': winner,
      'created_at': snakesEpoch.add(createdAt).toIso8601String(),
      'rounds': [for (final roll in recent) roll.json],
    };
  }
}

/// What `get_snakes_session_state` sends for [facts] (`bounce:283-299`).
Map<String, dynamic> snakesPayload(SnakesFacts facts) => facts.payload;

/// [snakesPayload], parsed as the app parses it.
SnakesSession snakesSession([SnakesFacts facts = const SnakesFacts()]) =>
    SnakesSession.fromJson(snakesPayload(facts));

/// [facts] read for [viewer].
SnakesReading snakesReading(SnakesFacts facts, {String viewer = snakesMe}) =>
    SnakesReading(session: snakesSession(facts), viewerId: viewer);

/// A refusal as `snakes_error` words it (`rpcs:12-31`); only its code is
/// read.
SnakesApiError snakesRefusal(String code) =>
    SnakesApiError(code: code, message: 'server sentence for $code');

/// One call made to [FakeSnakesGateway], with what it was handed.
typedef SnakesGatewayCall =
    ({
      String name,
      String? sessionId,
      String? relationshipId,
      String? idempotencyKey,
      int? round,
      String? caller,
      String? whileStatus,
    });

/// The server, and the account the phone is signed in as.
///
/// - Every game is kept ([games], oldest first, by session id): a finished
///   or ended game stays readable after the next is made, as
///   `game_sessions` rows do. [game] is the newest.
/// - Each call answers as the server does for whoever [signedIn] is at the
///   moment the call is made, and refuses in the server's order with its
///   codes. A member is either of the relationship's `user_a` / `user_b`.
/// - The clock ([now]) stands still unless a test moves it.
/// - The die comes from [dice], a queue the test fills.
/// - [log] records every call; [holdNext] answers the next call of a name
///   on a [Completer] the test made (the server acts when the call is made;
///   only the reply is slow); [failNext] throws on the next call of a name,
///   by default before the server acts (a refusal, or a request that never
///   arrived), with `applied: true` after it (a reply lost). A second hold
///   or failure for a name before the first is used throws;
///   [verifyAllUsed] throws when one was never used.
/// - What the server does that is not modelled: the chapter gate
///   (`chapter_reads:325-406`: a closed chapter answers FORBIDDEN -- sign
///   in as a stranger for it), the write guard's raw exception
///   (`chapter_reads:267-306`), the cron sweep, and `abandon_snakes_on_
///   relationship_change` (`final:56-88`: set the status yourself).
class FakeSnakesGateway implements SnakesGateway {
  FakeSnakesGateway({SnakesFacts? game = const SnakesFacts()}) {
    this.game = game;
  }

  static const Set<String> names = {
    'createSession',
    'acceptSession',
    'declineSession',
    'rollDie',
    'getState',
    'getActiveSession',
  };

  /// Every game the server holds, oldest first, by session id.
  final Map<String, SnakesFacts> games = {};

  /// The newest game. Null: none.
  SnakesFacts? get game => games.isEmpty ? null : games.values.last;
  set game(SnakesFacts? value) {
    if (value == null) {
      if (games.isNotEmpty) games.remove(games.keys.last);
      return;
    }
    games
      ..remove(value.sessionId)
      ..[value.sessionId] = value;
  }

  /// Puts [value] back in its place, keeping the order of [games].
  void _put(SnakesFacts value) => games[value.sessionId] = value;

  /// `relationships`: each one's own `user_a` and `user_b`.
  final Map<String, ({String userA, String userB})> relationships = {
    snakesRelationship: (userA: snakesPartner, userB: snakesMe),
  };

  /// Relationships that are no longer active, or whose chat is archived.
  final Set<String> endedRelationships = {};

  /// Who is signed in on the phone, which is who the server takes the
  /// caller to be. [snakesOverrides] sets it; change it to switch account.
  String? signedIn = snakesMe;

  /// The server's clock. Stands still unless a test moves it.
  Duration now = Duration.zero;

  /// The faces the server's `random()` will give, in order.
  final List<int> dice = [];

  /// Other games of the couple (any game type) created in the last hour:
  /// the hourly limit counts them all (`final:200-206`).
  int otherGamesThisHour = 0;

  /// False: no board is offered (`final:208-215`).
  bool boardAvailable = true;

  /// Every raw reply `snakes_roll_die` sent, in order.
  final List<Map<String, dynamic>> rollReplies = [];

  /// Every account the couple was asked for, in order.
  final List<String> coupleReads = [];
  bool coupleReadsFail = false;

  /// Every partner id a name was asked for, in order.
  final List<String> nameReads = [];

  /// Completed games the server holds besides [games], newest first.
  final List<SnakesPastGame> pastGames = [];
  final List<({String relationshipId, int limit})> pastReads = [];
  bool pastReadsFail = false;

  /// Every wait snakesWaitProvider was asked for, in order.
  final List<Duration> waits = [];

  /// The id of the next game create makes (s2, s3, …).
  String nextSessionId = 's2';

  /// Runs as each call is made, after its own hold and failure were taken
  /// (so it may set the next call's), before it is answered.
  void Function(String name)? onCall;

  final List<SnakesGatewayCall> log = [];
  List<String> get calls => [for (final call in log) call.name];
  int count(String name) {
    _known(name);
    return calls.where((call) => call == name).length;
  }

  /// The keys create was handed, in order.
  List<String> get createKeys => [
    for (final call in log)
      if (call.name == 'createSession') call.idempotencyKey!,
  ];

  final Map<String, Completer<void>> _holds = {};
  final Map<String, ({Object error, bool applied})> _failures = {};
  final Map<String, String> _keys = {};

  void holdNext(String name, Completer<void> completer) {
    _known(name);
    if (_holds.containsKey(name)) {
      throw StateError('A $name is already held and has not been called.');
    }
    _holds[name] = completer;
  }

  void failNext(String name, Object error, {bool applied = false}) {
    _known(name);
    if (_failures.containsKey(name)) {
      throw StateError('A $name failure is already set and not yet used.');
    }
    _failures[name] = (error: error, applied: applied);
  }

  /// Throws when a hold or a failure was set and never used, or a die was
  /// queued and never rolled: the call the test meant to stand in for, or
  /// the roll it meant to happen, never did.
  void verifyAllUsed() {
    if (_holds.isEmpty && _failures.isEmpty && dice.isEmpty) return;
    throw StateError(
      'Never used: holds ${_holds.keys.toList()}, '
      'failures ${_failures.keys.toList()}, dice $dice.',
    );
  }

  void _known(String name) {
    if (!names.contains(name)) {
      throw ArgumentError.value(name, 'name', 'not a SnakesGateway call');
    }
  }

  Future<T> _call<T>(
    String name,
    T Function(String? caller) answer, {
    String? sessionId,
    String? relationshipId,
    String? idempotencyKey,
    int? round,
    String? whileStatus,
  }) async {
    final caller = signedIn;
    log.add((
      name: name,
      sessionId: sessionId,
      relationshipId: relationshipId,
      idempotencyKey: idempotencyKey,
      round: round,
      caller: caller,
      whileStatus: whileStatus,
    ));
    final failure = _failures.remove(name);
    final held = _holds.remove(name);
    onCall?.call(name);
    T? result;
    Object? refusal;
    if (failure == null || failure.applied) {
      try {
        result = answer(caller);
      } catch (error) {
        refusal = error;
      }
    }
    if (held != null) await held.future;
    if (failure != null) throw failure.error;
    if (refusal != null) throw refusal;
    return result as T;
  }

  /// The couple of [account] as `relationships` holds it: its active,
  /// unarchived relationship and the other member.
  SnakesCouple? coupleOf(String account) {
    for (final entry in relationships.entries) {
      if (endedRelationships.contains(entry.key)) continue;
      final pair = entry.value;
      if (pair.userA == account) {
        return SnakesCouple(relationshipId: entry.key, partnerId: pair.userB);
      }
      if (pair.userB == account) {
        return SnakesCouple(relationshipId: entry.key, partnerId: pair.userA);
      }
    }
    return null;
  }

  bool _activeMember(String caller, String relationshipId) {
    if (endedRelationships.contains(relationshipId)) return false;
    final pair = relationships[relationshipId];
    return pair != null && (pair.userA == caller || pair.userB == caller);
  }

  /// `expire_snakes_for_relationship` (`final:100-128`): an invitation 48
  /// hours old, or an active game whose last activity is 24 hours old, is
  /// abandoned with no turn.
  void _expire(String relationshipId) {
    for (final held in games.values.toList()) {
      if (held.relationshipId != relationshipId) continue;
      final stale =
          (held.status == 'invited' &&
              held.createdAt < now - const Duration(hours: 48)) ||
          (held.status == 'active' &&
              held.lastActivity < now - const Duration(hours: 24));
      if (stale) _put(held.copyWith(status: 'abandoned', currentTurn: null));
    }
  }

  /// The couple's newest invited or active game, by created_at.
  SnakesFacts? _openFor(String relationshipId) {
    SnakesFacts? newest;
    for (final held in games.values) {
      if (held.relationshipId != relationshipId || !held.isOpen) continue;
      if (newest == null || held.createdAt >= newest.createdAt) newest = held;
    }
    return newest;
  }

  /// The couple's completed games in [games], newest first, then
  /// [pastGames].
  List<SnakesPastGame> completedOf(String relationshipId) {
    final done = [
      for (final held in games.values)
        if (held.relationshipId == relationshipId && held.status == 'completed')
          held,
    ]..sort(
      (a, b) => (b.completedAt ?? b.createdAt).compareTo(
        a.completedAt ?? a.createdAt,
      ),
    );
    return [
      for (final held in done)
        SnakesPastGame(
          sessionId: held.sessionId,
          completedAt: snakesEpoch.add(held.completedAt ?? held.createdAt),
        ),
      ...pastGames,
    ];
  }

  /// The checks `get_snakes_session_state` and the writes open with:
  /// signed in, the session exists, the caller is a member.
  SnakesFacts _member(String? caller, String sessionId) {
    if (caller == null) throw snakesRefusal('UNAUTHORIZED');
    final held = games[sessionId];
    if (held == null) throw snakesRefusal('NOT_FOUND');
    if (!held.isMember(caller)) throw snakesRefusal('FORBIDDEN');
    return held;
  }

  /// `get_snakes_session_state` (`bounce:229-301`): UNAUTHORIZED,
  /// NOT_FOUND, FORBIDDEN, else the payload -- of a game in any status. It
  /// is STABLE: it sweeps nothing.
  @override
  Future<SnakesSession> getState(String sessionId) => _call(
    'getState',
    sessionId: sessionId,
    (caller) => SnakesSession.fromJson(_member(caller, sessionId).payload),
  );

  /// `get_active_snakes_session` (`final:232-271`): UNAUTHORIZED; FORBIDDEN
  /// unless a member of an active, unarchived relationship; stale games
  /// expired; the newest invited or active game's whole payload, else
  /// `{session_id: null}` (read as null by the service).
  @override
  Future<SnakesSession?> getActiveSession(String relationshipId) =>
      _call('getActiveSession', relationshipId: relationshipId, (caller) {
        if (caller == null) throw snakesRefusal('UNAUTHORIZED');
        if (!_activeMember(caller, relationshipId)) {
          throw snakesRefusal('FORBIDDEN');
        }
        _expire(relationshipId);
        final open = _openFor(relationshipId);
        return open == null ? null : SnakesSession.fromJson(open.payload);
      });

  /// `snakes_create_session` (`final:133-230`), in its order:
  /// UNAUTHORIZED; a blank or over-long key INVALID_INPUT; not a member of
  /// an active, unarchived relationship FORBIDDEN; a known key replays its
  /// session whatever its status (another relationship's key FORBIDDEN);
  /// stale games expired; the couple's open game, without the key kept;
  /// five game sessions of the couple created in the last hour (any game)
  /// RATE_LIMITED; no board INVALID_INPUT; else a new invitation from the
  /// caller, both at 0, round 1, and the key kept.
  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) => _call(
    'createSession',
    relationshipId: relationshipId,
    idempotencyKey: idempotencyKey,
    (caller) {
      if (caller == null) throw snakesRefusal('UNAUTHORIZED');
      if (idempotencyKey.trim().isEmpty || idempotencyKey.length > 200) {
        throw snakesRefusal('INVALID_INPUT');
      }
      if (!_activeMember(caller, relationshipId)) {
        throw snakesRefusal('FORBIDDEN');
      }
      final replay = _keys[idempotencyKey];
      if (replay != null) {
        if (games[replay]!.relationshipId != relationshipId) {
          throw snakesRefusal('FORBIDDEN');
        }
        return replay;
      }
      _expire(relationshipId);
      final open = _openFor(relationshipId);
      if (open != null) return open.sessionId;
      final recent =
          games.values
              .where(
                (held) =>
                    held.relationshipId == relationshipId &&
                    held.createdAt > now - const Duration(hours: 1),
              )
              .length +
          otherGamesThisHour;
      if (recent >= 5) throw snakesRefusal('RATE_LIMITED');
      if (!boardAvailable) throw snakesRefusal('INVALID_INPUT');
      final pair = relationships[relationshipId]!;
      final made = nextSessionId;
      nextSessionId = 's${int.parse(made.substring(1)) + 1}';
      game = SnakesFacts.invited(
        from: caller,
        sessionId: made,
        relationshipId: relationshipId,
        userA: pair.userA,
        userB: pair.userB,
        createdAt: now,
      );
      return _keys[idempotencyKey] = made;
    },
  );

  /// `snakes_accept_session` (`final:273-326`): UNAUTHORIZED; NOT_FOUND;
  /// FORBIDDEN; active is success; not invited, the relationship not
  /// active, or 48 hours old SESSION_EXPIRED (an invitation abandoned on
  /// the spot); the sender FORBIDDEN; else active, started, the turn the
  /// accepter's.
  @override
  Future<void> acceptSession(String sessionId) =>
      _call('acceptSession', sessionId: sessionId, (caller) {
        final held = _member(caller, sessionId);
        if (held.status == 'active') return;
        if (held.status != 'invited' ||
            endedRelationships.contains(held.relationshipId) ||
            held.createdAt < now - const Duration(hours: 48)) {
          if (held.status == 'invited') {
            _put(held.copyWith(status: 'abandoned', currentTurn: null));
          }
          throw snakesRefusal('SESSION_EXPIRED');
        }
        if (held.initiatorId == caller) throw snakesRefusal('FORBIDDEN');
        _put(
          held.copyWith(
            status: 'active',
            startedAt: held.startedAt ?? now,
            currentTurn: caller,
          ),
        );
      });

  /// With no [whileStatus]: `snakes_decline_session` (`rpcs:253-292`):
  /// UNAUTHORIZED; NOT_FOUND; FORBIDDEN; already over is success; else
  /// abandoned with no turn -- WHATEVER the status was, for either member.
  /// It checks no status.
  ///
  /// With one: `snakes_end_session` (`20261201100040`), in its order:
  /// UNAUTHORIZED; not 'invited' or 'active' INVALID_INPUT; NOT_FOUND;
  /// FORBIDDEN; abandoned is success (`existing: true`), unchanged; a
  /// status other than [whileStatus] (completed included) STATE_CHANGED,
  /// unchanged; else abandoned with no turn. Recorded as `declineSession`
  /// either way, with [whileStatus]. Not modelled: abandon_reason and
  /// abandoned_at (no read sends them), and the write guard's raw
  /// exception for a couple paused or ended (use [failNext]).
  @override
  Future<void> declineSession(String sessionId, {String? whileStatus}) =>
      _call('declineSession', sessionId: sessionId, whileStatus: whileStatus, (
        caller,
      ) {
        if (whileStatus != null) {
          if (caller == null) throw snakesRefusal('UNAUTHORIZED');
          if (whileStatus != 'invited' && whileStatus != 'active') {
            throw snakesRefusal('INVALID_INPUT');
          }
          final held = _member(caller, sessionId);
          if (held.status == 'abandoned') return;
          if (held.status != whileStatus) {
            throw snakesRefusal('STATE_CHANGED');
          }
          _put(held.copyWith(status: 'abandoned', currentTurn: null));
          return;
        }
        final held = _member(caller, sessionId);
        if (held.isOver) return;
        _put(held.copyWith(status: 'abandoned', currentTurn: null));
      });

  /// `snakes_roll_die` (`final:328-499`), its thirteen checks in order:
  /// UNAUTHORIZED; a round under 1 INVALID_INPUT; NOT_FOUND; FORBIDDEN; a
  /// stored roll of this player for this round answered again
  /// (`:375-395`, before every check below); the relationship not active
  /// SESSION_EXPIRED; an active game idle 24 hours abandoned and
  /// SESSION_EXPIRED; a roll of this player in the last second
  /// RATE_LIMITED; completed GAME_OVER; not active SESSION_EXPIRED; not
  /// the caller's turn NOT_YOUR_TURN; another round than the current
  /// INVALID_INPUT; no board NOT_FOUND. Then the roll (`:441-480`) and the
  /// reply (`:483-497`).
  @override
  Future<SnakesRollReply> rollDie({
    required String sessionId,
    required int roundNumber,
  }) => _call('rollDie', sessionId: sessionId, round: roundNumber, (caller) {
    if (caller == null) throw snakesRefusal('UNAUTHORIZED');
    if (roundNumber < 1) throw snakesRefusal('INVALID_INPUT');
    final held = _member(caller, sessionId);

    final stored = held.rolls.where(
      (roll) => roll.round == roundNumber && roll.player == caller,
    );
    if (stored.isNotEmpty) {
      final roll = stored.first;
      final json = <String, dynamic>{
        'ok': true,
        'existing': true,
        'die_roll': roll.die,
        'moved_from': roll.from,
        'rolled_to': roll.rolledTo,
        'moved_to': roll.movedTo,
        'movement_kind': roll.kind,
        'did_bounce': roll.bounced,
        'round_number': roundNumber,
        'position_a': held.positionA,
        'position_b': held.positionB,
        'current_turn_user_id': held.currentTurn,
        'winner_user_id': held.winner,
        // `v_session.winner_user_id = v_user`: SQL null while nobody has
        // won (`:393`).
        'won': held.winner == null ? null : held.winner == caller,
      };
      rollReplies.add(json);
      return SnakesRollReply.fromJson(json, playerId: caller);
    }

    if (endedRelationships.contains(held.relationshipId)) {
      throw snakesRefusal('SESSION_EXPIRED');
    }
    if (held.status == 'active' &&
        held.lastActivity < now - const Duration(hours: 24)) {
      _put(held.copyWith(status: 'abandoned', currentTurn: null));
      throw snakesRefusal('SESSION_EXPIRED');
    }
    if (held.rolls.any(
      (roll) =>
          roll.player == caller && roll.at > now - const Duration(seconds: 1),
    )) {
      throw snakesRefusal('RATE_LIMITED');
    }
    if (held.status == 'completed') throw snakesRefusal('GAME_OVER');
    if (held.status != 'active') throw snakesRefusal('SESSION_EXPIRED');
    if (held.currentTurn != caller) throw snakesRefusal('NOT_YOUR_TURN');
    final current = held.currentRound < 1 ? 1 : held.currentRound;
    if (roundNumber != current) throw snakesRefusal('INVALID_INPUT');
    if (held.boardVersion != 'v1') throw snakesRefusal('NOT_FOUND');

    if (dice.isEmpty) {
      throw StateError('The fake server was asked for a die: fill dice.');
    }
    final die = dice.removeAt(0);
    final next = held.rolled(caller, die, now);
    _put(next);
    final roll = next.rolls.last;
    final json = <String, dynamic>{
      'ok': true,
      'existing': false,
      'die_roll': roll.die,
      'moved_from': roll.from,
      'rolled_to': roll.rolledTo,
      'moved_to': roll.movedTo,
      'movement_kind': roll.kind,
      'did_bounce': roll.bounced,
      'round_number': roundNumber,
      'position_a': next.positionA,
      'position_b': next.positionB,
      'current_turn_user_id': next.currentTurn,
      'winner_user_id': next.winner,
      'won': roll.movedTo == 100,
    };
    rollReplies.add(json);
    return SnakesRollReply.fromJson(json, playerId: caller);
  });
}

/// A Supabase client nothing may use: a read that slips past the overrides
/// fails rather than reaching Supabase.
class _NoClient extends Fake implements SupabaseClient {}

/// Snakes and Ladders' providers, answered by [gateway].
///
/// Gives: the gateway; who is signed in now (a closure over
/// [FakeSnakesGateway.signedIn], set here to [signedIn] -- change it to
/// switch account); the couple ([FakeSnakesGateway.coupleOf], failing while
/// [FakeSnakesGateway.coupleReadsFail]); the partner's name ([partnerName]
/// for anyone, or, given [partnerNames], each id's own); the past games
/// ([FakeSnakesGateway.completedOf], limited);
/// the wait (recorded in [FakeSnakesGateway.waits], instant, and moving
/// the server's clock by the time waited); and the live
/// stream of every session, through [live] when given.
///
/// Does NOT override snakesReadingProvider or snakesStandingProvider: their
/// bodies stay under test. Call [FakeSnakesGateway.verifyAllUsed] in a
/// tearDown.
List<Override> snakesOverrides({
  required FakeSnakesGateway gateway,
  String? signedIn = snakesMe,
  String? partnerName = 'Ama',
  Map<String, String?>? partnerNames,
  ControlledLive? live,
}) {
  gateway.signedIn = signedIn;
  return [
    snakesClientProvider.overrideWithValue(_NoClient()),
    snakesGatewayProvider.overrideWithValue(gateway),
    snakesSignedInNowProvider.overrideWithValue(() => gateway.signedIn),
    // A seeded die: a throw tumbles the same way every run.
    snakesDieRandomProvider.overrideWithValue(math.Random(7)),
    snakesCoupleProvider.overrideWith((ref, userId) async {
      gateway.coupleReads.add(userId);
      if (gateway.coupleReadsFail) throw Exception('offline');
      return gateway.coupleOf(userId);
    }),
    snakesPartnerNameProvider.overrideWith((ref, partnerId) async {
      gateway.nameReads.add(partnerId);
      final names = partnerNames;
      return names == null ? partnerName : names[partnerId];
    }),
    snakesPastGamesReaderProvider.overrideWithValue((
      relationshipId, {
      int limit = SnakesTiming.pastGames,
    }) async {
      gateway.pastReads.add((relationshipId: relationshipId, limit: limit));
      if (gateway.pastReadsFail) throw Exception('offline');
      return gateway.completedOf(relationshipId).take(limit).toList();
    }),
    snakesWaitProvider.overrideWithValue((duration) async {
      // The time waited passes on the server too: the limiter's second is
      // over after the app's 1,100 ms, as it is for the real one.
      gateway.waits.add(duration);
      gateway.now += duration;
    }),
    if (live != null) live.override,
  ];
}
