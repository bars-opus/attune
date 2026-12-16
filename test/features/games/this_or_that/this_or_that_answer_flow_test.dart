import 'dart:io';
import 'dart:ui' show SemanticsFlag;

import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/answer_flow_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/review_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// This or That, all at once (owner 2026-12-13): each partner answers the
/// ten cards at their own pace, reviews them and locks them in.
void main() {
  setUpAll(loadGameTestFonts);

  final seenCoach = {GameCoachStore.key('this_or_that'): true};

  /// Ten rounds; the first [picked] carry the viewer's (user_a's) pick.
  List<GameRound> rounds({int picked = 0, bool firstRevealed = false}) => [
    for (var i = 1; i <= 10; i++)
      GameRound(
        id: 'r$i',
        sessionId: 's1',
        roundNumber: i,
        questionText: 'Question number $i?',
        optionA: 'This $i',
        optionB: 'That $i',
        answerA: i <= picked ? 'b' : null,
        answerB: firstRevealed && i == 1 ? 'a' : null,
        hasAnswerA: i <= picked,
        bothAnswered: firstRevealed && i == 1,
      ),
  ];

  late MockThisOrThatRepository repository;
  late MemoryAnswerOutbox outbox;

  setUp(() {
    repository = MockThisOrThatRepository();
    outbox = MemoryAnswerOutbox();
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenAnswer((_) async {});
    when(() => repository.lockIn(any())).thenAnswer((_) async => false);
    when(() => repository.getPlayState(any())).thenAnswer((_) async => null);
  });

  Future<void> pump(
    WidgetTester tester, {
    required List<GameRound> deck,
    ThisOrThatPlayState? playState,
    bool reduceMotion = true,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        ThisOrThatAnswerFlow(
          sessionId: 's1',
          rounds: deck,
          isPartnerA: true,
          tone: 'playful',
          partnerName: 'Ama',
          playState: playState,
        ),
        prefs: await testPrefs(seenCoach),
        reduceMotion: reduceMotion,
        overrides: [
          thisOrThatRepositoryProvider.overrideWithValue(repository),
          thisOrThatAnswerOutboxProvider.overrideWithValue(outbox),
          currentUserIdProvider.overrideWithValue('user-a'),
        ],
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  final cardThis = find.byKey(const Key('tot-card-a'));
  final cardThat = find.byKey(const Key('tot-card-b'));
  final previous = find.text('Previous');
  final lockIn = find.text('Lock in my answers');

  testWidgets('opens at the first unanswered question', (tester) async {
    await pump(tester, deck: rounds(picked: 3));

    expect(find.text('Question number 4?'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Round 4 of 10')), findsOneWidget);
  });

  testWidgets('a pick saves and moves on', (tester) async {
    await pump(tester, deck: rounds(), reduceMotion: false);

    await tester.tap(cardThat);
    await tester.pump();
    verify(
      () => repository.submitAnswer(
        roundId: 'r1',
        userId: 'user-a',
        choice: 'b',
        isPartnerA: true,
      ),
    ).called(1);

    // Still on the question for a moment, so the lift is seen.
    expect(find.text('Question number 1?'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.text('Question number 2?'), findsOneWidget);
  });

  testWidgets('Previous goes back with the pick shown', (tester) async {
    await pump(tester, deck: rounds(picked: 1));
    expect(find.text('Question number 2?'), findsOneWidget);

    await tester.tap(previous);
    await tester.pumpAndSettle();

    expect(find.text('Question number 1?'), findsOneWidget);
    expect(
      tester.getSemantics(cardThat).hasFlag(SemanticsFlag.isSelected),
      isTrue,
    );
    expect(previous, findsNothing);
  });

  testWidgets('back on a question, tapping the pick already made moves on, '
      'without sending it again (owner 2026-12-14)', (tester) async {
    await pump(tester, deck: rounds(picked: 1));
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('Question number 1?'), findsOneWidget);
    clearInteractions(repository);

    await tester.tap(cardThat);
    await tester.pumpAndSettle();

    expect(find.text('Question number 2?'), findsOneWidget);
    verifyNever(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    );
  });

  testWidgets('from the review, tapping the pick already made comes back', (
    tester,
  ) async {
    await pump(tester, deck: rounds(picked: 10));
    await tester.tap(find.byKey(const Key('tot-review-row-2')));
    await tester.pumpAndSettle();
    final picked =
        tester.getSemantics(cardThis).hasFlag(SemanticsFlag.isSelected)
            ? cardThis
            : cardThat;

    await tester.tap(picked);
    await tester.pumpAndSettle();
    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
  });

  testWidgets('after the tenth comes the review, and Lock in sends', (
    tester,
  ) async {
    await pump(tester, deck: rounds(picked: 9));
    expect(find.text('Question number 10?'), findsOneWidget);

    await tester.tap(cardThis);
    await tester.pumpAndSettle();

    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
    expect(find.text('Your ten answers'), findsOneWidget);

    await tester.ensureVisible(lockIn);
    await tester.tap(lockIn);
    await tester.tap(lockIn, warnIfMissed: false);
    await tester.pumpAndSettle();
    verify(() => repository.lockIn('s1')).called(1);
  });

  testWidgets('the review edits a pick and comes back', (tester) async {
    await pump(tester, deck: rounds(picked: 10));
    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('tot-review-row-2')));
    await tester.pumpAndSettle();
    expect(find.text('Question number 3?'), findsOneWidget);

    await tester.tap(cardThis);
    await tester.pumpAndSettle();
    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
  });

  testWidgets('a revealed round\'s pick cannot be changed', (tester) async {
    await pump(tester, deck: rounds(picked: 2, firstRevealed: true));
    await tester.tap(previous);
    await tester.pumpAndSettle();
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('Question number 1?'), findsOneWidget);

    await tester.tap(cardThis, warnIfMissed: false);
    await tester.pumpAndSettle();
    verifyNever(
      () => repository.submitAnswer(
        roundId: 'r1',
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    );
  });

  testWidgets('a refused lock-in says so and stays on the review', (
    tester,
  ) async {
    when(() => repository.lockIn(any())).thenThrow(
      const PostgrestException(message: 'Answer every question first'),
    );
    await pump(tester, deck: rounds(picked: 10));

    await tester.ensureVisible(lockIn);
    await tester.tap(lockIn);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Some answers have not reached us yet. Check your connection and '
        'try again.',
      ),
      findsOneWidget,
    );
    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
  });

  testWidgets('Lock in sends a pick still waiting on this phone first', (
    tester,
  ) async {
    await outbox.save(userId: 'user-a', roundId: 'r10', choice: 'a');
    var offline = true;
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenAnswer((_) async {
      if (offline) throw const SocketException('offline');
    });
    await pump(tester, deck: rounds(picked: 9));
    // The outbox restores r10's pick, so the flow opens at the review; the
    // retry on restore could not reach the server.
    expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
    expect(outbox.pending, isNotEmpty);
    clearInteractions(repository);
    offline = false;

    await tester.ensureVisible(lockIn);
    await tester.tap(lockIn);
    await tester.pumpAndSettle();

    verifyInOrder([
      () => repository.submitAnswer(
        roundId: 'r10',
        userId: 'user-a',
        choice: 'a',
        isPartnerA: true,
      ),
      () => repository.lockIn('s1'),
    ]);
  });

  testWidgets('the partner chip says done when they have locked in', (
    tester,
  ) async {
    await pump(
      tester,
      deck: rounds(),
      playState: ThisOrThatPlayState(
        myAnsweredCount: 0,
        partnerAnsweredCount: 10,
        partnerLockedAt: DateTime.utc(2026, 12, 13),
      ),
    );

    expect(find.textContaining('Ama is done'), findsOneWidget);
    // Centred under the counter (owner 2026-12-14).
    expect(
      tester.getCenter(find.byType(ThisOrThatPartnerPresence)).dx,
      moreOrLessEquals(phone.width / 2, epsilon: 1),
    );
  });

  testWidgets('until they have locked in, nothing is said about the '
      'partner: no progress, no pressure (owner 2026-12-14)', (tester) async {
    for (final state in [
      null,
      const ThisOrThatPlayState(myAnsweredCount: 0, partnerAnsweredCount: 0),
      const ThisOrThatPlayState(myAnsweredCount: 0, partnerAnsweredCount: 4),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, deck: rounds(), playState: state);
      // The chip only ever says "is done", and is held hidden (keeping its
      // room) until then: not seen, not read out.
      expect(find.textContaining("hasn't started"), findsNothing);
      expect(find.textContaining('of 10'), findsNothing);
      expect(find.textContaining('answering'), findsNothing);
      expect(
        tester
            .widget<Visibility>(
              find
                  .ancestor(
                    of: find.text('Ama is done'),
                    matching: find.byType(Visibility),
                  )
                  .first,
            )
            .visible,
        isFalse,
      );
      expect(find.semantics.byLabel(RegExp('Ama is done')), findsNothing);
    }
  });

  testWidgets('the partner chip coming in does not move the cards', (
    tester,
  ) async {
    await pump(tester, deck: rounds());
    final before = tester.getRect(cardThis);
    await tester.pumpWidget(const SizedBox());
    await pump(
      tester,
      deck: rounds(),
      playState: ThisOrThatPlayState(
        myAnsweredCount: 0,
        partnerAnsweredCount: 10,
        partnerLockedAt: DateTime.utc(2026, 12, 13),
      ),
    );
    expect(tester.getRect(cardThis), before);
  });

  testWidgets('the question screen does not show the tone: "Connecting" '
      'read as the network (owner 2026-12-14)', (tester) async {
    await pump(tester, deck: rounds());
    expect(find.textContaining(RegExp('playful', caseSensitive: false)),
        findsNothing);
  });

  group('the review (owner 2026-12-14)', () {
    testWidgets('its title and line are centred', (tester) async {
      await pump(tester, deck: rounds(picked: 10));
      final middle = tester.getSize(find.byType(MaterialApp)).width / 2;
      for (final text in [
        'Your ten answers',
        'Tap a question to change your pick.',
      ]) {
        final found = find.text(text);
        expect(tester.getCenter(found).dx, closeTo(middle, 1), reason: text);
        expect(tester.widget<Text>(found).textAlign, TextAlign.center);
      }
    });

    testWidgets('each question\'s number sits in a full circle', (
      tester,
    ) async {
      await pump(tester, deck: rounds(picked: 10));
      final badge = find.byKey(const Key('tot-review-number-0'));
      expect(badge, findsOneWidget);
      final size = tester.getSize(badge);
      expect(size.width, size.height);
      final box = tester.widget<Container>(badge).decoration! as BoxDecoration;
      expect(box.shape, BoxShape.circle);
      expect(box.border, isNotNull);
      expect(
        find.descendant(of: badge, matching: find.text('1')),
        findsOneWidget,
      );
    });
  });

  testWidgets('the cards come first, then the question, then the no wrong '
      'answer line (owner 2026-12-14)', (tester) async {
    await pump(tester, deck: rounds());
    final cardsBottom = [
      tester.getRect(cardThis).bottom,
      tester.getRect(cardThat).bottom,
    ].reduce((a, b) => a > b ? a : b);
    final question = tester.getRect(find.text('Question number 1?'));
    final line = tester.getRect(find.textContaining('No wrong answer'));
    expect(cardsBottom, lessThan(question.top));
    expect(question.bottom, lessThan(line.top));
  });

  testWidgets('"No wrong answer" sits under Previous, just above the hidden '
      'line (owner 2026-12-14)', (tester) async {
    await pump(tester, deck: rounds(picked: 1));
    final line = tester.getRect(find.textContaining('No wrong answer'));
    final hidden = tester.getRect(find.textContaining('stay hidden'));
    expect(tester.getRect(previous).bottom, lessThan(line.top));
    expect(line.bottom, lessThan(hidden.top));
    expect(hidden.top - line.bottom, lessThan(16));
  });

  group('the tick on locking in (owner 2026-12-14)', () {
    final tick = find.byKey(const Key('tot-locked-tick'));

    testWidgets('a lock-in that goes through shows the tick and "Locked in", '
        'which then goes', (tester) async {
      await pump(tester, deck: rounds(picked: 10), reduceMotion: false);
      await tester.ensureVisible(lockIn);
      await tester.pumpAndSettle();
      final buttonAt = tester.getRect(lockIn);
      await tester.tap(lockIn);
      await tester.pump();
      await tester.pump();
      expect(tick, findsOneWidget);
      // Where the button was, not the screen's middle (owner 2026-12-14);
      // its word stays on screen.
      final badge = find.byKey(const ValueKey('game-sent-badge'));
      expect(
        (tester.getRect(badge).center.dy - buttonAt.center.dy).abs(),
        lessThan(2),
      );
      expect(
        tester
            .getRect(find.descendant(of: tick, matching: find.text('Locked in')))
            .bottom,
        lessThanOrEqualTo(phone.height),
      );
      expect(
        find.descendant(of: tick, matching: find.text('Locked in')),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 1400));
      expect(tick, findsNothing);
    });

    testWidgets('a refused lock-in shows no tick', (tester) async {
      when(() => repository.lockIn(any())).thenThrow(
        const PostgrestException(message: 'Answer every question first'),
      );
      await pump(tester, deck: rounds(picked: 10), reduceMotion: false);
      await tester.ensureVisible(lockIn);
      await tester.pumpAndSettle();
      await tester.tap(lockIn);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tick, findsNothing);
      }
    });

    testWidgets('under reduce motion there is no tick', (tester) async {
      await pump(tester, deck: rounds(picked: 10));
      await tester.ensureVisible(lockIn);
      await tester.tap(lockIn);
      await tester.pump();
      await tester.pump();
      expect(tick, findsNothing);
    });
  });

  group('the review deals in (owner 2026-12-14)', () {
    double shown(WidgetTester tester, int i) =>
        tester
            .widget<FadeTransition>(find.byKey(Key('tot-review-in-$i')))
            .opacity
            .value;

    Future<void> toReview(WidgetTester tester) async {
      await tester.tap(cardThis);
      for (var i = 0;
          i < 40 && find.byType(ThisOrThatReviewScreen).evaluate().isEmpty;
          i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(find.byType(ThisOrThatReviewScreen), findsOneWidget);
    }

    testWidgets('the ten picks come in one after another', (tester) async {
      await pump(tester, deck: rounds(picked: 9), reduceMotion: false);
      await toReview(tester);
      await tester.pump(const Duration(milliseconds: 60));
      expect(shown(tester, 0), greaterThan(shown(tester, 9)));
      expect(shown(tester, 9), lessThan(1));
      await tester.pumpAndSettle();
      for (var i = 0; i < 10; i++) {
        expect(shown(tester, i), 1);
      }
    });

    testWidgets('coming back from changing a pick, they are already there', (
      tester,
    ) async {
      await pump(tester, deck: rounds(picked: 9), reduceMotion: false);
      await toReview(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tot-review-row-2')));
      await tester.pumpAndSettle();
      await toReview(tester);
      await tester.pump();
      expect(shown(tester, 9), 1);
    });

    testWidgets('under reduce motion they are simply there', (tester) async {
      await pump(tester, deck: rounds(picked: 9));
      await toReview(tester);
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        expect(shown(tester, i), 1);
      }
    });
  });
}

