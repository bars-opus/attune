import 'dart:io';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/truth_or_dare_fakes.dart';

/// Truth or Dare's card flip on a phone, in a LIGHT app: face down, landed
/// on a truth, landed on a dare, and under the first-time tutorial.
///
/// For looking at: open the PNGs when they are regenerated.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  // Text is drawn slightly differently on each operating system; these are
  // compared where they are made.
  final comparedHere = Platform.isMacOS;

  Future<void> pumpFlip(
    WidgetTester tester, {
    String type = 'truth',
    bool coachSeen = true,
    bool tap = false,
  }) async {
    final repository = MockTruthOrDareRepository();
    flipAnswers(repository, types: [type]);
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const CardFlipScreen(
          sessionId: 's1',
          roundNumber: 3,
          totalRounds: 10,
          tone: 'connecting',
          isPartnerA: true,
          partnerName: 'Ama',
          activePartnerId: 'user-a',
        ),
        prefs: await testPrefs({
          if (coachSeen) GameCoachStore.key('truth_or_dare'): true,
        }),
        reduceMotion: true,
        overrides: truthOrDareOverrides(repository: repository),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    if (tap) {
      final card = find.descendant(
        of: find.byType(CardFlipScreen),
        matching: find.byType(GameTile),
      );
      expect(card, findsOneWidget);
      await tester.tap(card);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('face down on a phone', (tester) async {
    await pumpFlip(tester);
    expect(find.text('?'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/truth_or_dare_flip.phone.png'),
    );
  }, skip: !comparedHere);

  testWidgets('landed on a truth on a phone', (tester) async {
    await pumpFlip(tester, tap: true);
    expect(find.text('TRUTH'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/truth_or_dare_flip_truth.phone.png'),
    );
  }, skip: !comparedHere);

  testWidgets('landed on a dare on a phone', (tester) async {
    await pumpFlip(tester, type: 'dare', tap: true);
    expect(find.text('DARE'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/truth_or_dare_flip_dare.phone.png'),
    );
  }, skip: !comparedHere);

  testWidgets('the first-time tutorial on a phone', (tester) async {
    await pumpFlip(tester, coachSeen: false);
    expect(find.byType(GameCoachBubble), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/truth_or_dare_flip_coach.phone.png'),
    );
  }, skip: !comparedHere);
}
