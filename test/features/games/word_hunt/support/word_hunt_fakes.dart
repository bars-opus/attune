import 'dart:async';

import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/services/word_hunt_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../platform/support/controlled_live.dart';

/// The viewer of every fake hunt, unless told otherwise.
const String wordHuntMe = 'me';

/// The viewer's partner.
const String wordHuntPartner = 'ama';

/// Their couple.
const String wordHuntRelationship = 'rel-1';

/// The hidden word of every fake hunt.
const String wordHuntWord = 'HEART';

/// Ten rows of ten letters; HEART lies once, in row 2 from column 1.
const List<String> wordHuntGrid = [
  'QWZRTYUIOP',
  'ASDFGJKLMN',
  'BHEARTCVXZ',
  'PLMKONIJBU',
  'YGVTFCRDXE',
  'ZSWAQPLOKM',
  'NJIUHBYGVT',
  'FCRDXESZWA',
  'QOPLKMNJIU',
  'HBGVYTFCDR',
];

/// Where [wordHuntWord] lies in [wordHuntGrid], first letter first.
const List<WordHuntCell> wordHuntPlacement = [
  WordHuntCell(2, 1),
  WordHuntCell(2, 2),
  WordHuntCell(2, 3),
  WordHuntCell(2, 4),
  WordHuntCell(2, 5),
];

/// When the server built its answer, unless told otherwise.
final DateTime wordHuntObservedAt = DateTime.utc(2026, 11, 27, 12, 0, 30);

/// What has happened in one hunt, as the server holds it -- including what
/// it withholds from the viewer (the partner's attempt until both are
/// over). [payload] is what `word_hunt_state_payload` sends the [viewer].
///
/// Asserts what the server's constraints never allow, so a test cannot
/// build a hunt that could not exist: an attempt over that never started;
/// a time on anything but a find; an invitation with an attempt; a hunt
/// completed before both attempts are over.
@immutable
class WordHuntFacts {
  const WordHuntFacts({
    this.sessionId = 's1',
    this.relationshipId = wordHuntRelationship,
    this.status = 'active',
    this.viewer = wordHuntMe,
    this.partnerId = wordHuntPartner,
    this.viewerSent = false,
    this.started = false,
    this.mine = WordHuntStatus.inProgress,
    this.myMs,
    this.secondsSinceStart = 30,
    this.partnerStarted = false,
    this.partner = WordHuntStatus.inProgress,
    this.partnerMs,
    this.partnerSecondsSinceStart = 30,
    this.puzzle = true,
    this.observedAt,
  }) : assert(
         mine != WordHuntStatus.didNotPlay &&
             partner != WordHuntStatus.didNotPlay,
         'didNotPlay is no attempt: leave started false',
       ),
       assert(
         started || mine == WordHuntStatus.inProgress,
         'an attempt over that never started',
       ),
       assert(
         partnerStarted || partner == WordHuntStatus.inProgress,
         'the partner\'s attempt over without a start',
       ),
       assert(
         myMs == null || mine == WordHuntStatus.found,
         'only a find carries a time',
       ),
       assert(
         partnerMs == null || partner == WordHuntStatus.found,
         'only a find carries a time',
       ),
       assert(
         status != 'invited' || (!started && !partnerStarted),
         'an invitation has no attempt',
       ),
       assert(
         status != 'completed' ||
             (started &&
                 mine != WordHuntStatus.inProgress &&
                 partnerStarted &&
                 partner != WordHuntStatus.inProgress),
         'completed only when both attempts are over',
       ),
       assert(
         status != 'abandoned' ||
             ((!started || mine != WordHuntStatus.inProgress) &&
                 (!partnerStarted || partner != WordHuntStatus.inProgress)),
         'an abandoned hunt\'s attempts are over',
       );

  final String sessionId;
  final String relationshipId;

  /// invited, active, completed, abandoned.
  final String status;

  /// Who the payload is for, and their partner.
  final String viewer;
  final String partnerId;

  /// The viewer sent the invitation (else the partner did).
  final bool viewerSent;

  /// The viewer tapped Start; [mine] is how their attempt stands, [myMs]
  /// its time if it is a find (left out: [secondsSinceStart] in ms).
  final bool started;
  final WordHuntStatus mine;
  final int? myMs;

  /// Seconds from the viewer's Start to [observedAt].
  final int secondsSinceStart;

  /// The same, for the partner's attempt.
  final bool partnerStarted;
  final WordHuntStatus partner;
  final int? partnerMs;
  final int partnerSecondsSinceStart;

