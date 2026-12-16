import 'package:attune/features/games/platform/shell/game_hub_carousel.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';

/// Previously played (owner 2026-12-14): the card the row rests on starts
/// on the hub's edge, in line with the section titles and the rows above,
/// not centred.
void main() {
  setUpAll(loadGameTestFonts);

  const inset = 16.0;
  Finder card(String type) => find.byKey(ValueKey('game-hub-card-$type'));

  Future<void> pumpCarousel(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: ListView(
            children: [
              GameHubCarousel(
                games: [thirtySixGame, thisOrThatGame, truthOrDareGame],
                inset: inset,
                onOpen: (_) {},
              ),
            ],
          ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> swipe(WidgetTester tester) async {
    await tester.drag(find.byType(GameHubCarousel), const Offset(-200, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('the first card starts on the hub\'s edge', (tester) async {
    await pumpCarousel(tester);
    expect(tester.getRect(card('36_questions')).left, closeTo(inset, 1));
    // The next peeks in on the right.
    expect(tester.getRect(card('this_or_that')).left, lessThan(phone.width));
  });

  testWidgets('every card the row rests on starts on the same edge, the '
      'last one too', (tester) async {
    await pumpCarousel(tester);
    await swipe(tester);
    expect(tester.getRect(card('this_or_that')).left, closeTo(inset, 1));
    await swipe(tester);
    expect(tester.getRect(card('truth_or_dare')).left, closeTo(inset, 1));
  });
}
