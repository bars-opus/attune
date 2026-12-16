import 'dart:convert';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart'
    as own;
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/quietly.dart';
import 'support/thirty_six_account.dart';
import 'support/thirty_six_fakes.dart';
import '../support/en.dart';

void main() {
  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
  });

  ProviderContainer container({
    String? relationshipId = 'rel-1',
    int Function()? onJourneys,
  }) {
    final made = ProviderContainer(
      overrides: thirtySixOverrides(
        repository: repository,
        calls: calls,
        relationshipId: () => relationshipId,
        journeys: () {
          onJourneys?.call();
          return [
            thirtySixJourney(id: 'j0', status: 'completed', completed: 3),
          ];
        },
      ),
    );
    addTearDown(made.dispose);
    return made;
  }

  test(
    'the standing: no relationship, no journey, between chapters, a chapter in play',
    () async {
      // No relationship: an empty standing, and nothing else asked.
      final alone = await container(
        relationshipId: null,
      ).read(thirtySixStandingProvider.future);
      expect(alone.journey, isNull);
      expect(alone.lastJourney, isNull);
      expect(alone.openSessionId, isNull);
      expect(alone.chapters, isEmpty);
      // Its positive control: the next standing asks for the journey.
      verifyNever(() => repository.getActiveJourney(any()));

      // No journey in progress: the newest journey, read again each time.
      when(
        () => repository.getActiveJourney('rel-1'),
      ).thenAnswer((_) async => null);
      var journeyReads = 0;
      final between = container(onJourneys: () => ++journeyReads);
      final none = await between.read(thirtySixStandingProvider.future);
      verify(() => repository.getActiveJourney('rel-1')).called(1);
      expect(none.journey, isNull);
      expect(none.lastJourney?.id, 'j0');
      expect(none.openSessionId, isNull);
      expect(thirtySixLandingState(none).status, GameLandingStatus.finished);
      between.invalidate(thirtySixStandingProvider);
      await between.read(thirtySixStandingProvider.future);
      expect(journeyReads, 2);
      // Its positive control: the journey in progress below asks for its
      // chapters.
      verifyNever(() => repository.getJourneyChapters(any()));

      // Between chapters: the journey and its chapters, nothing in play.
      final journey = thirtySixJourney(completed: 1);
      when(
        () => repository.getActiveJourney('rel-1'),
      ).thenAnswer((_) async => journey);
      when(
        () => repository.getJourneyChapters('j1'),
      ).thenAnswer((_) async => [thirtySixChapter(status: 'completed')]);
      final next = await container().read(thirtySixStandingProvider.future);
      verify(() => repository.getJourneyChapters('j1')).called(1);
      expect(next.journey, same(journey));
      expect(next.chapters.map((c) => c.sessionId), ['s1']);
      expect(next.openSessionId, isNull);
      expect(next.open, isNull);
      expect(next.lastJourney, isNull);
      expect(calls.reads, isEmpty);
      expect(thirtySixLandingState(next).captionFor(en), 'Chapter 2 is next');

      // A chapter in play: its session, read whole.
      when(() => repository.getJourneyChapters('j1')).thenAnswer(
        (_) async => [
          thirtySixChapter(status: 'completed'),
          thirtySixChapter(
            sessionId: 's2',
            chapterNumber: 2,
            status: 'invited',
          ),
        ],
      );
      final open = thirtySixSnapshot(sessionId: 's2', chapter: 2, mine: 4);
      calls.snapshots['s2'] = open;
      final playing = await container().read(thirtySixStandingProvider.future);
      expect(playing.openSessionId, 's2');
      expect(playing.open, same(open));
      expect(calls.reads, ['s2']);
      final state = thirtySixLandingState(playing);
      expect(state.status, GameLandingStatus.yourTurn);
      expect(state.sessionId, 's2');
    },
  );

  test(
    'the standing prefers the journey\'s next chapter, and takes a replayed one when it is all there is',
    () async {
      when(
        () => repository.getActiveJourney('rel-1'),
      ).thenAnswer((_) async => thirtySixJourney(completed: 1));
      calls.snapshots['s1'] = thirtySixSnapshot(sessionId: 's1');
      calls.snapshots['s2'] = thirtySixSnapshot(sessionId: 's2', chapter: 2);

      // A replay of chapter 1 and the journey's chapter 2, both in play.
      when(() => repository.getJourneyChapters('j1')).thenAnswer(
        (_) async => [
          thirtySixChapter(status: 'active'),
          thirtySixChapter(
            sessionId: 's2',
            chapterNumber: 2,
            status: 'invited',
          ),
        ],
      );
      final both = await container().read(thirtySixStandingProvider.future);
      expect(both.openSessionId, 's2');
      expect(both.open?.chapter, 2);

      // Only the replay is in play: it is the one.
      when(() => repository.getJourneyChapters('j1')).thenAnswer(
        (_) async => [
          thirtySixChapter(status: 'active'),
          thirtySixChapter(
            sessionId: 's2',
            chapterNumber: 2,
            status: 'abandoned',
          ),
        ],
      );
      final replay = await container().read(thirtySixStandingProvider.future);
      expect(replay.openSessionId, 's1');
      expect(replay.open?.chapter, 1);
    },
  );

  test('a chapter in play whose read fails still names its session', () async {
    when(
      () => repository.getActiveJourney('rel-1'),
    ).thenAnswer((_) async => thirtySixJourney());
    when(
      () => repository.getJourneyChapters('j1'),
    ).thenAnswer((_) async => [thirtySixChapter(status: 'invited')]);
    calls.failReads = 1;

    late ThirtySixStanding standing;
    final said = await quietly(() async {
      standing = await container().read(thirtySixStandingProvider.future);
    });
    // The failure went to the log (the control that the read failed).
    expect(
      said.where((line) => line.contains('the chapter in play did not read')),
      hasLength(1),
    );
    expect(calls.reads, ['s1']);
    expect(standing.openSessionId, 's1');
    expect(standing.open, isNull);
    final state = thirtySixLandingState(standing);
    expect(state.status, GameLandingStatus.yourTurn);
    expect(state.sessionId, 's1');
  });

  test(
    'refreshing a chapter tells the router first, then reads again',
    () async {
      final made = container();
      calls.snapshots['s1'] = thirtySixSnapshot();
      final landedAtRead = <int>[];
      calls.onRead =
          (sessionId) =>
              landedAtRead.add(made.read(gameWriteLandedProvider(sessionId)));

      final subscription = made.listen(
        thirtySixChapterSnapshotProvider('s1'),
        (_, _) {},
      );
      addTearDown(subscription.close);
      expect(
        await made.read(thirtySixChapterSnapshotProvider('s1').future),
        same(calls.snapshots['s1']),
      );
      expect(thirtySixChapterRereading(made, 's1'), isFalse);

      calls.snapshots['s1'] = thirtySixSnapshot(mine: 1);
      refreshThirtySixChapter(made, 's1');
      expect(made.read(gameWriteLandedProvider('s1')), 1);
      expect(thirtySixChapterRereading(made, 's1'), isTrue);

      final again = await made.read(
        thirtySixChapterSnapshotProvider('s1').future,
      );
      expect(again?.myAnswerCount, 1);
      expect(calls.reads, ['s1', 's1']);
      expect(landedAtRead, [0, 1]);
      expect(thirtySixChapterRereading(made, 's1'), isFalse);

      // A re-read that failed has not settled.
      calls.failReads = 1;
      refreshThirtySixChapter(made, 's1');
      await expectLater(
        made.read(thirtySixChapterSnapshotProvider('s1').future),
        throwsException,
      );
      expect(made.read(gameWriteLandedProvider('s1')), 2);
      expect(thirtySixChapterRereading(made, 's1'), isTrue);
    },
  );

  test('a visit is forgotten when nobody is looking', () async {
    final made = container();
    final subscription = made.listen(thirtySixVisitProvider('s1'), (_, _) {});
    made
        .read(thirtySixVisitProvider('s1').notifier)
        .state = const ThirtySixVisit(begun: true).lookingAt('r3');
    expect(made.read(thirtySixVisitProvider('s1')).lookingAtRoundId, 'r3');
    // Another session's visit is its own.
    expect(made.read(thirtySixVisitProvider('s2')).begun, isFalse);

    subscription.close();
    await made.pump();

    final fresh = made.read(thirtySixVisitProvider('s1'));
    expect(fresh.begun, isFalse);
    expect(fresh.lookingAtRoundId, isNull);
  });

  test('what session_game_round_state says of the partner, row by row', () {
    Map<String, dynamic> row(bool? viewer, bool? partner) => {
      'viewer_answered': viewer,
      'partner_answered': partner,
    };
    // Cannot be told: no row (every round revealed), not a list, a flag
    // missing.
    expect(thirtySixPartnerAnsweredFrom(const []), isNull);
    expect(thirtySixPartnerAnsweredFrom(null), isNull);
    expect(thirtySixPartnerAnsweredFrom(row(false, true)), isNull);
    expect(thirtySixPartnerAnsweredFrom([row(null, true)]), isNull);
    expect(thirtySixPartnerAnsweredFrom([row(false, null)]), isNull);
    // The partner has answered and the player has not.
    expect(thirtySixPartnerAnsweredFrom([row(false, true)]), isTrue);
    // Anything else.
    expect(thirtySixPartnerAnsweredFrom([row(true, true)]), isFalse);
    expect(thirtySixPartnerAnsweredFrom([row(true, false)]), isFalse);
    expect(thirtySixPartnerAnsweredFrom([row(false, false)]), isFalse);
  });

  group('the reads, against the server', () {
    late List<http.Request> requests;
    late Map<String, Object?> session;
    late List<Map<String, Object?>> rounds;
    late List<Map<String, Object?>> answers;

    /// A real client over a mock server answering the reads below.
    SupabaseClient server({Object? roundState}) {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-anon-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          final path = request.url.path;
          final Object? body = switch (path) {
            '/rest/v1/game_sessions' => [session],
            '/rest/v1/game_session_rounds' => rounds,
            '/rest/v1/thirty_six_question_answers' => answers,
            '/rest/v1/rpc/session_game_round_state' => roundState,
            _ => null,
          };
          if (body == null) {
            return http.Response('not found: $path', 404, request: request);
          }
          return http.Response(
            jsonEncode(body),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      return client;
    }

    ProviderContainer served({Object? roundState}) {
      final made = ProviderContainer(
        overrides: [
          own.supabaseClientProvider.overrideWithValue(
            server(roundState: roundState),
          ),
          own.currentUserIdProvider.overrideWithValue('user-a'),
          // The client has no account of its own: user-a is signed in now.
          thirtySixSignedInNowProvider.overrideWithValue(() => 'user-a'),
        ],
      );
      addTearDown(made.dispose);
      return made;
    }

    setUp(() {
      requests = [];
      rounds = [
        {
          'id': 'r1',
          'session_id': 's1',
          'round_number': 1,
          'question_text_snapshot': 'Question 1?',
          'both_answered': false,
        },
      ];
      answers = [
        {
          'id': 'a1',
          'round_id': 'r1',
          'user_id': 'user-a',
          'answer_text': 'Mine',
          'is_removed': false,
        },
      ];
      session = {
        'id': 's1',
        'game_type': '36_questions',
        'journey_id': 'j1',
        'chapter': 1,
        'status': 'active',
        'initiator_id': 'user-a',
        'skips_used': 0,
      };
    });

    test('the reader reads a 36 Questions session whole', () async {
      final snapshot = await served().read(thirtySixChapterReaderProvider)(
        's1',
      );
      expect(snapshot?.chapter, 1);
      expect(snapshot?.rounds.single.myAnswer, 'Mine');
      expect(requests.map((r) => r.url.path), [
        '/rest/v1/game_sessions',
        '/rest/v1/game_session_rounds',
        '/rest/v1/thirty_six_question_answers',
        // Answer ahead: which reveals the viewer has seen.
        '/rest/v1/rpc/thirty_six_play_state',
      ]);
      expect(requests[0].url.queryParameters['id'], 'eq.s1');
      expect(requests[1].url.queryParameters['session_id'], 'eq.s1');
      expect(
        requests[1].url.queryParameters['order'],
        'round_number.asc.nullslast',
      );
      expect(requests[2].url.queryParameters['round_id'], 'in.("r1")');
    });

    group('after an account switch on the same phone', () {
      late ThirtySixSwitchingAccount account;

      /// The game's id providers at their production bodies over [account]:
      /// the cached id is read while user-a is signed in, then user-b signs
      /// in, in the same app run.
      Future<ProviderContainer> switched() async {
        account = ThirtySixSwitchingAccount(server: server());
        final made = ProviderContainer(
          overrides: [own.supabaseClientProvider.overrideWithValue(account.client)],
        );
        addTearDown(made.dispose);
        expect(made.read(own.currentUserIdProvider), 'user-a');
        account.userId = 'user-b';
        // The control: the game's cached id still names the first account.
        expect(made.read(own.currentUserIdProvider), 'user-a');
        return made;
      }

      Map<String, Object?> answer(String id, String userId, String text) => {
        'id': id,
        'round_id': 'r1',
        'user_id': userId,
        'answer_text': text,
        'is_removed': false,
      };

      test('the second account\'s own answer, not yet revealed, reads as '
          'theirs: they are not asked again', () async {
        // Only their own row comes back before the round is revealed.
        answers = [answer('a2', 'user-b', 'Words user-b sent')];
        final container = await switched();
        final snapshot = await container.read(thirtySixChapterReaderProvider)(
          's1',
        );
        final round = snapshot!.rounds.single;
        expect(round.myAnswer, 'Words user-b sent');
        expect(round.myAnswerId, 'a2');
        expect(snapshot.openRound, isNull);
      });

      test('on a revealed round, "You" is the second account', () async {
        rounds.single['both_answered'] = true;
        answers = [
          answer('a1', 'user-a', 'Words user-a sent'),
          answer('a2', 'user-b', 'Words user-b sent'),
        ];
        final container = await switched();
        final snapshot = await container.read(thirtySixChapterReaderProvider)(
          's1',
        );
        final round = snapshot!.rounds.single;
        expect(round.myAnswer, 'Words user-b sent');
        expect(round.partnerAnswer, 'Words user-a sent');
      });

      test('signed out, the reader reads nothing', () async {
        final container = await switched();
        account.userId = null;
        expect(
          await container.read(thirtySixChapterReaderProvider)('s1'),
          isNull,
        );
        expect(requests, isEmpty);
      });
    });

    test('the reader reads another game\'s session as none', () async {
      session['game_type'] = 'truth_or_dare';
      final snapshot = await served().read(thirtySixChapterReaderProvider)(
        's1',
      );
      expect(snapshot, isNull);
      // Its rounds are not asked for.
      expect(requests.map((r) => r.url.path), ['/rest/v1/game_sessions']);
    });

    test(
      'the partner\'s answer is read from session_game_round_state',
      () async {
        final container = served(
          roundState: [
            {'viewer_answered': false, 'partner_answered': true},
          ],
        );
        expect(
          await container.read(thirtySixPartnerAnsweredProvider)('s1'),
          isTrue,
        );
        expect(
          requests.single.url.path,
          '/rest/v1/rpc/session_game_round_state',
        );
        expect(jsonDecode(requests.single.body), {'p_session_id': 's1'});

        // A failed call cannot tell.
        requests.clear();
        bool? told = true;
        final said = await quietly(() async {
          told = await served().read(thirtySixPartnerAnsweredProvider)('s1');
        });
        expect(told, isNull);
        expect(requests, isNotEmpty);
        // The failure went to the log (the control that the call failed).
        expect(
          said.where(
            (line) => line.contains('session_game_round_state failed'),
          ),
          hasLength(1),
        );
      },
    );
  });
}
