import 'dart:async';

import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/snakes_fakes.dart';

/// The fake stands in for the server in nine later tasks: where it could
/// differ from the SQL in a way a screen would pass on, it is pinned here,
/// each test against the lines it was read from.
void main() {
  /// The code [call] was refused with, or null when it was answered.
  Future<String?> refusal(Future<Object?> Function() call) async {
    try {
      await call();
      return null;
    } on SnakesApiError catch (error) {
      return error.code;
    }
  }

  // bounce:283-299 (the payload), bounce:265-275 (each round).
  test(
    'the state payload carries exactly the server\'s keys, the same for either partner',
    () async {
      const facts = SnakesFacts();
      final rolled = facts.after([3, 4]);
      final payload = snakesPayload(rolled);
      expect(payload.keys.toSet(), {
        'session_id',
        'relationship_id',
        'initiator_id',
        'status',
        'user_a',
        'user_b',
        'position_a',
        'position_b',
        'board_version',
        'board',
        'current_round',
        'current_turn_user_id',
        'winner_user_id',
        'created_at',
        'rounds',
      });
      final rounds = payload['rounds'] as List;
      expect(rounds, isNotEmpty);
      for (final round in rounds) {
        expect((round as Map).keys.toSet(), {
          'round_number',
          'active_partner_id',
          'die_roll',
          'moved_from',
          'rolled_to',
          'moved_to',
          'movement_kind',
          'did_bounce',
          'created_at',
        });
      }
      // No key names the caller.
      expect(payload.containsKey('partner_id'), isFalse);
      expect(payload.containsKey('viewer_id'), isFalse);

      // The relationship's own user_a and user_b, to each partner alike.
      final gateway = FakeSnakesGateway(game: rolled);
      final forMe = await gateway.getState('s1');
      gateway.signedIn = snakesPartner;
      final forThem = await gateway.getState('s1');
      expect(forMe.userA, snakesPartner);
      expect(forMe.userB, snakesMe);
      expect((forThem.userA, forThem.userB), (forMe.userA, forMe.userB));
      expect(
        (forThem.positionA, forThem.positionB, forThem.currentTurnUserId),
        (forMe.positionA, forMe.positionB, forMe.currentTurnUserId),
      );
      expect(gateway.log.map((call) => call.caller), [snakesMe, snakesPartner]);
    },
  );

  // bounce:262-281: the newest twenty by round, then ordered oldest first.
  test('the rolls come oldest first, the last twenty', () async {
    final played = const SnakesFacts().after(List.filled(23, 1));
    expect(played.status, 'active');
    expect(played.rolls, hasLength(23));
    final session = snakesSession(played);
    expect(session.turns, hasLength(20));
    expect(
      [for (final turn in session.turns) turn.roundNumber],
      [for (var round = 4; round <= 23; round++) round],
    );
    expect(session.lastTurn!.roundNumber, 23);
    expect(session.currentRound, 24);
  });

  // bounce:259-260 and :292 (a board-less game reads with v1);
  // final:434-439 (the roll's own board check: NOT_FOUND).
  test(
    'a game with no board still reads with one, and cannot be rolled',
    () async {
      final gateway = FakeSnakesGateway(
        game: const SnakesFacts(boardVersion: null),
      );
      final read = await gateway.getState('s1');
      expect(read.board.ladders, isNotEmpty);
      expect(read.board.ladders[2], 38);
      expect(read.board.snakes[98], 78);
      expect(snakesPayload(gateway.game!)['board_version'], 'v1');
      gateway.dice.add(3);
      expect(
        await refusal(() => gateway.rollDie(sessionId: 's1', roundNumber: 1)),
        'NOT_FOUND',
      );
      expect(gateway.dice, [3]);
      expect(gateway.game!.rolls, isEmpty);
      // Control: with a board, the same roll is made.
      gateway.game = const SnakesFacts();
      final reply = await gateway.rollDie(sessionId: 's1', roundNumber: 1);
      expect(reply.turn.dieRoll, 3);
    },
  );

  // final:133-230.
  test('create, in the server\'s order', () async {
    final gateway = FakeSnakesGateway(
      game: const SnakesFacts(
        status: 'completed',
        winner: snakesMe,
        currentTurn: null,
      ),
    );
    Future<String> create(String key) => gateway.createSession(
      relationshipId: snakesRelationship,
      idempotencyKey: key,
    );

    // :153-155, :156-160, :161-168.
    gateway.signedIn = null;
    expect(await refusal(() => create('k1')), 'UNAUTHORIZED');
    gateway.signedIn = snakesMe;
    expect(await refusal(() => create('  ')), 'INVALID_INPUT');
    gateway.signedIn = 'stranger';
    expect(await refusal(() => create('k1')), 'FORBIDDEN');
    gateway.signedIn = snakesMe;
    gateway.endedRelationships.add(snakesRelationship);
    expect(await refusal(() => create('k1')), 'FORBIDDEN');
    gateway.endedRelationships.clear();
    expect(gateway.games.keys, ['s1']);

    // :208-227: a new invitation from the caller, both at 0, round 1, the
    // relationship's own user_a and user_b.
    expect(await create('k1'), 's2');
    final made = gateway.games['s2']!;
    expect(made.status, 'invited');
    expect(made.initiatorId, snakesMe);
    expect((made.positionA, made.positionB, made.currentRound), (0, 0, 1));
    expect(made.currentTurn, isNull);
    expect((made.userA, made.userB), (snakesPartner, snakesMe));

    // :173-186: a known key replays its session whatever its status -- an
    // ended one too -- before the limit and the open game.
    gateway.game = made.copyWith(status: 'abandoned');
    gateway.otherGamesThisHour = 10;
    expect(await create('k1'), 's2');
    expect(gateway.games.keys, ['s1', 's2']);

    // :188-198: the couple's open game, before the limit, and the key is
    // not kept.
    gateway.game = const SnakesFacts.invited(
      sessionId: 's9',
      createdAt: Duration.zero,
    );
    expect(await create('k2'), 's9');
    gateway.game = gateway.games['s9']!.copyWith(status: 'abandoned');

    // :200-206: five game sessions of the couple in the hour, of any game.
    // s2 and s9 were made in this hour; with three others that is five.
    gateway.otherGamesThisHour = 3;
    gateway.boardAvailable = false;
    expect(await refusal(() => create('k2')), 'RATE_LIMITED');
    // :208-215: then the board.
    gateway.otherGamesThisHour = 2;
    expect(await refusal(() => create('k2')), 'INVALID_INPUT');
    gateway.boardAvailable = true;
    // k2 was not kept by the open game's answer: it makes a new one.
    expect(await create('k2'), 's3');
    expect(gateway.games['s3']!.status, 'invited');

    // The partner makes one: still the relationship's own user_a / user_b.
    gateway.game = gateway.games['s3']!.copyWith(status: 'abandoned');
    gateway.otherGamesThisHour = 0;
    gateway.signedIn = snakesPartner;
    expect(await create('k3'), 's4');
    final theirs = gateway.games['s4']!;
    expect(theirs.initiatorId, snakesPartner);
    expect((theirs.userA, theirs.userB), (snakesPartner, snakesMe));
  });

  // final:273-326.
  test('accept, in the server\'s order', () async {
    final gateway = FakeSnakesGateway(game: const SnakesFacts.invited());
    expect(await refusal(() => gateway.acceptSession('nope')), 'NOT_FOUND');
    gateway.signedIn = 'stranger';
    expect(await refusal(() => gateway.acceptSession('s1')), 'FORBIDDEN');
    // The sender: FORBIDDEN (:316-318), the invitation left as it is.
    gateway.signedIn = snakesPartner;
    expect(await refusal(() => gateway.acceptSession('s1')), 'FORBIDDEN');
    expect(gateway.game!.status, 'invited');

    // :320-323: active, started now, the turn the accepter's.
    gateway.signedIn = snakesMe;
    gateway.now = const Duration(minutes: 5);
    await gateway.acceptSession('s1');
    expect(gateway.game!.status, 'active');
    expect(gateway.game!.currentTurn, snakesMe);
    expect(gateway.game!.startedAt, const Duration(minutes: 5));
    // :298-300: already active is success, and changes nothing.
    gateway.signedIn = snakesPartner;
    await gateway.acceptSession('s1');
    expect(gateway.game!.currentTurn, snakesMe);

    // :301-313: 48 hours old -- even the sender's -- is SESSION_EXPIRED,
    // and the invitation is abandoned on the spot.
    gateway.game = const SnakesFacts.invited(
      sessionId: 's2',
      createdAt: Duration(hours: -49),
    );
    expect(await refusal(() => gateway.acceptSession('s2')), 'SESSION_EXPIRED');
    expect(gateway.game!.status, 'abandoned');
    expect(gateway.game!.currentTurn, isNull);

    // A game over is SESSION_EXPIRED, and stays as it was.
    gateway.signedIn = snakesMe;
    gateway.game = const SnakesFacts(
      sessionId: 's3',
      status: 'completed',
      winner: snakesMe,
      currentTurn: null,
    );
    expect(await refusal(() => gateway.acceptSession('s3')), 'SESSION_EXPIRED');
    expect(gateway.game!.status, 'completed');
  });

  // rpcs:253-292: no check of the status.
  test(
    'decline ends a game in any state, for either member; one already over is success',
    () async {
      final gateway = FakeSnakesGateway(game: const SnakesFacts.invited());
      // An invitation, by the invitee (Not now).
      await gateway.declineSession('s1');
      expect(gateway.game!.status, 'abandoned');

      // An ACTIVE game, part-way, by whoever's turn it is not.
      gateway.game = const SnakesFacts(sessionId: 's2').after([3, 4, 2]);
      expect(gateway.game!.currentTurn, snakesPartner);
      await gateway.declineSession('s2');
      expect(gateway.game!.status, 'abandoned');
      expect(gateway.game!.currentTurn, isNull);
      expect(gateway.game!.winner, isNull);
      // Its rolls and positions are kept.
      expect(gateway.game!.rolls, hasLength(3));

      // An active game, by the partner, on their own turn.
      gateway.game = const SnakesFacts(
        sessionId: 's3',
        currentTurn: snakesPartner,
      );
      gateway.signedIn = snakesPartner;
      await gateway.declineSession('s3');
      expect(gateway.game!.status, 'abandoned');

      // :281-283: over already is success, and changes nothing.
      gateway.game = const SnakesFacts(
        sessionId: 's4',
        status: 'completed',
        winner: snakesMe,
        currentTurn: null,
      );
      await gateway.declineSession('s4');
      expect(gateway.game!.status, 'completed');
      expect(gateway.game!.winner, snakesMe);
      await gateway.declineSession('s3');
      expect(gateway.games['s3']!.status, 'abandoned');

      gateway.signedIn = 'stranger';
      expect(await refusal(() => gateway.declineSession('s4')), 'FORBIDDEN');
      gateway.signedIn = snakesMe;
      expect(await refusal(() => gateway.declineSession('nope')), 'NOT_FOUND');
      gateway.signedIn = null;
      expect(await refusal(() => gateway.declineSession('s4')), 'UNAUTHORIZED');
    },
  );

  // 20261201100040 (snakes_end_session), against Task 3's matrix
  // (supabase/tests/snakes_word_hunt_rules_contracts.sql, block 1).
  test('the fake\'s guarded decline answers as the server\'s does', () async {
    final gateway = FakeSnakesGateway(game: null);
    SnakesFacts facts(String id, String status) => switch (status) {
      'invited' => SnakesFacts.invited(sessionId: id),
      'active' => SnakesFacts(sessionId: id).after([3]),
      'completed' => SnakesFacts(sessionId: id, positionB: 97).after([3]),
      _ => SnakesFacts(sessionId: id, status: 'abandoned', currentTurn: null),
    };
    const cases = [
      ('invited', 'invited', 'ended'),
      ('active', 'invited', 'STATE_CHANGED'),
      ('completed', 'invited', 'STATE_CHANGED'),
      ('abandoned', 'invited', 'already'),
      ('invited', 'active', 'STATE_CHANGED'),
      ('active', 'active', 'ended'),
      ('completed', 'active', 'STATE_CHANGED'),
      ('abandoned', 'active', 'already'),
    ];
    expect(cases, hasLength(8));
    var ran = 0;
    for (final (real, expected, want) in cases) {
      final id = 'm-$real-$expected';
      gateway.game = facts(id, real);
      final before = gateway.games[id]!;
      // The fixtures' positive controls.
      if (real == 'active') expect(before.currentTurn, isNotNull);
      if (real == 'completed') expect(before.winner, snakesMe);
      final code = await refusal(
        () => gateway.declineSession(id, whileStatus: expected),
      );
      final after = gateway.games[id]!;
      final why = 'real $real, expected $expected';
      switch (want) {
        case 'ended':
          expect(code, isNull, reason: why);
          expect(after.status, 'abandoned', reason: why);
          expect(after.currentTurn, isNull, reason: why);
          expect(after.winner, before.winner, reason: why);
          expect(after.rolls, before.rolls, reason: why);
        case 'already':
          expect(code, isNull, reason: why);
          expect(after, same(before), reason: '$why: written again');
        default:
          expect(code, want, reason: why);
          expect(after, same(before), reason: '$why: the refusal wrote');
      }
      expect(gateway.log.last.name, 'declineSession');
      expect(gateway.log.last.whileStatus, expected);
      ran++;
    }
    expect(ran, 8);

    // The checks before the matrix, in the server's order: UNAUTHORIZED,
    // INVALID_INPUT, NOT_FOUND, FORBIDDEN.
    gateway.game = facts('o1', 'active');
    gateway.signedIn = null;
    expect(
      await refusal(() => gateway.declineSession('nope', whileStatus: 'x')),
      'UNAUTHORIZED',
    );
    gateway.signedIn = 'stranger';
    expect(
      await refusal(() => gateway.declineSession('nope', whileStatus: 'x')),
      'INVALID_INPUT',
    );
    expect(
      await refusal(
        () => gateway.declineSession('o1', whileStatus: 'completed'),
      ),
      'INVALID_INPUT',
    );
    expect(
      await refusal(() => gateway.declineSession('nope', whileStatus: 'active')),
      'NOT_FOUND',
    );
    expect(
      await refusal(() => gateway.declineSession('o1', whileStatus: 'active')),
      'FORBIDDEN',
    );
    expect(gateway.games['o1']!.status, 'active');
  });

  // final:352-439, one case per check, each set up so that the NEXT check
  // would also refuse: the earlier code wins.
  test('a roll is refused in the server\'s order', () async {
    final gateway = FakeSnakesGateway(game: null);
    Future<String?> roll(int round, [String id = 's1']) =>
        refusal(() => gateway.rollDie(sessionId: id, roundNumber: round));

    // 1 (:352-354) before 2.
    gateway.signedIn = null;
    expect(await roll(0), 'UNAUTHORIZED');
    gateway.signedIn = snakesMe;
    // 2 (:355-357) before 3: no such session either.
    expect(await roll(0), 'INVALID_INPUT');
    // 3 (:359-364).
    expect(await roll(1), 'NOT_FOUND');
    // 4 (:366-370) before 6: a stranger, the relationship ended too.
    gateway.game = const SnakesFacts();
    gateway.endedRelationships.add(snakesRelationship);
    gateway.signedIn = 'stranger';
    expect(await roll(1), 'FORBIDDEN');
    gateway.signedIn = snakesMe;

    // 5 (:375-395) before 6-13: my stored roll is answered again though
    // the relationship has ended, the game is over, idle for days, and I
    // rolled within the second.
    gateway.game = const SnakesFacts(
      positionB: 97,
      sessionId: 's2',
    ).after([3], startAt: Duration.zero);
    expect(gateway.game!.status, 'completed');
    gateway.now = const Duration(milliseconds: 200);
    final again = await gateway.rollDie(sessionId: 's2', roundNumber: 1);
    expect(again.existing, isTrue);
    expect(again.turn.movedTo, 100);
    gateway.endedRelationships.clear();

    // 6 (:397-399) before 7: the relationship ended on an idle game -- and
    // the game is NOT abandoned by it.
    gateway.endedRelationships.add(snakesRelationship);
    gateway.game = const SnakesFacts(
      sessionId: 's3',
      startedAt: Duration(hours: -30),
    );
    expect(await roll(1, 's3'), 'SESSION_EXPIRED');
    expect(gateway.game!.status, 'active');
    gateway.endedRelationships.clear();

    // 7 (:400-412) before 11: idle 24 hours and not my turn -- abandoned
    // on the spot.
    gateway.game = const SnakesFacts(
      sessionId: 's4',
      startedAt: Duration(hours: -25),
      currentTurn: snakesPartner,
    );
    expect(await roll(1, 's4'), 'SESSION_EXPIRED');
    expect(gateway.game!.status, 'abandoned');
    expect(gateway.game!.currentTurn, isNull);

    // 8 (:414-421) before 9: I rolled within the second, and the game is
    // over (a new round of mine, not the stored one).
    gateway.now = Duration.zero;
    gateway.game = const SnakesFacts(
      sessionId: 's5',
      positionB: 97,
    ).after([3], startAt: const Duration(milliseconds: -500));
    expect(gateway.game!.status, 'completed');
    expect(await roll(2, 's5'), 'RATE_LIMITED');
    // 9 (:422-424) before 10.
    gateway.now = const Duration(seconds: 2);
    expect(await roll(2, 's5'), 'GAME_OVER');

    // 10 (:425-427) before 11: an invitation; nobody's turn.
    gateway.game = const SnakesFacts.invited(sessionId: 's6');
    expect(await roll(1, 's6'), 'SESSION_EXPIRED');
    // An ended game.
    gateway.game = const SnakesFacts(
      sessionId: 's7',
      status: 'abandoned',
      currentTurn: null,
    );
    expect(await roll(1, 's7'), 'SESSION_EXPIRED');

    // 11 (:428-430) before 12: the partner's turn, and the wrong round.
    gateway.game = const SnakesFacts(
      sessionId: 's8',
      currentTurn: snakesPartner,
    );
    expect(await roll(5, 's8'), 'NOT_YOUR_TURN');
    // 12 (:431-433) before 13: a board-less game, the wrong round.
    gateway.game = const SnakesFacts(sessionId: 's9', boardVersion: null);
    expect(await roll(5, 's9'), 'INVALID_INPUT');
    // 13 (:435-439).
    expect(await roll(1, 's9'), 'NOT_FOUND');

    // Nothing above made a roll.
    expect(gateway.dice, isEmpty);
    expect(gateway.rollReplies, hasLength(1));
  });

  // final:483-497 (a new roll), :380-394 (a repeated one).
  test(
    'a roll\'s reply carries the server\'s fields; a repeated one the session as it is now',
    () async {
      final gateway = FakeSnakesGateway()..dice.addAll([3, 5]);
      final mine = await gateway.rollDie(sessionId: 's1', roundNumber: 1);
      final raw = gateway.rollReplies.single;
      expect(raw.keys.toSet(), {
        'ok',
        'existing',
        'die_roll',
        'moved_from',
        'rolled_to',
        'moved_to',
        'movement_kind',
        'did_bounce',
        'round_number',
        'position_a',
        'position_b',
        'current_turn_user_id',
        'winner_user_id',
        'won',
      });
      expect(raw['won'], isFalse);
      expect(raw['existing'], isFalse);
      // Both positions after the roll; the turn passed.
      expect(mine.existing, isFalse);
      expect(mine.turn.playerId, snakesMe);
      expect((mine.turn.roundNumber, mine.turn.dieRoll), (1, 3));
      expect((mine.turn.movedFrom, mine.turn.movedTo), (0, 3));
      expect((mine.positionA, mine.positionB), (0, 3));
      expect(mine.currentTurnUserId, snakesPartner);
      expect(mine.winnerUserId, isNull);

      // The partner rolls; then my round 1 is asked for again.
      gateway.signedIn = snakesPartner;
      await gateway.rollDie(sessionId: 's1', roundNumber: 2);
      gateway.signedIn = snakesMe;
      final repeat = await gateway.rollDie(sessionId: 's1', roundNumber: 1);
      final rawRepeat = gateway.rollReplies.last;
      expect(rawRepeat.keys.toSet(), raw.keys.toSet());
      expect(rawRepeat['existing'], isTrue);
      // SQL null = uuid is null: JSON null while nobody has won (:393).
      expect(rawRepeat.containsKey('won'), isTrue);
      expect(rawRepeat['won'], isNull);
      expect(repeat.existing, isTrue);
      // The same roll ...
      expect((repeat.turn.roundNumber, repeat.turn.dieRoll), (1, 3));
      expect(repeat.turn.movedTo, 3);
      // ... with the session as it is now: the partner has moved, and the
      // turn is mine again.
      expect((repeat.positionA, repeat.positionB), (5, 3));
      expect(repeat.currentTurnUserId, snakesMe);
      // Nothing moved twice; no die was used.
      expect(gateway.game!.rolls, hasLength(2));
      expect(gateway.dice, isEmpty);

      // After a win: won true for the winner, false for the other.
      gateway.game = const SnakesFacts(
        sessionId: 's2',
        positionB: 97,
      ).after([3], startAt: Duration.zero);
      gateway.now = const Duration(seconds: 5);
      await gateway.rollDie(sessionId: 's2', roundNumber: 1);
      expect(gateway.rollReplies.last['won'], isTrue);
      expect(gateway.rollReplies.last['winner_user_id'], snakesMe);
      expect(gateway.rollReplies.last['current_turn_user_id'], isNull);
    },
  );

  // bounce:14-60, through the roll (final:441-448).
  test('the move is resolved as the server resolves it', () async {
    Future<SnakesRollReply> from(int position, int die) {
      final gateway = FakeSnakesGateway(game: SnakesFacts(positionB: position))
        ..dice.add(die);
      return gateway.rollDie(sessionId: 's1', roundNumber: 1);
    }

    final ladder = await from(0, 2);
    expect((ladder.turn.rolledTo, ladder.turn.movedTo), (2, 38));
    expect(ladder.turn.movement, SnakesMovement.ladder);
    expect(ladder.turn.didBounce, isFalse);

    final snake = await from(12, 4);
    expect((snake.turn.rolledTo, snake.turn.movedTo), (16, 6));
    expect(snake.turn.movement, SnakesMovement.snake);

    final bounceSnake = await from(97, 5);
    expect((bounceSnake.turn.rolledTo, bounceSnake.turn.movedTo), (98, 78));
    expect(bounceSnake.turn.movement, SnakesMovement.snake);
    expect(bounceSnake.turn.didBounce, isTrue);

    final bounce = await from(95, 6);
    expect((bounce.turn.rolledTo, bounce.turn.movedTo), (99, 99));
    expect(bounce.turn.movement, SnakesMovement.bounce);
    expect(bounce.turn.didBounce, isTrue);

    final plain = await from(0, 3);
    expect((plain.turn.rolledTo, plain.turn.movedTo), (3, 3));
    expect(plain.turn.movement, SnakesMovement.normal);

    final home = await from(97, 3);
    expect(home.turn.movedTo, 100);
    expect(home.winnerUserId, snakesMe);

    final far = await from(99, 6);
    expect((far.turn.rolledTo, far.turn.movedTo), (95, 75));
    expect(far.turn.didBounce, isTrue);
  });

  // final:320-323 (the accepter's turn), :459-480 (passed, or completed).
  test(
    'the invitee rolls first, the turn passes, and landing on 100 completes the game',
    () async {
      final gateway = FakeSnakesGateway(game: null)..signedIn = snakesPartner;
      final id = await gateway.createSession(
        relationshipId: snakesRelationship,
        idempotencyKey: 'k1',
      );
      gateway.signedIn = snakesMe;
      await gateway.acceptSession(id);
      expect(gateway.game!.currentTurn, snakesMe);

      gateway.dice.addAll([3, 1, 3]);
      final first = await gateway.rollDie(sessionId: id, roundNumber: 1);
      expect(first.currentTurnUserId, snakesPartner);
      expect(gateway.game!.currentRound, 2);
      // In the same second, the limiter answers before the turn (:414-430).
      expect(
        await refusal(() => gateway.rollDie(sessionId: id, roundNumber: 2)),
        'RATE_LIMITED',
      );
      // A second later: not mine any more.
      gateway.now += const Duration(seconds: 2);
      expect(
        await refusal(() => gateway.rollDie(sessionId: id, roundNumber: 2)),
        'NOT_YOUR_TURN',
      );
      gateway.signedIn = snakesPartner;
      final second = await gateway.rollDie(sessionId: id, roundNumber: 2);
      expect((second.positionA, second.positionB), (1, 3));
      expect(second.currentTurnUserId, snakesMe);
      gateway.signedIn = snakesMe;
      final third = await gateway.rollDie(sessionId: id, roundNumber: 3);
      expect(third.turn.movedTo, 6);

      // From 96, a 4 reaches 100: completed, mine, nobody's turn, the round
      // left as it was (:468-473).
      gateway.game = gateway.game!.copyWith(
        positionB: 96,
        currentTurn: snakesMe,
        currentRound: 5,
      );
      gateway.dice.add(4);
      gateway.now += const Duration(seconds: 2);
      final home = await gateway.rollDie(sessionId: id, roundNumber: 5);
      expect(home.winnerUserId, snakesMe);
      expect(home.currentTurnUserId, isNull);
      expect(gateway.rollReplies.last['won'], isTrue);
      final over = await gateway.getState(id);
      expect(over.status, 'completed');
      expect(over.winnerUserId, snakesMe);
      expect(over.currentRound, 5);
      gateway.signedIn = snakesPartner;
      expect(
        await refusal(() => gateway.rollDie(sessionId: id, roundNumber: 6)),
        'GAME_OVER',
      );
    },
  );

  test('an ended game stays readable after the next is made', () async {
    final gateway = FakeSnakesGateway(
      game: const SnakesFacts(positionB: 97).after([3]),
    );
    expect(gateway.game!.status, 'completed');
    final next = await gateway.createSession(
      relationshipId: snakesRelationship,
      idempotencyKey: 'k1',
    );
    expect(next, 's2');
    expect(gateway.games.keys, ['s1', 's2']);
    final finished = await gateway.getState('s1');
    expect(finished.status, 'completed');
    expect(finished.winnerUserId, snakesMe);
    expect(finished.lastTurn!.movedTo, 100);

    // An abandoned one too, after the next.
    await gateway.declineSession('s2');
    final third = await gateway.createSession(
      relationshipId: snakesRelationship,
      idempotencyKey: 'k2',
    );
    expect(third, 's3');
    expect((await gateway.getState('s2')).status, 'abandoned');
    expect((await gateway.getState('s1')).status, 'completed');
    expect(
      [
        for (final past in gateway.completedOf(snakesRelationship))
          past.sessionId,
      ],
      ['s1'],
    );
  });

  // final:232-271; bounce:229-232 (the state read is STABLE: no sweep).
  test(
    'the open-game read answers only an invited or an active game',
    () async {
      final gateway = FakeSnakesGateway(
        game: const SnakesFacts(
          status: 'completed',
          winner: snakesMe,
          currentTurn: null,
        ),
      );
      Future<String?> open() async =>
          (await gateway.getActiveSession(snakesRelationship))?.sessionId;

      expect(await open(), isNull);
      gateway.game = const SnakesFacts(
        sessionId: 's2',
        status: 'abandoned',
        currentTurn: null,
      );
      expect(await open(), isNull);
      gateway.game = const SnakesFacts.invited(sessionId: 's3');
      expect(await open(), 's3');
      // The server holds one open game at a time.
      gateway.game = gateway.games['s3']!.copyWith(status: 'abandoned');
      gateway.game = const SnakesFacts(sessionId: 's4');
      expect(await open(), 's4');

      // A stale game reads active through the state read, which sweeps
      // nothing, and is expired by the open-game read.
      gateway.game = const SnakesFacts(
        sessionId: 's4',
        startedAt: Duration(hours: -25),
      );
      expect((await gateway.getState('s4')).status, 'active');
      expect(await open(), isNull);
      expect(gateway.games['s4']!.status, 'abandoned');
      expect((await gateway.getState('s4')).status, 'abandoned');

      gateway.endedRelationships.add(snakesRelationship);
      expect(await refusal(open), 'FORBIDDEN');
      gateway.signedIn = null;
      expect(await refusal(open), 'UNAUTHORIZED');
    },
  );

  // final:414-421: one roll a second per player, counted on the server's
  // clock; the app's wait moves that clock (snakesOverrides).
  test('the limiter refuses within the second, and is waited out', () async {
    final gateway = FakeSnakesGateway(
      game: const SnakesFacts().after(
        [3, 4],
        startAt: const Duration(milliseconds: -500),
        spacing: const Duration(milliseconds: 400),
      ),
    )..dice.add(2);
    final c = ProviderContainer(overrides: snakesOverrides(gateway: gateway));
    addTearDown(c.dispose);
    expect(
      await refusal(() => gateway.rollDie(sessionId: 's1', roundNumber: 3)),
      'RATE_LIMITED',
    );
    expect(gateway.dice, [2]);
    await c.read(snakesWaitProvider)(const Duration(milliseconds: 1100));
    expect(gateway.now, const Duration(milliseconds: 1100));
    expect(gateway.waits, [const Duration(milliseconds: 1100)]);
    final reply = await gateway.rollDie(sessionId: 's1', roundNumber: 3);
    expect(reply.turn.roundNumber, 3);
    expect(reply.existing, isFalse);
    gateway.verifyAllUsed();
  });

  test('a hold or a failure set twice, or never used, is reported', () async {
    final gateway = FakeSnakesGateway();
    final held = Completer<void>();
    gateway.holdNext('getState', held);
    expect(
      () => gateway.holdNext('getState', Completer<void>()),
      throwsStateError,
    );
    gateway.failNext('rollDie', Exception('offline'));
    expect(
      () => gateway.failNext('rollDie', Exception('again')),
      throwsStateError,
    );
    expect(gateway.verifyAllUsed, throwsStateError);
    expect(() => gateway.holdNext('getStat', held), throwsArgumentError);

    final reading = gateway.getState('s1');
    held.complete();
    await reading;
    expect(gateway.verifyAllUsed, throwsStateError);
    await expectLater(
      gateway.rollDie(sessionId: 's1', roundNumber: 1),
      throwsA(isA<Exception>()),
    );
    gateway.verifyAllUsed();

    // A failure with applied: the server acted, the reply was lost.
    gateway.dice.add(4);
    gateway.failNext('rollDie', Exception('lost'), applied: true);
    await expectLater(
      gateway.rollDie(sessionId: 's1', roundNumber: 1),
      throwsA(isA<Exception>()),
    );
    expect(gateway.game!.rolls.single.die, 4);
    // A held read answers the game as it was when it was asked.
    final slow = Completer<void>();
    gateway.holdNext('getState', slow);
    final asked = gateway.getState('s1');
    await gateway.declineSession('s1');
    slow.complete();
    expect((await asked).status, 'active');
    gateway.verifyAllUsed();

    // A die queued and never rolled is reported too.
    gateway.dice.add(5);
    expect(gateway.verifyAllUsed, throwsStateError);
    gateway.dice.clear();
    gateway.verifyAllUsed();
  });
}
