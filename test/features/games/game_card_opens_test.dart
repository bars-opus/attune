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
import 'package:attune/i10n/generated/app_localizations.dart';

GameCardState _finished(String gameType, {String? status}) => GameCardState(
  gameType: gameType,
  status: status ?? 'completed',
  currentTurnUserId: null,
  winnerUserId: null,
  currentRound: null,
  totalRounds: null,
);

void main() {
  // Each card starts unseen: a card shown in an earlier test would
  // otherwise reload on what it last said.
  setUp(GameMessageBubble.clearLastKnown);

  test('which cards take a tap', () {
    final types = gameCatalogue.map((game) => game.gameType).toList();
    expect(types, isNotEmpty);
    expect(types, contains('word_hunt'));
    expect(types, contains('snakes_and_ladders'));
    expect(types, contains('chess'));
    expect(types, contains('pool'));
    const opensWhenOver = {
      'word_hunt',
      'snakes_and_ladders',
      'chess',
      'pool',
    };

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
      // A finished or ended card opens too (owner 2026-12-13): Word Hunt's
      // and Snakes and Ladders' to their result, every other game's to its
      // landing page, where a new game starts.
      for (final status in ['completed', 'abandoned']) {
        expect(
          gameCardOpens(gameType: type, status: status),
          hasDestination,
          reason: '$type $status',
        );
        expect(
          gameCardOpensResult(gameType: type, status: status),
          opensWhenOver.contains(type),
          reason: '$type $status result',
        );
      }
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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

  test('a finished This or That opens its reveal until it is watched', () {
    expect(
      gameCardOpensResult(
        gameType: 'this_or_that',
        status: 'completed',
        revealUnseen: true,
      ),
      isTrue,
    );
    expect(
      gameCardOpensResult(gameType: 'this_or_that', status: 'completed'),
      isFalse,
    );
    // Only This or That has a reveal to watch.
    expect(
      gameCardOpensResult(
        gameType: 'mirror',
        status: 'completed',
        revealUnseen: true,
      ),
      isFalse,
    );
  });

  group('a finished card', () {
    late List<(String, String, bool)> taps;
    late List<String> landings;

    Future<void> pumpCard(
      WidgetTester tester,
      String gameType, {
      String status = 'completed',
    }) async {
      taps = [];
      landings = [];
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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
                        onOpenLanding: landings.add,
                      ),
                    ),
                  ),
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The session has landed: the card reads it as finished, or ended
      // (a chess or pool game with no winner is a draw).
      expect(
        find.text(
          status == 'abandoned'
              ? 'Ended'
              : gameType == 'chess' || gameType == 'pool'

              ? 'Draw'
              : 'Finished',
        ),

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

    testWidgets('a finished This or That card opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester, 'this_or_that');

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      await tester.tap(find.byType(GameMessageBubble));
      await tester.pump();

      expect(landings, ['this_or_that']);
      expect(taps, isEmpty);
    });

    testWidgets('a finished Truth or Dare card opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester, 'truth_or_dare');

      await tester.tap(find.byType(GameMessageBubble));
      await tester.pump();

      expect(landings, ['truth_or_dare']);
      expect(taps, isEmpty);
    });

    testWidgets('a finished Word Hunt card opens its result, not the landing '
        'page', (tester) async {
      await pumpCard(tester, 'word_hunt');

      await tester.tap(find.byType(GameMessageBubble));
      await tester.pump();

      expect(landings, isEmpty);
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

    for (final status in ['completed', 'abandoned']) {
      testWidgets('a $status chess card opens its result, without accepting '
          'anything', (tester) async {
        expect(gameCardOpens(gameType: 'chess', status: status), isTrue);
        expect(gameCardOpensResult(gameType: 'chess', status: status), isTrue);
        await pumpCard(tester, 'chess', status: status);

        await tester.tap(find.byType(GameMessageBubble));
        await tester.pump();

        expect(taps, [('chess', 's1', false)]);
      });

      testWidgets('a $status pool card opens its result, without accepting '
          'anything', (tester) async {
        expect(gameCardOpens(gameType: 'pool', status: status), isTrue);
        expect(gameCardOpensResult(gameType: 'pool', status: status), isTrue);
        await pumpCard(tester, 'pool', status: status);

        await tester.tap(find.byType(GameMessageBubble));
        await tester.pump();

        expect(taps, [('pool', 's1', false)]);
      });
    }


    testWidgets('an ended This or That card opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester, 'this_or_that', status: 'abandoned');

      await tester.tap(find.byType(GameMessageBubble));
      await tester.pump();

      expect(landings, ['this_or_that']);
      expect(taps, isEmpty);
    });

    testWidgets('an ended 36 Questions card opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester, '36_questions', status: 'abandoned');

      await tester.tap(find.byType(GameMessageBubble));
      await tester.pump();

      expect(landings, ['36_questions']);
      expect(taps, isEmpty);
    });
  });
}
