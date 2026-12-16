import 'dart:async';

import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/state/chess_provider.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A second implementation of the chess server, written with the SQL and
/// the edge function open, the rules judged by the Dart engine.
///
/// The shorthands:
/// - `800`: `20270113100800_chess_schema_and_sessions.sql`
/// - `810`: `20270113100810_chess_moves_referee.sql`
/// - `820`: `20270113100820_chess_resign_and_draws.sql`
/// - `handler`: `supabase/functions/chess-move/handler.ts`
/// - `rules`: `supabase/functions/chess-move/rules.ts`

/// The viewer of every fake game, unless told otherwise: the relationship's
/// `user_b`.
const String chessMe = 'me';

/// The viewer's partner: the relationship's `user_a`.
const String chessPartner = 'ama-id';

/// Their relationship.
const String chessRelationship = 'rel-1';

/// `chess_start_fen()` and `chess_start_key()` (`800:237-247`).
const String chessFakeStartFen =
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
const String chessFakeStartKey =
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -';

/// `chess_inactivity()` (`800:251-255`) and `chess_move_rule_halfmoves()`
/// (`810:127-131`).
const Duration chessFakeInactivity = Duration(days: 14);
const int chessFakeMoveRule = 150;

/// When the fake's clock reads zero: what every time is written against.
final DateTime chessEpoch = DateTime.utc(2026, 12, 14, 12);

/// A time on the fake's clock as Postgres writes a timestamptz in jsonb.
String chessFakeTime(Duration at) {
  final time = chessEpoch.add(at);
  final whole = time.toIso8601String().substring(0, 19);
  final micros = time.millisecond * 1000 + time.microsecond;
  if (micros == 0) return '$whole+00:00';
  final fraction = '$micros'.padLeft(6, '0').replaceFirst(RegExp(r'0+$'), '');
  return '$whole.$fraction+00:00';
}

/// `chess_error`'s sentences (`800:257-284`). Only the code is read.
const Map<String, String> _sentences = {
  'UNAUTHORIZED': 'Please sign in to play games.',
  'INVALID_INPUT': 'Invalid value provided.',
  'NOT_FOUND': 'Game session not found.',
  'FORBIDDEN': "You don't have access to this game.",
  'RATE_LIMITED': 'Slow down a moment.',
  'SESSION_EXPIRED': 'This session expired. Start a new game.',
  'GAME_OVER': 'This game has already finished.',
  'NOT_YOUR_TURN': "It's not your turn yet.",
  'STALE_MOVE': 'The board has changed. Look at it again before you move.',
  'ILLEGAL_MOVE': 'That move is not allowed.',
  'STATE_CHANGED': 'This game has changed. Look at it again.',
  'RESIGN_INSTEAD': 'This game has begun. You can resign or offer a draw.',
  'NO_DRAW_OFFER': 'There is no draw offer to answer.',
  'DRAW_OFFER_OPEN': 'A draw offer is already open.',
  'DRAW_OFFER_TOO_SOON': 'Play a little more before you offer another draw.',
};

/// `chess_error(code)` as it is sent, run through the app's parser.
ChessApiError chessRefusal(String code) => ChessApiError.fromJson({
  'error': true,
  'code': code,
  'message': _sentences[code] ?? 'Something went wrong. Please try again.',
});

/// What the rules library says of one legal move (`rules:46-63`): its SAN,
/// the FEN after it, the repetition key and the outcome.
@immutable
class ChessJudged {
  const ChessJudged({
    required this.uci,
    required this.san,
    required this.fenAfter,
    required this.positionKey,
    required this.outcome,
  });

  final String uci;
  final String san;
  final String fenAfter;
  final String positionKey;

  /// null, checkmate, stalemate or insufficient_material.
  final String? outcome;
}

/// `judgeMove` (`rules:46-63`) with the Dart engine: null when [uci] is
/// not a legal move of [fen] (a promotion piece on an ordinary move is not).
///
/// The FEN's en passant field is the key's: chess.js 1.x writes the square
/// only when an en passant capture is legal.
ChessJudged? chessJudge(String fen, String uci) {
  final position = ChessPosition.fromFen(fen);
  final move = chessMoveFromUci(position, uci);
  if (move == null) return null;
  final after = chessPlay(position, move);
  final key = chessPositionKey(after);
  final fields = after.toFen().split(' ');
  fields[3] = key.split(' ')[3];
  final verdict = chessVerdict(after);
  return ChessJudged(
    uci: move.uci,
    san: chessFakeSan(position, move),
    fenAfter: fields.join(' '),
    positionKey: key,
    outcome: switch (verdict) {
      ChessVerdict.playing => null,
      ChessVerdict.checkmate => 'checkmate',
      ChessVerdict.stalemate => 'stalemate',
      ChessVerdict.insufficientMaterial => 'insufficient_material',
    },
  );
}

