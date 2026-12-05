import 'dart:async';

import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/word_hunt_fakes.dart';

/// The fake stands in for the server in five later tasks: where it could
/// differ from the server in a way a screen would pass on, it is pinned.
void main() {
  test(
    'the relationship\'s own user_a and user_b go to both partners',
    () async {
      final mine = const WordHuntFacts().payload;
      final theirs = const WordHuntFacts().swapped.payload;
      expect(mine['user_a'], wordHuntPartner);
      expect(mine['user_b'], wordHuntMe);
      expect(theirs['user_a'], mine['user_a']);
      expect(theirs['user_b'], mine['user_b']);
      // Only partner_id says who the other one is.
      expect(mine['partner_id'], wordHuntPartner);
      expect(theirs['partner_id'], wordHuntMe);

      // The same through the gateway, for each account.
      final gateway = FakeWordHuntGateway();
      final forMe = await gateway.getState('s1');
      gateway.signedIn = wordHuntPartner;
      final forThem = await gateway.getState('s1');
      expect((forMe.userA, forMe.userB), (forThem.userA, forThem.userB));
      expect(forMe.userA, isNot(wordHuntMe));
      expect(forThem.partnerId, wordHuntMe);
    },
  );

  test('a hunt that ended stays readable after the next is made', () async {
    final gateway = FakeWordHuntGateway(
      hunt: const WordHuntFacts(
        status: 'completed',
        started: true,
        mine: WordHuntStatus.found,
        partnerStarted: true,
        partner: WordHuntStatus.gaveUp,
      ),
    );
    final made = await gateway.createSession(
      relationshipId: wordHuntRelationship,
      idempotencyKey: 'k1',
    );
    expect(made, 's2');
    expect(gateway.hunt!.sessionId, 's2');
    expect(gateway.hunts.keys, ['s1', 's2']);

    final finished = await gateway.getState('s1');
    expect(finished.status, 'completed');
    expect(finished.bothTerminal, isTrue);
    // Each write on it answers the stored state, as the server does.
    expect((await gateway.start('s1')).status, 'completed');
    final guess = await gateway.submit(
      sessionId: 's1',
      cells: wordHuntPlacement,
    );
    expect(guess.hit, isTrue);
    expect(guess.session.status, 'completed');
    expect((await gateway.giveUp('s1')).myStatus, WordHuntStatus.found);
    // The new one is the open hunt; the old one is the newest finished.
    expect((await gateway.getState('s2')).status, 'invited');
    expect(
      (await gateway.getActiveSession(wordHuntRelationship))?.sessionId,
      's2',
    );
    expect(
      [
        for (final past in gateway.completedOf(wordHuntRelationship))
          past.sessionId,
      ],
      ['s1'],
    );
    // The next create gets a new id.
    gateway.hunt = gateway.hunt!.copyWith(status: 'abandoned');
    expect(
      await gateway.createSession(
        relationshipId: wordHuntRelationship,
        idempotencyKey: 'k2',
      ),
      's3',
    );
  });

  test(
    'a guess that is not one straight line is refused, as the server does',
    () async {
      final gateway = FakeWordHuntGateway(
        hunt: const WordHuntFacts(started: true),
      );
      Future<Object?> refusal(List<WordHuntCell> cells) async {
        try {
          await gateway.submit(sessionId: 's1', cells: cells);
          return null;
        } on WordHuntApiError catch (error) {
          return error.code;
        }
      }

      expect(
        await refusal(const [
          WordHuntCell(0, 0),
          WordHuntCell(5, 5),
          WordHuntCell(0, 1),
          WordHuntCell(9, 9),
          WordHuntCell(1, 1),
        ]),
        'INVALID_INPUT',
      );
      // A bend half way.
      expect(
        await refusal(const [
          WordHuntCell(0, 0),
          WordHuntCell(0, 1),
          WordHuntCell(0, 2),
          WordHuntCell(1, 3),
          WordHuntCell(2, 4),
        ]),
        'INVALID_INPUT',
      );
      expect(
        await refusal(const [WordHuntCell(2, 1), WordHuntCell(2, 2)]),
        'INVALID_INPUT',
      );
      // Control: a straight line of the right length that is not the word is
      // a miss.
      final miss = await gateway.submit(
        sessionId: 's1',
        cells: const [
          WordHuntCell(0, 0),
          WordHuntCell(1, 1),
          WordHuntCell(2, 2),
          WordHuntCell(3, 3),
          WordHuntCell(4, 4),
        ],
      );
      expect(miss.hit, isFalse);
      expect(miss.session.myStatus, WordHuntStatus.inProgress);
      final find = await gateway.submit(
        sessionId: 's1',
        cells: wordHuntPlacement.reversed.toList(),
      );
      expect(find.hit, isTrue);
    },
  );

  test('create keeps no key when it answers the hunt already open', () async {
    final gateway = FakeWordHuntGateway(
      hunt: const WordHuntFacts(status: 'invited'),
    );
    Future<String> create() => gateway.createSession(
      relationshipId: wordHuntRelationship,
      idempotencyKey: 'k1',
    );
    expect(await create(), 's1');
    // The open hunt ends; the same key is not a replay of it.
    gateway.hunt = gateway.hunt!.copyWith(status: 'abandoned');
    expect(await create(), 's2');
    // Now it was made with that key: replayed.
    gateway.hunt = gateway.hunt!.copyWith(status: 'abandoned');
    expect(await create(), 's2');
  });

  test('a hold or a failure set twice, or never used, is reported', () async {
    final gateway = FakeWordHuntGateway();
    final held = Completer<void>();
    gateway.holdNext('getState', held);
    expect(
      () => gateway.holdNext('getState', Completer<void>()),
      throwsStateError,
    );
    gateway.failNext('start', Exception('offline'));
    expect(
      () => gateway.failNext('start', Exception('again')),
      throwsStateError,
    );
    expect(gateway.verifyAllUsed, throwsStateError);
    expect(() => gateway.holdNext('getStat', held), throwsArgumentError);

    final reading = gateway.getState('s1');
    held.complete();
    await reading;
    expect(gateway.verifyAllUsed, throwsStateError);
    await expectLater(gateway.start('s1'), throwsA(isA<Exception>()));
    gateway.verifyAllUsed();
  });

  group('the fake\'s decline answers as the server\'s does', () {
    // word_hunt_end_session's matrix (20261201100040_snakes_word_hunt_rules
    // .sql:228-298; its contract, snakes_word_hunt_rules_contracts.sql block
    // 7): each real state against each expected status, and what is left.
    const states = <String, WordHuntFacts>{
      'invited': WordHuntFacts(status: 'invited'),
      'active, nobody started': WordHuntFacts(),
      'active, I started': WordHuntFacts(started: true),
      'active, the partner started': WordHuntFacts(partnerStarted: true),
      'active, my attempt over': WordHuntFacts(
        started: true,
        mine: WordHuntStatus.gaveUp,
      ),
      'active, the partner\'s attempt over': WordHuntFacts(
        partnerStarted: true,
        partner: WordHuntStatus.found,
        partnerMs: 20000,
      ),
      'completed': WordHuntFacts(
        status: 'completed',
        started: true,
        mine: WordHuntStatus.found,
        partnerStarted: true,
        partner: WordHuntStatus.gaveUp,
      ),
      'abandoned': WordHuntFacts(status: 'abandoned'),
    };
    // ended | already | a refusal's code.
    const want = <(String, String), String>{
      ('invited', 'invited'): 'ended',
      ('invited', 'active'): 'STATE_CHANGED',
      ('active, nobody started', 'invited'): 'STATE_CHANGED',
      ('active, nobody started', 'active'): 'ended',
      ('active, I started', 'invited'): 'STATE_CHANGED',
      ('active, I started', 'active'): 'GAME_IN_PROGRESS',
      ('active, the partner started', 'invited'): 'STATE_CHANGED',
      ('active, the partner started', 'active'): 'GAME_IN_PROGRESS',
      ('active, my attempt over', 'invited'): 'STATE_CHANGED',
      ('active, my attempt over', 'active'): 'GAME_IN_PROGRESS',
      ('active, the partner\'s attempt over', 'invited'): 'STATE_CHANGED',
      ('active, the partner\'s attempt over', 'active'): 'GAME_IN_PROGRESS',
      ('completed', 'invited'): 'already',
      ('completed', 'active'): 'already',
      ('abandoned', 'invited'): 'already',
      ('abandoned', 'active'): 'already',
    };

    test('every state meets each expected status', () {
      expect(states, isNotEmpty);
      expect(want, hasLength(states.length * 2));
      for (final state in states.keys) {
        for (final expected in ['invited', 'active']) {
          expect(want[(state, expected)], isNotNull, reason: state);
        }
      }
    });

    for (final MapEntry(key: state, value: facts) in states.entries) {
      for (final expected in ['invited', 'active']) {
        for (final caller in [wordHuntMe, wordHuntPartner]) {
          final answer = want[(state, expected)]!;
          test('$state, sent while $expected, by '
              '${caller == wordHuntMe ? 'me' : 'the partner'}: $answer', () async {
            final gateway = FakeWordHuntGateway(hunt: facts)..signedIn = caller;
            final before = gateway.hunt;
            Object? refusal;
            try {
              await gateway.declineSession('s1', whileStatus: expected);
            } catch (error) {
              refusal = error;
            }
            expect(gateway.count('declineSession'), 1);
            switch (answer) {
              case 'ended':
                expect(refusal, isNull);
                expect(gateway.hunt!.status, 'abandoned');
                expect(gateway.abandonReasons['s1'], 'user_initiated');
                expect(gateway.ends, [(sessionId: 's1', existing: false)]);
                // Nobody's attempt was made or touched.
                expect(gateway.hunt!.started, facts.started);
                expect(gateway.hunt!.partnerStarted, facts.partnerStarted);
                // Read by either partner, it is the hunt that ended before
                // it was played.
                final seen = await gateway.getState('s1');
                expect(seen.status, 'abandoned');
                expect(seen.hasStarted, isFalse);
              case 'already':
                expect(refusal, isNull);
                expect(gateway.hunt, same(before));
                expect(gateway.abandonReasons, isEmpty);
                expect(gateway.ends, [(sessionId: 's1', existing: true)]);
              default:
                expect(refusal, isA<WordHuntApiError>());
                expect((refusal! as WordHuntApiError).code, answer);
                // A refused end changes nothing.
                expect(gateway.hunt, same(before));
                expect(gateway.abandonReasons, isEmpty);
                expect(gateway.ends, isEmpty);
            }
          });
        }
      }
    }

    test('its refusals before the hunt is looked at, in the server\'s '
        'order', () async {
      Future<String?> code(
        FakeWordHuntGateway gateway,
        String sessionId,
        String expected,
      ) async {
        try {
          await gateway.declineSession(sessionId, whileStatus: expected);
          return null;
        } on WordHuntApiError catch (error) {
          return error.code;
        }
      }

      final gateway = FakeWordHuntGateway();
      final before = gateway.hunt;
      // An expected status it does not take, before the hunt is looked for.
      for (final expected in ['completed', 'x', '']) {
        expect(await code(gateway, 's1', expected), 'INVALID_INPUT');
        expect(await code(gateway, 'nope', expected), 'INVALID_INPUT');
      }
      expect(await code(gateway, 'nope', 'active'), 'NOT_FOUND');
      // No caller: before anything else.
      gateway.signedIn = null;
      expect(await code(gateway, 'nope', 'x'), 'UNAUTHORIZED');
      expect(await code(gateway, 's1', 'active'), 'UNAUTHORIZED');
      // Not one of the couple.
      gateway.signedIn = 'someone-else';
      expect(await code(gateway, 's1', 'active'), 'FORBIDDEN');
      expect(gateway.hunt, same(before));
      expect(gateway.ends, isEmpty);
      // The control: the same hunt, its own caller, ends.
      gateway.signedIn = wordHuntMe;
      expect(await code(gateway, 's1', 'active'), isNull);
      expect(gateway.hunt!.status, 'abandoned');
    });

    test('the check comes before the write: a held end has already acted', () async {
      final gateway = FakeWordHuntGateway();
      final held = Completer<void>();
      gateway.holdNext('declineSession', held);
      final ending = gateway.declineSession('s1', whileStatus: 'active');
      expect(gateway.hunt!.status, 'abandoned');
      held.complete();
      await ending;
    });
  });
}