  /// False: the hunt has no puzzle row (decision 6): no word length, and
  /// a grid and a word of null once started.
  final bool puzzle;

  /// When the server answered; left out, [wordHuntObservedAt].
  final DateTime? observedAt;

  DateTime get _observed => observedAt ?? wordHuntObservedAt;

  bool get isOver => status == 'completed' || status == 'abandoned';

  /// As the server reckons it: the hunt is over, or both attempts are.
  bool get bothTerminal =>
      isOver ||
      (started && mine.isTerminal && partnerStarted && partner.isTerminal);

  /// The same hunt as the partner's phone is told it.
  WordHuntFacts get swapped => WordHuntFacts(
    sessionId: sessionId,
    relationshipId: relationshipId,
    status: status,
    viewer: partnerId,
    partnerId: viewer,
    viewerSent: !viewerSent,
    started: partnerStarted,
    mine: partner,
    myMs: partnerMs,
    secondsSinceStart: partnerSecondsSinceStart,
    partnerStarted: started,
    partner: mine,
    partnerMs: myMs,
    partnerSecondsSinceStart: secondsSinceStart,
    puzzle: puzzle,
    observedAt: observedAt,
  );

  WordHuntFacts copyWith({
    String? sessionId,
    String? status,
    bool? viewerSent,
    bool? started,
    WordHuntStatus? mine,
    int? myMs,
    int? secondsSinceStart,
    bool? partnerStarted,
    WordHuntStatus? partner,
    int? partnerMs,
    int? partnerSecondsSinceStart,
    bool? puzzle,
    DateTime? observedAt,
  }) => WordHuntFacts(
    sessionId: sessionId ?? this.sessionId,
    relationshipId: relationshipId,
    status: status ?? this.status,
    viewer: viewer,
    partnerId: partnerId,
    viewerSent: viewerSent ?? this.viewerSent,
    started: started ?? this.started,
    mine: mine ?? this.mine,
    myMs: myMs ?? this.myMs,
    secondsSinceStart: secondsSinceStart ?? this.secondsSinceStart,
    partnerStarted: partnerStarted ?? this.partnerStarted,
    partner: partner ?? this.partner,
    partnerMs: partnerMs ?? this.partnerMs,
    partnerSecondsSinceStart:
        partnerSecondsSinceStart ?? this.partnerSecondsSinceStart,
    puzzle: puzzle ?? this.puzzle,
    observedAt: observedAt ?? this.observedAt,
  );

  static String _wire(WordHuntStatus status) => switch (status) {
    WordHuntStatus.inProgress => 'in_progress',
    WordHuntStatus.found => 'found',
    WordHuntStatus.gaveUp => 'gave_up',
    WordHuntStatus.timedOut => 'timed_out',
    WordHuntStatus.didNotPlay => 'did_not_play',
  };

  /// What `word_hunt_state_payload` sends the [viewer]
  /// (`20260936130000_word_hunt_play.sql:14-113`): the grid, the word and
  /// the viewer's attempt only once they have started; the partner's
  /// attempt and the placement only once both are over. Withheld keys are
  /// ABSENT, never null. Without a puzzle, `word_length` (and, once
  /// started, `grid` and `word`) are present and null.
  Map<String, dynamic> get payload {
    final observed = _observed;
    final startedAt = observed.subtract(Duration(seconds: secondsSinceStart));
    final ms =
        mine == WordHuntStatus.found
            ? (myMs ?? secondsSinceStart * 1000)
            : null;
    return {
      'session_id': sessionId,
      'relationship_id': relationshipId,
      'initiator_id': viewerSent ? viewer : partnerId,
      'status': status,
      'user_a': viewer,
      'user_b': partnerId,
      'partner_id': partnerId,
      'created_at':
          observed.subtract(const Duration(hours: 1)).toIso8601String(),
      'word_length': puzzle ? wordHuntWord.length : null,
      'server_observed_at': observed.toIso8601String(),
      'both_terminal': bothTerminal,
      if (started) ...{
        'grid': puzzle ? wordHuntGrid : null,
        'word': puzzle ? wordHuntWord : null,
        'my_status': _wire(mine),
        'my_started_at': startedAt.toIso8601String(),
        'my_finished_at':
            mine.isTerminal
                ? startedAt
                    .add(Duration(milliseconds: ms ?? secondsSinceStart * 1000))
                    .toIso8601String()
                : null,
        'my_elapsed_ms': ms,
        'my_deadline_at':
            startedAt.add(const Duration(minutes: 10)).toIso8601String(),
      },
      if (bothTerminal) ...{
        if (partnerStarted) ...{
          'partner_status': _wire(partner),
          'partner_elapsed_ms':
              partner == WordHuntStatus.found
                  ? (partnerMs ?? partnerSecondsSinceStart * 1000)
                  : null,
        } else
          'partner_status': 'did_not_play',
        'placement':
            puzzle
                ? [for (final cell in wordHuntPlacement) cell.toJson()]
                : null,
      },
    };
  }
}

