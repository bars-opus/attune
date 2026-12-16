import 'dart:convert';

import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pool_fakes.dart';

const String _a = '00000000-0000-0000-0000-0000000b8901';
const String _b = '00000000-0000-0000-0000-0000000b8902';

Map<String, dynamic> _state() =>
    Map<String, dynamic>.from(jsonDecode(stateLiteral) as Map);
Map<String, dynamic> _reply() =>
    Map<String, dynamic>.from(jsonDecode(replyLiteral) as Map);

void main() {
  group('a state reply', () {
    test('a state reply parses, key for key', () {
      final json = _state();
      // Every key get_pool_state sends is one the app reads.
      expect(json.keys.toSet(), PoolSession.wireKeys);
      final s = PoolSession.fromJson(json);
      expect(s.sessionId, 'ac43387c-826f-43b2-91e7-7c6c32b0e53c');
      expect(s.relationshipId, '00000000-0000-0000-0000-0000000b89e1');
      expect(s.status, 'active');
      expect(s.abandonReason, isNull);
      expect(s.initiatorId, _a);
      expect(s.userA, _a);
      expect(s.userB, _b);
      expect(s.breakerId, _b);
      expect(s.phase, 'open');
      expect(s.solidsId, isNull);
      expect(s.stripesId, isNull);
      expect(s.ballInHand, isTrue);
      expect(s.balls, hasLength(14));
      expect(s.balls.first, const PoolBallAt(1, 0, 5557));
      expect(s.balls.any((b) => b.id == poolCue), isFalse);
      expect(s.shotNo, 2);
      expect(s.turnId, _b);
      expect(s.resultReason, isNull);
      expect(s.winnerId, isNull);
      expect(s.createdAt, DateTime.utc(2026, 12, 16, 5, 43, 35, 503, 400));
      expect(s.startedAt, s.createdAt);
      expect(s.completedAt, isNull);
      expect(s.lastShotAt, s.createdAt);
      expect(s.isActive, isTrue);
      expect(s.isMyTurn(_b), isTrue);
      expect(s.isMyTurn(_a), isFalse);

      final shot = s.shots.single;
      expect(shot.shotNo, 2);
      expect(shot.userId, _a);
      expect(
        shot.input,
        const PoolShotInput(
          place: null,
          aimX: 120,
          aimY: 1000,
          power: 640,
          spinA: 0,
          spinB: -200,
        ),
      );
      expect(shot.recording, isNotNull);
      expect(shot.recording!.events, isNotEmpty);
      expect(shot.ballsBefore, hasLength(16));
      expect(shot.ballsBefore.first, const PoolBallAt(0, 0, -13446));
      expect(shot.ballsAfter, s.balls);
      expect(shot.verdict.fouls, ['scratch']);
      expect(shot.verdict.firstContact, 3);
      expect(shot.verdict.pocketed, [(3, 4), (0, 1)]);
      expect(shot.verdict.assigned, isNull);
      expect(shot.verdict.eightSpotted, isFalse);
      expect(shot.verdict.turnPasses, isTrue);
      expect(shot.verdict.result, isNull);
      expect(shot.verdict.reason, isNull);
    });

    test('a shot with a trimmed recording parses with none', () {
      final json = _state();
      ((json['shots'] as List).single as Map)['rec'] = null;
      final s = PoolSession.fromJson(json);
      expect(s.shots.single.recording, isNull);
      expect(s.shots.single.ballsAfter, s.balls);
    });

    test('a recording that does not decode reads as none, never a crash', () {
      final json = _state();
      ((json['shots'] as List).single as Map)['rec'] = 'UDgBAQ2';
      expect(PoolSession.fromJson(json).shots.single.recording, isNull);
    });

    test('shots are kept oldest first', () {
      final json = _state();
      final one = Map<String, dynamic>.from(
        (json['shots'] as List).single as Map,
      );
      json['shots'] = [
        {...one, 'shot_no': 3},
        one,
      ];
      expect(PoolSession.fromJson(json).shots.map((s) => s.shotNo), [2, 3]);
    });

    test('groups and the 8 are decided from the head', () {
      final json =
          _state()
            ..['phase'] = 'groups'
            ..['solids_user_id'] = _a
            ..['stripes_user_id'] = _b
            ..['balls'] = [
              [0, 0, 0],
              [8, 0, 9906],
              [9, 100, 100],
            ];
      final s = PoolSession.fromJson(json);
      expect(s.groupOf(_a), PoolGroup.solids);
      expect(s.groupOf(_b), PoolGroup.stripes);
      expect(s.groupOf('someone'), isNull);
      expect(s.onEight(_a), isTrue);
      expect(s.onEight(_b), isFalse);
      expect(s.ballsLeft(PoolGroup.stripes), [9]);

      final open = PoolSession.fromJson(_state());
      expect(open.groupOf(_a), isNull);
      expect(open.onEight(_a), isFalse);
    });

    test('a draw is a completed game with no winner', () {
      final json =
          _state()
            ..['status'] = 'completed'
            ..['result_reason'] = 'shot_limit'
            ..['current_turn_user_id'] = null;
      final s = PoolSession.fromJson(json);
      expect(s.isFinished, isTrue);
      expect(s.isDraw, isTrue);
    });
  });

  group('a shot reply', () {
    test('a shot reply parses, key for key', () {
      final json = _reply();
      expect(json.keys.toSet(), PoolShotReply.wireKeys);
      final r = PoolShotReply.fromJson(json);
      expect(r.existing, isFalse);
      expect(r.shotNo, 2);
      expect(r.verdict.fouls, ['scratch']);
      expect(r.phase, 'open');
      expect(r.ballInHand, isTrue);
      expect(r.balls, hasLength(14));
      expect(r.solidsId, isNull);
      expect(r.turnId, _b);
      expect(r.status, 'active');
      expect(r.resultReason, isNull);
      expect(r.winnerId, isNull);
    });

    test('a reply with a key missing or mistyped is a FormatException', () {
      for (final key in PoolShotReply.wireKeys) {
        expect(
          () => PoolShotReply.fromJson(_reply()..remove(key)),
          throwsFormatException,
          reason: key,
        );
      }
      expect(
        () => PoolShotReply.fromJson(_reply()..['shot_no'] = '2'),
        throwsFormatException,
      );
      expect(
        () => PoolShotReply.fromJson(_reply()..['ok'] = false),
        throwsFormatException,
      );
      final verdict = Map<String, dynamic>.from(_reply()['verdict'] as Map)
        ..remove('turn');
      expect(
        () => PoolShotReply.fromJson(_reply()..['verdict'] = verdict),
        throwsFormatException,
      );
    });
  });

  group('a refusal', () {
    test('an error object becomes PoolApiError with its code', () {
      final e = PoolApiError.fromJson({
        'error': true,
        'code': 'STALE_SHOT',
        'message': 'The table has changed. Look at it again before you shoot.',
      });
      expect(e.code, 'STALE_SHOT');
      expect(e.message, isNot(contains('Look at it again before you shoot')));
      expect(e.message, endsWith('.'));
    });

    test('an unknown code, or none, is UNKNOWN with the app\'s sentence', () {
      for (final json in [
        {'error': true, 'code': 'SOMETHING_NEW', 'message': 'raw text'},
        {'error': true},
      ]) {
        final e = PoolApiError.fromJson(json);
        expect(e.code, PoolApiError.unknownCode);
        expect('$e', isNot(contains('raw text')));
      }
    });
  });
}
