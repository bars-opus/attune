import 'dart:async';

import 'package:attune/features/games/platform/game_account.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  late int idReads;
  late int relationshipReads;
  late int nameReads;
  late int listReads;
  late int channelOpens;
  late int cardReads;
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
    idReads = 0;
    relationshipReads = 0;
    nameReads = 0;
    listReads = 0;
    channelOpens = 0;
    cardReads = 0;
    heldName = null;
  });

  List<Override> overrides() => [
    gamesSignedInNowProvider.overrideWithValue(() => signedIn),
    currentUserIdProvider.overrideWith((ref) {
      idReads++;
      return signedIn;
    }),
    currentRelationshipIdProvider.overrideWith((ref) async {
      relationshipReads++;
      return 'rel-$signedIn';
    }),
    activeGamesProvider.overrideWith((ref) async {
      listReads++;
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
      channelOpens++;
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
      cardReads++;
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

  Finder row(String sessionId) =>
      find.byKey(ValueKey('games-hub-session-$sessionId'));

  testWidgets('the same account: nothing is read again', (tester) async {
    await pumpHub(tester);
    expect(find.text('Play with Bea'), findsOneWidget);
    expect(row('s-a'), findsOneWidget);
    expect(idReads, 1);
    expect(relationshipReads, 1);

    followGamesAccount(grabbed);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(idReads, 1);
    expect(relationshipReads, 1);
    expect(nameReads, 1);
    expect(listReads, 1);
    expect(channelOpens, 1);
    expect(cardReads, 1);
    expect(find.text('Play with Bea'), findsOneWidget);
  });

  testWidgets('another account signed in: the id, the relationship, the name '
      'and the games are read again', (tester) async {
    await pumpHub(tester);
    expect(find.text('Play with Bea'), findsOneWidget);
    expect(row('s-a'), findsOneWidget);
    expect(
      [idReads, relationshipReads, nameReads, listReads, channelOpens],
      [1, 1, 1, 1, 1],
    );
    expect(cardReads, 1);

    // The first account signs out and the second signs in.
    signedIn = 'b';
    followGamesAccount(grabbed);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      [idReads, relationshipReads, nameReads, listReads, channelOpens],
      [2, 2, 2, 2, 2],
    );
    expect(find.text('Play with Cal'), findsOneWidget);
    expect(find.text('Play with Bea'), findsNothing);
    expect(row('s-b'), findsOneWidget);
    expect(row('s-a'), findsNothing);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GamesHubScreen)),
    );
    expect(container.read(currentUserIdProvider), 'b');
  });

  testWidgets('an account id never read is not created by the check', (
    tester,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: _Grab((ref) => grabbed = ref),
        prefs: await testPrefs(),
        overrides: overrides(),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_Grab)),
    );
    expect(container.exists(currentUserIdProvider), isFalse);

    signedIn = 'b';
    followGamesAccount(grabbed);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(container.exists(currentUserIdProvider), isFalse);
    expect(idReads, 0);
    expect(relationshipReads, 0);

    // The control: once read, the same call does drop it.
    expect(container.read(currentUserIdProvider), 'b');
    signedIn = 'a';
    followGamesAccount(grabbed);
    expect(container.read(currentUserIdProvider), 'a');
    expect(idReads, 2);
  });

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
}