/// The server's JSON for a hunt, by what has happened: see [WordHuntFacts].
Map<String, dynamic> wordHuntPayload({
  String sessionId = 's1',
  String status = 'active',
  bool viewerSent = false,
  bool started = false,
  WordHuntStatus mine = WordHuntStatus.inProgress,
  int? myMs,
  int secondsSinceStart = 30,
  bool partnerStarted = false,
  WordHuntStatus partner = WordHuntStatus.inProgress,
  int? partnerMs,
  bool puzzle = true,
  DateTime? observedAt,
}) =>
    WordHuntFacts(
      sessionId: sessionId,
      status: status,
      viewerSent: viewerSent,
      started: started,
      mine: mine,
      myMs: myMs,
      secondsSinceStart: secondsSinceStart,
      partnerStarted: partnerStarted,
      partner: partner,
      partnerMs: partnerMs,
      puzzle: puzzle,
      observedAt: observedAt,
    ).payload;

/// [wordHuntPayload], parsed as the app parses it.
WordHuntSession wordHuntSession({
  String sessionId = 's1',
  String status = 'active',
  bool viewerSent = false,
  bool started = false,
  WordHuntStatus mine = WordHuntStatus.inProgress,
  int? myMs,
  int secondsSinceStart = 30,
  bool partnerStarted = false,
  WordHuntStatus partner = WordHuntStatus.inProgress,
  int? partnerMs,
  bool puzzle = true,
  DateTime? observedAt,
}) => WordHuntSession.fromJson(
  wordHuntPayload(
    sessionId: sessionId,
    status: status,
    viewerSent: viewerSent,
    started: started,
    mine: mine,
    myMs: myMs,
    secondsSinceStart: secondsSinceStart,
    partnerStarted: partnerStarted,
    partner: partner,
    partnerMs: partnerMs,
    puzzle: puzzle,
    observedAt: observedAt,
  ),
);

/// A refusal as the server words it (only its code is read).
WordHuntApiError wordHuntRefusal(String code) =>
    WordHuntApiError(code: code, message: 'server sentence for $code');

/// One call made to [FakeWordHuntGateway], with what it was handed.
typedef WordHuntGatewayCall =
    ({
      String name,
      String? sessionId,
      String? relationshipId,
      String? idempotencyKey,
      List<WordHuntCell>? cells,
    });

/// The server, and the account the phone is signed in as.
///
/// - [hunt] is the one hunt the server holds (null: none, so a read is
///   `NOT_FOUND`). Each call answers it as the server does for the account
///   [signedIn]: the viewer's payload, the partner's (the facts swapped),
///   or `FORBIDDEN` for anyone else; `UNAUTHORIZED` with nobody signed in.
///   The test may change [hunt] between calls.
/// - The writes move [hunt] the server's way, with the server's refusals
///   (`20260936190000…`, `…200000…`, `…210000…`): Join makes an
///   invitation active (refused to its sender, `FORBIDDEN`; an active hunt
///   is success; anything else `SESSION_EXPIRED`); Not now / Cancel abandon
///   an invitation (`GAME_IN_PROGRESS` once joined; an ended hunt is
///   success); Start starts the caller's clock and answers the puzzle
///   (`NOT_STARTED` on an invitation; already started: the stored state);
///   a guess on the placement (either way round) is a find, anything else
///   of the right length a miss, any other length `INVALID_INPUT`, no
///   puzzle `NO_PUZZLE`; Stop looking gives up (`NOT_STARTED` before
///   Start). A guess or Stop looking ten minutes after Start times the
///   attempt out instead, as does a read. When both attempts are over the
///   hunt completes. Create makes an invitation from the caller, or returns
///   the couple's open hunt, or replays a known key. The 300 ms limiter is
///   not modelled: use [failNext] with `RATE_LIMITED`.
/// - [log] records every call, in order; [calls] their names.
/// - [holdNext]: the next call of a name is answered on a [Completer] the
///   test made. The server acts when the call is made; only its reply is
///   slow -- a held read answers the hunt as it was when it was asked.
/// - [failNext]: the next call of a name throws, by default without the
///   server doing anything (a refusal, or a call that never arrived); with
///   `applied: true`, after the server did it (a reply lost on the way).
/// - The couple ([couples]), the partner's name ([partnerNames]) and past
///   hunts ([pastHunts]) are the tables [wordHuntOverrides] answers from;
///   each read of them is recorded.
class FakeWordHuntGateway implements WordHuntGateway {
  FakeWordHuntGateway({
    this.hunt = const WordHuntFacts(),
    Map<String, WordHuntCouple?>? couples,
  }) : couples =
           couples ??
           {
             wordHuntMe: const WordHuntCouple(
               relationshipId: wordHuntRelationship,
               partnerId: wordHuntPartner,
             ),
             wordHuntPartner: const WordHuntCouple(
               relationshipId: wordHuntRelationship,
               partnerId: wordHuntMe,
             ),
           };

