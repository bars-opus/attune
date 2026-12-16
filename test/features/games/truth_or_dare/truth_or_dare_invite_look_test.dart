import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// Both ends of a Truth or Dare invite stand on the shared invite screen:
/// the game's art, its name, who is waiting, and the game on offer as
/// chips (owner 2026-12-12).
void main() {
  setUpAll(loadGameTestFonts);

  final screens = truthOrDareShellScreens();

  testWidgets('the partner\'s invitation: the art, the game, and its facts', (
    tester,
  ) async {
    await pumpTruthOrDareScreen(tester, screens['invitation']!);

    expect(find.byType(GameInviteScreen), findsOneWidget);
    expect(find.byType(GameArtwork), findsOneWidget);
    expect(find.text('Truth or Dare'), findsOneWidget);
    expect(find.text('Ama invited you to play'), findsOneWidget);
    expect(find.text('Waiting for you'), findsOneWidget);
    expect(find.text('Connecting tone'), findsOneWidget);
    expect(find.text('~15 minutes'), findsOneWidget);
    expect(find.text('10 rounds'), findsOneWidget);
    expect(find.text('Let’s play!'), findsOneWidget);
    expect(find.text('Maybe later'), findsOneWidget);
    expect(find.byKey(const ValueKey('game-invite-note')), findsNothing);
  });

  testWidgets('an intimate invitation carries the adult-content note', (
    tester,
  ) async {
    await pumpTruthOrDareScreen(tester, screens['invitation_intimate']!);

    expect(find.byType(GameInviteScreen), findsOneWidget);
    expect(find.text('Intimate tone'), findsOneWidget);
    expect(
      find.text(
        'This tone contains adult content. Do you want to play at this level?',
      ),
      findsOneWidget,
    );
    expect(find.text('Yes, I’m in'), findsOneWidget);
    expect(find.text('Decline — play at Spicy instead'), findsOneWidget);
  });

  testWidgets('the sender\'s side: sent, not joined yet, and Cancel', (
    tester,
  ) async {
    await pumpTruthOrDareScreen(tester, screens['invite_sent']!);

    expect(find.byType(GameInviteScreen), findsOneWidget);
    expect(find.byType(GameArtwork), findsOneWidget);
    expect(find.text('Invitation sent to Ama'), findsOneWidget);
    expect(find.text('Not joined yet'), findsOneWidget);
    expect(find.text('10 rounds'), findsOneWidget);
    expect(find.text('Cancel invitation'), findsOneWidget);
  });
}
