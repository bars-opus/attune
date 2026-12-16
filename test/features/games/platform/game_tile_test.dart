import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/feel/game_tile_paint.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  // A tap that lands on nothing fails, rather than only printing a warning.
  setUp(() => WidgetController.hitTestWarningShouldBeFatal = true);

  const face = ValueKey('game-tile-face');

  // What sits ON the face. A press is measured here, not on the face's own
  // box: the face moves its contents with a transform, so its box stays
  // put and would report "no movement" whether the tile pressed or not.
  const content = ValueKey('content');
  const piece = SizedBox.square(key: content, dimension: 60);

  Widget host(Widget tile, {bool reduceMotion = false}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Scaffold(body: Center(child: tile)),
    ),
  );

  testWidgets('a press moves the face down onto its shadow', (tester) async {
    // The whole point of the tile: a tap reads as pushing a real key.
    await tester.pumpWidget(
      host(GameTile(depth: 10, onTap: () {}, child: piece)),
    );

    final rest = tester.getTopLeft(find.byKey(content));
    final sizeAtRest = tester.getSize(find.byType(GameTile));

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(content)),
    );
    await tester.pump();
    await tester.pump(GameMotion.press);

    final pressed = tester.getTopLeft(find.byKey(content));
    expect(pressed.dy - rest.dy, closeTo(10, 0.01));
    expect(pressed.dx - rest.dx, closeTo(10 * GameTile.lean, 0.01));

    // The tile's own box must not change, or everything beside it would
    // jump each time it is pressed.
    expect(tester.getSize(find.byType(GameTile)), sizeAtRest);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(content)), rest);
  });

  testWidgets('a tap is reported', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        GameTile(
          onTap: () => taps++,
          child: const SizedBox.square(dimension: 60),
        ),
      ),
    );

    await tester.tap(find.byType(GameTile));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });

  testWidgets('a still tile does not press and is not a button', (
    tester,
  ) async {
    // Hero art and board cells that cannot be chosen are tiles too. They
    // must not answer a finger or be announced as something to press.
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const GameTile(child: piece)));

    final rest = tester.getTopLeft(find.byKey(content));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(content)),
    );
    await tester.pump();
    await tester.pump(GameMotion.press);

    // The control is the test above, where the same measurement moves.
    expect(tester.getTopLeft(find.byKey(content)), rest);
    expect(
      tester
          .getSemantics(find.byType(GameTile))
          .hasFlag(SemanticsFlag.isButton),
      isFalse,
    );

    await gesture.up();
    handle.dispose();
  });

  testWidgets('a pressable tile is announced as a button, with its state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        GameTile(
          onTap: () {},
          semanticLabel: 'Night in',
          selected: true,
          child: const Text('🛋️'),
        ),
      ),
    );

    final node = tester.getSemantics(find.byType(GameTile));
    expect(node.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(node.hasFlag(SemanticsFlag.isSelected), isTrue);
    expect(node.label, 'Night in');

    handle.dispose();
  });

  testWidgets('reduce motion makes the press immediate', (tester) async {
    Duration durationOf() =>
        tester.widget<AnimatedContainer>(find.byKey(face)).duration;

    await tester.pumpWidget(
      host(GameTile(onTap: () {}, child: const SizedBox.square(dimension: 60))),
    );
    // The control: it does animate when motion is allowed.
    expect(durationOf(), GameMotion.press);

    await tester.pumpWidget(
      host(
        GameTile(onTap: () {}, child: const SizedBox.square(dimension: 60)),
        reduceMotion: true,
      ),
    );
    expect(durationOf(), Duration.zero);
  });

  group('paintGameTile', () {
    const faceRect = Rect.fromLTWH(10, 20, 60, 60);

    test('a painted tile is two flat rounded rectangles: the shadow, then '
        'the face', () {
      const color = Color(0xFF112233);
      const shadowColor = Color(0xFF445566);
      final canvas = _RecordingCanvas();

      paintGameTile(
        canvas,
        faceRect,
        color: color,
        shadowColor: shadowColor,
        radius: 12,
        depth: 5,
      );

      // Every call on the canvas is in this list, so a layer, a clip, a
      // blur or a third shape would each show up as an extra entry.
      expect(canvas.calls, ['drawRRect', 'drawRRect']);
      expect(canvas.shapes, hasLength(2));

      final shadow = canvas.shapes[0];
      expect(
        shadow.rrect,
        RRect.fromRectAndRadius(
          faceRect.shift(const Offset(5 * GameTile.lean, 5)),
          const Radius.circular(12),
        ),
      );
      // A Paint keeps its colour as floats, so it reads back the same
      // colour but not an == one.
      expect(shadow.color, isSameColorAs(shadowColor));
      expect(shadow.hasBlur, isFalse);

      final face = canvas.shapes[1];
      expect(
        face.rrect,
        RRect.fromRectAndRadius(faceRect, const Radius.circular(12)),
      );
      expect(face.color, isSameColorAs(color));
      expect(face.hasBlur, isFalse);
    });

    test('unset, a painted tile takes a GameTile\'s colours', () {
      final canvas = _RecordingCanvas();

      paintGameTile(canvas, faceRect);

      expect(canvas.shapes, hasLength(2));
      expect(canvas.shapes[0].color, isSameColorAs(GameTheme.tileShadow));
      expect(canvas.shapes[1].color, isSameColorAs(GameTheme.tile));
    });

    test('pressed, the face sits on its shadow', () {
      final canvas = _RecordingCanvas();

      paintGameTile(canvas, faceRect, pressed: 1);

      expect(canvas.shapes, hasLength(2));
      expect(
        canvas.shapes[1].rrect.outerRect,
        canvas.shapes[0].rrect.outerRect,
      );
      // The control: unpressed, the same face does not sit there.
      final rest = _RecordingCanvas();
      paintGameTile(rest, faceRect);
      expect(rest.shapes, hasLength(2));
      expect(
        rest.shapes[1].rrect.outerRect,
        isNot(rest.shapes[0].rrect.outerRect),
      );
      expect(rest.shapes[1].rrect.outerRect, faceRect);
    });

    testWidgets('a painted tile and a GameTile of the same size put their '
        'face and shadow in the same places', (tester) async {
      const shadowKey = ValueKey('game-tile-shadow');

      await tester.pumpWidget(
        host(GameTile(radius: 12, depth: 5, onTap: () {}, child: piece)),
      );

      // The child fills the face (no padding), so the content's rect is the
      // face's, and follows it when pressed (the face's own box does not:
      // it moves its contents with a transform).
      final widgetFace = tester.getRect(find.byKey(content));
      final widgetShadow = tester.getRect(find.byKey(shadowKey));
      expect(widgetFace.size, const Size(60, 60));

      final canvas = _RecordingCanvas();
      paintGameTile(canvas, widgetFace, radius: 12, depth: 5);
      expect(canvas.shapes, hasLength(2));
      expect(canvas.shapes[0].rrect.outerRect, widgetShadow);
      expect(canvas.shapes[1].rrect.outerRect, widgetFace);
      // The corners too: a GameTile rounds both shapes by its radius.
      final faceBox = tester.widget<AnimatedContainer>(find.byKey(face));
      expect(
        (faceBox.decoration! as BoxDecoration).borderRadius,
        BorderRadius.circular(canvas.shapes[1].rrect.tlRadiusX),
      );
      final shadowBox = tester.widget<DecoratedBox>(find.byKey(shadowKey));
      expect(
        (shadowBox.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(canvas.shapes[0].rrect.tlRadiusX),
      );

      // Pressed, both put the face in the same place: on its shadow.
      final gesture = await tester.startGesture(widgetFace.center);
      await tester.pump();
      await tester.pump(GameMotion.press);
      final widgetPressed = tester.getRect(find.byKey(content));

      final pressedCanvas = _RecordingCanvas();
      paintGameTile(
        pressedCanvas,
        widgetFace,
        radius: 12,
        depth: 5,
        pressed: 1,
      );
      expect(pressedCanvas.shapes, hasLength(2));
      expect(pressedCanvas.shapes[1].rrect.outerRect, widgetPressed);
      expect(widgetPressed, widgetShadow);

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}

class _Shape {
  _Shape(this.rrect, Paint paint)
    : color = paint.color,
      hasBlur = paint.maskFilter != null || paint.imageFilter != null;

  final RRect rrect;

  // Read when the call is made: a painter that reuses one Paint would
  // otherwise show its last colour for every shape.
  final Color color;
  final bool hasBlur;
}

/// Records every call made on it, by name, and each rounded rectangle with
/// its colour as it was at the time of the call.
class _RecordingCanvas implements Canvas {
  final List<String> calls = [];
  final List<_Shape> shapes = [];

  @override
  void drawRRect(RRect rrect, Paint paint) {
    calls.add('drawRRect');
    shapes.add(_Shape(rrect, paint));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(_name(invocation.memberName));
    return null;
  }

  static String _name(Symbol symbol) {
    final text = symbol.toString();
    return text.substring('Symbol("'.length, text.length - 2);
  }
}
