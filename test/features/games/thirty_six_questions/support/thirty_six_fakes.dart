import 'dart:async';

import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_round_mark.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'thirty_six_account.dart';

class MockThirtySixQuestionRepository extends Mock
    implements ThirtySixQuestionRepository {}

class _MockSupabaseClient extends Mock implements SupabaseClient {}

/// A journey as the server returns one: in progress with nothing finished,
/// unless told otherwise. [completed] is how many chapters are done, in
/// order; left out, all three for a completed journey and none otherwise.
ThirtySixQuestionJourney thirtySixJourney({
  String id = 'j1',
  String status = 'in_progress',
  int? completed,
}) {
  final stamped = completed ?? (status == 'completed' ? 3 : 0);
  final done = DateTime.utc(2026, 11, 20);
  return ThirtySixQuestionJourney(
    id: id,
    relationshipId: 'rel-1',
    status: status,
    chapter1CompletedAt: stamped >= 1 ? done : null,
    chapter2CompletedAt: stamped >= 2 ? done : null,
    chapter3CompletedAt: stamped >= 3 ? done : null,
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: DateTime.utc(2026, 11, 20),
  );
}

/// A chapter session as getJourneyChapters returns one: chapter 1, active.
ThirtySixQuestionChapter thirtySixChapter({
  String sessionId = 's1',
  String journeyId = 'j1',
  int chapterNumber = 1,
  String status = 'active',
}) {
  return ThirtySixQuestionChapter(
    sessionId: sessionId,
    journeyId: journeyId,
    chapterNumber: chapterNumber,
    status: status,
    createdAt: DateTime.utc(2026, 11, 21),
  );
}

/// One round as the viewer sees it: round [number], unanswered by
/// anyone unless told otherwise.
ThirtySixRoundView thirtySixRoundView({
  int number = 1,
  String? id,
  bool bothAnswered = false,
  bool mine = false,
  bool myAnswerRemoved = false,
  String? partnerAnswer,
  bool partnerAnswerRemoved = false,
  bool revealUnseen = false,
}) {
  // The server shows the partner's answer only once the round is revealed.
  assert(partnerAnswer == null || bothAnswered);
  final hasMine = mine || bothAnswered || myAnswerRemoved;
  return ThirtySixRoundView(
    id: id ?? 'r$number',
    number: number,
    question: 'Question $number?',
    bothAnswered: bothAnswered,
    myAnswerId: hasMine ? 'a-me-$number' : null,
    myAnswer: hasMine && !myAnswerRemoved ? 'My answer $number' : null,
    myAnswerRemoved: myAnswerRemoved,
    partnerAnswer:
        partnerAnswer ??
        (bothAnswered && !partnerAnswerRemoved ? 'Their answer $number' : null),
    partnerAnswerRemoved: partnerAnswerRemoved,
    revealUnseen: revealUnseen,
  );
}

/// A chapter session as the viewer may see it: twelve rounds, of which
/// the first [revealed] are both answered and the first [mine] (at least
/// [revealed]) carry the viewer's answer. [rounds] replaces them.
ThirtySixChapterSnapshot thirtySixSnapshot({
  String sessionId = 's1',
  String journeyId = 'j1',
  int chapter = 1,
  String status = 'active',
  bool viewerStarted = true,
  String? abandonReason,
  int mine = 0,
  int revealed = 0,
  Set<int> unseen = const {},
  List<ThirtySixRoundView>? rounds,
}) {
  return ThirtySixChapterSnapshot(
    sessionId: sessionId,
    journeyId: journeyId,
    chapter: chapter,
    status: status,
    viewerStarted: viewerStarted,
    abandonReason: abandonReason,
    rounds:
        rounds ??
        [
          for (var number = 1; number <= 12; number++)
            thirtySixRoundView(
              number: number,
              bothAnswered: number <= revealed,
              mine: number <= mine,
              revealUnseen: number <= revealed && unseen.contains(number),
            ),
        ],
  );
}

/// Stands in for the reads in `thirty_six_session_calls.dart`, and
/// remembers what they were asked.
class FakeThirtySixSessionCalls {
  /// What each session reads as; a session not here reads as none.
  final Map<String, ThirtySixChapterSnapshot?> snapshots = {};

  /// Every session read, in order.
  final List<String> reads = [];

  /// How many reads fail before one goes through.
  int failReads = 0;

  /// Runs as a read is made, before it answers: a test notes what it sees
  /// at that moment here.
  void Function(String sessionId)? onRead;

  /// While set, a read waits for it before answering.
  Completer<void>? hold;

  /// What session_game_round_state is taken to say.
  bool? partnerAnswered;

  /// Every session the partner's answer was asked about, in order.
  final List<String> partnerReads = [];

