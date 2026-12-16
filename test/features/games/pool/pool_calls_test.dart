import 'dart:async';

import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/state/pool_prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/pool_fakes.dart';

/// Lets every pending microtask and timer-free future run.
Future<void> settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakePoolReferee referee;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    referee = FakePoolReferee();
  });
  tearDown(() => referee.verifyAllUsed());

  ProviderContainer container({String? signedIn = poolMe}) {
    final made = ProviderContainer(
      overrides: poolOverrides(
        referee: referee,
        prefs: prefs,
        signedIn: signedIn,
      ),
    );
    addTearDown(made.dispose);
    return made;
  }

  final read = poolReadingProvider('s1');
  final landed = gameWriteLandedProvider('s1');
  final breakShot = poolEngineShot(PoolTable.sevenFoot.rack(), poolBreakInput);

  /// The game is read once, listened to as the gate does.
  Future<ProviderContainer> readOnce() async {
    final c = container();
    c.listen(read, (_, _) {});
    await c.read(read.future);
    expect(referee.count('getState'), 1);
    return c;
  }

  Future<PoolSendOutcome> shoot(ProviderContainer c, {int shotNo = 0}) =>
      sendPoolShot(
        c,
        's1',
        shotNo: shotNo,
        input: breakShot.input,
        recording: breakShot.bytes,
      );

  test('the read carries the account it was made for', () async {
    final value = await container().read(read.future);
    expect(value.viewerId, poolMe);
    expect(poolCanShoot(value), isTrue);
    referee.actAs('stranger');
    final stranger = await container(signedIn: 'stranger').read(read.future);
    expect(stranger.session, isNull);
  });

  test('a shot the read does not offer sends nothing', () async {
    final c = await readOnce();
    await expectLater(shoot(c, shotNo: 3), throwsA(isA<GameWriteDeclined>()));
    final empty = container();
    await expectLater(shoot(empty), throwsA(isA<GameWriteDeclined>()));
    expect(referee.count('sendShot'), 0);
  });

  test('a judged shot re-reads and wakes the controls only when the read '
      'has data', () async {
    final c = await readOnce();
    final hold = Completer<void>();
    final outcome = await shoot(c);
    expect(outcome, isA<PoolJudged>());
    expect((outcome as PoolJudged).reply.shotNo, 1);
    expect(c.read(landed), 1);
    // Re-reading: quiet until data.
    referee.hold(hold);
    expect(poolRereading(c, 's1'), isTrue);
    unawaited(c.read(read.future));
    await settle();
    expect(poolRereading(c, 's1'), isTrue);
    hold.complete();
    final value = await c.read(read.future);
    expect(poolRereading(c, 's1'), isFalse);
    expect(value.session!.shotNo, 1);
    expect(referee.count('getState'), 2);
  });

  test('a stale shot re-reads and shows no failure', () async {
    final c = await readOnce();
    referee.game.shotNo = 1; // the head moved on since the read
    final outcome = await shoot(c);
    expect(outcome, isA<PoolNews>());
    expect((outcome as PoolNews).code, 'STALE_SHOT');
    expect(c.read(landed), 1);
    expect(c.read(poolPendingShotProvider('s1')), isNull);
    await c.read(read.future);
    expect(referee.count('getState'), 2);
  });

  test('a failed send keeps the recording and re-reads nothing', () async {
    final c = await readOnce();
    final before = c.read(read).value;
    referee.failNext(TimeoutException('offline'));
    final outcome = await shoot(c);
    expect(outcome, isA<PoolFailed>());
    expect(c.read(landed), 0);
    expect(c.read(read).value, same(before));
    final pending = c.read(poolPendingShotProvider('s1'))!;
    expect(pending.shotNo, 0);
    expect(pending.recording, breakShot.bytes);
    await settle();
    expect(referee.count('getState'), 1);
  });

  test('a shot the referee refuses is dropped: no Send again, no re-read',
      () async {
    for (final code in ['BAD_RECORDING', 'INVALID_INPUT']) {
      final c = await readOnce();
      final before = c.read(read).value;
      referee.failNext(poolRefusal(code));
      final outcome = await shoot(c);
      expect(outcome, isA<PoolRefused>(), reason: code);
      expect((outcome as PoolRefused).code, code);
      expect(c.read(poolPendingShotProvider('s1')), isNull, reason: code);
      expect(c.read(landed), 0, reason: code);
      expect(c.read(read).value, same(before), reason: code);
      await expectLater(
        resendPoolShot(c, 's1'),
        throwsA(isA<GameWriteDeclined>()),
      );
      // The retake goes at the same shot number.
      expect(await shoot(c), isA<PoolJudged>(), reason: code);
      referee.games['s1'] = PoolFakeGame(sessionId: 's1');
      referee.log.clear();
    }
  });

  test('Send again sends the same bytes', () async {
    final c = await readOnce();
    // The server took it, and the reply was lost.
    referee.loseNextReplies(1);
    expect(await shoot(c), isA<PoolFailed>());
    final outcome = await resendPoolShot(c, 's1');
    expect(outcome, isA<PoolJudged>());
    expect((outcome as PoolJudged).reply.existing, isTrue);
    final sent = referee.sent;
    expect(sent, hasLength(2));
    expect(sent[1].recording, sent[0].recording);
    expect(sent[1].input, sent[0].input);
    expect(sent[1].shotNo, 0);
    expect(referee.game.shots, hasLength(1));
    expect(c.read(poolPendingShotProvider('s1')), isNull);
    // Nothing pending: nothing to send again.
    await expectLater(
      resendPoolShot(c, 's1'),
      throwsA(isA<GameWriteDeclined>()),
    );
  });

  group('a kept shot survives the app closing', () {
    final key = PoolPendingShots.key('s1');

    test('it is on the phone before it is sent', () async {
      final c = await readOnce();
      final hold = Completer<void>();
      referee.hold(hold);
      final sending = shoot(c);
      await settle();
      expect(referee.count('sendShot'), 1);
      final stored = PoolPendingShots.read(prefs, 's1')!;
      expect(stored.viewerId, poolMe);
      expect(stored.shotNo, 0);
      expect(stored.recording, breakShot.bytes);
      expect(stored.input.toJson(), breakShot.input.toJson());
      hold.complete();
      expect(await sending, isA<PoolJudged>());
      // Judged: gone from the phone.
      expect(prefs.containsKey(key), isFalse);
    });

    test('a failed send is still there when the app opens again, and Send '
        'again sends the same bytes', () async {
      final c = await readOnce();
      referee.failNext(TimeoutException('offline'));
      expect(await shoot(c), isA<PoolFailed>());
      expect(prefs.containsKey(key), isTrue);
      // The app opened again: a new container on the same phone.
      final again = container();
      final kept = again.read(poolPendingShotProvider('s1'))!;
      expect(kept.viewerId, poolMe);
      expect(kept.shotNo, 0);
      expect(kept.recording, breakShot.bytes);
      expect(kept.input.toJson(), breakShot.input.toJson());
      final outcome = await resendPoolShot(again, 's1');
      expect(outcome, isA<PoolJudged>());
      // The first send never arrived; the second is the same bytes.
      final [_, sent] = referee.sent;
      expect(sent.recording, breakShot.bytes);
      expect(sent.shotNo, 0);
      expect(prefs.containsKey(key), isFalse);
      expect(again.read(poolPendingShotProvider('s1')), isNull);
    });

    test('news, an expired game and a refusal clear it', () async {
      for (final (code, outcome) in [
        ('STALE_SHOT', isA<PoolNews>()),
        ('SESSION_EXPIRED', isA<PoolExpired>()),
        ('BAD_RECORDING', isA<PoolRefused>()),
      ]) {
        final c = await readOnce();
        referee.failNext(poolRefusal(code));
        expect(await shoot(c), outcome, reason: code);
        expect(prefs.containsKey(key), isFalse, reason: code);
        expect(c.read(poolPendingShotProvider('s1')), isNull, reason: code);
        referee.games['s1'] = PoolFakeGame(sessionId: 's1');
        referee.log.clear();
      }
    });

    test('a kept shot the game has moved past is dropped', () async {
      final c = await readOnce();
      referee.failNext(TimeoutException('offline'));
      expect(await shoot(c), isA<PoolFailed>());
      final reading = c.read(read).value!;
      // Still the game it was taken in: kept.
      expect(poolDropStalePending(c, reading), isFalse);
      expect(prefs.containsKey(key), isTrue);
      // The game moved on (another phone of mine took shot 1).
      referee.game.shotNo = 1;
      final moved = await container().read(read.future);
      expect(poolDropStalePending(c, moved), isTrue);
      expect(prefs.containsKey(key), isFalse);
      expect(c.read(poolPendingShotProvider('s1')), isNull);
    });
  });

  test('an expired game is drawn as ended for this app run', () async {
    final c = await readOnce();
    referee.game.lapsed = true;
    referee.lapseWriterDown = true; // the re-read still says active
    final outcome = await shoot(c);
    expect(outcome, isA<PoolExpired>());
    expect(c.read(poolExpiredProvider('s1')), isTrue);
    final value = await c.read(read.future);
    expect(value.session!.isActive, isTrue);
    expect(poolStepFor(value, expired: true), PoolStepKind.endedUnplayed);
  });

  test('the seen number is kept for the phone', () async {
    final c = await readOnce();
    expect(PoolSeenShots.read(prefs, 's1'), 0);
    await shoot(c);
    expect(PoolSeenShots.read(prefs, 's1'), 1);
    expect(prefs.getInt(PoolSeenShots.key('s1')), 1);
    // Never lowered.
    await PoolSeenShots.note(prefs, 's1', 0);
    expect(PoolSeenShots.read(prefs, 's1'), 1);
    // A new container (the app opened again) asks for the shots above it.
    final again = container();
    await again.read(read.future);
    expect(referee.log.last.args['afterShot'], 1);
  });

  test('end and resign: news re-reads, a failure fails in place', () async {
    final c = await readOnce();
    await shoot(c);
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
    expect(await poolEndWhile(c, 's1', status: 'active'), 'RESIGN_INSTEAD');
    expect(c.read(landed), 2);
    referee.failNext(TimeoutException('offline'));
    await expectLater(poolResign(c, 's1'), throwsA(isA<TimeoutException>()));
    expect(c.read(landed), 2);
    expect(await poolResign(c, 's1'), isNull);
    expect(referee.game.winnerId, poolPartner);
  });

  test('the switches are kept for the phone', () {
    final c = container();
    expect(c.read(poolAimLineProvider), isTrue);
    expect(c.read(poolStepControlsProvider), isFalse);
    c.read(poolAimLineProvider.notifier).set(false);
    c.read(poolStepControlsProvider.notifier).set(true);
    expect(prefs.getBool('games.pool.aim_line'), isFalse);
    expect(prefs.getBool('games.pool.step_controls'), isTrue);
    final again = container();
    expect(again.read(poolAimLineProvider), isFalse);
    expect(again.read(poolStepControlsProvider), isTrue);
  });
}