/// Standard algebraic notation for [move] of [position], as chess.js
/// writes it: `e4`, `Nf3`, `exd5`, `Nbd2`, `O-O`, `e8=Q+`, `Qh4#`.
String chessFakeSan(ChessPosition position, ChessMove move) {
  final out = StringBuffer();
  if (move.isCastleKingSide) {
    out.write('O-O');
  } else if (move.isCastleQueenSide) {
    out.write('O-O-O');
  } else if (move.piece == ChessKind.pawn) {
    if (move.isCapture) out.write('${chessSquareName(move.from)[0]}x');
    out.write(chessSquareName(move.to));
    if (move.promotion != null) {
      out.write('=${move.promotion!.letter.toUpperCase()}');
    }
  } else {
    out.write(move.piece.letter.toUpperCase());
    final rivals = [
      for (final other in chessLegalMoves(position))
        if (other.piece == move.piece &&
            other.to == move.to &&
            other.from != move.from)
          other.from,
    ];
    if (rivals.isNotEmpty) {
      final sameFile = rivals.any((f) => chessFile(f) == chessFile(move.from));
      final sameRank = rivals.any((f) => chessRank(f) == chessRank(move.from));
      final name = chessSquareName(move.from);
      if (!sameFile) {
        out.write(name[0]);
      } else if (!sameRank) {
        out.write(name[1]);
      } else {
        out.write(name);
      }
    }
    if (move.isCapture) out.write('x');
    out.write(chessSquareName(move.to));
  }
  final after = chessPlay(position, move);
  if (chessInCheck(after)) {
    out.write(chessVerdict(after) == ChessVerdict.checkmate ? '#' : '+');
  }
  return '$out';
}

/// One row of `chess_moves` (`800`, the table), and when it was written on
/// the fake's clock.
@immutable
class ChessFactMove {
  const ChessFactMove({
    required this.ply,
    required this.player,
    required this.uci,
    required this.san,
    required this.fenAfter,
    required this.positionKey,
    this.at = const Duration(minutes: -10),
  });

  final int ply;
  final String player;
  final String uci;
  final String san;
  final String fenAfter;
  final String positionKey;

  /// On the fake's clock ([FakeChessGateway.now]).
  final Duration at;

  /// The row as `get_chess_state` sends it (`800:641-650`).
  Map<String, dynamic> get json => {
    'ply': ply,
    'user_id': player,
    'uci': uci,
    'san': san,
    'fen_after': fenAfter,
  };
}

const Object _keep = Object();

/// What has happened to one game, as `game_sessions` and `chess_moves`
/// hold it.
///
/// Left out, the partner is `user_a` and the viewer `user_b`; the default
/// game is the viewer's first: the viewer invited, so the viewer is White
/// (Decision 6), the partner joined, and it is the viewer's move at ply 0.
@immutable
class ChessFacts {
  const ChessFacts({
    this.sessionId = 's1',
    this.relationshipId = chessRelationship,
    this.userA = chessPartner,
    this.userB = chessMe,
    this.initiatorId = chessMe,
    this.status = 'active',
    this.abandonReason,
    this.whiteId = chessMe,
    this.fen = chessFakeStartFen,
    this.ply = 0,
    this.currentTurn = chessMe,
    this.result,
    this.reason,
    this.winner,
    this.drawOfferedBy,
    this.drawOfferPly,
    this.moves = const [],
    this.createdAt = const Duration(hours: -1),
    this.startedAt = const Duration(minutes: -30),
    this.completedAt,
  });

  /// An invitation of [from]'s, as `chess_create_session` makes it
  /// (`800:462-471`): the start position, ply 0, no turn, no start. White
  /// is the member who will accept it (Decision 6, `830`).
  const ChessFacts.invited({
    String from = chessPartner,
    String? white,
    this.sessionId = 's1',
    this.relationshipId = chessRelationship,
    this.userA = chessPartner,
    this.userB = chessMe,
    this.createdAt = const Duration(hours: -1),
  }) : initiatorId = from,
       whiteId = white ?? (from == userA ? userB : userA),
       status = 'invited',
       abandonReason = null,
       fen = chessFakeStartFen,
       ply = 0,
       currentTurn = null,
       result = null,
       reason = null,
       winner = null,
       drawOfferedBy = null,
       drawOfferPly = null,
       moves = const [],
       startedAt = null,
       completedAt = null;

  final String sessionId;
  final String relationshipId;
  final String userA;
  final String userB;
  final String initiatorId;

  /// invited, active, completed, abandoned.
  final String status;

  /// user_initiated, invite_expired, inactivity, …; null unless abandoned.
  final String? abandonReason;
  final String whiteId;
  final String fen;
  final int ply;
  final String? currentTurn;

  /// `chess_result`: white, black, draw.
  final String? result;

  /// `chess_result_reason`, as the wire writes it.
  final String? reason;
  final String? winner;
  final String? drawOfferedBy;
  final int? drawOfferPly;

  /// Every move, by ply.
  final List<ChessFactMove> moves;
  final Duration createdAt;
  final Duration? startedAt;
  final Duration? completedAt;

  String get blackId => whiteId == userA ? userB : userA;
  bool get isOpen => status == 'invited' || status == 'active';

  String partnerOf(String account) => account == userA ? userB : userA;

  bool isMember(String? account) =>
      account != null && (account == userA || account == userB);

  /// `COALESCE(max(chess_moves.created_at), started_at, created_at)`
  /// (`810:216-221`).
  Duration get lastActivity {
    if (moves.isNotEmpty) {
      return moves.map((move) => move.at).reduce((a, b) => a > b ? a : b);
    }
    return startedAt ?? createdAt;
  }

