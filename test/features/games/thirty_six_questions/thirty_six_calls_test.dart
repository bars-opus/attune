import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'support/thirty_six_fakes.dart';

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
      verifyNever(() => repository.getActiveJourney(any()));

      // No journey in progress: the newest journey, read again each time.
      when(
        () => repository.getActiveJourney('rel-1'),
      ).thenAnswer((_) async => null);
      var journeyReads = 0;
      final between = container(onJourneys: () => ++journeyReads);
      final none = await between.read(thirtySixStandingProvider.future);
      expect(none.journey, isNull);
      expect(none.lastJourney?.id, 'j0');
      expect(none.openSessionId, isNull);
      expect(thirtySixLandingState(none).status, GameLandingStatus.finished);
      between.invalidate(thirtySixStandingProvider);
      await between.read(thirtySixStandingProvider.future);
      expect(journeyReads, 2);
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
      expect(next.journey, same(journey));
      expect(next.chapters.map((c) => c.sessionId), ['s1']);
      expect(next.openSessionId, isNull);
      expect(next.open, isNull);
      expect(next.lastJourney, isNull);
      expect(calls.reads, isEmpty);
      expect(thirtySixLandingState(next).caption, 'Chapter 2 is next');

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

    final standing = await container().read(thirtySixStandingProvider.future);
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
}
