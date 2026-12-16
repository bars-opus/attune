import 'dart:async';
import 'dart:convert';

import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pool_fakes.dart';

/// The fake referee answers as the server does (lesson 5): the same keys
/// as the real replies captured on attune_spec3a, the same refusals in the
/// same order.
void main() {
  late FakePoolReferee referee;

  setUp(() => referee = FakePoolReferee());
  tearDown(() => referee.verifyAllUsed());

  Matcher refused(String code) =>
      throwsA(isA<PoolApiError>().having((e) => e.code, 'code', code));

  final breakShot = poolEngineShot(PoolTable.sevenFoot.rack(), poolBreakInput);

  Future<PoolShotReply> shootBreak({int shotNo = 0}) => referee.sendShot(
    sessionId: 's1',
    shotNo: shotNo,
    input: breakShot.input,
    recording: breakShot.bytes,
  );

  test('its state and reply carry exactly the server\'s keys', () async {
    final real = jsonDecode(stateLiteral) as Map;
    final realShot = (real['shots'] as List).single as Map;
    await shootBreak();
    await referee.getState('s1');
    final fake = referee.stateReplies.single;
    expect(fake.keys.toSet(), real.keys.toSet());
    expect(
      ((fake['shots'] as List).single as Map).keys.toSet(),
      realShot.keys.toSet(),
    );
    expect(
      ((fake['shots'] as List).single as Map)['verdict'].keys.toSet(),
      (realShot['verdict'] as Map).keys.toSet(),
    );
    expect(
      referee.shotReplies.single.keys.toSet(),
      (jsonDecode(replyLiteral) as Map).keys.toSet(),
    );
  });

  test('a shot is written: the table after is the recording\'s end', () async {
    final reply = await shootBreak();
    expect(reply.existing, isFalse);
    expect(reply.shotNo, 1);
    expect(reply.phase, 'open');
    expect(reply.ballInHand, isFalse);
    expect(reply.turnId, poolPartner);
    final before = [
      ...PoolTable.sevenFoot.rack(),
      const PoolBallAt(poolCue, 0, -12000),
    ];
    expect(reply.balls, breakShot.recording.ballsAfter(before));
    final state = await referee.getState('s1');
    expect(state.shots.single.recording, breakShot.recording);
    expect(state.shots.single.userId, poolMe);
  });

  test('the fake referee refuses what the server refuses', () async {
    // Out of turn.
    referee.actAs(poolPartner);
    await expectLater(shootBreak(), refused('NOT_YOUR_TURN'));
    referee.actAs(poolMe);
    // A stale number.
    await expectLater(shootBreak(shotNo: 3), refused('STALE_SHOT'));
    expect(referee.game.shots, isEmpty);
    // Taken, then the same bytes at the same number: existing.
    await shootBreak();
    final again = await shootBreak();
    expect(again.existing, isTrue);
    expect(again.shotNo, 1);
    expect(referee.game.shots, hasLength(1));
    // Other bytes at a taken number: stale.
    final other = poolEngineShot(
      PoolTable.sevenFoot.rack(),
      const PoolShotInput(
        place: (100, -12000),
        aimX: 0,
        aimY: 1,
        power: 900,
        spinA: 0,
        spinB: 0,
      ),
    );
    await expectLater(
      referee.sendShot(
        sessionId: 's1',
        shotNo: 0,
        input: other.input,
        recording: other.bytes,
      ),
      refused('STALE_SHOT'),
    );
    // A stranger, nobody, no such game.
    referee.actAs('stranger');
    await expectLater(referee.getState('s1'), refused('FORBIDDEN'));
    referee.actAs(null);
    await expectLater(referee.getState('s1'), refused('UNAUTHORIZED'));
    referee.actAs(poolMe);
    await expectLater(referee.getState('s9'), refused('NOT_FOUND'));
  });

  test('place is required exactly with ball in hand, behind the line on '
      'the break', () async {
    final noPlace = poolEngineShot(
      [...PoolTable.sevenFoot.rack(), const PoolBallAt(poolCue, 0, -12000)],
      const PoolShotInput(
        place: null,
        aimX: 0,
        aimY: 1,
        power: 1000,
        spinA: 0,
        spinB: 0,
      ),
    );
    await expectLater(
      referee.sendShot(
        sessionId: 's1',
        shotNo: 0,
        input: noPlace.input,
        recording: noPlace.bytes,
      ),
      refused('INVALID_INPUT'),
    );
    final ahead = poolEngineShot(
      PoolTable.sevenFoot.rack(),
      const PoolShotInput(
        place: (0, 0),
        aimX: 0,
        aimY: 1,
        power: 500,
        spinA: 0,
        spinB: 0,
      ),
    );
    await expectLater(
      referee.sendShot(
        sessionId: 's1',
        shotNo: 0,
        input: ahead.input,
        recording: ahead.bytes,
      ),
      refused('INVALID_INPUT'),
    );
    expect(referee.game.shots, isEmpty);
  });

  test(
    'on the 8 a call is required; off it a call is stored as null',
    () async {
      referee.games['s1'] = PoolFakeGame(
        sessionId: 's1',
        phase: 'groups',
        solidsId: poolMe,
        ballInHand: false,
        shotNo: 10,
        balls: const [
          PoolBallAt(poolCue, 0, -12000),
          PoolBallAt(8, 0, 9906),
          PoolBallAt(9, 4000, 4000),
        ],
      );
      final balls = referee.game.balls;
      PoolShotInput aim({int? call}) => PoolShotInput(
        place: null,
        aimX: 0,
        aimY: 1,
        power: 400,
        spinA: 0,
        spinB: 0,
        call: call,
      );
      final uncalled = poolEngineShot(balls, aim());
      await expectLater(
        referee.sendShot(
          sessionId: 's1',
          shotNo: 10,
          input: uncalled.input,
          recording: uncalled.bytes,
        ),
        refused('INVALID_INPUT'),
      );
      final called = poolEngineShot(balls, aim(call: 5));
      await referee.sendShot(
        sessionId: 's1',
        shotNo: 10,
        input: called.input,
        recording: called.bytes,
      );
      expect(referee.game.shots.single.input['call'], 5);

      // The partner is not on the 8: a call they send is stored as null.
      referee.actAs(poolPartner);
      final g = referee.game;
      final theirs = poolEngineShot(g.balls, aim(call: 2));
      await referee.sendShot(
        sessionId: 's1',
        shotNo: g.shotNo,
        input: theirs.input,
        recording: theirs.bytes,
      );
      expect(referee.game.shots.last.input['call'], isNull);
    },
  );

  test('scripted verdicts assign groups, keep the turn, give ball in hand '
      'and end the game', () async {
    referee.verdicts.addAll([
      const PoolVerdict(
        assigned: PoolGroup.solids,
        turnPasses: false,
        firstContact: 1,
      ),
      const PoolVerdict(fouls: ['scratch']),
    ]);
    await shootBreak();
    var s = await referee.getState('s1');
    expect(s.phase, 'groups');
    expect(s.groupOf(poolMe), PoolGroup.solids);
    expect(s.groupOf(poolPartner), PoolGroup.stripes);
    expect(s.turnId, poolMe);
    final next = poolEngineShot(
      s.balls,
      const PoolShotInput(
        place: null,
        aimX: 1,
        aimY: 3,
        power: 300,
        spinA: 0,
        spinB: 0,
      ),
    );
    await referee.sendShot(
      sessionId: 's1',
      shotNo: 1,
      input: next.input,
      recording: next.bytes,
    );
    s = await referee.getState('s1');
    expect(s.ballInHand, isTrue);
    expect(s.turnId, poolPartner);

    referee.partnerResigns();
    s = await referee.getState('s1');
    expect(s.isFinished, isTrue);
    expect(s.winnerId, poolMe);
    expect(s.resultReason, 'resignation');
  });

  test('the partner shoots through the server\'s own path', () async {
    await shootBreak();
    final reply = referee.partnerShoots(
      const PoolShotInput(
        place: null,
        aimX: 0,
        aimY: 1,
        power: 400,
        spinA: 0,
        spinB: 0,
      ),
    );
    expect(reply.shotNo, 2);
    expect(referee.game.turnId, poolMe);
    expect(referee.count('sendShot'), 1);
  });

  test('a lost reply: the server acted; a failed send: it did not', () async {
    referee.loseNextReplies(1);
    await expectLater(shootBreak(), throwsA(isA<TimeoutException>()));
    expect(referee.game.shots, hasLength(1));

    referee.games['s1'] = PoolFakeGame(sessionId: 's1');
    referee.failNext(const SocketExceptionStandIn());
    await expectLater(shootBreak(), throwsA(isA<SocketExceptionStandIn>()));
    expect(referee.game.shots, isEmpty);
  });

  test('a lapsed game answers SESSION_EXPIRED and is ended', () async {
    referee.game.lapsed = true;
    await expectLater(shootBreak(), refused('SESSION_EXPIRED'));
    expect(referee.game.status, 'abandoned');
    expect(referee.game.abandonReason, 'inactivity');
  });

  test('end before two shots, resign after', () async {
    await expectLater(referee.resign('s1'), refused('STATE_CHANGED'));
    await shootBreak();
    referee.partnerShoots(
      const PoolShotInput(
        place: null,
        aimX: 0,
        aimY: 1,
        power: 400,
        spinA: 0,
        spinB: 0,
      ),
    );
    await expectLater(
      referee.endSession('s1', whileStatus: 'active'),
      refused('RESIGN_INSTEAD'),
    );
    await referee.resign('s1');
    expect(referee.game.winnerId, poolPartner);
  });

  test('create, accept: the one who accepts breaks', () async {
    referee.games.clear();
    referee.actAs(poolPartner);
    final id = await referee.createSession(
      relationshipId: poolRelationship,
      idempotencyKey: 'k1',
    );
    expect(
      await referee.createSession(
        relationshipId: poolRelationship,
        idempotencyKey: 'k1',
      ),
      id,
    );
    await expectLater(referee.acceptSession(id), refused('FORBIDDEN'));
    referee.actAs(poolMe);
    await referee.acceptSession(id);
    final s = await referee.getState(id);
    expect(s.isActive, isTrue);
    expect(s.breakerId, poolMe);
    expect(s.turnId, poolMe);
    expect(s.ballInHand, isTrue);
    expect(s.phase, 'break');
    expect(s.balls, PoolTable.sevenFoot.rack());
  });
}

/// A transport failure that never reached the server.
class SocketExceptionStandIn implements Exception {
  const SocketExceptionStandIn();
}