  ChessFacts copyWith({
    String? sessionId,
    String? initiatorId,
    String? status,
    Object? abandonReason = _keep,
    String? whiteId,
    String? fen,
    int? ply,
    Object? currentTurn = _keep,
    Object? result = _keep,
    Object? reason = _keep,
    Object? winner = _keep,
    Object? drawOfferedBy = _keep,
    Object? drawOfferPly = _keep,
    List<ChessFactMove>? moves,
    Duration? createdAt,
    Object? startedAt = _keep,
    Object? completedAt = _keep,
  }) {
    T pick<T>(Object? value, T current) =>
        identical(value, _keep) ? current : value as T;
    return ChessFacts(
      sessionId: sessionId ?? this.sessionId,
      relationshipId: relationshipId,
      userA: userA,
      userB: userB,
      initiatorId: initiatorId ?? this.initiatorId,
      status: status ?? this.status,
      abandonReason: pick<String?>(abandonReason, this.abandonReason),
      whiteId: whiteId ?? this.whiteId,
      fen: fen ?? this.fen,
      ply: ply ?? this.ply,
      currentTurn: pick<String?>(currentTurn, this.currentTurn),
      result: pick<String?>(result, this.result),
      reason: pick<String?>(reason, this.reason),
      winner: pick<String?>(winner, this.winner),
      drawOfferedBy: pick<String?>(drawOfferedBy, this.drawOfferedBy),
      drawOfferPly: pick<int?>(drawOfferPly, this.drawOfferPly),
      moves: moves ?? this.moves,
      createdAt: createdAt ?? this.createdAt,
      startedAt: pick<Duration?>(startedAt, this.startedAt),
      completedAt: pick<Duration?>(completedAt, this.completedAt),
    );
  }

  /// The same game with each move of [ucis] played in turn by whoever is to
  /// move, each [spacing] after the last from [startAt]. Throws on a move
  /// that is not legal, or once the game has ended.
  ChessFacts after(
    List<String> ucis, {
    Duration startAt = const Duration(minutes: -20),
    Duration spacing = const Duration(seconds: 30),
  }) {
    var facts = this;
    var at = startAt;
    for (final uci in ucis) {
      if (facts.status != 'active' || facts.currentTurn == null) {
        throw StateError('$uci: the game is not being played.');
      }
      final judged = chessJudge(facts.fen, uci);
      if (judged == null) throw StateError('$uci is not legal here.');
      facts = facts.moved(facts.currentTurn!, judged, at);
      at += spacing;
    }
    return facts;
  }

  /// [player] plays [judged] at [at], as `chess_apply_move` writes it
  /// (`810:351-421`): the row, then the end (first match: the outcome,
  /// 150 half-moves, a third repetition), then the session in one update.
  /// No check: the gateway checks.
  ChessFacts moved(String player, ChessJudged judged, Duration at) {
    final next = ply + 1;
    final row = ChessFactMove(
      ply: next,
      player: player,
      uci: judged.uci,
      san: judged.san,
      fenAfter: judged.fenAfter,
      positionKey: judged.positionKey,
      at: at,
    );
    final rows = [...moves, row];
    final side = fen.split(' ')[1];
    String? result;
    String? reason;
    String? winnerNow;
    if (judged.outcome == 'checkmate') {
      result = side == 'w' ? 'white' : 'black';
      reason = 'checkmate';
      winnerNow = player;
    } else if (judged.outcome == 'stalemate') {
      result = 'draw';
      reason = 'stalemate';
    } else if (judged.outcome == 'insufficient_material') {
      result = 'draw';
      reason = 'insufficient_material';
    } else if (int.parse(judged.fenAfter.split(' ')[4]) >= chessFakeMoveRule) {
      result = 'draw';
      reason = 'seventy_five_moves';
    } else {
      var seen = rows.where((m) => m.positionKey == judged.positionKey).length;
      if (judged.positionKey == chessFakeStartKey) seen += 1;
      if (seen >= 3) {
        result = 'draw';
        reason = 'repetition';
      }
    }
    final ended = reason != null;
    return copyWith(
      fen: judged.fenAfter,
      ply: next,
      moves: rows,
      drawOfferedBy:
          ended || (drawOfferedBy != null && drawOfferedBy != player)
              ? null
              : drawOfferedBy,
      status: ended ? 'completed' : status,
      completedAt: ended ? at : completedAt,
      winner: ended ? winnerNow : winner,
      result: result,
      reason: reason,
      currentTurn: ended ? null : partnerOf(player),
    );
  }

  /// What `get_chess_state` sends (`800:653-677`), the same for either
  /// partner: no key says who asked.
  Map<String, dynamic> get payload {
    final sorted = [...moves]..sort((a, b) => a.ply.compareTo(b.ply));
    return {
      'session_id': sessionId,
      'relationship_id': relationshipId,
      'status': status,
      'abandon_reason': abandonReason,
      'initiator_id': initiatorId,
      'user_a': userA,
      'user_b': userB,
      'white_user_id': whiteId,
      'black_user_id': blackId,
      'fen': fen,
      'ply': ply,
      'current_turn_user_id': currentTurn,
      'result': result,
      'result_reason': reason,
      'winner_user_id': winner,
      'draw_offered_by': drawOfferedBy,
      'draw_offer_ply': drawOfferPly,
      'created_at': chessFakeTime(createdAt),
      'started_at': startedAt == null ? null : chessFakeTime(startedAt!),
      'completed_at': completedAt == null ? null : chessFakeTime(completedAt!),
      'last_move_at': moves.isEmpty ? null : chessFakeTime(lastActivity),
      'moves': [for (final move in sorted) move.json],
    };
  }

