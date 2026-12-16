import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_artwork.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _sentinel = Color(0xFF00FF00);
const _outer = Size(440, 560);
final _shot = GlobalKey();

/// The scene in a [box] at the middle of a 400 x 400 field of [_sentinel].
Future<void> _pump(
  WidgetTester tester,
  Size box, {
  required bool animate,
  bool reduceMotion = false,
  bool throughArtwork = false,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: _shot,
            child: SizedBox.fromSize(
              size: _outer,
              child: ColoredBox(
                color: _sentinel,
                child: Center(
                  child: SizedBox.fromSize(
                    size: box,
                    child:
                        throughArtwork
                            ? GameArtwork(definition: poolGame)
                            : Builder(
                              builder:
                                  (context) => poolArtwork(
                                    context,
                                    PoolLook.theme,
                                    animate: animate,
                                  ),
                            ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<ByteData> _pixels(WidgetTester tester) async {
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!;
  }))!;
}

bool _isSentinel(ByteData data, int x, int y) {
  final i = (y * _outer.width.toInt() + x) * 4;
  return data.getUint8(i) == 0x00 &&
      data.getUint8(i + 1) == 0xFF &&
      data.getUint8(i + 2) == 0x00;
}

/// A canvas that records which calls were made and draws nothing.
class _SpyCanvas implements Canvas {
  final calls = <Symbol>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName);
    return switch (invocation.memberName) {
      #getSaveCount => 1,
      #getTransform => Float64List.fromList([
        1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, //
      ]),
      _ => null,
    };
  }
}

void main() {
  for (final box in const [
    Size(360, 220),
    Size(220, 320),
    Size(120, 160),
    Size(400, 520),
    Size(56, 56),
  ]) {
    testWidgets('fills a ${box.width}x${box.height} box and nothing outside', (
      tester,
    ) async {
      await _pump(tester, box, animate: false);
      final data = await _pixels(tester);
      final rect = Rect.fromCenter(
        center: _outer.center(Offset.zero),
        width: box.width,
        height: box.height,
      );

      var outside = 0;
      var left = 1 << 30, right = -1, top = 1 << 30, bottom = -1;
      for (var y = 0; y < _outer.height; y++) {
        for (var x = 0; x < _outer.width; x++) {
          final inBox = rect.contains(Offset(x + 0.5, y + 0.5));
          if (_isSentinel(data, x, y)) continue;
          if (!inBox) {
            outside++;
            continue;
          }
          if (x < left) left = x;
          if (x > right) right = x;
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
      expect(outside, 0, reason: 'painted outside its box');
      // Something is drawn, across most of the box's shorter side.
      expect(right, greaterThan(left));
      final drawn = Size(
        (right - left + 1).toDouble(),
        (bottom - top + 1).toDouble(),
      );
      expect(drawn.shortestSide, greaterThan(box.shortestSide * 0.6));
    });
  }

  testWidgets('animate false schedules no frame', (tester) async {
    await _pump(tester, const Size(360, 220), animate: false);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byType(GameArtScene), findsOneWidget);
  });

  testWidgets('under Reduce Motion the hub artwork is still', (tester) async {
    await _pump(
      tester,
      const Size(360, 220),
      animate: true,
      reduceMotion: true,
      throughArtwork: true,
    );
    expect(find.byType(GameArtScene), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('moving: the still frame and half a period on differ', (
    tester,
  ) async {
    await _pump(tester, const Size(360, 220), animate: true);
    final still = await _pixels(tester);
    final scene = tester.widget<GameArtScene>(find.byType(GameArtScene));
    await tester.pump(scene.period ~/ 2);
    final half = await _pixels(tester);
    expect(
      still.buffer.asUint8List(),
      isNot(equals(half.buffer.asUint8List())),
    );
    // And it moves: frames keep coming.
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('paints no text', (tester) async {
    for (final box in const [Size(360, 220), Size(56, 56)]) {
      await _pump(tester, box, animate: false);
      final paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(GameArtScene),
          matching: find.byType(CustomPaint),
        ),
      );
      final spy = _SpyCanvas();
      paint.painter!.paint(spy, box);
      expect(spy.calls, isNot(contains(#drawParagraph)));
      // The control: the spy did see the scene being drawn.
      expect(spy.calls, contains(#drawPath));
    }
  });

  test('the definition draws the scene', () {
    expect(poolGame.artworkBuilder, same(poolArtwork));
  });

  testWidgets('it is decorative: nothing in it is announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const Size(360, 220), animate: false);
    final scene = find.byType(GameArtScene);
    expect(tester.getSemantics(scene).label, isEmpty);
    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    semantics.dispose();
  });

  for (final box in const [Size(280, 322), Size(330, 430)]) {
    testWidgets('white words over the lower third keep 4.5:1 through the '
        'hub\'s fade, ${box.width}x${box.height}', (tester) async {
      await _pump(tester, box, animate: false, throughArtwork: true);
      final data = await _pixels(tester);
      final rect = Rect.fromCenter(
        center: _outer.center(Offset.zero),
        width: box.width,
        height: box.height,
      );
      final a = GameHubCard.scrim.a;
      double channel(int v) {
        final c = (v / 255) * (1 - a);
        return c <= 0.03928
            ? c / 12.92
            : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
      }

      var worst = double.infinity;
      for (
        var y = (rect.top + rect.height * 2 / 3).ceil();
        y < rect.bottom.floor();
        y += 2
      ) {
        for (var x = rect.left.ceil(); x < rect.right.floor(); x += 2) {
          final i = (y * _outer.width.toInt() + x) * 4;
          final l =
              0.2126 * channel(data.getUint8(i)) +
              0.7152 * channel(data.getUint8(i + 1)) +
              0.0722 * channel(data.getUint8(i + 2));
          final ratio = 1.05 / (l + 0.05);
          if (ratio < worst) worst = ratio;
        }
      }
      expect(worst, greaterThanOrEqualTo(4.5));
    });
  }
}
