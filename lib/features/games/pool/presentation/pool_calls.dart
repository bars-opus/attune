import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:convert';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/state/pool_prefs.dart';
import 'package:attune/features/games/pool/presentation/state/pool_provider.dart';
import 'package:attune/features/games/pool/services/pool_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// The reads and writes Pool's screens stand on. As chess_calls.dart.
///
/// No account id is read and kept: "who am I" is asked at the moment of
/// each use, through [poolSignedInNowProvider]; a reading carries the
/// account it was made for; everything kept is kept per session.

/// Who is signed in at the moment it is called.
final poolSignedInNowProvider = Provider<String? Function()>((ref) {
  return () => ref.read(poolClientProvider).auth.currentUser?.id;
});

/// An account's couple: its active relationship and the other member.
@immutable
class PoolCouple {
  const PoolCouple({required this.relationshipId, required this.partnerId});

  final String relationshipId;
  final String partnerId;

  @override
  bool operator ==(Object other) =>
      other is PoolCouple &&
      other.relationshipId == relationshipId &&
      other.partnerId == partnerId;

  @override
  int get hashCode => Object.hash(relationshipId, partnerId);
}

/// The active relationship of [userId] and its other member. Null: none.
/// A relationship whose chat is archived is none, as the server counts it.
final poolCoupleProvider = FutureProvider.family<PoolCouple?, String>((
  ref,
  userId,
) async {
  final row =
      await ref
          .read(poolClientProvider)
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
  return PoolCouple(relationshipId: id, partnerId: partner);
});

/// profiles.display_name of [partnerId], trimmed; null when empty or absent.
final poolPartnerNameProvider = FutureProvider.family<String?, String>((
  ref,
  partnerId,
) async {
  final row =
      await ref
          .read(poolClientProvider)
          .from('profiles')
          .select('display_name')
          .eq('id', partnerId)
          .maybeSingle();
  final name = (row?['display_name'] as String?)?.trim();
  return name == null || name.isEmpty ? null : name;
});

/// The couple of whoever is signed in now, read through [read]. A read that
/// fails, or finds none, is dropped through [drop].
Future<PoolCouple?> poolCoupleOf(
  Future<PoolCouple?> Function() read,
  void Function() drop,
) async {
  final PoolCouple? couple;
  try {
    couple = await read();
  } catch (_) {
    drop();
    rethrow;
  }
  if (couple == null) drop();
  return couple;
}

/// The read in flight per session, so a refresh the player did not cause
/// can ask once more when it settles. A plain holder, not a provider: a
/// provider may not write another while it builds.
class _PoolReads {
  final Map<String, Future<void>> inFlight = {};
  final Set<String> followUps = {};