  /// What `chess_move_reply` sends for the stored move at [atPly]
  /// (`810:133-160`), with the session as it is now.
  Map<String, dynamic> moveReply(int atPly, {required bool existing}) {
    final row = moves.firstWhere((move) => move.ply == atPly);
    return {
      'ok': true,
      'existing': existing,
      'ply': row.ply,
      'uci': row.uci,
      'san': row.san,
      'fen': row.fenAfter,
      'current_turn_user_id': currentTurn,
      'status': status,
      'result': result,
      'result_reason': reason,
      'winner_user_id': winner,
    };
  }
}

/// What `get_chess_state` sends for [facts], parsed as the app parses it.
ChessSession chessSession([ChessFacts facts = const ChessFacts()]) =>
    ChessSession.fromJson(facts.payload);

/// The server, and the account the phone is signed in as.
///
/// - Every game is kept ([games], oldest first, by session id). [game] is
///   the newest.
/// - Each call answers as the server does for whoever is signed in when the
///   call is made ([actAs]), and refuses in the server's order with its
///   codes. Every answer, refusals included, is the server's JSON run
///   through the app's own `fromJson`.
/// - The clock ([now]) stands still unless a test moves it ([lapse]).
/// - Switches, each for the next call of any method: [failNext] throws
///   before the server acts (a refusal the app never sees, or a request
///   that never arrived); [loseNextReplies] lets the server act and then
///   loses the reply; [hold] answers once a [Completer] completes (the
///   server acts when the call is made). [count] says how often a method
///   was called; [verifyAllUsed] throws for a switch never used.
/// - The partner acts with [partnerMoves], [partnerResigns],
///   [partnerOffersDraw], [partnerAnswersDraw] and [partnerAccepts]: the
///   server's own path for them, not recorded as calls, and loud (a
///   StateError) when the server would refuse.
/// - Not modelled: the chapter gate of `get_chess_state` (a closed chapter
///   answers FORBIDDEN: act as a stranger for it), the hourly cron sweep
///   (call [sweep]), the write guard's raw exceptions, the session ids'
///   UUID check in `handler` (the fake's ids are `s1`, `s2`, …), and the
///   pushes.
class FakeChessGateway implements ChessGateway {
  FakeChessGateway({ChessFacts? game = const ChessFacts()}) {
    if (game != null) this.game = game;
  }

  static const Set<String> names = {
    'createSession',
    'acceptSession',
    'endSession',
    'sendMove',
    'resign',
    'offerDraw',
    'answerDraw',
    'getState',
    'getActiveSession',
  };

  /// Every game the server holds, oldest first, by session id.
  final Map<String, ChessFacts> games = {};

  /// The newest game. Null: none.
  ChessFacts? get game => games.isEmpty ? null : games.values.last;
  set game(ChessFacts? value) {
    if (value == null) {
      if (games.isNotEmpty) games.remove(games.keys.last);
      return;
    }
    games
      ..remove(value.sessionId)
      ..[value.sessionId] = value;
  }

  void _put(ChessFacts value) => games[value.sessionId] = value;

  /// `relationships`: each one's own `user_a` and `user_b`.
  final Map<String, ({String userA, String userB})> relationships = {
    chessRelationship: (userA: chessPartner, userB: chessMe),
  };

  /// Relationships that are no longer active, or whose chat is archived.
  final Set<String> endedRelationships = {};

  /// Every couple read the app made, by account ([chessOverrides]).
  final List<String> coupleReads = [];

  /// The next couple reads fail (offline).
  bool coupleReadsFail = false;

  /// Every Past games read, with its relationship and limit.
  final List<({String relationshipId, int limit})> pastReads = [];

  /// The next Past games reads fail (offline).
  bool pastReadsFail = false;

  /// [userId]'s active relationship and its other member, as
  /// `chessCoupleProvider` reads `relationships`. Null: none.
  ChessCouple? coupleOf(String userId) {
    for (final entry in relationships.entries) {
      if (endedRelationships.contains(entry.key)) continue;
      final pair = entry.value;
      if (pair.userA == userId) {
        return ChessCouple(relationshipId: entry.key, partnerId: pair.userB);
      }
      if (pair.userB == userId) {
        return ChessCouple(relationshipId: entry.key, partnerId: pair.userA);
      }
    }
    return null;
  }

