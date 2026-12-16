import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart';
import 'package:attune/features/games/word_hunt/services/word_hunt_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// The reads and writes Word Hunt's screens stand on.
///
/// No account id is read and kept: "who am I" is asked at the moment of
/// each use, through [wordHuntSignedInNowProvider], and everything kept is
/// kept per account or per session.

/// Who is signed in at the moment it is called. The one identity read in
/// Word Hunt.
final wordHuntSignedInNowProvider = Provider<String? Function()>((ref) {
  return () => ref.read(wordHuntClientProvider).auth.currentUser?.id;
});

/// Stamps a reply with when it landed: a clock started now.
///
/// A monotonic stopwatch, never the wall clock: the display clock is the
/// server's pair of timestamps advanced by it.
final wordHuntStampProvider =
    Provider<WordHuntReading Function(WordHuntSession? session)>((ref) {
      return (session) {
        final landed = Stopwatch()..start();
        return WordHuntReading(
          session: session,
          sinceArrival: () => landed.elapsed,
        );
      };
    });

/// An account's couple: its active relationship and the other member.
@immutable
class WordHuntCouple {
  const WordHuntCouple({required this.relationshipId, required this.partnerId});

  final String relationshipId;
  final String partnerId;

  @override
  bool operator ==(Object other) =>
      other is WordHuntCouple &&
      other.relationshipId == relationshipId &&
      other.partnerId == partnerId;

  @override
  int get hashCode => Object.hash(relationshipId, partnerId);
}

/// The active relationship of [userId] and the other member of it. Null:
/// none. A relationship whose chat is archived is none, as the server's
/// own create and open-hunt reads count it.
final wordHuntCoupleProvider = FutureProvider.family<WordHuntCouple?, String>((
  ref,
  userId,
) async {
  final row =
      await ref
          .read(wordHuntClientProvider)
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
  return WordHuntCouple(relationshipId: id, partnerId: partner);
});

/// profiles.display_name of [partnerId], trimmed; null when empty or absent.
final wordHuntPartnerNameProvider = FutureProvider.family<String?, String>((
  ref,
  partnerId,
) async {
  final row =
      await ref
          .read(wordHuntClientProvider)
          .from('profiles')
          .select('display_name')
          .eq('id', partnerId)
          .maybeSingle();
  final name = (row?['display_name'] as String?)?.trim();
  return name == null || name.isEmpty ? null : name;
});

/// What the read of a hunt keeps beside it, per session: a reply a write
/// handed in, waiting to be the read's next value; and the server call in
/// flight. A plain holder, not a StateProvider: a provider may not write
/// another while it builds.
class _WordHuntReplies {
  final Map<String, WordHuntReading> handed = {};
  final Map<String, Future<void>> inFlight = {};

  /// Sessions with a read-again waiting on the read in flight.
  final Set<String> followUps = {};

