import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/state/chess_provider.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// The reads and writes chess's screens stand on. As snakes_calls.dart.
///
/// No account id is read and kept: "who am I" is asked at the moment of
/// each use, through [chessSignedInNowProvider]; a reading carries the
/// account it was made for; and everything kept is kept per account or per
/// session.

/// Who is signed in at the moment it is called. The one identity read in
/// chess.
final chessSignedInNowProvider = Provider<String? Function()>((ref) {
  return () => ref.read(chessClientProvider).auth.currentUser?.id;
});

/// Waits. Future.delayed in the app; a test hands its own.
final chessWaitProvider = Provider<Future<void> Function(Duration)>((ref) {
  return (duration) => Future<void>.delayed(duration);
});

/// An account's couple: its active relationship and the other member.
@immutable
class ChessCouple {
  const ChessCouple({required this.relationshipId, required this.partnerId});

  final String relationshipId;
  final String partnerId;

  @override
  bool operator ==(Object other) =>
      other is ChessCouple &&
      other.relationshipId == relationshipId &&
      other.partnerId == partnerId;

  @override
  int get hashCode => Object.hash(relationshipId, partnerId);
}

/// The active relationship of [userId] and the other member of it. Null:
/// none. A relationship whose chat is archived is none, as the server's
/// own create and open-game reads count it.
final chessCoupleProvider = FutureProvider.family<ChessCouple?, String>((
  ref,
  userId,
) async {
  final row =
      await ref
          .read(chessClientProvider)
          .from('relationships')
          .select('id, user_a, user_b')
          .or('user_a.eq.$userId,user_b.eq.$userId')
          .eq('status', 'active')
          .isFilter('chat_archived_at', null)
          .maybeSingle();
  if (row == null) return null;
  final id = row['id'];
  final userA = row['user_a'];
  final userB = row['user_b'];
  final partner = userA == userId ? userB : userA;
  if (id is! String || partner is! String) return null;
  return ChessCouple(relationshipId: id, partnerId: partner);
});

/// profiles.display_name of [partnerId], trimmed; null when empty or absent.
final chessPartnerNameProvider = FutureProvider.family<String?, String>((
  ref,
  partnerId,
) async {
  final row =
      await ref
          .read(chessClientProvider)
          .from('profiles')
          .select('display_name')
          .eq('id', partnerId)
          .maybeSingle();
  final name = (row?['display_name'] as String?)?.trim();
  return name == null || name.isEmpty ? null : name;
});

/// The couple of whoever is signed in now, read through [read]. A read
/// that fails, or finds none, is dropped through [drop].
Future<ChessCouple?> chessCoupleOf(
  Future<ChessCouple?> Function() read,
  void Function() drop,
) async {
  final ChessCouple? couple;
  try {
    couple = await read();
  } catch (_) {
    drop();
    rethrow;
  }
  if (couple == null) drop();
  return couple;
}

/// What the read of a game keeps beside it, per session: a reply a write
/// handed in, the server call in flight, and the read-agains waiting on
/// it. A plain holder, not a StateProvider: a provider may not write
/// another while it builds.
class _ChessReplies {
  final Map<String, ChessReading> handed = {};
  final Map<String, Future<void>> inFlight = {};
  final Set<String> followUps = {};

  void track(String sessionId, Future<ChessReading> asking) {
    final settled = asking.then<void>((_) {}, onError: (Object _) {});
    inFlight[sessionId] = settled;
    unawaited(
      settled.whenComplete(() {
        if (identical(inFlight[sessionId], settled)) {
          inFlight.remove(sessionId);
        }
      }),
    );
  }
}

final _chessRepliesProvider = Provider<_ChessReplies>((ref) => _ChessReplies());

/// One game, as the server sends it, for whoever is signed in as the call
/// is made. NOT_FOUND and FORBIDDEN are a reading with no session; anything
/// else that fails, fails. A reply handed by [chessWriteLanded] is returned
/// instead of asking (as a value: data at once, no loading between).
final chessReadingProvider = FutureProvider.family<ChessReading, String>((
  ref,
  sessionId,
) {
  final replies = ref.read(_chessRepliesProvider);
  final handed = replies.handed.remove(sessionId);
  if (handed != null) return handed;
  final asking = _askForGame(
    ref.read(chessGatewayProvider),
    ref.read(chessSignedInNowProvider),
    sessionId,
  );
  replies.track(sessionId, asking);
  return asking;
});

