import 'package:attune/features/games/platform/legacy/legacy_game_opener.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// A page that opens Paint Ball through the app's own opener, the way the
/// hub and a landing page do, and keeps each attempt's future. Paint Ball
/// stands for a game the shell has not redrawn: this programme never ports
/// it, and it keeps its LegacyGameController.
class _OpenerPage extends ConsumerWidget {
  const _OpenerPage(this.attempts);

  final List<Future<void>> attempts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed:
              () => attempts.add(
                ref.read(legacyGameOpenerProvider)(context, 'paint_ball'),
              ),
          child: const Text('open'),
        ),
      ),
    );
  }
}

void main() {
  late List<Future<void>> attempts;
  late int relationshipReads;

  /// How many relationship reads fail before one answers.
  late int relationshipFailures;

  /// What a read that does not fail answers.
  late String? relationshipId;

  setUp(() {
    attempts = [];
    relationshipReads = 0;
    relationshipFailures = 0;
    relationshipId = 'rel-1';
  });

  Future<void> pumpOpener(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: _OpenerPage(attempts),
        prefs: await testPrefs(),
        overrides: [
          currentRelationshipIdProvider.overrideWith((ref) async {
            relationshipReads++;
            if (relationshipReads <= relationshipFailures) {
              throw Exception('offline');
            }
            return relationshipId;
          }),
        ],
        routes: [
          // Where the chat's routing sends Paint Ball: its lobby, for the
          // couple's relationship.
          GoRoute(
            path: '/stand-in/paint-ball/:relationshipId',
            name: 'paintBallLobby',
            builder:
                (context, state) => Scaffold(
                  appBar: AppBar(),
                  body: Text(
                    'opened:paintBallLobby:'
                    '${state.pathParameters['relationshipId']}',
                  ),
                ),
          ),
        ],
      ),
    );
  }

  /// Taps open, and lets the attempt finish and its message or push land.
  /// The attempt is [attempts]' last.
  Future<void> open(WidgetTester tester) async {
    final before = attempts.length;
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(attempts, hasLength(before + 1));
  }

  testWidgets('a relationship read that works opens the game', (tester) async {
    // The control for the tests below.
    await pumpOpener(tester);

    await open(tester);

    await expectLater(attempts.last, completes);
    expect(find.text('opened:paintBallLobby:rel-1'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failed relationship read says the game could not start, '
      'and opens nothing', (tester) async {
    relationshipFailures = 1;
    await pumpOpener(tester);

    await open(tester);

    await expectLater(attempts.last, completes, reason: 'nothing escapes');
    expect(tester.takeException(), isNull);
    expect(find.text('The game could not start. Try again.'), findsOneWidget);
    // The control is the test above, where the same tap opens the game.
    expect(find.textContaining('opened:'), findsNothing);
  });

  testWidgets('the next attempt reads the relationship again, and opens the '
      'game', (tester) async {
    // A provider that kept its error would fail every attempt from here on,
    // for the rest of the app run.
    relationshipFailures = 1;
    await pumpOpener(tester);
    await open(tester);
    expect(find.text('The game could not start. Try again.'), findsOneWidget);
    expect(find.textContaining('opened:'), findsNothing);

    await open(tester);

    await expectLater(attempts.last, completes);
    expect(relationshipReads, 2);
    expect(find.text('opened:paintBallLobby:rel-1'), findsOneWidget);
  });

  testWidgets('no active relationship says so, and opens nothing', (
    tester,
  ) async {
    relationshipId = null;
    await pumpOpener(tester);

    await open(tester);

    await expectLater(attempts.last, completes);
    expect(
      find.text('This game unlocks when a relationship is active.'),
      findsOneWidget,
    );
    // The control is the first test, where a relationship opens the game.
    expect(find.textContaining('opened:'), findsNothing);
  });
}
