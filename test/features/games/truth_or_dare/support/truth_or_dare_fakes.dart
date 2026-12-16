import 'dart:async';

import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockTruthOrDareRepository extends Mock implements TruthOrDareRepository {}

/// A session as the server returns one.
GameSession truthOrDareSession({
  String id = 's1',
  String initiatorId = 'user-a',
  String tone = 'connecting',
  String status = 'active',
  int totalRounds = 10,
  int currentRound = 3,
}) {
  return GameSession(
    id: id,
    relationshipId: 'rel-1',
    initiatorId: initiatorId,
    gameType: 'truth_or_dare',
    tone: tone,
    status: status,
    totalRounds: totalRounds,
    currentRound: currentRound,
    intimateConsentA: false,
    intimateConsentB: false,
    createdAt: DateTime.utc(2026, 11, 23),
  );
}

/// A round as the server returns one: a truth for partner A unless told
/// otherwise.
TruthOrDareRound truthOrDareRound({
  String id = 'r3',
  String sessionId = 's1',
  int roundNumber = 3,
  String questionType = 'truth',
  String questionText = 'What made you smile today?',
  String? activePartnerId = 'user-a',
  bool bothAnswered = false,
  bool isCustom = false,
  DateTime? dareDoneAt,
  DateTime? dareConfirmedAt,
  DateTime? dareNotYetAt,
}) {
  return TruthOrDareRound(
    id: id,
    sessionId: sessionId,
    roundNumber: roundNumber,
    questionId: isCustom ? null : 'q-$id',
    questionType: questionType,
    questionText: questionText,
    isCustom: isCustom,
    activePartnerId: activePartnerId,
    bothAnswered: bothAnswered,
    dareDoneAt: dareDoneAt,
    dareConfirmedAt: dareConfirmedAt,
    dareNotYetAt: dareNotYetAt,
  );
}

/// One of a player's own prompts, as the server returns one: a shared
/// truth unless told otherwise.
CustomTruthOrDareQuestion customTruthOrDarePrompt({
  String id = 'c1',
  String userId = 'user-a',
  String questionType = 'truth',
  String content = 'What is a small thing I do that you love?',
  String tone = 'romantic',
  bool isPrivate = false,
  int timesUsed = 2,
}) {
  return CustomTruthOrDareQuestion(
    id: id,
    userId: userId,
    questionType: questionType,
    content: content,
    tone: tone,
    isPrivate: isPrivate,
    timesUsed: timesUsed,
    createdAt: DateTime.utc(2026, 11, 1),
  );
}

/// A finished game as the history reads one.
Map<String, dynamic> truthOrDareHistoryRow({
  String id = 'h1',
  String tone = 'playful',
  DateTime? on,
  int truths = 6,
  int dares = 4,
}) {
  return {
    'id': id,
    'created_at': (on ?? DateTime(2026, 11, 14, 20)).toIso8601String(),
    'tone': tone,
    'truths_count': truths,
    'dares_count': dares,
  };
}

class MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class _MockStreamFilterBuilder extends Mock
    implements SupabaseStreamFilterBuilder {}

class _MockStreamBuilder extends Mock implements SupabaseStreamBuilder {}

/// A client whose round stream (`from(...).stream(...).eq(...)`) never
/// sends anything: the partner-watching screen subscribes to one, and a
/// test of its way out does not need the partner to finish.
SupabaseClient silentRoundStreamClient() {
  final client = MockSupabaseClient();
  final query = _MockQueryBuilder();
  final filter = _MockStreamFilterBuilder();
  final stream = _MockStreamBuilder();
  when(() => client.from(any())).thenAnswer((_) => query);
  when(
    () => query.stream(primaryKey: any(named: 'primaryKey')),
  ).thenAnswer((_) => filter);
  when(() => filter.eq(any(), any())).thenAnswer((_) => stream);
  when(() => stream.listen(any())).thenAnswer(
    (invocation) => const Stream<SupabaseStreamEvent>.empty().listen(
      invocation.positionalArguments.first
          as void Function(SupabaseStreamEvent)?,
    ),
  );
  return client;
}