/// Asks the server, stamped with who was signed in immediately before.
Future<ChessReading> _askForGame(
  ChessGateway gateway,
  String? Function() signedInNow,
  String sessionId,
) async {
  final viewer = signedInNow() ?? '';
  try {
    final session = await gateway.getState(sessionId);
    return ChessReading(session: session, viewerId: viewer);
  } on ChessApiError catch (error) {
    if (error.code == 'NOT_FOUND' || error.code == 'FORBIDDEN') {
      return ChessReading(session: null, viewerId: viewer);
    }
    rethrow;
  }
}

/// A write of the player's worked (or was refused as news). The gate is
/// told first. With [reply]: it becomes the read's value at once, with no
/// call -- unless the read already shows a later state
/// ([chessReplyIsBehind]), when the game is read again instead; and when a
/// read was in flight, one more read follows the reply. Without: the game
/// is read again. The standing is dropped either way.
///
/// Never after a write that failed (lesson 1).
void chessWriteLanded(
  ProviderContainer container,
  String sessionId, {
  ChessReading? reply,
}) {
  final read = chessReadingProvider(sessionId);
  final replySession = reply?.session;
  final currentSession = _heldReading(container, sessionId)?.session;
  if (reply == null ||
      (currentSession != null &&
          replySession != null &&
          chessReplyIsBehind(currentSession, replySession))) {
    gameWriteLanded(container, sessionId, [read]);
    container.invalidate(chessStandingProvider);
    return;
  }
  final replies = container.read(_chessRepliesProvider);
  final pending = replies.inFlight[sessionId];
  replies.handed[sessionId] = reply;
  gameWriteLanded(container, sessionId, [read]);
  container.read(read);
  replies.handed.remove(sessionId);
  container.invalidate(chessStandingProvider);
  if (pending != null) {
    unawaited(pending.whenComplete(() => container.invalidate(read)));
  }
}

/// Still being read again after a write: only data settles it.
bool chessRereading(ProviderContainer container, String sessionId) {
  return gameRereading(container.read(chessReadingProvider(sessionId)));
}

/// A refresh the player did not cause: drops the read, or, while one is in
/// flight, asks once more when it settles. Marks nothing, so one that
/// fails keeps the screen.
void chessReadAgain(ProviderContainer container, String sessionId) {
  final read = chessReadingProvider(sessionId);
  final replies = container.read(_chessRepliesProvider);
  final pending = replies.inFlight[sessionId];
  if (pending == null) {
    container.invalidate(read);
    return;
  }
  if (!replies.followUps.add(sessionId)) return;
  unawaited(
    pending.whenComplete(() {
      replies.followUps.remove(sessionId);
      container.invalidate(read);
    }),
  );
}

/// The read's value now, without asking for one.
ChessReading? _heldReading(ProviderContainer container, String sessionId) {
  final read = chessReadingProvider(sessionId);
  if (!container.exists(read)) return null;
  return container.read(read).valueOrNull;
}

/// What a move came to.
enum ChessSendOutcome {
  /// The reply was folded into the read. Nothing to wait for.
  folded,

  /// The read already had the move: nothing installed, marked or read.
  known,

  /// Landed, or refused because the game has moved: marked, and being read
  /// again. The screen waits for data.
  rereading,

  /// The server answered (INTERNAL_ERROR, or a reply that could not be
  /// read) twice, so the move may or may not have been made: marked and
  /// read again, as [rereading]. When the read shows the move was not
  /// made, the screen says it did not send (review Phase 3 M2).
  unsure,
}

/// FEN's first four fields, the en passant square as either engine writes
/// it: [played]'s own, or the key's (a square only when a capture there is
/// legal, as chess.js writes it).
bool _sameFen(ChessPosition played, String fen) {
  final theirs = fen.trim().split(RegExp(r'\s+'));
  if (theirs.length < 4) return false;
  final mine = played.toFen().split(' ');
  for (var i = 0; i < 3; i++) {
    if (mine[i] != theirs[i]) return false;
  }
  final keyed = chessPositionKey(played).split(' ')[3];
  return theirs[3] == mine[3] || theirs[3] == keyed;
}

