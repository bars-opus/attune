// Pictures of the table and the balls, for looking at (Spec §2, §9).
//
//   flutter test --update-goldens test/features/games/pool/pool_painters_golden_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_ball_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_viewport.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

Float64List _identity() => Float64List.fromList([1, 0, 0, 0, 1, 0, 0, 0, 1]);

/// The balls at rest, for the goldens only (the table view draws them in
/// Task 10).
class _Balls extends CustomPainter {
  _Balls(this.viewport, this.balls);

  final PoolViewport viewport;
  final List<PoolBallAt> balls;

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in balls) {
      paintPoolBall(
        canvas,
        viewport.toScreen(b.x / poolUnitsPerMetre, b.y / poolUnitsPerMetre),
        viewport.ballRadius,
        b.id,
        turn: _identity(),
      );
    }
  }

  @override
  bool shouldRepaint(_Balls old) => false;
}

/// Sixteen balls at radius 40, each turned a little differently so the
/// band and the number are seen from several sides.
class _Sheet extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = PoolLook.cloth);
    for (var id = 0; id < 16; id++) {
      final col = id % 4, row = id ~/ 4;
      final centre = Offset(60 + col * 100.0, 60 + row * 100.0);
      // Roll each ball by a different amount and way.
      final angle = id * 0.4;
      final d = (id % 5) * 0.012;
      final turn = poolRolled(
        _identity(),
        d * math.cos(angle),
        d * math.sin(angle),
      );
      paintPoolBall(canvas, centre, 40, id, turn: turn);
    }
  }

  @override
  bool shouldRepaint(_Sheet old) => false;
}

Widget _table({
  required Size size,
  List<PoolBallAt> balls = const [],
  bool headLit = false,
  int? called,
  double pulse = 0,
}) {
  final v = PoolViewport(size, PoolTable.sevenFoot);
  return ColoredBox(
    color: GameTheme.ground,
    child: Center(
      child: SizedBox.fromSize(
        size: size,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: PoolTablePainter(
              v,
              headLit: headLit,
              calledPocket: called,
              pulse: pulse,
            ),
            foregroundPainter: _Balls(v, balls),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(loadGameTestFonts);
  const size = Size(390, 523);

  testWidgets('the empty table', (tester) async {
    useSurface(tester, size);
    await tester.pumpWidget(_table(size: size));
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/table_empty.png'),
    );
  }, skip: !Platform.isMacOS);

  testWidgets('the rack', (tester) async {
    useSurface(tester, size);
    final balls = [
      const PoolBallAt(poolCue, 0, -14000),
      ...PoolTable.sevenFoot.rack(),
    ];
    await tester.pumpWidget(_table(size: size, balls: balls));
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/table_rack.png'),
    );
  }, skip: !Platform.isMacOS);

  testWidgets(
    'the table with the head area lit and a called pocket',
    (tester) async {
      useSurface(tester, size);
      await tester.pumpWidget(
        _table(
          size: size,
          balls: const [
            PoolBallAt(poolCue, 2000, -15000),
            PoolBallAt(8, -3000, 12000),
          ],
          headLit: true,
          called: 4,
          pulse: 1,
        ),
      );
      await expectLater(
        find.byType(ColoredBox).first,
        matchesGoldenFile('goldens/table_head_called.png'),
      );
    },
    skip: !Platform.isMacOS,
  );

  testWidgets('every ball, large', (tester) async {
    const sheet = Size(420, 420);
    useSurface(tester, sheet);
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(
          child: SizedBox.fromSize(
            size: sheet,
            child: CustomPaint(painter: _Sheet()),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/balls.png'),
    );
    // Also to build/pool/, beside the film strips.
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      _Sheet().paint(Canvas(rec), sheet);
      final image = await rec.endRecording().toImage(
        sheet.width.toInt(),
        sheet.height.toInt(),
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/pool/balls.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(data!.buffer.asUint8List());
      expect(file.lengthSync(), greaterThan(2048));
    });
  }, skip: !Platform.isMacOS);
}
