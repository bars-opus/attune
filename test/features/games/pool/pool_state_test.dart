import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pool_fakes.dart';
import '../support/en.dart';

PoolShotRecord _shot(
  int no, {
  String user = poolPartner,
  List<PoolBallAt> before = const [],
  PoolVerdict verdict = const PoolVerdict(),
}) => PoolShotRecord(
  shotNo: no,
  userId: user,
  input: const PoolShotInput(
    place: null,
    aimX: 0,
    aimY: 1,
    power: 400,
    spinA: 0,
    spinB: 0,
  ),
  recording: null,
  ballsBefore: before,
  ballsAfter: before,
  verdict: verdict,
);

PoolSession _session({
  String status = 'active',
  String initiator = poolPartner,
  String? turn = poolMe,
  String phase = 'open',
  String? solids,
  int shotNo = 4,
  String? abandonReason,
  List<PoolShotRecord> shots = const [],
  List<int> balls = const [0, 1, 2, 8, 9, 10],
}) => PoolSession(
  sessionId: 's1',
  relationshipId: poolRelationship,
  status: status,
  abandonReason: abandonReason,
  initiatorId: initiator,
  userA: poolPartner,
  userB: poolMe,
  breakerId: poolMe,
  phase: phase,
  solidsId: solids,
  stripesId: solids == null ? null : (solids == poolMe ? poolPartner : poolMe),
  ballInHand: false,
  balls: [for (final id in balls) PoolBallAt(id, id * 1200, 0)],
  shotNo: shotNo,
  turnId: turn,
  resultReason: null,
  winnerId: null,
  createdAt: DateTime.utc(2026, 12, 16),
  startedAt: DateTime.utc(2026, 12, 16),
  completedAt: null,
  lastShotAt: null,
  shots: shots,
);

PoolReading _reading(PoolSession? s, {String viewer = poolMe}) =>
    PoolReading(session: s, viewerId: viewer);

