import 'dart:io';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_game_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_invitation_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Pool's session router, the real PoolGameScreen on the app's route
/// shape, over the fake referee, as chess_router_test.dart: which game,
/// the read again on opening (lesson 3), the step's screen, the live events
/// (ControlledLive, lesson 4), End game and Resign, and the route with no
/// session. Reads are counted as getState calls alone.
void main() {
  late FakePoolReferee referee;
  late ControlledLive live;

  setUp(() => live = ControlledLive());
  tearDown(() => live.close());

  int reads() => referee.count('getState');

  Future<void> open(
    WidgetTester tester,
    PoolFakeGame game, {
    String? sessionId = 's1',
  }) async {
    referee = FakePoolReferee(game: game);
    await pumpPoolRouter(
      tester,
      referee: referee,
      live: live,
      sessionId: sessionId,
    );
  }

  /// A game in play at [shotNo], my shot.
  PoolFakeGame inPlay({int shotNo = 4}) => PoolFakeGame(
    sessionId: 's1',
    phase: shotNo == 0 ? 'break' : 'open',
    ballInHand: shotNo == 0,
    shotNo: shotNo,
  );

  /// The gear's Support page, and its way out ([row]): the question asked.
  Future<void> askToLeave(WidgetTester tester, String row) async {
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  group('the step by status', () {
    testWidgets('an invitation', (tester) async {
      await open(tester, PoolFakeGame(sessionId: 's1', status: 'invited'));
      expect(find.byType(PoolInvitationScreen), findsOneWidget);
    });

    testWidgets('a game in play', (tester) async {
      await open(tester, inPlay());
      expect(find.byType(PoolPlayScreen), findsOneWidget);
    });

    testWidgets('a finished game', (tester) async {
      await open(
        tester,
        PoolFakeGame(
          sessionId: 's1',
          status: 'completed',
          shotNo: 9,
          winnerId: poolMe,
          resultReason: 'eight_ball',
        ),
      );
      expect(find.byType(PoolResultScreen), findsOneWidget);
    });

    testWidgets('a game ended before a shot says so', (tester) async {
      await open(
        tester,
        PoolFakeGame(
          sessionId: 's1',
          status: 'abandoned',
          abandonReason: 'user_initiated',
        ),
      );
      expect(find.text(PoolStrings.endedUnplayedTitle(en)), findsOneWidget);
    });

    testWidgets('no such game says so', (tester) async {
      await open(tester, inPlay(), sessionId: 'nope');
      expect(find.text(PoolStrings.notFoundTitle(en)), findsOneWidget);
    });
  });

  testWidgets('it reads again every time it opens (lesson 3)', (tester) async {
    await open(tester, inPlay());
    final first = reads();
    expect(first, greaterThanOrEqualTo(1));
    Navigator.of(tester.element(find.byType(PoolGameScreen))).pop();
    await tester.pumpAndSettle();
    await openPoolAgain(tester);
    expect(reads(), first + 1);
    expect(find.byType(PoolPlayScreen), findsOneWidget);
  });

  testWidgets('a live event reads again (lesson 4)', (tester) async {
    await open(tester, PoolFakeGame(sessionId: 's1', turnId: poolPartner));
    final before = reads();
    live.fire();
    await tester.pumpAndSettle();
    expect(reads(), before + 1);
  });

  group('leaving', () {
    testWidgets('before two shots the gear offers End game, asks, and ends '
        'it with no result', (tester) async {
      await open(tester, inPlay(shotNo: 1));
      await askToLeave(tester, PoolStrings.endGame(en));
      expect(find.text(PoolStrings.endGameTitle(en)), findsOneWidget);
      expect(find.text(PoolStrings.resign(en)), findsNothing);
      await answer(tester, PoolStrings.endGame(en));
      expect(referee.count('endSession'), 1);
      expect(referee.game.status, 'abandoned');
      expect(find.byType(PoolGameScreen), findsNothing);
      expect(find.text(poolRouterOpener), findsOneWidget);
    });

    testWidgets('from two shots the gear offers Resign, asks, and the '
        'partner has won', (tester) async {
      await open(tester, inPlay());
      await askToLeave(tester, PoolStrings.resign(en));
      expect(find.text(PoolStrings.resignTitle(en)), findsOneWidget);
      expect(find.text(PoolStrings.endGame(en)), findsNothing);
      await answer(tester, PoolStrings.resign(en));
      expect(referee.count('resign'), 1);
      expect(referee.game.winnerId, poolPartner);
      expect(find.byType(PoolResultScreen), findsOneWidget);
    });

    testWidgets('a leave that fails says so, reads nothing again (lesson 1) '
        'and can be asked again', (tester) async {
      await open(tester, inPlay());
      final before = reads();
      referee.failNext(const SocketException('offline'));
      await askToLeave(tester, PoolStrings.resign(en));
      await answer(tester, PoolStrings.resign(en));
      expect(find.text(PoolStrings.leaveFailed(en)), findsOneWidget);
      expect(reads(), before);
      expect(find.byType(PoolPlayScreen), findsOneWidget);
      await askToLeave(tester, PoolStrings.resign(en));
      await answer(tester, PoolStrings.resign(en));
      expect(find.byType(PoolResultScreen), findsOneWidget);
    });

    testWidgets('End game from a stale screen, refused as RESIGN_INSTEAD, '
        'reads again and offers Resign', (tester) async {
      await open(tester, inPlay(shotNo: 1));
      // The partner's phone took shot 2 meanwhile; no event reached here.
      referee.game.shotNo = 2;
      final before = reads();
      await askToLeave(tester, PoolStrings.endGame(en));
      await answer(tester, PoolStrings.endGame(en));
      expect(referee.game.status, 'active', reason: 'nothing was ended');
      expect(reads(), before + 1);
      expect(find.text(PoolStrings.leaveFailed(en)), findsNothing);
      expect(find.byType(PoolPlayScreen), findsOneWidget);
      await askToLeave(tester, PoolStrings.resign(en));
      expect(find.text(PoolStrings.resignTitle(en)), findsOneWidget);
    });
  });

  testWidgets('a push tap on poolGame with a session opens that game', (
    tester,
  ) async {
    await open(tester, inPlay());
    referee.games['s2'] = PoolFakeGame(
      sessionId: 's2',
      status: 'completed',
      shotNo: 9,
      winnerId: poolPartner,
      resultReason: 'eight_ball',
    );
    GoRouter.of(tester.element(find.byType(PoolGameScreen))).pushNamed(
      'poolGame',
      pathParameters: {'relationshipId': poolRelationship},
      queryParameters: {'session': 's2'},
    );
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(PoolResultScreen), findsOneWidget);
  });

  group('opened with no session', () {
    testWidgets('the couple\'s open game is shown; nothing is created', (
      tester,
    ) async {
      await open(tester, inPlay(), sessionId: null);
      expect(find.byType(PoolPlayScreen), findsOneWidget);
      expect(referee.count('getActiveSession'), 1);
      expect(referee.count('createSession'), 0);
    });

    testWidgets('nothing open: the landing page in its place', (tester) async {
      await open(
        tester,
        PoolFakeGame(sessionId: 's1', status: 'abandoned'),
        sessionId: null,
      );
      expect(find.text(poolLandingStandIn), findsOneWidget);
      expect(referee.count('createSession'), 0);
    });
  });
}