  /// [relationshipId]'s completed games, newest first, as Past games reads
  /// `game_sessions`.
  List<ChessPastGame> completedOf(String relationshipId) {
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
        ChessPastGame(
          sessionId: held.sessionId,
          completedAt: chessEpoch.add(held.completedAt ?? held.createdAt),
          whiteId: held.whiteId,
          winnerId: held.winner,
          reason: ChessEndReason.fromWire(held.reason),
        ),
    ];
  }

  /// Who is signed in on the phone: the server takes the caller to be them.
  String? signedIn = chessMe;

  /// Signs the phone in as [userId] (null: signed out).
  void actAs(String? userId) => signedIn = userId;

  /// The server's clock. Stands still unless a test moves it.
  Duration now = Duration.zero;

  /// Other games of the couple (any game type) created in the last hour:
  /// the hourly limit counts them all (`800:440-446`).
  int otherGamesThisHour = 0;

  /// The id of the next game create makes (s2, s3, …).
  String nextSessionId = 's2';

  /// Every raw state `get_chess_state` sent, in order.
  final List<Map<String, dynamic>> stateReplies = [];

  /// Every raw move reply the edge function sent, in order.
  final List<Map<String, dynamic>> moveReplies = [];

  /// Every call, in order, with who made it.
  final List<({String name, String? caller, Map<String, Object?> args})> log =
      [];
  List<String> get calls => [for (final call in log) call.name];
  int count(String name) {
    _known(name);
    return calls.where((call) => call == name).length;
  }

  Object? _failure;
  int _lose = 0;
  Completer<void>? _hold;
  final Map<String, String> _keys = {};

  /// The next call throws [error] before the server acts.
  void failNext(Object error) {
    if (_failure != null) throw StateError('A failure is already set.');
    _failure = error;
  }

  /// The next [count] calls are acted on by the server, and their replies
  /// are lost (a [TimeoutException] each).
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

  void _known(String name) {
    if (!names.contains(name)) {
      throw ArgumentError.value(name, 'name', 'not a ChessGateway call');
    }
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
      } on ChessApiError catch (error) {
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

  /// The edge function's `chess_lapse_session` call fails (it logs and
  /// still answers SESSION_EXPIRED): a lapsed game a move is sent to stays
  /// active until a sweep.
  bool lapseWriterDown = false;

  bool _lapsed(ChessFacts held) =>
      held.lastActivity < now - chessFakeInactivity;

  /// `expire_chess_for_relationship` (`800:289-315`).
  void _expire(String relationshipId) {
    for (final held in games.values.toList()) {
      if (held.relationshipId != relationshipId) continue;
      if (held.status == 'invited' &&
          held.createdAt < now - const Duration(hours: 48)) {
        _put(
          held.copyWith(
            status: 'abandoned',
            abandonReason: 'invite_expired',
            currentTurn: null,
          ),
        );
      } else if (held.status == 'active' && _lapsed(held)) {
        _put(
          held.copyWith(
            status: 'abandoned',
            abandonReason: 'inactivity',
            currentTurn: null,
          ),
        );
      }
    }
  }

  /// `expire_chess_sessions()` (`800:317-347`), the hourly sweep.
  void sweep() {
    for (final relationshipId in relationships.keys) {
      _expire(relationshipId);
    }
  }

  ChessFacts? _openFor(String relationshipId) {
    ChessFacts? newest;
    for (final held in games.values) {
      if (held.relationshipId != relationshipId || !held.isOpen) continue;
      if (newest == null || held.createdAt >= newest.createdAt) newest = held;
    }
    return newest;
  }

  /// Signed in, the session exists and is chess, the caller is a member.
  ChessFacts _member(String? caller, String sessionId) {
    if (caller == null) throw chessRefusal('UNAUTHORIZED');
    final held = games[sessionId];
    if (held == null) throw chessRefusal('NOT_FOUND');
    if (!held.isMember(caller)) throw chessRefusal('FORBIDDEN');
    return held;
  }

  /// Checks 5–7 of `810`, as resign, offer and answer make them
  /// (`820:118-141`): the couple gone SESSION_EXPIRED; completed
  /// GAME_OVER; not active SESSION_EXPIRED; lapsed: abandoned
  /// (inactivity) and SESSION_EXPIRED.
  void _playing(ChessFacts held) {
    if (endedRelationships.contains(held.relationshipId)) {
      throw chessRefusal('SESSION_EXPIRED');
    }
    if (held.status == 'completed') throw chessRefusal('GAME_OVER');
    if (held.status != 'active') throw chessRefusal('SESSION_EXPIRED');
    if (_lapsed(held)) {
      _put(
        held.copyWith(
          status: 'abandoned',
          abandonReason: 'inactivity',
          currentTurn: null,
        ),
      );
      throw chessRefusal('SESSION_EXPIRED');
    }
  }

  // ------------------------------------------------------------------
  // The calls.
  // ------------------------------------------------------------------

  /// `get_chess_state` (`800:609-679`): UNAUTHORIZED, NOT_FOUND,
  /// FORBIDDEN, else the payload of a game in any status. It sweeps
  /// nothing.
  @override
  Future<ChessSession> getState(String sessionId) =>
      _call('getState', {'sessionId': sessionId}, (caller) {
        final json = _member(caller, sessionId).payload;
        stateReplies.add(json);
        return ChessSession.fromJson(json);
      });

  /// `get_active_chess_session` (`800:683-716`): UNAUTHORIZED; FORBIDDEN
  /// unless a member of an active, unarchived relationship; the couple's
  /// stale games expired; the newest open game's state, else
  /// `{session_id: null}` (null).
  @override
  Future<ChessSession?> getActiveSession(String relationshipId) =>
      _call('getActiveSession', {'relationshipId': relationshipId}, (caller) {
        if (caller == null) throw chessRefusal('UNAUTHORIZED');
        if (!_activeMember(caller, relationshipId)) {
          throw chessRefusal('FORBIDDEN');
        }
        _expire(relationshipId);
        final open = _openFor(relationshipId);
        if (open == null) return null;
        final json = open.payload;
        stateReplies.add(json);
        return ChessSession.fromJson(json);
      });

  /// `chess_create_session` (`800:376-485`), in its order: UNAUTHORIZED;
  /// a blank or over-long key INVALID_INPUT; not a member of an active,
  /// unarchived relationship FORBIDDEN; a known key replays its session
  /// (another relationship's FORBIDDEN); stale games expired; the couple's
  /// open game; five games in the hour RATE_LIMITED; else a new invitation
  /// whose White is the member who will accept it (Decision 6).
  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) => _call(
    'createSession',
    {'relationshipId': relationshipId, 'idempotencyKey': idempotencyKey},
    (caller) {
      if (caller == null) throw chessRefusal('UNAUTHORIZED');
      if (idempotencyKey.trim().isEmpty || idempotencyKey.length > 200) {
        throw chessRefusal('INVALID_INPUT');
      }
      if (!_activeMember(caller, relationshipId)) {
        throw chessRefusal('FORBIDDEN');
      }
      final replay = _keys[idempotencyKey];
      if (replay != null) {
        if (games[replay]!.relationshipId != relationshipId) {
          throw chessRefusal('FORBIDDEN');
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
      if (recent >= 5) throw chessRefusal('RATE_LIMITED');
      final pair = relationships[relationshipId]!;
      // Whoever accepts is White (Decision 6, 20270113100830).
      final white = caller == pair.userA ? pair.userB : pair.userA;
      final made = nextSessionId;
      nextSessionId = 's${int.parse(made.substring(1)) + 1}';
      game = ChessFacts.invited(
        from: caller,
        white: white,
        sessionId: made,
        relationshipId: relationshipId,
        userA: pair.userA,
        userB: pair.userB,
        createdAt: now,
      );
      return _keys[idempotencyKey] = made;
    },
  );

  /// `chess_accept_session` (`800:487-544`), and the trigger
  /// `chess_session_starts` (`800:354-374`): UNAUTHORIZED; NOT_FOUND;
  /// FORBIDDEN; active is success; not invited, the couple gone, or 48
  /// hours old SESSION_EXPIRED (an invitation abandoned on the spot); the
  /// sender FORBIDDEN; else active, started, White to move.
  @override
  Future<void> acceptSession(String sessionId) =>
      _call('acceptSession', {'sessionId': sessionId}, (caller) {
        _accept(caller, sessionId);
      });

  void _accept(String? caller, String sessionId) {
    final held = _member(caller, sessionId);
    if (held.status == 'active') return;
    final old = held.createdAt < now - const Duration(hours: 48);
    if (held.status != 'invited' ||
        endedRelationships.contains(held.relationshipId) ||
        old) {
      if (held.status == 'invited') {
        _put(
          held.copyWith(
            status: 'abandoned',
            abandonReason: old ? 'invite_expired' : 'user_initiated',
            currentTurn: null,
          ),
        );
      }
      throw chessRefusal('SESSION_EXPIRED');
    }
    if (held.initiatorId == caller) throw chessRefusal('FORBIDDEN');
    _put(
      held.copyWith(
        status: 'active',
        currentTurn: held.whiteId,
        startedAt: held.startedAt ?? now,
      ),
    );
  }

  /// `chess_end_session` (`800:546-605`): UNAUTHORIZED; not 'invited' or
  /// 'active' INVALID_INPUT; NOT_FOUND; FORBIDDEN; abandoned is success;
  /// another status STATE_CHANGED; active from ply 2 RESIGN_INSTEAD; else
  /// abandoned (user_initiated), no turn.
  @override
  Future<void> endSession(String sessionId, {required String whileStatus}) =>
      _call(
        'endSession',
        {'sessionId': sessionId, 'whileStatus': whileStatus},
        (caller) {
          if (caller == null) throw chessRefusal('UNAUTHORIZED');
          if (whileStatus != 'invited' && whileStatus != 'active') {
            throw chessRefusal('INVALID_INPUT');
          }
          final held = _member(caller, sessionId);
          if (held.status == 'abandoned') return;
          if (held.status != whileStatus) throw chessRefusal('STATE_CHANGED');
          if (whileStatus == 'active' && held.ply >= 2) {
            throw chessRefusal('RESIGN_INSTEAD');
          }
          _put(
            held.copyWith(
              status: 'abandoned',
              abandonReason: 'user_initiated',
              currentTurn: null,
            ),
          );
        },
      );

  /// `handler` then `chess_move_context` and `chess_apply_move`
  /// (`810:165-432`): the body's checks INVALID_INPUT (a move that is not
  /// UCI, a ply out of 0–10000); UNAUTHORIZED; NOT_FOUND; FORBIDDEN; the
  /// same move stored at ply + 1 by the caller answered again
  /// (`existing: true`, even after the end); the couple gone
  /// SESSION_EXPIRED; completed GAME_OVER; not active SESSION_EXPIRED;
  /// lapsed SESSION_EXPIRED, the game abandoned (inactivity) first by the
  /// handler's `chess_lapse_session` unless [lapseWriterDown] (it failed:
  /// the game stays active until a sweep); another ply STALE_MOVE; not the caller's
  /// move NOT_YOUR_TURN; not legal ILLEGAL_MOVE; else the move is written.
  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) => _call('sendMove', {'sessionId': sessionId, 'ply': ply, 'uci': uci}, (
    caller,
  ) {
    final json = _move(caller, sessionId, ply, uci);
    moveReplies.add(json);
    return ChessMoveReply.fromJson(json);
  });

  static final RegExp _uci = RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$');

  Map<String, dynamic> _move(
    String? caller,
    String sessionId,
    int ply,
    String uci,
  ) {
    if (!_uci.hasMatch(uci) || ply < 0 || ply > 10000) {
      throw chessRefusal('INVALID_INPUT');
    }
    if (caller == null) throw chessRefusal('UNAUTHORIZED');
    final held = games[sessionId];
    if (held == null) throw chessRefusal('NOT_FOUND');
    if (!held.isMember(caller)) throw chessRefusal('FORBIDDEN');
    if (held.ply == ply + 1 &&
        held.moves.any(
          (move) =>
              move.ply == ply + 1 && move.player == caller && move.uci == uci,
        )) {
      return held.moveReply(ply + 1, existing: true);
    }
    if (endedRelationships.contains(held.relationshipId)) {
      throw chessRefusal('SESSION_EXPIRED');
    }
    if (held.status == 'completed') throw chessRefusal('GAME_OVER');
    if (held.status != 'active') throw chessRefusal('SESSION_EXPIRED');
    if (_lapsed(held)) {
      if (!lapseWriterDown) {
        _put(
          held.copyWith(
            status: 'abandoned',
            abandonReason: 'inactivity',
            currentTurn: null,
          ),
        );
      }
      throw chessRefusal('SESSION_EXPIRED');
    }
    if (held.ply != ply) throw chessRefusal('STALE_MOVE');
    if (held.currentTurn != caller) throw chessRefusal('NOT_YOUR_TURN');
    final judged = chessJudge(held.fen, uci);
    if (judged == null) throw chessRefusal('ILLEGAL_MOVE');
    final next = held.moved(caller, judged, now);
    _put(next);
    return next.moveReply(next.ply, existing: false);
  }

  /// `chess_resign` (`820:85-160`): UNAUTHORIZED; NOT_FOUND; FORBIDDEN;
  /// the playing checks; before ply 2 STATE_CHANGED; else completed, the
  /// partner the winner with their colour, `resignation`, no turn, the
  /// offer cleared.
  @override
  Future<void> resign(String sessionId) =>
      _call('resign', {'sessionId': sessionId}, (caller) {
        _resign(caller, sessionId);
      });

  void _resign(String? caller, String sessionId) {
    final held = _member(caller, sessionId);
    _playing(held);
    if (held.ply < 2) throw chessRefusal('STATE_CHANGED');
    _put(
      held.copyWith(
        status: 'completed',
        completedAt: now,
        winner: held.partnerOf(caller!),
        result: held.whiteId == caller ? 'black' : 'white',
        reason: 'resignation',
        currentTurn: null,
        drawOfferedBy: null,
      ),
    );
  }

  /// `chess_offer_draw` (`820:174-275`): UNAUTHORIZED; a ply under 0
  /// INVALID_INPUT; NOT_FOUND; FORBIDDEN; the playing checks; another ply
  /// STALE_MOVE; the caller's own open offer is success; the partner's
  /// DRAW_OFFER_OPEN; within two half-moves of the last offer
  /// DRAW_OFFER_TOO_SOON; else the offer, on this ply.
  @override
  Future<void> offerDraw(String sessionId, {required int ply}) =>
      _call('offerDraw', {'sessionId': sessionId, 'ply': ply}, (caller) {
        _offer(caller, sessionId, ply);
      });

  void _offer(String? caller, String sessionId, int ply) {
    if (caller == null) throw chessRefusal('UNAUTHORIZED');
    if (ply < 0) throw chessRefusal('INVALID_INPUT');
    final held = _member(caller, sessionId);
    _playing(held);
    if (ply != held.ply) throw chessRefusal('STALE_MOVE');
    if (held.drawOfferedBy == caller) return;
    if (held.drawOfferedBy != null) throw chessRefusal('DRAW_OFFER_OPEN');
    if (held.drawOfferPly != null && held.ply < held.drawOfferPly! + 2) {
      throw chessRefusal('DRAW_OFFER_TOO_SOON');
    }
    _put(held.copyWith(drawOfferedBy: caller, drawOfferPly: held.ply));
  }

  /// `chess_answer_draw` (`820:277-374`): UNAUTHORIZED; NOT_FOUND;
  /// FORBIDDEN; the playing checks; no open offer, or the caller's own,
  /// NO_DRAW_OFFER; accepted: completed, a draw by agreement, no winner,
  /// no turn; declined: the offer cleared (its ply kept).
  @override
  Future<void> answerDraw(String sessionId, {required bool accept}) =>
      _call('answerDraw', {'sessionId': sessionId, 'accept': accept}, (caller) {
        _answer(caller, sessionId, accept);
      });

  void _answer(String? caller, String sessionId, bool accept) {
    final held = _member(caller, sessionId);
    _playing(held);
    if (held.drawOfferedBy == null || held.drawOfferedBy == caller) {
      throw chessRefusal('NO_DRAW_OFFER');
    }
    if (accept) {
      _put(
        held.copyWith(
          status: 'completed',
          completedAt: now,
          winner: null,
          result: 'draw',
          reason: 'agreement',
          currentTurn: null,
          drawOfferedBy: null,
        ),
      );
    } else {
      _put(held.copyWith(drawOfferedBy: null));
    }
  }

  // ------------------------------------------------------------------
  // The partner, and time.
  // ------------------------------------------------------------------

  /// The newest game, or [sessionId]'s.
  ChessFacts _target(String? sessionId) {
    final held = sessionId == null ? game : games[sessionId];
    if (held == null) throw StateError('The fake holds no such game.');
    return held;
  }

  /// The member of [held] who is not signed in.
  String _partnerIn(ChessFacts held) {
    final me = signedIn;
    if (me == null || !held.isMember(me)) {
      throw StateError('The phone is not signed in as a member of the game.');
    }
    return held.partnerOf(me);
  }

  T _asPartner<T>(String action, T Function() run) {
    try {
      return run();
    } on ChessApiError catch (error) {
      throw StateError('The server refused $action: ${error.code}.');
    }
  }

  /// The partner plays [uci] on the newest game (or [sessionId]'s), now,
  /// through the referee; returns the server's reply.
  ChessMoveReply partnerMoves(String uci, {String? sessionId}) {
    final held = _target(sessionId);
    return _asPartner('partnerMoves($uci)', () {
      final json = _move(_partnerIn(held), held.sessionId, held.ply, uci);
      return ChessMoveReply.fromJson(json);
    });
  }

  /// The partner resigns the newest game (or [sessionId]'s).
  void partnerResigns({String? sessionId}) {
    final held = _target(sessionId);
    _asPartner(
      'partnerResigns',
      () => _resign(_partnerIn(held), held.sessionId),
    );
  }

  /// The partner offers a draw on the newest game (or [sessionId]'s) as
  /// it stands.
  void partnerOffersDraw({String? sessionId}) {
    final held = _target(sessionId);
    _asPartner(
      'partnerOffersDraw',
      () => _offer(_partnerIn(held), held.sessionId, held.ply),
    );
  }

  /// The partner answers the viewer's open draw offer.
  void partnerAnswersDraw({required bool accept, String? sessionId}) {
    final held = _target(sessionId);
    _asPartner(
      'partnerAnswersDraw',
      () => _answer(_partnerIn(held), held.sessionId, accept),
    );
  }

  /// The partner joins the viewer's invitation.
  void partnerAccepts({String? sessionId}) {
    final held = _target(sessionId);
    _asPartner(
      'partnerAccepts',
      () => _accept(_partnerIn(held), held.sessionId),
    );
  }

  /// Time passes until the newest game (or [sessionId]'s) has lapsed:
  /// a minute past 48 hours for an invitation, past [chessFakeInactivity]
  /// since its last move for a game. Nothing is swept: the next call
  /// finds it as the server would.
  void lapse({String? sessionId}) {
    final held = _target(sessionId);
    final limit =
        held.status == 'invited'
            ? held.createdAt + const Duration(hours: 48)
            : held.lastActivity + chessFakeInactivity;
    final target = limit + const Duration(minutes: 1);
    if (target > now) now = target;
  }
}

