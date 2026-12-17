import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapters.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/thirty_six_fakes.dart';
import '../support/en.dart';

const _none = ThirtySixVisit();

ThirtySixStep _step(ThirtySixStepKind kind, [ThirtySixRoundView? round]) =>
    ThirtySixStep(kind, round);

Map<String, dynamic> _sessionRow({
  String initiatorId = 'user-a',
  String status = 'active',
}) => {
  'id': 's1',
  'journey_id': 'j1',
  'chapter': 2,
  'status': status,
  'initiator_id': initiatorId,
  'abandon_reason': null,
  'skips_used': 1,
  'total_rounds': 12,
  'current_round': 1,
};

Map<String, dynamic> _roundRow(int number, {bool bothAnswered = false}) => {
  'id': 'r$number',
  'session_id': 's1',
  'round_number': number,
  'question_text_snapshot': 'Question $number?',
  'both_answered': bothAnswered,
};

Map<String, dynamic> _answerRow(
  String roundId,
  String userId,
  String text, {
  bool removed = false,
}) => {
  'id': 'a-$userId-$roundId',
  'round_id': roundId,
  'user_id': userId,
  'answer_text': text,
  'is_removed': removed,
};

void main() {
  test('the chapter names and titles', () {
    expect(thirtySixChapters.map((c) => c.number), [1, 2, 3]);
    expect(thirtySixChapterName(en, 1), 'Warm Up');
    expect(thirtySixChapterName(en, 2), 'Deeper');
    expect(thirtySixChapterName(en, 3), 'Vulnerable');
    expect(thirtySixChapterName(en, 4), 'Chapter 4');
    expect(thirtySixChapterTitle(en, 2), 'Chapter 2: Deeper');
    expect(thirtySixChapterTitle(en, 4), 'Chapter 4');
    expect(
      thirtySixChapterDescription(en, 1),
      "The conversation starts here. Let's get comfortable together.",
    );
    expect(
      thirtySixChapterDescription(en, 2),
      'You have warmed up together. Chapter 2 goes deeper.',
    );
    expect(
      thirtySixChapterDescription(en, 3),
      'You have gone deeper than most couples do. '
      'Chapter 3 is the most vulnerable.',
    );
    expect(thirtySixChapterDescription(en, 4), '');
  });

  test(
    'fromRows keeps the viewer\'s answers and the partner\'s revealed ones apart',
    () {
      final snapshot = ThirtySixChapterSnapshot.fromRows(
        session: _sessionRow(),
        // Out of order: the snapshot puts them by round_number.
        rounds: [_roundRow(3), _roundRow(1, bothAnswered: true), _roundRow(2)],
        answers: [
          _answerRow('r1', 'user-a', 'Mine one'),
          _answerRow('r1', 'user-b', 'Theirs one'),
          _answerRow('r2', 'user-a', 'Mine two'),
          // Read in the moment the round closed, before its row said so:
          // not shown until the round does.
          _answerRow('r2', 'user-b', 'Theirs two'),
        ],
        viewerId: 'user-a',
      );

      expect(snapshot.sessionId, 's1');
      expect(snapshot.journeyId, 'j1');
      expect(snapshot.chapter, 2);
      expect(snapshot.status, 'active');
      expect(snapshot.viewerStarted, isTrue);
      expect(snapshot.skipsUsed, 1);
      expect(snapshot.rounds.map((r) => r.number), [1, 2, 3]);

      final one = snapshot.rounds[0];
      expect(one.id, 'r1');
      expect(one.question, 'Question 1?');
      expect(one.bothAnswered, isTrue);
      expect(one.myAnswerId, 'a-user-a-r1');
      expect(one.myAnswer, 'Mine one');
      expect(one.partnerAnswer, 'Theirs one');

      final two = snapshot.rounds[1];
      expect(two.myAnswer, 'Mine two');
      expect(two.answeredByMe, isTrue);
      expect(two.partnerAnswer, isNull);

      final three = snapshot.rounds[2];
      expect(three.myAnswerId, isNull);
      expect(three.answeredByMe, isFalse);

      expect(snapshot.openRound?.id, 'r3');
      expect(snapshot.waitingRound?.id, 'r2');
      expect(snapshot.round('r2'), same(two));
      expect(snapshot.round(null), isNull);
      expect(snapshot.round('nope'), isNull);
      expect(snapshot.myAnswerCount, 2);
      expect(snapshot.anyRevealed, isTrue);
      expect(snapshot.allRevealed, isFalse);

      // The partner started it: the viewer did not.
      final invited = ThirtySixChapterSnapshot.fromRows(
        session: _sessionRow(initiatorId: 'user-b', status: 'invited'),
        rounds: [_roundRow(1)],
        answers: const [],
        viewerId: 'user-a',
      );
      expect(invited.viewerStarted, isFalse);
      expect(invited.myAnswerCount, 0);
      expect(invited.anyRevealed, isFalse);
    },
  );

  test('a removed answer on a revealed round is not asked again', () {
    final snapshot = ThirtySixChapterSnapshot.fromRows(
      session: _sessionRow(),
      rounds: [_roundRow(1, bothAnswered: true), _roundRow(2)],
      answers: [
        _answerRow('r1', 'user-a', 'Said once', removed: true),
        _answerRow('r1', 'user-b', 'Taken back', removed: true),
        _answerRow('r2', 'user-a', 'Not yet seen', removed: true),
      ],
      viewerId: 'user-a',
    );
    final revealed = snapshot.rounds[0];
    expect(revealed.myAnswerRemoved, isTrue);
    expect(revealed.myAnswer, isNull);
    expect(revealed.partnerAnswerRemoved, isTrue);
    expect(revealed.partnerAnswer, isNull);
    expect(revealed.answeredByMe, isTrue);

    // Control: removed on a round not yet revealed is asked again.
    final open = snapshot.rounds[1];
    expect(open.myAnswerRemoved, isTrue);
    expect(open.answeredByMe, isFalse);
    expect(snapshot.openRound?.id, 'r2');
    expect(snapshot.myAnswerCount, 1);
    expect(
      thirtySixStepFor(snapshot, _none),
      _step(ThirtySixStepKind.question, open),
    );
  });

  test('the step, row by row', () {
    // 1. No chapter, or one with no rounds: not found.
    expect(thirtySixStepFor(null, _none), _step(ThirtySixStepKind.notFound));
    expect(
      thirtySixStepFor(thirtySixSnapshot(rounds: const []), _none),
      _step(ThirtySixStepKind.notFound),
    );

    // 2. Abandoned: ended, ahead of the rows below (here, a round being
    // looked at that is revealed).
    final abandoned = thirtySixSnapshot(
      status: 'abandoned',
      abandonReason: 'inactivity',
      mine: 3,
      revealed: 3,
    );
    expect(
      thirtySixStepFor(abandoned, const ThirtySixVisit(lookingAtRoundId: 'r3')),
      _step(ThirtySixStepKind.ended),
    );
    expect(abandoned.abandonReason, 'inactivity');

    // 3. Invited, and the partner sent it: the invitation, even begun.
    final invitee = thirtySixSnapshot(status: 'invited', viewerStarted: false);
    expect(
      thirtySixStepFor(invitee, _none),
      _step(ThirtySixStepKind.invitation),
    );
    expect(
      thirtySixStepFor(invitee, const ThirtySixVisit(begun: true)),
      _step(ThirtySixStepKind.invitation),
    );

    // 4. Looking at a revealed round: its reveal, ahead of completion.
    final finished = thirtySixSnapshot(
      status: 'completed',
      mine: 12,
      revealed: 12,
    );
    expect(
      thirtySixStepFor(finished, const ThirtySixVisit(lookingAtRoundId: 'r12')),
      _step(ThirtySixStepKind.reveal, finished.round('r12')),
    );

    // 5. Looking at a round the viewer answered, not revealed: its wait,
    // even though another round is open.
    final midway = thirtySixSnapshot(mine: 3, revealed: 2);
    expect(
      thirtySixStepFor(midway, const ThirtySixVisit(lookingAtRoundId: 'r3')),
      _step(ThirtySixStepKind.waiting, midway.round('r3')),
    );
    // Looking at a round the viewer has NOT answered: not its wait, but
    // the question (the open round) once the rows below are reached.
    final twoMine = thirtySixSnapshot(mine: 2, revealed: 1);
    expect(
      thirtySixStepFor(twoMine, const ThirtySixVisit(lookingAtRoundId: 'r3')),
      _step(ThirtySixStepKind.question, twoMine.round('r3')),
    );
    // Nor one whose answer the viewer removed before it was revealed.
    final removed = thirtySixSnapshot(
      rounds: [
        thirtySixRoundView(number: 1, bothAnswered: true),
        thirtySixRoundView(number: 2, mine: true),
        thirtySixRoundView(number: 3, myAnswerRemoved: true),
        thirtySixRoundView(number: 4),
      ],
    );
    expect(
      thirtySixStepFor(removed, const ThirtySixVisit(lookingAtRoundId: 'r3')),
      _step(ThirtySixStepKind.question, removed.round('r3')),
    );

    // 6. Completed, or every round revealed: completion.
    expect(
      thirtySixStepFor(finished, _none),
      _step(ThirtySixStepKind.completion),
    );
    // Completed decides even with rounds unrevealed.
    expect(
      thirtySixStepFor(
        thirtySixSnapshot(status: 'completed', mine: 12, revealed: 5),
        _none,
      ),
      _step(ThirtySixStepKind.completion),
    );
    // A round both-answered and the chapter not closed: still completion.
    expect(
      thirtySixStepFor(thirtySixSnapshot(mine: 12, revealed: 12), _none),
      _step(ThirtySixStepKind.completion),
    );

    // 7. Nothing left for the viewer to answer: the first round not
    // revealed is waited on.
    final allMine = thirtySixSnapshot(mine: 12, revealed: 4);
    expect(
      thirtySixStepFor(allMine, _none),
      _step(ThirtySixStepKind.waiting, allMine.round('r5')),
    );

    // 8. Nothing answered and not begun: the invitation sent for an
    // invited chapter, the introduction otherwise.
    expect(
      thirtySixStepFor(thirtySixSnapshot(status: 'invited'), _none),
      _step(ThirtySixStepKind.invitationSent),
    );
    expect(
      thirtySixStepFor(thirtySixSnapshot(), _none),
      _step(ThirtySixStepKind.introduction),
    );

    // 9. Otherwise the first round the viewer has not answered.
    final begun = thirtySixSnapshot();
    expect(
      thirtySixStepFor(begun, const ThirtySixVisit(begun: true)),
      _step(ThirtySixStepKind.question, begun.round('r1')),
    );
    // Eleven answered: the twelfth.
    final eleven = thirtySixSnapshot(mine: 11, revealed: 11);
    expect(
      thirtySixStepFor(eleven, _none),
      _step(ThirtySixStepKind.question, eleven.round('r12')),
    );
    // Ahead of the partner: the viewer's next, not the partner's.
    final ahead = thirtySixSnapshot(mine: 5, revealed: 3);
    expect(
      thirtySixStepFor(ahead, _none),
      _step(ThirtySixStepKind.question, ahead.round('r6')),
    );
    // Behind the partner (their answers unseen until both are in): the
    // viewer's next.
    final behind = thirtySixSnapshot(mine: 3, revealed: 3);
    expect(
      thirtySixStepFor(behind, _none),
      _step(ThirtySixStepKind.question, behind.round('r4')),
    );
  });

  test(
    'an inviter who has answered nothing sees the invitation sent, then the question once begun',
    () {
      final sent = thirtySixSnapshot(status: 'invited', viewerStarted: true);
      var visit = const ThirtySixVisit();
      expect(
        thirtySixStepFor(sent, visit),
        _step(ThirtySixStepKind.invitationSent),
      );
      visit = visit.began();
      expect(visit.begun, isTrue);
      expect(
        thirtySixStepFor(sent, visit),
        _step(ThirtySixStepKind.question, sent.round('r1')),
      );
      // Not on `active`: an inviter plays while the chapter is invited.
      final answering = thirtySixSnapshot(status: 'invited', mine: 1);
      expect(
        thirtySixStepFor(answering, _none),
        _step(ThirtySixStepKind.question, answering.round('r2')),
      );
    },
  );

  test('a round just answered is waited on, then revealed, then left', () {
    final visit = const ThirtySixVisit(begun: true).lookingAt('r3');
    expect(visit.lookingAtRoundId, 'r3');
    expect(visit.begun, isTrue);

    final answered = thirtySixSnapshot(mine: 3, revealed: 2);
    expect(
      thirtySixStepFor(answered, visit),
      _step(ThirtySixStepKind.waiting, answered.round('r3')),
    );

    final revealed = thirtySixSnapshot(mine: 3, revealed: 3);
    expect(
      thirtySixStepFor(revealed, visit),
      _step(ThirtySixStepKind.reveal, revealed.round('r3')),
    );

    final left = visit.lookingAt(null);
    expect(left.lookingAtRoundId, isNull);
    expect(left.begun, isTrue);
    expect(
      thirtySixStepFor(revealed, left),
      _step(ThirtySixStepKind.question, revealed.round('r4')),
    );
  });

  group('answer ahead (2026-12-13)', () {
    test('a reveal not yet seen comes before the next question', () {
      // Ahead: rounds 1-5 answered by the viewer, the partner caught up on
      // 2 and 3 while the viewer was elsewhere.
      final chapter = thirtySixSnapshot(mine: 5, revealed: 3, unseen: {2, 3});
      expect(
        thirtySixStepFor(chapter, _none),
        _step(ThirtySixStepKind.reveal, chapter.round('r2')),
      );
      expect(chapter.unseenRevealCount, 2);
      expect(chapter.unseenReveal, chapter.round('r2'));
    });

    test('seen reveals are not shown again', () {
      final chapter = thirtySixSnapshot(mine: 5, revealed: 3);
      expect(chapter.unseenRevealCount, 0);
      expect(
        thirtySixStepFor(chapter, _none),
        _step(ThirtySixStepKind.question, chapter.round('r6')),
      );
    });

    test('every round revealed and one unseen: that reveal, then completion',
        () {
      final last = thirtySixSnapshot(mine: 12, revealed: 12, unseen: {12});
      expect(
        thirtySixStepFor(last, _none),
        _step(ThirtySixStepKind.reveal, last.round('r12')),
      );
      expect(
        thirtySixStepFor(thirtySixSnapshot(mine: 12, revealed: 12), _none),
        _step(ThirtySixStepKind.completion),
      );
    });

    test('a reveal read on this visit is not shown again before the chapter '
        'is read anew', () {
      final chapter = thirtySixSnapshot(mine: 5, revealed: 3, unseen: {2, 3});
      final visit = const ThirtySixVisit(begun: true).read('r2');
      expect(visit.readRoundIds, {'r2'});
      expect(visit.begun, isTrue);
      expect(
        thirtySixStepFor(chapter, visit),
        _step(ThirtySixStepKind.reveal, chapter.round('r3')),
      );
      expect(
        thirtySixStepFor(chapter, visit.read('r3')),
        _step(ThirtySixStepKind.question, chapter.round('r6')),
      );
      // Looking at a round keeps what was read.
      expect(visit.lookingAt('r4').readRoundIds, {'r2'});
    });

    test('the round this visit is looking at still comes first', () {
      final chapter = thirtySixSnapshot(mine: 5, revealed: 3, unseen: {1});
      expect(
        thirtySixStepFor(chapter, const ThirtySixVisit(lookingAtRoundId: 'r5')),
        _step(ThirtySixStepKind.waiting, chapter.round('r5')),
      );
    });

    test('a completed chapter still shows its unseen reveals, then its '
        'completion', () {
      // The slower partner finishing closes the chapter: the faster one's
      // last reveals are still read on their own screens.
      final closed = thirtySixSnapshot(
        status: 'completed',
        mine: 12,
        revealed: 12,
        unseen: {11, 12},
      );
      expect(
        thirtySixStepFor(closed, _none),
        _step(ThirtySixStepKind.reveal, closed.round('r11')),
      );
      expect(
        thirtySixStepFor(closed, _none.read('r11').read('r12')),
        _step(ThirtySixStepKind.completion),
      );
    });

    test('a question on screen is kept when an earlier round reveals', () {
      // Writing the answer to 6 when the partner answers 4.
      final chapter = thirtySixSnapshot(mine: 5, revealed: 4, unseen: {4});
      expect(
        thirtySixStepFor(
          chapter,
          const ThirtySixVisit(begun: true, writingRoundId: 'r6'),
        ),
        _step(ThirtySixStepKind.question, chapter.round('r6')),
      );
      // The control: opened afresh, the reveal comes first.
      expect(
        thirtySixStepFor(chapter, const ThirtySixVisit(begun: true)),
        _step(ThirtySixStepKind.reveal, chapter.round('r4')),
      );
    });

    test('fromRows takes the seen rounds: a revealed round not in them is '
        'unseen', () {
      final snapshot = ThirtySixChapterSnapshot.fromRows(
        session: {'id': 's1', 'chapter': 1, 'status': 'active'},
        rounds: [
          for (var n = 1; n <= 3; n++)
            {
              'id': 'r$n',
              'round_number': n,
              'question_text_snapshot': 'Q$n',
              'both_answered': n <= 2,
            },
        ],
        answers: const [],
        viewerId: 'me',
        seenRoundIds: const {'r1'},
      );
      expect(snapshot.round('r1')!.revealUnseen, isFalse);
      expect(snapshot.round('r2')!.revealUnseen, isTrue);
      // Not revealed: nothing to see yet.
      expect(snapshot.round('r3')!.revealUnseen, isFalse);
      // Unknown (the read failed): nothing replays.
      final unknown = ThirtySixChapterSnapshot.fromRows(
        session: {'id': 's1', 'chapter': 1, 'status': 'active'},
        rounds: [
          {
            'id': 'r1',
            'round_number': 1,
            'question_text_snapshot': 'Q1',
            'both_answered': true,
          },
        ],
        answers: const [],
        viewerId: 'me',
      );
      expect(unknown.round('r1')!.revealUnseen, isFalse);
    });
  });

  test('all answered and the partner behind is the wait, not a dead end', () {
    final snapshot = thirtySixSnapshot(mine: 12, revealed: 7);
    expect(snapshot.openRound, isNull);
    expect(snapshot.waitingRound?.id, 'r8');
    expect(
      thirtySixStepFor(snapshot, _none),
      _step(ThirtySixStepKind.waiting, snapshot.round('r8')),
    );
    // Partner on nothing at all: the first round.
    final none = thirtySixSnapshot(mine: 12);
    expect(
      thirtySixStepFor(none, const ThirtySixVisit(begun: true)),
      _step(ThirtySixStepKind.waiting, none.round('r1')),
    );
  });

  test('a chapter with no rounds is not found', () {
    for (final status in ['invited', 'active', 'completed']) {
      final empty = thirtySixSnapshot(status: status, rounds: const []);
      expect(empty.allRevealed, isFalse, reason: status);
      expect(
        thirtySixStepFor(empty, const ThirtySixVisit(begun: true)),
        _step(ThirtySixStepKind.notFound),
        reason: status,
      );
    }
  });

  test('the landing state, row by row', () {
    void row(
      GameLandingState state,
      GameLandingStatus status, {
      String? sessionId,
      String? caption,
    }) {
      expect(state.status, status);
      expect(state.sessionId, sessionId);
      expect(state.captionFor(en), caption);
    }

    // No journey in progress; the last one completed: finished.
    row(
      thirtySixLandingState(
        ThirtySixStanding(lastJourney: thirtySixJourney(status: 'completed')),
      ),
      GameLandingStatus.finished,
    );
    // No journey in progress otherwise: fresh. None ever, or one given up.
    row(
      thirtySixLandingState(const ThirtySixStanding()),
      GameLandingStatus.fresh,
    );
    row(
      thirtySixLandingState(
        ThirtySixStanding(lastJourney: thirtySixJourney(status: 'abandoned')),
      ),
      GameLandingStatus.fresh,
    );

    // A journey in progress, no chapter in play: the next chapter.
    row(
      thirtySixLandingState(
        ThirtySixStanding(journey: thirtySixJourney(completed: 1)),
      ),
      GameLandingStatus.fresh,
      caption: 'Chapter 2 is next',
    );
    row(
      thirtySixLandingState(ThirtySixStanding(journey: thirtySixJourney())),
      GameLandingStatus.fresh,
      caption: 'Chapter 1 is next',
    );
    // All three chapters stamped and the journey not yet closed: nothing
    // next to name.
    row(
      thirtySixLandingState(
        ThirtySixStanding(journey: thirtySixJourney(completed: 3)),
      ),
      GameLandingStatus.fresh,
    );

    final journey = thirtySixJourney(completed: 1);

    // The chapter in play read as ended (it changed between the chapter
    // list and its own read): no chapter in play.
    for (final ended in ['completed', 'abandoned']) {
      final state = thirtySixLandingState(
        ThirtySixStanding(
          journey: journey,
          openSessionId: 's2',
          open: thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            status: ended,
            mine: 4,
          ),
        ),
      );
      expect(state.status, GameLandingStatus.fresh, reason: ended);
      expect(state.sessionId, isNull, reason: ended);
      expect(state.captionFor(en), 'Chapter 2 is next', reason: ended);
    }

    // A chapter in play whose read failed: your turn, its session.
    row(
      thirtySixLandingState(
        ThirtySixStanding(journey: journey, openSessionId: 's2'),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
    );

    ThirtySixStanding playing(ThirtySixChapterSnapshot open) =>
        ThirtySixStanding(journey: journey, openSessionId: 's2', open: open);

    // Invited, and the partner sent it.
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            status: 'invited',
            viewerStarted: false,
          ),
        ),
      ),
      GameLandingStatus.invited,
      sessionId: 's2',
      caption: 'Chapter 2 · 12 questions',
    );

    // The viewer has a question to answer: zero answered, then ahead of
    // the partner, then eleven.
    row(
      thirtySixLandingState(
        playing(thirtySixSnapshot(sessionId: 's2', chapter: 2)),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
      caption: 'Chapter 2 · Question 1 of 12',
    );
    row(
      thirtySixLandingState(
        playing(thirtySixSnapshot(sessionId: 's2', chapter: 2, mine: 5)),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
      caption: 'Chapter 2 · Question 6 of 12',
    );
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            mine: 11,
            revealed: 11,
          ),
        ),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
      caption: 'Chapter 2 · Question 12 of 12',
    );

    // Answer ahead: answers waiting to be read come before the next
    // question, and before a wait.
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            mine: 6,
            revealed: 4,
            unseen: {3, 4},
          ),
        ),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
      caption: 'Chapter 2 · 2 answers to read',
    );
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            mine: 12,
            revealed: 9,
            unseen: {9},
          ),
        ),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
      caption: 'Chapter 2 · 1 answer to read',
    );

    // The viewer has answered all; some are not yet revealed.
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(sessionId: 's2', chapter: 2, mine: 12, revealed: 9),
        ),
      ),
      GameLandingStatus.waiting,
      sessionId: 's2',
      caption: 'Chapter 2 · All 12 answered',
    );

    // Every question revealed.
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            mine: 12,
            revealed: 12,
          ),
        ),
      ),
      GameLandingStatus.yourTurn,
      sessionId: 's2',
      caption: 'Chapter 2 · Ready to finish',
    );

    // No rounds, and the partner sent it: the invitation, with no count of
    // questions it may not have.
    row(
      thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            status: 'invited',
            viewerStarted: false,
            rounds: const [],
          ),
        ),
      ),
      GameLandingStatus.invited,
      sessionId: 's2',
      caption: 'Chapter 2',
    );

    // No rounds, not sent by the partner: your turn, no caption.
    for (final status in ['invited', 'active']) {
      final state = thirtySixLandingState(
        playing(
          thirtySixSnapshot(
            sessionId: 's2',
            chapter: 2,
            status: status,
            rounds: const [],
          ),
        ),
      );
      expect(state.status, GameLandingStatus.yourTurn, reason: status);
      expect(state.sessionId, 's2', reason: status);
      expect(state.captionFor(en), isNull, reason: status);
    }
  });

  test('an inviter with a question to answer is your turn, not waiting', () {
    final state = thirtySixLandingState(
      ThirtySixStanding(
        journey: thirtySixJourney(),
        openSessionId: 's1',
        open: thirtySixSnapshot(status: 'invited', viewerStarted: true),
      ),
      partnerName: 'Ama',
    );
    expect(state.status, GameLandingStatus.yourTurn);
    expect(state.captionFor(en), 'Chapter 1 · Question 1 of 12');

    // Control: the same chapter sent by the partner is the invitation.
    final invited = thirtySixLandingState(
      ThirtySixStanding(
        journey: thirtySixJourney(),
        openSessionId: 's1',
        open: thirtySixSnapshot(status: 'invited', viewerStarted: false),
      ),
    );
    expect(invited.status, GameLandingStatus.invited);

    // An inviter who has answered all twelve before the partner joined
    // waits.
    final waiting = thirtySixLandingState(
      ThirtySixStanding(
        journey: thirtySixJourney(),
        openSessionId: 's1',
        open: thirtySixSnapshot(status: 'invited', mine: 12),
      ),
    );
    expect(waiting.status, GameLandingStatus.waiting);
  });

  test('an unknown partner is not named', () {
    final standing = ThirtySixStanding(
      journey: thirtySixJourney(),
      openSessionId: 's1',
      open: thirtySixSnapshot(mine: 12),
    );
    expect(
      thirtySixLandingState(standing, partnerName: 'Ama').partnerName,
      'Ama',
    );
    for (final unknown in <String?>['Partner', ' Partner ', '', '  ', null]) {
      final state = thirtySixLandingState(standing, partnerName: unknown);
      expect(state.status, GameLandingStatus.waiting, reason: '$unknown');
      expect(state.partnerName, isNull, reason: '$unknown');
      // The button falls back to "your partner", never "Partner".
      expect(landingAction(state, en).label, 'Waiting for your partner');
    }
  });
}
