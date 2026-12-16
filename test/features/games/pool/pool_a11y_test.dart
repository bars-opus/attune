import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_step_controls.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Spec §10: the table as one spoken node, a whole shot by taps alone, the
/// result of every shot said once, foul lines as live regions, called
/// pockets by name, 48 dp labelled targets on every screen, the step
/// controls with a screen reader on, Reduce Motion, and nothing told by
/// colour alone.
void main() {
  setUpAll(loadGameTestFonts);

  final screens = poolScreens();
  const stepOn = {'games.pool.step_controls': true};

  Future<FakePoolReferee> open(
    WidgetTester tester,
    PoolFakeGame game, {
    Map<String, Object> stored = stepOn,
    bool accessibleNavigation = false,
    bool reduceMotion = true,
    void Function(FakePoolReferee referee)? arrange,
  }) => pumpPoolScreen(
    tester,
    (game: () => game, stored: stored, arrange: arrange, then: null),
    accessibleNavigation: accessibleNavigation,
    reduceMotion: reduceMotion,
  );

  /// A shot taken: the play screen under the real gate with the engine on
  /// the test's isolate ([poolSimulateHere]); the router's own runs on
  /// another isolate, which fake time cannot await.
  Future<FakePoolReferee> openToShoot(
    WidgetTester tester,
    PoolFakeGame game, {
    void Function(FakePoolReferee referee)? arrange,
  }) async {
    final referee = FakePoolReferee(game: game);
    arrange?.call(referee);
    await pumpPoolStep(
      tester,
      referee: referee,
      step: poolPlayStep,
      stored: stepOn,
    );
    return referee;
  }

  List<String> listenToAnnouncements(WidgetTester tester) {
    final said = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data'] as Map<Object?, Object?>)['message'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<dynamic>(
        SystemChannels.accessibility,
        null,
      ),
    );
    return said;
  }

  Future<void> tapLabel(WidgetTester tester, String label) async {
    final found = find.bySemanticsLabel(label);
    await tester.ensureVisible(found.first);
    await tester.pumpAndSettle();
    await tester.tap(found.first);
    await tester.pumpAndSettle();
  }

  String? line(WidgetTester tester) {
    final found = find.byKey(PoolPlayScreen.lineKey).evaluate();
    return found.isEmpty ? null : (found.single.widget as Text).data;
  }

  testWidgets('the table is one node that says whose shot it is, my group '
      'in words, and the balls left', (tester) async {
    final semantics = tester.ensureSemantics();
    final referee = await open(tester, poolGroupsGame(), stored: const {});
    final node = tester.getSemantics(find.byKey(PoolPlayScreen.tableKey));
    final session = PoolSession.fromJson(
      referee.game.stateJson(pair: referee.relationships[poolRelationship]!),
    );
    expect(node.label, PoolStrings.tableSaid(en, session, poolMe, name: 'Ama'));
    expect(node.label, contains('solids'));
    expect(node.label, contains('1 and 3'));
    // One node: nothing inside the table is a node of its own.
    var children = 0;
    node.visitChildren((_) {
      children++;
      return true;
    });
    expect(children, 0);
    semantics.dispose();
  });

  testWidgets('a whole shot can be taken with taps alone', (tester) async {
    final semantics = tester.ensureSemantics();
    final referee = await openToShoot(tester, poolGroupsGame());
    expect(find.byType(PoolStepControls), findsOneWidget);
    expect(find.byType(PoolCueStrip), findsNothing);
    await tapLabel(tester, PoolStrings.aimAt(en));
    await tapLabel(tester, PoolStrings.aimAtBall(en, 3));
    await tapLabel(tester, PoolStrings.aimAtPocket(en, 4));
    expect(line(tester), isNot(PoolStrings.inTheWay(en, 1)));
    await tapLabel(tester, PoolStrings.stepPower(en, 2));
    await tapLabel(tester, PoolStrings.powerNames(en)[2]);
    await tapLabel(tester, PoolStrings.shoot(en));
    expect(referee.count('sendShot'), 1);
    final sent = referee.sent.single.input;
    expect(sent.power, 475);
    expect(sent.aimX, lessThan(0), reason: 'towards the top left');
    expect(sent.aimY, greaterThan(0));
    semantics.dispose();
  });

  testWidgets('a blocked line says which ball is in the way', (tester) async {
    final semantics = tester.ensureSemantics();
    // The 9 sits between the cue ball and the 10's way to the top left.
    final referee = await open(
      tester,
      PoolFakeGame(
        sessionId: 's1',
        phase: 'open',
        ballInHand: false,
        balls: const [
          PoolBallAt(poolCue, 0, -12000),
          PoolBallAt(9, 0, -4000),
          PoolBallAt(10, 0, 4000),
        ],
        shotNo: 3,
      ),
    );
    await tapLabel(tester, PoolStrings.aimAt(en));
    await tapLabel(tester, PoolStrings.aimAtBall(en, 10));
    await tapLabel(tester, PoolStrings.aimAtPocket(en, 5));
    expect(line(tester), PoolStrings.inTheWay(en, 9));
    expect(referee.count('sendShot'), 0);
    semantics.dispose();
  });

  testWidgets('the result of every shot is announced once: each replayed '
      'one, and mine', (tester) async {
    final said = listenToAnnouncements(tester);
    final referee = await openToShoot(
      tester,
      poolGroupsGame(turn: poolPartner),
      arrange:
          (referee) => referee.partnerShoots(
            poolGentle,
            verdict: const PoolVerdict(firstContact: 10),
          ),
    );
    await tester.pumpAndSettle();
    final replayed =
        tester.widget<Text>(find.byKey(PoolPlayScreen.saidKey)).data!;
    expect(said.where((s) => s.startsWith(replayed)), hasLength(1));

    // My shot, by taps: its sentence is said once when it has stopped.
    said.clear();
    referee.verdicts.add(const PoolVerdict(firstContact: 1));
    await tapLabel(tester, PoolStrings.shoot(en));
    await tester.pumpAndSettle();
    expect(referee.count('sendShot'), 1);
    final mine = tester.widget<Text>(find.byKey(PoolPlayScreen.saidKey)).data!;
    expect(mine, startsWith('You'));
    expect(said.where((s) => s.startsWith(mine)), hasLength(1));
  });

  testWidgets('a foul line is a live region', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPoolScreen(tester, screens['play_foul']!);
    final foul = find.byKey(PoolPlayScreen.foulKey);
    expect(foul, findsOneWidget);
    expect(
      tester.getSemantics(foul).hasFlag(SemanticsFlag.isLiveRegion),
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets('calling a pocket by button says the pocket\'s name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(
      tester,
      poolOnEightGame(),
      stored: const {...stepOn, PoolPlayScreen.eightExplainedKey: true},
    );
    expect(line(tester), PoolStrings.callThePocket(en));
    await tapLabel(tester, PoolStrings.stepCall(en));
    await tapLabel(tester, PoolStrings.callPocketLabel(en, 4));
    expect(line(tester), PoolStrings.calledPocket(en, 4));
    expect(line(tester), contains(PoolStrings.pocketName(en, 4)));
    semantics.dispose();
  });

  testWidgets('with a screen reader on the step controls are there without '
      'the switch', (tester) async {
    await open(
      tester,
      poolGroupsGame(),
      stored: const {},
      accessibleNavigation: true,
    );
    expect(find.byType(PoolStepControls), findsOneWidget);
    expect(find.byType(PoolCueStrip), findsNothing);
  });

  testWidgets('without the switch or a screen reader it is the cue strip', (
    tester,
  ) async {
    await open(tester, poolGroupsGame(), stored: const {});
    expect(find.byType(PoolStepControls), findsNothing);
    expect(find.byType(PoolCueStrip), findsOneWidget);
  });

  testWidgets('ball in hand by taps: the head spot, and a spot the break '
      'does not allow says why', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, PoolFakeGame(sessionId: 's1'));
    await tapLabel(tester, PoolStrings.stepPlace(en));
    await tapLabel(tester, PoolStrings.placeFootSpot(en));
    expect(line(tester), isNot(PoolStrings.placeForBreak(en)));
    expect(line(tester), isNotNull);
    await tapLabel(tester, PoolStrings.stepPlace(en));
    await tapLabel(tester, PoolStrings.placeHeadSpot(en));
    expect(line(tester), PoolStrings.placeForBreak(en));
    semantics.dispose();
  });

  testWidgets('under Reduce Motion a shot shows its end at once, the '
      'pockets do not pulse, and there is no entrance', (tester) async {
    // A replayed shot of my partner's, under Reduce Motion: its end is on
    // the table within the 200 ms fade, its sentence under it.
    final referee = FakePoolReferee(game: poolGroupsGame(turn: poolPartner));
    referee.partnerShoots(
      poolGentle,
      verdict: const PoolVerdict(firstContact: 10),
    );
    final live = ControlledLive();
    addTearDown(live.close);
    final start = tester.binding.clock.now();
    await pumpPoolRouter(
      tester,
      referee: referee,
      live: live,
      fromAPage: false,
    );
    final table =
        tester.widget<PoolTableView>(find.byType(PoolTableView)).controller;
    expect(table.playing, isFalse);
    expect(find.byKey(PoolPlayScreen.saidKey), findsOneWidget);
    expect(
      tester.binding.clock.now().difference(start),
      lessThan(const Duration(seconds: 1)),
    );
    expect(find.byKey(PoolTableView.entranceKey), findsNothing);

    // On the 8, the pockets to call: a steady ring, nothing running.
    await pumpPoolScreen(tester, screens['play_on_eight']!);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('nothing is told by colour alone: the groups are words, the '
      'called pocket is said', (tester) async {
    await pumpPoolScreen(tester, screens['play_my_shot']!);
    expect(find.text(PoolStrings.groupTitle(en, PoolGroup.solids)), findsOneWidget);
    expect(
      find.text(PoolStrings.groupTitle(en, PoolGroup.stripes)),
      findsOneWidget,
    );
    await pumpPoolScreen(tester, screens['play_on_eight_called']!);
    expect(line(tester), PoolStrings.calledPocket(en, 4));
  });

  group('the platform\'s guidelines, on every screen', () {
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name: every tappable thing is at least 48x48 and has a '
          'label', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpPoolScreen(tester, screen);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  });

  test('the five powers are the plan\'s', () {
    expect(PoolStepControls.powers, [150, 300, 475, 700, 1000]);
    expect(PoolStrings.powerNames(en), hasLength(5));
  });

  testWidgets('every step control is a button at least 48 high', (
    tester,
  ) async {
    await pumpPoolScreen(tester, screens['play_step_controls']!);
    final buttons = find.descendant(
      of: find.byType(PoolStepControls),
      matching: find.byWidgetPredicate(
        (w) => w is GameSecondaryButton || w is GamePrimaryButton,
      ),
    );
    expect(buttons, findsWidgets);
    for (final e in buttons.evaluate()) {
      expect(
        tester.getSize(find.byWidget(e.widget)).height,
        greaterThanOrEqualTo(48),
      );
    }
  });
}
