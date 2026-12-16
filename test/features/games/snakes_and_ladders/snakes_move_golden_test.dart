import 'dart:io';

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_move.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_move_player.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';

/// The die in each look, and a move caught half-way along a walk, up a
/// ladder and down a snake, on the play screen's frame.
///
/// For looking at: open the PNGs when they are regenerated. What a machine
/// can check -- the looks, the times, where the token is -- is checked by
/// snakes_die_test.dart and snakes_move_player_test.dart.

const _v1 = SnakesBoard(ladders: snakesV1Ladders, snakes: snakesV1Snakes);

const _theme = GameTheme(primary: GameColors.snakesAndLadders);

/// The game's own times, with no lead.
const _times = SnakesMoveTimes(
  lead: Duration.zero,
  step: GameMotion.press,
  pause: SnakesTiming.featurePause,
  climb: GameMotion.burst,
);

const _ms = Duration(milliseconds: 1);

Widget _frame(Widget child) => GameScaffold(
  theme: _theme,
  title: 'Snakes and Ladders',
  body: Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Align(alignment: Alignment.topCenter, child: child),
  ),
);

class _Mover extends StatefulWidget {
  const _Mover({super.key, required this.mine, required this.theirs});

  final int mine;
  final int theirs;

  @override
  State<_Mover> createState() => _MoverState();
}

class _MoverState extends State<_Mover> with SingleTickerProviderStateMixin {
  late final SnakesMovePlayer player = SnakesMovePlayer(
    vsync: this,
    fire: (GameEvent _) {},
  );

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SnakesTileBoard(
    board: _v1,
    mine: widget.mine,
    theirs: widget.theirs,
    moving: player,
  );
}

void main() {
  setUpAll(loadGameTestFonts);

  final comparedHere = Platform.isMacOS;

  Future<void> die(
    WidgetTester tester,
    SnakesDieTile tile,
    String name, {
    bool reduceMotion = false,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        _frame(Padding(padding: const EdgeInsets.only(top: 120), child: tile)),
        prefs: await testPrefs(),
        reduceMotion: reduceMotion,
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.phone.png'),
    );
  }

  testWidgets('the die, ready', (tester) async {
    await die(
      tester,
      SnakesDieTile(face: 5, look: SnakesDieLook.ready, onRoll: (_) {}),
      'die_ready',
    );
  }, skip: !comparedHere);

  testWidgets('the die rolling, under reduce motion', (tester) async {
    await die(
      tester,
      const SnakesDieTile(face: 5, look: SnakesDieLook.rolling),
      'die_rolling_still',
      reduceMotion: true,
    );
  }, skip: !comparedHere);

  testWidgets('the die resting, while a move plays', (tester) async {
    await die(
      tester,
      const SnakesDieTile(face: 5, look: SnakesDieLook.resting),
      'die_resting',
    );
  }, skip: !comparedHere);

  const sizes = {'phone': phone, 'small': Size(320, 568)};
  // (name, from, die, elapsed): half-way from 7 to 8 on the bottom row,
  // 12% up 28's ladder to 84 (below 47's snake head at about 30% and where
  // 56's and 87's snakes cross it at half-way),
  // half-way down 95's snake to 75 -- each where nothing else crosses the
  // token's way, so it reads as on its own.
  const moves = [
    ('move_walk', 7, 1, 45),
    ('move_climb', 26, 2, 2 * 90 + 200 + 50),
    ('move_slide', 92, 3, 3 * 90 + 200 + 210),
  ];

  for (final MapEntry(key: size, value: surface) in sizes.entries) {
    for (final (name, from, roll, ms) in moves) {
      testWidgets('$name on a $size', (tester) async {
        useSurface(tester, surface);
        final key = GlobalKey<_MoverState>();
        await tester.pumpWidget(
          gameHost(
            _frame(_Mover(key: key, mine: from, theirs: 51)),
            prefs: await testPrefs(),
          ),
        );
        final path = snakesMovePath(from: from, die: roll, board: _v1);
        key.currentState!.player.play(
          path,
          mine: true,
          times: _times,
          onDone: () => fail('the move ended before its picture'),
        );
        await tester.pump();
        await tester.pump(_ms * ms);
        expect(key.currentState!.player.playing, isTrue);
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name.$size.png'),
        );
      }, skip: !comparedHere);
    }
  }
}
