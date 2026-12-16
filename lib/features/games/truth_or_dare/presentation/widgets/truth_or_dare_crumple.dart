import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The paper in the hand.
abstract final class TruthOrDareCrumple {
  /// Completes when the paper being crumpled now is balled up; null when
  /// none is. The next turn's envelopes wait on it, so they come in as
  /// the ball is thrown and not under a sheet still being squeezed.
  static Future<void>? inHand;
}

/// Balls up the paper drawn under [paper] (a [RepaintBoundary]'s key) and
/// throws it off the screen (owner 2026-12-13: Next round crumples the
/// round's paper, as before it goes in a bin).
///
/// The sheet is taken as a picture and drawn over the whole screen as a
/// mesh that is squeezed, twice, into a ball, its facets catching the
/// light; the ball is then tossed up and falls out past the bottom. The
/// caller hides the paper itself meanwhile.
///
/// The future completes when it is balled up, as the throw starts: the
/// game moves on then, and the throw flies over whatever comes next. It
/// owns itself from there: it leaves the screen when it has landed, or
/// with the screen if that goes first.
///
/// Null when there is nothing to crumple (no paper laid out, no overlay):
/// the caller moves on with the paper as it is.
Future<void>? crumpleTruthOrDarePaper(BuildContext context, GlobalKey paper) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final box = paper.currentContext?.findRenderObject();
  final stage = overlay?.context.findRenderObject();
  if (overlay == null ||
      box is! RenderRepaintBoundary ||
      !box.hasSize ||
      stage is! RenderBox) {
    return null;
  }
  final pixelRatio = MediaQuery.devicePixelRatioOf(context);
  ui.Image? picture;
  try {
    picture = box.toImageSync(pixelRatio: pixelRatio);
  } catch (_) {
    // Not painted yet, or no picture to be had: a blank sheet crumples.
  }
  final rect = box.localToGlobal(Offset.zero, ancestor: stage) & box.size;

  final balled = Completer<void>();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder:
        (context) => _Crumple(
          sheet: rect,
          picture: picture,
          pixelRatio: pixelRatio,
          onBalled: () {
            if (!balled.isCompleted) balled.complete();
          },
          onLanded: () {
            entry.remove();
            entry.dispose();
          },
        ),
  );
  overlay.insert(entry);
  final inHand = balled.future;
  TruthOrDareCrumple.inHand = inHand;
  inHand.whenComplete(() {
    if (identical(TruthOrDareCrumple.inHand, inHand)) {
      TruthOrDareCrumple.inHand = null;
    }
  });
  return inHand;
}

class _Crumple extends StatefulWidget {
  const _Crumple({
    required this.sheet,
    required this.picture,
    required this.pixelRatio,
    required this.onBalled,
    required this.onLanded,
  });

  /// Where the paper lies, in the overlay.
  final Rect sheet;

  /// The paper as drawn; null draws a blank sheet.
  final ui.Image? picture;
  final double pixelRatio;
  final VoidCallback onBalled;
  final VoidCallback onLanded;

  @override
  State<_Crumple> createState() => _CrumpleState();
}

class _CrumpleState extends State<_Crumple>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 1200);

  /// Balled up by here; thrown from here.
  static const double _balledAt = 0.54;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  )..addListener(_watch);

  /// Fixed: every paper crumples the same way.
  late final _CrumpleMesh _mesh = _CrumpleMesh(math.Random(7));

  bool _balled = false;

  @override
  void initState() {
    super.initState();
    _controller.forward().whenCompleteOrCancel(() {
      if (mounted) widget.onLanded();
    });
  }

  void _watch() {
    if (_balled || _controller.value < _balledAt) return;
    _balled = true;
    widget.onBalled();
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.picture?.dispose();
    // Gone before it was balled up: whoever waits on it moves on.
    if (!_balled) widget.onBalled();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomPaint(
            key: const Key('tod-crumple'),
            painter: _CrumplePainter(
              progress: _controller,
              balledAt: _balledAt,
              mesh: _mesh,
              sheet: widget.sheet,
              picture: widget.picture,
              pixelRatio: widget.pixelRatio,
            ),
          ),
        ),
      ),
    );
  }
}

