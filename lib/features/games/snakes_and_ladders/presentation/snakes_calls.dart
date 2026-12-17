import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/state/snakes_provider.dart';
import 'package:attune/features/games/snakes_and_ladders/services/snakes_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// The reads and writes Snakes and Ladders' screens stand on.
///
/// No account id is read and kept: "who am I" is asked at the moment of
/// each use, through [snakesSignedInNowProvider]; a reading carries the
/// account it was made for; and everything kept is kept per account or per
/// session.

/// Who is signed in at the moment it is called. The one identity read in
/// Snakes and Ladders.
final snakesSignedInNowProvider = Provider<String? Function()>((ref) {
  return () => ref.read(snakesClientProvider).auth.currentUser?.id;
});

/// Starts a clock now; call what it returns for the time since. A
/// Stopwatch: it cannot jump.
final snakesClockProvider = Provider<Duration Function() Function()>((ref) {
  return () {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  };
});

/// What a throw of the die draws its axis, speed and drift from. Null in
/// the app: each throw makes its own Random. A test hands a seeded one, so
/// a picture of a throw is the same every run.
final snakesDieRandomProvider = Provider<math.Random?>((ref) => null);

/// Waits. Future.delayed in the app; a test hands its own.
final snakesWaitProvider = Provider<Future<void> Function(Duration)>((ref) {
  return (duration) => Future<void>.delayed(duration);
});

/// An account's couple: its active relationship and the other member.
@immutable
class SnakesCouple {
  const SnakesCouple({required this.relationshipId, required this.partnerId});

  final String relationshipId;
  final String partnerId;

  @override
  bool operator ==(Object other) =>
      other is SnakesCouple &&
      other.relationshipId == relationshipId &&
      other.partnerId == partnerId;

  @override
  int get hashCode => Object.hash(relationshipId, partnerId);
}

/// The active relationship of [userId] and the other member of it. Null:
/// none. A relationship whose chat is archived is none, as the server's
/// own create and open-game reads count it.
final snakesCoupleProvider = FutureProvider.family<SnakesCouple?, String>((
  ref,
  userId,
) async {
  final row =
      await ref
          .read(snakesClientProvider)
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
  return SnakesCouple(relationshipId: id, partnerId: partner);
});

/// profiles.display_name of [partnerId], trimmed; null when empty or absent.
/// Read by the partner's id, never through gamePartnerNameProvider.
final snakesPartnerNameProvider = FutureProvider.family<String?, String>((
  ref,
  partnerId,
) async {
  final row =
      await ref
          .read(snakesClientProvider)
          .from('profiles')
          .select('display_name')
          .eq('id', partnerId)
          .maybeSingle();
  final name = (row?['display_name'] as String?)?.trim();
  return name == null || name.isEmpty ? null : name;
});

