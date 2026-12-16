import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show lerpDouble;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/widgets.dart';

/// What the games' drawn scenes share: the widget that hosts a painted
/// scene and its one slow clock, where the scene's subject sits in a box of
/// any shape, and the handful of shapes every scene draws (a glow, a soft
/// shadow, a sparkle, a heart, a slab seen from above).
///
/// A scene is a [GameArtPainter] in the game's own folder; it is given to
/// `GameDefinition.artworkBuilder` through [GameArtScene].

/// Builds a scene's painter around the scene's clock.
typedef GameArtPainterBuilder = CustomPainter Function(Animation<double> time);

/// Hosts one painted scene, filling the box it is given.
///
/// [animate] true runs one slow clock, 0 to 1 over [period] and round
/// again, which repaints the painter and nothing else. False holds the
/// clock at 0: a still frame. Decorative: it has no semantics of its own
/// (the caller wraps artwork in ExcludeSemantics).
class GameArtScene extends StatefulWidget {
  const GameArtScene({
    super.key,
    required this.animate,
    required this.painter,
    this.period = const Duration(seconds: 16),
  });

  final bool animate;
  final GameArtPainterBuilder painter;

  /// One turn of the clock. Every movement in a scene is a whole number of
  /// cycles of it, so the loop has no seam.
  final Duration period;

  @override
  State<GameArtScene> createState() => _GameArtSceneState();
}

class _GameArtSceneState extends State<GameArtScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(GameArtScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) _clock.duration = widget.period;
    if (oldWidget.animate != widget.animate ||
        oldWidget.period != widget.period) {
      _sync();
    }
  }

  void _sync() {
    if (widget.animate) {
      _clock.repeat();
    } else {
      _clock
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final painter = widget.painter(_clock);
    if (painter is GameArtPainter) {
      painter.focusShift = GameArtFocusShift.of(context);
    }
    return RepaintBoundary(
      child: CustomPaint(painter: painter, size: Size.infinite),
    );
  }
}

/// Moves the subject of every scene under it this far down its box (a
/// page whose panel sits well below the subject: the invite, owner
/// 2026-12-13). Only the subject moves: the box, and the grid drawn over
/// all of it, stay put. Zero where there is none.
class GameArtFocusShift extends InheritedWidget {
  const GameArtFocusShift({
    super.key,
    required this.shift,
    required super.child,
  });

  final double shift;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameArtFocusShift>()?.shift ??
      0;

  @override
  bool updateShouldNotify(GameArtFocusShift oldWidget) =>
      oldWidget.shift != shift;
}

/// Where a scene's subject sits in the box it is drawn in.
///
/// The same scene is a hub card (words on a dark fade over its lower part),
/// the top of a game's page, and a 64 px thumbnail. So the subject keeps to
/// the upper part of a large box, and fills a small one.
@immutable
class GameArtFrame {
  const GameArtFrame._(this.size, this.focus, this.unit);

  /// [focusShift] moves the subject down the box (GameArtFocusShift); a
  /// thumbnail ignores it.
  factory GameArtFrame(Size size, {double focusShift = 0}) {
    final shorter = size.shortestSide;
    if (shorter < smallBelow) {
      return GameArtFrame._(size, size.center(Offset.zero), shorter * 0.8);
    }
    // The subject sits a little above the middle: on a card, clear of the
    // words; on a page, clear of the panel that comes up over the foot. A
    // box taller than it is wide keeps it higher still, as more of that box
    // is under the card's words.
    final tall = ((size.height / size.width - 1) / 0.3).clamp(0.0, 1.0);
    final focus = Offset(
      size.width / 2,
      size.height * lerpDouble(0.38, 0.35, tall)! + focusShift,
    );
    final unit = math.min(size.width * 0.74, size.height * 0.58);
    return GameArtFrame._(size, focus, unit);
  }

  /// A box with a side shorter than this is a thumbnail.
  static const double smallBelow = 140;

  final Size size;

  /// The middle of the subject.
  final Offset focus;

  /// The subject's size: it keeps within about this much, each way, around
  /// [focus]. Every length in a scene is a fraction of it.
  final double unit;

