import 'dart:async';

import 'package:attune/features/auth/providers/auth_provider.dart'
    show authStateProvider;
import 'package:attune/features/games/platform/game_account.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import 'support/auth_switch.dart';
import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// Hands the test a WidgetRef to call the checks with, outside any build.
class _Grab extends ConsumerWidget {
  const _Grab(this.onRef);

  final void Function(WidgetRef ref) onRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    onRef(ref);
    return const SizedBox.shrink();
  }
}

GameCardState _card({bool? viewerAnswered, bool? partnerAnswered}) {
  return GameCardState(
    gameType: 'truth_or_dare',
    status: 'active',
    currentTurnUserId: null,
    winnerUserId: null,
    currentRound: 1,
    totalRounds: 10,
    viewerAnswered: viewerAnswered,
    partnerAnswered: partnerAnswered,
  );
}

void main() {
  setUpAll(loadGameTestFonts);

  // Who the client says is signed in. The test changes it, as a sign-out and
  // a sign-in on the same phone would.
  late String signedIn;
  late int nameReads;
  late Future<String?> Function()? heldName;
  late WidgetRef grabbed;

  // Each account's couple, partner's name and game in progress.
  const partnerOf = {'a': 'Bea', 'b': 'Cal'};
  const gameOf = {
    'rel-a': {'id': 's-a', 'game_type': 'truth_or_dare', 'initiator_id': 'a'},
    'rel-b': {'id': 's-b', 'game_type': 'this_or_that', 'initiator_id': 'b'},
  };

  setUp(() {
    signedIn = 'a';
    nameReads = 0;
    heldName = null;
  });

  List<Override> overrides() => [
    currentUserIdProvider.overrideWith((ref) {
      return signedIn;
    }),
    currentRelationshipIdProvider.overrideWith((ref) async {
      return 'rel-$signedIn';
    }),
    activeGamesProvider.overrideWith((ref) async {
      final relationshipId = await ref.read(
        currentRelationshipIdProvider.future,
      );
      return [
        {
          ...gameOf[relationshipId]!,
          'game_type_display': gameTypeDisplayName(
            gameOf[relationshipId]!['game_type']!,
          ),
        },
      ];
    }),
    gameSessionEventsProvider.overrideWith((ref) {
      final channel = StreamController<void>();
      ref.onDispose(channel.close);
      return channel.stream;
    }),
    gamePartnerNameProvider.overrideWith((ref) async {
      nameReads++;
      final held = heldName;
      if (held != null) return held();
      return partnerOf[signedIn];
    }),
    gameCardProvider.overrideWith((ref, id) {
      return Stream.value(_card(viewerAnswered: false, partnerAnswered: true));
    }),
  ];

  Future<void> pumpHub(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: Stack(
          children: [const GamesHubScreen(), _Grab((ref) => grabbed = ref)],
        ),
        prefs: await testPrefs(),
        overrides: overrides(),
      ),
    );
    // The list, then each session's card.
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the name is read again and the old one stays on screen until '
      'the new one is in', (tester) async {
    signedIn = 'b';
    await pumpHub(tester);
    expect(find.text('Play with Cal'), findsOneWidget);
    expect(nameReads, 1);

    final renamed = Completer<String?>();
    heldName = () => renamed.future;
    rereadGamePartnerName(grabbed);
    await tester.pump();
    await tester.pump();

    expect(nameReads, 2, reason: 'the re-read is in flight');
    expect(find.text('Play with Cal'), findsOneWidget);

    renamed.complete('Callum');
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Play with Callum'), findsOneWidget);
    expect(find.text('Play with Cal'), findsNothing);
  });

  // The real bodies: no read is overridden but the app's sign-in and the
  // games' client, which counts the tables asked for.
  group('the reads follow the account signed in', () {
    late AuthSwitch auth;
    late ProviderContainer container;

    setUp(() {
      auth = AuthSwitch('a');
      container = ProviderContainer(overrides: auth.overrides);
    });

    tearDown(() async {
      container.dispose();
      await auth.close();
    });

    /// Lets the auth stream's event land and what it moved rebuild.
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    test('the id: each account, and a token refresh tells nobody', () async {
      final seen = <String?>[];
      container.listen<String?>(
        currentUserIdProvider,
        (_, next) => seen.add(next),
      );
      await settle();
      expect(container.read(currentUserIdProvider), 'a');
      expect(seen, isEmpty);

      // A token refresh: a new event, a new User object, the same id.
      auth.signIn('a');
      await settle();
      expect(auth.events, 2, reason: 'the event landed');
      expect(seen, isEmpty);

      auth.signOut();
      await settle();
      expect(container.read(currentUserIdProvider), isNull);

      auth.signIn('b');
      await settle();
      expect(container.read(currentUserIdProvider), 'b');
      expect(seen, [null, 'b']);
    });

    test('the fallback: while the app\'s sign-in has not answered, the '
        'client is asked', () async {
      final waiting = ProviderContainer(
        overrides: [
          ...auth.overrides.skip(1),
          authStateProvider.overrideWith((ref) => const Stream<User?>.empty()),
        ],
      );
      addTearDown(waiting.dispose);
      expect(waiting.read(authStateProvider).isLoading, isTrue);
      expect(waiting.read(currentUserIdProvider), 'a');

      final failed = ProviderContainer(
        overrides: [
          ...auth.overrides.skip(1),
          authStateProvider.overrideWith(
            (ref) => Stream<User?>.error(StateError('no auth')),
          ),
        ],
      );
      addTearDown(failed.dispose);
      failed.listen(authStateProvider, (_, __) {});
      await settle();
      expect(failed.read(authStateProvider).hasError, isTrue);
      expect(failed.read(currentUserIdProvider), 'a');
    });

    test('the relationship is read again for another account, not for a '
        'token refresh', () async {
      container.listen(currentRelationshipIdProvider, (_, __) {});
      await settle();
      expect(auth.client.asked['relationships'], 1);

      auth.signIn('a');
      await settle();
      expect(auth.client.asked['relationships'], 1);

      auth.signIn('b');
      await settle();
      expect(auth.client.asked['relationships'], 2);
    });

    test('the partner\'s name is read again for another account with '
        'nothing else of the games ever read', () async {
      // I1 at its root: only the name is listened to, as on a hub with no
      // game in progress.
      final states = <AsyncValue<String?>>[];
      container.listen<AsyncValue<String?>>(
        gamePartnerNameProvider,
        (_, next) => states.add(next),
      );
      await settle();
      final before = states.length;

      auth.signIn('a');
      await settle();
      expect(states.length, before, reason: 'a token refresh tells nobody');

      auth.signIn('b');
      await settle();
      expect(states.skip(before).any((s) => s.isReloading), isTrue);
    });

    test(
      'a failed first name read for another account answers no name, not '
      'the last one; a failed same-account re-read is still an error',
      () async {
        // No Supabase in a test: every name read fails.
        container.listen(gamePartnerNameProvider, (_, __) {});
        await settle();
        expect(container.read(gamePartnerNameProvider).hasError, isTrue);

        // The control: the same account read again fails as an error.
        container.invalidate(gamePartnerNameProvider);
        await settle();
        expect(container.read(gamePartnerNameProvider).hasError, isTrue);

        auth.signIn('b');
        await settle();
        final name = container.read(gamePartnerNameProvider);
        expect(name.hasError, isFalse);
        expect(name.hasValue, isTrue);
        expect(name.value, isNull);
      },
    );

    test('both lists are read again for another account', () async {
      final lists = ProviderContainer(
        overrides: [
          ...auth.overrides,
          currentRelationshipIdProvider.overrideWith((ref) async => 'rel-1'),
        ],
      );
      addTearDown(lists.dispose);
      lists.listen(activeGamesProvider, (_, __) {});
      lists.listen(recentGamesProvider, (_, __) {});
      await settle();
      expect(auth.client.asked['game_sessions'], 2);

      auth.signIn('a');
      await settle();
      expect(auth.client.asked['game_sessions'], 2);

      auth.signIn('b');
      await settle();
      expect(auth.client.asked['game_sessions'], 4);
    });

    test('a card watched is read again for another account', () async {
      container.listen(gameCardProvider('s1'), (_, __) {});
      await settle();
      expect(auth.client.asked['game_sessions'], 1);

      auth.signIn('a');
      await settle();
      expect(auth.client.asked['game_sessions'], 1);

      auth.signIn('b');
      await settle();
      expect(auth.client.asked['game_sessions'], 2);
    });

    test('a card in its keep-alive is gone when the account changes: the '
        'next account never inherits it', () async {
      final sub = container.listen(gameCardProvider('s1'), (_, __) {});
      await settle();
      sub.close();
      await settle();
      // The control: held for its 30 seconds with nobody watching.
      expect(container.exists(gameCardProvider('s1')), isTrue);

      auth.signIn('b');
      await settle();
      expect(container.exists(gameCardProvider('s1')), isFalse);
    });
  });
}
