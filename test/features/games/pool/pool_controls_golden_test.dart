// Pictures of the controls, for looking at (Spec §8.2).
//
//   flutter test --update-goldens test/features/games/pool/pool_controls_golden_test.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_ball_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_spin_picker.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'pool_controls_test.dart' show words;

const _balls = [
  PoolBallAt(poolCue, 2000, -12000),
  PoolBallAt(3, -4000, 8000),
  PoolBallAt(12, 5000, 4000),
  PoolBallAt(8, 0, 12000),
];

class _Balls extends CustomPainter {
  _Balls(this.v);

  final PoolViewport v;

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in _balls) {
      paintPoolBall(
        canvas,
        v.toScreenU(b.x, b.y),
        v.ballRadius,
        b.id,
        turn: Float64List.fromList(const [1, 0, 0, 0, 1, 0, 0, 0, 1]),
      );
    }
  }

  @override
  bool shouldRepaint(_Balls old) => false;
}

Widget _aimed(
  Size size, {
  required int ball,
  required int pocket,
  String? problem,
}) {
  final v = PoolViewport(size, PoolTable.sevenFoot);
  final aim = poolAimAt(
    _balls,
    ball,
    pocket,
    PoolTable.sevenFoot,
    from: const PoolAim(),
  )!.withPull(0.35, 1);
  final preview = poolPreview(
    balls: _balls,
    input: aim.toInput(needsPlace: false, needsCall: false)!,
  );
  return ColoredBox(
    color: GameTheme.ground,
    child: SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          CustomPaint(
            size: size,
            painter: PoolTablePainter(v),
            foregroundPainter: _Balls(v),
          ),
          PoolAimOverlay(
            viewport: v,
            cue: (
              _balls.first.x / poolUnitsPerMetre,
              _balls.first.y / poolUnitsPerMetre,
            ),
            aim: aim,
            preview: preview,
            lines: true,
            problem: problem,
          ),
        ],
      ),
    ),
  );
}

Widget _band(double width) => ColoredBox(
  color: GameTheme.ground,
  child: Align(
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: PoolCueStrip(
          words: words,
          spinA: -200,
          spinB: 300,
          onPull: (_) {},
          onRelease: () {},
          onCancel: () {},
          onRuler: (_) {},
          onSpinTap: () {},
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadGameTestFonts);
  const size = Size(390, 523);

  testWidgets('aim with a legal ball', (tester) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameHost(_aimed(size, ball: 12, pocket: 5), prefs: await testPrefs()),
    );
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/aim_legal.png'),
    );
  }, skip: !Platform.isMacOS);

  testWidgets('aim with a crossed ghost', (tester) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameHost(
        _aimed(size, ball: 3, pocket: 4, problem: PoolRefusal.notMyGroup.name),
        prefs: await testPrefs(),
      ),
    );
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/aim_crossed.png'),
    );
  }, skip: !Platform.isMacOS);

  for (final width in [320.0, 390.0]) {
    testWidgets('the band at ${width.toInt()} wide', (tester) async {
      useSurface(tester, Size(width, 120));
      await tester.pumpWidget(gameHost(_band(width), prefs: await testPrefs()));
      await expectLater(
        find.byType(ColoredBox).first,
        matchesGoldenFile('goldens/band_${width.toInt()}.png'),
      );
    }, skip: !Platform.isMacOS);
  }

  testWidgets('the spin picker', (tester) async {
    useSurface(tester, const Size(320, 568));
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          backgroundColor: GameTheme.ground,
          body: Builder(
            builder:
                (context) => TextButton(
                  onPressed:
                      () => showPoolSpinPicker(
                        context,
                        a: 250,
                        b: -300,
                        words: words,
                      ),
                  child: const Text('open'),
                ),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/spin_picker.png'),
    );
  }, skip: !Platform.isMacOS);
}
