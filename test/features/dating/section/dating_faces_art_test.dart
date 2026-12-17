// The Dating entry's illustration (owner 2026-12-15): three drawn faces in
// three overlapping circles. Drawn in code, decorative, one calm entrance.
// Heads only, shaded to look round (owner 2026-12-16). Four people, two
// women and two men, take turns in the circles (owner 2026-12-16).
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/dating/section/dating_faces_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _still = AlwaysStoppedAnimation<double>(1);

/// The second arrangement, at rest.
const _second = AlwaysStoppedAnimation<double>(1);

/// A change of faces stopped at [value], on the way there or on the way
/// [back].
class _Turn extends Animation<double> {
  const _Turn(this.value, {this.back = false});

  @override
  final double value;
  final bool back;

  @override
  AnimationStatus get status =>
      back ? AnimationStatus.reverse : AnimationStatus.forward;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  void addStatusListener(AnimationStatusListener listener) {}

  @override
  void removeStatusListener(AnimationStatusListener listener) {}
}

/// The art painted in a [size] box set [margin] into a clear canvas, as
/// RGBA bytes with the canvas's width.
Future<(Uint8List, int, int)> _raster(
  Size size, {
  DatingFacesPalette palette = DatingFacesPalette.light,
  Animation<double> progress = _still,
  Animation<double> turn = const AlwaysStoppedAnimation<double>(0),
  DatingFacesHeads? heads,
  double margin = 8,
}) async {
  final width = (size.width + 2 * margin).ceil();
  final height = (size.height + 2 * margin).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..translate(margin, margin);
  DatingFacesPainter(
    progress: progress,
    turn: turn,
    palette: palette,
    heads: heads,
  ).paint(canvas, size);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData();
  image.dispose();
  return (data!.buffer.asUint8List(), width, height);
}

Color _at(Uint8List bytes, int width, double x, double y) {
  final i = (y.round() * width + x.round()) * 4;
  return Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
}

/// The widest of the three channels' differences.
double _far(Color a, Color b) => [
  (a.r - b.r).abs(),
  (a.g - b.g).abs(),
  (a.b - b.b).abs(),
].reduce((x, y) => x > y ? x : y);

bool _near(Color a, Color b, [double by = 0.16]) =>
    a.a > 0.98 &&
    (a.r - b.r).abs() < by &&
    (a.g - b.g).abs() < by &&
    (a.b - b.b).abs() < by;

/// A canvas that records which calls were made, and the paints they were
/// made with, and draws nothing.
class _SpyCanvas implements Canvas {
  final calls = <Symbol>[];
  final paints = <Paint>[];

  int count(Symbol call) => calls.where((c) => c == call).length;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName);
    paints.addAll(invocation.positionalArguments.whereType<Paint>());
    return switch (invocation.memberName) {
      #getSaveCount => 1,
      _ => null,
    };
  }
}