/// Plays [uci] from [ply] of [sessionId] for whoever is signed in. Throws
/// GameWriteDeclined, having sent nothing, unless the held read offers that
/// move (chessCanMove, its ply is [ply], the move is legal) and was made
/// for the account signed in now; throws what
/// failed when the move failed in place (nothing is invalidated).
///
/// - A lost reply (anything thrown that is not a ChessApiError) is looked
///   up by sending the same ply and move once more: the server answers its
///   stored move (existing) or makes it. Lost twice, it fails in place.
/// - INTERNAL_ERROR is a lost reply too: the edge function gives up on its
///   database call at 5 s, and the call may still commit. It is sent once
///   more; when that is lost as well, nothing is folded and the game is
///   read again (it may have been made): unsure.
/// - A reply that could not be read (FormatException): the server answered,
///   so it may have moved. The same as INTERNAL_ERROR.
/// - A refusal that is news (chessRefusalIsNews) is no failure: marked and
///   read again. SESSION_EXPIRED marks the game expired
///   (chessExpiredProvider), so an active re-read is drawn as ended.
/// - ILLEGAL_MOVE (the two engines disagree) fails in place and is logged,
///   without the position or the move.
/// - A reply with existing, or one sent or landing while another account
///   than the read's is signed in: read again, never folded.
/// - A reply the read already has (its own live event's re-read got there
///   first): known.
/// - Otherwise folded -- but only when the reply's position is the one the
///   app worked out; if not, read again.
Future<ChessSendOutcome> sendChessMove(
  ProviderContainer container,
  String sessionId, {
  required int ply,
  required String uci,
}) async {
  final reading = _heldReading(container, sessionId);
  final session = reading?.session;
  if (reading == null ||
      session == null ||
      !chessCanMove(reading) ||
      session.ply != ply) {
    throw const GameWriteDeclined();
  }
  final ChessPosition position;
  try {
    position = chessPositionOf(session);
  } on FormatException {
    throw const GameWriteDeclined();
  }
  final move = chessMoveFromUci(position, uci);
  if (move == null) throw const GameWriteDeclined();

  final gateway = container.read(chessGatewayProvider);
  final caller = container.read(chessSignedInNowProvider)();
  // Another account has signed in since the read: never sent under its
  // token (review M5). The screen is about to be replaced.
  if (caller != reading.viewerId) throw const GameWriteDeclined();

  ChessMoveReply? reply;
  ChessApiError? refusal;
  var lost = 0;
  // The server answered something that may follow a move it made.
  var answered = false;
  while (true) {
    try {
      reply = await gateway.sendMove(sessionId: sessionId, ply: ply, uci: uci);
      break;
    } on ChessApiError catch (error) {
      if (error.code == 'INTERNAL_ERROR') {
        answered = true;
        if (lost < 1) {
          lost++;
          continue;
        }
        chessWriteLanded(container, sessionId);
        return ChessSendOutcome.unsure;
      }
      refusal = error;
      break;
    } on FormatException {
      answered = true;
      if (lost < 1) {
        lost++;
        continue;
      }
      chessWriteLanded(container, sessionId);
      return ChessSendOutcome.unsure;
    } catch (error) {
      if (lost < 1) {
        lost++;
        continue;
      }
      if (answered) {
        chessWriteLanded(container, sessionId);
        return ChessSendOutcome.unsure;
      }
      // Why "did not send", for the debug console (owner 2026-12-15): the
      // kind of failure and the function's status, never the move.
      final status = error is FunctionException ? error.status : null;
      debugPrint('Chess: a move did not send: status $status');
      rethrow;
    }
  }

  if (refusal != null) {
    if (refusal.code == 'ILLEGAL_MOVE') {
      debugPrint('Chess: the server refused a move the app allowed.');
      throw refusal;
    }
    if (!chessRefusalIsNews(refusal.code)) {
      debugPrint('Chess: a move was refused: ${refusal.code}');
      throw refusal;
    }
    // SESSION_EXPIRED: the server will take no move on this game. The
    // edge function ends a lapsed game before it answers; should the
    // re-read still say active, the game is drawn as ended (I1). Other
    // news, however often it repeats, never ends a live game here.
    if (refusal.code == 'SESSION_EXPIRED') {
      container.read(chessExpiredProvider(sessionId).notifier).state = true;
    }
    chessWriteLanded(container, sessionId);
    return ChessSendOutcome.rereading;
  }

  final made = reply!;
  if (made.existing ||
      container.read(chessSignedInNowProvider)() != reading.viewerId ||
      made.ply != ply + 1 ||
      made.uci != move.uci) {
    chessWriteLanded(container, sessionId);
    return ChessSendOutcome.rereading;
  }
  // A live event's re-read may have landed during the call.
  final current = _heldReading(container, sessionId);
  final now = current?.session;
  if (current == null || now == null || current.viewerId != reading.viewerId) {
    chessWriteLanded(container, sessionId);
    return ChessSendOutcome.rereading;
  }
  if (chessReplyIsKnown(now, made)) return ChessSendOutcome.known;
  if (now.ply != ply || !_sameFen(chessPlay(position, move), made.fen)) {
    chessWriteLanded(container, sessionId);
    return ChessSendOutcome.rereading;
  }
  chessWriteLanded(
    container,
    sessionId,
    reply: ChessReading(
      session: chessFold(now, made, playerId: reading.viewerId),
      viewerId: current.viewerId,
    ),
  );
  return ChessSendOutcome.folded;
}