/// Answers createSession with a session in the tone asked for. Its id is
/// the next of [ids] on each call, the last one repeating.
void createSessionAnswers(
  MockTruthOrDareRepository repository, {
  List<String> ids = const ['new-session'],
}) {
  var calls = 0;
  when(
    () => repository.createSession(
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      tone: any(named: 'tone'),
      idempotencyKey: any(named: 'idempotencyKey'),
    ),
  ).thenAnswer((invocation) async {
    final tone = invocation.namedArguments[#tone] as String;
    final id = ids[calls < ids.length ? calls : ids.length - 1];
    calls++;
    return truthOrDareSession(id: id, tone: tone, status: 'invited');
  });
}

/// The tones createSession was called with, in order.
List<String> createdTones(MockTruthOrDareRepository repository) {
  return verify(
    () => repository.createSession(
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      tone: captureAny(named: 'tone'),
      idempotencyKey: any(named: 'idempotencyKey'),
    ),
  ).captured.cast<String>();
}

void verifyNoSessionCreated(MockTruthOrDareRepository repository) {
  verifyNever(
    () => repository.createSession(
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      tone: any(named: 'tone'),
      idempotencyKey: any(named: 'idempotencyKey'),
    ),
  );
}

/// Truth or Dare's providers, answered.
///
/// Its providers file declares its own currentUserIdProvider and
/// currentRelationshipIdProvider, beside the games hub's of the same names:
/// the game reads its own and the shell (watchSessionLanding, the legacy
/// opener) reads the hub's. Both sets are overridden here, to the same
/// answers, unless [hubToo] is false for a test that overrides the hub's
/// itself.
///
/// [relationshipId] answers each relationship read; left out, 'rel-1'.
/// [activeSession] answers each read of the couple's game; left out, the
/// provider is not overridden.
List<Override> truthOrDareOverrides({
  required TruthOrDareRepository repository,
  String userId = 'user-a',
  FutureOr<String?> Function()? relationshipId,
  FutureOr<GameSession?> Function()? activeSession,
  bool hubToo = true,
}) {
  Future<String?> readRelationship() async =>
      relationshipId == null ? 'rel-1' : await relationshipId();
  return [
    truthOrDareRepositoryProvider.overrideWithValue(repository),
    currentUserIdProvider.overrideWithValue(userId),
    currentRelationshipIdProvider.overrideWith(
      (ref) async => readRelationship(),
    ),
    partnerNameProvider.overrideWith((ref) async => 'Ama'),
    relationshipMembersProvider.overrideWith(
      (ref, id) async => (userA: 'user-a', userB: 'user-b'),
    ),
    if (activeSession != null)
      activeTruthOrDareSessionProvider.overrideWith(
        (ref) async => activeSession(),
      ),
    if (hubToo) ...[
      hub.currentUserIdProvider.overrideWithValue(userId),
      hub.currentRelationshipIdProvider.overrideWith(
        (ref) async => readRelationship(),
      ),
    ],
  ];
}

/// Stand-ins for the routes Truth or Dare's landing page pushes, for
/// `gameRouterHost(routes: ...)`. Each shows `opened:<name>:<extra>`, as the
/// host's own stand-ins do, and can be popped.
List<RouteBase> truthOrDareStandIns() {
  GoRoute standIn(String name, String path) => GoRoute(
    path: path,
    name: name,
    builder:
        (context, state) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text('opened:$name:${state.extra?.toString() ?? ''}'),
          ),
        ),
  );
  return [
    standIn('truthOrDareSessionRouter', '/stand-in/truth-or-dare-session'),
    standIn('customTruthOrDareList', '/stand-in/truth-or-dare-prompts'),
    standIn('truthOrDareHistory', '/stand-in/truth-or-dare-history'),
  ];
}

/// A prompt as selectQuestionForRound hands one back: a preset [type]
/// unless told otherwise.
Map<String, dynamic> truthOrDarePrompt({
  String type = 'truth',
  String id = 'q1',
  String? text,
}) => {
  'is_custom': false,
  'question_id': id,
  'question_text':
      text ??
      (type == 'dare'
          ? 'Do your best impression of me.'
          : 'What made you smile today?'),
  'question_type': type,
  'custom_question_data': null,
};

/// The partner's shared prompt as selectQuestionForRound hands one back: a
/// [type] Ama (user-b) wrote, in Connecting.
Map<String, dynamic> truthOrDarePartnerPrompt({
  String type = 'truth',
  String id = 'c-ama',
  String text = 'What is one thing about me you would never change?',
}) => {
  'is_custom': true,
  'question_id': id,
  'question_text': text,
  'question_type': type,
  'custom_question_data': {
    'id': id,
    'user_id': 'user-b',
    'question_type': type,
    'content': text,
    'tone': 'connecting',
    'is_private': false,
    'times_used': 1,
    'created_at': '2026-11-01T00:00:00.000Z',
  },
};

