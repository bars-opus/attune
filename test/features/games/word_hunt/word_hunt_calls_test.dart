import 'dart:async';
import 'dart:convert';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../thirty_six_questions/support/quietly.dart';
import 'support/word_hunt_fakes.dart';

/// Lets every pending microtask and timer-free future run.
Future<void> settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakeWordHuntGateway gateway;
  late Duration now;

  setUp(() {
    gateway = FakeWordHuntGateway();
    now = Duration.zero;
  });

  /// The production providers over [gateway]; the stamp runs on [now].
  ProviderContainer container({String? signedIn = wordHuntMe}) {
    final made = ProviderContainer(
      overrides: wordHuntOverrides(
        gateway: gateway,
        signedIn: signedIn,
        clock: () => now,
      ),
    );
    addTearDown(made.dispose);
    return made;
  }

  final read = wordHuntReadingProvider('s1');

  /// The hunt is read once, and that read has landed.
  Future<ProviderContainer> readOnce() async {
    final c = container();
    await c.read(read.future);
    expect(gateway.count('getState'), 1);
    return c;
  }

  WordHuntReading stamped(ProviderContainer c, WordHuntSession session) =>
      c.read(wordHuntStampProvider)(session);

  test('the read asks the server and stamps when the reply landed', () async {
    final c = container();
    final held = Completer<void>();
    gateway.holdNext('getState', held);
    final reading = c.read(read.future);
    expect(c.read(read).isLoading, isTrue);
    // Three seconds on the way: not counted.
    now += const Duration(seconds: 3);
    held.complete();
    final landed = await reading;
    now += const Duration(seconds: 2);
    expect(landed.sinceArrival(), const Duration(seconds: 2));
    expect(landed.session?.sessionId, 's1');
    expect(gateway.calls, ['getState']);
    expect(gateway.log.single.sessionId, 's1');
  });

  test('no such hunt, or no access, is an answer, not a failure', () async {
    gateway.hunt = null;
    final missing = await container().read(read.future);
    expect(missing.session, isNull);
    expect(wordHuntStepFor(missing.session), WordHuntStepKind.notFound);

    gateway.hunt = const WordHuntFacts();
    final stranger = container(signedIn: 'someone-else');
    final forbidden = await stranger.read(read.future);
    expect(forbidden.session, isNull);
    expect(gateway.count('getState'), 2);

    // Control: anything else fails.
    gateway.failNext('getState', wordHuntRefusal('UNKNOWN'));
    final failing = container();
    await expectLater(
      failing.read(read.future),
      throwsA(isA<WordHuntApiError>()),
    );
    expect(failing.read(read).hasError, isTrue);
    expect(gateway.count('getState'), 3);
  });

  test('a handed reply is the next value, with no second read', () async {
    final c = await readOnce();
    final seen = <AsyncValue<WordHuntReading>>[];
    c.listen(read, (_, next) => seen.add(next));
    final reply = stamped(c, await gateway.start('s1'));

    wordHuntWriteLanded(c, 's1', reply: reply);

    // At once: data, the reply itself, never loading.
    final value = c.read(read);
    expect(value.isLoading, isFalse);
    expect(value.hasValue, isTrue);
    expect(value.value, same(reply));
    expect(seen, isNotEmpty);
    for (final each in seen) {
      expect(each.isLoading, isFalse);
      expect(each.value, same(reply));
    }
    expect(wordHuntRereading(c, 's1'), isFalse);
    await settle();
    expect(gateway.count('getState'), 1);
    expect(c.read(read).value, same(reply));
  });

  test(
    'a handed reply is taken at once: the next drop asks the server',
    () async {
      final c = await readOnce();
      final reply = stamped(c, await gateway.start('s1'));
      wordHuntWriteLanded(c, 's1', reply: reply);
      expect(c.read(read).value, same(reply));

      // The server has moved on since (the clock it reports is later).
      final later = DateTime.utc(2026, 11, 27, 12, 1);
      gateway.hunt = gateway.hunt!.copyWith(observedAt: later);
      // As the gate does on a live event.
      c.invalidate(read);
      final again = await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(again, isNot(same(reply)));
      expect(again.session?.serverObservedAt, later);
    },
  );

  test('handing a reply tells the gate a write landed', () async {
    final c = await readOnce();
    await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.count('getActiveSession'), 1);
    final landed = gameWriteLandedProvider('s1');
    expect(c.read(landed), 0);

    wordHuntWriteLanded(c, 's1', reply: stamped(c, await gateway.start('s1')));
    expect(c.read(landed), 1);
    // The standing was dropped: read again, it asks.
    await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.count('getActiveSession'), 2);

    // Without a reply: marked, and the hunt read again.
    wordHuntWriteLanded(c, 's1');
    expect(c.read(landed), 2);
    expect(wordHuntRereading(c, 's1'), isTrue);
    await c.read(read.future);
    expect(gateway.count('getState'), 2);
    expect(wordHuntRereading(c, 's1'), isFalse);
    await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.count('getActiveSession'), 3);
  });

  test(
    'a read in flight when a reply is handed cannot replace it, and the hunt is asked for once more',
    () async {
      final c = await readOnce();
      final seen = <AsyncValue<WordHuntReading>>[];
      // Listened to, as the gate does.
      c.listen(read, (_, next) => seen.add(next));

      // A live event: the hunt is read again, and that read is slow. The
      // server answers it before the Start below: the hunt not started.
      final slow = Completer<void>();
      gateway.holdNext('getState', slow);
      c.invalidate(read);
      c.read(read);
      expect(gateway.count('getState'), 2);
      expect(c.read(read).isLoading, isTrue);

      final reply = stamped(c, await gateway.start('s1'));
      expect(reply.session!.hasStarted, isTrue);
      wordHuntWriteLanded(c, 's1', reply: reply);
      expect(c.read(read).value, same(reply));
      expect(c.read(read).isLoading, isFalse);
      expect(seen, isNotEmpty);
      seen.clear();

      // The read asked for after the slow one lands is held too, so what
      // the slow one left behind can be seen.
      final after = Completer<void>();
      gateway.holdNext('getState', after);
      final later = DateTime.utc(2026, 11, 27, 12, 2);
      gateway.hunt = gateway.hunt!.copyWith(observedAt: later);
      slow.complete();
      await settle();
      // The slow read did not replace the reply ...
      expect(c.read(read).valueOrNull, same(reply));
      expect(c.read(read).valueOrNull!.session!.hasStarted, isTrue);
      // Nothing shown since the reply walked it back to before Start.
      expect(seen, isNotEmpty);
      for (final each in seen) {
        expect(each.valueOrNull?.session?.hasStarted, isTrue);
      }
      // ... and the hunt is asked for once more.
      expect(gateway.count('getState'), 3);
      after.complete();
      await settle();
      final value = c.read(read);
      expect(value.isLoading, isFalse);
      expect(value.value!.session!.serverObservedAt, later);
      expect(gateway.count('getState'), 3);
    },
  );

  test(
    'a read in flight when the hunt is read again cannot replace the newer read',
    () async {
      final c = await readOnce();
      c.listen(read, (_, __) {});
      final slow = Completer<void>();
      gateway.holdNext('getState', slow);
      c.invalidate(read);
      c.read(read);
      // The write lands and asks again, with no reply; that read is quick.
      gateway.hunt = gateway.hunt!.copyWith(status: 'abandoned');
      wordHuntWriteLanded(c, 's1');
      final fresh = await c.read(read.future);
      expect(fresh.session!.isOver, isTrue);
      expect(gateway.count('getState'), 3);
      // The slow one, asked before, lands last and is not installed.
      slow.complete();
      await settle();
      expect(c.read(read).value, same(fresh));
    },
  );

  test(
    'a reply that is behind is not installed: the hunt is marked and read again',
    () async {
      gateway.hunt = const WordHuntFacts(
        started: true,
        mine: WordHuntStatus.found,
      );
      final c = await readOnce();
      expect(c.read(read).value!.session!.myStatus, WordHuntStatus.found);
      // A reply from before the find (its attempt still running).
      final stale = stamped(c, wordHuntSession(started: true));

      wordHuntWriteLanded(c, 's1', reply: stale);
      expect(c.read(gameWriteLandedProvider('s1')), 1);
      expect(wordHuntRereading(c, 's1'), isTrue);
      final again = await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(again, isNot(same(stale)));
      expect(again.session!.myStatus, WordHuntStatus.found);
    },
  );

  test(
    'a refresh nobody caused marks nothing, and asks nothing while a read is in flight',
    () async {
      final c = await readOnce();
      final landed = gameWriteLandedProvider('s1');

      wordHuntReadAgain(c, 's1');
      await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(c.read(landed), 0);

      final held = Completer<void>();
      gateway.holdNext('getState', held);
      wordHuntReadAgain(c, 's1');
      c.read(read);
      expect(gateway.count('getState'), 3);
      // In flight: dropped again, the next read would ask a fourth time.
      wordHuntReadAgain(c, 's1');
      c.read(read);
      expect(gateway.count('getState'), 3);
      held.complete();
      await c.read(read.future);
      expect(gateway.count('getState'), 3);
      expect(c.read(landed), 0);

      // Landed: it drops the read again.
      wordHuntReadAgain(c, 's1');
      await c.read(read.future);
      expect(gateway.count('getState'), 4);
      expect(c.read(landed), 0);
    },
  );

  test('the standing: the open hunt and the newest finished one', () async {
    gateway.hunt = const WordHuntFacts(started: true);
    gateway.pastHunts.addAll([
      WordHuntPastHunt(
        sessionId: 'f2',
        completedAt: DateTime.utc(2026, 11, 26),
      ),
      WordHuntPastHunt(
        sessionId: 'f1',
        completedAt: DateTime.utc(2026, 11, 20),
      ),
    ]);
    final c = container();
    final standing = await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(standing.relationshipId, wordHuntRelationship);
    expect(standing.partnerId, wordHuntPartner);
    expect(standing.open?.session?.sessionId, 's1');
    expect(standing.open?.sinceArrival(), Duration.zero);
    expect(standing.lastFinishedId, 'f2');
    expect(gateway.log.single.relationshipId, wordHuntRelationship);
    expect(gateway.pastReads, [
      (relationshipId: wordHuntRelationship, limit: 1),
    ]);
    expect(wordHuntLandingState(standing).status, GameLandingStatus.yourTurn);

    // The hunt completed: no open hunt, and it is the newest finished one.
    gateway.hunt = const WordHuntFacts(
      status: 'completed',
      started: true,
      mine: WordHuntStatus.found,
      partnerStarted: true,
      partner: WordHuntStatus.gaveUp,
    );
    c.invalidate(wordHuntStandingProvider);
    final done = await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(done.open, isNull);
    expect(done.lastFinishedId, 's1');

    // A past read that fails leaves the open hunt shown.
    gateway.hunt = const WordHuntFacts(started: true);
    gateway.pastReadsFail = true;
    c.invalidate(wordHuntStandingProvider);
    late WordHuntStanding partial;
    final said = await quietly(() async {
      partial = await c.read(wordHuntStandingProvider(wordHuntMe).future);
    });
    expect(said.single, contains('the last finished hunt did not read'));
    expect(partial.open?.session?.sessionId, 's1');
    expect(partial.lastFinishedId, isNull);
    expect(gateway.pastReads, hasLength(3));

    // The server's FORBIDDEN (the relationship has ended since the couple
    // was read) is no couple, and the couple is asked for again next time.
    gateway.couples[wordHuntMe] = null;
    c.invalidate(wordHuntStandingProvider);
    final asked = gateway.coupleReads.length;
    final ended = await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.coupleReads, hasLength(asked));
    expect(gateway.log.last.name, 'getActiveSession');
    expect(ended.relationshipId, isNull);
    expect(ended.open, isNull);
    expect(wordHuntLandingState(ended).status, GameLandingStatus.fresh);
    c.invalidate(wordHuntStandingProvider);
    await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.coupleReads, hasLength(asked + 1));
  });

  test(
    'the standing is kept per account: a second account never meets the first\'s',
    () async {
      gateway.couples['b'] = const WordHuntCouple(
        relationshipId: 'rel-2',
        partnerId: 'c',
      );
      gateway.hunt = const WordHuntFacts(status: 'invited', viewerSent: true);
      final c = container();
      final signedInNow = c.read(wordHuntSignedInNowProvider);
      final first = await c.read(
        wordHuntStandingProvider(signedInNow()).future,
      );
      expect(first.relationshipId, wordHuntRelationship);
      expect(first.open?.session?.sessionId, 's1');

      // Another account signs in on the same phone, in the same app run.
      gateway.signedIn = 'b';
      expect(signedInNow(), 'b');
      final theirs = wordHuntStandingProvider(signedInNow());
      expect(c.read(theirs).isLoading, isTrue);
      expect(c.read(theirs).hasValue, isFalse);
      final second = await c.read(theirs.future);
      expect(second.relationshipId, 'rel-2');
      expect(second.partnerId, 'c');
      expect(second.open, isNull);
      expect(gateway.coupleReads, [wordHuntMe, 'b']);
      expect(gateway.log.last.relationshipId, 'rel-2');
    },
  );

  test(
    'nobody signed in, or no couple: an empty standing, and the server is not asked',
    () async {
      final c = container(signedIn: null);
      expect(c.read(wordHuntSignedInNowProvider)(), isNull);
      final nobody = await c.read(wordHuntStandingProvider(null).future);
      expect(nobody.relationshipId, isNull);
      expect(nobody.open, isNull);
      expect(gateway.calls, isEmpty);
      expect(gateway.coupleReads, isEmpty);

      gateway.couples[wordHuntMe] = null;
      final alone = container();
      final single = await alone.read(
        wordHuntStandingProvider(wordHuntMe).future,
      );
      expect(single.relationshipId, isNull);
      expect(gateway.coupleReads, [wordHuntMe]);
      expect(gateway.calls, isEmpty);
      expect(gateway.pastReads, isEmpty);

      // Control: with a couple it is.
      gateway.couples[wordHuntMe] = const WordHuntCouple(
        relationshipId: wordHuntRelationship,
        partnerId: wordHuntPartner,
      );
      final paired = container();
      await paired.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(gateway.calls, ['getActiveSession']);
      expect(gateway.pastReads, hasLength(1));
    },
  );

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
        overrides: [wordHuntClientProvider.overrideWithValue(client)],
      );
      addTearDown(made.dispose);
      return made;
    }

    setUp(() {
      requests = [];
      bodies = {};
    });

    test(
      'past hunts: finished Word Hunts of this couple, newest first, limited',
      () async {
        bodies['/rest/v1/game_sessions'] = [
          {'id': 'f2', 'completed_at': '2026-11-26T09:00:00+00:00'},
          {'id': 'f1', 'completed_at': '2026-11-20T18:30:00+00:00'},
        ];
        final c = served();
        final past = await c.read(wordHuntPastHuntsReaderProvider)(
          'rel-1',
          limit: 20,
        );
        expect(past, hasLength(2));
        expect(past.first.sessionId, 'f2');
        expect(past.first.completedAt, DateTime.utc(2026, 11, 26, 9));
        expect(past.last.sessionId, 'f1');

        final request = requests.single;
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/game_sessions');
        final query = request.url.queryParameters;
        expect(query['select'], 'id,completed_at');
        expect(query['relationship_id'], 'eq.rel-1');
        expect(query['game_type'], 'eq.word_hunt');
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
      final couple = await c.read(wordHuntCoupleProvider('me').future);
      expect(
        couple,
        const WordHuntCouple(relationshipId: 'rel-1', partnerId: 'ama'),
      );
      final relationships = requests.single.url.queryParameters;
      expect(relationships['or'], '(user_a.eq.me,user_b.eq.me)');
      expect(relationships['status'], 'eq.active');
      expect(relationships['chat_archived_at'], 'is.null');

      expect(await c.read(wordHuntPartnerNameProvider('ama').future), 'Ama');
      final profiles = requests.last.url.queryParameters;
      expect(requests.last.url.path, '/rest/v1/profiles');
      expect(profiles['id'], 'eq.ama');
      expect(profiles['select'], 'display_name');

      bodies['/rest/v1/profiles'] = {'display_name': '   '};
      expect(await c.read(wordHuntPartnerNameProvider('c').future), isNull);
    });
  });

  test(
    'the Past games read is made again each time it is listened to',
    () async {
      gateway.pastHunts.addAll([
        WordHuntPastHunt(
          sessionId: 'f2',
          completedAt: DateTime.utc(2026, 11, 26),
        ),
        WordHuntPastHunt(
          sessionId: 'f1',
          completedAt: DateTime.utc(2026, 11, 20),
        ),
      ]);
      final c = container();
      final opened = c.listen(wordHuntPastHuntsProvider, (_, __) {});
      final first = await c.read(wordHuntPastHuntsProvider.future);
      expect(first, isNotEmpty);
      expect([for (final hunt in first) hunt.sessionId], ['f2', 'f1']);
      expect(gateway.pastReads, [
        (relationshipId: wordHuntRelationship, limit: WordHuntTiming.pastHunts),
      ]);
      opened.close();
      await settle();

      c.listen(wordHuntPastHuntsProvider, (_, __) {});
      await c.read(wordHuntPastHuntsProvider.future);
      expect(gateway.pastReads, hasLength(2));
    },
  );

  test(
    'creating holds its key across a failure and drops it on success',
    () async {
      gateway.hunt = null;
      final c = container();
      await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(gateway.count('getActiveSession'), 1);

      gateway.failNext('createSession', Exception('offline'));
      await expectLater(createWordHunt(c), throwsA(isA<Exception>()));
      // Failed: the standing is left as it was.
      await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(gateway.count('getActiveSession'), 1);

      final made = await createWordHunt(c);
      expect(made, (relationshipId: wordHuntRelationship, sessionId: 's2'));
      expect(gateway.createKeys, hasLength(2));
      expect(gateway.createKeys[1], gateway.createKeys[0]);
      expect(
        gateway.createKeys[0],
        startsWith('word_hunt:$wordHuntRelationship:'),
      );
      // Made: the standing is read again.
      await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(gateway.count('getActiveSession'), 2);

      // The next create has a key of its own; the server answers the hunt
      // already open.
      final again = await createWordHunt(c);
      expect(again.sessionId, 's2');
      expect(gateway.createKeys, hasLength(3));
      expect(gateway.createKeys[2], isNot(gateway.createKeys[1]));

      // A failure keeps a key for its relationship only: another account's
      // couple gets one of its own.
      gateway.failNext('createSession', Exception('offline'));
      await expectLater(createWordHunt(c), throwsA(isA<Exception>()));
      gateway.couples['b'] = const WordHuntCouple(
        relationshipId: 'rel-2',
        partnerId: 'c',
      );
      gateway.signedIn = 'b';
      gateway.hunt = null;
      final theirs = await createWordHunt(c);
      expect(theirs.relationshipId, 'rel-2');
      expect(gateway.createKeys, hasLength(5));
      expect(gateway.createKeys[4], startsWith('word_hunt:rel-2:'));
      expect(gateway.createKeys[4], isNot(gateway.createKeys[3]));
    },
  );

  test('the hourly limit is its own failure, in the game\'s words', () async {
    final c = container();
    gateway.failNext('createSession', wordHuntRefusal('RATE_LIMITED'));
    Object? failure;
    try {
      await createWordHunt(c);
    } catch (error) {
      failure = error;
    }
    expect(failure, isA<WordHuntTooManyGames>());
    expect(
      wordHuntStartFailureText(failure!),
      'That is enough new games for now. Try again in a little while.',
    );
    expect(wordHuntStartFailureText(failure), WordHuntStrings.tooManyGames);
    // Every other failure is the shell's sentence; never the server's.
    expect(
      wordHuntStartFailureText(wordHuntRefusal('NO_PUZZLE')),
      GameStrings.couldNotStart,
    );
    expect(
      wordHuntStartFailureText(Exception('offline')),
      GameStrings.couldNotStart,
    );
    expect(
      wordHuntStartFailureText(const WordHuntNeedsRelationship()),
      GameStrings.needsRelationship,
    );
  });

  test('with no relationship nothing is created', () async {
    gateway.couples[wordHuntMe] = null;
    final c = container();
    await expectLater(
      createWordHunt(c),
      throwsA(isA<WordHuntNeedsRelationship>()),
    );
    expect(gateway.count('createSession'), 0);

    // A couple the server no longer counts as active: its FORBIDDEN is no
    // relationship, and the couple is asked for again next time.
    gateway.couples[wordHuntMe] = const WordHuntCouple(
      relationshipId: wordHuntRelationship,
      partnerId: wordHuntPartner,
    );
    final paired = container();
    await paired.read(wordHuntCoupleProvider(wordHuntMe).future);
    gateway.couples[wordHuntMe] = null;
    await expectLater(
      createWordHunt(paired),
      throwsA(isA<WordHuntNeedsRelationship>()),
    );
    expect(gateway.count('createSession'), 1);
    final asked = gateway.coupleReads.length;
    await expectLater(
      createWordHunt(paired),
      throwsA(isA<WordHuntNeedsRelationship>()),
    );
    expect(gateway.coupleReads, hasLength(asked + 1));
    expect(gateway.count('createSession'), 1);
  });
}