/// The game as the server holds it now, for whoever is signed in.
Future<ChessReading> _readNow(ProviderContainer container, String sessionId) =>
    _askForGame(
      container.read(chessGatewayProvider),
      container.read(chessSignedInNowProvider),
      sessionId,
    );

/// [write], then a read: as snakesDeclineWhile.
///
/// - It landed: marked, and the game read again (chessWriteLanded). Null.
/// - Refused as news (chessRefusalIsNews): no failure. The game is read
///   now, handed to the read, and returned. If that read fails, the game
///   is read again through the provider, and null is returned.
/// - Anything else is thrown, with nothing marked or invalidated.
Future<ChessReading?> _writeThenRead(
  ProviderContainer container,
  String sessionId,
  Future<void> Function(ChessGateway gateway) write,
) async {
  final gateway = container.read(chessGatewayProvider);
  try {
    await write(gateway);
  } on ChessApiError catch (error) {
    if (!chessRefusalIsNews(error.code)) rethrow;
    if (error.code == 'SESSION_EXPIRED') {
      container.read(chessExpiredProvider(sessionId).notifier).state = true;
    }
    final ChessReading now;
    try {
      now = await _readNow(container, sessionId);
    } catch (_) {
      chessWriteLanded(container, sessionId);
      return null;
    }
    chessWriteLanded(container, sessionId, reply: now);
    return now;
  }
  chessWriteLanded(container, sessionId);
  return null;
}

/// Ends [sessionId] only while its status is still [status] ('invited' or
/// 'active'; the server checks it under its row lock). STATE_CHANGED and
/// RESIGN_INSTEAD are news.
Future<ChessReading?> chessEndWhile(
  ProviderContainer container,
  String sessionId, {
  required String status,
}) {
  assert(
    status == 'invited' || status == 'active',
    'An end is drawn for an invitation or a game in play, not $status.',
  );
  return _writeThenRead(
    container,
    sessionId,
    (gateway) => gateway.endSession(sessionId, whileStatus: status),
  );
}

/// Resigns [sessionId]: the partner wins.
Future<ChessReading?> chessResign(
  ProviderContainer container,
  String sessionId,
) => _writeThenRead(
  container,
  sessionId,
  (gateway) => gateway.resign(sessionId),
);

/// Offers a draw on the position at [ply].
Future<ChessReading?> chessOfferDraw(
  ProviderContainer container,
  String sessionId, {
  required int ply,
}) => _writeThenRead(
  container,
  sessionId,
  (gateway) => gateway.offerDraw(sessionId, ply: ply),
);

