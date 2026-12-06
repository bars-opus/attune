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
    String? userA,
    String? userB,
  }) : _userA = userA,
       _userB = userB,
       assert(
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

  /// The relationship's own two members, sent to both partners alike
  /// (`20260936130000_word_hunt_play.sql:65-66`): never "me" and "them".
  /// Left out, the partner is `user_a` and the viewer `user_b`, so a screen
  /// that takes `userA` for the viewer fails its tests.
  final String? _userA;
  final String? _userB;
  String get userA => _userA ?? partnerId;
  String get userB => _userB ?? viewer;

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
    userA: userA,
    userB: userB,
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
    userA: _userA,
    userB: _userB,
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
      'user_a': userA,
      'user_b': userB,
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
/// - The server keeps every hunt ([hunts], by session id): one that has
///   ended stays readable after the next is made, as `game_sessions` rows
///   do. [hunt] is the newest -- the one a test usually means; setting it
///   adds (or replaces) that hunt, setting it to null removes the newest.
///   Each call answers a hunt as the server does for the account
///   [signedIn]: the viewer's payload, the partner's (the facts swapped),
///   or `FORBIDDEN` for anyone else; `UNAUTHORIZED` with nobody signed in;
///   `NOT_FOUND` for no such hunt. The test may change hunts between calls.
/// - The writes move a hunt the server's way, with the server's refusals
///   (`20260936190000…`, `…200000…`, `…210000…`): Join makes an
///   invitation active (refused to its sender, `FORBIDDEN`; an active hunt
///   is success; anything else `SESSION_EXPIRED`); Not now / Cancel and End
///   hunt end the hunt only in the state they were sent for
///   (`word_hunt_end_session`: see [declineSession]); Start starts the caller's clock and answers the puzzle
///   (`NOT_STARTED` on an invitation; already started: the stored state);
///   a guess on an attempt already over answers the stored state; a guess
///   of another length than the word, or not one straight line, is
///   `INVALID_INPUT`; no puzzle `NO_PUZZLE`; the placement (either way
///   round) is a find, any other straight line a miss; Stop looking gives
///   up (`NOT_STARTED` before Start; over: the stored state). A guess or
///   Stop looking ten minutes after Start times the attempt out instead, as
///   does a read. When both attempts are over the hunt completes. Create
///   replays a known key (whatever the hunt has become since); else returns
///   the couple's open hunt without keeping the key; else makes an
///   invitation from the caller. The 300 ms limiter and the hourly limit
///   are not modelled: use [failNext] with `RATE_LIMITED`.
/// - [log] records every call, in order; [calls] their names.
/// - [holdNext]: the next call of a name is answered on a [Completer] the
///   test made. The server acts when the call is made; only its reply is
///   slow -- a held read answers the hunt as it was when it was asked.
/// - [failNext]: the next call of a name throws, by default without the
///   server doing anything (a refusal, or a call that never arrived); with
///   `applied: true`, after the server did it (a reply lost on the way).
/// - A second [holdNext] or [failNext] for a name before the first is used
///   throws. [verifyAllUsed] throws when one was never used: call it in a
///   tearDown (`tearDown(() => gateway.verifyAllUsed())`).
/// - The couple ([couples]; [coupleReadsFail]), the partner's name
///   ([partnerNames]) and past hunts ([pastHunts]; [pastReadsFail]) are
///   the tables [wordHuntOverrides] answers from; each read of them is
///   recorded.
class FakeWordHuntGateway implements WordHuntGateway {
  FakeWordHuntGateway({
    WordHuntFacts? hunt = const WordHuntFacts(),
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
           } {
    this.hunt = hunt;
  }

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

  /// Every hunt the server holds, oldest first, by session id.
  final Map<String, WordHuntFacts> hunts = {};

  /// The newest hunt. Null: none.
  WordHuntFacts? get hunt => hunts.isEmpty ? null : hunts.values.last;
  set hunt(WordHuntFacts? value) {
    if (value == null) {
      if (hunts.isNotEmpty) hunts.remove(hunts.keys.last);
      return;
    }
    // Moved to the end: the one set last is the newest.
    hunts
      ..remove(value.sessionId)
      ..[value.sessionId] = value;
  }

  /// When set, `get_active_word_hunt_session` answers this hunt instead of
  /// the couple's open one -- the rare reply the server can give of a hunt
  /// it found open that its own state read then swept over.
  WordHuntFacts? openReadsAs;

  /// Who is signed in on the phone, which is who the server takes the
  /// caller to be. [wordHuntOverrides] sets it; change it to switch account.
  String? signedIn = wordHuntMe;

  /// Each account's active relationship and the other member; an account
  /// not here has none.
  final Map<String, WordHuntCouple?> couples;

  /// Every account the couple was asked for, in order.
  final List<String> coupleReads = [];

  /// While true, a couple read fails, as a query that cannot reach the
  /// server.
  bool coupleReadsFail = false;

  /// Every partner id a name was asked for, in order.
  final List<String> nameReads = [];

  /// Completed hunts the server holds besides [hunts], newest first. The
  /// completed ones in [hunts] are listed before them, newest first, as the
  /// server's query would.
  final List<WordHuntPastHunt> pastHunts = [];

  /// Every past-hunts read: the relationship and the limit, in order.
  final List<({String relationshipId, int limit})> pastReads = [];

  /// While true, a past-hunts read fails, as a query that cannot reach the
  /// server.
  bool pastReadsFail = false;

  /// The id of the next hunt create makes; moved on by each one made
  /// (s2, s3, …).
  String nextSessionId = 's2';

  /// Runs as each call is made, before it is answered.
  void Function(String name)? onCall;

  /// The state (p_expected_status) of each end the server acted on (not one
  /// [failNext] stopped before it arrived), in order.
  final List<String> sentWhile = [];

  /// What each end that was answered came to, in order: `existing` is the
  /// server's reply (true: the hunt was already over).
  final List<({String sessionId, bool existing})> ends = [];

  /// `game_sessions.abandon_reason` of each hunt an end wrote (the payload
  /// does not carry it).
  final Map<String, String> abandonReasons = {};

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

  /// Throws when a hold or a failure was set and never used: the call the
  /// test meant to stand in for never happened.
  void verifyAllUsed() {
    if (_holds.isEmpty && _failures.isEmpty) return;
    throw StateError(
      'Never used: holds ${_holds.keys.toList()}, '
      'failures ${_failures.keys.toList()}.',
    );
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

  /// The hunt [sessionId] from the caller's side, or the server's refusal.
  WordHuntFacts _seen(String sessionId) {
    final caller = signedIn;
    if (caller == null) throw wordHuntRefusal('UNAUTHORIZED');
    final held = hunts[sessionId];
    if (held == null) throw wordHuntRefusal('NOT_FOUND');
    if (caller == held.viewer) return held;
    if (caller == held.partnerId) return held.swapped;
    throw wordHuntRefusal('FORBIDDEN');
  }

  /// Stores [seen] (the caller's side) back in its place, and completes it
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
    final stored = hunts[next.sessionId]!;
    hunts[next.sessionId] = signedIn == stored.viewer ? next : next.swapped;
    return next;
  }

  /// Either attempt timed out when ten minutes have passed since its Start.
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

  /// The couple's newest open hunt, if any.
  WordHuntFacts? _openFor(String relationshipId) {
    for (final held in hunts.values.toList().reversed) {
      if (held.relationshipId == relationshipId && !held.isOver) return held;
    }
    return null;
  }

  /// The couple's completed hunts in [hunts], newest first, then
  /// [pastHunts].
  List<WordHuntPastHunt> completedOf(String relationshipId) => [
    for (final held in hunts.values.toList().reversed)
      if (held.relationshipId == relationshipId && held.status == 'completed')
        WordHuntPastHunt(
          sessionId: held.sessionId,
          completedAt: held._observed,
        ),
    ...pastHunts,
  ];

  /// The word's cells, one straight step each (the server's shape check,
  /// `20260936210000_word_hunt_play_hardening.sql:125-153`).
  static bool _straight(List<WordHuntCell> cells) {
    if (cells.any((cell) => !cell.inBounds)) return false;
    if (cells.length < 2) return true;
    final dr = cells[1].row - cells[0].row;
    final dc = cells[1].col - cells[0].col;
    if ((dr == 0 && dc == 0) || dr.abs() > 1 || dc.abs() > 1) return false;
    for (var k = 2; k < cells.length; k++) {
      if (cells[k].row - cells[k - 1].row != dr ||
          cells[k].col - cells[k - 1].col != dc) {
        return false;
      }
    }
    return true;
  }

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
        final open = _openFor(relationshipId);
        if (open == null) return null;
        return _parse(_store(_expired(_seen(open.sessionId))));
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
      // The open hunt answers without the key being kept
      // (`20260936120000_word_hunt_rpcs.sql:301-312`).
      final open = _openFor(relationshipId);
      if (open != null) return open.sessionId;
      final made = nextSessionId;
      nextSessionId = _nextAfter(made);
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

  static String _nextAfter(String id) {
    final number = int.tryParse(id.substring(1));
    return number == null ? '$id+' : '${id[0]}${number + 1}';
  }

  @override
  Future<void> acceptSession(String sessionId) =>
      _call('acceptSession', sessionId: sessionId, () {
        final seen = _seen(sessionId);
        if (seen.status == 'active') return;
        if (seen.status != 'invited') throw wordHuntRefusal('SESSION_EXPIRED');
        if (seen.viewerSent) throw wordHuntRefusal('FORBIDDEN');
        _store(seen.copyWith(status: 'active'));
      });

  /// `word_hunt_end_session(p_session_id, p_expected_status)`
  /// (`20261201100040_snakes_word_hunt_rules.sql:228-298`), its checks in
  /// its order: no caller UNAUTHORIZED; an expected status other than
  /// 'invited' or 'active' INVALID_INPUT; no such hunt NOT_FOUND; not one
  /// of the couple FORBIDDEN; a hunt already completed or abandoned is done,
  /// nothing written ([ends] records `existing: true`); a status other than
  /// the one expected STATE_CHANGED; expected 'active' and an attempt row
  /// of either partner, in progress or over, GAME_IN_PROGRESS; else the hunt
  /// is abandoned with the reason 'user_initiated' unless one was written
  /// before ([abandonReasons]), and [ends] records `existing: false`. Its
  /// clock is not read: no attempt is timed out here.
  @override
  Future<void> declineSession(
    String sessionId, {
    required String whileStatus,
  }) => _call('declineSession', sessionId: sessionId, () {
    sentWhile.add(whileStatus);
    final caller = signedIn;
    if (caller == null) throw wordHuntRefusal('UNAUTHORIZED');
    if (whileStatus != 'invited' && whileStatus != 'active') {
      throw wordHuntRefusal('INVALID_INPUT');
    }
    final seen = _seen(sessionId);
    if (seen.isOver) {
      ends.add((sessionId: sessionId, existing: true));
      return;
    }
    if (seen.status != whileStatus) throw wordHuntRefusal('STATE_CHANGED');
    if (whileStatus == 'active' && (seen.started || seen.partnerStarted)) {
      throw wordHuntRefusal('GAME_IN_PROGRESS');
    }
    _store(seen.copyWith(status: 'abandoned'));
    abandonReasons.putIfAbsent(sessionId, () => 'user_initiated');
    ends.add((sessionId: sessionId, existing: false));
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
    if (cells.length != wordHuntWord.length || !_straight(cells)) {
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
/// ([FakeWordHuntGateway.couples], failing while
/// [FakeWordHuntGateway.coupleReadsFail]); the partner's name
/// ([partnerNames] by partner id when given, else [partnerName] for
/// anyone); the past hunts ([FakeWordHuntGateway.completedOf], limited); the
/// stamp, on [clock] when given (sinceArrival = clock now - clock when
/// stamped), else the production stopwatch; and the live stream of every
/// session, through [live] when given.
///
/// Does NOT override wordHuntReadingProvider or wordHuntStandingProvider:
/// their bodies stay under test. Nor does it check the gateway's holds and
/// failures were used: call [FakeWordHuntGateway.verifyAllUsed] in a
/// tearDown.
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
      if (gateway.coupleReadsFail) throw Exception('offline');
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
      return gateway.completedOf(relationshipId).take(limit).toList();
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