/// A Supabase client nothing may use: a read that slips past the overrides
/// fails rather than reaching Supabase.
class _NoClient extends Fake implements SupabaseClient {}

/// The chess providers, answered by [gateway] (or by [via], a test's
/// stand-in that passes through to it); signs the fake in as [signedIn].
/// The couple, the partner's name ([partnerName]) and Past games are read
/// from the fake; the wait returns at once.
List<Override> chessOverrides({
  required FakeChessGateway gateway,
  String? signedIn = chessMe,
  String? partnerName = 'Ama',
  ChessGateway? via,
}) {
  gateway.signedIn = signedIn;
  return [
    chessClientProvider.overrideWithValue(_NoClient()),
    chessGatewayProvider.overrideWithValue(via ?? gateway),
    chessSignedInNowProvider.overrideWithValue(() => gateway.signedIn),
    chessCoupleProvider.overrideWith((ref, userId) async {
      gateway.coupleReads.add(userId);
      if (gateway.coupleReadsFail) throw Exception('offline');
      return gateway.coupleOf(userId);
    }),
    chessPartnerNameProvider.overrideWith((ref, partnerId) async => partnerName),
    chessPastGamesReaderProvider.overrideWithValue((
      relationshipId, {
      int limit = ChessTiming.pastGames,
    }) async {
      gateway.pastReads.add((relationshipId: relationshipId, limit: limit));
      if (gateway.pastReadsFail) throw Exception('offline');
      return gateway.completedOf(relationshipId).take(limit).toList();
    }),
    chessWaitProvider.overrideWithValue((duration) async {}),
  ];
}