/// The couple of whoever is signed in now, read through [read]. A read
/// that fails, or finds none, is dropped through [drop]: kept, every later
/// read would meet it for the rest of the app run (a relationship made
/// since included).
Future<SnakesCouple?> snakesCoupleOf(
  Future<SnakesCouple?> Function() read,
  void Function() drop,
) async {
  final SnakesCouple? couple;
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
/// handed in, waiting to be the read's next value; the server call in
/// flight; the read-agains waiting on it; and the round last refused as
/// news. A plain holder, not a StateProvider: a provider may not write
/// another while it builds.
class _SnakesReplies {
  final Map<String, SnakesReading> handed = {};
  final Map<String, Future<void>> inFlight = {};

  /// Sessions with a read-again waiting on the read in flight.
  final Set<String> followUps = {};

  /// The round of each session the server last refused as news, and the
  /// reading the roll was asked from. A second refusal of that round counts
  /// only from another reading: a read landed in between (decision 33).
  final Map<String, ({int round, SnakesReading from})> refused = {};

  void track(String sessionId, Future<SnakesReading> asking) {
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

final _snakesRepliesProvider = Provider<_SnakesReplies>(
  (ref) => _SnakesReplies(),
);

/// One game, as the server sends it, for whoever is signed in as the call is
/// made. NOT_FOUND and FORBIDDEN are a reading with no session; anything
/// else that fails, fails. A reply handed by snakesWriteLanded is returned
/// instead of asking.
///
/// The body is not `async`: a handed reply is returned as a value, so the
/// provider is data at once with no loading in between; otherwise it is
/// the gateway's future. A rebuild drops the future it replaces: a read
/// that lands after a newer one was asked for, or after a reply was
/// handed, is never installed.
final snakesReadingProvider = FutureProvider.family<SnakesReading, String>((
  ref,
  sessionId,
) {
  final replies = ref.read(_snakesRepliesProvider);
  final handed = replies.handed.remove(sessionId);
  if (handed != null) return handed;
  final asking = _askForGame(
    ref.read(snakesGatewayProvider),
    ref.read(snakesSignedInNowProvider),
    sessionId,
  );
  replies.track(sessionId, asking);
  return asking;
});

/// Asks the server, stamped with who was signed in immediately before.
Future<SnakesReading> _askForGame(
  SnakesGateway gateway,
  String? Function() signedInNow,
  String sessionId,
) async {
  final viewer = signedInNow() ?? '';
  try {
    final session = await gateway.getState(sessionId);
    return SnakesReading(session: session, viewerId: viewer);
  } on SnakesApiError catch (error) {
    if (error.code == 'NOT_FOUND' || error.code == 'FORBIDDEN') {
      return SnakesReading(session: null, viewerId: viewer);
    }
    rethrow;
  }
}

/// A write of the player's worked. The gate is told first. With [reply]: it
/// becomes the read's value at once, with no call -- unless the read already
/// shows a later state (snakesReplyIsBehind), when the game is read again
/// instead; and when a read was in flight, one more read follows the reply.
/// Without: the game is read again. The standing is dropped either way.
///
/// Through the container: by the time a write comes back the screen that
/// made it may be gone.
void snakesWriteLanded(
  ProviderContainer container,
  String sessionId, {
  SnakesReading? reply,
}) {
  final read = snakesReadingProvider(sessionId);
  final replySession = reply?.session;
  final current = _heldReading(container, sessionId);
  final currentSession = current?.session;
  if (reply == null ||
      (currentSession != null &&
          replySession != null &&
          snakesReplyIsBehind(currentSession, replySession))) {
    gameWriteLanded(container, sessionId, [read]);
    container.invalidate(snakesStandingProvider);
    return;
  }
  final replies = container.read(_snakesRepliesProvider);
  final pending = replies.inFlight[sessionId];
  replies.handed[sessionId] = reply;
  gameWriteLanded(container, sessionId, [read]);
  // Taken now: the holder is empty when this returns, so a later drop of
  // the read asks the server.
  container.read(read);
  replies.handed.remove(sessionId);
  container.invalidate(snakesStandingProvider);
  if (pending != null) {
    // What was in flight was asked before the reply and is dropped; it may
    // have been asked because something else moved (a live event), so the
    // game is read once more after it.
    unawaited(pending.whenComplete(() => container.invalidate(read)));
  }
}

/// Still being read again after a write: only data settles it.
bool snakesRereading(ProviderContainer container, String sessionId) {
  return gameRereading(container.read(snakesReadingProvider(sessionId)));
}

/// A refresh the player did not cause: drops the read, or, while one is in
/// flight, asks once more when it settles. Marks nothing, so one that fails
/// keeps the screen.
///
/// Skipped while a read is in flight, it is never the last word: the read
/// is dropped once more when that one settles, however it settles (it may
/// have been asked before what this call was made for). Several skipped
/// calls ask once.
void snakesReadAgain(ProviderContainer container, String sessionId) {
  final read = snakesReadingProvider(sessionId);
  final replies = container.read(_snakesRepliesProvider);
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

/// What a roll came to.
enum SnakesRollOutcome {
  /// The reply was folded into the read: the game is drawn from it. Nothing
  /// to wait for.
  folded,

  /// The read already knew the roll: nothing installed, marked or read.
  /// Nothing to wait for.
  known,

  /// Landed, or refused because the game has moved: marked, and being read
  /// again. The screen waits for data.
  rereading,
}

/// The read's value now, without asking for one.
SnakesReading? _heldReading(ProviderContainer container, String sessionId) {
  final read = snakesReadingProvider(sessionId);
  if (!container.exists(read)) return null;
  return container.read(read).valueOrNull;
}

/// Rolls [round] of [sessionId] for whoever is signed in. Throws
/// GameWriteDeclined, having sent nothing, when the read no longer offers
/// that roll; throws what failed when the roll failed in place (nothing is
/// invalidated).
///
/// - A lost reply (anything thrown that is not a SnakesApiError, a
///   malformed reply included) is looked up by sending the same round once
///   more: the server answers its stored roll (existing) or makes it. Lost
///   twice, it fails in place -- unless either was a reply that could not
///   be read (a FormatException): the server answered, so it may have
///   rolled. Then nothing is folded and the game is read again: rereading,
///   the roll shown from the server's state if it was made.
/// - A news refusal counts towards "cannot move" a second time only when a
///   read has landed since the first (another reading than the first was
///   asked from).
/// - RATE_LIMITED is waited out (SnakesTiming.limiterWait) and sent again,
///   SnakesTiming.limiterResends times at most.
/// - A refusal that is news (snakesRefusalIsNews) is no failure: marked and
///   read again. NOT_FOUND, or news twice for the same round, marks the
///   game as one that cannot move (snakesNotSetUpProvider).
/// - A reply with existing, or made for another account than the read's:
///   marked and read again, never folded.
/// - A reply the read already knows (its own live event's re-read got there
///   first): known -- nothing installed, marked or read.
/// - Otherwise folded into the read and handed to it, with no call.
Future<SnakesRollOutcome> rollSnakesDie(
  ProviderContainer container,
  String sessionId, {
  required int round,
}) async {
  final reading = _heldReading(container, sessionId);
  final session = reading?.session;
  if (reading == null ||
      session == null ||
      !snakesCanRoll(reading) ||
      session.currentRound != round) {
    throw const GameWriteDeclined();
  }
  final gateway = container.read(snakesGatewayProvider);
  final wait = container.read(snakesWaitProvider);
  final replies = container.read(_snakesRepliesProvider);

  SnakesRollReply? reply;
  SnakesApiError? refusal;
  var limited = 0;
  var lost = 0;
  // A reply came back that could not be read: the server answered, so it
  // may have rolled.
  var answered = false;
  while (true) {
    try {
      reply = await gateway.rollDie(sessionId: sessionId, roundNumber: round);
      break;
    } on SnakesApiError catch (error) {
      if (error.code == 'RATE_LIMITED' &&
          limited < SnakesTiming.limiterResends) {
        limited++;
        await wait(SnakesTiming.limiterWait);
        continue;
      }
      refusal = error;
      break;
    } on FormatException {
      answered = true;
      if (lost < 1) {
        lost++;
        continue;
      }
      // The server answered twice in a shape that cannot be read: it may
      // have rolled. Never a failure line over a roll that was made.
      snakesWriteLanded(container, sessionId);
      return SnakesRollOutcome.rereading;
    } catch (_) {
      if (lost < 1) {
        lost++;
        continue;
      }
      // The first reply was answered but unreadable: the same.
      if (answered) {
        snakesWriteLanded(container, sessionId);
        return SnakesRollOutcome.rereading;
      }
      rethrow;
    }
  }

  if (refusal != null) {
    if (!snakesRefusalIsNews(refusal.code)) throw refusal;
    final before = replies.refused[sessionId];
    final again =
        before != null &&
        before.round == round &&
        !identical(before.from, reading);
    replies.refused[sessionId] = (round: round, from: reading);
    if (refusal.code == 'NOT_FOUND' || again) {
      container.read(snakesNotSetUpProvider(sessionId).notifier).state = true;
    }
    snakesWriteLanded(container, sessionId);
    return SnakesRollOutcome.rereading;
  }

  final rolled = reply!;
  if (rolled.existing || rolled.turn.playerId != reading.viewerId) {
    snakesWriteLanded(container, sessionId);
    return SnakesRollOutcome.rereading;
  }
  // A live event's re-read may have landed during the call.
  final current = _heldReading(container, sessionId);
  final now = current?.session;
  if (current == null || now == null || current.viewerId != reading.viewerId) {
    snakesWriteLanded(container, sessionId);
    return SnakesRollOutcome.rereading;
  }
  if (snakesReplyIsKnown(now, rolled)) return SnakesRollOutcome.known;
  snakesWriteLanded(
    container,
    sessionId,
    reply: SnakesReading(
      session: snakesFold(now, rolled),
      viewerId: current.viewerId,
    ),
  );
  return SnakesRollOutcome.folded;
}

/// Ends [sessionId] -- but only after reading, inside this call, that its
/// status is still [status] ('invited' or 'active'). Null: the decline was
/// sent and worked (or the game was already ended). A reading: the game as
/// just read, which was not [status] (or was not found): nothing was sent;
/// or the server refused the decline with STATE_CHANGED and this is the
/// game read again. Throws what a read or the decline threw.
///
/// The read keeps a stale screen from sending anything. What only the
/// server could close -- the partner's Join or winning roll landing between
/// this read and the write -- is closed by the write itself: it carries
/// [status], and the server ends the game under its row lock only while it
/// is still in that state.
///
/// It calls snakesWriteLanded for nothing: its callers do.
Future<SnakesReading?> snakesDeclineWhile(
  ProviderContainer container,
  String sessionId, {
  required String status,
}) async {
  assert(
    status == 'invited' || status == 'active',
    'A decline is drawn for an invitation or a game in play, not $status.',
  );
  final gateway = container.read(snakesGatewayProvider);
  // The game as the server holds it now; who asked is asked at each read.
  Future<SnakesReading> readNow() async {
    final viewer = container.read(snakesSignedInNowProvider)() ?? '';
    try {
      final session = await gateway.getState(sessionId);
      return SnakesReading(session: session, viewerId: viewer);
    } on SnakesApiError catch (error) {
      if (error.code == 'NOT_FOUND' || error.code == 'FORBIDDEN') {
        return SnakesReading(session: null, viewerId: viewer);
      }
      rethrow;
    }
  }

  final checked = await readNow();
  if (checked.session?.status != status) return checked;
  try {
    await gateway.declineSession(sessionId, whileStatus: status);
  } on SnakesApiError catch (error) {
    // The game moved on between the read and the write: news, not a
    // failure. Drawn as it now is.
    if (error.code != 'STATE_CHANGED') rethrow;
    return readNow();
  }
  return null;
}

/// The newest round of each game each account has been shown, for the app
/// run.
class SnakesWatched {
  final Map<(String, String), int> _through = {};

  /// 0: none.
  int through(String account, String sessionId) =>
      _through[(account, sessionId)] ?? 0;

  /// Never lowers it.
  void note(String account, String sessionId, int round) {
    final key = (account, sessionId);
    if (round > (_through[key] ?? 0)) _through[key] = round;
  }
}

final snakesWatchedProvider = Provider<SnakesWatched>((ref) => SnakesWatched());

/// A roll showed that this game cannot move (decision 33). For the app run.
final snakesNotSetUpProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// The landing page's Join failed for this session: its invitation opens
/// with the failure line showing, and clears this.
final snakesJoinFailedProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// The couple's completed games, newest first.
final snakesPastGamesReaderProvider = Provider<
  Future<List<SnakesPastGame>> Function(String relationshipId, {int limit})
>((ref) {
  return (relationshipId, {int limit = SnakesTiming.pastGames}) async {
    final rows = await ref
        .read(snakesClientProvider)
        .from('game_sessions')
        .select('id, completed_at')
        .eq('relationship_id', relationshipId)
        .eq('game_type', 'snakes_and_ladders')
        .eq('status', 'completed')
        .order('completed_at', ascending: false)
        .limit(limit);
    return [
      for (final row in rows)
        if (row['id'] is String &&
            DateTime.tryParse('${row['completed_at']}') != null)
          SnakesPastGame(
            sessionId: row['id'] as String,
            completedAt: DateTime.parse('${row['completed_at']}').toUtc(),
          ),
    ];
  };
});

/// For the Past games sheet: read each time it opens, the couple with it
/// (never through a couple kept from before a relationship changed).
final snakesPastGamesProvider =
    FutureProvider.autoDispose<List<SnakesPastGame>>((ref) async {
      final account = ref.read(snakesSignedInNowProvider)();
      if (account == null) return const [];
      ref.invalidate(snakesCoupleProvider(account));
      final couple = await snakesCoupleOf(
        () => ref.read(snakesCoupleProvider(account).future),
        () => ref.invalidate(snakesCoupleProvider(account)),
      );
      if (couple == null) return const [];
      return ref.read(snakesPastGamesReaderProvider)(
        couple.relationshipId,
        limit: SnakesTiming.pastGames,
      );
    });

/// Where the couple stands, for [account] (snakesSignedInNowProvider at the
/// moment it is watched; null: nobody).
///
/// The couple, then the open game (get_active_snakes_session, which also
/// expires stale games), then the newest completed game. The open game's
/// reading is stamped with [account], the one the standing is for: the
/// payload is the same for either partner, so a standing kept for one
/// account never names another's side (a non-member is FORBIDDEN). The server's
/// FORBIDDEN means the couple kept is stale: it is read again once, and a
/// different couple is carried on with; otherwise no couple. A past-games
/// read that fails leaves [SnakesStanding.lastFinishedId] null.
final snakesStandingProvider = FutureProvider.family<SnakesStanding, String?>((
  ref,
  account,
) async {
  if (account == null) return const SnakesStanding();
  var couple = await snakesCoupleOf(
    () => ref.read(snakesCoupleProvider(account).future),
    () => ref.invalidate(snakesCoupleProvider(account)),
  );
  if (couple == null) return const SnakesStanding();
  final gateway = ref.read(snakesGatewayProvider);
  final readPast = ref.read(snakesPastGamesReaderProvider);

  SnakesSession? open;
  try {
    open = await gateway.getActiveSession(couple.relationshipId);
  } on SnakesApiError catch (error) {
    if (error.code != 'FORBIDDEN') rethrow;
    // The relationship is no longer active: the couple read is stale. Read
    // once more; another couple, if any, is the one that stands.
    ref.invalidate(snakesCoupleProvider(account));
    final again = await snakesCoupleOf(
      () => ref.read(snakesCoupleProvider(account).future),
      () => ref.invalidate(snakesCoupleProvider(account)),
    );
    if (again == null || again == couple) return const SnakesStanding();
    couple = again;
    try {
      open = await gateway.getActiveSession(couple.relationshipId);
    } on SnakesApiError catch (error) {
      if (error.code != 'FORBIDDEN') rethrow;
      ref.invalidate(snakesCoupleProvider(account));
      return const SnakesStanding();
    }
  }
  final reading =
      open == null ? null : SnakesReading(session: open, viewerId: account);

  String? lastFinishedId;
  try {
    final past = await readPast(couple.relationshipId, limit: 1);
    lastFinishedId = past.isEmpty ? null : past.first.sessionId;
  } catch (error) {
    debugPrint(
      'Snakes and Ladders: the last finished game did not read: $error',
    );
  }
  return SnakesStanding(
    relationshipId: couple.relationshipId,
    partnerId: couple.partnerId,
    open: reading,
    lastFinishedId: lastFinishedId,
  );
});

/// No relationship is active: there is no couple to play with.
class SnakesNeedsRelationship implements Exception {
  const SnakesNeedsRelationship();
}

/// The server's hourly limit on new games (RATE_LIMITED on create).
class SnakesTooManyGames implements Exception {
  const SnakesTooManyGames();
}

/// The idempotency key of the create in progress: kept across a failure,
/// so a retry cannot make a second game; dropped on success; made anew for
/// another relationship.
class _SnakesCreateKey {
  String? relationshipId;
  String? key;

  String forRelationship(String relationshipId) {
    final kept = key;
    if (kept != null && this.relationshipId == relationshipId) return kept;
    this.relationshipId = relationshipId;
    return key = 'snakes_and_ladders:$relationshipId:${const Uuid().v4()}';
  }
}

final _snakesCreateKeyProvider = Provider<_SnakesCreateKey>(
  (ref) => _SnakesCreateKey(),
);

/// Creates a game for the couple of whoever is signed in now -- or returns the
/// one already open: the server allows one. The idempotency key
/// (`snakes_and_ladders:<relationship>:<uuid>`) is kept across a failure,
/// dropped on success, and made anew for another relationship. Drops the
/// standing.
///
/// Throws SnakesNeedsRelationship with no couple (or when the server says
/// the relationship is not active), SnakesTooManyGames for the hourly
/// limit, a StateError with nobody signed in, and whatever else the read
/// or the write threw.
Future<({String relationshipId, String sessionId})> createSnakesGame(
  ProviderContainer container,
) async {
  final account = container.read(snakesSignedInNowProvider)();
  if (account == null) throw StateError('Nobody is signed in.');
  final couple = await snakesCoupleOf(
    () => container.read(snakesCoupleProvider(account).future),
    () => container.invalidate(snakesCoupleProvider(account)),
  );
  if (couple == null) throw const SnakesNeedsRelationship();

  final keys = container.read(_snakesCreateKeyProvider);
  final key = keys.forRelationship(couple.relationshipId);
  final String sessionId;
  try {
    sessionId = await container
        .read(snakesGatewayProvider)
        .createSession(
          relationshipId: couple.relationshipId,
          idempotencyKey: key,
        );
  } on SnakesApiError catch (error, stack) {
    if (error.code == 'RATE_LIMITED') {
      Error.throwWithStackTrace(const SnakesTooManyGames(), stack);
    }
    if (error.code == 'FORBIDDEN') {
      container.invalidate(snakesCoupleProvider(account));
      Error.throwWithStackTrace(const SnakesNeedsRelationship(), stack);
    }
    rethrow;
  }
  if (keys.key == key) keys.key = null;
  container.invalidate(snakesStandingProvider);
  return (relationshipId: couple.relationshipId, sessionId: sessionId);
}

/// tooManyGames, GameText.needsRelationship(l), or GameText.couldNotStart(l).
String snakesStartFailureText(AppLocalizations l, Object error) {
  if (error is SnakesTooManyGames) return SnakesStrings.tooManyGames(l);
  if (error is SnakesNeedsRelationship) return GameText.needsRelationship(l);
  return GameText.couldNotStart(l);
}
