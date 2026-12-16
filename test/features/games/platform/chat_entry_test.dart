import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/platform/legacy/legacy_game_opener.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../truth_or_dare/support/truth_or_dare_fakes.dart';
import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

void main() {
  group('openGameRoute, This or That', () {
    Future<void> pumpCard(WidgetTester tester, {String? sessionId}) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed:
                          () => unawaited(
                            openGameRoute(
                              context,
                              ChatGameDestination.thisOrThat,
                              relationshipId: 'r1',
                              sessionId: sessionId,
                            ),
                          ),
                      child: const Text('card'),
                    ),
                  ),
                ),
          ),
          prefs: await testPrefs(),
        ),
      );
      await tester.pump();
    }

    testWidgets('a This or That card opens that game, not a landing page', (
      tester,
    ) async {
      await pumpCard(tester, sessionId: 's1');

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:thisOrThatSessionRouter:s1'), findsOneWidget);
      expect(find.textContaining('opened:gameLanding'), findsNothing);
    });

    testWidgets('This or That with no session opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester);

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:gameLanding:this_or_that'), findsOneWidget);
      expect(
        find.textContaining('opened:thisOrThatSessionRouter'),
        findsNothing,
      );
    });
  });

  group('openGameRoute, Truth or Dare', () {
    Future<void> pumpCard(WidgetTester tester, {String? sessionId}) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed:
                          () => unawaited(
                            openGameRoute(
                              context,
                              ChatGameDestination.truthOrDare,
                              relationshipId: 'r1',
                              sessionId: sessionId,
                            ),
                          ),
                      child: const Text('card'),
                    ),
                  ),
                ),
          ),
          prefs: await testPrefs(),
          routes: [
            ...truthOrDareStandIns(),
            // The old lobby, stood in so a push to it shows rather than
            // throwing, and the tests below can say it never opens.
            GoRoute(
              path: '/stand-in/truth-or-dare-lobby',
              name: 'truthOrDareGame',
              builder:
                  (context, state) => const Scaffold(
                    body: Center(child: Text('opened:truthOrDareGame:')),
                  ),
            ),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets('a Truth or Dare card opens that game, not the old lobby', (
      tester,
    ) async {
      await pumpCard(tester, sessionId: 's1');

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:truthOrDareSessionRouter:s1'), findsOneWidget);
      expect(find.textContaining('opened:truthOrDareGame'), findsNothing);
      expect(find.textContaining('opened:gameLanding'), findsNothing);
    });

    testWidgets('Truth or Dare with no session opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester);

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:gameLanding:truth_or_dare'), findsOneWidget);
      expect(find.textContaining('opened:truthOrDareGame'), findsNothing);
      expect(
        find.textContaining('opened:truthOrDareSessionRouter'),
        findsNothing,
      );
    });
  });

  group('openGameRoute, 36 Questions', () {
    Future<void> pumpCard(WidgetTester tester, {String? sessionId}) async {
      GoRoute standIn(String name, String path) => GoRoute(
        path: path,
        name: name,
        builder:
            (context, state) => Scaffold(
              body: Center(
                child: Text('opened:$name:${state.extra?.toString() ?? ''}'),
              ),
            ),
      );

      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed:
                          () => unawaited(
                            openGameRoute(
                              context,
                              ChatGameDestination.thirtySixQuestions,
                              relationshipId: 'r1',
                              sessionId: sessionId,
                            ),
                          ),
                      child: const Text('card'),
                    ),
                  ),
                ),
          ),
          prefs: await testPrefs(),
          routes: [
            standIn('thirtySixSession', '/stand-in/thirty-six-session'),
            // The old entry screen, stood in so a push to it shows rather
            // than throwing, and the tests below can say it never opens.
            standIn('thirtySixQuestions', '/stand-in/thirty-six-entry'),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets('a 36 Questions card opens its chapter, not the old entry', (
      tester,
    ) async {
      await pumpCard(tester, sessionId: 's1');

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
      expect(find.textContaining('opened:thirtySixQuestions'), findsNothing);
      expect(find.textContaining('opened:gameLanding'), findsNothing);
    });

    testWidgets('36 Questions with no session opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester);

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:gameLanding:36_questions'), findsOneWidget);
      expect(find.textContaining('opened:thirtySixQuestions'), findsNothing);
      expect(find.textContaining('opened:thirtySixSession'), findsNothing);
    });
  });

  group('openGameRoute, Word Hunt', () {
    Future<void> pumpCard(WidgetTester tester, {String? sessionId}) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed:
                          () => unawaited(
                            openGameRoute(
                              context,
                              ChatGameDestination.wordHunt,
                              relationshipId: 'r1',
                              sessionId: sessionId,
                            ),
                          ),
                      child: const Text('card'),
                    ),
                  ),
                ),
          ),
          prefs: await testPrefs(),
          routes: [
            // The session route as the app has it (path pinned in
            // games_untouched_test), stood in so the test can read the
            // relationship and the session it was handed.
            GoRoute(
              path: '/games/word-hunt/:relationshipId',
              name: 'wordHuntGame',
              builder:
                  (context, state) => Scaffold(
                    body: Center(
                      child: Text(
                        'opened:wordHuntGame:'
                        '${state.pathParameters['relationshipId']}:'
                        '${state.uri.queryParameters['session'] ?? ''}',
                      ),
                    ),
                  ),
            ),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets('a Word Hunt card opens that hunt, not a landing page', (
      tester,
    ) async {
      await pumpCard(tester, sessionId: 's1');

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:wordHuntGame:r1:s1'), findsOneWidget);
      expect(find.textContaining('opened:gameLanding'), findsNothing);
    });

    testWidgets('Word Hunt with no session opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester);

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:gameLanding:word_hunt'), findsOneWidget);
      expect(find.textContaining('opened:wordHuntGame'), findsNothing);
    });
  });

  group('openGameRoute, Snakes and Ladders', () {
    Future<void> pumpCard(WidgetTester tester, {String? sessionId}) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed:
                          () => unawaited(
                            openGameRoute(
                              context,
                              ChatGameDestination.snakesAndLadders,
                              relationshipId: 'r1',
                              sessionId: sessionId,
                            ),
                          ),
                      child: const Text('card'),
                    ),
                  ),
                ),
          ),
          prefs: await testPrefs(),
          routes: [
            // The session route as the app has it (path pinned in
            // games_untouched_test), stood in so the test can read the
            // relationship and the session it was handed.
            GoRoute(
              path: '/games/snakes/:relationshipId',
              name: 'snakesGame',
              builder:
                  (context, state) => Scaffold(
                    body: Center(
                      child: Text(
                        'opened:snakesGame:'
                        '${state.pathParameters['relationshipId']}:'
                        '${state.uri.queryParameters['session'] ?? ''}',
                      ),
                    ),
                  ),
            ),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets('a Snakes and Ladders card opens that game, not a landing page', (
      tester,
    ) async {
      await pumpCard(tester, sessionId: 's1');

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(find.text('opened:snakesGame:r1:s1'), findsOneWidget);
      expect(find.textContaining('opened:gameLanding'), findsNothing);
    });

    testWidgets('Snakes and Ladders with no session opens its landing page', (
      tester,
    ) async {
      await pumpCard(tester);

      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();

      expect(
        find.text('opened:gameLanding:snakes_and_ladders'),
        findsOneWidget,
      );
      expect(find.textContaining('opened:snakesGame'), findsNothing);
    });
  });

  test('the games button opens the hub', () {
    // The chat screen cannot be pumped in a unit test; this pins the wiring
    // the same way games_untouched_test pins the rest of it.
    final chat =
        File(
          'lib/features/chat/presentation/screens/chat_screen.dart',
        ).readAsStringSync();
    final body = chat.substring(
      chat.indexOf('void _openGames() {'),
      chat.indexOf('void _toggleHeaderExpanded()'),
    );
    // The hub opens in a sheet over the chat (owner 2026-12-10, a trial);
    // the gamesHub route stays for pushes and "Back to games".
    expect(body, contains('showGamesHubSheet(context)'));
    expect(body, isNot(contains('showChatGamesPicker(')));
  });

  group('the default legacy opener', () {
    late BuildContext home;
    late WidgetRef homeRef;

    // legacyGameOpenerProvider is NOT overridden: the real opener runs,
    // through the chat's routing switch, into the stand-in routes.
    Future<void> pumpHome(WidgetTester tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameRouterHost(
          home: Consumer(
            builder: (context, ref, _) {
              home = context;
              homeRef = ref;
              return const Scaffold(body: Center(child: Text('home')));
            },
          ),
          prefs: await testPrefs(),
          overrides: [
            currentRelationshipIdProvider.overrideWith((ref) async => 'r1'),
          ],
        ),
      );
      await tester.pump();
    }

    testWidgets('opens a This or That session on its board', (tester) async {
      await pumpHome(tester);

      await homeRef.read(legacyGameOpenerProvider)(
        home,
        'this_or_that',
        sessionId: 's1',
      );
      await tester.pumpAndSettle();

      expect(find.text('opened:thisOrThatSessionRouter:s1'), findsOneWidget);
    });

    testWidgets('a game the app cannot route opens nothing', (tester) async {
      await pumpHome(tester);

      // Never Have I Ever has a game type but no screens.
      expect(chatGameDestinationForType('never_have_i_ever'), isNull);
      await homeRef.read(legacyGameOpenerProvider)(home, 'never_have_i_ever');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('opened:'), findsNothing);
      // Positive control: the host is still showing its home screen.
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a start completes once navigation has begun', (tester) async {
      await pumpHome(tester);

      var completed = false;
      unawaited(
        homeRef
            .read(legacyGameOpenerProvider)(
              home,
              'this_or_that',
              sessionId: 's1',
            )
            .then((_) => completed = true),
      );
      await tester.pumpAndSettle();

      // The pushed game is still open -- nothing has popped it -- and the
      // start has already completed.
      expect(find.text('opened:thisOrThatSessionRouter:s1'), findsOneWidget);
      expect(completed, isTrue);

      // Back home, so nothing is left open.
      GoRouter.of(
        tester.element(find.text('opened:thisOrThatSessionRouter:s1')),
      ).pop();
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });
}
