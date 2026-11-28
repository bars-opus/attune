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
}
