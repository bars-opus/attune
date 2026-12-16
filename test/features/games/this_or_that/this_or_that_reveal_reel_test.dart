import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_reel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

/// The reveal reel (all at once, owner 2026-12-13): every answer turns
/// over, one question at a time, once both partners have locked in.
void main() {
  setUpAll(loadGameTestFonts);

  /// Rounds revealed with the viewer (user_a) and partner picks given.
  List<GameRound> deck(List<(String, String)> picks) => [
    for (var i = 0; i < picks.length; i++)
      GameRound(
        id: 'r${i + 1}',
        sessionId: 's1',
        roundNumber: i + 1,
        questionText: 'Question number ${i + 1}?',
        optionA: 'This ${i + 1}',
        optionB: 'That ${i + 1}',
        answerA: picks[i].$1,
        answerB: picks[i].$2,
        bothAnswered: true,
      ),
  ];

  Future<void> pump(
    WidgetTester tester, {
    required List<GameRound> rounds,
    bool celebrate = true,
    VoidCallback? onFinished,
    FakeSoundService? sounds,
    bool reduceMotion = true,
    bool settle = true,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        ThisOrThatRevealReel(
          rounds: rounds,
          isPartnerA: true,
          partnerName: 'Ama',
          celebrate: celebrate,
          onFinished: onFinished ?? () {},
        ),
        prefs: await testPrefs(),
        sound: sounds,
        reduceMotion: reduceMotion,
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  final next = find.text('Next answer');
  final result = find.text('See our result');
  final soFar = find.byKey(const ValueKey('tot-matches-so-far'));

  testWidgets('turns over each question in order', (tester) async {
    var finished = 0;
    await pump(
      tester,
      rounds: deck(List.filled(10, ('a', 'b'))),
      onFinished: () => finished++,
    );

    for (var i = 1; i < 10; i++) {
      expect(find.text('Question number $i?'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.text('Question number 10?'), findsOneWidget);
    expect(next, findsNothing);
    expect(finished, 0);

    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(finished, 1);
  });

  testWidgets('counts matches so far', (tester) async {
    await pump(tester, rounds: deck([('a', 'a'), ('a', 'b'), ('b', 'b')]));

    expect(tester.widget<Text>(soFar).data, '1 match so far');
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(soFar).data, '1 match so far');
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(soFar).data, '2 matches so far');
  });

  testWidgets('says no matches so far when there are none', (tester) async {
    await pump(tester, rounds: deck([('a', 'b'), ('b', 'b')]));

    expect(tester.widget<Text>(soFar).data, 'No matches so far');
  });

  testWidgets('Skip goes to the result', (tester) async {
    var finished = 0;
    await pump(
      tester,
      rounds: deck(List.filled(10, ('a', 'a'))),
      onFinished: () => finished++,
    );

    await tester.tap(find.text('Skip to our result'));
    await tester.pumpAndSettle();
    expect(finished, 1);
  });

  testWidgets('a match bursts once on that question when celebrating', (
    tester,
  ) async {
    final sounds = FakeSoundService();
    await pump(tester, rounds: deck([('a', 'a'), ('a', 'b')]), sounds: sounds);

    expect(tester.widget<GameBurst>(find.byType(GameBurst)).count, 1);
    expect(sounds.played, [AppSound.gameMatch]);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(tester.widget<GameBurst>(find.byType(GameBurst)).count, 0);
  });

  testWidgets('nothing celebrates when celebrate is false', (tester) async {
    final sounds = FakeSoundService();
    await pump(
      tester,
      rounds: deck([('a', 'a'), ('a', 'b')]),
      celebrate: false,
      sounds: sounds,
    );

    expect(tester.widget<GameBurst>(find.byType(GameBurst)).count, 0);
    expect(sounds.played, isEmpty);
  });

  group('the opening, once both are locked in (owner 2026-12-14)', () {
    final opening = find.byKey(const ValueKey('tot-reveal-opening'));
    final first = find.text('Question number 1?');

    testWidgets('says both are locked in, then turns to the first answer '
        'by itself', (tester) async {
      final sounds = FakeSoundService();
      await pump(
        tester,
        rounds: deck(List.filled(3, ('a', 'b'))),
        reduceMotion: false,
        settle: false,
        sounds: sounds,
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(opening, findsOneWidget);
      expect(find.text("You're both locked in"), findsOneWidget);
      expect(find.text('Here comes the reveal'), findsOneWidget);
      expect(first, findsNothing);
      expect(sounds.played, contains(AppSound.gameReveal));

      await tester.pumpAndSettle();
      expect(opening, findsNothing);
      expect(first, findsOneWidget);
    });

    testWidgets('a tap goes straight to the first answer', (tester) async {
      await pump(
        tester,
        rounds: deck(List.filled(3, ('a', 'b'))),
        reduceMotion: false,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(opening);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(first, findsOneWidget);
      expect(opening, findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('under reduce motion, or looked back on, the reel opens on '
        'the first answer', (tester) async {
      await pump(tester, rounds: deck(List.filled(3, ('a', 'b'))));
      expect(opening, findsNothing);
      expect(first, findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        rounds: deck(List.filled(3, ('a', 'b'))),
        celebrate: false,
        reduceMotion: false,
        settle: false,
      );
      await tester.pump();
      expect(opening, findsNothing);
      expect(first, findsOneWidget);
      await tester.pumpAndSettle();
    });
  });
}