/// Answers what the card flip asks the repository: the card lands on each
/// of [types] in turn (the last repeating), draws a prompt of that kind, and
/// saves the round. A test changes one answer with its own `when`.
void flipAnswers(
  MockTruthOrDareRepository repository, {
  List<String> types = const ['truth'],
}) {
  when(
    () => repository.selectQuestionForRound(
      relationshipId: any(named: 'relationshipId'),
      userId: any(named: 'userId'),
      tone: any(named: 'tone'),
      questionType: any(named: 'questionType'),
      sessionId: any(named: 'sessionId'),
    ),
  ).thenAnswer(
    (invocation) async => truthOrDarePrompt(
      type: invocation.namedArguments[#questionType] as String,
    ),
  );
  when(
    () => repository.createRoundForTurn(
      sessionId: any(named: 'sessionId'),
      roundNumber: any(named: 'roundNumber'),
      activePartnerId: any(named: 'activePartnerId'),
      questionData: any(named: 'questionData'),
    ),
  ).thenAnswer(
    (invocation) async => truthOrDareRound(
      roundNumber: invocation.namedArguments[#roundNumber] as int,
      questionType:
          (invocation.namedArguments[#questionData]
                  as Map<String, dynamic>)['question_type']
              as String,
      activePartnerId: invocation.namedArguments[#activePartnerId] as String,
    ),
  );
}

/// The answer RPC's result for a send the server took. [existing] is a send
/// of an answer already in: a round left open by the old rule, closed now.
Map<String, dynamic> truthOrDareAnswerSent({bool existing = false}) => {
  'ok': true,
  'existing': existing,
  'both_answered': true,
};

/// Stands in for the requests a round's screens make
/// (`truth_or_dare_round_calls.dart`), and remembers what they were asked.
class FakeTruthOrDareRoundCalls {
  FakeTruthOrDareRoundCalls();

  /// Every send, in order.
  final List<({String roundId, String answer})> sent = [];

  /// Every dare Done, by round id, in order.
  final List<String> doneCalls = [];

  /// Every confirm, in order.
  final List<({String roundId, bool didIt})> confirmCalls = [];

  /// What each Done and each confirm answers, the last one repeating.
  List<Map<String, dynamic>> doneResults = [
    {'ok': true, 'existing': false},
  ];
  List<Map<String, dynamic>> confirmResults = [
    {'ok': true, 'existing': false},
  ];

  /// Held open while a test looks at the screen mid-write; completed by
  /// the test.
  Completer<void>? holdDone;
  Completer<void>? holdConfirm;

  /// Runs after a Done or a confirm the server took.
  void Function()? onDone;
  void Function(bool didIt)? onConfirmed;

  /// Every round whose question id was read back.
  final List<String> questionIdReads = [];

  /// What each send answers, the last one repeating.
  List<Map<String, dynamic>> results = [truthOrDareAnswerSent()];

  /// How many sends, Dones and confirms fail before one goes through.
  int failSends = 0;
  int failDones = 0;
  int failConfirms = 0;

  /// Runs after a send the server took, before the screen hears back: a
  /// test moves its rounds on here.
  void Function()? onSent;

  final StreamController<Map<String, dynamic>> _round =
      StreamController<Map<String, dynamic>>.broadcast();

  /// The watched round's row changes to [row].
  void roundChanged(Map<String, dynamic> row) => _round.add(row);

  Future<void> close() => _round.close();

  List<Override> overrides() => [
    truthOrDareSubmitAnswerProvider.overrideWithValue(({
      required String roundId,
      required String answer,
    }) async {
      sent.add((roundId: roundId, answer: answer));
      if (failSends > 0) {
        failSends--;
        throw Exception('network down');
      }
      final index = sent.length - 1;
      final result =
          results[index < results.length ? index : results.length - 1];
      if (result['error'] != true) onSent?.call();
      return result;
    }),
    truthOrDareMarkDareDoneProvider.overrideWithValue(({
      required String roundId,
    }) async {
      doneCalls.add(roundId);
      await holdDone?.future;
      if (failDones > 0) {
        failDones--;
        throw Exception('network down');
      }
      final index = doneCalls.length - 1;
      final result =
          doneResults[index < doneResults.length
              ? index
              : doneResults.length - 1];
      if (result['error'] != true) onDone?.call();
      return result;
    }),
    truthOrDareConfirmDareProvider.overrideWithValue(({
      required String roundId,
      required bool didIt,
    }) async {
      confirmCalls.add((roundId: roundId, didIt: didIt));
      await holdConfirm?.future;
      if (failConfirms > 0) {
        failConfirms--;
        throw Exception('network down');
      }
      final index = confirmCalls.length - 1;
      final result =
          confirmResults[index < confirmResults.length
              ? index
              : confirmResults.length - 1];
      if (result['error'] != true) onConfirmed?.call(didIt);
      return result;
    }),
    truthOrDareRoundQuestionIdProvider.overrideWithValue((roundId) async {
      questionIdReads.add(roundId);
      return 'q-$roundId';
    }),
  ];
}

/// Answers what a round's screens ask the repository: drawing a prompt and
/// marking a preset prompt seen.
void roundAnswers(MockTruthOrDareRepository repository) {
  flipAnswers(repository);
  when(
    () => repository.markQuestionSeen(
      relationshipId: any(named: 'relationshipId'),
      questionId: any(named: 'questionId'),
      isCustom: any(named: 'isCustom'),
    ),
  ).thenAnswer((_) async {});
}
