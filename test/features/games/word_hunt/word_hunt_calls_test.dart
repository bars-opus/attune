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
import 'package:attune/features/games/word_hunt/services/word_hunt_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/quietly.dart';
import 'support/word_hunt_fakes.dart';
import '../support/en.dart';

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
  // Every hold and failure a test set was used by a call.
  tearDown(() => gateway.verifyAllUsed());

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
      // In flight: not dropped (the next read would ask a fourth time).
      wordHuntReadAgain(c, 's1');
      wordHuntReadAgain(c, 's1');
      c.read(read);
      expect(gateway.count('getState'), 3);
      held.complete();
      await settle();
      // Settled: the skipped calls ask once more, once.
      await c.read(read.future);
      expect(gateway.count('getState'), 4);
      await settle();
      await c.read(read.future);
      expect(gateway.count('getState'), 4);
      expect(c.read(landed), 0);

      // Nothing in flight: it drops the read again.
      wordHuntReadAgain(c, 's1');
      await c.read(read.future);
      expect(gateway.count('getState'), 5);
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
    // was read): the couple is read again once, finds none, and that is no
    // couple.
    gateway.couples[wordHuntMe] = null;
    c.invalidate(wordHuntStandingProvider);
    final asked = gateway.coupleReads.length;
    final ended = await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.coupleReads, hasLength(asked + 1));
    expect(gateway.log.last.name, 'getActiveSession');
    expect(ended.relationshipId, isNull);
    expect(ended.open, isNull);
    expect(wordHuntLandingState(ended).status, GameLandingStatus.fresh);
    // Found none, the couple is asked for again next time.
    await settle();
    final before = gateway.coupleReads.length;
    c.invalidate(wordHuntStandingProvider);
    await c.read(wordHuntStandingProvider(wordHuntMe).future);
    expect(gateway.coupleReads.length, greaterThan(before));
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
      wordHuntStartFailureText(en, failure!),
      'That is enough new games for now. Try again in a little while.',
    );
    expect(wordHuntStartFailureText(en, failure), WordHuntStrings.tooManyGames(en));
    // Every other failure is the shell's sentence; never the server's.
    expect(
      wordHuntStartFailureText(en, wordHuntRefusal('NO_PUZZLE')),
      GameStrings.couldNotStart,
    );
    expect(
      wordHuntStartFailureText(en, Exception('offline')),
      GameStrings.couldNotStart,
    );
    expect(
      wordHuntStartFailureText(en, const WordHuntNeedsRelationship()),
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

  test('who is signed in is asked each time, never kept', () async {
    // Only the client is stood in for: the provider's own body is under
    // test. Its account changes between two calls of the same closure, as
    // Supabase's does on a sign-out and a sign-in.
    final auth = _SwitchingAuth()..userId = 'a';
    final c = ProviderContainer(
      overrides: [wordHuntClientProvider.overrideWithValue(_AuthClient(auth))],
    );
    addTearDown(c.dispose);
    final signedInNow = c.read(wordHuntSignedInNowProvider);
    expect(signedInNow(), 'a');
    auth.userId = 'b';
    expect(signedInNow(), 'b');
    expect(c.read(wordHuntSignedInNowProvider)(), 'b');
    auth.userId = null;
    expect(signedInNow(), isNull);
  });

  test(
    'a couple read that fails is asked again: the standing and a create recover',
    () async {
      gateway.hunt = null;
      final c = container();
      gateway.coupleReadsFail = true;
      await expectLater(
        c.read(wordHuntStandingProvider(wordHuntMe).future),
        throwsA(isA<Exception>()),
      );
      await expectLater(createWordHunt(c), throwsA(isA<Exception>()));
      expect(gateway.coupleReads, [wordHuntMe, wordHuntMe]);
      expect(gateway.count('createSession'), 0);

      // The connection is back, in the same app run.
      gateway.coupleReadsFail = false;
      c.invalidate(wordHuntStandingProvider);
      final standing = await c.read(
        wordHuntStandingProvider(wordHuntMe).future,
      );
      expect(standing.relationshipId, wordHuntRelationship);
      final made = await createWordHunt(c);
      expect(made, (relationshipId: wordHuntRelationship, sessionId: 's2'));
      expect(gateway.coupleReads, hasLength(3));
    },
  );

  test(
    'a couple read that finds none is asked again: a couple made since is met',
    () async {
      gateway.hunt = const WordHuntFacts(status: 'invited');
      final paired = gateway.couples[wordHuntMe];
      gateway.couples[wordHuntMe] = null;
      final c = container();
      final alone = await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(alone.relationshipId, isNull);
      await expectLater(
        createWordHunt(c),
        throwsA(isA<WordHuntNeedsRelationship>()),
      );

      // They pair, in the same app run.
      gateway.couples[wordHuntMe] = paired;
      c.invalidate(wordHuntStandingProvider);
      final later = await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(later.relationshipId, wordHuntRelationship);
      expect(
        wordHuntLandingState(later, partnerName: 'Ama').status,
        GameLandingStatus.invited,
      );
      expect(gateway.coupleReads, [wordHuntMe, wordHuntMe, wordHuntMe]);
    },
  );

  group('a read-again skipped while a read is in flight asks once more', () {
    Future<ProviderContainer> invitedAndHeld({required bool fails}) async {
      gateway.hunt = const WordHuntFacts(status: 'invited', viewerSent: true);
      final c = container();
      c.listen(read, (_, __) {});
      await c.read(read.future);
      // A read in flight (a live event's), asked before the partner joined.
      gateway.holdNext('getState', held = Completer<void>());
      if (fails) gateway.failNext('getState', Exception('socket closed'));
      c.invalidate(read);
      c.read(read);
      expect(gateway.count('getState'), 2);
      gateway.hunt = gateway.hunt!.copyWith(status: 'active');
      wordHuntReadAgain(c, 's1'); // skipped: one is in flight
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

  test(
    'a relationship that ended and another begun: the first standing after has the new one',
    () async {
      gateway.hunt = const WordHuntFacts(status: 'invited');
      final c = container();
      final first = await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(first.relationshipId, wordHuntRelationship);

      gateway.couples[wordHuntMe] = const WordHuntCouple(
        relationshipId: 'rel-2',
        partnerId: 'kofi',
      );
      gateway.hunt = const WordHuntFacts(
        sessionId: 'n1',
        relationshipId: 'rel-2',
        status: 'invited',
        partnerId: 'kofi',
      );
      c.invalidate(wordHuntStandingProvider);
      final next = await c.read(wordHuntStandingProvider(wordHuntMe).future);
      expect(next.relationshipId, 'rel-2');
      expect(next.partnerId, 'kofi');
      expect(next.open?.session?.sessionId, 'n1');
      expect(wordHuntLandingState(next).status, GameLandingStatus.invited);
      // FORBIDDEN for rel-1, then the open hunt of rel-2.
      expect(
        [
          for (final call in gateway.log)
            if (call.name == 'getActiveSession') call.relationshipId,
        ],
        [wordHuntRelationship, wordHuntRelationship, 'rel-2'],
      );

      // Past games asks through the couple as it is now, not the one kept.
      gateway.couples[wordHuntMe] = const WordHuntCouple(
        relationshipId: 'rel-3',
        partnerId: 'esi',
      );
      c.listen(wordHuntPastHuntsProvider, (_, __) {});
      await c.read(wordHuntPastHuntsProvider.future);
      expect(gateway.pastReads.last.relationshipId, 'rel-3');
    },
  );

  test(
    'nobody signed in creates nothing; Past games with no couple asks nothing',
    () async {
      final nobody = container(signedIn: null);
      Object? failure;
      try {
        await createWordHunt(nobody);
      } catch (error) {
        failure = error;
      }
      expect(failure, isA<StateError>());
      expect(wordHuntStartFailureText(en, failure!), GameStrings.couldNotStart);
      expect(gateway.calls, isEmpty);
      expect(gateway.coupleReads, isEmpty);
      nobody.listen(wordHuntPastHuntsProvider, (_, __) {});
      expect(await nobody.read(wordHuntPastHuntsProvider.future), isEmpty);
      expect(gateway.coupleReads, isEmpty);

      gateway.couples[wordHuntMe] = null;
      final alone = container();
      alone.listen(wordHuntPastHuntsProvider, (_, __) {});
      expect(await alone.read(wordHuntPastHuntsProvider.future), isEmpty);
      expect(gateway.coupleReads, isNotEmpty);
      expect(gateway.coupleReads.toSet(), {wordHuntMe});
      expect(gateway.pastReads, isEmpty);
      // Control: with a couple, the past hunts are asked for.
      gateway.couples[wordHuntMe] = const WordHuntCouple(
        relationshipId: wordHuntRelationship,
        partnerId: wordHuntPartner,
      );
      final paired = container();
      paired.listen(wordHuntPastHuntsProvider, (_, __) {});
      await paired.read(wordHuntPastHuntsProvider.future);
      expect(gateway.pastReads, hasLength(1));
    },
  );

  group('wordHuntEndWhile: ends only the hunt the screen was drawn for', () {
    const start = WordHuntFacts();
    const sent = WordHuntFacts(status: 'invited', viewerSent: true);

    test('drawn for and still so: one read, then the end, sent with that '
        'state; null', () async {
      for (final (facts, status) in [(start, 'active'), (sent, 'invited')]) {
        gateway = FakeWordHuntGateway(hunt: facts);
        final c = container();
        final now = await wordHuntEndWhile(c, 's1', status: status);
        expect(now, isNull, reason: status);
        expect(gateway.calls, ['getState', 'declineSession'], reason: status);
        expect(gateway.ends, [(sessionId: 's1', existing: false)]);
        expect(gateway.hunt!.status, 'abandoned');
        // It marks nothing and drops nothing: its callers do.
        expect(c.read(gameWriteLandedProvider('s1')), 0);
      }
    });

    test('the hunt read is no longer what was drawn: nothing is sent, and '
        'that reading is returned', () async {
      final cases = <(WordHuntFacts, String, WordHuntStepKind)>[
        // I started on another phone: the hunt, not Start.
        (start.copyWith(started: true), 'active', WordHuntStepKind.hunt),
        // Still an invitation, not yet joined.
        (sent, 'active', WordHuntStepKind.invitationSent),
        // Joined under the invitation.
        (start, 'invited', WordHuntStepKind.start),
        // Lapsed.
        (
          const WordHuntFacts(status: 'abandoned'),
          'active',
          WordHuntStepKind.endedUnplayed,
        ),
      ];
      expect(cases, isNotEmpty);
      for (final (facts, status, kind) in cases) {
        gateway = FakeWordHuntGateway(hunt: facts);
        final now = await wordHuntEndWhile(container(), 's1', status: status);
        expect(now, isNotNull, reason: '$kind');
        expect(wordHuntStepFor(now!.session), kind);
        expect(gateway.calls, ['getState'], reason: '$kind');
      }
      // No such hunt: the reading with none.
      gateway = FakeWordHuntGateway(hunt: start);
      final none = await wordHuntEndWhile(container(), 'nope', status: 'active');
      expect(none!.session, isNull);
      expect(gateway.count('declineSession'), 0);
    });

    test('the partner joined between the read and the write: STATE_CHANGED '
        'is news, and the hunt is read again', () async {
      gateway = FakeWordHuntGateway(hunt: sent);
      final c = container();
      // The read is held: what it answers is the invitation.
      final checking = Completer<void>();
      gateway.holdNext('getState', checking);
      // The partner's Join lands as the end is made.
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.hunt = gateway.hunt!.copyWith(status: 'active');
        }
      };
      final ending = wordHuntEndWhile(c, 's1', status: 'invited');
      await settle();
      expect(gateway.calls, ['getState']);
      checking.complete();
      final now = await ending;
      expect(gateway.calls, ['getState', 'declineSession', 'getState']);
      expect(gateway.ends, isEmpty);
      expect(gateway.hunt!.status, 'active');
      expect(now, isNotNull);
      expect(wordHuntStepFor(now!.session), WordHuntStepKind.start);
    });

    test('STATE_CHANGED\'s re-read is made for whoever is signed in at that '
        'moment', () async {
      gateway = FakeWordHuntGateway(hunt: sent);
      final c = container();
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.hunt = gateway.hunt!.copyWith(status: 'active');
        }
      };
      // The end's reply is held: the server has refused it already; the
      // account changes before the re-read is asked.
      final replying = Completer<void>();
      gateway.holdNext('declineSession', replying);
      final ending = wordHuntEndWhile(c, 's1', status: 'invited');
      await settle();
      expect(gateway.calls, ['getState', 'declineSession']);
      gateway.signedIn = wordHuntPartner;
      replying.complete();
      final now = await ending;
      expect(gateway.calls, ['getState', 'declineSession', 'getState']);
      // The server answered the partner: the hunt from their side.
      expect(now!.session!.partnerId, wordHuntMe);
      // From their side the one who sent it is their partner.
      expect(now.session!.initiatorId, now.session!.partnerId);

      // Nobody signed in by then: the re-read fails, and so does the call.
      gateway = FakeWordHuntGateway(hunt: sent);
      final c2 = container();
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.hunt = gateway.hunt!.copyWith(status: 'active');
        }
      };
      final replying2 = Completer<void>();
      gateway.holdNext('declineSession', replying2);
      final ending2 = wordHuntEndWhile(c2, 's1', status: 'invited');
      await settle();
      gateway.signedIn = null;
      replying2.complete();
      await expectLater(
        ending2,
        throwsA(
          isA<WordHuntApiError>().having((e) => e.code, 'code', 'UNAUTHORIZED'),
        ),
      );
    });

    test('every other refusal is thrown: GAME_IN_PROGRESS, a news code, a '
        'lost reply; a re-read that fails throws', () async {
      // The partner has started: Start is still my step.
      gateway = FakeWordHuntGateway(hunt: start.copyWith(partnerStarted: true));
      await expectLater(
        wordHuntEndWhile(container(), 's1', status: 'active'),
        throwsA(
          isA<WordHuntApiError>().having(
            (e) => e.code,
            'code',
            'GAME_IN_PROGRESS',
          ),
        ),
      );
      expect(gateway.calls, ['getState', 'declineSession']);
      expect(gateway.hunt!.status, 'active');

      for (final error in <Object>[
        wordHuntRefusal('SESSION_EXPIRED'),
        Exception('offline'),
      ]) {
        gateway = FakeWordHuntGateway(hunt: start);
        gateway.failNext('declineSession', error);
        await expectLater(
          wordHuntEndWhile(container(), 's1', status: 'active'),
          throwsA(same(error)),
        );
        expect(gateway.calls, ['getState', 'declineSession']);
      }

      // The read before the write fails: nothing is sent.
      gateway = FakeWordHuntGateway(hunt: start);
      final offline = Exception('offline');
      gateway.failNext('getState', offline);
      await expectLater(
        wordHuntEndWhile(container(), 's1', status: 'active'),
        throwsA(same(offline)),
      );
      expect(gateway.calls, ['getState']);

      // STATE_CHANGED, and the read again fails.
      gateway = FakeWordHuntGateway(hunt: sent);
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.hunt = gateway.hunt!.copyWith(status: 'active');
          gateway.failNext('getState', offline);
        }
      };
      await expectLater(
        wordHuntEndWhile(container(), 's1', status: 'invited'),
        throwsA(same(offline)),
      );
      expect(gateway.calls, ['getState', 'declineSession', 'getState']);
    });

    test('a hunt already over when the end arrives is done', () async {
      gateway = FakeWordHuntGateway(hunt: start);
      gateway.onCall = (name) {
        if (name == 'declineSession') {
          gateway.hunt = gateway.hunt!.copyWith(status: 'abandoned');
        }
      };
      expect(await wordHuntEndWhile(container(), 's1', status: 'active'), isNull);
      expect(gateway.ends, [(sessionId: 's1', existing: true)]);
    });

    test('the server is asked through word_hunt_end_session, with the state '
        'it was drawn for, never the old decline', () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-anon-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode({'ok': true, 'existing': false}),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      final service = WordHuntService(client);
      for (final status in ['invited', 'active']) {
        await service.declineSession('s1', whileStatus: status);
      }
      expect(requests, hasLength(2));
      for (final (request, status) in [
        (requests[0], 'invited'),
        (requests[1], 'active'),
      ]) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/word_hunt_end_session');
        expect(jsonDecode(request.body), {
          'p_session_id': 's1',
          'p_expected_status': status,
        });
      }

      // A refusal the server words is its code, thrown.
      final refusing = SupabaseClient(
        'http://localhost:54321',
        'test-anon-key',
        httpClient: MockClient(
          (request) async => http.Response(
            jsonEncode({
              'error': true,
              'code': 'STATE_CHANGED',
              'message': 'Something went wrong. Please try again.',
            }),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          ),
        ),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(refusing.dispose);
      await expectLater(
        WordHuntService(refusing).declineSession('s1', whileStatus: 'active'),
        throwsA(
          isA<WordHuntApiError>().having((e) => e.code, 'code', 'STATE_CHANGED'),
        ),
      );
    });
  });
}

/// The held read of the read-again group.
late Completer<void> held;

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