  void track(String sessionId, Future<WordHuntReading> asking) {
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

final _wordHuntRepliesProvider = Provider<_WordHuntReplies>(
  (ref) => _WordHuntReplies(),
);

/// One hunt, as the server sends it to whoever is signed in. NOT_FOUND and
/// FORBIDDEN are a reading with no session; anything else that fails, fails.
/// A reply handed by wordHuntWriteLanded is returned instead of asking.
///
/// The body is not `async`: a handed reply is returned as a value, so the
/// provider is data at once with no loading in between; otherwise it is
/// the gateway's future. A rebuild drops the future it replaces: a read
/// that lands after a newer one was asked for, or after a reply was
/// handed, is never installed.
final wordHuntReadingProvider = FutureProvider.family<WordHuntReading, String>((
  ref,
  sessionId,
) {
  final replies = ref.read(_wordHuntRepliesProvider);
  final handed = replies.handed.remove(sessionId);
  if (handed != null) return handed;
  final asking = _askForHunt(
    ref.read(wordHuntGatewayProvider),
    ref.read(wordHuntStampProvider),
    sessionId,
  );
  replies.track(sessionId, asking);
  return asking;
});

Future<WordHuntReading> _askForHunt(
  WordHuntGateway gateway,
  WordHuntReading Function(WordHuntSession?) stamp,
  String sessionId,
) async {
  try {
    final session = await gateway.getState(sessionId);
    return stamp(session);
  } on WordHuntApiError catch (error) {
    if (error.code == 'NOT_FOUND' || error.code == 'FORBIDDEN') {
      return stamp(null);
    }
    rethrow;
  }
}

/// A write of the player's worked. The gate is told first. With [reply]: it
/// becomes the read's value at once, with no call -- unless the read
/// already shows a later state (wordHuntReplyIsBehind), when the hunt is read
/// again instead; and when a read was in flight, one more read follows the
/// reply. Without: the hunt is read again. The standing is dropped either way.
///
/// Through the container: by the time a write comes back the screen that
/// made it may be gone.
void wordHuntWriteLanded(
  ProviderContainer container,
  String sessionId, {
  WordHuntReading? reply,
}) {
  final read = wordHuntReadingProvider(sessionId);
  final replies = container.read(_wordHuntRepliesProvider);

  final replySession = reply?.session;
  final current =
      container.exists(read) ? container.read(read).valueOrNull?.session : null;
  if (reply == null ||
      (current != null &&
          replySession != null &&
          wordHuntReplyIsBehind(current, replySession))) {
    gameWriteLanded(container, sessionId, [read]);
    container.invalidate(wordHuntStandingProvider);
    return;
  }

  final pending = replies.inFlight[sessionId];
  replies.handed[sessionId] = reply;
  gameWriteLanded(container, sessionId, [read]);
  // Taken now: the holder is empty when this returns, so a later drop of
  // the read asks the server.
  container.read(read);
  replies.handed.remove(sessionId);
  container.invalidate(wordHuntStandingProvider);
  if (pending != null) {
    // What was in flight was asked before the reply and is dropped; it may
    // have been asked because something else moved (a live event), so the
    // hunt is read once more after it.
    unawaited(pending.whenComplete(() => container.invalidate(read)));
  }
}

/// The player's attempt ended (Stop looking, the find, the clock): the
/// game's card -- the hub's In play row and the chat's card -- is read
/// again. The end is written to word_hunt_attempts, which the card does
/// not stream, so without this the finisher would read "Your turn" until
/// the partner finished. The card keeps its last value while it re-reads.
///
/// Through the container: the screen that made the write may be gone.
void wordHuntAttemptEnded(ProviderContainer container, String sessionId) {
  container.invalidate(gameCardProvider(sessionId));
}

/// Still being read again after a write: only data settles it.
bool wordHuntRereading(ProviderContainer container, String sessionId) {
  return gameRereading(container.read(wordHuntReadingProvider(sessionId)));
}

/// A refresh the player did not cause: drops the read, unless one is in
/// flight. Marks nothing, so one that fails keeps the screen.
///
/// Skipped while a read is in flight, it is never the last word: the read
/// is dropped once more when that one settles, however it settles (it may
/// have been asked before what this call was made for). Several skipped
/// calls ask once.
void wordHuntReadAgain(ProviderContainer container, String sessionId) {
  final read = wordHuntReadingProvider(sessionId);
  final replies = container.read(_wordHuntRepliesProvider);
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

/// Ends [sessionId] for the couple -- but only after reading, inside this
/// call, that it is still what the screen was drawn for: an invitation for
/// [status] 'invited', the Start step for 'active'. Null: the end was sent
/// and worked (or the hunt was already over). A reading: the hunt as just
/// read, which was not that (or was not found): nothing was sent; or the
/// server refused the end with STATE_CHANGED and this is the hunt read
/// again: nothing was ended. Throws what a read or the end threw --
/// GAME_IN_PROGRESS included, for its caller to say.
///
/// The read keeps a stale screen from sending anything. What only the
/// server could close -- the partner's Join landing between this read and
/// the write -- is closed by the write itself: it carries [status], and the
/// server ends the hunt under its row lock only while it is still in that
/// state, and, for 'active', only while nobody has started.
///
/// Each read is made for whoever is signed in as it is made: the server
/// answers the caller. It calls wordHuntWriteLanded for nothing: its
/// callers do.
Future<WordHuntReading?> wordHuntEndWhile(
  ProviderContainer container,
  String sessionId, {
  required String status,
}) async {
  assert(
    status == 'invited' || status == 'active',
    'An end is drawn for an invitation or the Start step, not $status.',
  );
  final gateway = container.read(wordHuntGatewayProvider);
  final stamp = container.read(wordHuntStampProvider);
  Future<WordHuntReading> readNow() =>
      _askForHunt(gateway, stamp, sessionId);

  final checked = await readNow();
  final session = checked.session;
  final drawnFor =
      session != null &&
      (status == 'invited'
          ? session.isInvited
          : wordHuntStepFor(session) == WordHuntStepKind.start);
  if (!drawnFor) return checked;
  try {
    await gateway.declineSession(sessionId, whileStatus: status);
  } on WordHuntApiError catch (error) {
    // The hunt moved on between the read and the write: news, not a
    // failure. Drawn as it now is. (Its message is the server's fallback
    // sentence, and is never shown.)
    if (error.code != 'STATE_CHANGED') rethrow;
    return readNow();
  }
  return null;
}

/// The couple's completed hunts, newest first.
final wordHuntPastHuntsReaderProvider = Provider<
  Future<List<WordHuntPastHunt>> Function(String relationshipId, {int limit})
>((ref) {
  return (relationshipId, {int limit = WordHuntTiming.pastHunts}) async {
    final rows = await ref
        .read(wordHuntClientProvider)
        .from('game_sessions')
        .select('id, completed_at')
        .eq('relationship_id', relationshipId)
        .eq('game_type', 'word_hunt')
        .eq('status', 'completed')
        .order('completed_at', ascending: false)
        .limit(limit);
    return [
      for (final row in rows)
        if (row['id'] is String &&
            DateTime.tryParse('${row['completed_at']}') != null)
          WordHuntPastHunt(
            sessionId: row['id'] as String,
            completedAt: DateTime.parse('${row['completed_at']}').toUtc(),
          ),
    ];
  };
});

/// The couple of whoever is signed in now, read through [read]. A read
/// that fails, or finds none, is dropped through [drop]: kept, every later
/// read would meet it for the rest of the app run (a relationship made
/// since included). The one such helper: the screens and the controller
/// both read the couple through it.
Future<WordHuntCouple?> wordHuntCoupleOf(
  Future<WordHuntCouple?> Function() read,
  void Function() drop,
) async {
  final WordHuntCouple? couple;
  try {
    couple = await read();
  } catch (_) {
    drop();
    rethrow;
  }
  if (couple == null) drop();
  return couple;
}

/// For the Past games sheet: read each time it opens, the couple with it
/// (never through a couple kept from before a relationship changed).
final wordHuntPastHuntsProvider =
    FutureProvider.autoDispose<List<WordHuntPastHunt>>((ref) async {
      final account = ref.read(wordHuntSignedInNowProvider)();
      if (account == null) return const [];
      ref.invalidate(wordHuntCoupleProvider(account));
      final couple = await wordHuntCoupleOf(
        () => ref.read(wordHuntCoupleProvider(account).future),
        () => ref.invalidate(wordHuntCoupleProvider(account)),
      );
      if (couple == null) return const [];
      return ref.read(wordHuntPastHuntsReaderProvider)(
        couple.relationshipId,
        limit: WordHuntTiming.pastHunts,
      );
    });

/// Where the couple stands, for [account] (wordHuntSignedInNowProvider at the
/// moment it is watched; null: nobody).
///
/// The couple, then the open hunt (get_active_word_hunt_session, which also
/// expires stale hunts), then the newest completed hunt. The server's
/// FORBIDDEN means the couple kept is stale: it is read again once, and a
/// different couple is carried on with (a relationship ended and another
/// begun in the same app run); otherwise no couple. A past-hunts read that
/// fails leaves
/// [WordHuntStanding.lastFinishedId] null: the open hunt is still shown.
final wordHuntStandingProvider =
    FutureProvider.family<WordHuntStanding, String?>((ref, account) async {
      if (account == null) return const WordHuntStanding();
      var couple = await wordHuntCoupleOf(
        () => ref.read(wordHuntCoupleProvider(account).future),
        () => ref.invalidate(wordHuntCoupleProvider(account)),
      );
      if (couple == null) return const WordHuntStanding();
      final gateway = ref.read(wordHuntGatewayProvider);
      final stamp = ref.read(wordHuntStampProvider);
      final readPast = ref.read(wordHuntPastHuntsReaderProvider);

      WordHuntSession? open;
      try {
        open = await gateway.getActiveSession(couple.relationshipId);
      } on WordHuntApiError catch (error) {
        if (error.code != 'FORBIDDEN') rethrow;
        // The relationship is no longer active: the couple read is stale.
        // Read once more; another couple, if any, is the one that stands.
        ref.invalidate(wordHuntCoupleProvider(account));
        final again = await wordHuntCoupleOf(
          () => ref.read(wordHuntCoupleProvider(account).future),
          () => ref.invalidate(wordHuntCoupleProvider(account)),
        );
        if (again == null || again == couple) return const WordHuntStanding();
        couple = again;
        try {
          open = await gateway.getActiveSession(couple.relationshipId);
        } on WordHuntApiError catch (error) {
          if (error.code != 'FORBIDDEN') rethrow;
          ref.invalidate(wordHuntCoupleProvider(account));
          return const WordHuntStanding();
        }
      }
      final reading = open == null ? null : stamp(open);

      String? lastFinishedId;
      try {
        final past = await readPast(couple.relationshipId, limit: 1);
        lastFinishedId = past.isEmpty ? null : past.first.sessionId;
      } catch (error) {
        debugPrint('Word Hunt: the last finished hunt did not read: $error');
      }
      return WordHuntStanding(
        relationshipId: couple.relationshipId,
        partnerId: couple.partnerId,
        open: reading,
        lastFinishedId: lastFinishedId,
      );
    });

/// The landing page's Join failed for this session: its invitation opens
/// with the failure line showing, and clears this.
final wordHuntJoinFailedProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// No relationship is active: there is no couple to play with.
class WordHuntNeedsRelationship implements Exception {
  const WordHuntNeedsRelationship();
}

/// The server's hourly limit on new games (RATE_LIMITED on create).
class WordHuntTooManyGames implements Exception {
  const WordHuntTooManyGames();
}

/// The idempotency key of the create in progress: kept across a failure,
/// so a retry cannot make a second hunt; dropped on success; made anew for
/// another relationship.
class _WordHuntCreateKey {
  String? relationshipId;
  String? key;

  String forRelationship(String relationshipId) {
    final kept = key;
    if (kept != null && this.relationshipId == relationshipId) return kept;
    this.relationshipId = relationshipId;
    return key = 'word_hunt:$relationshipId:${const Uuid().v4()}';
  }
}

final _wordHuntCreateKeyProvider = Provider<_WordHuntCreateKey>(
  (ref) => _WordHuntCreateKey(),
);

/// Creates a hunt for the couple of whoever is signed in now -- or returns the
/// one already open: the server allows one. The idempotency key
/// (`word_hunt:<relationship>:<uuid>`) is kept across a failure, dropped on
/// success, and made anew for another relationship. Drops the standing.
///
/// Throws WordHuntNeedsRelationship with no couple (or when the server
/// says the relationship is not active), WordHuntTooManyGames for the
/// hourly limit, and whatever else the read or the write threw.
Future<({String relationshipId, String sessionId})> createWordHunt(
  ProviderContainer container,
) async {
  final account = container.read(wordHuntSignedInNowProvider)();
  if (account == null) throw StateError('Nobody is signed in.');
  final couple = await wordHuntCoupleOf(
    () => container.read(wordHuntCoupleProvider(account).future),
    () => container.invalidate(wordHuntCoupleProvider(account)),
  );
  if (couple == null) throw const WordHuntNeedsRelationship();

  final keys = container.read(_wordHuntCreateKeyProvider);
  final key = keys.forRelationship(couple.relationshipId);
  final String sessionId;
  try {
    sessionId = await container
        .read(wordHuntGatewayProvider)
        .createSession(
          relationshipId: couple.relationshipId,
          idempotencyKey: key,
        );
  } on WordHuntApiError catch (error, stack) {
    if (error.code == 'RATE_LIMITED') {
      Error.throwWithStackTrace(const WordHuntTooManyGames(), stack);
    }
    if (error.code == 'FORBIDDEN') {
      container.invalidate(wordHuntCoupleProvider(account));
      Error.throwWithStackTrace(const WordHuntNeedsRelationship(), stack);
    }
    rethrow;
  }
  if (keys.key == key) keys.key = null;
  container.invalidate(wordHuntStandingProvider);
  return (relationshipId: couple.relationshipId, sessionId: sessionId);
}

/// tooManyGames, GameText.needsRelationship(l), or GameText.couldNotStart(l).
String wordHuntStartFailureText(AppLocalizations l, Object error) {
  if (error is WordHuntTooManyGames) return WordHuntStrings.tooManyGames(l);
  if (error is WordHuntNeedsRelationship) return GameText.needsRelationship(l);
  return GameText.couldNotStart(l);
}