  List<Override> overrides() => [
    thirtySixChapterReaderProvider.overrideWithValue((sessionId) async {
      reads.add(sessionId);
      onRead?.call(sessionId);
      final held = hold;
      if (held != null) await held.future;
      if (failReads > 0) {
        failReads--;
        throw Exception('network down');
      }
      return snapshots[sessionId];
    }),
    thirtySixPartnerAnsweredProvider.overrideWithValue((sessionId) async {
      partnerReads.add(sessionId);
      return partnerAnswered;
    }),
  ];
}

/// 36 Questions' providers, answered.
///
/// Its providers file declares its own supabaseClientProvider,
/// currentUserIdProvider and currentRelationshipIdProvider, beside the
/// games hub's of the same names: the game reads its own and the shell
/// reads the hub's. Both user and relationship reads are overridden, to
/// the same answers, unless [hubToo] is false. The game's own client is a
/// mock nothing is stubbed on: a read that slips past [calls] fails
/// rather than reaching Supabase.
///
/// [relationshipId] answers each relationship read; left out, 'rel-1'.
/// [journeys] answers each read of the couple's journeys, newest first;
/// left out, none.
///
/// Who is signed in now ([thirtySixSignedInNowProvider]) is [userId] too,
/// unless [signedInNow] is false: the mock client has no account to ask.
///
/// With [account], the client is the account's and the game's two id
/// providers, the partner's name and who is signed in now keep their
/// production bodies ([userId], [partnerName] and [signedInNow] are not
/// used): the account can then be switched under them. The hub's id is
/// the account's at its first read, kept, as in production.
List<Override> thirtySixOverrides({
  required ThirtySixQuestionRepository repository,
  required FakeThirtySixSessionCalls calls,
  String? userId = 'user-a',
  FutureOr<String?> Function()? relationshipId,
  FutureOr<List<ThirtySixQuestionJourney>> Function()? journeys,
  String? partnerName = 'Ama',
  bool hubToo = true,
  bool signedInNow = true,
  ThirtySixSwitchingAccount? account,
}) {
  Future<String?> readRelationship() async =>
      relationshipId == null ? 'rel-1' : await relationshipId();
  return [
    supabaseClientProvider.overrideWithValue(
      account?.client ?? _MockSupabaseClient(),
    ),
    thirtySixQuestionRepositoryProvider.overrideWithValue(repository),
    if (account == null) ...[
      currentUserIdProvider.overrideWithValue(userId),
      partnerNameProvider.overrideWith((ref) async => partnerName),
      if (signedInNow)
        thirtySixSignedInNowProvider.overrideWithValue(() => userId),
    ],
    currentRelationshipIdProvider.overrideWith(
      (ref) async => readRelationship(),
    ),
    // The wait's mark of its round is answered, and does nothing: a test
    // that looks at it hands FakeThirtySixRoundPoll.markOverride after.
    thirtySixRoundMarkProvider.overrideWithValue((_) async {}),
    thirtySixJourneysProvider.overrideWith(
      (ref) async => journeys == null ? const [] : await journeys(),
    ),
    ...calls.overrides(),
    if (hubToo) ...[
      if (account == null)
        hub.currentUserIdProvider.overrideWithValue(userId)
      else
        hub.currentUserIdProvider.overrideWith((ref) => account.userId),
      hub.currentRelationshipIdProvider.overrideWith(
        (ref) async => readRelationship(),
      ),
    ],
  ];
}

/// The game's own Supabase client, answering the waiting screen's poll and
/// watch and nothing else: `game_session_rounds`, its `both_answered,
/// reveal_triggered_at`, read by id, `.single()`.
///
/// Each round reads as [rows] says; a round not there is not yet answered
/// by each. [reads] are the rounds read, in order. The realtime watch's
/// channel opens and stays silent: [opened] and [removed] are the channels'
/// names, in order. With [subscribeFails], subscribing throws, as a link
/// that cannot be made does. Any other read is not answered.
///
/// Its [override] goes after [thirtySixOverrides], whose own client it
/// replaces (the last override of a provider is the one kept).
class FakeThirtySixRoundPoll {
  final Map<String, Map<String, dynamic>> rows = {};
  final List<String> reads = [];
  final List<String> opened = [];
  final List<String> removed = [];
  bool subscribeFails = false;

  /// The rounds the wait asked the server to mark, in order
  /// (mark_thirty_six_round_complete, through [markOverride]).
  final List<String> marks = [];

  /// While true, a mark throws, as a call that cannot reach the server.
  bool marksFail = false;

  /// Runs as a mark goes through: the server finding the round answered by
  /// each, say.
  void Function(String roundId)? onMark;

