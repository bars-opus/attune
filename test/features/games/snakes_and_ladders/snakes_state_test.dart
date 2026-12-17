import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/snakes_fakes.dart';
import '../support/en.dart';

/// A non-breaking space, as the plan's words tables write `~`.
const String nb = '\u00A0';

SnakesTurn turn({
  int round = 1,
  String player = snakesMe,
  int die = 3,
  int from = 0,
  int? rolledTo,
  int? movedTo,
  SnakesMovement movement = SnakesMovement.normal,
  bool bounced = false,
}) => SnakesTurn(
  roundNumber: round,
  playerId: player,
  dieRoll: die,
  movedFrom: from,
  rolledTo: rolledTo ?? from + die,
  movedTo: movedTo ?? rolledTo ?? from + die,
  movement: movement,
  didBounce: bounced,
);

SnakesRollReply reply(
  SnakesTurn turn, {
  bool existing = false,
  int positionA = 0,
  int positionB = 0,
  String? currentTurn = snakesPartner,
  String? winner,
}) => SnakesRollReply(
  turn: turn,
  existing: existing,
  positionA: positionA,
  positionB: positionB,
  currentTurnUserId: currentTurn,
  winnerUserId: winner,
);

void main() {
  group('the step', () {
    test('the step, from the payload and the account it was read for', () {
      SnakesStepKind step(SnakesFacts facts, [String viewer = snakesMe]) =>
          snakesStepFor(snakesReading(facts, viewer: viewer));

      // 1: no session; a viewer who is neither user.
      expect(
        snakesStepFor(const SnakesReading(session: null, viewerId: snakesMe)),
        SnakesStepKind.notFound,
      );
      expect(step(const SnakesFacts(), 'stranger'), SnakesStepKind.notFound);
      expect(step(const SnakesFacts(), ''), SnakesStepKind.notFound);
      // 2, 3.
      expect(
        step(const SnakesFacts.invited(from: snakesMe)),
        SnakesStepKind.invitationSent,
      );
      expect(step(const SnakesFacts.invited()), SnakesStepKind.invitation);
      // 4, 5.
      expect(
        step(const SnakesFacts(status: 'abandoned', currentTurn: null)),
        SnakesStepKind.endedUnplayed,
      );
      final partWay = const SnakesFacts().after([3, 4]);
      expect(
        step(partWay.copyWith(status: 'abandoned', currentTurn: null)),
        SnakesStepKind.ended,
      );
      // 6, 7.
      expect(
        step(const SnakesFacts(positionB: 97).after([3])),
        SnakesStepKind.result,
      );
      expect(step(const SnakesFacts()), SnakesStepKind.play);
      expect(step(partWay), SnakesStepKind.play);
      // 8: anything else.
      expect(
        step(const SnakesFacts().copyWith(status: 'paused')),
        SnakesStepKind.notFound,
      );
      // The enum's order.
      expect(SnakesStepKind.values, [
        SnakesStepKind.notFound,
        SnakesStepKind.invitationSent,
        SnakesStepKind.invitation,
        SnakesStepKind.endedUnplayed,
        SnakesStepKind.ended,
        SnakesStepKind.play,
        SnakesStepKind.result,
      ]);
    });

    test(
      'who sent the invitation is decided by the account the read was made for',
      () {
        const facts = SnakesFacts.invited(from: 'a', userA: 'a', userB: 'b');
        expect(
          snakesStepFor(snakesReading(facts, viewer: 'a')),
          SnakesStepKind.invitationSent,
        );
        expect(
          snakesStepFor(snakesReading(facts, viewer: 'b')),
          SnakesStepKind.invitation,
        );
        // The same payload: nothing in it says who asked.
        expect(snakesPayload(facts), snakesPayload(facts));
      },
    );

    test(
      'ended with no roll made is ended before it was played; ended part-way is ended',
      () {
        SnakesStepKind ended(SnakesFacts facts) => snakesStepFor(
          snakesReading(facts.copyWith(status: 'abandoned', currentTurn: null)),
        );
        // Declined, cancelled, lapsed before a roll, left before a roll.
        expect(
          ended(const SnakesFacts.invited()),
          SnakesStepKind.endedUnplayed,
        );
        expect(ended(const SnakesFacts()), SnakesStepKind.endedUnplayed);
        // Left or lapsed after one roll, or many.
        expect(ended(const SnakesFacts().after([3])), SnakesStepKind.ended);
        expect(
          ended(const SnakesFacts().after([3, 4, 5, 6])),
          SnakesStepKind.ended,
        );
        // Control: completed is the result.
        expect(
          snakesStepFor(
            snakesReading(const SnakesFacts(positionB: 97).after([3])),
          ),
          SnakesStepKind.result,
        );
      },
    );

    test(
      'the last move is shown before the result only under a board that was open',
      () {
        expect(
          snakesStepToDraw(
            SnakesStepKind.result,
            boardOpen: true,
            endingShown: false,
          ),
          SnakesStepKind.play,
        );
        expect(SnakesStepKind.values, isNotEmpty);
        for (final step in SnakesStepKind.values) {
          for (final open in [false, true]) {
            for (final shown in [false, true]) {
              if (step == SnakesStepKind.result && open && !shown) continue;
              expect(
                snakesStepToDraw(step, boardOpen: open, endingShown: shown),
                step,
                reason: '$step open $open shown $shown',
              );
            }
          }
        }
      },
    );
  });

  group('whose side', () {
    test('whose token is whose, from user_a and user_b', () {
      // The viewer is user_b by default: user_a is the partner.
      final session = snakesSession(
        const SnakesFacts(positionA: 51, positionB: 34),
      );
      expect(session.userA, snakesPartner);
      expect(snakesPositions(session, snakesMe), (mine: 34, theirs: 51));
      expect(snakesPositions(session, snakesPartner), (mine: 51, theirs: 34));
      expect(snakesPartnerId(session, snakesMe), snakesPartner);
      expect(snakesPartnerId(session, snakesPartner), snakesMe);
      expect(snakesIsMember(session, snakesMe), isTrue);
      expect(snakesIsMember(session, snakesPartner), isTrue);
      expect(snakesIsMember(session, 'stranger'), isFalse);
      expect(snakesIsMember(session, ''), isFalse);
      // Only for a member.
      expect(() => snakesPositions(session, 'stranger'), throwsAssertionError);
      expect(() => snakesPartnerId(session, 'stranger'), throwsAssertionError);
    });

    test('the die is mine on my turn, and on a turn nobody holds', () {
      bool can(SnakesFacts facts, [String viewer = snakesMe]) =>
          snakesCanRoll(snakesReading(facts, viewer: viewer));
      expect(can(const SnakesFacts()), isTrue);
      expect(can(const SnakesFacts(), snakesPartner), isFalse);
      expect(can(const SnakesFacts(currentTurn: null)), isTrue);
      expect(can(const SnakesFacts(currentTurn: null), snakesPartner), isTrue);
      // And not when invited, completed, abandoned, or not a member.
      expect(can(const SnakesFacts.invited()), isFalse);
      expect(can(const SnakesFacts.invited(from: snakesMe)), isFalse);
      expect(can(const SnakesFacts(positionB: 97).after([3])), isFalse);
      expect(
        can(const SnakesFacts(positionB: 97).after([3]), snakesPartner),
        isFalse,
      );
      expect(
        can(const SnakesFacts(status: 'abandoned', currentTurn: null)),
        isFalse,
      );
      expect(can(const SnakesFacts(), 'stranger'), isFalse);
      expect(
        snakesCanRoll(const SnakesReading(session: null, viewerId: snakesMe)),
        isFalse,
      );
      // Who has just rolled is not told it is their roll.
      final rolled = const SnakesFacts().after([3]);
      expect(can(rolled), isFalse);
      expect(can(rolled, snakesPartner), isTrue);
    });

    test('the exact roll needed', () {
      expect(snakesExactNeeded(0), isNull);
      expect(snakesExactNeeded(93), isNull);
      expect(snakesExactNeeded(94), 6);
      expect(snakesExactNeeded(97), 3);
      expect(snakesExactNeeded(99), 1);
      expect(snakesExactNeeded(100), isNull);
    });

    test('the newest roll is the last: the server sends them oldest first', () {
      final session = snakesSession(const SnakesFacts().after([3, 4, 5]));
      expect(snakesNewestRoll(session)!.roundNumber, 3);
      expect(snakesNewestRoll(snakesSession()), isNull);
    });
  });

  group('the newest roll', () {
    test('what to do about the newest roll', () {
      // Round 1 mine, round 2 the partner's.
      final both = snakesReading(const SnakesFacts().after([3, 4]));
      final mineLast = snakesReading(const SnakesFacts().after([3]));
      SnakesShow show(
        SnakesReading reading, {
        int seen = 0,
        bool opening = false,
        int watched = 0,
      }) => snakesShowFor(
        reading,
        seenThrough: seen,
        opening: opening,
        watchedThrough: watched,
      );

      // 1: no rolls; or the newest not above seenThrough.
      expect(show(snakesReading(const SnakesFacts())), SnakesShow.nothing);
      expect(
        show(snakesReading(const SnakesFacts()), opening: true),
        SnakesShow.nothing,
      );
      expect(show(both, seen: 2), SnakesShow.nothing);
      expect(show(both, seen: 3, opening: true), SnakesShow.nothing);
      // 2: not opening -- anyone's, mine too.
      expect(show(both, seen: 1), SnakesShow.play);
      expect(show(mineLast), SnakesShow.play);
      // 3: opening, mine.
      expect(show(mineLast, opening: true), SnakesShow.jump);
      // 4: opening, the partner's, already watched.
      expect(show(both, opening: true, watched: 2), SnakesShow.jump);
      // 5: opening, the partner's, not yet watched.
      expect(show(both, opening: true, watched: 1), SnakesShow.play);
      expect(show(both, opening: true), SnakesShow.play);
      // The same game read on the partner's phone: round 2 is theirs.
      final theirs = snakesReading(
        const SnakesFacts().after([3, 4]),
        viewer: snakesPartner,
      );
      expect(show(theirs, opening: true), SnakesShow.jump);
    });

    test('the tokens rest where they were before the rolls not yet shown', () {
      // Round 1: b (me) 0 -> 5; round 2: a (the partner) 0 -> 2 -> 38.
      final facts = const SnakesFacts().after([5, 2]);
      expect(facts.rolls.map((roll) => (roll.player, roll.movedTo)), [
        (snakesMe, 5),
        (snakesPartner, 38),
      ]);
      final mine = snakesReading(facts);
      expect(snakesShownPositions(mine, shownThrough: 2), (
        mine: 5,
        theirs: 38,
      ));
      expect(snakesShownPositions(mine, shownThrough: 1), (mine: 5, theirs: 0));
      expect(snakesShownPositions(mine, shownThrough: 0), (mine: 0, theirs: 0));
      final theirs = snakesReading(facts, viewer: snakesPartner);
      expect(snakesShownPositions(theirs, shownThrough: 1), (
        mine: 0,
        theirs: 5,
      ));
    });
  });

  group('the fold', () {
    test('a reply the read already knows has nothing to add', () {
      final current = snakesSession(const SnakesFacts().after([3, 4]));
      // The same round, and a later one.
      expect(snakesReplyIsKnown(current, reply(turn(round: 2))), isTrue);
      expect(snakesReplyIsKnown(current, reply(turn(round: 1))), isTrue);
      // A game no longer active.
      final over = snakesSession(
        const SnakesFacts().after([3, 4]).copyWith(status: 'abandoned'),
      );
      expect(snakesReplyIsKnown(over, reply(turn(round: 3))), isTrue);
      // Control: a newer reply.
      expect(snakesReplyIsKnown(current, reply(turn(round: 3))), isFalse);
      expect(
        snakesReplyIsKnown(snakesSession(), reply(turn(round: 1))),
        isFalse,
      );
    });

    test('a roll\'s reply folded into the last read', () async {
      // Each fold is checked against what the server then sends.
      final gateway = FakeSnakesGateway()..dice.addAll([3, 2]);
      final before = await gateway.getState('s1');
      final mine = await gateway.rollDie(sessionId: 's1', roundNumber: 1);
      final folded = snakesFold(before, mine);
      final server = await gateway.getState('s1');
      void sameAs(SnakesSession a, SnakesSession b) {
        expect(a.status, b.status);
        expect((a.positionA, a.positionB), (b.positionA, b.positionB));
        expect(a.currentRound, b.currentRound);
        expect(a.currentTurnUserId, b.currentTurnUserId);
        expect(a.winnerUserId, b.winnerUserId);
        expect(a.turns.length, b.turns.length);
        expect(
          [for (final t in a.turns) (t.roundNumber, t.playerId, t.movedTo)],
          [for (final t in b.turns) (t.roundNumber, t.playerId, t.movedTo)],
        );
      }

      sameAs(folded, server);
      expect((folded.positionA, folded.positionB), (0, 3));
      expect(folded.currentTurnUserId, snakesPartner);
      expect(folded.currentRound, 2);
      expect(folded.turns.last.roundNumber, 1);
      expect(folded.status, 'active');
      // The board and the ids are the last read's.
      expect(folded.sessionId, before.sessionId);
      expect(folded.initiatorId, before.initiatorId);
      expect((folded.userA, folded.userB), (before.userA, before.userB));
      expect(folded.board, same(before.board));

      // A winning reply: completed, the winner, no turn, the round as it was.
      final near = FakeSnakesGateway(
        game: const SnakesFacts(positionB: 96, currentRound: 7),
      )..dice.add(4);
      final last = await near.getState('s1');
      final home = await near.rollDie(sessionId: 's1', roundNumber: 7);
      final won = snakesFold(last, home);
      sameAs(won, await near.getState('s1'));
      expect(won.status, 'completed');
      expect(won.winnerUserId, snakesMe);
      expect(won.currentTurnUserId, isNull);
      expect(won.currentRound, 7);

      // Turns kept to twenty: the oldest drops.
      final long = snakesSession(const SnakesFacts().after(List.filled(23, 1)));
      expect(long.turns, hasLength(20));
      final next = snakesFold(
        long,
        reply(
          turn(round: 24, player: snakesPartner, from: 26, die: 1),
          positionA: 27,
          positionB: 27,
          currentTurn: snakesMe,
        ),
      );
      expect(next.turns, hasLength(20));
      expect(next.turns.first.roundNumber, 5);
      expect(next.turns.last.roundNumber, 24);

      // Only for a new reply the read does not know.
      expect(
        () => snakesFold(before, reply(turn(), existing: true)),
        throwsAssertionError,
      );
      expect(
        () => snakesFold(server, reply(turn(round: 1))),
        throwsAssertionError,
      );
    });

    test('a reply behind the read would walk the game backwards', () {
      final two = snakesSession(const SnakesFacts().after([3, 4]));
      final one = snakesSession(const SnakesFacts().after([3]));
      final three = snakesSession(const SnakesFacts().after([3, 4, 5]));
      final ended = snakesSession(
        const SnakesFacts().after([3, 4]).copyWith(status: 'abandoned'),
      );
      // Behind: an older newest roll; an ended game shown open; a game in
      // play shown as an invitation.
      expect(snakesReplyIsBehind(two, one), isTrue);
      expect(snakesReplyIsBehind(two, snakesSession()), isTrue);
      expect(snakesReplyIsBehind(ended, two), isTrue);
      expect(
        snakesReplyIsBehind(
          snakesSession(),
          snakesSession(const SnakesFacts.invited()),
        ),
        isTrue,
      );
      // Not behind: the same, or later.
      expect(snakesReplyIsBehind(two, two), isFalse);
      expect(snakesReplyIsBehind(two, three), isFalse);
      expect(snakesReplyIsBehind(two, ended), isFalse);
      expect(
        snakesReplyIsBehind(
          snakesSession(const SnakesFacts.invited()),
          snakesSession(),
        ),
        isFalse,
      );
    });

    test('a refusal that is news', () {
      // Every code snakes_error knows (rpcs:20-30), and one it does not.
      const answers = {
        'UNAUTHORIZED': false,
        'FORBIDDEN': true,
        'NOT_FOUND': true,
        'NOT_YOUR_TURN': true,
        'GAME_OVER': true,
        'SESSION_EXPIRED': true,
        'RATE_LIMITED': false,
        'INVALID_INPUT': true,
        'UNKNOWN': false,
        'lifecycle:not_active': false,
      };
      expect(answers, isNotEmpty);
      answers.forEach((code, news) {
        expect(snakesRefusalIsNews(code), news, reason: code);
      });
    });
  });

  group('the landing state', () {
    SnakesStanding standing(SnakesFacts? open, {String viewer = snakesMe}) =>
        SnakesStanding(
          relationshipId: snakesRelationship,
          partnerId: viewer == snakesMe ? snakesPartner : snakesMe,
          open: open == null ? null : snakesReading(open, viewer: viewer),
        );

    test('the landing state', () {
      // No couple.
      final none = snakesLandingState(const SnakesStanding());
      expect(none.status, GameLandingStatus.fresh);
      expect(none.sessionId, isNull);
      // No open game and no finished one.
      expect(
        snakesLandingState(standing(null)).status,
        GameLandingStatus.fresh,
      );
      // invited.
      final invited = snakesLandingState(
        standing(const SnakesFacts.invited()),
        partnerName: 'Ama',
      );
      expect(invited.status, GameLandingStatus.invited);
      expect(invited.sessionId, 's1');
      expect(invited.captionFor(en), 'Ama started a game');
      expect(invited.partnerName, 'Ama');
      // waiting, invitationSent.
      final sent = snakesLandingState(
        standing(const SnakesFacts.invited(from: snakesMe)),
        partnerName: 'Ama',
      );
      expect(sent.status, GameLandingStatus.waiting);
      expect(sent.captionFor(en), 'Invitation sent');
      // yourTurn, no rolls.
      final first = snakesLandingState(standing(const SnakesFacts()));
      expect(first.status, GameLandingStatus.yourTurn);
      expect(first.captionFor(en), 'No rolls yet');
      expect(first.sessionId, 's1');
      // yourTurn with positions; waiting with positions.
      final played = const SnakesFacts(
        positionA: 51,
        positionB: 34,
        currentRound: 9,
      ).copyWith(
        rolls: [
          const SnakesFactRoll(
            round: 8,
            player: snakesPartner,
            die: 2,
            from: 49,
            rolledTo: 51,
            movedTo: 51,
            kind: 'normal',
          ),
        ],
      );
      final mineNow = snakesLandingState(standing(played), partnerName: 'Ama');
      expect(mineNow.status, GameLandingStatus.yourTurn);
      expect(mineNow.captionFor(en), 'You 34 · Ama 51');
      final theirsNow = snakesLandingState(
        standing(played.copyWith(currentTurn: snakesPartner)),
        partnerName: 'Ama',
      );
      expect(theirsNow.status, GameLandingStatus.waiting);
      expect(theirsNow.captionFor(en), 'You 34 · Ama 51');
      // finished.
      final finished = snakesLandingState(
        const SnakesStanding(
          relationshipId: snakesRelationship,
          partnerId: snakesPartner,
          lastFinishedId: 'f1',
        ),
      );
      expect(finished.status, GameLandingStatus.finished);
      expect(finished.sessionId, 'f1');
      expect(finished.captionFor(en), isNull);
      // An open game is preferred to a finished one.
      expect(
        snakesLandingState(
          SnakesStanding(
            relationshipId: snakesRelationship,
            partnerId: snakesPartner,
            open: snakesReading(const SnakesFacts()),
            lastFinishedId: 'f1',
          ),
        ).sessionId,
        's1',
      );
    });

    test('an open game that reads over is no open game', () {
      for (final over in [
        const SnakesFacts(status: 'abandoned', currentTurn: null),
        const SnakesFacts().after([3, 4]).copyWith(status: 'abandoned'),
        const SnakesFacts(positionB: 97).after([3]),
      ]) {
        final alone = snakesLandingState(standing(over));
        expect(alone.status, GameLandingStatus.fresh);
        expect(alone.sessionId, isNull);
        final withPast = snakesLandingState(
          SnakesStanding(
            relationshipId: snakesRelationship,
            partnerId: snakesPartner,
            open: snakesReading(over),
            lastFinishedId: 'f1',
          ),
        );
        expect(withPast.status, GameLandingStatus.finished);
        expect(withPast.sessionId, 'f1');
      }
      // A reading made for an account that is not in the game: none.
      expect(
        snakesLandingState(
          standing(const SnakesFacts(), viewer: 'stranger'),
        ).status,
        GameLandingStatus.fresh,
      );
    });
  });

  group('the words', () {
    test('every sentence, word for word', () {
      expect(SnakesStrings.tagline(en), 'No questions, just a die');
      expect(SnakesStrings.howToPlay(en), [
        'Take turns rolling one die. Your token moves that many squares.',
        'Land at the foot of a ladder and you climb to its top.',
        'Land on a snake\'s head and you slide down to its tail.',
        'You need the exact number to land on 100. Roll more and your token '
            'turns back from 100.',
        'The game ends when one of you reaches 100.',
        'There is no clock. Roll whenever you like.',
      ]);
      expect(SnakesStrings.coach(en), [
        'Pull the die down and let go to roll. The further you pull, the '
            'more it tumbles.',
        'A ladder carries you up. A snake carries you down.',
        'Land exactly on 100 to finish.',
      ]);
      expect(
        SnakesStrings.sampleLabel(en),
        'A small board with a ladder, a snake and two tokens.',
      );
      // The landing page.
      expect(SnakesStrings.captionInvited(en, 'Ama'), 'Ama started a game');
      expect(SnakesStrings.captionInvitationSent(en), 'Invitation sent');
      expect(SnakesStrings.captionNoRolls(en), 'No rolls yet');
      expect(SnakesStrings.captionPositions(en, 34, 51, 'Ama'), 'You 34 · Ama 51');
      expect(SnakesStrings.seeLastGame(en), 'See the last game');
      expect(SnakesStrings.pastGames(en), 'Past games');
      expect(
        SnakesStrings.tooManyGames(en),
        'That is enough new games for now. Try again in a little${nb}while.',
      );
      expect(SnakesStrings.pastGamesEmpty(en), 'No finished games yet.');
      expect(SnakesStrings.pastGamesFailed(en), 'Past games could not be loaded.');
      expect(
        SnakesStrings.pastGameLabel(en, '28 Nov - 12:00'),
        'Game of 28 Nov - 12:00',
      );
      // The invitation.
      expect(SnakesStrings.invitationTitle(en, 'Ama'), 'Ama started a${nb}game');
      expect(
        SnakesStrings.invitationBody(en),
        'Take turns rolling one die up a board of ladders and snakes. You '
        'have the opening roll. There is no${nb}clock.',
      );
      expect(SnakesStrings.join(en), 'Join the game');
      expect(SnakesStrings.notNow(en), 'Not now');
      expect(SnakesStrings.joinFailed(en), 'You could not join. Try${nb}again.');
      expect(SnakesStrings.sentTitle(en, 'Ama'), 'Waiting for Ama to${nb}join');
      expect(
        SnakesStrings.sentBody(en, 'Ama'),
        'The invitation is in your chat. Ama has the opening roll '
        'after${nb}joining.',
      );
      expect(SnakesStrings.cancelInvitation(en), 'Cancel invitation');
      // The board.
      expect(SnakesStrings.readoutYou(en, 34), 'You: 34');
      expect(SnakesStrings.readoutYou(en, 0), 'You: start');
      expect(SnakesStrings.readoutPartner(en, 'Ama', 51), 'Ama: 51');
      expect(SnakesStrings.readoutPartner(en, 'Ama', 0), 'Ama: start');
      expect(SnakesStrings.noRollsYet(en), 'Nobody has rolled${nb}yet.');
      expect(SnakesStrings.yourRoll(en), 'Your${nb}roll');
      expect(
        SnakesStrings.yourRollExact(en, 3),
        'Your roll. Exactly 3 reaches${nb}100.',
      );
      expect(SnakesStrings.partnersRoll(en, 'Ama'), 'Ama\'s${nb}roll');
      expect(
        SnakesStrings.rollFailed(en),
        'The roll did not go through. Pull the die${nb}again.',
      );
      expect(
        SnakesStrings.notSetUp(en),
        'This game could not be set up. End it, then start a new${nb}one.',
      );
      expect(SnakesStrings.endThisGame(en), 'End this game');
      expect(SnakesStrings.leaveTitle(en), 'End this game?');
      expect(
        SnakesStrings.leaveBody(en, 'Ama'),
        'It ends for you and Ama. Nobody reaches${nb}100.',
      );
      expect(SnakesStrings.keepPlaying(en), 'Keep playing');
      expect(SnakesStrings.endGame(en), 'End game');
      // The ending.
      expect(SnakesStrings.headlineMine(en), 'You reached${nb}100');
      expect(SnakesStrings.headlineTheirs(en, 'Ama'), 'Ama reached${nb}100');
      expect(SnakesStrings.headlineOver(en), 'The game is${nb}over');
      expect(SnakesStrings.resultWord(en), 'HOME');
      expect(SnakesStrings.rollsLine(en, 31), 'The game took 31${nb}rolls.');
      expect(
        SnakesStrings.endedTitle(en),
        'This game ended before anyone reached${nb}100.',
      );
      expect(
        SnakesStrings.endedBody(en, 34, 51, 'Ama'),
        'You were on 34. Ama was on${nb}51.',
      );
      expect(
        SnakesStrings.endedBody(en, 0, 51, 'Ama'),
        'You were at the start. Ama was on${nb}51.',
      );
      expect(
        SnakesStrings.endedBody(en, 34, 0, 'Ama'),
        'You were on 34. Ama was at the${nb}start.',
      );
      expect(
        SnakesStrings.endedUnplayedTitle(en),
        'This game ended before it was${nb}played.',
      );
      expect(
        SnakesStrings.endedUnplayedBody(en),
        'Start a new one from Snakes and Ladders whenever you${nb}like.',
      );
      expect(SnakesStrings.notFoundTitle(en), 'This game could not be${nb}found.');
      // For a screen reader.
      expect(
        SnakesStrings.boardLabel(en, 34, 51, 'Ama'),
        'Board of 100 squares. You are on square 34. Ama is on square 51.',
      );
      expect(
        SnakesStrings.boardLabel(en, 0, 0, 'Ama'),
        'Board of 100 squares. You are at the start. Ama is at the start.',
      );
      expect(SnakesStrings.rollTheDie(en), 'Roll the die');
      expect(SnakesStrings.rolling(en), 'Rolling');
      expect(SnakesStrings.dieShows(en, 4), 'The die shows 4');
      expect(SnakesStrings.tokenYou(en), 'Your token');
      expect(SnakesStrings.tokenPartner(en, 'Ama'), 'Ama\'s token');
    });

    test('the partner\'s readout in two parts joins to readoutPartner '
        'exactly', () {
      for (final name in ['Ama', 'Bartholomew-James', null, '', 'Partner']) {
        for (final square in [0, 1, 34, 99, 100]) {
          expect(
            SnakesStrings.readoutPartnerName(en, name) +
                SnakesStrings.readoutPartnerSquare(en, square),
            SnakesStrings.readoutPartner(en, name, square),
            reason: '$name, $square',
          );
        }
      }
      expect(SnakesStrings.readoutPartnerName(en, 'Ama'), 'Ama');
      expect(SnakesStrings.readoutPartnerName(en, null), 'Your partner');
      expect(SnakesStrings.readoutPartnerSquare(en, 0), ': start');
      expect(SnakesStrings.readoutPartnerSquare(en, 51), ': 51');
    });

    test(
      'the captions and sentences name the partner, or say your partner',
      () {
        final named = {
          'captionInvited': SnakesStrings.captionInvited(en, 'Bartholomew-James'),
          'captionPositions': SnakesStrings.captionPositions(en, 
            1,
            2,
            'Bartholomew-James',
          ),
          'invitationTitle': SnakesStrings.invitationTitle(en, 'Bartholomew-James'),
          'sentTitle': SnakesStrings.sentTitle(en, 'Bartholomew-James'),
          'sentBody': SnakesStrings.sentBody(en, 'Bartholomew-James'),
          'readoutPartner': SnakesStrings.readoutPartner(en, 
            'Bartholomew-James',
            3,
          ),
          'partnersRoll': SnakesStrings.partnersRoll(en, 'Bartholomew-James'),
          'leaveBody': SnakesStrings.leaveBody(en, 'Bartholomew-James'),
          'headlineTheirs': SnakesStrings.headlineTheirs(en, 'Bartholomew-James'),
          'endedBody': SnakesStrings.endedBody(en, 1, 2, 'Bartholomew-James'),
          'boardLabel': SnakesStrings.boardLabel(en, 1, 2, 'Bartholomew-James'),
          'tokenPartner': SnakesStrings.tokenPartner(en, 'Bartholomew-James'),
        };
        expect(named, isNotEmpty);
        named.forEach((name, text) {
          expect(text, contains('Bartholomew-James'), reason: name);
        });

        // Unknown: "your partner", "Your partner" at the start of a sentence;
        // the repositories' 'Partner' placeholder is unknown too.
        for (final unknown in [null, '', 'Partner']) {
          expect(
            SnakesStrings.captionInvited(en, unknown),
            'Your partner started a game',
          );
          expect(
            SnakesStrings.captionPositions(en, 1, 2, unknown),
            'You 1 · Your partner 2',
          );
          expect(
            SnakesStrings.invitationTitle(en, unknown),
            'Your partner started a${nb}game',
          );
          expect(
            SnakesStrings.sentTitle(en, unknown),
            'Waiting for your partner to${nb}join',
          );
          expect(
            SnakesStrings.sentBody(en, unknown),
            'The invitation is in your chat. Your partner has the opening roll '
            'after${nb}joining.',
          );
          expect(SnakesStrings.readoutPartner(en, unknown, 3), 'Your partner: 3');
          expect(
            SnakesStrings.partnersRoll(en, unknown),
            'Your partner\'s${nb}roll',
          );
          expect(
            SnakesStrings.leaveBody(en, unknown),
            'It ends for you and your partner. Nobody reaches${nb}100.',
          );
          expect(
            SnakesStrings.headlineTheirs(en, unknown),
            'Your partner reached${nb}100',
          );
          expect(
            SnakesStrings.endedBody(en, 1, 2, unknown),
            'You were on 1. Your partner was on${nb}2.',
          );
          expect(
            SnakesStrings.boardLabel(en, 1, 2, unknown),
            'Board of 100 squares. You are on square 1. Your partner is on '
            'square 2.',
          );
          expect(SnakesStrings.tokenPartner(en, unknown), 'Your partner\'s token');
          expect(
            snakesMoveSentence(en, turn(player: snakesPartner),
              mine: false,
              partnerName: unknown,
            ),
            'Your partner rolled 3 and moved to${nb}3.',
          );
          final caption =
              snakesLandingState(
                SnakesStanding(
                  relationshipId: snakesRelationship,
                  partnerId: snakesPartner,
                  open: snakesReading(const SnakesFacts.invited()),
                ),
                partnerName: unknown,
              ).captionFor(en);
          expect(caption, 'Your partner started a game');
        }
      },
    );

    test('the headline', () {
      final mine = snakesReading(const SnakesFacts(positionB: 97).after([3]));
      expect(snakesHeadline(en, mine, partnerName: 'Ama'), 'You reached${nb}100');
      // The same game on the partner's phone.
      final onTheirs = snakesReading(
        const SnakesFacts(positionB: 97).after([3]),
        viewer: snakesPartner,
      );
      expect(
        snakesHeadline(en, onTheirs, partnerName: 'Kofi'),
        'Kofi reached${nb}100',
      );
      // The partner's win, named and unknown.
      final theirs = snakesReading(
        const SnakesFacts(positionA: 98, currentTurn: snakesPartner).after([2]),
      );
      expect(theirs.session!.winnerUserId, snakesPartner);
      expect(snakesHeadline(en, theirs, partnerName: 'Ama'), 'Ama reached${nb}100');
      expect(snakesHeadline(en, theirs), 'Your partner reached${nb}100');
      // A winner who is neither: defensive.
      final odd = snakesReading(
        const SnakesFacts(
          status: 'completed',
          winner: 'someone',
          currentTurn: null,
        ),
      );
      expect(snakesHeadline(en, odd), 'The game is${nb}over');
      final nobody = snakesReading(
        const SnakesFacts(status: 'completed', currentTurn: null),
      );
      expect(snakesHeadline(en, nobody), 'The game is${nb}over');
      // Never for a game that is not over with a result: asserted.
      for (final notResult in [
        const SnakesFacts(),
        const SnakesFacts.invited(),
        const SnakesFacts(status: 'abandoned', currentTurn: null),
        const SnakesFacts().after([3, 4]).copyWith(status: 'abandoned'),
      ]) {
        expect(
          () => snakesHeadline(en, snakesReading(notResult)),
          throwsAssertionError,
          reason: notResult.status,
        );
      }
      expect(
        () => snakesHeadline(en, snakesReading(
            const SnakesFacts(positionB: 97).after([3]),
            viewer: 'x',
          ),
        ),
        throwsAssertionError,
      );
    });

    test('what a move did, in a sentence', () {
      final rows = <(SnakesTurn, String)>[
        (
          turn(from: 97, die: 3, rolledTo: 100, movedTo: 100),
          'rolled 3 and reached${nb}100.',
        ),
        (
          turn(
            from: 97,
            die: 5,
            rolledTo: 98,
            movedTo: 78,
            movement: SnakesMovement.snake,
            bounced: true,
          ),
          'rolled 5, turned back from 100 and slid down to${nb}78.',
        ),
        (
          // Not on board v1, but the server could send it from another.
          turn(
            from: 97,
            die: 6,
            rolledTo: 97,
            movedTo: 99,
            movement: SnakesMovement.ladder,
            bounced: true,
          ),
          'rolled 6, turned back from 100 and climbed to${nb}99.',
        ),
        (
          turn(
            from: 95,
            die: 6,
            rolledTo: 99,
            movedTo: 99,
            movement: SnakesMovement.bounce,
            bounced: true,
          ),
          'rolled 6, turned back from 100 and stopped on${nb}99.',
        ),
        (
          turn(
            die: 2,
            rolledTo: 2,
            movedTo: 38,
            movement: SnakesMovement.ladder,
          ),
          'rolled 2 and climbed to${nb}38.',
        ),
        (
          turn(
            from: 12,
            die: 4,
            rolledTo: 16,
            movedTo: 6,
            movement: SnakesMovement.snake,
          ),
          'rolled 4 and slid down to${nb}6.',
        ),
        (turn(die: 3), 'rolled 3 and moved to${nb}3.'),
      ];
      expect(rows, hasLength(7));
      for (final (move, rest) in rows) {
        expect(snakesMoveSentence(en, move, mine: true), 'You $rest');
        expect(
          snakesMoveSentence(en, move, mine: false, partnerName: 'Ama'),
          'Ama $rest',
        );
      }
    });

    test('what a move did, as the reading\'s viewer sees it', () {
      // Round 1 mine (b), round 2 the partner's (a).
      final facts = const SnakesFacts().after([3, 2]);
      final session = snakesSession(facts);
      final first = session.turns.first;
      final second = session.turns.last;
      final onMine = snakesReading(facts);
      final onTheirs = snakesReading(facts, viewer: snakesPartner);
      expect(
        snakesTurnSentence(en, onMine, first, partnerName: 'Ama'),
        'You rolled 3 and moved to\u00A03.',
      );
      expect(
        snakesTurnSentence(en, onMine, second, partnerName: 'Ama'),
        'Ama rolled 2 and climbed to\u00A038.',
      );
      expect(
        snakesTurnSentence(en, onTheirs, first, partnerName: 'Kofi'),
        'Kofi rolled 3 and moved to\u00A03.',
      );
      expect(
        snakesTurnSentence(en, onTheirs, second, partnerName: 'Kofi'),
        'You rolled 2 and climbed to\u00A038.',
      );
      expect(
        () => snakesTurnSentence(en, snakesReading(facts, viewer: 'x'), first),
        throwsAssertionError,
      );
    });

    test('no sentence ranks, or says first or both', () {
      final all = <String>[
        SnakesStrings.tagline(en),
        ...SnakesStrings.howToPlay(en),
        ...SnakesStrings.coach(en),
        SnakesStrings.sampleLabel(en),
        SnakesStrings.captionInvited(en, 'Ama'),
        SnakesStrings.captionInvitationSent(en),
        SnakesStrings.captionNoRolls(en),
        SnakesStrings.captionPositions(en, 1, 2, 'Ama'),
        SnakesStrings.seeLastGame(en),
        SnakesStrings.pastGames(en),
        SnakesStrings.tooManyGames(en),
        SnakesStrings.pastGamesEmpty(en),
        SnakesStrings.pastGamesFailed(en),
        SnakesStrings.pastGameLabel(en, '28 Nov'),
        SnakesStrings.invitationTitle(en, 'Ama'),
        SnakesStrings.invitationBody(en),
        SnakesStrings.join(en),
        SnakesStrings.notNow(en),
        SnakesStrings.joinFailed(en),
        SnakesStrings.sentTitle(en, 'Ama'),
        SnakesStrings.sentBody(en, 'Ama'),
        SnakesStrings.cancelInvitation(en),
        SnakesStrings.readoutYou(en, 0),
        SnakesStrings.readoutYou(en, 3),
        SnakesStrings.readoutPartner(en, 'Ama', 0),
        SnakesStrings.noRollsYet(en),
        SnakesStrings.yourRoll(en),
        SnakesStrings.yourRollExact(en, 2),
        SnakesStrings.partnersRoll(en, 'Ama'),
        SnakesStrings.rollFailed(en),
        SnakesStrings.notSetUp(en),
        SnakesStrings.endThisGame(en),
        SnakesStrings.leaveTitle(en),
        SnakesStrings.leaveBody(en, 'Ama'),
        SnakesStrings.keepPlaying(en),
        SnakesStrings.endGame(en),
        SnakesStrings.headlineMine(en),
        SnakesStrings.headlineTheirs(en, 'Ama'),
        SnakesStrings.headlineOver(en),
        SnakesStrings.resultWord(en),
        SnakesStrings.rollsLine(en, 9),
        SnakesStrings.endedTitle(en),
        SnakesStrings.endedBody(en, 0, 0, 'Ama'),
        SnakesStrings.endedBody(en, 4, 5, 'Ama'),
        SnakesStrings.endedUnplayedTitle(en),
        SnakesStrings.endedUnplayedBody(en),
        SnakesStrings.notFoundTitle(en),
        SnakesStrings.boardLabel(en, 0, 0, 'Ama'),
        SnakesStrings.boardLabel(en, 4, 5, 'Ama'),
        SnakesStrings.rollTheDie(en),
        SnakesStrings.rolling(en),
        SnakesStrings.dieShows(en, 6),
        SnakesStrings.tokenYou(en),
        SnakesStrings.tokenPartner(en, 'Ama'),
        for (final movement in SnakesMovement.values)
          for (final bounced in [false, true])
            for (final mine in [false, true])
              snakesMoveSentence(en, turn(movement: movement, bounced: bounced),
                mine: mine,
                partnerName: 'Ama',
              ),
        snakesMoveSentence(en, turn(from: 97, die: 3, rolledTo: 100, movedTo: 100),
          mine: true,
        ),
      ];
      expect(all, isNotEmpty);
      final ranks = RegExp(
        r'\b(won|lost|beat|win|winner|loser|first|both)\b',
        caseSensitive: false,
      );
      for (final text in all) {
        expect(ranks.hasMatch(text), isFalse, reason: text);
      }
    });

    test('a last short word never stands alone', () {
      // Every string the words tables mark with ~, by name.
      final marked = <String, String>{
        'tooManyGames': SnakesStrings.tooManyGames(en),
        'invitationTitle': SnakesStrings.invitationTitle(en, 'Ama'),
        'invitationBody': SnakesStrings.invitationBody(en),
        'joinFailed': SnakesStrings.joinFailed(en),
        'sentTitle': SnakesStrings.sentTitle(en, 'Ama'),
        'sentBody': SnakesStrings.sentBody(en, 'Ama'),
        'noRollsYet': SnakesStrings.noRollsYet(en),
        'yourRoll': SnakesStrings.yourRoll(en),
        'yourRollExact': SnakesStrings.yourRollExact(en, 4),
        'partnersRoll': SnakesStrings.partnersRoll(en, 'Ama'),
        'rollFailed': SnakesStrings.rollFailed(en),
        'notSetUp': SnakesStrings.notSetUp(en),
        'leaveBody': SnakesStrings.leaveBody(en, 'Ama'),
        'headlineMine': SnakesStrings.headlineMine(en),
        'headlineTheirs': SnakesStrings.headlineTheirs(en, 'Ama'),
        'headlineOver': SnakesStrings.headlineOver(en),
        'rollsLine': SnakesStrings.rollsLine(en, 12),
        'endedTitle': SnakesStrings.endedTitle(en),
        'endedBody': SnakesStrings.endedBody(en, 3, 4, 'Ama'),
        'endedBody at the start': SnakesStrings.endedBody(en, 3, 0, 'Ama'),
        'endedUnplayedTitle': SnakesStrings.endedUnplayedTitle(en),
        'endedUnplayedBody': SnakesStrings.endedUnplayedBody(en),
        'notFoundTitle': SnakesStrings.notFoundTitle(en),
        for (final movement in SnakesMovement.values)
          for (final bounced in [false, true])
            'move ${movement.name} bounced $bounced': snakesMoveSentence(en, turn(movement: movement, bounced: bounced),
              mine: true,
            ),
        'move to 100': snakesMoveSentence(en, turn(from: 97, die: 3, rolledTo: 100, movedTo: 100),
          mine: false,
        ),
      };
      expect(marked, isNotEmpty);
      final lastWordKept = RegExp('\u00A0[^\\s\u00A0]+\$');
      marked.forEach((name, text) {
        expect(lastWordKept.hasMatch(text), isTrue, reason: name);
        // One only: every other space is an ordinary one.
        expect('\u00A0'.allMatches(text), hasLength(1), reason: name);
      });
      // Control: one the tables do not mark has none.
      expect(SnakesStrings.captionInvited(en, 'Ama'), isNot(contains(nb)));
      expect(SnakesStrings.boardLabel(en, 1, 2, 'Ama'), isNot(contains(nb)));
    });
  });

  // Every state the server can send, built by the fake server's own
  // functions, read from both phones: the step, the side, the landing
  // state and the words are each what the plan's tables say.
  group('over what the server can send, from both phones', () {
    late FakeSnakesGateway server;

    setUp(() => server = FakeSnakesGateway(game: null));

    /// A new invitation from [who], an hour and more after the last one
    /// (the hourly limit), any game still open ended first by a decline:
    /// the server holds one open game per couple.
    Future<SnakesFacts> invitedBy(String who) async {
      server.now += const Duration(hours: 2);
      for (final open in server.games.values.where((g) => g.isOpen).toList()) {
        server.signedIn = open.userB;
        await server.declineSession(open.sessionId);
      }
      server.signedIn = who;
      final id = await server.createSession(
        relationshipId: snakesRelationship,
        idempotencyKey: 'k-${server.nextSessionId}',
      );
      return server.games[id]!;
    }

    Future<SnakesFacts> accepted(String inviter) async {
      final invite = await invitedBy(inviter);
      server.signedIn = inviter == snakesMe ? snakesPartner : snakesMe;
      await server.acceptSession(invite.sessionId);
      return server.games[invite.sessionId]!;
    }

    Future<SnakesFacts> rolledBy(SnakesFacts game, List<int> dice) async {
      for (final die in dice) {
        server.signedIn = server.games[game.sessionId]!.currentTurn;
        server.dice.add(die);
        server.now += const Duration(seconds: 2);
        await server.rollDie(
          sessionId: game.sessionId,
          roundNumber: server.games[game.sessionId]!.currentRound,
        );
      }
      return server.games[game.sessionId]!;
    }

    Future<SnakesFacts> declinedBy(SnakesFacts game, String who) async {
      server.signedIn = who;
      await server.declineSession(game.sessionId);
      return server.games[game.sessionId]!;
    }

    void ended(SnakesFacts game) {
      server.game = server.games[game.sessionId]!.copyWith(
        status: 'abandoned',
        currentTurn: null,
      );
    }

    /// Reads [id] from each phone through the fake.
    Future<Map<String, SnakesReading>> both(String id) async {
      final out = <String, SnakesReading>{};
      for (final viewer in [snakesMe, snakesPartner]) {
        server.signedIn = viewer;
        out[viewer] = SnakesReading(
          session: await server.getState(id),
          viewerId: viewer,
        );
      }
      return out;
    }

    /// Names each phone gives the other.
    String nameOn(String viewer) => viewer == snakesMe ? 'Ama' : 'Kofi';

    /// What every reading must hold, whatever the state.
    void invariants(SnakesReading reading, String label) {
      final session = reading.session!;
      final step = snakesStepFor(reading);
      final landing = snakesLandingState(
        SnakesStanding(
          relationshipId: snakesRelationship,
          partnerId: snakesPartnerId(session, reading.viewerId),
          open: reading,
        ),
        partnerName: nameOn(reading.viewerId),
      );
      final why = '$label for ${reading.viewerId}';
      if (session.status != 'active') {
        // An ended game (or one not begun) is never someone's turn: no die,
        // no "your roll" and no "waiting" on the landing page.
        expect(snakesCanRoll(reading), isFalse, reason: why);
      }
      if (session.status == 'abandoned' || session.status == 'completed') {
        expect(
          landing.status,
          isNot(anyOf(GameLandingStatus.yourTurn, GameLandingStatus.waiting)),
          reason: why,
        );
        expect(landing.sessionId, isNull, reason: why);
      }
      if (step == SnakesStepKind.ended ||
          step == SnakesStepKind.endedUnplayed) {
        // Never a loss, never a result.
        expect(
          () => snakesHeadline(en, reading),
          throwsAssertionError,
          reason: why,
        );
      }
      if (step == SnakesStepKind.play) {
        expect(
          landing.status,
          snakesCanRoll(reading)
              ? GameLandingStatus.yourTurn
              : GameLandingStatus.waiting,
          reason: why,
        );
      }
      // Who just rolled is not told it is their roll.
      final newest = snakesNewestRoll(session);
      if (newest != null &&
          newest.playerId == reading.viewerId &&
          session.status == 'active') {
        expect(snakesCanRoll(reading), isFalse, reason: why);
      }
    }

    Future<void> expectSteps(
      String label,
      String id, {
      required SnakesStepKind me,
      required SnakesStepKind partner,
      bool? meRolls,
      bool? partnerRolls,
      String? meCaption,
      String? partnerCaption,
    }) async {
      final readings = await both(id);
      expect(snakesStepFor(readings[snakesMe]!), me, reason: '$label, me');
      expect(
        snakesStepFor(readings[snakesPartner]!),
        partner,
        reason: '$label, partner',
      );
      if (meRolls != null) {
        expect(snakesCanRoll(readings[snakesMe]!), meRolls, reason: label);
      }
      if (partnerRolls != null) {
        expect(
          snakesCanRoll(readings[snakesPartner]!),
          partnerRolls,
          reason: label,
        );
      }
      for (final (viewer, caption) in [
        (snakesMe, meCaption),
        (snakesPartner, partnerCaption),
      ]) {
        if (caption == null) continue;
        final reading = readings[viewer]!;
        expect(
          snakesLandingState(
            SnakesStanding(
              relationshipId: snakesRelationship,
              partnerId: snakesPartnerId(reading.session!, viewer),
              open: reading,
            ),
            partnerName: nameOn(viewer),
          ).captionFor(en),
          caption,
          reason: '$label, $viewer',
        );
      }
      readings.forEach((_, reading) => invariants(reading, label));
    }

    test('invitations, and their endings', () async {
      for (final inviter in [snakesMe, snakesPartner]) {
        final other = inviter == snakesMe ? snakesPartner : snakesMe;
        final invite = await invitedBy(inviter);
        await expectSteps(
          'invited by $inviter',
          invite.sessionId,
          me:
              inviter == snakesMe
                  ? SnakesStepKind.invitationSent
                  : SnakesStepKind.invitation,
          partner:
              inviter == snakesMe
                  ? SnakesStepKind.invitation
                  : SnakesStepKind.invitationSent,
          meRolls: false,
          partnerRolls: false,
          meCaption:
              inviter == snakesMe ? 'Invitation sent' : 'Ama started a game',
          partnerCaption:
              inviter == snakesMe ? 'Kofi started a game' : 'Invitation sent',
        );
        // Cancelled by the inviter; declined by the invitee.
        for (final who in [inviter, other]) {
          final again = await invitedBy(inviter);
          await declinedBy(again, who);
          await expectSteps(
            'invited by $inviter, declined by $who',
            again.sessionId,
            me: SnakesStepKind.endedUnplayed,
            partner: SnakesStepKind.endedUnplayed,
          );
        }
        // Lapsed: 48 hours, found by the open-game read.
        final lapsing = await invitedBy(inviter);
        server.now += const Duration(hours: 49);
        server.signedIn = snakesMe;
        expect(await server.getActiveSession(snakesRelationship), isNull);
        await expectSteps(
          'invited by $inviter, lapsed',
          lapsing.sessionId,
          me: SnakesStepKind.endedUnplayed,
          partner: SnakesStepKind.endedUnplayed,
        );
        // Lapsed: found by a Join.
        final tooLate = await invitedBy(inviter);
        server.now += const Duration(hours: 49);
        server.signedIn = other;
        await expectLater(
          server.acceptSession(tooLate.sessionId),
          throwsA(isA<SnakesApiError>()),
        );
        await expectSteps(
          'invited by $inviter, joined too late',
          tooLate.sessionId,
          me: SnakesStepKind.endedUnplayed,
          partner: SnakesStepKind.endedUnplayed,
        );
      }
    });

    test('a game in play, each turn, and left', () async {
      for (final inviter in [snakesMe, snakesPartner]) {
        final invitee = inviter == snakesMe ? snakesPartner : snakesMe;
        final game = await accepted(inviter);
        await expectSteps(
          'joined, invited by $inviter',
          game.sessionId,
          me: SnakesStepKind.play,
          partner: SnakesStepKind.play,
          meRolls: invitee == snakesMe,
          partnerRolls: invitee == snakesPartner,
          meCaption: 'No rolls yet',
          partnerCaption: 'No rolls yet',
        );
        // The invitee rolls a 3; then the inviter a 5.
        await rolledBy(game, [3]);
        await expectSteps(
          'one roll, invited by $inviter',
          game.sessionId,
          me: SnakesStepKind.play,
          partner: SnakesStepKind.play,
          meRolls: inviter == snakesMe,
          partnerRolls: inviter == snakesPartner,
          meCaption: invitee == snakesMe ? 'You 3 · Ama 0' : 'You 0 · Ama 3',
          partnerCaption:
              invitee == snakesPartner ? 'You 3 · Kofi 0' : 'You 0 · Kofi 3',
        );
        await rolledBy(game, [5]);
        await expectSteps(
          'two rolls, invited by $inviter',
          game.sessionId,
          me: SnakesStepKind.play,
          partner: SnakesStepKind.play,
          meRolls: invitee == snakesMe,
          partnerRolls: invitee == snakesPartner,
        );
        // Left by either, on either turn: ended, for both.
        for (final leaver in [snakesMe, snakesPartner]) {
          final another = await accepted(inviter);
          await rolledBy(another, [3]);
          await declinedBy(another, leaver);
          await expectSteps(
            'left by $leaver after a roll',
            another.sessionId,
            me: SnakesStepKind.ended,
            partner: SnakesStepKind.ended,
          );
        }
        // Left before anyone rolled: ended before it was played.
        final unplayed = await accepted(inviter);
        await declinedBy(unplayed, inviter);
        await expectSteps(
          'left before a roll',
          unplayed.sessionId,
          me: SnakesStepKind.endedUnplayed,
          partner: SnakesStepKind.endedUnplayed,
        );
        // Lapsed after rolls: 24 hours, found by the next roll.
        final idle = await accepted(inviter);
        await rolledBy(idle, [4, 2]);
        server.now += const Duration(hours: 25);
        server.signedIn = server.games[idle.sessionId]!.currentTurn;
        server.dice.add(1);
        await expectLater(
          server.rollDie(
            sessionId: idle.sessionId,
            roundNumber: server.games[idle.sessionId]!.currentRound,
          ),
          throwsA(isA<SnakesApiError>()),
        );
        server.dice.clear();
        await expectSteps(
          'lapsed after rolls',
          idle.sessionId,
          me: SnakesStepKind.ended,
          partner: SnakesStepKind.ended,
        );
        // The relationship ended, paused or archived (final:56-88).
        final cut = await accepted(inviter);
        await rolledBy(cut, [6]);
        ended(cut);
        await expectSteps(
          'the relationship changed',
          cut.sessionId,
          me: SnakesStepKind.ended,
          partner: SnakesStepKind.ended,
        );
      }
    });

    test('a game someone reached 100 in', () async {
      for (final winner in [snakesMe, snakesPartner]) {
        final game = await accepted(snakesPartner);
        // Put the one about to roll on 97, then roll a 3.
        final moving = server.games[game.sessionId]!;
        server.game =
            winner == snakesMe
                ? moving.copyWith(positionB: 97, currentTurn: snakesMe)
                : moving.copyWith(positionA: 97, currentTurn: snakesPartner);
        await rolledBy(game, [3]);
        await expectSteps(
          'reached by $winner',
          game.sessionId,
          me: SnakesStepKind.result,
          partner: SnakesStepKind.result,
          meRolls: false,
          partnerRolls: false,
        );
        final readings = await both(game.sessionId);
        expect(
          snakesHeadline(en, readings[snakesMe]!, partnerName: 'Ama'),
          winner == snakesMe ? 'You reached${nb}100' : 'Ama reached${nb}100',
        );
        expect(
          snakesHeadline(en, readings[snakesPartner]!, partnerName: 'Kofi'),
          winner == snakesPartner
              ? 'You reached${nb}100'
              : 'Kofi reached${nb}100',
        );
        // Decline on it changes nothing (rpcs:281-283).
        await declinedBy(game, snakesMe);
        await expectSteps(
          'reached by $winner, then declined',
          game.sessionId,
          me: SnakesStepKind.result,
          partner: SnakesStepKind.result,
        );
      }
    });

    test('a game with no board, and a reader who is neither', () async {
      server.game = const SnakesFacts(sessionId: 'b1', boardVersion: null);
      // It reads as play until a roll shows it (decision 33).
      await expectSteps(
        'no board',
        'b1',
        me: SnakesStepKind.play,
        partner: SnakesStepKind.play,
        meRolls: true,
        partnerRolls: false,
      );
      server.signedIn = 'stranger';
      await expectLater(server.getState('b1'), throwsA(isA<SnakesApiError>()));
      // A payload read for an account that is neither user.
      expect(
        snakesStepFor(snakesReading(server.games['b1']!, viewer: 'stranger')),
        SnakesStepKind.notFound,
      );
    });
  });
}