  static const Set<String> names = {
    'createSession',
    'acceptSession',
    'declineSession',
    'start',
    'submit',
    'giveUp',
    'getState',
    'getActiveSession',
  };

  /// The hunt the server holds. Null: no such hunt.
  WordHuntFacts? hunt;

  /// When set, `get_active_word_hunt_session` answers this hunt instead of
  /// [hunt] -- the rare reply the server can give of a hunt it found open
  /// that its own state read then swept over.
  WordHuntFacts? openReadsAs;

  /// Who is signed in on the phone, which is who the server takes the
  /// caller to be. [wordHuntOverrides] sets it; change it to switch account.
  String? signedIn = wordHuntMe;

  /// Each account's active relationship and the other member; an account
  /// not here has none.
  final Map<String, WordHuntCouple?> couples;

  /// Every account the couple was asked for, in order.
  final List<String> coupleReads = [];

  /// Every partner id a name was asked for, in order.
  final List<String> nameReads = [];

  /// The couple's earlier completed hunts, newest first. A [hunt] that is
  /// completed is listed before them, as the server's query would.
  final List<WordHuntPastHunt> pastHunts = [];

  /// Every past-hunts read: the relationship and the limit, in order.
  final List<({String relationshipId, int limit})> pastReads = [];

  /// While true, a past-hunts read fails, as a query that cannot reach the
  /// server.
  bool pastReadsFail = false;

  /// The id of the next hunt create makes.
  String nextSessionId = 's2';

  /// Runs as each call is made, before it is answered.
  void Function(String name)? onCall;