/// Accepts or declines the partner's open draw offer.
Future<ChessReading?> chessAnswerDraw(
  ProviderContainer container,
  String sessionId, {
  required bool accept,
}) => _writeThenRead(
  container,
  sessionId,
  (gateway) => gateway.answerDraw(sessionId, accept: accept),
);

/// The newest ply of each game each account has been shown, for the app
/// run.
class ChessWatched {
  final Map<(String, String), int> _through = {};

  /// 0: none.
  int through(String account, String sessionId) =>
      _through[(account, sessionId)] ?? 0;

  /// Never lowers it.
  void note(String account, String sessionId, int ply) {
    final key = (account, sessionId);
    if (ply > (_through[key] ?? 0)) _through[key] = ply;
  }
}

final chessWatchedProvider = Provider<ChessWatched>((ref) => ChessWatched());

/// The server answered SESSION_EXPIRED to a write on this game: it will
/// take no move, so an active read of it is drawn as ended (chessStepFor's
/// expired; review Phase 3 I1). Only SESSION_EXPIRED sets it: another
/// repeated refusal never shows a live game as ended. For the app run.
final chessExpiredProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// The landing page's Join failed for this session: its invitation opens
/// with the failure line showing, and clears this.
final chessJoinFailedProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// The couple's completed games, newest first.
final chessPastGamesReaderProvider = Provider<
  Future<List<ChessPastGame>> Function(String relationshipId, {int limit})
>((ref) {
  return (relationshipId, {int limit = ChessTiming.pastGames}) async {
    final rows = await ref
        .read(chessClientProvider)
        .from('game_sessions')
        .select(
          'id, completed_at, chess_white_user_id, winner_user_id, '
          'chess_result_reason',
        )
        .eq('relationship_id', relationshipId)
        .eq('game_type', 'chess')
        .eq('status', 'completed')
        .order('completed_at', ascending: false)
        .limit(limit);
    return [
      for (final row in rows)
        if (row['id'] is String &&
            DateTime.tryParse('${row['completed_at']}') != null)
          ChessPastGame(
            sessionId: row['id'] as String,
            completedAt: DateTime.parse('${row['completed_at']}').toUtc(),
            whiteId: '${row['chess_white_user_id'] ?? ''}',
            winnerId: row['winner_user_id'] as String?,
            reason: ChessEndReason.fromWire(
              row['chess_result_reason'] as String?,
            ),
          ),
    ];
  };
});

/// For the Past games sheet: read each time it opens, the couple with it.
final chessPastGamesProvider = FutureProvider.autoDispose<List<ChessPastGame>>((
  ref,
) async {
  final account = ref.read(chessSignedInNowProvider)();
  if (account == null) return const [];
  ref.invalidate(chessCoupleProvider(account));
  final couple = await chessCoupleOf(
    () => ref.read(chessCoupleProvider(account).future),
    () => ref.invalidate(chessCoupleProvider(account)),
  );
  if (couple == null) return const [];
  return ref.read(chessPastGamesReaderProvider)(
    couple.relationshipId,
    limit: ChessTiming.pastGames,
  );
});