  /// The wait's mark of its round, recorded. Goes after
  /// [thirtySixOverrides], whose quiet stand-in it replaces.
  Override get markOverride =>
      thirtySixRoundMarkProvider.overrideWithValue((roundId) async {
        marks.add(roundId);
        if (marksFail) throw Exception('offline');
        onMark?.call(roundId);
      });

  /// [roundId] now reads as answered by each.
  void answeredByEach(String roundId) => rows[roundId] = {
    'both_answered': true,
    'reveal_triggered_at': '2026-11-27T10:00:00Z',
  };

  Map<String, dynamic> _read(String roundId) {
    reads.add(roundId);
    return rows[roundId] ??
        {'both_answered': false, 'reveal_triggered_at': null};
  }

  Override get override =>
      supabaseClientProvider.overrideWithValue(_PollClient(this));
}

class _PollClient extends Fake implements SupabaseClient {
  _PollClient(this._poll);

  final FakeThirtySixRoundPoll _poll;

  @override
  SupabaseQueryBuilder from(String table) {
    if (table != 'game_session_rounds') throw UnsupportedError(table);
    return _PollQuery(_poll);
  }

  @override
  RealtimeChannel channel(
    String name, {
    RealtimeChannelConfig opts = const RealtimeChannelConfig(),
  }) {
    _poll.opened.add(name);
    return _PollChannel(_poll, name);
  }

  @override
  Future<String> removeChannel(RealtimeChannel channel) async {
    _poll.removed.add((channel as _PollChannel).name);
    return 'ok';
  }
}

/// A channel that opens and never speaks.
class _PollChannel extends Fake implements RealtimeChannel {
  _PollChannel(this._poll, this.name);

  final FakeThirtySixRoundPoll _poll;
  final String name;

  @override
  RealtimeChannel onPostgresChanges({
    required PostgresChangeEvent event,
    String? schema,
    String? table,
    PostgresChangeFilter? filter,
    required void Function(PostgresChangePayload payload) callback,
  }) => this;

  @override
  RealtimeChannel subscribe([
    void Function(RealtimeSubscribeStatus status, Object? error)? callback,
    Duration? timeout,
  ]) {
    if (_poll.subscribeFails) throw StateError('no link');
    return this;
  }
}

class _PollQuery extends Fake implements SupabaseQueryBuilder {
  _PollQuery(this._poll);

  final FakeThirtySixRoundPoll _poll;

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    if (columns != 'both_answered, reveal_triggered_at') {
      throw UnsupportedError(columns);
    }
    return _PollFilter(_poll);
  }
}

class _PollFilter extends Fake implements PostgrestFilterBuilder<PostgrestList> {
  _PollFilter(this._poll, [this._id]);

  final FakeThirtySixRoundPoll _poll;
  final String? _id;

  @override
  PostgrestFilterBuilder<PostgrestList> eq(String column, Object value) {
    if (column != 'id') throw UnsupportedError(column);
    return _PollFilter(_poll, value as String);
  }

  @override
  PostgrestTransformBuilder<PostgrestMap> single() =>
      _PollRow(Future(() => _poll._read(_id!)));
}

class _PollRow extends Fake implements PostgrestTransformBuilder<PostgrestMap> {
  _PollRow(this._row);

  final Future<PostgrestMap> _row;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(PostgrestMap value) onValue, {
    Function? onError,
  }) => _row.then(onValue, onError: onError);
}

/// [chapter] as it reads after a change: round [number]'s question now
/// [question] (a skip, on either phone), [skipsUsed] skips used, [status]
/// its status. Everything left out is as it was.
ThirtySixChapterSnapshot thirtySixChanged(
  ThirtySixChapterSnapshot chapter, {
  int? number,
  String? question,
  int? skipsUsed,
  String? status,
}) {
  return ThirtySixChapterSnapshot(
    sessionId: chapter.sessionId,
    journeyId: chapter.journeyId,
    chapter: chapter.chapter,
    status: status ?? chapter.status,
    viewerStarted: chapter.viewerStarted,
    abandonReason: chapter.abandonReason,
    skipsUsed: skipsUsed ?? chapter.skipsUsed,
    rounds: [
      for (final round in chapter.rounds)
        round.number == number && question != null
            ? ThirtySixRoundView(
              id: round.id,
              number: round.number,
              question: question,
              bothAnswered: round.bothAnswered,
              myAnswerId: round.myAnswerId,
              myAnswer: round.myAnswer,
              myAnswerRemoved: round.myAnswerRemoved,
              partnerAnswer: round.partnerAnswer,
              partnerAnswerRemoved: round.partnerAnswerRemoved,
            )
            : round,
    ],
  );
}