Future<void> _pump(
  WidgetTester tester, {
  bool reduceMotion = false,
  double width = 390,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  bool tickers = true,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Theme(
      data: ThemeData(brightness: brightness),
      child: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: TickerMode(
              enabled: tickers,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [DatingFacesArt()],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

final _paint = find.descendant(
  of: find.byType(DatingFacesArt, skipOffstage: false),
  matching: find.byType(CustomPaint, skipOffstage: false),
  skipOffstage: false,
);

const _hold = DatingFacesArt.hold;
const _change = DatingFacesArt.change;
const _aBit = Duration(milliseconds: 100);

/// Lets the entrance finish: the faces are at rest, the first hold begun.
Future<void> _arrive(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(DatingFacesArt.entrance + _aBit);
  expect(_painter(tester).progress.value, 1);
}

/// Waits out a hold and the change after it.
Future<void> _holdAndChange(WidgetTester tester) async {
  await tester.pump(_hold);
  await tester.pump();
  await tester.pump(_change + _aBit);
}

/// How much of the circle at [place] (0 left, 1 middle, 2 right) is not
/// its own colour: a head, or the shade under one. Looked at in the middle
/// four fifths of the circle, and outside the middle circle for the two
/// at the sides.
double _filled(Uint8List bytes, int width, int place, DatingFacesPalette p) {
  const centres = [Offset(54, 58), Offset(144, 82), Offset(234, 58)];
  const radii = [52.0, 64.0, 52.0];
  final colour = [p.left, p.middle, p.right][place];
  final centre = centres[place];
  final radius = radii[place] * 0.8;
  var head = 0;
  var all = 0;
  for (var y = (centre.dy - radius).floor(); y <= centre.dy + radius; y++) {
    for (var x = (centre.dx - radius).floor(); x <= centre.dx + radius; x++) {
      final at = Offset(x + 0.5, y + 0.5);
      if ((at - centre).distance > radius) continue;
      if (place != 1 && (at - centres[1]).distance < 70) continue;
      all++;
      if (!_near(_at(bytes, width, x + 8, y + 8), colour)) head++;
    }
  }
  return head / all;
}

DatingFacesPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_paint).painter! as DatingFacesPainter;

void main() {
  for (final size in const [
    Size(288, 132),
    Size(232, 106.3),
    Size(600, 275),
    Size(48, 22),
    // Not its own shape: it keeps its proportions in the middle.
    Size(300, 300),
  ]) {
    testWidgets('paints in a ${size.width}x${size.height} box and nothing '
        'outside it', (tester) async {
      await tester.runAsync(() async {
        const margin = 8.0;
        final (bytes, width, height) = await _raster(size, margin: margin);
        final box = Rect.fromLTWH(margin, margin, size.width, size.height);
        var outside = 0;
        var left = width, right = -1, top = height, bottom = -1;
        for (var y = 0; y < height; y++) {
          for (var x = 0; x < width; x++) {
            if (bytes[(y * width + x) * 4 + 3] == 0) continue;
            if (!box.inflate(0.5).contains(Offset(x + 0.5, y + 0.5))) {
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
        // The three circles: across the box's tighter side, and wider than
        // tall as the drawing is.
        final drawn = Size(
          (right - left + 1).toDouble(),
          (bottom - top + 1).toDouble(),
        );
        final fit = (size.width / DatingFacesPainter.design.width).clamp(
          0.0,
          size.height / DatingFacesPainter.design.height,
        );
        expect(
          drawn.width,
          greaterThan(DatingFacesPainter.design.width * fit * 0.9),
        );
        expect(
          drawn.height,
          greaterThan(DatingFacesPainter.design.height * fit * 0.9),
        );
      });
    });
  }

  testWidgets('owner 2026-12-16: grey on the left, yellow in the middle and '
      'in front, violet on the right, in both themes', (tester) async {
    await tester.runAsync(() async {
      for (final palette in [
        DatingFacesPalette.light,
        DatingFacesPalette.dark,
      ]) {
        const size = DatingFacesPainter.design;
        final (bytes, width, _) = await _raster(size, palette: palette);
        Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
        // The side circles' middles are higher than the middle one's
        // (owner 2026-12-16): each sampled at its own height.
        const side = 58.0;
        const mid = 82.0;
        // The outer edge of each side circle, and the middle circle's own
        // edges, over where the side circles would be.
        expect(_near(at(5, side), palette.left), isTrue, reason: 'left');
        expect(_near(at(size.width - 5, side), palette.right), isTrue);
        expect(_near(at(size.width / 2 - 56, mid), palette.middle), isTrue);
        expect(_near(at(size.width / 2 + 56, mid), palette.middle), isTrue);
        // The corners are clear: nothing behind the circles.
        expect(at(2, 2).a, 0);
        expect(at(size.width - 2, size.height - 2).a, 0);
      }
    });
  });

  testWidgets('heads only (owner 2026-12-16): no neck or shoulders, the '
      "circle's own colour under each chin", (tester) async {
    await tester.runAsync(() async {
      for (final palette in [
        DatingFacesPalette.light,
        DatingFacesPalette.dark,
      ]) {
        const size = DatingFacesPainter.design;
        final (bytes, width, _) = await _raster(size, palette: palette);
        Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
        // Low in each circle, where shoulders used to run out of the edge.
        for (final x in const [138.0, 144.0, 150.0]) {
          expect(_near(at(x, 140), palette.middle), isTrue, reason: 'mid $x');
        }
        expect(_near(at(44, 104), palette.left), isTrue, reason: 'left');
        expect(_near(at(244, 104), palette.right), isTrue, reason: 'right');
      }
    });
  });

  testWidgets('shaded to look round (owner 2026-12-16): each head is lighter '
      'on its lit side than on its far side, in both themes', (tester) async {
    await tester.runAsync(() async {
      for (final palette in [
        DatingFacesPalette.light,
        DatingFacesPalette.dark,
      ]) {
        const size = DatingFacesPainter.design;
        final (bytes, width, _) = await _raster(size, palette: palette);
        double light(double x, double y) =>
            _at(bytes, width, x + 8, y + 8).computeLuminance();
        // The same height on the two sides of each face, level with the
        // mouth and well inside the jaw: skin on the left and right
        // heads, beard on the middle one. The light is from the upper left.
        for (final (name, x, y, half) in const [
          ('left', 45.4, 83.8, 12.3),
          ('middle', 144.3, 113.7, 15.1),
          ('right', 242.6, 83.8, 12.3),
        ]) {
          expect(
            light(x - half, y),
            greaterThan(light(x + half, y) + 0.01),
            reason: '$name: lit side against far side',
          );
        }
      }
    });
  });

  testWidgets('each head sits in its circle: a soft shade close under the '
      'chin', (tester) async {
    await tester.runAsync(() async {
      for (final palette in [
        DatingFacesPalette.light,
        DatingFacesPalette.dark,
      ]) {
        const size = DatingFacesPainter.design;
        final (bytes, width, _) = await _raster(size, palette: palette);
        Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
        // A few pixels under each chin (the middle one's is its beard):
        // the circle's colour, darker than the bare circle beside it at
        // the same height. Lower down it is the colour itself again (the
        // test above).
        for (final (name, x, beside, y, colour) in [
          ('left', 45.9, 25.9, 98.0, palette.left),
          ('middle', 146.8, 122.2, 134.0, palette.middle),
          ('right', 243.5, 219.1, 98.0, palette.right),
        ]) {
          final under = at(x, y);
          final bare = at(beside, y);
          expect(under.a, 1, reason: name);
          expect(_near(bare, colour), isTrue, reason: '$name: bare circle');
          expect(
            under.computeLuminance(),
            lessThan(bare.computeLuminance() * 0.9),
            reason: '$name: shaded',
          );
          // Still the circle, shaded: not a neck, not a shoulder.
          expect(_near(under, colour, 0.3), isTrue, reason: '$name: circle');
        }
      }
    });
  });

  testWidgets('owner 2026-12-16: the side circles sit higher than the '
      'middle one, and the man with the beard is in the middle', (
    tester,
  ) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      final palette = DatingFacesPalette.light;
      final (bytes, width, _) = await _raster(size, palette: palette);
      Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
      // Near the top of each side circle, above where the middle one's
      // own height would put it; and clear under where it would end.
      expect(_near(at(54, 9), palette.left), isTrue, reason: 'left top');
      expect(_near(at(234, 9), palette.right), isTrue, reason: 'right top');
      expect(at(54, 116).a, 0, reason: 'left raised');
      expect(at(234, 116).a, 0, reason: 'right raised');
      // Clearly higher (owner 2026-12-16, again): the middle circle starts
      // well below where the side ones do.
      expect(at(144, 12).a, 0, reason: 'middle lower');
      expect(_near(at(144, 24), palette.middle), isTrue, reason: 'middle top');
      // The beard on the middle face's far jaw; skin on the right one's.
      // The beard is a warm dark brown (owner 2026-12-16: lighter than the
      // black it was), still well darker than his skin.
      double warmth(Color c) => c.r - c.b;
      final beard = at(144.3 + 15.1, 113.7);
      expect(beard.computeLuminance(), inInclusiveRange(0.025, 0.08));
      expect(warmth(beard), greaterThan(0.03), reason: 'brown, not black');
      expect(warmth(at(242.6 + 12.3, 83.8)), greaterThan(0.12));
    });
  });

  test('owner 2026-12-16: the left circle a soft warm grey (was pink); the '
      "middle one the first art's yellow (Apple's); the right one the "
      'violet; neither light one is the teal of the head wrap, which sits '
      'in front of the grey', () {
    double hue(Color c) => HSLColor.fromColor(c).hue;
    // Around the wheel, the shorter way.
    double apart(Color a, Color b) {
      final by = (hue(a) - hue(b)).abs();
      return by > 180 ? 360 - by : by;
    }

    double strength(Color c) => HSVColor.fromColor(c).saturation;

    const wrap = Color(0xFF17806F);
    expect(DatingFacesPalette.reference, hasLength(8));

    // The owner's colours, light and dark: the pink was the middle's, the
    // yellow the right's and the violet the left's.
    // Owner 2026-12-16, later: yellow on the left, the grey in the middle.
    expect(DatingFacesPalette.light.left, const Color(0xFFFFC94D));
    expect(DatingFacesPalette.dark.left, const Color(0xFFF0B83C));
    expect(DatingFacesPalette.light.middle, const Color(0xFFC8C3BD));
    expect(DatingFacesPalette.dark.middle, const Color(0xFFA59F98));
    expect(DatingFacesPalette.light.right, const Color(0xFF8F73E6));
    expect(DatingFacesPalette.dark.right, const Color(0xFF7F64D4));

    for (final p in [DatingFacesPalette.light, DatingFacesPalette.dark]) {
      // A grey: hardly any colour, a little warm.
      expect(strength(p.middle), lessThan(0.1), reason: 'middle, a grey');
      expect(p.middle.r, greaterThanOrEqualTo(p.middle.b));
      expect(hue(p.left), inInclusiveRange(38, 50), reason: 'a yellow');
      expect(hue(p.right), inInclusiveRange(245, 265), reason: 'a violet');
      for (final colour in [p.left, p.middle]) {
        // Far from the wrap's teal, and from every green-teal.
        expect(apart(colour, wrap), greaterThan(90), reason: '$colour');
        expect(hue(colour), isNot(inInclusiveRange(140, 210)));
        expect(_near(colour, wrap, 0.25), isFalse);
      }
      // Three colours apart from each other.
      expect({p.left, p.middle, p.right}, hasLength(3));
      expect(apart(p.left, p.right), greaterThan(40));
      expect(apart(p.middle, p.right), greaterThan(40));
      expect(_far(p.left, p.middle), greaterThan(0.15));
      expect(_far(p.left, p.right), greaterThan(0.2));
      expect(_far(p.middle, p.right), greaterThan(0.2));
    }
  });

  testWidgets('each face stands out from its new circle, in both themes: '
      'the hair and the chin in the middle, the wrap and the chin on the '
      'left, the pale curls on the right', (tester) async {
    await tester.runAsync(() async {
      for (final palette in [
        DatingFacesPalette.light,
        DatingFacesPalette.dark,
      ]) {
        const size = DatingFacesPainter.design;
        final (bytes, width, _) = await _raster(size, palette: palette);
        Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
        // How far apart two colours are in lightness (1 is none at all).
        double contrast(Color a, Color b) {
          final la = a.computeLuminance();
          final lb = b.computeLuminance();
          return (la > lb ? la + 0.05 : lb + 0.05) /
              (la > lb ? lb + 0.05 : la + 0.05);
        }

        // The middle head: the top of its hair against the circle just
        // above it, and its chin (the beard) against the circle beside it.
        expect(_near(at(144, 44), palette.middle), isTrue);
        expect(_near(at(112, 126), palette.middle), isTrue);
        expect(contrast(at(144, 54), at(144, 44)), greaterThan(4));
        expect(contrast(at(144, 126), at(112, 126)), greaterThan(4));
        // The left head: its chin against the circle beside it.
        expect(_near(at(25.9, 98), palette.left), isTrue);
        expect(contrast(at(46.7, 91), at(25.9, 98)), greaterThan(2.5));
        // The wrap is told from its circle by its colour: teal on grey.
        expect(_near(at(54.2, 16.5), palette.left), isTrue);
        final wrap = at(53.3, 25.4);
        expect(wrap.g, greaterThan(wrap.r + 0.2), reason: 'the wrap, teal');
        expect(_near(wrap, palette.left, 0.3), isFalse);
        // The right head: her pale curls, at the outer side of her head,
        // against the violet beside them.
        expect(_near(at(283, 58), palette.right), isTrue);
        expect(contrast(at(272, 58), at(283, 58)), greaterThan(2));
      }
    });
  });

  testWidgets('owner 2026-12-16: the man in the middle has a low cut, close '
      'to his head, and warm brown skin, a little lighter than hers '
      '(owner 2026-12-16)', (tester) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      final palette = DatingFacesPalette.light;
      final (bytes, width, _) = await _raster(size, palette: palette);
      Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
      double warmth(Color c) => c.r - c.b;
      // Low: the hair starts close over the head (the head's own top is
      // at 55.6), with the circle clear above it, where taller hair was.
      expect(_near(at(144, 48), palette.middle), isTrue, reason: 'no tall top');
      final hair = at(144, 55);
      expect(hair.computeLuminance(), lessThan(0.08), reason: 'hair');
      expect(warmth(hair), lessThan(0.08), reason: 'hair, a soft black');
      // Even: as close on the near side as on the far side, no quiff and
      // no side part standing higher on one of them.
      for (final x in const [124.0, 164.0]) {
        expect(_near(at(x, 52), palette.middle), isTrue, reason: 'side $x');
        expect(at(x, 62).computeLuminance(), lessThan(0.1), reason: 'hair $x');
      }
      // The forehead under a clean hairline: skin, warm. Lighter than her
      // forehead in the shade of her wrap (owner 2026-12-16: a little
      // lighter, fairer), and still well short of the hair's dark.
      final his = at(144, 74);
      final hers = at(49.4, 64.2);
      final elders = at(242.6 - 12.3, 83.8);
      for (final skin in [his, hers, elders]) {
        expect(warmth(skin), greaterThan(0.12), reason: 'skin');
      }
      expect(
        his.computeLuminance(),
        greaterThan(hers.computeLuminance() * 1.15),
        reason: 'lighter than hers',
      );
      expect(
        his.computeLuminance(),
        greaterThan(hair.computeLuminance() * 3),
        reason: 'the hairline reads against his skin',
      );
    });
  });

  test('the palettes: three different colours, each theme its own', () {
    for (final p in [DatingFacesPalette.light, DatingFacesPalette.dark]) {
      expect({p.left, p.middle, p.right}, hasLength(3));
    }
    expect(DatingFacesPalette.light, isNot(DatingFacesPalette.dark));
    expect(DatingFacesPalette.of(Brightness.light), DatingFacesPalette.light);
    expect(DatingFacesPalette.of(Brightness.dark), DatingFacesPalette.dark);
  });

  test('shouldRepaint: only for another clock, another palette, other kept '
      'heads or another sharpness', () {
    final heads = DatingFacesHeads();
    addTearDown(heads.dispose);
    DatingFacesPainter make({
      Animation<double> progress = _still,
      Animation<double> turn = const AlwaysStoppedAnimation<double>(0),
      DatingFacesPalette palette = DatingFacesPalette.light,
      DatingFacesHeads? kept,
      double pixelRatio = 1,
    }) => DatingFacesPainter(
      progress: progress,
      turn: turn,
      palette: palette,
      heads: kept,
      pixelRatio: pixelRatio,
    );

    final a = make();
    expect(a.shouldRepaint(make()), isFalse);
    expect(a.shouldRepaint(make(palette: DatingFacesPalette.dark)), isTrue);
    expect(
      a.shouldRepaint(
        make(progress: const AlwaysStoppedAnimation<double>(0.5)),
      ),
      isTrue,
    );
    expect(a.shouldRepaint(make(turn: _second)), isTrue);
    expect(a.shouldRepaint(make(kept: heads)), isTrue);
    expect(a.shouldRepaint(make(pixelRatio: 3)), isTrue);
    expect(
      make(
        kept: heads,
        pixelRatio: 3,
      ).shouldRepaint(make(kept: heads, pixelRatio: 3)),
      isFalse,
    );
  });

  test('paints no text: at the start and at the end, with either faces and '
      'between them', () {
    for (final (progress, turn) in [
      (0.0, 0.0),
      (0.4, 0.0),
      (1.0, 0.0),
      (1.0, 0.3),
      (1.0, 0.6),
      (1.0, 1.0),
    ]) {
      final spy = _SpyCanvas();
      DatingFacesPainter(
        progress: AlwaysStoppedAnimation<double>(progress),
        turn: AlwaysStoppedAnimation<double>(turn),
        palette: DatingFacesPalette.light,
      ).paint(spy, DatingFacesPainter.design);
      expect(spy.calls, isNot(contains(#drawParagraph)));
      // The control: the spy did see the faces being drawn.
      expect(spy.calls, contains(#drawPath));
    }
    for (final face in DatingFace.values) {
      final spy = _SpyCanvas();
      DatingFacesPainter.paintHead(spy, face);
      expect(spy.calls, isNot(contains(#drawParagraph)), reason: face.name);
      expect(spy.calls, contains(#drawPath), reason: face.name);
    }
  });

  test('soft edges are gradients, never a blur or a filter: cheap on every '
      'frame of the entrance and of a change of faces', () {
    for (final (progress, turn) in [
      (0.0, 0.0),
      (0.4, 0.0),
      (1.0, 0.0),
      (1.0, 0.3),
      (1.0, 0.6),
      (1.0, 1.0),
    ]) {
      final spy = _SpyCanvas();
      DatingFacesPainter(
        progress: AlwaysStoppedAnimation<double>(progress),
        turn: AlwaysStoppedAnimation<double>(turn),
        palette: DatingFacesPalette.light,
      ).paint(spy, DatingFacesPainter.design);
      // The control: the spy did see the paints.
      expect(spy.paints.length, greaterThan(100));
      for (final paint in spy.paints) {
        expect(paint.maskFilter, isNull);
        expect(paint.imageFilter, isNull);
        expect(paint.colorFilter, isNull);
      }
      // One layer only: the side circles', for the middle circle's ring.
      expect(spy.calls.where((call) => call == #saveLayer), hasLength(1));
      // A bound on the whole drawing, so it does not quietly grow heavy.
      expect(spy.calls.length, lessThan(1200));
    }
    // Each of the four heads, alone: no filter, no layer, and no heavier
    // than the others.
    for (final face in DatingFace.values) {
      final spy = _SpyCanvas();
      DatingFacesPainter.paintHead(spy, face);
      expect(spy.paints.length, greaterThan(40), reason: face.name);
      for (final paint in spy.paints) {
        expect(paint.maskFilter, isNull);
        expect(paint.imageFilter, isNull);
        expect(paint.colorFilter, isNull);
      }
      expect(spy.calls, isNot(contains(#saveLayer)), reason: face.name);
      expect(spy.calls.length, lessThan(320), reason: face.name);
    }
  });

  testWidgets('at the start the side circles are behind the middle one', (
    tester,
  ) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      final (bytes, width, _) = await _raster(
        size,
        progress: const AlwaysStoppedAnimation<double>(0),
      );
      final mid = size.height / 2;
      // Nothing yet where the side circles end up.
      expect(_at(bytes, width, 8 + 8, mid + 8).a, 0);
      expect(_at(bytes, width, size.width - 8 + 8, mid + 8).a, 0);
      // The middle circle is there.
      expect(
        _near(
          _at(bytes, width, size.width / 2 - 50 + 8, mid + 8),
          DatingFacesPalette.light.middle,
        ),
        isTrue,
      );
    });
  });

  testWidgets('a fixed shape: on a phone, a narrow phone and a wide column', (
    tester,
  ) async {
    final ratio =
        DatingFacesPainter.design.width / DatingFacesPainter.design.height;
    await _pump(tester, width: 390);
    var size = tester.getSize(_paint);
    expect(size.height, DatingFacesArt.maxHeight);
    // Smaller again (owner 2026-12-17): 104, was 124, and 148 before.
    expect(size.height, 104);
    expect(size.width / size.height, closeTo(ratio, 0.01));
    // Centred in the width it is given.
    expect(tester.getCenter(_paint).dx, 195);

    // A 320 px phone, less the section's and the page's padding: at 104
    // tall (owner 2026-12-17) the faces fit at full size.
    await _pump(tester, width: 232);
    size = tester.getSize(_paint);
    expect(size.height, DatingFacesArt.maxHeight);
    expect(size.width / size.height, closeTo(ratio, 0.01));
    // Narrower than its shape: it shrinks to the width.
    await _pump(tester, width: 180);
    size = tester.getSize(_paint);
    expect(size.width, 180);
    expect(size.width / size.height, closeTo(ratio, 0.01));
    expect(tester.takeException(), isNull);

    // iPad's content column: no larger than on a phone, in the middle.
    await _pump(tester, width: 700);
    size = tester.getSize(_paint);
    expect(size.height, DatingFacesArt.maxHeight);
    expect(size.width / size.height, closeTo(ratio, 0.01));
    expect(tester.getCenter(_paint).dx, 350);
  });

  testWidgets('the entrance plays once, ends within 700 ms and never loops', (
    tester,
  ) async {
    await _pump(tester);
    expect(_painter(tester).progress.value, 0);
    expect(tester.binding.hasScheduledFrame, isTrue);
    expect(DatingFacesArt.entrance.inMilliseconds, inInclusiveRange(500, 700));

    await tester.pump(const Duration(milliseconds: 250));
    final part = _painter(tester).progress.value;
    expect(part, greaterThan(0));
    expect(part, lessThan(1));

    // A rebuild from above does not start it again.
    await _pump(tester);
    expect(_painter(tester).progress.value, greaterThanOrEqualTo(part));

    await tester.pump(const Duration(milliseconds: 700));
    expect(_painter(tester).progress.value, 1);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    // Still there, still, well into the hold; rebuilt, it stays at its
    // end.
    await tester.pump(const Duration(seconds: 4));
    expect(_painter(tester).progress.value, 1);
    expect(_painter(tester).turn.value, 0);
    await _pump(tester);
    expect(_painter(tester).progress.value, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);

    // The faces changing later is not the entrance again.
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 1);
    expect(_painter(tester).progress.value, 1);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 0);
    expect(_painter(tester).progress.value, 1);
  });

  testWidgets('under Reduce Motion it is at its end on the first frame', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    expect(_painter(tester).progress.value, 1);
    expect(_painter(tester).turn.value, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('right to left: the same picture, the middle circle in front', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true, direction: TextDirection.rtl);
    expect(_painter(tester).progress.value, 1);
    expect(tester.getCenter(_paint).dx, 195);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme: the dark palette', (tester) async {
    await _pump(tester, reduceMotion: true, brightness: Brightness.dark);
    expect(_painter(tester).palette, DatingFacesPalette.dark);
    await _pump(tester, reduceMotion: true);
    expect(_painter(tester).palette, DatingFacesPalette.light);
  });

  testWidgets('decorative: nothing for a screen reader, no taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, reduceMotion: true);
    expect(
      find.descendant(
        of: find.byType(DatingFacesArt),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(DatingFacesArt),
        matching: find.byType(IgnorePointer),
      ),
      findsOneWidget,
    );
    expect(tester.getSemantics(find.byType(DatingFacesArt)).label, isEmpty);
    semantics.dispose();
  });

  // Four people and two arrangements (owner 2026-12-16).

  test('four people, two women and two men; a man in the middle first, a '
      'woman in the middle second; no circle keeps its face', () {
    expect(DatingFace.values, hasLength(4));
    expect(DatingFace.values.where((face) => face.woman), hasLength(2));
    expect(DatingFace.values.where((face) => !face.woman), hasLength(2));
    // The woman with grey curls is a woman; the two men are not alike.
    expect(DatingFace.elder.woman, isTrue);
    expect(DatingFace.wrapped.woman, isTrue);
    expect(DatingFace.bearded.woman, isFalse);
    expect(DatingFace.swept.woman, isFalse);

    const first = DatingFacesArrangement.first;
    const second = DatingFacesArrangement.second;
    expect(DatingFacesArrangement.values, [first, second]);
    // Owner 2026-12-16: the woman in the wrap on the left, the man with the
    // beard in the middle, the woman with white curls on the right; then
    // the man with the beard on the left, she with the curls in the middle
    // and the fair man on the right.
    expect(first.faces, [
      DatingFace.wrapped,
      DatingFace.bearded,
      DatingFace.elder,
    ]);
    expect(second.faces, [
      DatingFace.bearded,
      DatingFace.elder,
      DatingFace.swept,
    ]);
    expect(first.middle.woman, isFalse);
    expect(second.middle.woman, isTrue);
    for (var place = 0; place < 3; place++) {
      expect(second.faces[place], isNot(first.faces[place]), reason: '$place');
    }
    // Three different people each time, and all four between them.
    expect(first.faces.toSet(), hasLength(3));
    expect(second.faces.toSet(), hasLength(3));
    expect({...first.faces, ...second.faces}, DatingFace.values.toSet());
    // Men and women in equal number over the two.
    final seen = [...first.faces, ...second.faces];
    expect(seen.where((face) => face.woman), hasLength(3));
    expect(seen.where((face) => !face.woman), hasLength(3));
    // Only the man with the beard and she with the white curls are ever in
    // the middle.
    expect(
      {for (final a in DatingFacesArrangement.values) a.middle},
      {DatingFace.bearded, DatingFace.elder},
    );
    // At the sides, the white curls and the fair skin only ever sit on the
    // violet (the right).
    for (final a in DatingFacesArrangement.values) {
      expect(a.left, isNot(DatingFace.elder), reason: a.name);
      expect(a.left, isNot(DatingFace.swept), reason: a.name);
    }
    expect(first.right, DatingFace.elder);
    expect(second.right, DatingFace.swept);
  });

  testWidgets('the second arrangement: the man with the beard on the left; '
      'she with the white curls in the middle; the second man on the '
      'right, fair and unlike the first; the same circles in the same '
      'colours', (tester) async {
    await tester.runAsync(() async {
      for (final palette in [
        DatingFacesPalette.light,
        DatingFacesPalette.dark,
      ]) {
        const size = DatingFacesPainter.design;
        final (was, width, _) = await _raster(size, palette: palette);
        final (bytes, _, _) = await _raster(
          size,
          palette: palette,
          turn: _second,
        );
        Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
        Color before(double x, double y) => _at(was, width, x + 8, y + 8);
        double warmth(Color c) => c.r - c.b;

        // The circles have not moved or changed colour.
        expect(_near(at(5, 58), palette.left), isTrue, reason: 'left');
        expect(_near(at(283, 58), palette.right), isTrue, reason: 'right');
        expect(_near(at(88, 82), palette.middle), isTrue, reason: 'middle');
        expect(_near(at(144, 140), palette.middle), isTrue, reason: 'chin');
        expect(at(2, 2).a, 0);
        expect(at(144, 12).a, 0);

        // Right: his forehead is fair, far lighter than the first man's,
        // and warm; his hair over it is brown and stands well above his
        // head, where the first man's is cut low.
        final his = at(237.1, 54.3);
        final firstMans = before(144, 74);
        expect(warmth(his), greaterThan(0.1), reason: 'skin');
        expect(
          his.computeLuminance(),
          greaterThan(firstMans.computeLuminance() * 2),
          reason: 'fairer than the first man',
        );
        final hair = at(238.7, 30.1);
        expect(hair.computeLuminance(), lessThan(0.12), reason: 'hair');
        expect(warmth(hair), greaterThan(0.08), reason: 'brown, not black');
        expect(
          his.computeLuminance(),
          greaterThan(hair.computeLuminance() * 4),
        );
        // No beard: his jaw is skin where the first man's is beard.
        final jaw = at(250.7, 85.1);
        expect(warmth(jaw), greaterThan(0.1));
        expect(jaw.computeLuminance(), greaterThan(0.2), reason: 'no beard');
        // And no white curls behind him: the violet where they were.
        expect(_near(before(276, 62), palette.right), isFalse);
        expect(_near(at(276, 62), palette.right), isTrue);

        // Middle: her white curls, where his low cut's circle was; pale
        // and nearly grey, neither the yellow nor his black.
        // A lit curl (the shaded rims sit close to the grey circle, so a
        // soft grey-violet edge rings the outer curls: owner's grey middle,
        // 2026-12-16).
        final curls = at(127, 44);
        expect(_near(before(144, 40), palette.middle), isTrue);
        expect(_near(curls, palette.middle, 0.2), isFalse, reason: 'curls');
        if (palette == DatingFacesPalette.light) {
          final edge = at(127, 36);
          expect(
            edge.computeLuminance(),
            lessThan(palette.middle.computeLuminance() * 0.8),
            reason: 'the curls\' edge stands off the grey',
          );
        }
        expect(curls.computeLuminance(), greaterThan(0.6), reason: 'pale');
        expect((curls.r - curls.b).abs(), lessThan(0.1), reason: 'grey');
        // Her round glasses: the dark frame beside her far eye, on skin.
        expect(at(168, 93.2).computeLuminance(), lessThan(0.08));

        // Left: his beard on the far jaw, where her skin was, and his
        // black hair where her wrap was.
        final beard = at(58.6, 86.8);
        expect(beard.computeLuminance(), lessThan(0.09), reason: 'beard');
        expect(warmth(beard), greaterThan(0.02));
        expect(_near(before(58.6, 86.8), beard, 0.05), isFalse);
        final cut = at(52.2, 36.4);
        expect(cut.computeLuminance(), lessThan(0.08), reason: 'low cut');
        expect((cut.g - cut.r).abs(), lessThan(0.1), reason: 'not the wrap');
        final wrap = before(52.2, 36.4);
        expect(wrap.g, greaterThan(wrap.r + 0.2), reason: 'the wrap was');
      }
    });
  });

  testWidgets('each of the four heads is shaded to look round, and sits in '
      'its circle with a soft shade under the chin, in both arrangements', (
    tester,
  ) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      const palette = DatingFacesPalette.light;
      for (final turn in [0.0, 1.0]) {
        final (bytes, width, _) = await _raster(
          size,
          turn: AlwaysStoppedAnimation<double>(turn),
        );
        Color at(double x, double y) => _at(bytes, width, x + 8, y + 8);
        for (final (name, x, y, half) in const [
          ('left', 45.4, 83.8, 12.3),
          ('middle', 144.3, 113.7, 15.1),
          ('right', 242.6, 83.8, 12.3),
        ]) {
          expect(
            at(x - half, y).computeLuminance(),
            greaterThan(at(x + half, y).computeLuminance() + 0.01),
            reason: '$name at $turn: lit side against far side',
          );
        }
        for (final (name, x, beside, y, colour) in [
          ('left', 45.9, 25.9, 98.0, palette.left),
          ('middle', 146.8, 122.2, 134.0, palette.middle),
          ('right', 243.5, 219.1, 98.0, palette.right),
        ]) {
          expect(_near(at(beside, y), colour), isTrue, reason: '$name bare');
          expect(
            at(x, y).computeLuminance(),
            lessThan(at(beside, y).computeLuminance() * 0.9),
            reason: '$name at $turn: shaded under the chin',
          );
          expect(_near(at(x, y), colour, 0.3), isTrue, reason: '$name circle');
        }
      }
    });
  });

  // The change of faces.

  test('a change is one calm second: each circle in turn, left to right on '
      'the way there and right to left on the way back, none moving for '
      'longer than Material allows', () {
    expect(_change, Durations.extralong4);
    expect(_change.inMilliseconds, lessThanOrEqualTo(1000));
    expect(_hold.inMilliseconds, inInclusiveRange(4000, 5000));
    // The last circle's turn ends as the change does.
    expect(
      2 * DatingFacesPose.stagger + DatingFacesPose.length,
      _change.inMilliseconds,
    );
    // Out in a short time, in on a longer, softer one.
    expect(DatingFacesPose.exit, inInclusiveRange(150, 300));
    expect(DatingFacesPose.enter, inInclusiveRange(400, 500));
    expect(DatingFacesPose.enterAt, lessThan(DatingFacesPose.exit));
    expect(DatingFacesPose.stagger, inInclusiveRange(100, 250));

    // At its two ends nothing is out of place.
    for (var place = 0; place < 3; place++) {
      for (final back in [false, true]) {
        final start = DatingFacesPainter.poseAt(place, 0, back: back);
        expect(start.gone, 0);
        expect(start.come, 0);
        expect(start.breath, 1);
        final end = DatingFacesPainter.poseAt(place, 1, back: back);
        expect(end.atRest, isTrue);
        expect(end.gone, 1);
        expect(end.come, 1);
        expect(end.breath, 1);
      }
    }
    // One after another: when the first circle's new head is up, the last
    // circle's old one has only just begun to go.
    expect(DatingFacesPainter.poseAt(0, 0.45).come, greaterThan(0.9));
    expect(DatingFacesPainter.poseAt(1, 0.45).come, inExclusiveRange(0, 0.9));
    expect(DatingFacesPainter.poseAt(2, 0.45).gone, lessThan(0.1));
    expect(DatingFacesPainter.poseAt(2, 0.45).come, 0);
    // On the way back the right circle leads.
    expect(
      DatingFacesPainter.poseAt(2, 0.45, back: true).come,
      greaterThan(0.9),
    );
    expect(DatingFacesPainter.poseAt(0, 0.45, back: true).come, 0);

    // One circle's turn: the old head goes down and never comes back up;
    // the new one comes up, a little past its place (the spring) and
    // settles; the circle breathes in, then out, only a little.
    var gone = 0.0;
    var highest = 0.0;
    var smallest = 1.0;
    var largest = 1.0;
    DatingFacesPose? last;
    for (var ms = 0.0; ms <= DatingFacesPose.length; ms += 4) {
      final pose = DatingFacesPose.at(ms);
      expect(pose.gone, greaterThanOrEqualTo(gone - 1e-9), reason: '$ms');
      gone = pose.gone;
      if (pose.come > highest) highest = pose.come;
      if (pose.breath < smallest) smallest = pose.breath;
      if (pose.breath > largest) largest = pose.breath;
      expect(pose.hop, inInclusiveRange(0, 1));
      if (last != null) {
        // Nothing jumps from one frame to the next.
        expect((pose.gone - last.gone).abs(), lessThan(0.12), reason: '$ms');
        expect((pose.come - last.come).abs(), lessThan(0.08), reason: '$ms');
        expect((pose.breath - last.breath).abs(), lessThan(0.004));
      }
      last = pose;
    }
    expect(gone, 1);
    expect(highest, inExclusiveRange(1.01, 1.06), reason: 'a soft spring');
    expect(smallest, inInclusiveRange(0.96, 0.99));
    expect(largest, inInclusiveRange(1.01, 1.04));
    // Settled well before the end: the last tenth of a second is still.
    final nearEnd = DatingFacesPose.at(DatingFacesPose.length - 100);
    expect(nearEnd.come, closeTo(1, 0.006));
  });

  testWidgets('through a change no circle is ever left empty, its colour '
      'never changes and nothing flashes: there and back', (tester) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      const palette = DatingFacesPalette.light;
      const step = 20;
      for (final back in [false, true]) {
        final thin = [0, 0, 0];
        final longestThin = [0, 0, 0];
        final least = [1.0, 1.0, 1.0];
        Uint8List? last;
        for (var ms = 0; ms <= _change.inMilliseconds; ms += step) {
          final at = ms / _change.inMilliseconds;
          final (bytes, width, _) = await _raster(
            size,
            turn: _Turn(back ? 1 - at : at, back: back),
          );
          Color colour(double x, double y) => _at(bytes, width, x + 8, y + 8);
          // The corners stay clear and each circle's rim stays its colour
          // (within the little it breathes): the circles do not blink.
          expect(colour(2, 2).a, 0);
          expect(_near(colour(8, 58), palette.left), isTrue, reason: '$ms');
          expect(_near(colour(280, 58), palette.right), isTrue, reason: '$ms');
          expect(_near(colour(86, 82), palette.middle), isTrue, reason: '$ms');
          expect(_near(colour(202, 82), palette.middle), isTrue, reason: '$ms');
          for (var place = 0; place < 3; place++) {
            final filled = _filled(bytes, width, place, palette);
            if (filled < least[place]) least[place] = filled;
            // "Thin": less than a fifth of the circle's middle is a head.
            thin[place] = filled < 0.2 ? thin[place] + step : 0;
            if (thin[place] > longestThin[place]) {
              longestThin[place] = thin[place];
            }
          }
          if (last != null) {
            // From one frame to the next the picture's overall lightness
            // moves only a little (a circle blinking would move it by a
            // quarter): nothing flashes.
            var before = 0;
            var now = 0;
            for (var i = 0; i < bytes.length; i += 4) {
              before += last[i] + last[i + 1] + last[i + 2];
              now += bytes[i] + bytes[i + 1] + bytes[i + 2];
            }
            expect(
              (now - before).abs() / before,
              lessThan(0.06),
              reason: '$ms',
            );
          }
          last = bytes;
        }
        for (var place = 0; place < 3; place++) {
          // Never bare: some of a head is always there...
          expect(least[place], greaterThan(0.05), reason: '$place $back');
          // ...and it is thin for a blink at most (under five frames).
          expect(longestThin[place], lessThan(80), reason: '$place $back');
        }
      }
    });
  });

  testWidgets('one circle after another: the left has changed before the '
      'right begins, and is settled while the right is still changing; on '
      'the way back it is the other way round', (tester) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      final (a, width, _) = await _raster(size);
      final (b, _, _) = await _raster(size, turn: _second);
      // Around each side head's eyes and nose: how far two pictures are
      // apart there.
      double off(Uint8List one, Uint8List other, double cx) {
        var sum = 0;
        var n = 0;
        for (var y = 60; y < 90; y++) {
          for (var x = cx.round() - 14; x < cx.round() + 14; x++) {
            final i = ((y + 8) * width + x + 8) * 4;
            sum +=
                (one[i] - other[i]).abs() +
                (one[i + 1] - other[i + 1]).abs() +
                (one[i + 2] - other[i + 2]).abs();
            n += 3;
          }
        }
        return sum / n / 255;
      }

      const left = 45.4;
      const right = 242.6;
      // The control: the two arrangements differ there.
      expect(off(a, b, left), greaterThan(0.1));
      expect(off(a, b, right), greaterThan(0.1));

      for (final back in [false, true]) {
        Future<Uint8List> at(double part) async =>
            (await _raster(
              size,
              turn: _Turn(back ? 1 - part : part, back: back),
            )).$1;
        final from = back ? b : a;
        final to = back ? a : b;
        final (first, last) = back ? (right, left) : (left, right);
        // A third of the way: the first circle's old face is gone; the
        // last circle has not begun (but for a gradient's dither).
        final early = await at(0.36);
        expect(off(early, from, first), greaterThan(0.08), reason: '$back');
        expect(off(early, from, last), lessThan(0.004), reason: '$back');
        // Nearly two thirds: the first circle is settled on its new face;
        // the last is in the middle of its change.
        final late = await at(0.62);
        expect(off(late, to, first), lessThan(0.02), reason: '$back');
        expect(off(late, from, last), greaterThan(0.05), reason: '$back');
        expect(off(late, to, last), greaterThan(0.05), reason: '$back');
        // The end: all of it the new faces.
        final end = await at(1);
        expect(off(end, to, first), lessThan(0.004), reason: '$back');
        expect(off(end, to, last), lessThan(0.004), reason: '$back');
      }
    });
  });

  // The kept heads.

  testWidgets('kept heads: at rest the kept drawings, the same picture as '
      'drawn from nothing; while anything moves, one image a head and '
      'hardly a gradient', (tester) async {
    await tester.runAsync(() async {
      const size = DatingFacesPainter.design;
      final heads = DatingFacesHeads();
      for (final turn in [0.0, 1.0]) {
        final at = AlwaysStoppedAnimation<double>(turn);
        final (plain, _, _) = await _raster(size, turn: at);
        final (kept, _, _) = await _raster(size, turn: at, heads: heads);
        var worst = 0;
        for (var i = 0; i < plain.length; i++) {
          final by = (plain[i] - kept[i]).abs();
          if (by > worst) worst = by;
        }
        expect(worst, lessThanOrEqualTo(2), reason: 'at rest, turn $turn');
      }
      // At rest no image is made.
      expect(heads.images, 0);

      DatingFacesPainter painter(double progress, double turn) =>
          DatingFacesPainter(
            progress: AlwaysStoppedAnimation<double>(progress),
            turn: AlwaysStoppedAnimation<double>(turn),
            palette: DatingFacesPalette.light,
            heads: heads,
            pixelRatio: 3,
          );
      // At rest: three kept drawings, nothing drawn again.
      var spy = _SpyCanvas();
      painter(1, 0).paint(spy, size);
      expect(spy.count(#drawPicture), 3);
      expect(spy.count(#drawImageRect), 0);
      expect(spy.calls.length, lessThan(100));

      // In a change and in the entrance: images, and a small fraction of
      // the calls drawing from nothing takes (763 at rest).
      for (final (progress, turn) in [(1.0, 0.2), (1.0, 0.5), (0.5, 0.0)]) {
        spy = _SpyCanvas();
        painter(progress, turn).paint(spy, size);
        expect(spy.count(#drawImageRect), inInclusiveRange(3, 6));
        expect(spy.count(#drawPicture), 0);
        expect(spy.count(#drawPath), 0, reason: 'no head drawn again');
        expect(spy.calls.length, lessThan(120));
        expect(spy.count(#saveLayer), 1);
        for (final paint in spy.paints) {
          expect(paint.maskFilter, isNull);
          expect(paint.imageFilter, isNull);
          expect(paint.colorFilter, isNull);
        }
      }
      // At most one image for each head at each of its two sizes.
      expect(heads.images, inInclusiveRange(3, 6));

      // The images make the same picture as the drawings, but for the
      // softness of an image's edge.
      final still = await _raster(size, turn: const _Turn(0.5));
      final moving = await _raster(size, turn: const _Turn(0.5), heads: heads);
      var sum = 0;
      for (var i = 0; i < still.$1.length; i++) {
        sum += (still.$1[i] - moving.$1[i]).abs();
      }
      expect(sum / still.$1.length / 255, lessThan(0.01));

      heads.release();
      expect(heads.images, 0);
      // Released, it makes them again when asked.
      painter(1, 0.5).paint(_SpyCanvas(), size);
      expect(heads.images, greaterThan(0));
      heads.dispose();
      expect(heads.images, 0);
      heads.dispose();
    });
  });

  // The cycle.

  testWidgets('the faces change on time: still through each hold, one '
      'second of change, there and back', (tester) async {
    await _pump(tester);
    await _arrive(tester);
    expect(_painter(tester).turn.value, 0);
    expect(_painter(tester).heads, isNotNull);

    // Nothing moves and nothing is scheduled through the hold.
    await tester.pump(_hold - const Duration(milliseconds: 300));
    expect(_painter(tester).turn.value, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);

    // Then the change: under way half a second in, done after a second.
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(_painter(tester).turn.value, closeTo(0.5, 0.05));
    expect(_painter(tester).turn.status, AnimationStatus.forward);
    expect(_painter(tester).heads!.images, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 500) + _aBit);
    expect(_painter(tester).turn.value, 1);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    // The second faces stay as long, then it goes back.
    await tester.pump(_hold - _change);
    expect(_painter(tester).turn.value, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(_change);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(_painter(tester).turn.value, closeTo(0.5, 0.05));
    expect(_painter(tester).turn.status, AnimationStatus.reverse);
    await tester.pump(const Duration(milliseconds: 500) + _aBit);
    expect(_painter(tester).turn.value, 0);

    // A rebuild from above in the middle of things changes nothing.
    await _pump(tester);
    expect(_painter(tester).turn.value, 0);
    expect(_painter(tester).progress.value, 1);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 1);
  });

  testWidgets('after ${DatingFacesArt.maxChanges} changes it rests on the '
      'first faces, with nothing running and no image kept', (tester) async {
    expect(DatingFacesArt.maxChanges, inInclusiveRange(2, 10));
    expect(DatingFacesArt.maxChanges.isEven, isTrue, reason: 'ends on first');
    // All of it is over within a minute.
    expect(
      (_hold + _change).inMilliseconds * DatingFacesArt.maxChanges,
      lessThan(60000),
    );
    await _pump(tester);
    await _arrive(tester);
    for (var i = 1; i <= DatingFacesArt.maxChanges; i++) {
      await _holdAndChange(tester);
      expect(_painter(tester).turn.value, i.isOdd ? 1 : 0, reason: 'change $i');
    }
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(_painter(tester).heads!.images, 0);
    // And there it stays.
    for (var i = 0; i < 6; i++) {
      await tester.pump(_hold + _change);
      expect(_painter(tester).turn.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    // pumpAndSettle comes back at once: nothing is left to settle.
    expect(await tester.pumpAndSettle(), 1);
  });

  testWidgets('pumpAndSettle settles while the faces are still due to '
      'change: a hold is a timer, not frames', (tester) async {
    await _pump(tester);
    // The entrance only: well under a second of frames.
    expect(await tester.pumpAndSettle(), lessThan(12));
    expect(_painter(tester).progress.value, 1);
    expect(_painter(tester).turn.value, 0);
    // Later a change is one more second of frames, and it settles again.
    await tester.pump(_hold);
    expect(await tester.pumpAndSettle(), inInclusiveRange(8, 14));
    expect(_painter(tester).turn.value, 1);
    // Taken away in the middle of a hold or of a change, it leaves no
    // timer and no ticker behind (the test would fail if it did).
    await tester.pump(_hold);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_painter(tester).turn.value, inExclusiveRange(0, 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_hold + _change);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('under Reduce Motion the faces never change: the first ones, '
      'still; and turning it on stops a cycle under way', (tester) async {
    await _pump(tester, reduceMotion: true);
    for (var i = 0; i < 4; i++) {
      await tester.pump(_hold + _change);
      expect(_painter(tester).turn.value, 0);
      expect(_painter(tester).progress.value, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    expect(_painter(tester).heads!.images, 0);

    // Turned off: it starts to change. Turned on on the second faces, or
    // in the middle of a change: the first faces at once, and still.
    await _pump(tester);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 1);
    await _pump(tester, reduceMotion: true);
    expect(_painter(tester).turn.value, 0);
    await tester.pump(_hold + _change);
    expect(_painter(tester).turn.value, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await _pump(tester);
    await tester.pump(_hold);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_painter(tester).turn.value, inExclusiveRange(0, 1));
    await _pump(tester, reduceMotion: true);
    expect(_painter(tester).turn.value, 0);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(_hold + _change);
    expect(_painter(tester).turn.value, 0);
  });

  testWidgets('where tickers are off (a tab not showing, a page under '
      'another) nothing changes; shown again, it changes again, with its '
      'changes to spend anew', (tester) async {
    await _pump(tester);
    await _arrive(tester);
    await _holdAndChange(tester);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 0);

    await _pump(tester, tickers: false);
    for (var i = 0; i < 4; i++) {
      await tester.pump(_hold + _change);
      expect(_painter(tester).turn.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    expect(_painter(tester).heads!.images, 0);

    await _pump(tester);
    // A whole hold from when it is shown again, then all its changes.
    await tester.pump(_hold - _aBit);
    expect(_painter(tester).turn.value, 0);
    await tester.pump(_aBit);
    await tester.pump();
    await tester.pump(_change + _aBit);
    expect(_painter(tester).turn.value, 1);
    for (var i = 2; i <= DatingFacesArt.maxChanges; i++) {
      await _holdAndChange(tester);
      expect(_painter(tester).turn.value, i.isOdd ? 1 : 0, reason: 'change $i');
    }
    await tester.pump(_hold + _change);
    expect(_painter(tester).turn.value, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('never shown, it never starts: tickers off from the first '
      'frame', (tester) async {
    await _pump(tester, tickers: false);
    await tester.pump(_hold + _change);
    await tester.pump(_hold + _change);
    expect(_painter(tester).turn.value, 0);
    expect(_painter(tester).progress.value, 0, reason: 'entrance waits too');
    expect(tester.binding.hasScheduledFrame, isFalse);
    // Shown: the entrance, then the cycle.
    await _pump(tester);
    await _arrive(tester);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 1);
  });

  testWidgets('under another page nothing changes; back on top, it does', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: const Scaffold(
          body: Align(alignment: Alignment.topCenter, child: DatingFacesArt()),
        ),
      ),
    );
    await _arrive(tester);
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('another page')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('another page'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.pump(_hold + _change);
      expect(_painter(tester).turn.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(_painter(tester).turn.value, 0);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 1);
  });

  testWidgets('scrolled out of view nothing changes and nothing runs; '
      'scrolled back, it changes after a whole hold', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            controller: scroll,
            child: const Column(
              children: [DatingFacesArt(), SizedBox(height: 2000)],
            ),
          ),
        ),
      ),
    );
    await _arrive(tester);
    // More than half of it off the top.
    scroll.jumpTo(100);
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.pump(_hold + _change);
      expect(_painter(tester).turn.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
    expect(_painter(tester).heads!.images, 0);
    // Scrolling about while it is still out of view starts nothing.
    scroll.jumpTo(400);
    await tester.pump();
    await tester.pump(_hold + _change);
    expect(_painter(tester).turn.value, 0);

    // Mostly back in view: a hold, then the change.
    scroll.jumpTo(40);
    await tester.pump();
    await tester.pump(_hold - _aBit);
    expect(_painter(tester).turn.value, 0);
    await tester.pump(_aBit);
    await tester.pump();
    await tester.pump(_change + _aBit);
    expect(_painter(tester).turn.value, 1);
  });

  testWidgets('with the app in the background nothing changes; a change '
      'under way is finished at once; back in front, it goes on', (
    tester,
  ) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await _pump(tester);
    await _arrive(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    for (var i = 0; i < 3; i++) {
      await tester.pump(_hold + _change);
      expect(_painter(tester).turn.value, 0);
    }
    expect(_painter(tester).heads!.images, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(_hold - _aBit);
    expect(_painter(tester).turn.value, 0);
    await tester.pump(_aBit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_painter(tester).turn.value, inExclusiveRange(0, 1));

    // Hidden half way through a change: at its end, no images kept.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(_painter(tester).turn.value, 1);
    expect(_painter(tester).heads!.images, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(_hold + _change);
    expect(_painter(tester).turn.value, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _holdAndChange(tester);
    expect(_painter(tester).turn.value, 0);
  });

  testWidgets('the middle of a change paints without error on a phone, a '
      'narrow phone and in the dark', (tester) async {
    for (final (width, brightness) in [
      (390.0, Brightness.light),
      (232.0, Brightness.light),
      (390.0, Brightness.dark),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, width: width, brightness: brightness);
      await _arrive(tester);
      await tester.pump(_hold);
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
      expect(_painter(tester).turn.value, 1);
      expect(
        tester.getSize(_paint).width,
        width < DatingFacesArt.maxHeight * 288 / 148
            ? width
            : closeTo(DatingFacesArt.maxHeight * 288 / 148, 1),
      );
    }
  });
}