  /// A thumbnail: the subject alone, drawn large, with nothing fine.
  bool get small => size.shortestSide < smallBelow;

  /// A point [dx] and [dy] units from the focus.
  Offset at(double dx, double dy) => focus + Offset(dx, dy) * unit;
}

/// A scene: paints over the game's gradient, which is already drawn.
abstract class GameArtPainter extends CustomPainter {
  GameArtPainter({required this.theme, required this.time})
    : super(repaint: time);

  final GameTheme theme;

  /// How far the subject is moved down its box: set by [GameArtScene] from
  /// [GameArtFocusShift]. Zero almost everywhere.
  double focusShift = 0;

  /// The scene's clock, 0 to 1 and round again. Held at 0 when still.
  final Animation<double> time;

  /// A sine wave of [cycles] whole turns per turn of the clock, from -1 to
  /// 1. [phase] is in turns. A whole number of cycles keeps the loop
  /// seamless.
  double wave(int cycles, [double phase = 0]) =>
      math.sin((time.value * cycles + phase) * 2 * math.pi);

  /// Draws the scene. The canvas is clipped to the box.
  void paintScene(Canvas canvas, GameArtFrame frame);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.isFinite) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    paintScene(canvas, GameArtFrame(size, focusShift: focusShift));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GameArtPainter oldDelegate) =>
      oldDelegate.theme.primary != theme.primary ||
      oldDelegate.time != time ||
      oldDelegate.focusShift != focusShift;
}

/// [color] mixed toward white by [amount].
Color gameArtLighten(Color color, double amount) =>
    Color.lerp(color, const Color(0xFFFFFFFF), amount)!;

/// [color] mixed toward black by [amount].
Color gameArtDarken(Color color, double amount) =>
    Color.lerp(color, const Color(0xFF000000), amount)!;

/// A round glow, [color] at its middle to nothing at its edge.
void gameArtGlow(
  Canvas canvas,
  Offset center,
  double radius,
  Color color, {
  double squash = 1,
}) {
  if (radius <= 0) return;
  final rect = Rect.fromCenter(
    center: center,
    width: radius * 2,
    height: radius * 2 * squash,
  );
  canvas.drawOval(
    rect,
    Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.45),
          color.withValues(alpha: 0),
        ],
        stops: const [0, 0.45, 1],
      ).createShader(rect),
  );
}

/// A soft shadow: [path] blurred, in [color].
void gameArtShadow(Canvas canvas, Path path, Color color, double blur) {
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(0.5, blur)),
  );
}

/// The light every scene shares: a lift of the game's colour behind the
/// subject, a faint beam of light from the top left, and the corners let
/// down a little, so the subject sits in a lit room, not on a flat fill.
void gameArtBackdrop(
  Canvas canvas,
  GameArtFrame frame,
  GameTheme theme, {
  Color? glow,
  double glowSize = 1.15,
}) {
  final size = frame.size;
  final rect = Offset.zero & size;
  final light = glow ?? gameArtLighten(theme.primary, 0.42);

  if (!frame.small) {
    // A beam from the top left.
    final beam =
        Path()
          ..moveTo(-size.width * 0.1, -size.height * 0.05)
          ..lineTo(size.width * 0.5, -size.height * 0.05)
          ..lineTo(size.width * 1.1, size.height * 0.95)
          ..lineTo(size.width * 0.35, size.height * 1.05)
          ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light.withValues(alpha: 0.22), light.withValues(alpha: 0)],
          stops: const [0, 0.75],
        ).createShader(rect),
    );
  }

  gameArtGlow(
    canvas,
    frame.focus,
    frame.unit * glowSize,
    light.withValues(alpha: 0.62),
  );

  // The corners, let down.
  canvas.drawRect(
    rect,
    Paint()
      ..shader = RadialGradient(
        center: Alignment(0, frame.focus.dy / size.height * 2 - 1),
        radius: 1.05,
        colors: [
          const Color(0x00000000),
          gameArtDarken(theme.deep, 0.35).withValues(alpha: 0.42),
        ],
        stops: const [0.55, 1],
      ).createShader(rect),
  );
}

