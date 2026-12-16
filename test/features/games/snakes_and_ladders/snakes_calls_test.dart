import 'dart:async';
import 'dart:convert';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/state/snakes_provider.dart';
import 'package:attune/features/games/snakes_and_ladders/services/snakes_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/quietly.dart';
import 'support/snakes_fakes.dart';
import '../support/en.dart';

/// Lets every pending microtask and timer-free future run.
Future<void> settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakeSnakesGateway gateway;

  setUp(() => gateway = FakeSnakesGateway());
  // Every hold and failure a test set was used by a call.
  tearDown(() => gateway.verifyAllUsed());

  /// The production providers over [gateway].
  ProviderContainer container({String? signedIn = snakesMe}) {
    final made = ProviderContainer(
      overrides: snakesOverrides(gateway: gateway, signedIn: signedIn),
    );
    addTearDown(made.dispose);
    return made;
  }

  final read = snakesReadingProvider('s1');
  final landed = gameWriteLandedProvider('s1');

  /// The game is read once, listened to as the gate does, and that read has
  /// landed.
  Future<ProviderContainer> readOnce() async {
    final c = container();
    c.listen(read, (_, __) {});
    await c.read(read.future);
    expect(gateway.count('getState'), 1);
    return c;
  }

  /// What a test compares of two readings: the game as drawn.
  /// A string: a record holding a list compares the list by identity.
  String drawn(SnakesReading reading) {
    final session = reading.session!;
    return '${(reading.viewerId, session.status, session.positionA, session.positionB, session.currentRound, session.currentTurnUserId, session.winnerUserId, [for (final t in session.turns) (t.roundNumber, t.playerId, t.movedTo)])}';
  }

  group('the read', () {
    test(
      'the read asks the server and carries the account it was made for',
      () async {
        final c = container();
        final held = Completer<void>();
        gateway.holdNext('getState', held);
        final reading = c.read(read.future);
        expect(c.read(read).isLoading, isTrue);
        // Another account signs in while the call is on its way: the reading
        // is of the account the call was made for, as the server answered it.
        gateway.signedIn = snakesPartner;
        held.complete();
        final value = await reading;
        expect(value.viewerId, snakesMe);
        expect(gateway.log.single.caller, snakesMe);
        expect(value.session?.sessionId, 's1');
        expect(gateway.calls, ['getState']);
        expect(snakesCanRoll(value), isTrue);
      },
    );

    test('the account is asked at each read, never kept', () async {
      final c = await readOnce();
      expect(c.read(read).value!.viewerId, snakesMe);
      gateway.signedIn = snakesPartner;
      c.invalidate(read);
      final again = await c.read(read.future);
      expect(again.viewerId, snakesPartner);
      // The same game, the other side of it.
      expect(snakesCanRoll(again), isFalse);
      expect(snakesPositions(again.session!, again.viewerId).mine, 0);
      gateway.signedIn = null;
      gateway.failNext('getState', snakesRefusal('UNAUTHORIZED'));
      c.invalidate(read);
      await expectLater(c.read(read.future), throwsA(isA<SnakesApiError>()));
    });

    test('who is signed in is asked each time, never kept', () async {
      // Only the client is stood in for: the provider's own body is under
      // test. Its account changes between two calls of the same closure, as
      // Supabase's does on a sign-out and a sign-in.
      final auth = _SwitchingAuth()..userId = 'a';
      final c = ProviderContainer(
        overrides: [snakesClientProvider.overrideWithValue(_AuthClient(auth))],
      );
      addTearDown(c.dispose);
      final signedInNow = c.read(snakesSignedInNowProvider);
      expect(signedInNow(), 'a');
      auth.userId = 'b';
      expect(signedInNow(), 'b');
      expect(c.read(snakesSignedInNowProvider)(), 'b');
      auth.userId = null;
      expect(signedInNow(), isNull);
    });

    test('no such game, or no access, is an answer, not a failure', () async {
      gateway.game = null;
      final missing = await container().read(read.future);
      expect(missing.session, isNull);
      expect(snakesStepFor(missing), SnakesStepKind.notFound);

      gateway.game = const SnakesFacts();
      final stranger = container(signedIn: 'someone-else');
      final forbidden = await stranger.read(read.future);
      expect(forbidden.session, isNull);
      expect(forbidden.viewerId, 'someone-else');
      expect(gateway.count('getState'), 2);

      // Control: anything else fails.
      gateway.failNext('getState', snakesRefusal('UNKNOWN'));
      final failing = container();
      await expectLater(
        failing.read(read.future),
        throwsA(isA<SnakesApiError>()),
      );
      expect(failing.read(read).hasError, isTrue);
      expect(gateway.count('getState'), 3);
    });

    test('a handed reply is the next value, with no second read', () async {
      final c = await readOnce();
      final seen = <AsyncValue<SnakesReading>>[];
      c.listen(read, (_, next) => seen.add(next));
      final reply = snakesReading(const SnakesFacts().after([3]));

      snakesWriteLanded(c, 's1', reply: reply);

      final value = c.read(read);
      expect(value.isLoading, isFalse);
      expect(value.value, same(reply));
      expect(seen, isNotEmpty);
      for (final each in seen) {
        expect(each.isLoading, isFalse);
        expect(each.value, same(reply));
      }
      expect(snakesRereading(c, 's1'), isFalse);
      await settle();
      expect(gateway.count('getState'), 1);
      expect(c.read(read).value, same(reply));

      // Taken at once: the next drop asks the server.
      c.invalidate(read);
      final again = await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(again, isNot(same(reply)));
    });

    test(
      'a reply behind the read is not installed: marked and read again; one ahead is',
      () async {
        gateway.game = const SnakesFacts().after([3, 4]);
        final c = await readOnce();
        final held = c.read(read).value;
        // Behind: one roll fewer than the read holds.
        final behind = snakesReading(const SnakesFacts().after([3]));
        snakesWriteLanded(c, 's1', reply: behind);
        expect(c.read(landed), 1);
        expect(snakesRereading(c, 's1'), isTrue);
        final again = await c.read(read.future);
        expect(again, isNot(same(behind)));
        expect(again.session!.turns, hasLength(2));
        expect(gateway.count('getState'), 2);
        // Behind: an ended game shown open; a game in play as an invitation.
        gateway.game = const SnakesFacts()
            .after([3, 4])
            .copyWith(status: 'abandoned', currentTurn: null);
        c.invalidate(read);
        await c.read(read.future);
        snakesWriteLanded(
          c,
          's1',
          reply: snakesReading(const SnakesFacts().after([3, 4])),
        );
        expect(snakesRereading(c, 's1'), isTrue);
        expect((await c.read(read.future)).session!.status, 'abandoned');
        expect(held, isNotNull);

        // Ahead: installed at once, no read.
        gateway.game = const SnakesFacts().after([3, 4]);
        c.invalidate(read);
        await c.read(read.future);
        final asked = gateway.count('getState');
        final ahead = snakesReading(const SnakesFacts().after([3, 4, 5]));
        snakesWriteLanded(c, 's1', reply: ahead);
        expect(c.read(read).value, same(ahead));
        await settle();
        expect(gateway.count('getState'), asked);
      },
    );

    test('handing a reply tells the gate a write landed', () async {
      final c = await readOnce();
      await c.read(snakesStandingProvider(snakesMe).future);
      expect(gateway.count('getActiveSession'), 1);
      expect(c.read(landed), 0);

      snakesWriteLanded(c, 's1', reply: snakesReading(const SnakesFacts()));
      expect(c.read(landed), 1);
      // The standing was dropped: read again, it asks.
      await c.read(snakesStandingProvider(snakesMe).future);
      expect(gateway.count('getActiveSession'), 2);

      // Without a reply: marked, and the game read again.
      snakesWriteLanded(c, 's1');
      expect(c.read(landed), 2);
      expect(snakesRereading(c, 's1'), isTrue);
      await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(snakesRereading(c, 's1'), isFalse);
      await c.read(snakesStandingProvider(snakesMe).future);
      expect(gateway.count('getActiveSession'), 3);
    });

    test(
      'a read in flight when a reply is handed cannot replace it, and the game is asked for once more',
      () async {
        final c = await readOnce();
        final seen = <AsyncValue<SnakesReading>>[];
        c.listen(read, (_, next) => seen.add(next));

        // A live event: the game is read again, and that read is slow. The
        // server answers it as it was: nobody has rolled.
        final slow = Completer<void>();
        gateway.holdNext('getState', slow);
        c.invalidate(read);
        c.read(read);
        expect(gateway.count('getState'), 2);

        final reply = snakesReading(const SnakesFacts().after([3]));
        snakesWriteLanded(c, 's1', reply: reply);
        expect(c.read(read).value, same(reply));
        expect(seen, isNotEmpty);
        seen.clear();

        // The read asked for after the slow one is held too, so what the
        // slow one left behind can be seen.
        final after = Completer<void>();
        gateway.holdNext('getState', after);
        gateway.game = const SnakesFacts().after([3, 4]);
        slow.complete();
        await settle();
        // The slow read did not replace the reply ...
        expect(c.read(read).valueOrNull, same(reply));
        expect(seen, isNotEmpty);
        for (final each in seen) {
          expect(each.valueOrNull?.session?.turns, hasLength(1));
        }
        // ... and the game is asked for once more.
        expect(gateway.count('getState'), 3);
        after.complete();
        await settle();
        expect(c.read(read).value!.session!.turns, hasLength(2));
        expect(gateway.count('getState'), 3);
      },
    );

    test(
      'a refresh nobody caused marks nothing, and asks once more when a read in flight settles',
      () async {
        final c = await readOnce();

        snakesReadAgain(c, 's1');
        await c.read(read.future);
        expect(gateway.count('getState'), 2);
        expect(c.read(landed), 0);

        final held = Completer<void>();
        gateway.holdNext('getState', held);
        snakesReadAgain(c, 's1');
        c.read(read);
        expect(gateway.count('getState'), 3);
        // In flight: not dropped now ...
        snakesReadAgain(c, 's1');
        snakesReadAgain(c, 's1');
        c.read(read);
        expect(gateway.count('getState'), 3);
        held.complete();
        await settle();
        // ... and asked once more when it settles, once.
        await c.read(read.future);
        expect(gateway.count('getState'), 4);
        await settle();
        expect(gateway.count('getState'), 4);
        expect(c.read(landed), 0);
      },
    );

    group('a read-again skipped while a read is in flight asks once more', () {
      late Completer<void> held;

      Future<ProviderContainer> invitedAndHeld({required bool fails}) async {
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        c.listen(read, (_, __) {});
        await c.read(read.future);
        // A read in flight (a live event's), asked before the partner joined.
        gateway.holdNext('getState', held = Completer<void>());
        if (fails) gateway.failNext('getState', Exception('socket closed'));
        c.invalidate(read);
        c.read(read);
        expect(gateway.count('getState'), 2);
        gateway.signedIn = snakesPartner;
        await gateway.acceptSession('s1');
        gateway.signedIn = snakesMe;
        snakesReadAgain(c, 's1'); // skipped: one is in flight
        expect(gateway.count('getState'), 2);
        return c;
      }

      test('when the read in flight answers the old state', () async {
        final c = await invitedAndHeld(fails: false);
        held.complete();
        await settle();
        expect(gateway.count('getState'), 3);
        final value = c.read(read);
        expect(value.isLoading, isFalse);
        expect(value.value!.session!.status, 'active');
        expect(snakesStepFor(value.value!), SnakesStepKind.play);
      });

      test('when the read in flight fails', () async {
        final c = await invitedAndHeld(fails: true);
        held.complete();
        await settle();
        expect(gateway.count('getState'), 3);
        final value = c.read(read);
        expect(value.hasError, isFalse);
        expect(value.value!.session!.status, 'active');
      });
    });
  });

  group('the roll', () {
    test(
      'a roll folds its reply into the read: the turn passes with no second call',
      () async {
        final c = await readOnce();
        gateway.dice.add(3);
        final outcome = await rollSnakesDie(c, 's1', round: 1);
        expect(outcome, SnakesRollOutcome.folded);
        final value = c.read(read);
        expect(value.isLoading, isFalse);
        final session = value.value!.session!;
        expect((session.positionA, session.positionB), (0, 3));
        expect(session.currentTurnUserId, snakesPartner);
        expect(session.currentRound, 2);
        expect(session.turns.single.dieRoll, 3);
        // Who has just rolled is not told it is their roll.
        expect(snakesCanRoll(value.value!), isFalse);
        expect(snakesRereading(c, 's1'), isFalse);
        expect(c.read(landed), 1);
        await settle();
        expect(gateway.count('getState'), 1);
        // It is what the server holds.
        gateway.signedIn = snakesMe;
        expect(
          drawn(value.value!),
          drawn(
            SnakesReading(
              session: await gateway.getState('s1'),
              viewerId: snakesMe,
            ),
          ),
        );
      },
    );

    test(
      'my own roll\'s live event, after its reply, changes nothing and counts it once',
      () async {
        final c = await readOnce();
        gateway.dice.add(3);
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.folded,
        );
        final folded = c.read(read).value!;
        expect(c.read(landed), 1);

        // Every roll fires a live event for both phones: the gate drops the
        // read, which answers the same state.
        c.invalidate(read);
        final after = await c.read(read.future);
        expect(gateway.count('getState'), 2);
        expect(drawn(after), drawn(folded));
        expect(
          after.session!.turns.where((t) => t.roundNumber == 1),
          hasLength(1),
        );
        expect(c.read(landed), 1);
        // Still not mine to roll.
        expect(snakesCanRoll(after), isFalse);
      },
    );

    test(
      'a roll whose own live event got there first installs nothing',
      () async {
        final c = await readOnce();
        gateway.dice.add(3);
        final held = Completer<void>();
        gateway.holdNext('rollDie', held);
        final rolling = rollSnakesDie(c, 's1', round: 1);
        await settle();
        // The server has rolled; its live event is heard before the reply.
        c.invalidate(read);
        final event = await c.read(read.future);
        expect(gateway.count('getState'), 2);
        expect(event.session!.turns.single.roundNumber, 1);

        held.complete();
        expect(await rolling, SnakesRollOutcome.known);
        expect(c.read(landed), 0);
        await settle();
        expect(gateway.count('getState'), 2);
        expect(c.read(read).value, same(event));
        expect(snakesRereading(c, 's1'), isFalse);
      },
    );

    test(
      'a roll whose live event is being read when the reply lands is folded, then read once more',
      () async {
        final c = await readOnce();
        gateway.dice.add(3);
        final held = Completer<void>();
        gateway.holdNext('rollDie', held);
        final rolling = rollSnakesDie(c, 's1', round: 1);
        await settle();
        // The event's read is slow, and the reply comes first.
        final slow = Completer<void>();
        gateway.holdNext('getState', slow);
        c.invalidate(read);
        c.read(read);
        held.complete();
        expect(await rolling, SnakesRollOutcome.folded);
        final folded = c.read(read).value!;
        expect(folded.session!.turns.single.roundNumber, 1);
        slow.complete();
        await settle();
        // Once more after the slow read: the same game, the roll once.
        expect(gateway.count('getState'), 3);
        expect(drawn(c.read(read).value!), drawn(folded));
        expect(c.read(landed), 1);
      },
    );

    test('a roll the server already had is read again, never folded', () async {
      final c = await readOnce();
      gateway.dice.add(3);
      // The server rolls, and the reply is lost on the way back.
      gateway.failNext('rollDie', Exception('connection reset'), applied: true);
      final outcome = await rollSnakesDie(c, 's1', round: 1);
      expect(outcome, SnakesRollOutcome.rereading);
      // The same round, sent again: answered existing.
      expect(gateway.count('rollDie'), 2);
      expect(
        [
          for (final call in gateway.log)
            if (call.name == 'rollDie') call.round,
        ],
        [1, 1],
      );
      // The first reply (lost) was the roll; the second the stored roll.
      expect(gateway.rollReplies, hasLength(2));
      expect(gateway.rollReplies.first['existing'], isFalse);
      expect(gateway.rollReplies.last['existing'], isTrue);
      expect(gateway.game!.rolls, hasLength(1));
      expect(c.read(landed), 1);
      expect(snakesRereading(c, 's1'), isTrue);
      final value = await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(value.session!.turns.single.dieRoll, 3);
      expect(snakesRereading(c, 's1'), isFalse);
    });

    test(
      'a roll whose request never reached the server is rolled by the resend',
      () async {
        final c = await readOnce();
        gateway.dice.add(5);
        gateway.failNext('rollDie', Exception('timeout'));
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.folded,
        );
        expect(
          [
            for (final call in gateway.log)
              if (call.name == 'rollDie') call.round,
          ],
          [1, 1],
        );
        expect(c.read(read).value!.session!.positionB, 5);
        await settle();
        expect(gateway.count('getState'), 1);
      },
    );

    group('a reply the server sent but that cannot be read', () {
      // The server rolled (applied: true): the roll is made, the reply is
      // garbage (SnakesRollReply.fromJson threw).
      test(
        'sent again, the stored roll is answered: read again, one roll',
        () async {
          final c = await readOnce();
          gateway.dice.add(3);
          gateway.failNext(
            'rollDie',
            const FormatException('no die_roll'),
            applied: true,
          );
          expect(
            await rollSnakesDie(c, 's1', round: 1),
            SnakesRollOutcome.rereading,
          );
          expect(gateway.rollReplies.last['existing'], isTrue);
          expect(gateway.game!.rolls, hasLength(1));
          final value = await c.read(read.future);
          expect(value.session!.turns.single.dieRoll, 3);
          expect(c.read(landed), 1);
        },
      );

      test(
        'unreadable twice: no failure over a roll that was made -- read again, the roll shown',
        () async {
          final c = await readOnce();
          gateway.dice.add(3);
          gateway.failNext(
            'rollDie',
            const FormatException('no die_roll'),
            applied: true,
          );
          gateway.onCall = (name) {
            if (name == 'rollDie' && gateway.count('rollDie') == 1) {
              gateway.failNext(
                'rollDie',
                const FormatException('no die_roll'),
                applied: true,
              );
            }
          };
          final outcome = await rollSnakesDie(c, 's1', round: 1);
          gateway.onCall = null;
          expect(outcome, SnakesRollOutcome.rereading);
          // The same round twice, never a third: one roll on the server.
          expect(
            [
              for (final call in gateway.log)
                if (call.name == 'rollDie') call.round,
            ],
            [1, 1],
          );
          expect(gateway.game!.rolls, hasLength(1));
          expect(c.read(landed), 1);
          final value = await c.read(read.future);
          expect(value.session!.turns.single.dieRoll, 3);
          expect(snakesCanRoll(value), isFalse);
          // Control: lost twice on the way (an Exception, not a reply) is
          // the failure in place -- "lost twice, it fails in place".
        },
      );

      test(
        'unreadable, then the resend lost: no failure over a roll that was made -- read again, the roll shown',
        () async {
          final c = await readOnce();
          gateway.dice.add(3);
          gateway.failNext(
            'rollDie',
            const FormatException('no die_roll'),
            applied: true,
          );
          gateway.onCall = (name) {
            if (name == 'rollDie' && gateway.count('rollDie') == 1) {
              gateway.failNext('rollDie', Exception('offline'));
            }
          };
          final outcome = await rollSnakesDie(c, 's1', round: 1);
          gateway.onCall = null;
          expect(outcome, SnakesRollOutcome.rereading);
          expect(
            [
              for (final call in gateway.log)
                if (call.name == 'rollDie') call.round,
            ],
            [1, 1],
          );
          expect(gateway.game!.rolls, hasLength(1));
          expect(c.read(landed), 1, reason: 'the write marked');
          final value = await c.read(read.future);
          expect(gateway.count('getState'), 2, reason: 'the read asked again');
          expect(value.session!.turns.single.dieRoll, 3);
          expect(snakesCanRoll(value), isFalse);
          // Control: nothing answered, the same lost resend is the failure
          // in place -- "lost twice, it fails in place and invalidates
          // nothing", below.
        },
      );
    });

    test('lost twice, it fails in place and invalidates nothing', () async {
      final c = await readOnce();
      final before = c.read(read).value;
      gateway.failNext('rollDie', Exception('offline'));
      gateway.onCall = (name) {
        if (name == 'rollDie' && gateway.count('rollDie') == 1) {
          gateway.failNext('rollDie', Exception('offline again'));
        }
      };
      await expectLater(
        rollSnakesDie(c, 's1', round: 1),
        throwsA(
          isA<Exception>().having((e) => '$e', 'text', contains('again')),
        ),
      );
      gateway.onCall = null;
      expect(gateway.count('rollDie'), 2);
      await settle();
      expect(c.read(read).value, same(before));
      expect(gateway.count('getState'), 1);
      expect(c.read(landed), 0);
      expect(c.read(snakesNotSetUpProvider('s1')), isFalse);
      // The die works again.
      gateway.dice.add(4);
      expect(await rollSnakesDie(c, 's1', round: 1), SnakesRollOutcome.folded);
    });

    test(
      'refused because the game moved, it is read again and nothing fails',
      () async {
        const news = [
          'NOT_YOUR_TURN',
          'GAME_OVER',
          'SESSION_EXPIRED',
          'INVALID_INPUT',
          'NOT_FOUND',
          'FORBIDDEN',
        ];
        expect(news, isNotEmpty);
        for (final code in news) {
          final c = container();
          c.listen(read, (_, __) {});
          await c.read(read.future);
          final asked = gateway.count('getState');
          gateway.failNext('rollDie', snakesRefusal(code));
          expect(
            await rollSnakesDie(c, 's1', round: 1),
            SnakesRollOutcome.rereading,
            reason: code,
          );
          expect(c.read(landed), 1, reason: code);
          expect(snakesRereading(c, 's1'), isTrue, reason: code);
          await c.read(read.future);
          expect(gateway.count('getState'), asked + 1, reason: code);
          expect(snakesRereading(c, 's1'), isFalse, reason: code);
        }

        // The server's own: a day-old game opened from a card reads active
        // (the state read sweeps nothing); the roll finds it lapsed (D18).
        gateway.game = const SnakesFacts(startedAt: Duration(hours: -25));
        final c = container();
        c.listen(read, (_, __) {});
        expect(snakesStepFor(await c.read(read.future)), SnakesStepKind.play);
        gateway.dice.add(3);
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.rereading,
        );
        final now = await c.read(read.future);
        expect(snakesStepFor(now), SnakesStepKind.endedUnplayed);
        expect(snakesCanRoll(now), isFalse);
        // The partner rolled on another phone: NOT_YOUR_TURN, and the read
        // shows their roll.
        gateway.game = const SnakesFacts();
        final d = container();
        d.listen(read, (_, __) {});
        await d.read(read.future);
        gateway.game = const SnakesFacts(currentTurn: snakesPartner);
        expect(
          await rollSnakesDie(d, 's1', round: 1),
          SnakesRollOutcome.rereading,
        );
        expect(gateway.dice, [3]);
        gateway.dice.clear();
        expect(snakesCanRoll(await d.read(read.future)), isFalse);
      },
    );

    test('the limiter is waited out, twice at most', () async {
      final c = await readOnce();
      gateway.dice.add(3);
      gateway.failNext('rollDie', snakesRefusal('RATE_LIMITED'));
      expect(await rollSnakesDie(c, 's1', round: 1), SnakesRollOutcome.folded);
      expect(gateway.waits, [const Duration(milliseconds: 1100)]);
      expect(gateway.count('rollDie'), 2);

      // Three refusals: the third is the failure, said in place.
      gateway.game = const SnakesFacts();
      final d = container();
      d.listen(read, (_, __) {});
      await d.read(read.future);
      gateway.waits.clear();
      final rolls = gateway.count('rollDie');
      final asked = gateway.count('getState');
      gateway.failNext('rollDie', snakesRefusal('RATE_LIMITED'));
      gateway.onCall = (name) {
        if (name == 'rollDie' && gateway.count('rollDie') < rolls + 3) {
          gateway.failNext('rollDie', snakesRefusal('RATE_LIMITED'));
        }
      };
      await expectLater(
        rollSnakesDie(d, 's1', round: 1),
        throwsA(
          isA<SnakesApiError>().having((e) => e.code, 'code', 'RATE_LIMITED'),
        ),
      );
      gateway.onCall = null;
      expect(gateway.count('rollDie'), rolls + 3);
      expect(gateway.waits, [
        const Duration(milliseconds: 1100),
        const Duration(milliseconds: 1100),
      ]);
      await settle();
      expect(gateway.count('getState'), asked);
      expect(d.read(landed), 0);
    });

    test(
      'a roll on a game with no board marks it could not be set up',
      () async {
        gateway.game = const SnakesFacts(boardVersion: null);
        final c = await readOnce();
        expect(c.read(snakesNotSetUpProvider('s1')), isFalse);
        gateway.dice.add(3);
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.rereading,
        );
        expect(c.read(snakesNotSetUpProvider('s1')), isTrue);
        // Another game is not marked.
        expect(c.read(snakesNotSetUpProvider('s2')), isFalse);
        // The read still shows play: the payload hides the missing board.
        expect(snakesStepFor(await c.read(read.future)), SnakesStepKind.play);
        expect(gateway.dice, [3]);
        gateway.dice.clear();
      },
    );

    test('refused twice for the same round, the game cannot move', () async {
      final c = await readOnce();
      gateway.failNext('rollDie', snakesRefusal('NOT_YOUR_TURN'));
      expect(
        await rollSnakesDie(c, 's1', round: 1),
        SnakesRollOutcome.rereading,
      );
      expect(c.read(snakesNotSetUpProvider('s1')), isFalse);
      await c.read(read.future);
      gateway.failNext('rollDie', snakesRefusal('NOT_YOUR_TURN'));
      expect(
        await rollSnakesDie(c, 's1', round: 1),
        SnakesRollOutcome.rereading,
      );
      expect(c.read(snakesNotSetUpProvider('s1')), isTrue);

      // Control: a different round between them.
      final second = container();
      second.listen(read, (_, __) {});
      await second.read(read.future);
      gateway.failNext('rollDie', snakesRefusal('INVALID_INPUT'));
      expect(
        await rollSnakesDie(second, 's1', round: 1),
        SnakesRollOutcome.rereading,
      );
      gateway.game = const SnakesFacts().after([3, 4]);
      await second.read(read.future);
      gateway.failNext('rollDie', snakesRefusal('INVALID_INPUT'));
      expect(
        await rollSnakesDie(second, 's1', round: 3),
        SnakesRollOutcome.rereading,
      );
      expect(second.read(snakesNotSetUpProvider('s1')), isFalse);
      await second.read(read.future);
      gateway.failNext('rollDie', snakesRefusal('INVALID_INPUT'));
      expect(
        await rollSnakesDie(second, 's1', round: 3),
        SnakesRollOutcome.rereading,
      );
      expect(second.read(snakesNotSetUpProvider('s1')), isTrue);
    });

    test(
      'two refusals of a round with no read landed between do not mark a healthy game',
      () async {
        final c = await readOnce();
        // The turn has passed on the server; my read is stale.
        gateway.game = const SnakesFacts(currentTurn: snakesPartner);
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.rereading,
        );
        // Still being read again: the old value is held.
        expect(c.read(read).isLoading, isTrue);
        expect(c.read(read).valueOrNull, isNotNull);
        // A second roll from that same stale value, before any read landed.
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.rereading,
        );
        expect(gateway.count('rollDie'), 2);
        expect(c.read(snakesNotSetUpProvider('s1')), isFalse);
        // And the game reads as it is.
        final now = await c.read(read.future);
        expect(now.session!.currentTurnUserId, snakesPartner);
        expect(snakesCanRoll(now), isFalse);
      },
    );

    test(
      'refused, then a read shows the partner\'s turn: nothing marked, the game as it is',
      () async {
        final c = await readOnce();
        gateway.game = const SnakesFacts(currentTurn: snakesPartner);
        expect(
          await rollSnakesDie(c, 's1', round: 1),
          SnakesRollOutcome.rereading,
        );
        final now = await c.read(read.future);
        expect(snakesCanRoll(now), isFalse);
        await expectLater(
          rollSnakesDie(c, 's1', round: 1),
          throwsA(isA<GameWriteDeclined>()),
        );
        expect(gateway.count('rollDie'), 1);
        expect(c.read(snakesNotSetUpProvider('s1')), isFalse);
      },
    );

    test(
      'the server\'s own limiter is waited out, and the roll is made',
      () async {
        // I rolled round 1 half a second ago; the partner round 2 just now.
        gateway.game = const SnakesFacts().after(
          [3, 4],
          startAt: const Duration(milliseconds: -500),
          spacing: const Duration(milliseconds: 400),
        );
        final c = await readOnce();
        expect(c.read(read).value!.session!.currentRound, 3);
        gateway.dice.add(2);
        expect(
          await rollSnakesDie(c, 's1', round: 3),
          SnakesRollOutcome.folded,
        );
        expect(gateway.count('rollDie'), 2);
        expect(gateway.waits, [const Duration(milliseconds: 1100)]);
        expect(gateway.now, const Duration(milliseconds: 1100));
        expect(c.read(read).value!.session!.turns.last.roundNumber, 3);
      },
    );

    test(
      'a read made for another account since the call is not folded into: it is read again',
      () async {
        final c = await readOnce();
        expect(c.read(read).value!.viewerId, snakesMe);
        // The partner signs in on this phone and the game is read for them;
        // the server answers that read before my roll below.
        gateway.signedIn = snakesPartner;
        final theirRead = Completer<void>();
        gateway.holdNext('getState', theirRead);
        c.invalidate(read);
        c.read(read);
        // My roll, asked from the value still held (mine), as me.
        gateway.signedIn = snakesMe;
        gateway.dice.add(3);
        final rollHeld = Completer<void>();
        gateway.holdNext('rollDie', rollHeld);
        final rolling = rollSnakesDie(c, 's1', round: 1);
        await settle();
        // Their read lands first: it holds no roll, and is the partner's.
        theirRead.complete();
        await settle();
        expect(c.read(read).value!.viewerId, snakesPartner);
        expect(c.read(read).value!.session!.turns, isEmpty);
        rollHeld.complete();
        expect(await rolling, SnakesRollOutcome.rereading);
        expect(c.read(landed), 1);
        final again = await c.read(read.future);
        expect(again.viewerId, snakesMe);
        expect(again.session!.turns.single.playerId, snakesMe);
      },
    );

    test('a roll asked for after the turn passed sends nothing', () async {
      // Never read: nothing to roll from, and nothing read for it.
      final cold = container();
      await expectLater(
        rollSnakesDie(cold, 's1', round: 1),
        throwsA(isA<GameWriteDeclined>()),
      );
      expect(gateway.calls, isEmpty);

      gateway.game = const SnakesFacts(currentTurn: snakesPartner);
      final c = await readOnce();
      await expectLater(
        rollSnakesDie(c, 's1', round: 1),
        throwsA(isA<GameWriteDeclined>()),
      );
      // Mine, but another round than the read's.
      gateway.game = const SnakesFacts();
      c.invalidate(read);
      await c.read(read.future);
      await expectLater(
        rollSnakesDie(c, 's1', round: 2),
        throwsA(isA<GameWriteDeclined>()),
      );
      // Over.
      gateway.game = const SnakesFacts(positionB: 97).after([3]);
      c.invalidate(read);
      await c.read(read.future);
      await expectLater(
        rollSnakesDie(c, 's1', round: 2),
        throwsA(isA<GameWriteDeclined>()),
      );
      expect(gateway.calls, isNot(contains('rollDie')));
      expect(c.read(landed), 0);
      // Control: on my turn, the round the read holds, it is sent.
      gateway.game = const SnakesFacts();
      c.invalidate(read);
      await c.read(read.future);
      gateway.dice.add(1);
      await rollSnakesDie(c, 's1', round: 1);
      expect(gateway.calls, contains('rollDie'));
    });

    test('a reply made for another account is not folded', () async {
      final c = await readOnce();
      expect(c.read(read).value!.viewerId, snakesMe);
      // Another account signs in on the phone; on the server it is now that
      // account's roll.
      gateway.signedIn = snakesPartner;
      gateway.game = const SnakesFacts(currentTurn: snakesPartner);
      gateway.dice.add(3);
      expect(
        await rollSnakesDie(c, 's1', round: 1),
        SnakesRollOutcome.rereading,
      );
      expect(c.read(landed), 1);
      final again = await c.read(read.future);
      expect(again.viewerId, snakesPartner);
      expect(again.session!.positionA, 3);
    });
  });

  group('the guarded decline', () {
    test(
      'a decline is sent only after reading that the game is still as the button saw it',
      () async {
        // Not now, on an invitation still open.
        gateway.game = const SnakesFacts.invited();
        final c = container();
        expect(await snakesDeclineWhile(c, 's1', status: 'invited'), isNull);
        expect(gateway.calls, ['getState', 'declineSession']);
        expect(gateway.game!.status, 'abandoned');
        // It marks nothing: its caller does.
        expect(c.read(landed), 0);

        // Leave game, on a game still in play.
        gateway.game = const SnakesFacts(sessionId: 's2').after([3]);
        gateway.log.clear();
        expect(await snakesDeclineWhile(c, 's2', status: 'active'), isNull);
        expect(gateway.calls, ['getState', 'declineSession']);
        expect(gateway.game!.status, 'abandoned');
      },
    );

    test(
      'a stale Cancel ends nothing: the game the partner is playing is read, not declined',
      () async {
        // I sent it; the screen drew Cancel invitation.
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        c.listen(read, (_, __) {});
        expect(
          snakesStepFor(await c.read(read.future)),
          SnakesStepKind.invitationSent,
        );
        // The partner joins and rolls before the tap.
        gateway.signedIn = snakesPartner;
        await gateway.acceptSession('s1');
        gateway.dice.add(4);
        await gateway.rollDie(sessionId: 's1', roundNumber: 1);
        gateway.signedIn = snakesMe;
        gateway.log.clear();

        final seen = await snakesDeclineWhile(c, 's1', status: 'invited');
        expect(seen, isNotNull);
        expect(seen!.viewerId, snakesMe);
        expect(seen.session!.status, 'active');
        expect(snakesStepFor(seen), SnakesStepKind.play);
        expect(snakesCanRoll(seen), isTrue);
        expect(gateway.calls, ['getState']);
        expect(gateway.calls, isNot(contains('declineSession')));
        expect(gateway.game!.status, 'active');

        // Not now on the partner's side, the same.
        gateway.signedIn = snakesPartner;
        final theirs = await snakesDeclineWhile(c, 's1', status: 'invited');
        expect(theirs!.session!.status, 'active');
        expect(gateway.calls, isNot(contains('declineSession')));

        // Leave on a game that has since finished: nothing is sent.
        gateway.signedIn = snakesMe;
        gateway.game = const SnakesFacts(positionB: 97).after([3]);
        final over = await snakesDeclineWhile(c, 's1', status: 'active');
        expect(over!.session!.status, 'completed');
        expect(gateway.calls, isNot(contains('declineSession')));

        // Control: an invitation still open is declined.
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        expect(await snakesDeclineWhile(c, 's1', status: 'invited'), isNull);
        expect(gateway.calls.last, 'declineSession');
      },
    );

    test(
      'the check read failing fails the decline in place; no such game is an answer',
      () async {
        gateway.game = const SnakesFacts.invited();
        final c = container();
        gateway.failNext('getState', Exception('offline'));
        await expectLater(
          snakesDeclineWhile(c, 's1', status: 'invited'),
          throwsA(isA<Exception>()),
        );
        expect(gateway.calls, ['getState']);
        expect(gateway.game!.status, 'invited');

        gateway.failNext('getState', snakesRefusal('UNKNOWN'));
        await expectLater(
          snakesDeclineWhile(c, 's1', status: 'invited'),
          throwsA(isA<SnakesApiError>()),
        );

        final missing = await snakesDeclineWhile(c, 'gone', status: 'invited');
        expect(missing!.session, isNull);
        expect(snakesStepFor(missing), SnakesStepKind.notFound);
        gateway.signedIn = 'stranger';
        final forbidden = await snakesDeclineWhile(c, 's1', status: 'invited');
        expect(forbidden!.session, isNull);
        expect(gateway.calls, isNot(contains('declineSession')));

        // The decline itself failing is thrown, after the check read.
        gateway.signedIn = snakesMe;
        gateway.failNext('declineSession', Exception('offline'));
        await expectLater(
          snakesDeclineWhile(c, 's1', status: 'invited'),
          throwsA(isA<Exception>()),
        );
        expect(gateway.calls.sublist(gateway.calls.length - 2), [
          'getState',
          'declineSession',
        ]);
        expect(c.read(landed), 0);
      },
    );

    test('a decline carries the state its button was drawn for', () async {
      // Not now / Cancel invitation: drawn for an invitation.
      gateway.game = const SnakesFacts.invited();
      final c = container();
      expect(await snakesDeclineWhile(c, 's1', status: 'invited'), isNull);
      // Leave game / End this game: drawn for a game in play.
      gateway.game = const SnakesFacts(sessionId: 's2').after([3]);
      expect(await snakesDeclineWhile(c, 's2', status: 'active'), isNull);
      final sent = [
        for (final call in gateway.log)
          if (call.name == 'declineSession') (call.sessionId, call.whileStatus),
      ];
      expect(sent, [('s1', 'invited'), ('s2', 'active')]);
      expect(gateway.games['s1']!.status, 'abandoned');
      expect(gateway.games['s2']!.status, 'abandoned');
    });

    test(
      'the partner\'s Join landing between the read and the write ends nothing: the game as it is now is returned',
      () async {
        // I sent it; the screen drew Cancel invitation.
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        // The check read is answered "invited", and its reply held.
        final held = Completer<void>();
        gateway.holdNext('getState', held);
        final pending = snakesDeclineWhile(c, 's1', status: 'invited');
        await settle();
        expect(gateway.calls, ['getState']);
        // The partner's Join lands before the decline is sent.
        gateway.signedIn = snakesPartner;
        await gateway.acceptSession('s1');
        gateway.signedIn = snakesMe;
        expect(gateway.game!.status, 'active');
        held.complete();

        final now = await pending;
        expect(gateway.calls, [
          'getState',
          'acceptSession',
          'declineSession',
          'getState',
        ]);
        expect(gateway.log[2].whileStatus, 'invited');
        // The game as it is now: joined, the partner's roll.
        expect(now, isNotNull);
        expect(now!.viewerId, snakesMe);
        expect(now.session!.status, 'active');
        expect(now.session!.currentTurnUserId, snakesPartner);
        // Nothing was ended.
        expect(gateway.game!.status, 'active');
        expect(gateway.game!.currentTurn, snakesPartner);
        // It marks nothing: its caller does.
        expect(c.read(landed), 0);
      },
    );

    test('a game already ended when the decline lands counts as done', () async {
      // Their invitation; they cancel it between my read and my Not now.
      gateway.game = const SnakesFacts.invited();
      final c = container();
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.game = gateway.game!.copyWith(
            status: 'abandoned',
            currentTurn: null,
          );
        }
      };
      expect(await snakesDeclineWhile(c, 's1', status: 'invited'), isNull);
      expect(gateway.calls, ['getState', 'declineSession']);
      expect(gateway.game!.status, 'abandoned');
    });

    test('a refusal that is not STATE_CHANGED is a failure, as before', () async {
      gateway.game = const SnakesFacts.invited();
      final c = container();
      final errors = <Object>[
        snakesRefusal('FORBIDDEN'),
        snakesRefusal('UNKNOWN'),
        // The write guard's raw exception: the couple is paused or ended.
        const PostgrestException(message: 'lifecycle:not_active', code: 'P0001'),
      ];
      expect(errors, isNotEmpty);
      for (final error in errors) {
        gateway.log.clear();
        gateway.failNext('declineSession', error);
        await expectLater(
          snakesDeclineWhile(c, 's1', status: 'invited'),
          throwsA(same(error)),
        );
        // No read after it: nothing is drawn.
        expect(gateway.calls, ['getState', 'declineSession']);
        expect(gateway.game!.status, 'invited');
      }
      expect(c.read(landed), 0);
    });

    test(
      'STATE_CHANGED whose re-read fails is a failure: nothing is drawn from a read that was not made',
      () async {
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        // The partner joins as the decline is made, and the re-read fails.
        gateway.onCall = (name) {
          if (name == 'declineSession') {
            gateway.game = gateway.game!.copyWith(
              status: 'active',
              currentTurn: snakesPartner,
              startedAt: Duration.zero,
            );
            gateway.failNext('getState', Exception('offline'));
          }
        };
        await expectLater(
          snakesDeclineWhile(c, 's1', status: 'invited'),
          throwsA(
            isA<Exception>().having(
              (error) => error is SnakesApiError,
              'a refusal',
              isFalse,
            ),
          ),
        );
        expect(gateway.calls, ['getState', 'declineSession', 'getState']);
        expect(gateway.game!.status, 'active');
        expect(c.read(landed), 0);

        // The re-read answering FORBIDDEN is the first read's answer: no game.
        gateway.log.clear();
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        gateway.onCall = (name) {
          if (name == 'declineSession') {
            gateway.game = gateway.game!.copyWith(
              status: 'active',
              currentTurn: snakesPartner,
              startedAt: Duration.zero,
            );
            gateway.failNext('getState', snakesRefusal('FORBIDDEN'));
          }
        };
        final gone = await snakesDeclineWhile(c, 's1', status: 'invited');
        expect(gone, isNotNull);
        expect(gone!.session, isNull);
        expect(gone.viewerId, snakesMe);
        expect(gateway.calls, ['getState', 'declineSession', 'getState']);
        expect(gateway.game!.status, 'active');
      },
    );

    test(
      'STATE_CHANGED\'s re-read asks who is signed in at that moment',
      () async {
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        // The partner joins as the decline is made, and the phone switches to
        // the partner's account before the re-read.
        gateway.onCall = (name) {
          if (name == 'declineSession') {
            gateway.game = gateway.game!.copyWith(
              status: 'active',
              currentTurn: snakesPartner,
              startedAt: Duration.zero,
            );
            gateway.signedIn = snakesPartner;
          }
        };
        final now = await snakesDeclineWhile(c, 's1', status: 'invited');
        expect(gateway.calls, ['getState', 'declineSession', 'getState']);
        // The decline was made as me; the re-read as the partner.
        expect(gateway.log[1].caller, snakesMe);
        expect(gateway.log[2].caller, snakesPartner);
        expect(now, isNotNull);
        expect(now!.session!.status, 'active');
        expect(now.viewerId, snakesPartner);
        expect(gateway.game!.status, 'active');
      },
    );
  });

  group('the decline, against the server', () {
    late List<http.Request> requests;
    late http.Response Function(http.Request request) answer;

    http.Response reply(http.Request request, Object body, [int code = 200]) =>
        http.Response(
          jsonEncode(body),
          code,
          headers: {'content-type': 'application/json'},
          request: request,
        );

    SnakesGateway served() {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-anon-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return answer(request);
        }),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      final made = ProviderContainer(
        overrides: [snakesClientProvider.overrideWithValue(client)],
      );
      addTearDown(made.dispose);
      return made.read(snakesGatewayProvider);
    }

    setUp(() => requests = []);

    test(
      'a server with snakes_end_session is asked once, with the session and the expected state',
      () async {
        final server = served();
        answer = (request) => reply(request, {'ok': true, 'existing': false});
        for (final status in ['invited', 'active']) {
          requests.clear();
          await server.declineSession('s1', whileStatus: status);
          final request = requests.single;
          expect(request.method, 'POST');
          expect(request.url.path, '/rest/v1/rpc/snakes_end_session');
          expect(jsonDecode(request.body), {
            'p_session_id': 's1',
            'p_expected_status': status,
          });
        }

        // Already abandoned: one end is one end, and it is done.
        requests.clear();
        answer = (request) => reply(request, {'ok': true, 'existing': true});
        await server.declineSession('s1', whileStatus: 'invited');
        expect(requests.single.url.path, '/rest/v1/rpc/snakes_end_session');

        // With no state, the old function, as before.
        requests.clear();
        answer = (request) => reply(request, {'ok': true, 'existing': false});
        await server.declineSession('s1');
        expect(requests.single.url.path, '/rest/v1/rpc/snakes_decline_session');
        expect(jsonDecode(requests.single.body), {'p_session_id': 's1'});
      },
    );

    test('STATE_CHANGED comes back as its code, asked once', () async {
      final server = served();
      // snakes_error's fallback: the code survives, the sentence is not shown.
      answer =
          (request) => reply(request, {
            'code': 'STATE_CHANGED',
            'error': true,
            'message': 'Something went wrong. Please try again.',
          });
      await expectLater(
        server.declineSession('s1', whileStatus: 'active'),
        throwsA(
          isA<SnakesApiError>().having(
            (error) => error.code,
            'code',
            'STATE_CHANGED',
          ),
        ),
      );
      expect(requests, hasLength(1));
      expect(requests.single.url.path, '/rest/v1/rpc/snakes_end_session');
    });

    test('the write guard\'s raw exception is thrown as it came, asked once', () async {
      final server = served();
      answer =
          (request) => reply(request, {
            'code': 'P0001',
            'message': 'lifecycle:not_active',
            'details': null,
            'hint': null,
          }, 400);
      await expectLater(
        server.declineSession('s1', whileStatus: 'invited'),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.message,
            'message',
            'lifecycle:not_active',
          ),
        ),
      );
      expect(requests, hasLength(1));
    });
  });

  group('the standing', () {
    test('the standing: the open game and the newest finished one', () async {
      gateway.pastGames.addAll([
        SnakesPastGame(
          sessionId: 'f2',
          completedAt: DateTime.utc(2026, 11, 26),
        ),
        SnakesPastGame(
          sessionId: 'f1',
          completedAt: DateTime.utc(2026, 11, 20),
        ),
      ]);
      final c = container();
      final standing = await c.read(snakesStandingProvider(snakesMe).future);
      expect(standing.relationshipId, snakesRelationship);
      expect(standing.partnerId, snakesPartner);
      expect(standing.open?.session?.sessionId, 's1');
      expect(standing.open?.viewerId, snakesMe);
      expect(standing.lastFinishedId, 'f2');
      expect(gateway.log.single.relationshipId, snakesRelationship);
      expect(gateway.pastReads, [
        (relationshipId: snakesRelationship, limit: 1),
      ]);
      expect(snakesLandingState(standing).status, GameLandingStatus.yourTurn);

      // The game completed: no open game, and it is the newest finished.
      gateway.game = const SnakesFacts(positionB: 97).after([3]);
      c.invalidate(snakesStandingProvider);
      final done = await c.read(snakesStandingProvider(snakesMe).future);
      expect(done.open, isNull);
      expect(done.lastFinishedId, 's1');
      expect(snakesLandingState(done).status, GameLandingStatus.finished);

      // A past read that fails leaves the open game shown.
      gateway.game = const SnakesFacts(sessionId: 's2');
      gateway.pastReadsFail = true;
      c.invalidate(snakesStandingProvider);
      late SnakesStanding partial;
      final said = await quietly(() async {
        partial = await c.read(snakesStandingProvider(snakesMe).future);
      });
      expect(said.single, contains('the last finished game did not read'));
      expect(partial.open?.session?.sessionId, 's2');
      expect(partial.lastFinishedId, isNull);

      // The server's FORBIDDEN (the relationship has ended since the couple
      // was read): the couple is read again once, finds none, no couple.
      gateway.pastReadsFail = false;
      gateway.endedRelationships.add(snakesRelationship);
      c.invalidate(snakesStandingProvider);
      final asked = gateway.coupleReads.length;
      final ended = await c.read(snakesStandingProvider(snakesMe).future);
      expect(gateway.coupleReads, hasLength(asked + 1));
      expect(gateway.log.last.name, 'getActiveSession');
      expect(ended.relationshipId, isNull);
      expect(snakesLandingState(ended).status, GameLandingStatus.fresh);
    });

    test(
      'the standing is kept per account: a second account never meets the first\'s',
      () async {
        gateway.relationships['rel-2'] = (userA: 'b', userB: 'c');
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        final signedInNow = c.read(snakesSignedInNowProvider);
        final first = await c.read(
          snakesStandingProvider(signedInNow()).future,
        );
        expect(first.relationshipId, snakesRelationship);
        expect(first.open?.session?.sessionId, 's1');
        expect(snakesLandingState(first).status, GameLandingStatus.waiting);

        // The partner signs in on the same phone: their own side of it.
        gateway.signedIn = snakesPartner;
        final partners = snakesStandingProvider(signedInNow());
        expect(c.read(partners).hasValue, isFalse);
        final theirs = await c.read(partners.future);
        expect(theirs.open?.viewerId, snakesPartner);
        expect(theirs.partnerId, snakesMe);
        expect(snakesLandingState(theirs).status, GameLandingStatus.invited);

        // Another couple's account.
        gateway.signedIn = 'b';
        final other = await c.read(
          snakesStandingProvider(signedInNow()).future,
        );
        expect(other.relationshipId, 'rel-2');
        expect(other.partnerId, 'c');
        expect(other.open, isNull);
        expect(gateway.coupleReads, [snakesMe, snakesPartner, 'b']);
        expect(gateway.log.last.relationshipId, 'rel-2');
        // The first account's is still its own.
        expect(c.read(snakesStandingProvider(snakesMe)).value, same(first));
      },
    );

    test(
      'a standing kept for one account, recomputed while another is signed in, names its own side',
      () async {
        gateway.game = const SnakesFacts.invited(from: snakesMe);
        final c = container();
        c.listen(snakesStandingProvider(snakesMe), (_, __) {});
        await c.read(snakesStandingProvider(snakesMe).future);
        // The partner signs in; a write drops every standing, and the one
        // still listened to for 'me' is computed again.
        gateway.signedIn = snakesPartner;
        c.invalidate(snakesStandingProvider);
        final mine = await c.read(snakesStandingProvider(snakesMe).future);
        expect(mine.partnerId, snakesPartner);
        expect(mine.open?.viewerId, snakesMe);
        final landing = snakesLandingState(mine, partnerName: 'Ama');
        expect(landing.status, GameLandingStatus.waiting);
        expect(landing.captionFor(en), 'Invitation sent');
      },
    );

    test(
      'nobody signed in, or no couple: an empty standing, and the server is not asked',
      () async {
        final c = container(signedIn: null);
        expect(c.read(snakesSignedInNowProvider)(), isNull);
        final nobody = await c.read(snakesStandingProvider(null).future);
        expect(nobody.relationshipId, isNull);
        expect(nobody.open, isNull);
        expect(gateway.calls, isEmpty);
        expect(gateway.coupleReads, isEmpty);

        gateway.endedRelationships.add(snakesRelationship);
        final alone = container();
        final single = await alone.read(
          snakesStandingProvider(snakesMe).future,
        );
        expect(single.relationshipId, isNull);
        expect(gateway.coupleReads, [snakesMe]);
        expect(gateway.calls, isEmpty);
        expect(gateway.pastReads, isEmpty);

        // Control: with a couple it is.
        gateway.endedRelationships.clear();
        final paired = container();
        await paired.read(snakesStandingProvider(snakesMe).future);
        expect(gateway.calls, ['getActiveSession']);
        expect(gateway.pastReads, hasLength(1));
      },
    );

    test(
      'a couple read that fails is asked again: the standing and a create recover',
      () async {
        gateway.game = null;
        final c = container();
        gateway.coupleReadsFail = true;
        await expectLater(
          c.read(snakesStandingProvider(snakesMe).future),
          throwsA(isA<Exception>()),
        );
        await expectLater(createSnakesGame(c), throwsA(isA<Exception>()));
        expect(gateway.coupleReads, [snakesMe, snakesMe]);
        expect(gateway.count('createSession'), 0);

        // The connection is back, in the same app run.
        gateway.coupleReadsFail = false;
        c.invalidate(snakesStandingProvider);
        final standing = await c.read(snakesStandingProvider(snakesMe).future);
        expect(standing.relationshipId, snakesRelationship);
        final made = await createSnakesGame(c);
        expect(made, (relationshipId: snakesRelationship, sessionId: 's2'));
        expect(gateway.coupleReads, hasLength(3));
      },
    );

    test(
      'a couple read that finds none is asked again: a couple made since is met',
      () async {
        gateway.game = const SnakesFacts.invited();
        gateway.endedRelationships.add(snakesRelationship);
        final c = container();
        final alone = await c.read(snakesStandingProvider(snakesMe).future);
        expect(alone.relationshipId, isNull);
        await expectLater(
          createSnakesGame(c),
          throwsA(isA<SnakesNeedsRelationship>()),
        );

        // They pair, in the same app run.
        gateway.endedRelationships.clear();
        c.invalidate(snakesStandingProvider);
        final later = await c.read(snakesStandingProvider(snakesMe).future);
        expect(later.relationshipId, snakesRelationship);
        expect(
          snakesLandingState(later, partnerName: 'Ama').status,
          GameLandingStatus.invited,
        );
        expect(gateway.coupleReads, [snakesMe, snakesMe, snakesMe]);
      },
    );

    test(
      'a relationship that ended and another begun: the first standing after has the new one',
      () async {
        final c = container();
        final first = await c.read(snakesStandingProvider(snakesMe).future);
        expect(first.relationshipId, snakesRelationship);

        gateway.endedRelationships.add(snakesRelationship);
        gateway.relationships['rel-2'] = (userA: snakesMe, userB: 'kofi');
        gateway.game = const SnakesFacts.invited(
          sessionId: 'n1',
          relationshipId: 'rel-2',
          from: 'kofi',
          userA: snakesMe,
          userB: 'kofi',
        );
        c.invalidate(snakesStandingProvider);
        final next = await c.read(snakesStandingProvider(snakesMe).future);
        expect(next.relationshipId, 'rel-2');
        expect(next.partnerId, 'kofi');
        expect(next.open?.session?.sessionId, 'n1');
        expect(snakesLandingState(next).status, GameLandingStatus.invited);
        expect(
          [
            for (final call in gateway.log)
              if (call.name == 'getActiveSession') call.relationshipId,
          ],
          [snakesRelationship, snakesRelationship, 'rel-2'],
        );
      },
    );
  });

  group('the reads, against the server', () {
    late List<http.Request> requests;
    late Map<String, Object?> bodies;

    ProviderContainer served() {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-anon-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          final body = bodies[request.url.path];
          if (body == null) {
            return http.Response('not found', 404, request: request);
          }
          return http.Response(
            jsonEncode(body),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      final made = ProviderContainer(
        overrides: [snakesClientProvider.overrideWithValue(client)],
      );
      addTearDown(made.dispose);
      return made;
    }

    setUp(() {
      requests = [];
      bodies = {};
    });

    test(
      'past games: finished games of this couple, newest first, limited',
      () async {
        bodies['/rest/v1/game_sessions'] = [
          {'id': 'f2', 'completed_at': '2026-11-26T09:00:00+00:00'},
          {'id': 'f1', 'completed_at': '2026-11-20T18:30:00+00:00'},
        ];
        final c = served();
        final past = await c.read(snakesPastGamesReaderProvider)(
          'rel-1',
          limit: 20,
        );
        expect(past, hasLength(2));
        expect(past.first.sessionId, 'f2');
        expect(past.first.completedAt, DateTime.utc(2026, 11, 26, 9));
        expect(past.first.completedAt.isUtc, isTrue);
        expect(past.last.sessionId, 'f1');

        final request = requests.single;
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/game_sessions');
        final query = request.url.queryParameters;
        expect(query['select'], 'id,completed_at');
        expect(query['relationship_id'], 'eq.rel-1');
        expect(query['game_type'], 'eq.snakes_and_ladders');
        expect(query['status'], 'eq.completed');
        expect(query['order'], 'completed_at.desc.nullslast');
        expect(query['limit'], '20');
        expect(query.keys.toSet(), {
          'select',
          'relationship_id',
          'game_type',
          'status',
          'order',
          'limit',
        });
      },
    );

    test('the couple and the partner\'s name, against the server', () async {
      bodies['/rest/v1/relationships'] = {
        'id': 'rel-1',
        'user_a': 'ama',
        'user_b': 'me',
      };
      bodies['/rest/v1/profiles'] = {'display_name': '  Ama  '};
      final c = served();
      final couple = await c.read(snakesCoupleProvider('me').future);
      expect(
        couple,
        const SnakesCouple(relationshipId: 'rel-1', partnerId: 'ama'),
      );
      final relationships = requests.single.url.queryParameters;
      expect(relationships['or'], '(user_a.eq.me,user_b.eq.me)');
      expect(relationships['status'], 'eq.active');
      expect(relationships['chat_archived_at'], 'is.null');

      expect(await c.read(snakesPartnerNameProvider('ama').future), 'Ama');
      final profiles = requests.last.url.queryParameters;
      expect(requests.last.url.path, '/rest/v1/profiles');
      expect(profiles['id'], 'eq.ama');
      expect(profiles['select'], 'display_name');

      bodies['/rest/v1/profiles'] = {'display_name': '   '};
      expect(await c.read(snakesPartnerNameProvider('c').future), isNull);
    });
  });

  group('past games, create, and what was shown', () {
    test(
      'the Past games read is made again each time it is listened to',
      () async {
        gateway.pastGames.addAll([
          SnakesPastGame(
            sessionId: 'f2',
            completedAt: DateTime.utc(2026, 11, 26),
          ),
          SnakesPastGame(
            sessionId: 'f1',
            completedAt: DateTime.utc(2026, 11, 20),
          ),
        ]);
        final c = container();
        final opened = c.listen(snakesPastGamesProvider, (_, __) {});
        final first = await c.read(snakesPastGamesProvider.future);
        expect(first, isNotEmpty);
        expect([for (final game in first) game.sessionId], ['f2', 'f1']);
        expect(gateway.pastReads, [
          (relationshipId: snakesRelationship, limit: SnakesTiming.pastGames),
        ]);
        opened.close();
        await settle();

        c.listen(snakesPastGamesProvider, (_, __) {});
        await c.read(snakesPastGamesProvider.future);
        expect(gateway.pastReads, hasLength(2));

        // Nobody signed in, or no couple: none, and nothing asked.
        final nobody = container(signedIn: null);
        nobody.listen(snakesPastGamesProvider, (_, __) {});
        expect(await nobody.read(snakesPastGamesProvider.future), isEmpty);
        expect(gateway.pastReads, hasLength(2));
      },
    );

    test(
      'creating holds its key across a failure and drops it on success',
      () async {
        gateway.game = null;
        final c = container();
        await c.read(snakesStandingProvider(snakesMe).future);
        expect(gateway.count('getActiveSession'), 1);

        gateway.failNext('createSession', Exception('offline'));
        await expectLater(createSnakesGame(c), throwsA(isA<Exception>()));
        // Failed: the standing is left as it was.
        await c.read(snakesStandingProvider(snakesMe).future);
        expect(gateway.count('getActiveSession'), 1);

        final made = await createSnakesGame(c);
        expect(made, (relationshipId: snakesRelationship, sessionId: 's2'));
        expect(gateway.createKeys, hasLength(2));
        expect(gateway.createKeys[1], gateway.createKeys[0]);
        expect(
          gateway.createKeys[0],
          startsWith('snakes_and_ladders:$snakesRelationship:'),
        );
        // Made: the standing is read again.
        await c.read(snakesStandingProvider(snakesMe).future);
        expect(gateway.count('getActiveSession'), 2);

        // The next create has a key of its own; the server answers the game
        // already open.
        final again = await createSnakesGame(c);
        expect(again.sessionId, 's2');
        expect(gateway.createKeys, hasLength(3));
        expect(gateway.createKeys[2], isNot(gateway.createKeys[1]));

        // A failure keeps a key for its relationship only.
        gateway.failNext('createSession', Exception('offline'));
        await expectLater(createSnakesGame(c), throwsA(isA<Exception>()));
        gateway.relationships['rel-2'] = (userA: 'b', userB: 'c');
        gateway.signedIn = 'b';
        final theirs = await createSnakesGame(c);
        expect(theirs.relationshipId, 'rel-2');
        expect(gateway.createKeys, hasLength(5));
        expect(gateway.createKeys[4], startsWith('snakes_and_ladders:rel-2:'));
        expect(gateway.createKeys[4], isNot(gateway.createKeys[3]));
      },
    );

    test('the hourly limit is its own failure, in the game\'s words', () async {
      gateway.game = null;
      gateway.otherGamesThisHour = 5;
      final c = container();
      Object? failure;
      try {
        await createSnakesGame(c);
      } catch (error) {
        failure = error;
      }
      expect(failure, isA<SnakesTooManyGames>());
      expect(
        snakesStartFailureText(en, failure!),
        'That is enough new games for now. Try again in a little\u00A0while.',
      );
      expect(snakesStartFailureText(en, failure), SnakesStrings.tooManyGames(en));
      // Every other failure is the shell's sentence; never the server's.
      expect(
        snakesStartFailureText(en, snakesRefusal('INVALID_INPUT')),
        GameStrings.couldNotStart,
      );
      expect(
        snakesStartFailureText(en, Exception('offline')),
        GameStrings.couldNotStart,
      );
      expect(
        snakesStartFailureText(en, const SnakesNeedsRelationship()),
        GameStrings.needsRelationship,
      );
      expect(
        snakesStartFailureText(en, StateError('nobody')),
        GameStrings.couldNotStart,
      );
    });

    test('with no relationship nothing is created', () async {
      gateway.endedRelationships.add(snakesRelationship);
      final c = container();
      await expectLater(
        createSnakesGame(c),
        throwsA(isA<SnakesNeedsRelationship>()),
      );
      expect(gateway.count('createSession'), 0);

      // A couple the server no longer counts as active: its FORBIDDEN is no
      // relationship, and the couple is asked for again next time.
      gateway.endedRelationships.clear();
      final paired = container();
      await paired.read(snakesCoupleProvider(snakesMe).future);
      gateway.endedRelationships.add(snakesRelationship);
      await expectLater(
        createSnakesGame(paired),
        throwsA(isA<SnakesNeedsRelationship>()),
      );
      expect(gateway.count('createSession'), 1);
      final asked = gateway.coupleReads.length;
      await expectLater(
        createSnakesGame(paired),
        throwsA(isA<SnakesNeedsRelationship>()),
      );
      expect(gateway.coupleReads, hasLength(asked + 1));
      expect(gateway.count('createSession'), 1);

      // Nobody signed in: nothing asked.
      final nobody = container(signedIn: null);
      await expectLater(createSnakesGame(nobody), throwsA(isA<StateError>()));
      expect(gateway.count('createSession'), 1);
    });

    test('what has been shown is remembered per account and per game', () {
      final c = container();
      final watched = c.read(snakesWatchedProvider);
      expect(watched.through(snakesMe, 's1'), 0);
      watched.note(snakesMe, 's1', 3);
      expect(watched.through(snakesMe, 's1'), 3);
      // Never lowered.
      watched.note(snakesMe, 's1', 2);
      expect(watched.through(snakesMe, 's1'), 3);
      // Another account, another game: their own.
      expect(watched.through(snakesPartner, 's1'), 0);
      expect(watched.through(snakesMe, 's2'), 0);
      watched.note(snakesPartner, 's1', 1);
      expect(watched.through(snakesPartner, 's1'), 1);
      expect(watched.through(snakesMe, 's1'), 3);
      // Kept for the app run: the same object.
      expect(c.read(snakesWatchedProvider), same(watched));
    });

    test('the clock and the wait', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final since = c.read(snakesClockProvider)();
      final first = since();
      expect(first, greaterThanOrEqualTo(Duration.zero));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(since(), greaterThan(first));
      // A wait in the app is a real one.
      final waited = Stopwatch()..start();
      await c.read(snakesWaitProvider)(const Duration(milliseconds: 20));
      expect(
        waited.elapsed,
        greaterThanOrEqualTo(const Duration(milliseconds: 20)),
      );
    });
  });
}

/// The client's account, which a test changes as a sign-out and a sign-in
/// would.
class _SwitchingAuth extends Fake implements GoTrueClient {
  String? userId;

  @override
  User? get currentUser {
    final id = userId;
    return id == null
        ? null
        : User(
          id: id,
          appMetadata: const {},
          userMetadata: const {},
          aud: 'authenticated',
          createdAt: '2026-11-01T00:00:00Z',
        );
  }
}

class _AuthClient extends Fake implements SupabaseClient {
  _AuthClient(this._auth);

  final _SwitchingAuth _auth;

  @override
  GoTrueClient get auth => _auth;
}