/// What does not change while a sheet crumples: how its mesh is cut, and
/// where each corner of it ends up in the ball.
class _CrumpleMesh {
  _CrumpleMesh(math.Random random)
    : chance = Float32List.fromList([
        for (var i = 0; i < (columns + 1) * (rows + 1) * 6; i++)
          random.nextDouble(),
      ]);

  static const int columns = 8;
  static const int rows = 10;

  /// Six numbers a corner: where in the ball it goes (four), how soon it
  /// gives (one), and which way it buckles (one).
  final Float32List chance;

  double of(int column, int row, int which) =>
      chance[(row * (columns + 1) + column) * 6 + which];
}

class _CrumplePainter extends CustomPainter {
  _CrumplePainter({
    required this.progress,
    required this.balledAt,
    required this.mesh,
    required this.sheet,
    required this.picture,
    required this.pixelRatio,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final double balledAt;
  final _CrumpleMesh mesh;
  final Rect sheet;
  final ui.Image? picture;
  final double pixelRatio;

  /// The light: from above and a little to the left, towards the eye.
  static final List<double> _light = () {
    const x = -0.4, y = -0.6, z = 0.7;
    final length = math.sqrt(x * x + y * y + z * z);
    return [x / length, y / length, z / length];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    const columns = _CrumpleMesh.columns;
    const rows = _CrumpleMesh.rows;
    final value = progress.value;
    final crumple = (value / balledAt).clamp(0.0, 1.0);
    final thrown = ((value - balledAt) / (1 - balledAt)).clamp(0.0, 1.0);

    // Two squeezes of the hand: most of the way, then tight.
    final squeeze =
        crumple < 0.5
            ? 0.62 * Curves.easeOutCubic.transform(crumple / 0.5)
            : 0.62 +
                0.38 * Curves.easeInOutCubic.transform((crumple - 0.5) / 0.5);
    final creased = math.min(1.0, squeeze * 3.2);

    final short = math.min(sheet.width, sheet.height);
    final radius = short * 0.17;
    final depth = short * 0.07;
    final centre = sheet.center;

    // The throw: tossed up and to the side, turning, and down out past
    // the bottom of the screen.
    final fall = (size.height + radius * 3 - centre.dy) / 0.56;
    final flight = Offset(
      size.width * 0.34 * thrown,
      -0.44 * fall * thrown + fall * thrown * thrown,
    );
    final turn = 2.6 * thrown;
    final cosTurn = math.cos(turn);
    final sinTurn = math.sin(turn);
    final shrink = 1 - 0.12 * thrown;

    final xs = Float32List((columns + 1) * (rows + 1));
    final ys = Float32List(xs.length);
    final zs = Float32List(xs.length);
    for (var row = 0; row <= rows; row++) {
      for (var column = 0; column <= columns; column++) {
        final index = row * (columns + 1) + column;
        final u = column / columns * 2 - 1;
        final v = row / rows * 2 - 1;
        // The sheet's square onto the ball's round.
        final roundU = u * math.sqrt(1 - v * v / 2);
        final roundV = v * math.sqrt(1 - u * u / 2);
        final ballX =
            roundU * radius * (0.55 + 0.6 * mesh.of(column, row, 0)) +
            (mesh.of(column, row, 2) - 0.5) * radius * 0.7;
        final ballY =
            roundV * radius * (0.55 + 0.6 * mesh.of(column, row, 1)) +
            (mesh.of(column, row, 3) - 0.5) * radius * 0.7;
        // Some corners give sooner than others.
        final given =
            math.pow(squeeze, 0.7 + 0.8 * mesh.of(column, row, 4)).toDouble();
        final flatX = u * sheet.width / 2;
        final flatY = v * sheet.height / 2;
        var x = flatX + (ballX - flatX) * given;
        var y = flatY + (ballY - flatY) * given;
        final z = (mesh.of(column, row, 5) * 2 - 1) * depth * creased;
        if (thrown > 0) {
          final turnedX = (x * cosTurn - y * sinTurn) * shrink;
          y = (x * sinTurn + y * cosTurn) * shrink;
          x = turnedX;
        }
        xs[index] = centre.dx + flight.dx + x;
        ys[index] = centre.dy + flight.dy + y;
        zs[index] = z;
      }
    }

    // Each cell is two flat facets, cut one way or the other, each with
    // its own share of the light.
    const corners = columns * rows * 6;
    final positions = Float32List(corners * 2);
    final picturePoints = Float32List(corners * 2);
    final colours = Int32List(corners);
    var at = 0;
    void facet(int a, int b, int c) {
      final ux = xs[b] - xs[a], uy = ys[b] - ys[a], uz = zs[b] - zs[a];
      final vx = xs[c] - xs[a], vy = ys[c] - ys[a], vz = zs[c] - zs[a];
      var nx = uy * vz - uz * vy;
      var ny = uz * vx - ux * vz;
      var nz = ux * vy - uy * vx;
      // Turned over: its back faces the eye, a little duller.
      final back = nz < 0;
      if (back) {
        nx = -nx;
        ny = -ny;
        nz = -nz;
      }
      final length = math.sqrt(nx * nx + ny * ny + nz * nz);
      final lit =
          length == 0
              ? _light[2]
              : (nx * _light[0] + ny * _light[1] + nz * _light[2]) / length;
      final crumpled =
          (0.94 + 1.0 * (lit - _light[2])).clamp(0.58, 1.0) *
          (back ? 0.93 : 1.0);
      final shade = 1 + (crumpled - 1) * creased;
      final grey = (shade * 255).round().clamp(0, 255);
      final colour = 0xFF000000 | (grey << 16) | (grey << 8) | grey;
      for (final corner in [a, b, c]) {
        positions[at * 2] = xs[corner];
        positions[at * 2 + 1] = ys[corner];
        final column = corner % (columns + 1);
        final row = corner ~/ (columns + 1);
        picturePoints[at * 2] = column / columns * sheet.width * pixelRatio;
        picturePoints[at * 2 + 1] = row / rows * sheet.height * pixelRatio;
        colours[at] = colour;
        at++;
      }
    }

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final topLeft = row * (columns + 1) + column;
        final topRight = topLeft + 1;
        final bottomLeft = topLeft + columns + 1;
        final bottomRight = bottomLeft + 1;
        if ((row + column).isEven) {
          facet(topLeft, topRight, bottomLeft);
          facet(topRight, bottomRight, bottomLeft);
        } else {
          facet(topLeft, topRight, bottomRight);
          facet(topLeft, bottomRight, bottomLeft);
        }
      }
    }

    // The ball's own shadow, once there is a ball.
    if (squeeze > 0.3 && thrown < 1) {
      canvas.drawCircle(
        centre + flight + Offset(0, radius * 0.3),
        radius * 1.05,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, 0.3 * squeeze * squeeze)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }

    final picture = this.picture;
    final paint = Paint();
    if (picture == null) {
      paint.color = truthOrDarePaperColor;
    } else {
      paint
        ..shader = ui.ImageShader(
          picture,
          TileMode.clamp,
          TileMode.clamp,
          Matrix4.identity().storage,
        )
        ..filterQuality = FilterQuality.medium;
    }
    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      positions,
      textureCoordinates: picture == null ? null : picturePoints,
      colors: colours,
    );
    // The facets' light over the paper's own picture.
    canvas.drawVertices(vertices, BlendMode.modulate, paint);
    vertices.dispose();
  }

  @override
  bool shouldRepaint(_CrumplePainter old) =>
      old.sheet != sheet || old.picture != picture;
}