  void track(String sessionId, Future<PoolReading> asking) {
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

final _poolReadsProvider = Provider<_PoolReads>((ref) => _PoolReads());

/// One game, as the server sends it, for whoever is signed in as the call
/// is made, with the shots above the last one this phone has shown
/// ([PoolSeenShots]). NOT_FOUND and FORBIDDEN are a reading with no
/// session; anything else that fails, fails.
final poolReadingProvider = FutureProvider.family<PoolReading, String>((
  ref,
  sessionId,
) {
  final asking = _askForGame(ref.read, sessionId);
  ref.read(_poolReadsProvider).track(sessionId, asking);
  return asking;
});

Future<PoolReading> _askForGame(
  T Function<T>(ProviderListenable<T>) read,
  String sessionId,
) async {
  final viewer = read(poolSignedInNowProvider)() ?? '';
  final seen = PoolSeenShots.read(read(sharedPreferencesProvider), sessionId);
  try {
    final session = await read(
      poolGatewayProvider,
    ).getState(sessionId, afterShot: seen);
    return PoolReading(session: session, viewerId: viewer);
  } on PoolApiError catch (error) {
    if (error.code == 'NOT_FOUND' || error.code == 'FORBIDDEN') {
      return PoolReading(session: null, viewerId: viewer);
    }
    rethrow;
  }
}

/// A write of the player's worked (or was refused as news): the gate is
/// told, the game is read again, the standing dropped. Never after a write
/// that failed (lesson 1).
void poolWriteLanded(ProviderContainer container, String sessionId) {
  gameWriteLanded(container, sessionId, [poolReadingProvider(sessionId)]);
  container.invalidate(poolStandingProvider);
}

/// Still being read again after a write: only data settles it (lesson 2).
bool poolRereading(ProviderContainer container, String sessionId) =>
    gameRereading(container.read(poolReadingProvider(sessionId)));

/// A refresh the player did not cause (a live event): drops the read, or,
/// while one is in flight, asks once more when it settles. Marks nothing,
/// so one that fails keeps the screen.
void poolReadAgain(ProviderContainer container, String sessionId) {
  final read = poolReadingProvider(sessionId);
  final reads = container.read(_poolReadsProvider);
  final pending = reads.inFlight[sessionId];
  if (pending == null) {
    container.invalidate(read);
    return;
  }
  if (!reads.followUps.add(sessionId)) return;
  unawaited(
    pending.whenComplete(() {
      reads.followUps.remove(sessionId);
      container.invalidate(read);
    }),
  );
}

PoolReading? _heldReading(ProviderContainer container, String sessionId) {
  final read = poolReadingProvider(sessionId);
  if (!container.exists(read)) return null;
  return container.read(read).valueOrNull;
}

/// A shot that did not send, kept so Send again sends the very same bytes
/// at the very same number: the player is never handed a second try.
@immutable
class PoolPendingShot {
  const PoolPendingShot({
    required this.viewerId,
    required this.shotNo,
    required this.input,
    required this.recording,
  });

  final String viewerId;
  final int shotNo;
  final PoolShotInput input;
  final Uint8List recording;
}

/// The kept shot on the phone, so it outlives the app (Spec §8: never a
/// second try, even after the app is closed): `games.pool.pending.<session>`
/// holds the account, the shot number, the input and the recording's bytes.
/// Written before the first send; cleared once the shot is judged, is news,
/// the game expired or the referee refused it.
abstract final class PoolPendingShots {
  static String key(String sessionId) => 'games.pool.pending.$sessionId';

  static String encode(PoolPendingShot shot) => jsonEncode({
    'viewer': shot.viewerId,
    'shot': shot.shotNo,
    'input': shot.input.toJson(),
    'rec': base64Encode(shot.recording),
  });

  /// Null when none is kept, or what is kept cannot be read (it is dropped).
  static PoolPendingShot? read(SharedPreferences prefs, String sessionId) {
    final raw = prefs.getString(key(sessionId));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return PoolPendingShot(
        viewerId: json['viewer']! as String,
        shotNo: json['shot']! as int,
        input: PoolShotInput.fromJson(
          (json['input']! as Map).cast<String, Object?>(),
        ),
        recording: base64Decode(json['rec']! as String),
      );
    } on Object {
      unawaited(prefs.remove(key(sessionId)));
      return null;
    }
  }

  static Future<void> write(
    SharedPreferences prefs,
    String sessionId,
    PoolPendingShot shot,
  ) => prefs.setString(key(sessionId), encode(shot));

  static Future<void> clear(SharedPreferences prefs, String sessionId) =>
      prefs.remove(key(sessionId));
}

/// The shot of each session that did not send: what the phone kept, so a
/// restart still offers Send again and never a fresh try.
final poolPendingShotProvider = StateProvider.family<PoolPendingShot?, String>(
  (ref, sessionId) =>
      PoolPendingShots.read(ref.read(sharedPreferencesProvider), sessionId),
);

/// Drops the kept shot of [reading]'s game once the game has moved past it:
/// another shot number, the game no longer in play, or no longer its
/// shooter's turn. True when one was dropped.
bool poolDropStalePending(ProviderContainer container, PoolReading reading) {
  final session = reading.session;
  if (session == null) return false;
  final sessionId = session.sessionId;
  final pending = container.read(poolPendingShotProvider(sessionId));
  if (pending == null) return false;
  if (session.isActive &&
      session.shotNo == pending.shotNo &&
      session.isMyTurn(pending.viewerId)) {
    return false;
  }
  container.read(poolPendingShotProvider(sessionId).notifier).state = null;
  unawaited(
    PoolPendingShots.clear(container.read(sharedPreferencesProvider), sessionId),
  );
  return true;
}

/// The server answered SESSION_EXPIRED to a write on this game: it will
/// take no shot, so an active read of it is drawn as ended. For the app run.
final poolExpiredProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// The landing page's Join failed for this session: its invitation opens
/// with the failure line showing, and clears this.
final poolJoinFailedProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// What a send came to.
sealed class PoolSendOutcome {
  const PoolSendOutcome();
}

/// The referee judged it (or had: `existing`). Marked and read again; the
/// screen's controls wait for the re-read's data.
class PoolJudged extends PoolSendOutcome {
  const PoolJudged(this.reply);
  final PoolShotReply reply;
}

/// The game is not where the screen thought (STALE_SHOT, NOT_YOUR_TURN,
/// GAME_OVER, …): no failure. Marked and read again.
class PoolNews extends PoolSendOutcome {
  const PoolNews(this.code);
  final String code;
}

/// SESSION_EXPIRED: drawn as ended for the app run, and read again.
class PoolExpired extends PoolSendOutcome {
  const PoolExpired();
}

/// The referee refused the recording or the input (BAD_RECORDING,
/// INVALID_INPUT): nothing was written, nothing is kept and nothing is read
/// again. The table goes back to before the shot and the player takes it
/// again at the same number (PoolStrings.shotNotChecked(l)). A screen inside a
/// write gate throws this outcome so the gate opens.
class PoolRefused extends PoolSendOutcome implements Exception {
  const PoolRefused(this.code);
  final String code;
}

/// It did not send (lost twice, or refused for a reason that is not news):
/// the shot is kept ([poolPendingShotProvider]) and nothing is read again.
/// A screen inside a write gate throws [error] so the gate says it failed.
class PoolFailed extends PoolSendOutcome {
  const PoolFailed(this.error);
  final Object error;
}

/// Sends the shot [input] with [recording] (the engine's encoded bytes),
/// taken at [shotNo] of [sessionId], for whoever is signed in. Throws
/// GameWriteDeclined, having sent nothing, unless the held read offers that
/// shot (poolCanShoot, its number is [shotNo]) and was made for the account
/// signed in now. The service resends a lost reply once itself.
Future<PoolSendOutcome> sendPoolShot(
  ProviderContainer container,
  String sessionId, {
  required int shotNo,
  required PoolShotInput input,
  required Uint8List recording,
}) async {
  final reading = _heldReading(container, sessionId);
  final session = reading?.session;
  if (reading == null ||
      session == null ||
      !poolCanShoot(reading) ||
      session.shotNo != shotNo) {
    throw const GameWriteDeclined();
  }
  if (container.read(poolSignedInNowProvider)() != reading.viewerId) {
    throw const GameWriteDeclined();
  }
  return _send(
    container,
    sessionId,
    PoolPendingShot(
      viewerId: reading.viewerId,
      shotNo: shotNo,
      input: input,
      recording: recording,
    ),
  );
}

/// Send again: the kept shot, the same bytes at the same number, whatever
/// the read shows now (the server answers a stored shot `existing`, and
/// anything else STALE_SHOT). GameWriteDeclined with none kept, or when
/// another account has signed in since.
Future<PoolSendOutcome> resendPoolShot(
  ProviderContainer container,
  String sessionId,
) async {
  final pending = container.read(poolPendingShotProvider(sessionId));
  if (pending == null ||
      container.read(poolSignedInNowProvider)() != pending.viewerId) {
    throw const GameWriteDeclined();
  }
  return _send(container, sessionId, pending);
}

Future<PoolSendOutcome> _send(
  ProviderContainer container,
  String sessionId,
  PoolPendingShot shot,
) async {
  final gateway = container.read(poolGatewayProvider);
  final prefs = container.read(sharedPreferencesProvider);
  final pending = container.read(poolPendingShotProvider(sessionId).notifier);
  // On the phone before it leaves: closing the app now still keeps it.
  await PoolPendingShots.write(prefs, sessionId, shot);
  void drop() {
    pending.state = null;
    unawaited(PoolPendingShots.clear(prefs, sessionId));
  }

  final PoolShotReply reply;
  try {
    reply = await gateway.sendShot(
      sessionId: sessionId,
      shotNo: shot.shotNo,
      input: shot.input,
      recording: shot.recording,
    );
  } on PoolApiError catch (error) {
    if (error.code == 'BAD_RECORDING' || error.code == 'INVALID_INPUT') {
      // The same bytes would be refused again: the shot is dropped, nothing
      // is read again, and the player takes it again at the same number.
      drop();
      debugPrint('Pool: a shot was refused: ${error.code}');
      return PoolRefused(error.code);
    }
    if (!poolRefusalIsNews(error.code)) {
      pending.state = shot;
      debugPrint('Pool: a shot was refused: ${error.code}');
      return PoolFailed(error);
    }
    drop();
    if (error.code == 'SESSION_EXPIRED') {
      container.read(poolExpiredProvider(sessionId).notifier).state = true;
      poolWriteLanded(container, sessionId);
      return const PoolExpired();
    }
    poolWriteLanded(container, sessionId);
    return PoolNews(error.code);
  } catch (error) {
    pending.state = shot;
    // The kind of failure only, never the shot.
    debugPrint('Pool: a shot did not send: ${error.runtimeType}');
    return PoolFailed(error);
  }
  drop();
  // This phone played the shot as it was taken: it is seen here.
  await PoolSeenShots.note(prefs, sessionId, reply.shotNo);
  poolWriteLanded(container, sessionId);
  return PoolJudged(reply);
}

/// [write], then a re-read. Refused as news: no failure, the game is read
/// again and the code returned (RESIGN_INSTEAD offers Resign). Anything
/// else is thrown, with nothing marked or invalidated. Null: it landed.
Future<String?> _writeThenRead(
  ProviderContainer container,
  String sessionId,
  Future<void> Function(PoolGateway gateway) write,
) async {
  final gateway = container.read(poolGatewayProvider);
  try {
    await write(gateway);
  } on PoolApiError catch (error) {
    if (!poolRefusalIsNews(error.code)) rethrow;
    if (error.code == 'SESSION_EXPIRED') {
      container.read(poolExpiredProvider(sessionId).notifier).state = true;
    }
    poolWriteLanded(container, sessionId);
    return error.code;
  }
  poolWriteLanded(container, sessionId);
  return null;
}

/// Ends [sessionId] only while its status is still [status] ('invited' or
/// 'active'). STATE_CHANGED and RESIGN_INSTEAD are news.
Future<String?> poolEndWhile(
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
Future<String?> poolResign(ProviderContainer container, String sessionId) =>
    _writeThenRead(
      container,
      sessionId,
      (gateway) => gateway.resign(sessionId),
    );

/// The couple's completed games, newest first.
final poolPastGamesReaderProvider = Provider<
  Future<List<PoolPastGame>> Function(String relationshipId, {int limit})
>((ref) {
  return (relationshipId, {int limit = PoolTiming.pastGames}) async {
    final rows = await ref
        .read(poolClientProvider)
        .from('game_sessions')
        .select('id, completed_at, winner_user_id, pool_result_reason')
        .eq('relationship_id', relationshipId)
        .eq('game_type', 'pool')
        .eq('status', 'completed')
        .order('completed_at', ascending: false)
        .limit(limit);
    return [
      for (final row in rows)
        if (row['id'] is String &&
            DateTime.tryParse('${row['completed_at']}') != null)
          PoolPastGame(
            sessionId: row['id'] as String,
            completedAt: DateTime.parse('${row['completed_at']}').toUtc(),
            winnerId: row['winner_user_id'] as String?,
            reason: row['pool_result_reason'] as String?,
          ),
    ];
  };
});

/// For the Past games sheet: read each time it opens, the couple with it.
final poolPastGamesProvider = FutureProvider.autoDispose<List<PoolPastGame>>((
  ref,
) async {
  final account = ref.read(poolSignedInNowProvider)();
  if (account == null) return const [];
  ref.invalidate(poolCoupleProvider(account));
  final couple = await poolCoupleOf(
    () => ref.read(poolCoupleProvider(account).future),
    () => ref.invalidate(poolCoupleProvider(account)),
  );
  if (couple == null) return const [];
  return ref.read(poolPastGamesReaderProvider)(
    couple.relationshipId,
    limit: PoolTiming.pastGames,
  );
});

/// Where the couple stands, for [account] (null: nobody): the couple, the
/// open game (get_active_pool_session, which also ends lapsed games), the
/// newest completed game. FORBIDDEN means the couple kept is stale: it is
/// read again once, as Chess's.
final poolStandingProvider = FutureProvider.family<PoolStanding, String?>((
  ref,
  account,
) async {
  if (account == null) return const PoolStanding();
  var couple = await poolCoupleOf(
    () => ref.read(poolCoupleProvider(account).future),
    () => ref.invalidate(poolCoupleProvider(account)),
  );
  if (couple == null) return const PoolStanding();
  final gateway = ref.read(poolGatewayProvider);
  final readPast = ref.read(poolPastGamesReaderProvider);

  PoolSession? open;
  try {
    open = await gateway.getActiveSession(couple.relationshipId);
  } on PoolApiError catch (error) {
    if (error.code != 'FORBIDDEN') rethrow;
    ref.invalidate(poolCoupleProvider(account));
    final again = await poolCoupleOf(
      () => ref.read(poolCoupleProvider(account).future),
      () => ref.invalidate(poolCoupleProvider(account)),
    );
    if (again == null || again == couple) return const PoolStanding();
    couple = again;
    try {
      open = await gateway.getActiveSession(couple.relationshipId);
    } on PoolApiError catch (error) {
      if (error.code != 'FORBIDDEN') rethrow;
      ref.invalidate(poolCoupleProvider(account));
      return const PoolStanding();
    }
  }

  String? lastFinishedId;
  try {
    final past = await readPast(couple.relationshipId, limit: 1);
    lastFinishedId = past.isEmpty ? null : past.first.sessionId;
  } catch (_) {
    debugPrint('Pool: the last finished game did not read.');
  }
  return PoolStanding(
    relationshipId: couple.relationshipId,
    partnerId: couple.partnerId,
    open: open == null ? null : PoolReading(session: open, viewerId: account),
    lastFinishedId: lastFinishedId,
  );
});

/// No relationship is active: there is no couple to play with.
class PoolNeedsRelationship implements Exception {
  const PoolNeedsRelationship();
}

/// The server's hourly limit on new games (RATE_LIMITED on create).
class PoolTooManyGames implements Exception {
  const PoolTooManyGames();
}

/// The idempotency key of the create in progress: kept across a failure,
/// dropped on success, made anew for another relationship.
class _PoolCreateKey {
  String? relationshipId;
  String? key;

  String forRelationship(String relationshipId) {
    final kept = key;
    if (kept != null && this.relationshipId == relationshipId) return kept;
    this.relationshipId = relationshipId;
    return key = 'pool:$relationshipId:${const Uuid().v4()}';
  }
}

final _poolCreateKeyProvider = Provider<_PoolCreateKey>(
  (ref) => _PoolCreateKey(),
);

/// Creates a game for the couple of whoever is signed in now -- or returns
/// the one already open. Drops the standing. Throws PoolNeedsRelationship,
/// PoolTooManyGames, a StateError with nobody signed in, or what failed.
Future<({String relationshipId, String sessionId})> createPoolGame(
  ProviderContainer container,
) async {
  final account = container.read(poolSignedInNowProvider)();
  if (account == null) throw StateError('Nobody is signed in.');
  final couple = await poolCoupleOf(
    () => container.read(poolCoupleProvider(account).future),
    () => container.invalidate(poolCoupleProvider(account)),
  );
  if (couple == null) throw const PoolNeedsRelationship();

  final keys = container.read(_poolCreateKeyProvider);
  final key = keys.forRelationship(couple.relationshipId);
  final String sessionId;
  try {
    sessionId = await container
        .read(poolGatewayProvider)
        .createSession(
          relationshipId: couple.relationshipId,
          idempotencyKey: key,
        );
  } on PoolApiError catch (error, stack) {
    if (error.code == 'RATE_LIMITED') {
      Error.throwWithStackTrace(const PoolTooManyGames(), stack);
    }
    if (error.code == 'FORBIDDEN') {
      container.invalidate(poolCoupleProvider(account));
      Error.throwWithStackTrace(const PoolNeedsRelationship(), stack);
    }
    rethrow;
  }
  if (keys.key == key) keys.key = null;
  container.invalidate(poolStandingProvider);
  return (relationshipId: couple.relationshipId, sessionId: sessionId);
}

/// What a failed start says: too many games, no relationship, or the
/// shared could-not-start words.
String poolStartFailureText(AppLocalizations l, Object error) {
  if (error is PoolTooManyGames) return PoolStrings.tooManyGames(l);
  if (error is PoolNeedsRelationship) return GameText.needsRelationship(l);
  return GameText.couldNotStart(l);
}