  final List<WordHuntGatewayCall> log = [];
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
    _holds[name] = completer;
  }

  void failNext(String name, Object error, {bool applied = false}) {
    _known(name);
    _failures[name] = (error: error, applied: applied);
  }

  void _known(String name) {
    if (!names.contains(name)) {
      throw ArgumentError.value(name, 'name', 'not a WordHuntGateway call');
    }
  }

  Future<T> _call<T>(
    String name,
    T Function() answer, {
    String? sessionId,
    String? relationshipId,
    String? idempotencyKey,
    List<WordHuntCell>? cells,
  }) async {
    log.add((
      name: name,
      sessionId: sessionId,
      relationshipId: relationshipId,
      idempotencyKey: idempotencyKey,
      cells: cells,
    ));
    onCall?.call(name);
    final failure = _failures.remove(name);
    final held = _holds.remove(name);
    // The server acts now; only the reply is held.
    T? result;
    Object? refusal;
    if (failure == null || failure.applied) {
      try {
        result = answer();
      } catch (error) {
        refusal = error;
      }
    }
    if (held != null) await held.future;
    if (failure != null) throw failure.error;
    if (refusal != null) throw refusal;
    return result as T;
  }

  /// [hunt] from the caller's side, or the server's refusal.
  WordHuntFacts _seen(String sessionId) {
    final caller = signedIn;
    if (caller == null) throw wordHuntRefusal('UNAUTHORIZED');
    final held = hunt;
    if (held == null || held.sessionId != sessionId) {
      throw wordHuntRefusal('NOT_FOUND');
    }
    if (caller == held.viewer) return held;
    if (caller == held.partnerId) return held.swapped;
    throw wordHuntRefusal('FORBIDDEN');
  }

  /// Stores [seen] (the caller's side) back as the hunt, and completes it
  /// when both attempts are over (word_hunt_maybe_complete).
  WordHuntFacts _store(WordHuntFacts seen) {
    var next = seen;
    if (next.status == 'active' &&
        next.started &&
        next.mine.isTerminal &&
        next.partnerStarted &&
        next.partner.isTerminal) {
      next = next.copyWith(status: 'completed');
    }
    hunt = signedIn == hunt!.viewer ? next : next.swapped;
    return next;
  }

  /// The caller's attempt timed out when ten minutes have passed.
  WordHuntFacts _expired(WordHuntFacts seen) {
    var next = seen;
    if (next.started &&
        next.mine == WordHuntStatus.inProgress &&
        next.secondsSinceStart >= 600) {
      next = next.copyWith(mine: WordHuntStatus.timedOut);
    }
    if (next.partnerStarted &&
        next.partner == WordHuntStatus.inProgress &&
        next.partnerSecondsSinceStart >= 600) {
      next = next.copyWith(partner: WordHuntStatus.timedOut);
    }
    return next;
  }

  WordHuntSession _parse(WordHuntFacts seen) =>
      WordHuntSession.fromJson(seen.payload);

  @override
  Future<WordHuntSession> getState(String sessionId) => _call(
    'getState',
    sessionId: sessionId,
    () => _parse(_store(_expired(_seen(sessionId)))),
  );

  @override
  Future<WordHuntSession?> getActiveSession(String relationshipId) =>
      _call('getActiveSession', relationshipId: relationshipId, () {
        final caller = signedIn;
        if (caller == null) throw wordHuntRefusal('UNAUTHORIZED');
        if (couples[caller]?.relationshipId != relationshipId) {
          throw wordHuntRefusal('FORBIDDEN');
        }
        final forced = openReadsAs;
        if (forced != null) {
          return _parse(caller == forced.viewer ? forced : forced.swapped);
        }
        final held = hunt;
        if (held == null ||
            held.relationshipId != relationshipId ||
            held.isOver) {
          return null;
        }
        return _parse(_store(_expired(_seen(held.sessionId))));
      });

  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) => _call(
    'createSession',
    relationshipId: relationshipId,
    idempotencyKey: idempotencyKey,
    () {
      final caller = signedIn;
      if (caller == null) throw wordHuntRefusal('UNAUTHORIZED');
      final couple = couples[caller];
      if (couple?.relationshipId != relationshipId) {
        throw wordHuntRefusal('FORBIDDEN');
      }
      final replay = _keys[idempotencyKey];
      if (replay != null) return replay;
      final held = hunt;
      if (held != null &&
          held.relationshipId == relationshipId &&
          !held.isOver) {
        return _keys[idempotencyKey] = held.sessionId;
      }
      if (held != null && held.status == 'completed') {
        pastHunts.insert(
          0,
          WordHuntPastHunt(
            sessionId: held.sessionId,
            completedAt: held._observed,
          ),
        );
      }
      final made = nextSessionId;
      hunt = WordHuntFacts(
        sessionId: made,
        relationshipId: relationshipId,
        status: 'invited',
        viewer: caller,
        partnerId: couple!.partnerId,
        viewerSent: true,
      );
      return _keys[idempotencyKey] = made;
    },
  );

  @override
  Future<void> acceptSession(String sessionId) =>
      _call('acceptSession', sessionId: sessionId, () {
        final seen = _seen(sessionId);
        if (seen.status == 'active') return;
        if (seen.status != 'invited') throw wordHuntRefusal('SESSION_EXPIRED');
        if (seen.viewerSent) throw wordHuntRefusal('FORBIDDEN');
        _store(seen.copyWith(status: 'active'));
      });

  @override
  Future<void> declineSession(String sessionId) =>
      _call('declineSession', sessionId: sessionId, () {
        final seen = _seen(sessionId);
        if (seen.isOver) return;
        if (seen.status != 'invited') throw wordHuntRefusal('GAME_IN_PROGRESS');
        _store(seen.copyWith(status: 'abandoned'));
      });

  @override
  Future<WordHuntSession> start(String sessionId) => _call(
    'start',
    sessionId: sessionId,
    () {
      final seen = _expired(_seen(sessionId));
      if (seen.started) return _parse(_store(seen));
      if (seen.status == 'invited') throw wordHuntRefusal('NOT_STARTED');
      if (seen.status != 'active') throw wordHuntRefusal('SESSION_EXPIRED');
      return _parse(_store(seen.copyWith(started: true, secondsSinceStart: 0)));
    },
  );

  @override
  Future<WordHuntSubmission> submit({
    required String sessionId,
    required List<WordHuntCell> cells,
  }) => _call('submit', sessionId: sessionId, cells: cells, () {
    final seen = _seen(sessionId);
    if (!seen.started) throw wordHuntRefusal('NOT_STARTED');
    if (seen.mine.isTerminal) {
      return WordHuntSubmission(
        hit: seen.mine == WordHuntStatus.found,
        session: _parse(seen),
      );
    }
    final expired = _expired(seen);
    if (expired.mine.isTerminal) {
      return WordHuntSubmission(hit: false, session: _parse(_store(expired)));
    }
    if (!seen.puzzle) throw wordHuntRefusal('NO_PUZZLE');
    if (cells.length != wordHuntWord.length) {
      throw wordHuntRefusal('INVALID_INPUT');
    }
    final hit =
        listEquals(cells, wordHuntPlacement) ||
        listEquals(cells, wordHuntPlacement.reversed.toList());
    if (!hit) return WordHuntSubmission(hit: false, session: _parse(seen));
    final found = seen.copyWith(
      mine: WordHuntStatus.found,
      myMs: seen.secondsSinceStart * 1000,
    );
    return WordHuntSubmission(hit: true, session: _parse(_store(found)));
  });

  @override
  Future<WordHuntSession> giveUp(String sessionId) =>
      _call('giveUp', sessionId: sessionId, () {
        final seen = _seen(sessionId);
        if (!seen.started) throw wordHuntRefusal('NOT_STARTED');
        if (seen.mine.isTerminal) return _parse(seen);
        final expired = _expired(seen);
        if (expired.mine.isTerminal) return _parse(_store(expired));
        return _parse(_store(seen.copyWith(mine: WordHuntStatus.gaveUp)));
      });
}

