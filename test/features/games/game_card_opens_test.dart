import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'platform/support/game_test_support.dart';

GameCardState _finished(String gameType, {String? status}) => GameCardState(
  gameType: gameType,
  status: status ?? 'completed',
  currentTurnUserId: null,
  winnerUserId: null,
  currentRound: null,
  totalRounds: null,
);

void main() {
  test('which cards take a tap', () {
    final types = gameCatalogue.map((game) => game.gameType).toList();
    expect(types, isNotEmpty);
    expect(types, contains('word_hunt'));
    expect(types, contains('snakes_and_ladders'));
    const opensWhenOver = {'word_hunt', 'snakes_and_ladders'};

    for (final type in types) {
      // Games review M-4: a game in play opens only when the app has
      // somewhere to take it (Never Have I Ever has no screens).
      final hasDestination = chatGameDestinationForType(type) != null;
      for (final status in ['invited', 'active']) {
        expect(
          gameCardOpens(gameType: type, status: status),
          hasDestination,
          reason: '$type $status',
        );
      }
      expect(
        gameCardOpens(gameType: type, status: 'completed'),
        opensWhenOver.contains(type),
        reason: '$type completed',
      );
      // An ended Word Hunt or Snakes and Ladders opens (its result, or
      // that it ended before it was played); every other ended game stays
      // a record.
      expect(
        gameCardOpens(gameType: type, status: 'abandoned'),
        opensWhenOver.contains(type),
        reason: '$type abandoned',
      );
      expect(
        gameCardOpens(gameType: type, status: null),
        isFalse,
        reason: '$type not read yet',
      );
    }
  });

  test('a card of a game this app does not know takes no tap', () {
    for (final status in ['invited', 'active']) {
      expect(
        gameCardOpens(gameType: 'retired_game', status: status),
        isFalse,
        reason: status,
      );
    }
  });

  group('a card with nothing to open (games review M-4)', () {
    late List<(String, String, bool)> taps;

    Future<void> pumpCard(
      WidgetTester tester,
      Stream<GameCardState?> Function() stream,
    ) async {
      taps = [];
      useSurface(tester, phone);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [gameCardProvider.overrideWith((ref, id) => stream())],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder:
                (context, _) => MaterialApp(
                  theme: AppTheme.lightTheme,
                  home: Scaffold(
                    body: Center(
                      child: GameMessageBubble(
                        sessionId: 's1',
                        viewerId: 'me',
                        viewerIsSender: false,
                        fallbackLabel: 'Retired Game',
                        onTap:
                            (type, sessionId, autoAccept) =>
                                taps.add((type, sessionId, autoAccept)),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('an unknown game in play: no arrow, no tap, said quietly', (
      tester,
    ) async {
      await pumpCard(
        tester,
        () => Stream.value(_finished('retired_game', status: 'active')),
      );

      expect(find.text('Not available'), findsOneWidget);
      expect(find.text('Tap to play'), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      await tester.tap(find.byType(GameMessageBubble), warnIfMissed: false);
      await tester.pump();
      expect(taps, isEmpty);
    });

    testWidgets('a session that is gone reads as no longer available, not '
        'as loading', (tester) async {
      await pumpCard(tester, () => Stream<GameCardState?>.value(null));

      expect(find.text('No longer available'), findsOneWidget);
      expect(find.text('…'), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      await tester.tap(find.byType(GameMessageBubble), warnIfMissed: false);
      await tester.pump();
      expect(taps, isEmpty);
    });

    testWidgets('a card still loading says so', (tester) async {
      await pumpCard(tester, () => const Stream<GameCardState?>.empty());

      expect(find.text('…'), findsOneWidget);
      expect(find.text('No longer available'), findsNothing);
    });
  });

  group('a finished card', () {
    late List<(String, String, bool)> taps;

    Future<void> pumpCard(
      WidgetTester tester,
      String gameType, {
      String status = 'completed',
    }) async {
      taps = [];
      useSurface(tester, phone);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameCardProvider.overrideWith(
              (ref, id) => Stream.value(_finished(gameType, status: status)),
            ),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder:
                (context, _) => MaterialApp(
                  theme: AppTheme.lightTheme,
                  home: Scaffold(
                    body: Center(
                      child: GameMessageBubble(
                        sessionId: 's1',
                        viewerId: 'me',
                        // Not the sender: the one viewer for whom a tap on
                        // an invitation would accept, so a stray accept
                        // here would show.
                        viewerIsSender: false,
                        onTap:
                            (type, sessionId, autoAccept) =>
                                taps.add((type, sessionId, autoAccept)),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The session has landed: the card reads it as finished, or ended.
      expect(
        find.text(status == 'abandoned' ? 'Ended' : 'Finished'),
        findsOneWidget,
      );
    }

    testWidgets(
      'a finished Word Hunt card opens its result, without accepting anything',
      (tester) async {
        await pumpCard(tester, 'word_hunt');

        await tester.tap(find.byType(GameMessageBubble));
        await tester.pump();

        expect(taps, [('word_hunt', 's1', false)]);
      },
    );

    testWidgets('a finished This or That card still takes no tap', (
      tester,
    ) async {
      await pumpCard(tester, 'this_or_that');

      await tester.tap(find.byType(GameMessageBubble), warnIfMissed: false);
      await tester.pump();

      expect(taps, isEmpty);
    });

    testWidgets('an ended Word Hunt card opens, without accepting anything', (
      tester,
    ) async {
      await pumpCard(tester, 'word_hunt', status: 'abandoned');

      await tester.tap(find.byType(GameMessageBubble));
      await tester.pump();

      expect(taps, [('word_hunt', 's1', false)]);
    });

    testWidgets(
      'a finished Snakes and Ladders card opens its result, without accepting anything',
      (tester) async {
        await pumpCard(tester, 'snakes_and_ladders');

        await tester.tap(find.byType(GameMessageBubble));
        await tester.pump();

        expect(taps, [('snakes_and_ladders', 's1', false)]);
      },
    );

    testWidgets(
      'an ended Snakes and Ladders card opens, without accepting anything',
      (tester) async {
        await pumpCard(tester, 'snakes_and_ladders', status: 'abandoned');

        await tester.tap(find.byType(GameMessageBubble));
        await tester.pump();

        expect(taps, [('snakes_and_ladders', 's1', false)]);
      },
    );

    testWidgets('an ended This or That card takes no tap', (tester) async {
      await pumpCard(tester, 'this_or_that', status: 'abandoned');

      await tester.tap(find.byType(GameMessageBubble), warnIfMissed: false);
      await tester.pump();

      expect(taps, isEmpty);
    });
  });
}
