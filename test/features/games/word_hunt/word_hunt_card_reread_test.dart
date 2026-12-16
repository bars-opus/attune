import 'dart:async';

import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_hunt_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_wait_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_router_host.dart';
import '../support/en.dart';

/// A Word Hunt finisher's In play row (and the chat card, the same
/// gameCardProvider) reads "Waiting for Ama" as soon as their attempt ends.
///
/// The end is written to word_hunt_attempts, which the card does not
/// stream, and the hub, kept under the hunt, does not read its rows' cards
/// again on coming back: the card is read again only because the hunt
/// asked for it (wordHuntAttemptEnded).
void main() {
  setUpAll(loadGameTestFonts);

  late FakeWordHuntGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;
  late int cardReads;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: const WordHuntFacts(started: true));
    live = ControlledLive();
    events = StreamController<void>();
    cardReads = 0;
  });
  tearDown(() async {
    gateway.verifyAllUsed();
    await live.close();
    await events.close();
  });

  Finder row() => find.byKey(const ValueKey('games-hub-session-s1'));
  Finder rowSays(String text) =>
      find.descendant(of: row(), matching: find.text(text));

  /// The hub with the hunt in play under the real Word Hunt router; the
  /// card is what session_game_round_state answers the viewer for the
  /// fake's hunt: (the viewer's attempt is over, false).
  Future<void> pumpHub(WidgetTester tester) async {
    final epoch = tester.binding.clock.now();
    await pumpWordHuntRouter(
      tester,
      under: const GamesHubScreen(),
      overrides: [
        ...wordHuntOverrides(
          gateway: gateway,
          live: live,
          clock: () => tester.binding.clock.now().difference(epoch),
        ),
        activeGamesProvider.overrideWith(
          (ref) async => [
            {'id': 's1', 'game_type': 'word_hunt', 'initiator_id': wordHuntMe},
          ],
        ),
        gameSessionEventsProvider.overrideWith((ref) => events.stream),
        currentUserIdProvider.overrideWithValue(wordHuntMe),
        gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
        gameCardProvider.overrideWith((ref, id) {
          cardReads++;
          final hunt = gateway.hunts[id]!;
          final active = hunt.status == 'active';
          return Stream.value(
            GameCardState(
              gameType: 'word_hunt',
              status: hunt.status,
              currentTurnUserId: null,
              winnerUserId: null,
              currentRound: 1,
              totalRounds: 1,
              viewerAnswered: active ? hunt.mine.isTerminal : null,
              partnerAnswered: active ? false : null,
            ),
          );
        }),
      ],
    );
    await tester.pump();
    await tester.pumpAndSettle();
    // The control: still hunting, the row says Your turn, read once.
    expect(rowSays('Your turn'), findsOneWidget);
    expect(cardReads, 1);

    await tester.tap(row());
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntHuntScreen), findsOneWidget);
  }

  /// Back on the hub: the row says the partner is waited on.
  Future<void> expectWaitingOnReturn(WidgetTester tester) async {
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    // Read again while the hunt was in front: the attempt's end landed.
    expect(cardReads, 2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(GamesHubScreen), findsOneWidget);
    expect(rowSays('Waiting for Ama'), findsOneWidget);
    expect(rowSays('Your turn'), findsNothing);
    expect(cardReads, 2, reason: 'coming back reads no card');
  }

  testWidgets('after Stop looking, the finisher\'s row says Waiting for Ama', (
    tester,
  ) async {
    await pumpHub(tester);

    await tester.tap(
      find.widgetWithText(GameSecondaryButton, WordHuntStrings.stopLooking(en)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(WordHuntStrings.stopLooking(en)),
      ),
    );
    await tester.pumpAndSettle();
    expect(gateway.count('giveUp'), 1);
    expect(gateway.hunt!.mine, WordHuntStatus.gaveUp);

    await expectWaitingOnReturn(tester);
  });

  testWidgets('after the find, the finisher\'s row says Waiting for Ama', (
    tester,
  ) async {
    await pumpHub(tester);

    tester.widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard)).onGuess!(
      wordHuntPlacement,
    );
    await tester.pumpAndSettle();
    expect(gateway.count('submit'), 1);
    expect(gateway.hunt!.mine, WordHuntStatus.found);

    await expectWaitingOnReturn(tester);
  });

  testWidgets('a guess answered after the server\'s deadline, before the '
      'phone\'s clock reads zero: the row says Waiting for Ama', (
    tester,
  ) async {
    await pumpHub(tester);
    expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);

    // The server's clock is past the deadline; the phone's is not.
    gateway.hunt = gateway.hunt!.copyWith(secondsSinceStart: 601);
    tester.widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard)).onGuess!(
      wordHuntPlacement,
    );
    await tester.pumpAndSettle();
    expect(gateway.count('submit'), 1);
    expect(gateway.hunt!.mine, WordHuntStatus.timedOut);

    await expectWaitingOnReturn(tester);
  });

  testWidgets('the clock running out: once the read says the attempt is '
      'over, the row says Waiting for Ama', (tester) async {
    gateway.hunt = const WordHuntFacts(started: true, secondsSinceStart: 595);
    await pumpHub(tester);

    // The server's clock moved by hand, as the fake's stands still.
    gateway.hunt = gateway.hunt!.copyWith(secondsSinceStart: 601);
    final reads = gateway.count('getState');
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(gateway.count('getState'), greaterThan(reads));
    expect(gateway.count('giveUp') + gateway.count('submit'), 0);
    expect(gateway.hunt!.mine, WordHuntStatus.timedOut);

    await expectWaitingOnReturn(tester);
  });
}
