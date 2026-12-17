import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/state/pool_prefs.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_rules_sheet.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Teaching (Spec §8.5): Why? opens the rules at the foul's rule, the
/// first game's coach, the settings' two switches, and the first time on
/// the 8.
void main() {
  setUpAll(loadGameTestFonts);

  /// Groups at shot 4, solids mine, stripes Ama's, [turn]'s shot.
  PoolFakeGame groups({String turn = poolMe}) => PoolFakeGame(
    sessionId: 's1',
    phase: 'groups',
    solidsId: poolMe,
    ballInHand: false,
    balls: const [
      PoolBallAt(poolCue, 0, -12000),
      PoolBallAt(1, -8000, 6000),
      PoolBallAt(9, 0, 0),
      PoolBallAt(10, 6000, 8000),
      PoolBallAt(8, -6000, 9000),
    ],
    shotNo: 4,
    turnId: turn,
  );

  /// My solids are all gone: I am on the 8.
  PoolFakeGame onEight() => PoolFakeGame(
    sessionId: 's1',
    phase: 'groups',
    solidsId: poolMe,
    ballInHand: false,
    balls: const [
      PoolBallAt(poolCue, 0, -12000),
      PoolBallAt(9, 6000, 0),
      PoolBallAt(8, -6000, 9000),
    ],
    shotNo: 20,
  );

  /// The table open, the 8 straight up the aim line from the cue ball.
  PoolFakeGame eightAhead() => PoolFakeGame(
    sessionId: 's1',
    phase: 'open',
    ballInHand: false,
    balls: const [
      PoolBallAt(poolCue, 0, -12000),
      PoolBallAt(8, 0, 0),
      PoolBallAt(3, 8000, 8000),
    ],
    shotNo: 3,
  );

  const PoolShotInput gentle = PoolShotInput(
    place: null,
    aimX: 0,
    aimY: 1000,
    power: 300,
    spinA: 0,
    spinB: 0,
  );

  Future<FakePoolReferee> open(
    WidgetTester tester,
    PoolFakeGame game, {
    bool coachSeen = true,
    Map<String, Object> stored = const {},
    Size size = phone,
  }) async {
    final referee = FakePoolReferee(game: game);
    await pumpPoolStep(
      tester,
      referee: referee,
      size: size,
      stored: {GameCoachStore.key('pool'): coachSeen, ...stored},
      step: (reading) => poolPlayStep(reading),
    );
    return referee;
  }

  group('Why?', () {
    final fouls = <String, PoolVerdict>{
      'no_contact': const PoolVerdict(fouls: ['no_contact']),
      'wrong_ball_first': const PoolVerdict(
        fouls: ['wrong_ball_first'],
        firstContact: 1,
      ),
      'no_rail': const PoolVerdict(fouls: ['no_rail'], firstContact: 9),
      'scratch': const PoolVerdict(
        fouls: ['scratch'],
        firstContact: 9,
        pocketed: [(0, 5)],
      ),
      'soft_break': const PoolVerdict(fouls: ['soft_break'], firstContact: 9),
    };
    test('every foul code is covered', () {
      expect(fouls.keys, PoolStrings.foulCodes);
    });
    for (final MapEntry(key: code, value: verdict) in fouls.entries) {
      testWidgets('Why? after $code opens the sheet at its rule', (
        tester,
      ) async {
        final referee = FakePoolReferee(game: groups(turn: poolPartner));
        referee.partnerShoots(gentle, verdict: verdict);
        await pumpPoolStep(
          tester,
          referee: referee,
          step: (reading) => poolPlayStep(reading),
        );
        await tester.tap(find.text(PoolStrings.why(en)));
        await tester.pumpAndSettle();
        expect(find.byType(PoolRulesSheet), findsOneWidget);
        final id = PoolStrings.ruleFor(code);
        final entry = find.byKey(PoolRulesSheet.entryKey(id));
        expect(
          tester
              .widget<PoolRuleEntry>(
                find.descendant(
                  of: entry,
                  matching: find.byType(PoolRuleEntry),
                ),
              )
              .marked,
          isTrue,
        );
        final top = tester.getRect(entry).top;
        expect(top, greaterThanOrEqualTo(0));
        expect(top, lessThan(phone.height - 48));
      });
    }
  });

  group('the coach', () {
    final mine = [
      PoolStrings.coachTable(en, mine: true, name: 'Ama'),
      PoolStrings.coachAim(en),
      PoolStrings.coachPull(en),
      PoolStrings.coachSpin(en),
      PoolStrings.coachBalls(en),
    ];

    Future<void> walk(
      WidgetTester tester,
      List<String> said, {
      void Function(int step)? each,
    }) async {
      for (var i = 0; i < said.length; i++) {
        expect(find.text(said[i]), findsOneWidget, reason: 'step $i');
        each?.call(i);
        await tester.tap(
          find.bySemanticsLabel(
            i == said.length - 1 ? GameStrings.gotIt : GameStrings.next,
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(find.byType(GameCoachBubble), findsNothing);
    }

    testWidgets('it shows on a first game and not on the second', (
      tester,
    ) async {
      await open(tester, groups(), coachSeen: false);
      await walk(tester, mine);
      final prefs = poolHostContainer(tester).read(sharedPreferencesProvider);
      expect(prefs.getBool(GameCoachStore.key('pool')), isTrue);

      await open(tester, groups());
      expect(find.byType(PoolPlayScreen), findsOneWidget);
      expect(find.byType(GameCoachBubble), findsNothing);
    });

    testWidgets('it names whose shot it is', (tester) async {
      await open(tester, groups(turn: poolPartner), coachSeen: false);
      expect(
        find.text(PoolStrings.coachTable(en, mine: false, name: 'Ama')),
        findsOneWidget,
      );
    });

    testWidgets('it points at the table, the cue, the spin button and my '
        'balls', (tester) async {
      await open(tester, groups(), coachSeen: false);
      Rect ring() =>
          tester.getRect(find.byKey(const ValueKey('game-coach-ring')));
      final table = tester.getCenter(find.byType(PoolTableView));
      expect(ring().contains(table), isTrue);
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(ring().contains(table), isTrue);
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(
        ring().contains(tester.getCenter(find.byKey(PoolCueStrip.stripKey))),
        isTrue,
      );
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(
        ring().contains(tester.getCenter(find.byKey(PoolCueStrip.spinKey))),
        isTrue,
      );
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(
        ring().contains(tester.getCenter(find.byKey(PoolPlayScreen.statusKey))),
        isTrue,
      );
    });

    for (final size in [phone, const Size(320, 568)]) {
      testWidgets('it never covers the band at ${size.width.toInt()}', (
        tester,
      ) async {
        await open(tester, groups(), coachSeen: false, size: size);
        await walk(
          tester,
          mine,
          each: (step) {
            final bubble = tester.getRect(find.byType(GameCoachBubble));
            final band = tester.getRect(find.byKey(PoolCueStrip.stripKey));
            expect(bubble.overlaps(band), isFalse, reason: 'step $step');
          },
        );
      });
    }

    testWidgets('the band hides the coach while the cue is drawn', (
      tester,
    ) async {
      await open(tester, groups(), coachSeen: false);
      expect(find.byType(GameCoachBubble), findsOneWidget);
      final strip = find.byKey(PoolCueStrip.stripKey);
      final gesture = await tester.startGesture(
        tester.getCenter(strip) - Offset(tester.getSize(strip).width / 3, 0),
      );
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(12, 0));
        await tester.pump();
      }
      expect(find.byType(GameCoachBubble), findsNothing);
      // Slid back to the start: cancelled, and the coach is back.
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(-12, 0));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byType(GameCoachBubble), findsOneWidget);
    });

    testWidgets('the settings sheet can replay it', (tester) async {
      await open(tester, groups());
      expect(find.byType(GameCoachBubble), findsNothing);
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(GameStrings.support));
      await tester.pumpAndSettle();
      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(find.byType(GameSettingsSheet), findsNothing);
      await walk(tester, mine);
    });
  });

  group('the settings', () {
    testWidgets('both switches are in Pool\'s tab and kept for the phone', (
      tester,
    ) async {
      await open(tester, groups());
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(GameSettingsSheet),
          matching: find.text('Pool'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(PoolStrings.aimLine(en)), findsOneWidget);
      expect(find.text(PoolStrings.aimLineBody(en)), findsOneWidget);
      expect(find.text(PoolStrings.stepControls(en)), findsOneWidget);
      expect(find.text(PoolStrings.stepControlsBody(en)), findsOneWidget);
      final cards = find.byType(GameSwitchCard);
      expect(cards, findsNWidgets(2));
      GameSwitchCard card(int i) => tester.widget<GameSwitchCard>(cards.at(i));
      expect(card(0).title, PoolStrings.aimLine(en));
      expect(card(0).value, isTrue);
      expect(card(1).title, PoolStrings.stepControls(en));
      expect(card(1).value, isFalse);
      for (var i = 0; i < 2; i++) {
        await tester.tap(
          find.descendant(of: cards.at(i), matching: find.byType(Switch)),
        );
        await tester.pumpAndSettle();
      }
      expect(card(0).value, isFalse);
      expect(card(1).value, isTrue);

      final prefs = poolHostContainer(tester).read(sharedPreferencesProvider);
      final fresh = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(fresh.dispose);
      expect(fresh.read(poolAimLineProvider), isFalse);
      expect(fresh.read(poolStepControlsProvider), isTrue);
    });

    testWidgets('with the aim line off there are no paths, and the crossed '
        'ghost and its sentence stay', (tester) async {
      await open(tester, eightAhead(), stored: {'games.pool.aim_line': false});
      final overlay = tester.widget<PoolAimOverlay>(
        find.byType(PoolAimOverlay),
      );
      expect(overlay.lines, isFalse);
      expect(overlay.problem, isNotNull);
      expect(
        find.text(PoolStrings.refusalNamed(en, overlay.problem!)),
        findsOneWidget,
      );
    });
  });

  group('the first time on the 8', () {
    String? line(WidgetTester tester) {
      final found = find.byKey(PoolPlayScreen.lineKey).evaluate();
      return found.isEmpty ? null : (found.single.widget as Text).data;
    }

    testWidgets('the line explains calling a pocket, once per phone', (
      tester,
    ) async {
      await open(tester, onEight());
      expect(line(tester), PoolStrings.firstOnEight(en));
      // A pocket called: the explanation has done its work.
      tester.widget<PoolTableView>(find.byType(PoolTableView)).onPocketTap!(2);
      await tester.pumpAndSettle();
      expect(find.text(PoolStrings.firstOnEight(en)), findsNothing);
      final prefs = poolHostContainer(tester).read(sharedPreferencesProvider);
      expect(prefs.getBool(PoolPlayScreen.eightExplainedKey), isTrue);

      // The next time, on the same phone: the short line.
      await open(
        tester,
        onEight(),
        stored: {PoolPlayScreen.eightExplainedKey: true},
      );
      expect(find.text(PoolStrings.firstOnEight(en)), findsNothing);
      expect(line(tester), PoolStrings.callThePocket(en));
    });
  });
}