/// Where the couple stands, for [account] (null: nobody).
///
/// The couple, then the open game (get_active_chess_session, which also
/// expires stale games), then the newest completed game. The open game's
/// reading is stamped with [account]. The server's FORBIDDEN means the
/// couple kept is stale: it is read again once, and a different couple is
/// carried on with; otherwise no couple. A past-games read that fails
/// leaves [ChessStanding.lastFinishedId] null.
final chessStandingProvider = FutureProvider.family<ChessStanding, String?>((
  ref,
  account,
) async {
  if (account == null) return const ChessStanding();
  var couple = await chessCoupleOf(
    () => ref.read(chessCoupleProvider(account).future),
    () => ref.invalidate(chessCoupleProvider(account)),
  );
  if (couple == null) return const ChessStanding();
  final gateway = ref.read(chessGatewayProvider);
  final readPast = ref.read(chessPastGamesReaderProvider);

  ChessSession? open;
  try {
    open = await gateway.getActiveSession(couple.relationshipId);
  } on ChessApiError catch (error) {
    if (error.code != 'FORBIDDEN') rethrow;
    ref.invalidate(chessCoupleProvider(account));
    final again = await chessCoupleOf(
      () => ref.read(chessCoupleProvider(account).future),
      () => ref.invalidate(chessCoupleProvider(account)),
    );
    if (again == null || again == couple) return const ChessStanding();
    couple = again;
    try {
      open = await gateway.getActiveSession(couple.relationshipId);
    } on ChessApiError catch (error) {
      if (error.code != 'FORBIDDEN') rethrow;
      ref.invalidate(chessCoupleProvider(account));
      return const ChessStanding();
    }
  }
  final reading =
      open == null ? null : ChessReading(session: open, viewerId: account);

  String? lastFinishedId;
  try {
    final past = await readPast(couple.relationshipId, limit: 1);
    lastFinishedId = past.isEmpty ? null : past.first.sessionId;
  } catch (_) {
    debugPrint('Chess: the last finished game did not read.');
  }
  return ChessStanding(
    relationshipId: couple.relationshipId,
    partnerId: couple.partnerId,
    open: reading,
    lastFinishedId: lastFinishedId,
  );
});

/// No relationship is active: there is no couple to play with.
class ChessNeedsRelationship implements Exception {
  const ChessNeedsRelationship();
}

/// The server's hourly limit on new games (RATE_LIMITED on create).
class ChessTooManyGames implements Exception {
  const ChessTooManyGames();
}

/// The idempotency key of the create in progress: kept across a failure,
/// so a retry cannot make a second game; dropped on success; made anew for
/// another relationship.
class _ChessCreateKey {
  String? relationshipId;
  String? key;

  String forRelationship(String relationshipId) {
    final kept = key;
    if (kept != null && this.relationshipId == relationshipId) return kept;
    this.relationshipId = relationshipId;
    return key = 'chess:$relationshipId:${const Uuid().v4()}';
  }
}

final _chessCreateKeyProvider = Provider<_ChessCreateKey>(
  (ref) => _ChessCreateKey(),
);

/// Creates a game for the couple of whoever is signed in now -- or returns
/// the one already open: the server allows one. Drops the standing.
///
/// Throws ChessNeedsRelationship with no couple (or when the server says
/// the relationship is not active), ChessTooManyGames for the hourly limit,
/// a StateError with nobody signed in, and whatever else failed.
Future<({String relationshipId, String sessionId})> createChessGame(
  ProviderContainer container,
) async {
  final account = container.read(chessSignedInNowProvider)();
  if (account == null) throw StateError('Nobody is signed in.');
  final couple = await chessCoupleOf(
    () => container.read(chessCoupleProvider(account).future),
    () => container.invalidate(chessCoupleProvider(account)),
  );
  if (couple == null) throw const ChessNeedsRelationship();

  final keys = container.read(_chessCreateKeyProvider);
  final key = keys.forRelationship(couple.relationshipId);
  final String sessionId;
  try {
    sessionId = await container
        .read(chessGatewayProvider)
        .createSession(
          relationshipId: couple.relationshipId,
          idempotencyKey: key,
        );
  } on ChessApiError catch (error, stack) {
    if (error.code == 'RATE_LIMITED') {
      Error.throwWithStackTrace(const ChessTooManyGames(), stack);
    }
    if (error.code == 'FORBIDDEN') {
      container.invalidate(chessCoupleProvider(account));
      Error.throwWithStackTrace(const ChessNeedsRelationship(), stack);
    }
    rethrow;
  }
  if (keys.key == key) keys.key = null;
  container.invalidate(chessStandingProvider);
  return (relationshipId: couple.relationshipId, sessionId: sessionId);
}

/// What a failed start says: too many games, no relationship, or the
/// shared could-not-start words.
String chessStartFailureText(AppLocalizations l, Object error) {
  if (error is ChessTooManyGames) return ChessStrings.tooManyGames(l);
  if (error is ChessNeedsRelationship) return GameText.needsRelationship(l);
  return GameText.couldNotStart(l);
}