void main() {
  test('unseen shots are those above the seen number, oldest first', () {
    final s = _session(shots: [_shot(4), _shot(2), _shot(3)]);
    expect(poolUnseen(s, 0).map((r) => r.shotNo), [2, 3, 4]);
    expect(poolUnseen(s, 2).map((r) => r.shotNo), [3, 4]);
    expect(poolUnseen(s, 4), isEmpty);
    expect(poolUnseen(s, 9), isEmpty);
  });

  group('the step', () {
    test('by status, for a member', () {
      expect(
        poolStepFor(_reading(_session(status: 'invited', turn: null))),
        PoolStepKind.invitation,
      );
      expect(
        poolStepFor(
          _reading(_session(status: 'invited', turn: null, initiator: poolMe)),
        ),
        PoolStepKind.invitationSent,
      );
      expect(poolStepFor(_reading(_session())), PoolStepKind.play);
      expect(
        poolStepFor(_reading(_session(status: 'completed', turn: null))),
        PoolStepKind.result,
      );
      expect(
        poolStepFor(
          _reading(_session(status: 'abandoned', turn: null, shotNo: 0)),
        ),
        PoolStepKind.endedUnplayed,
      );
      expect(
        poolStepFor(_reading(_session(status: 'abandoned', turn: null))),
        PoolStepKind.ended,
      );
    });

    test('a stranger, or no game, is not found', () {
      expect(poolStepFor(_reading(null)), PoolStepKind.notFound);
      expect(
        poolStepFor(_reading(_session(), viewer: 'stranger')),
        PoolStepKind.notFound,
      );
      expect(
        poolStepFor(_reading(_session(), viewer: '')),
        PoolStepKind.notFound,
      );
    });

    test('an expired game still read as active is drawn as ended', () {
      expect(
        poolStepFor(_reading(_session()), expired: true),
        PoolStepKind.ended,
      );
      expect(
        poolStepFor(_reading(_session(shotNo: 0)), expired: true),
        PoolStepKind.endedUnplayed,
      );
    });

    test('the table stays while a shot that ended the game plays', () {
      expect(
        poolStepToDraw(
          PoolStepKind.result,
          tableOpen: true,
          endingShown: false,
        ),
        PoolStepKind.play,
      );
      expect(
        poolStepToDraw(PoolStepKind.result, tableOpen: true, endingShown: true),
        PoolStepKind.result,
      );
      expect(
        poolStepToDraw(
          PoolStepKind.result,
          tableOpen: false,
          endingShown: false,
        ),
        PoolStepKind.result,
      );
    });
  });

  test('may shoot: a member, the game active, and the shot mine', () {
    expect(poolCanShoot(_reading(_session())), isTrue);
    expect(poolCanShoot(_reading(_session(turn: poolPartner))), isFalse);
    expect(
      poolCanShoot(_reading(_session(status: 'completed', turn: null))),
      isFalse,
    );
    expect(poolCanShoot(_reading(_session(), viewer: 'stranger')), isFalse);
    expect(poolCanShoot(_reading(null)), isFalse);
  });

  test('my group and whether I am on the 8, from the head', () {
    final open = poolSidesOf(_session(), poolMe);
    expect(open.mine, isNull);
    expect(open.theirs, isNull);
    expect(open.iAmOnEight, isFalse);
    expect(open.theyAreOnEight, isFalse);

    final groups = poolSidesOf(
      _session(phase: 'groups', solids: poolMe, balls: const [0, 8, 9, 10]),
      poolMe,
    );
    expect(groups.mine, PoolGroup.solids);
    expect(groups.theirs, PoolGroup.stripes);
    expect(groups.myLeft, isEmpty);
    expect(groups.theirLeft, [9, 10]);
    expect(groups.iAmOnEight, isTrue);
    expect(groups.theyAreOnEight, isFalse);

    final theirs = poolSidesOf(
      _session(phase: 'groups', solids: poolMe, balls: const [0, 2, 8]),
      poolMe,
    );
    expect(theirs.theyAreOnEight, isTrue);
    expect(theirs.myLeft, [2]);
  });

  test('the context of a wrong first ball, from the shot', () {
    final s = _session(phase: 'groups', solids: poolMe);
    final onTable = [
      const PoolBallAt(0, 0, 0),
      const PoolBallAt(8, 0, 9906),
      const PoolBallAt(9, 100, 100),
    ];
    // The partner (stripes) still had the 9: their own group.
    expect(poolWrongBallContext(s, _shot(5, before: onTable)), isNull);
    // I (solids) had none left: I was on the 8.
    expect(
      poolWrongBallContext(s, _shot(5, user: poolMe, before: onTable)),
      PoolRefusal.notTheEight,
    );
    // An open table.
    expect(
      poolWrongBallContext(_session(), _shot(5, before: onTable)),
      PoolRefusal.eightOnOpenTable,
    );
  });

  test('a shot\'s sentence: what it did, its foul, what follows', () {
    final s = _session(phase: 'groups', solids: poolMe);
    final lines = poolShotLines(en, s,
      _shot(
        5,
        before: const [PoolBallAt(0, 0, 0), PoolBallAt(9, 0, 0)],
        verdict: const PoolVerdict(
          fouls: ['scratch'],
          pocketed: [(9, 2), (0, 4)],
        ),
      ),
      viewerId: poolMe,
      partnerName: 'Ama',
    );
    expect(lines.said, 'Ama pocketed the 9 ball.');
    expect(lines.foul, 'The cue ball went into a pocket.');
    expect(lines.foulCode, 'scratch');
    expect(
      lines.consequence,
      'You have the cue ball in hand, so you can place it anywhere.',
    );
    final clean = poolShotLines(en, s,
      _shot(1, user: poolMe),
      viewerId: poolMe,
      partnerName: 'Ama',
    );
    expect(clean.said, 'You broke, and no ball went into a pocket.');
    expect(clean.foul, isNull);
  });

  group('the landing state', () {
    GameLandingState landing({PoolSession? open, String? last}) =>
        poolLandingState(
          PoolStanding(
            relationshipId: poolRelationship,
            partnerId: poolPartner,
            open: open == null ? null : _reading(open),
            lastFinishedId: last,
          ),
          partnerName: 'Ama',
        );

    test('no couple, no game', () {
      expect(
        poolLandingState(const PoolStanding()).status,
        GameLandingStatus.fresh,
      );
      expect(landing().status, GameLandingStatus.fresh);
    });

    test('invited by me, invited by my partner', () {
      final sent = landing(
        open: _session(status: 'invited', turn: null, initiator: poolMe),
      );
      expect(sent.status, GameLandingStatus.waiting);
      expect(sent.captionFor(en), PoolStrings.captionInvitationSent(en));
      final invited = landing(open: _session(status: 'invited', turn: null));
      expect(invited.status, GameLandingStatus.invited);
      expect(invited.captionFor(en), PoolStrings.captionInvited(en, 'Ama'));
      expect(invited.sessionId, 's1');
    });

    test('my shot, their shot', () {
      final mine = landing(open: _session());
      expect(mine.status, GameLandingStatus.yourTurn);
      expect(mine.captionFor(en), PoolStrings.yourShot(en));
      final theirs = landing(open: _session(turn: poolPartner));
      expect(theirs.status, GameLandingStatus.waiting);
      expect(theirs.captionFor(en), PoolStrings.theirShot(en, 'Ama'));
    });

    test('over: the last finished game', () {
      final over = landing(
        open: _session(status: 'completed', turn: null),
        last: 's0',
      );
      expect(over.status, GameLandingStatus.finished);
      expect(over.sessionId, 's0');
    });
  });

  test('news refusals re-read; others fail in place', () {
    for (final code in [
      'STALE_SHOT',
      'NOT_YOUR_TURN',
      'GAME_OVER',
      'SESSION_EXPIRED',
      'STATE_CHANGED',
      'RESIGN_INSTEAD',
    ]) {
      expect(poolRefusalIsNews(code), isTrue, reason: code);
    }
    for (final code in [
      'BAD_RECORDING',
      'INVALID_INPUT',
      'INTERNAL_ERROR',
      'FORBIDDEN',
    ]) {
      expect(poolRefusalIsNews(code), isFalse, reason: code);
    }
  });
}