/// Gives [path] thickness: its side, drawn from [offset] under it up to
/// just beneath it, [sideLow] at the bottom to [side] at the top. The
/// caller then draws the face itself over it.
void gameArtExtrude(
  Canvas canvas,
  Path path,
  Offset offset,
  Color side, [
  Color? sideLow,
]) {
  final length = offset.distance;
  if (length <= 0) return;
  final layers = (length / 1.25).ceil().clamp(1, 14);
  final paint = Paint();
  for (var i = layers; i >= 1; i--) {
    final f = i / layers;
    paint.color = Color.lerp(side, sideLow ?? side, f)!;
    canvas.save();
    canvas.translate(offset.dx * f, offset.dy * f);
    canvas.drawPath(path, paint);
    canvas.restore();
  }
}

/// Runs [draw] with the canvas moved to [center] and turned as a flat
/// thing held in the air is: [turnZ] in the plane, [turnY] about its
/// upright axis (a card mid-flip). Its far edge is drawn smaller, by an
/// eye [distance] pixels away.
void gameArtTurned(
  Canvas canvas, {
  required Offset center,
  required double distance,
  required VoidCallback draw,
  double turnZ = 0,
  double turnY = 0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.transform(
    (Matrix4.identity()
          ..setEntry(3, 2, 1 / distance)
          ..rotateZ(turnZ)
          ..rotateY(turnY))
        .storage,
  );
  draw();
  canvas.restore();
}

/// A four-point sparkle, [radius] from its middle to a tip.
void gameArtSparkle(
  Canvas canvas,
  Offset center,
  double radius,
  Color color, {
  double turn = 0,
}) {
  if (radius <= 0.2) return;
  final path = Path();
  const waist = 0.16;
  for (var i = 0; i < 4; i++) {
    final a = turn + i * math.pi / 2;
    final tip = center + Offset(math.sin(a), -math.cos(a)) * radius;
    final b = a + math.pi / 4;
    final inner = center + Offset(math.sin(b), -math.cos(b)) * radius * waist;
    if (i == 0) {
      path.moveTo(tip.dx, tip.dy);
    } else {
      path.lineTo(tip.dx, tip.dy);
    }
    path.lineTo(inner.dx, inner.dy);
  }
  path.close();
  gameArtGlow(canvas, center, radius * 1.3, color.withValues(alpha: 0.35));
  canvas.drawPath(path, Paint()..color = color);
}

/// A faint grid over the game's colour, like squared paper underneath,
/// lined up on the subject.
void gameArtGrid(Canvas canvas, GameArtFrame frame) {
  final step = frame.unit * 0.1;
  final line =
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.09)
        ..strokeWidth = math.max(0.6, frame.unit * 0.004);
  final ox = frame.focus.dx % step;
  final oy = frame.focus.dy % step;
  for (var x = ox; x < frame.size.width; x += step) {
    canvas.drawLine(Offset(x, 0), Offset(x, frame.size.height), line);
  }
  for (var y = oy; y < frame.size.height; y += step) {
    canvas.drawLine(Offset(0, y), Offset(frame.size.width, y), line);
  }
}

/// A wire paperclip [length] long, its middle at [at], turned by [turn]:
/// the wire in [wire] with a thinner [shine] down it, and a soft shadow.
void gameArtPaperclip(
  Canvas canvas,
  Offset at,
  double length, {
  required Color wire,
  required Color shine,
  double turn = -0.12,
}) {
  final ch = length;
  final cw = ch * 0.294; // the outer loop's width
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn);

  // The wire: up the outside, round the top, down to the bottom loop,
  // round it, and up the inside to the inner end.
  final r1 = cw / 2;
  final r3 = cw * 0.2;
  final path =
      Path()
        ..moveTo(-r3, ch * 0.08)
        ..lineTo(-r3, ch * 0.52)
        ..arcToPoint(Offset(r3, ch * 0.52), radius: Radius.circular(r3))
        ..lineTo(r3, -ch * 0.3)
        ..arcToPoint(
          Offset(-r1 + cw * 0.08, -ch * 0.3),
          radius: Radius.circular(r1 * 0.9),
          clockwise: false,
        )
        ..lineTo(-r1 + cw * 0.08, ch * 0.6)
        ..arcToPoint(
          Offset(r1, ch * 0.6),
          radius: Radius.circular(r1 * 0.96),
          clockwise: false,
        )
        ..lineTo(r1, -ch * 0.18);
  final thick = cw * 0.11;
  Paint stroke(double width, Color color) =>
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color;
  // Its shadow: the wire blurred.
  canvas
    ..drawPath(
      path.shift(Offset(ch * 0.018, ch * 0.047)),
      stroke(thick, const Color(0xFF000000).withValues(alpha: 0.25))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, ch * 0.024),
    )
    ..drawPath(path, stroke(thick, wire))
    ..drawPath(path, stroke(thick * 0.45, shine))
    ..restore();
}

