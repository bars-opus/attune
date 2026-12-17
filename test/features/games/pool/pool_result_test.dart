import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_result_screen.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_placement.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/game_test_support.dart';
import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// The result: who won and how, in Spec §8.5's sentences, one word in
/// tiles, how many shots it took, the final table (no controls, no touch),
/// and Play again, which opens the server's new game in this screen's
/// place. An abandoned game says why it ended instead.
void main() {
  setUpAll(loadGameTestFonts);

  /// What is left on the table at the end: the 8 is gone, two stripes and
  /// the cue ball stay.
  const finalTable = [
    PoolBallAt(poolCue, 1500, -9000),
    PoolBallAt(10, -4000, 6000),
    PoolBallAt(13, 3000, 12000),
  ];

  late FakePoolReferee referee;
  String? partnerName = 'Ama';

  PoolFakeGame over({
    required String reason,
    required String? winner,
    int shots = 23,
  }) => PoolFakeGame(
    sessionId: 's1',
    status: 'completed',
    phase: 'groups',
    solidsId: poolMe,
    ballInHand: false,
    balls: finalTable,
    shotNo: shots,
    resultReason: reason,
    winnerId: winner,
  );

  PoolFakeGame ended({required String why, int shots = 9}) => PoolFakeGame(
    sessionId: 's1',
    status: 'abandoned',
    abandonReason: why,
    phase: 'open',
    ballInHand: false,
    balls: finalTable,
    shotNo: shots,
  );

  setUp(() {
    referee = FakePoolReferee();
    partnerName = 'Ama';
  });

  String stepLine(PoolStepKind kind, String sessionId) =>
      'step ${kind.name} $sessionId';

  Widget step(PoolReading reading) {
    final kind = poolStepFor(reading);
    if (kind == PoolStepKind.result || kind == PoolStepKind.ended) {
      return PoolResultScreen(reading: reading, partnerName: partnerName);
    }
    return Scaffold(
      body: Center(child: Text(stepLine(kind, reading.session!.sessionId))),
    );
  }

  Future<void> pump(
    WidgetTester tester,
    PoolFakeGame game, {
    Size size = phone,
  }) async {
    referee.games[game.sessionId] = game;
    await pumpPoolStep(
      tester,
      referee: referee,
      step: step,
      size: size,
      partnerName: partnerName,
    );
  }

  GameCompleteScreen complete(WidgetTester tester) =>
      tester.widget<GameCompleteScreen>(find.byType(GameCompleteScreen));
  // Spaces only: the screen holds the last two words together.
  String spaced(String text) => text.replaceAll('\u00A0', ' ');
  String headline(WidgetTester tester) => spaced(complete(tester).headline);
  Finder playAgainButton() =>
      find.widgetWithText(GamePrimaryButton, GameStrings.playAgain);

  group('who won, and how', () {
    const decided = [
      'eight_ball',
      'eight_early',
      'eight_wrong_pocket',
      'eight_foul',
      'resignation',
    ];
    for (final reason in decided) {
      for (final won in [true, false]) {
        testWidgets('$reason, ${won ? 'won' : 'lost'}', (tester) async {
          await pump(
            tester,
            over(reason: reason, winner: won ? poolMe : poolPartner),
          );
          expect(
            headline(tester),
            PoolStrings.resultSaid(en, reason, won: won, name: 'Ama'),
          );
          expect(complete(tester).word, PoolStrings.resultWord(en, reason));
          // Its last two words held together: never one alone on a line.
          expect(complete(tester).headline, contains('\u00A0'));
          expect(complete(tester).names, isEmpty);
          expect(complete(tester).sessionId, 's1');
          expect(find.text(PoolStrings.shotsPlayed(en, 23)), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('with the name still unknown, the partner is "your '
        'partner"', (tester) async {
      partnerName = null;
      await pump(tester, over(reason: 'resignation', winner: poolMe));
      expect(
        headline(tester),
        PoolStrings.resultSaid(en, 'resignation', won: true, name: null),
      );
    });
  });

  testWidgets('a draw by the shot limit has no winner', (tester) async {
    await pump(tester, over(reason: 'shot_limit', winner: null, shots: 200));
    expect(
      headline(tester),
      PoolStrings.resultSaid(en, 'shot_limit', won: false, name: 'Ama'),
    );
    expect(complete(tester).word, PoolStrings.resultWord(en, 'shot_limit'));
    expect(find.text(PoolStrings.shotsPlayed(en, 200)), findsOneWidget);
  });

  group('an abandoned game says why', () {
    testWidgets('nobody shot for 14 days', (tester) async {
      await pump(tester, ended(why: 'inactivity'));
      expect(headline(tester), spaced(PoolStrings.endedTitle(en)));
      expect(
        find.text(PoolStrings.endedBody(en, 9, 'Ama', lapsed: true)),
        findsOneWidget,
      );
      expect(complete(tester).word, PoolStrings.resultWord(en, null));
      // Never reported as a seen result: it has none.
      expect(complete(tester).sessionId, isNull);
    });

    testWidgets('ended by a partner', (tester) async {
      await pump(tester, ended(why: 'user_initiated'));
      expect(headline(tester), spaced(PoolStrings.endedTitle(en)));
      expect(find.text(PoolStrings.endedBody(en, 9, 'Ama')), findsOneWidget);
      expect(
        find.text(PoolStrings.endedBody(en, 9, 'Ama', lapsed: true)),
        findsNothing,
      );
    });

    testWidgets('the couple paused (the server writes user_initiated too)', (
      tester,
    ) async {
      // abandon_session_games_on_relationship_change ends it with the same
      // reason as a partner ending it: nothing tells the two apart, so the
      // line names neither and says only that it ended with no winner.
      await pump(tester, ended(why: 'user_initiated', shots: 1));
      expect(headline(tester), spaced(PoolStrings.endedTitle(en)));
      expect(find.text(PoolStrings.endedBody(en, 1, 'Ama')), findsOneWidget);
      expect(find.text(PoolStrings.shotsPlayed(en, 1)), findsNothing);
    });
  });

  testWidgets('the final table is shown, with no controls and excluded from '
      'taps', (tester) async {
    await pump(tester, over(reason: 'eight_ball', winner: poolMe));
    final table = find.byType(PoolTableView);
    expect(table, findsOneWidget);
    final view = tester.widget<PoolTableView>(table);
    expect(view.overlay, isNull);
    expect(view.onPocketTap, isNull);
    expect(view.controller.views.map((v) => v.id), [poolCue, 10, 13]);
    expect(find.byType(PoolAimOverlay), findsNothing);
    expect(find.byType(PoolCueStrip), findsNothing);
    expect(find.byType(PoolPlacement), findsNothing);
    expect(
      find.ancestor(of: table, matching: find.byType(IgnorePointer)),
      findsWidgets,
    );
    expect(
      find.ancestor(of: table, matching: find.byType(ExcludeSemantics)),
      findsWidgets,
    );
    // The shots line is over the table.
    expect(
      tester.getRect(find.text(PoolStrings.shotsPlayed(en, 23))).bottom,
      lessThanOrEqualTo(tester.getRect(table).top),
    );
    final calls = referee.log.length;
    await tester.ensureVisible(table);
    await tester.pumpAndSettle();
    await tester.tap(table, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(referee.log.length, calls);
    expect(find.byType(PoolResultScreen), findsOneWidget);
  });

  group('Play again', () {
    testWidgets('Play again creates one game and opens it; a second tap does '
        'nothing', (tester) async {
      await pump(tester, over(reason: 'eight_ball', winner: poolMe));
      final creating = Completer<void>();
      referee.hold(creating);
      await tester.ensureVisible(playAgainButton());
      await tester.pumpAndSettle();
      await tester.tap(playAgainButton());
      await tester.pump();
      expect(referee.count('createSession'), 1);
      expect(complete(tester).busy, isTrue);
      complete(tester).onPlayAgain!();
      await tester.pump();
      expect(referee.count('createSession'), 1);
      creating.complete();
      await tester.pumpAndSettle();
      expect(referee.count('createSession'), 1);
      expect(find.byType(PoolResultScreen), findsNothing);
      final line = find.text(stepLine(PoolStepKind.invitationSent, 's2'));
      expect(line, findsOneWidget);
      final state = GoRouterState.of(tester.element(line));
      expect(state.uri.queryParameters['session'], 's2');
      expect(state.pathParameters['relationshipId'], poolRelationship);
      // Replaced, not pushed: there is nothing under it.
      expect(GoRouter.of(tester.element(line)).canPop(), isFalse);
    });

    testWidgets('an abandoned game offers Play again too', (tester) async {
      await pump(tester, ended(why: 'inactivity'));
      await tester.ensureVisible(playAgainButton());
      await tester.pumpAndSettle();
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(referee.count('createSession'), 1);
      expect(
        find.text(stepLine(PoolStepKind.invitationSent, 's2')),
        findsOneWidget,
      );
    });

    testWidgets('a failed Play again says so and can be tried again', (
      tester,
    ) async {
      await pump(tester, over(reason: 'eight_ball', winner: poolMe));
      referee.otherGamesThisHour = 5;
      await tester.ensureVisible(playAgainButton());
      await tester.pumpAndSettle();
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(find.byType(PoolResultScreen), findsOneWidget);
      expect(
        find.widgetWithText(GameFailureLine, PoolStrings.tooManyGames(en)),
        findsOneWidget,
      );
      expect(complete(tester).busy, isFalse);
      referee.otherGamesThisHour = 0;
      await tester.ensureVisible(playAgainButton());
      await tester.pumpAndSettle();
      await tester.tap(playAgainButton());
      await tester.pumpAndSettle();
      expect(referee.count('createSession'), 2);
      expect(
        find.text(stepLine(PoolStepKind.invitationSent, 's2')),
        findsOneWidget,
      );
    });
  });

  for (final game in [
    ('a win', () => over(reason: 'eight_wrong_pocket', winner: poolPartner)),
    ('an ended game', () => ended(why: 'inactivity')),
  ]) {
    testWidgets('the screen fits 320×568: ${game.$1}', (tester) async {
      await pump(tester, game.$2(), size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      expect(find.byType(PoolTableView), findsOneWidget);
      await tester.ensureVisible(playAgainButton());
      await tester.pumpAndSettle();
      final button = tester.getRect(playAgainButton());
      expect(button.bottom, lessThanOrEqualTo(568));
      expect(button.width, lessThanOrEqualTo(320));
      expect(button.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  }
}