/// A Supabase client nothing may use: a read that slips past the overrides
/// fails rather than reaching Supabase.
class _NoClient extends Fake implements SupabaseClient {}

/// Word Hunt's providers, answered by [gateway].
///
/// Gives: the gateway; who is signed in now (a closure over
/// [FakeWordHuntGateway.signedIn], which this sets to [signedIn] -- change
/// it to switch account); the couple of an account
/// ([FakeWordHuntGateway.couples]); the partner's name ([partnerNames] by
/// partner id when given, else [partnerName] for anyone); the past hunts
/// ([FakeWordHuntGateway.pastHunts], limited); the stamp, on [clock] when
/// given (sinceArrival = clock now - clock when stamped), else the
/// production stopwatch; and the live stream of every session, through
/// [live] when given.
///
/// Does NOT override wordHuntReadingProvider or wordHuntStandingProvider:
/// their bodies stay under test.
List<Override> wordHuntOverrides({
  required FakeWordHuntGateway gateway,
  String? signedIn = wordHuntMe,
  String? partnerName = 'Ama',
  Map<String, String?>? partnerNames,
  ControlledLive? live,
  Duration Function()? clock,
}) {
  gateway.signedIn = signedIn;
  return [
    wordHuntClientProvider.overrideWithValue(_NoClient()),
    wordHuntGatewayProvider.overrideWithValue(gateway),
    wordHuntSignedInNowProvider.overrideWithValue(() => gateway.signedIn),
    wordHuntCoupleProvider.overrideWith((ref, userId) async {
      gateway.coupleReads.add(userId);
      return gateway.couples[userId];
    }),
    wordHuntPartnerNameProvider.overrideWith((ref, partnerId) async {
      gateway.nameReads.add(partnerId);
      final names = partnerNames;
      return names == null ? partnerName : names[partnerId];
    }),
    wordHuntPastHuntsReaderProvider.overrideWithValue((
      relationshipId, {
      int limit = WordHuntTiming.pastHunts,
    }) async {
      gateway.pastReads.add((relationshipId: relationshipId, limit: limit));
      if (gateway.pastReadsFail) throw Exception('offline');
      final held = gateway.hunt;
      return [
        if (held != null &&
            held.relationshipId == relationshipId &&
            held.status == 'completed')
          WordHuntPastHunt(
            sessionId: held.sessionId,
            completedAt: held._observed,
          ),
        ...gateway.pastHunts,
      ].take(limit).toList();
    }),
    if (clock != null)
      wordHuntStampProvider.overrideWithValue((session) {
        final landed = clock();
        return WordHuntReading(
          session: session,
          sinceArrival: () => clock() - landed,
        );
      }),
    if (live != null) live.override,
  ];
}