/// A heart [width] wide around [center].
Path gameArtHeart(Offset center, double width) {
  Offset p(double x, double y) => center + Offset(x, y) * width;
  final path = Path();
  void cubic(Offset a, Offset b, Offset c) =>
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
  final foot = p(0, 0.46);
  path.moveTo(foot.dx, foot.dy);
  cubic(p(-0.2, 0.3), p(-0.5, 0.1), p(-0.5, -0.17));
  cubic(p(-0.5, -0.36), p(-0.37, -0.47), p(-0.24, -0.47));
  cubic(p(-0.12, -0.47), p(-0.03, -0.4), p(0, -0.29));
  cubic(p(0.03, -0.4), p(0.12, -0.47), p(0.24, -0.47));
  cubic(p(0.37, -0.47), p(0.5, -0.36), p(0.5, -0.17));
  cubic(p(0.5, 0.1), p(0.2, 0.3), foot);
  return path..close();
}

/// A flat surface seen from above and to one side: a board, a tile, a card
/// lying down.
///
/// A point on it is `origin + ax * x + ay * y`, and lifted off it by `z`
/// screen pixels. [ax] and [ay] are one step along the surface's own two
/// directions, as they fall on the screen.
@immutable
class GameArtPlane {
  const GameArtPlane({
    required this.origin,
    required this.ax,
    required this.ay,
  });

  /// A surface turned [turn] radians and tipped away from the eye, its
  /// far-to-near depth squashed to [squash], with steps of [step] pixels,
  /// and the point ([cx], [cy]) of it at [center].
  factory GameArtPlane.tipped({
    required Offset center,
    required double step,
    double turn = 0,
    double squash = 0.64,
    double cx = 0,
    double cy = 0,
  }) {
    final c = math.cos(turn), s = math.sin(turn);
    final ax = Offset(c, s * squash) * step;
    final ay = Offset(-s, c * squash) * step;
    return GameArtPlane(origin: center - ax * cx - ay * cy, ax: ax, ay: ay);
  }

  final Offset origin;
  final Offset ax;
  final Offset ay;

  Offset at(double x, double y, [double z = 0]) =>
      origin + ax * x + ay * y - Offset(0, z);

  /// Runs [draw] with the canvas laid on the surface, [z] pixels above it:
  /// what [draw] draws in the surface's own steps lands where it would on
  /// the screen.
  void on(Canvas canvas, double z, VoidCallback draw) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy - z);
    canvas.transform(
      Float64List.fromList([
        ax.dx, ax.dy, 0, 0, //
        ay.dx, ay.dy, 0, 0, //
        0, 0, 1, 0, //
        0, 0, 0, 1, //
      ]),
    );
    draw();
    canvas.restore();
  }

  /// A slab [depth] pixels thick whose top, [shape] in the surface's steps,
  /// is [z] pixels above the surface: its sides from [sideLow] at the
  /// bottom to [side] under the top, then the top in [top].
  void slab(
    Canvas canvas,
    RRect shape, {
    required Paint top,
    required Color side,
    Color? sideLow,
    double z = 0,
    double depth = 0,
  }) {
    if (depth > 0) {
      final layers = (depth / 1.25).ceil().clamp(1, 14);
      final paint = Paint();
      for (var i = layers; i >= 1; i--) {
        final f = i / layers;
        paint.color = Color.lerp(side, sideLow ?? side, f)!;
        on(canvas, z - depth * f, () => canvas.drawRRect(shape, paint));
      }
    }
    on(canvas, z, () => canvas.drawRRect(shape, top));
  }
}
