import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/review_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// Locking in (owner 2026-12-14): the tick plays on the review, and only
/// then does the game move on to waiting for the partner.
void main() {
  setUpAll(loadGameTestFonts);

  late MockThisOrThatRepository repository;
  late bool locked;

  final picked = GameRound(
    id: 'r1',
    sessionId: 's1',
    roundNumber: 1,
    questionText: 'Sunrise or sunset?',
    optionA: 'Sunrise',
    optionB: 'Sunset',
    answerA: 'a',
    hasAnswerA: true,
    bothAnswered: false,
  );

  setUp(() {
    locked = false;
    repository = MockThisOrThatRepository();
    when(() => repository.lockIn(any())).thenAnswer((_) async {
      locked = true;
      return false;
    });
  });

  Future<void> pumpGame(WidgetTester tester, {required bool reduce}) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const ThisOrThatSessionRouterScreen(sessionId: 's1'),
        prefs: await testPrefs({GameCoachStore.key('this_or_that'): true}),
        reduceMotion: reduce,
        overrides: [
          thisOrThatRepositoryProvider.overrideWithValue(repository),
          thisOrThatAnswerOutboxProvider.overrideWithValue(
            MemoryAnswerOutbox(),
          ),
          currentUserIdProvider.overrideWithValue('user-a'),
          sessionProvider.overrideWith(
            (_, __) async => thisOrThatSession(
              status: 'active',
              totalRounds: 1,
              currentRound: 1,
            ),
          ),
          sessionRoundsProvider.overrideWith((_, __) async => [picked]),
          thisOrThatPlayStateProvider.overrideWith(
            (_, __) async => ThisOrThatPlayState(
              myAnsweredCount: 1,
              partnerAnsweredCount: 0,
              myLockedAt: locked ? DateTime.utc(2026, 12, 14) : null,
            ),
          ),
          partnerNameProvider.overrideWith((_) async => 'Ama'),
          relationshipMembersProvider.overrideWith(
            (_, __) async => (userA: 'user-a', userB: 'user-b'),
          ),
          gameSessionLiveProvider.overrideWith((_, __) async* {
            yield null;
          }),
        ],
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
  }

  final lockIn = find.text('Lock in my answers');
  final tick = find.byKey(const Key('tot-locked-tick'));
  final waiting = find.text('Waiting for Ama');

  testWidgets('the tick plays on the review, then the wait shows', (
    tester,
  ) async {
    await pumpGame(tester, reduce: false);
    await tester.ensureVisible(lockIn);
    await tester.tap(lockIn);

    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
      expect(waiting, findsNothing);
    }
    expect(locked, isTrue);
    expect(tick, findsOneWidget);

    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tick, findsNothing);
    expect(waiting, findsOneWidget);
  });

  testWidgets('under reduce motion it moves on at once', (tester) async {
    await pumpGame(tester, reduce: true);
    await tester.ensureVisible(lockIn);
    await tester.tap(lockIn);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(waiting, findsOneWidget);
    expect(tick, findsNothing);
  });
}
