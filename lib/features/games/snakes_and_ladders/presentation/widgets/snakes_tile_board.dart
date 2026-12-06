import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_tile_paint.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The board's colours. Each is drawn on a white tile, and none is told by
/// its hue alone: a ladder is two rails with rungs, a snake one curve with a
/// head, the viewer's token a disc and the partner's a diamond, and every
/// stroke and token has a dark edge under its colour.
abstract final class SnakesColors {
  static const Color ladder = Color(0xFF178A4F);
  static const Color snake = Color(0xFFE5484D);
  static const Color you = Color(0xFFFFC53D);
  static const Color partner = GameColors.snakesAndLadders;
  static const Color edge = GameTheme.tileInk;
}

/// A token between squares.
@immutable
class SnakesMovingToken {
  const SnakesMovingToken({required this.mine, required this.motion});

  /// The viewer's token; false: the partner's.
  final bool mine;
  final SnakesFeatureMotion motion;
}

/// The squares that carry a numeral on a board [side] wide: under 400, 1,
/// every multiple of 10, and both ends of every ladder and snake; from 400,
/// all hundred.
Set<int> snakesNumberedSquares(SnakesBoard board, double side) {
  if (side >= 400) return {for (var i = 1; i <= kSnakesCells; i++) i};
  bool onBoard(int square) => square >= 1 && square <= kSnakesCells;
  return {
    1,
    for (var i = 10; i <= kSnakesCells; i += 10) i,
    for (final entry in [...board.ladders.entries, ...board.snakes.entries])
      ...[entry.key, entry.value].where(onBoard),
  };
}

// ---- The painting, shared by the board, the sample and the token marks.

/// The tiles of a square board of [perRow] x [perRow] squares, [pitch] each.
void _paintTiles(Canvas canvas, double pitch, int perRow) {
  final inset = pitch * 0.04;
  final depth = pitch * 0.08;
  final face = pitch - 2 * inset - depth;
  for (var row = 0; row < perRow; row++) {
    for (var col = 0; col < perRow; col++) {
      paintGameTile(
        canvas,
        Rect.fromLTWH(col * pitch + inset, row * pitch + inset, face, face),
        color: GameTheme.tile,
        shadowColor: GameTheme.tileShadow,
        radius: pitch * 0.2,
        depth: depth,
      );
    }
  }
}

/// A tile's face, unpressed, for a square whose centre is [centre].
Rect _faceAround(Offset centre, double pitch) {
  final col = (centre.dx / pitch).floor();
  final row = (centre.dy / pitch).floor();
  final inset = pitch * 0.04;
  final face = pitch - 2 * inset - pitch * 0.08;
  return Rect.fromLTWH(col * pitch + inset, row * pitch + inset, face, face);
}

double _edgeWidth(double pitch) => math.max(1.0, pitch * 0.035);

/// Two rails either side of the line from [foot] to [top], and a rung about
/// every half a square along it (one at least): first all of it in the edge
/// colour, wider, then all of it in the ladder's.
void _paintLadder(Canvas canvas, Offset foot, Offset top, double pitch) {
  final along = top - foot;
  final length = along.distance;
  if (length == 0) return;
  final normal = Offset(-along.dy, along.dx) / length;
  final half = normal * (pitch * 0.14);
  final rungs = math.max(1, (length / (pitch * 0.5)).floor() - 1);
  final lines = <(Offset, Offset)>[
    (foot + half, top + half),
    (foot - half, top - half),
    for (var i = 1; i <= rungs; i++)
      (
        Offset.lerp(foot, top, i / (rungs + 1))! + half,
        Offset.lerp(foot, top, i / (rungs + 1))! - half,
      ),
  ];
  final core = math.max(2.0, pitch * 0.09);
  final edge = _edgeWidth(pitch);
  for (final (width, color) in [
    (core + 2 * edge, SnakesColors.edge),
    (core, SnakesColors.ladder),
  ]) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round;
    for (final (from, to) in lines) {
      canvas.drawLine(from, to, paint);
    }
  }
}

/// One curve through [points], head first: in the edge colour, wider, then
/// in the snake's; then the head, a disc on the first point, with one eye.
void _paintSnake(Canvas canvas, List<Offset> points, double pitch) {
  if (points.length < 2) return;
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (final point in points.skip(1)) {
    path.lineTo(point.dx, point.dy);
  }
  final body = math.max(3.0, pitch * 0.13);
  final edge = _edgeWidth(pitch);
  for (final (width, color) in [
    (body + 2 * edge, SnakesColors.edge),
    (body, SnakesColors.snake),
  ]) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }
  final head = points.first;
  final radius = pitch * 0.17;
  canvas.drawCircle(head, radius, Paint()..color = SnakesColors.edge);
  canvas.drawCircle(
    head,
    math.max(0.0, radius - edge),
    Paint()..color = SnakesColors.snake,
  );
  canvas.drawCircle(head, pitch * 0.04, Paint()..color = SnakesColors.edge);
}

/// How many points a snake's curve is drawn through.
const int _snakeSamples = 24;

/// How large two tokens on one square are drawn, as a share of one alone.
const double _sharedScale = 0.8;

/// A token's radius on a board of [pitch].
double _tokenRadius(double pitch) => pitch * 0.27;

/// How far a token reaches from its centre, its shadow included: left and
/// up, right, down.
({double before, double right, double below}) _tokenReach(
  bool mine,
  double pitch,
) {
  final r = _tokenRadius(pitch);
  final shape = mine ? r : r * 1.1;
  return (before: shape, right: shape + r * 0.11, below: shape + r * 0.18);
}

/// [centre] moved, if it must be, so the whole token and its shadow sit
/// inside a board of [size]. Only the start (square 0, in square 1's near
/// corner) is near enough an edge for this to move anything.
Offset _keepInside(Offset centre, bool mine, double pitch, Size size) {
  final reach = _tokenReach(mine, pitch);
  return Offset(
    centre.dx.clamp(
      reach.before,
      math.max(reach.before, size.width - reach.right),
    ),
    centre.dy.clamp(
      reach.before,
      math.max(reach.before, size.height - reach.below),
    ),
  );
}

/// The partner's diamond: a square of half-diagonal [half], turned 45
/// degrees, its corners rounded by [corner], centred on [centre].
Path _diamond(Offset centre, double half, double corner) {
  final side = half * math.sqrt2;
  final square = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset.zero, width: side, height: side),
    Radius.circular(math.max(0.0, corner)),
  );
  final turn = Matrix4.translationValues(centre.dx, centre.dy, 0)
    ..rotateZ(math.pi / 4);
  return (Path()..addRRect(square)).transform(turn.storage);
}

/// One token on [centre]: its rim's shape in the shadow colour, moved right
/// and down; the rim in the edge colour; the shape in its colour, inset by
/// the rim. A disc for the viewer, a diamond for the partner.
void _paintToken(
  Canvas canvas,
  Offset centre, {
  required bool mine,
  required double pitch,
}) {
  final r = _tokenRadius(pitch);
  final rim = math.max(1.5, pitch * 0.06);
  final shadow = Offset(r * 0.11, r * 0.18);
  final color = mine ? SnakesColors.you : SnakesColors.partner;
  if (mine) {
    canvas.drawCircle(
      centre + shadow,
      r,
      Paint()..color = GameTheme.tileShadow,
    );
    canvas.drawCircle(centre, r, Paint()..color = SnakesColors.edge);
    canvas.drawCircle(centre, math.max(0.0, r - rim), Paint()..color = color);
    return;
  }
  final half = r * 1.1;
  final corner = pitch * 0.04;
  canvas.drawPath(
    _diamond(centre + shadow, half, corner),
    Paint()..color = GameTheme.tileShadow,
  );
  canvas.drawPath(
    _diamond(centre, half, corner),
    Paint()..color = SnakesColors.edge,
  );
  // Inset by the rim on each side: the half-diagonal shrinks by rim * sqrt 2.
  canvas.drawPath(
    _diamond(centre, math.max(0.0, half - rim * math.sqrt2), corner - rim),
    Paint()..color = color,
  );
}

// ---- The board.

/// The numeral's style: [family] from the screen, so the board draws in the
/// app's font; never scaled with the text size, because the tile is not.
TextStyle _numeralStyle(double size, TextStyle family) => TextStyle(
  fontFamily: family.fontFamily,
  fontFamilyFallback: family.fontFamilyFallback,
  color: GameTheme.tileInk,
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.0,
);

/// How tall a digit's ink is, as a share of the font size: 0.71 in Roboto
/// (1456 of 2048 units), about 0.70 in the iOS system font. A numeral is
/// placed by its ink, not its text box, whose room above the digits would
/// sit it low on the face.
const double _digitHeight = 0.71;

/// The game's board: a 10x10 of white numbered tiles with the ladders and
/// snakes on them, and the two tokens.
///
/// Two painters, each in its own repaint boundary: the tiles, numerals,
/// ladders and snakes on one, which repaints only when the board or its size
/// changes; the tokens on the other, which repaints when a resting position
/// changes and each time [moving] notifies. One burst, always in the tree.
/// No square is a widget, and it takes no touch.
class SnakesTileBoard extends StatefulWidget {
  const SnakesTileBoard({
    super.key,
    required this.board,
    required this.mine,
    required this.theirs,
    this.moving,
    this.label,
    this.burstAt,
    this.burst = 0,
    this.burstColor = SnakesColors.ladder,
  });

  final SnakesBoard board;

  /// 0 to 100: where the viewer's token rests.
  final int mine;
  final int theirs;

  /// A token in motion: drawn where it says, in place of that token at rest.
  /// Each change repaints the token layer alone.
  final ValueListenable<SnakesMovingToken?>? moving;

  /// The board's one node for a screen reader. Null: no node.
  final String? label;

  /// Raise [burst] to play one burst in [burstColor] centred on square
  /// [burstAt].
  final int? burstAt;
  final int burst;
  final Color burstColor;

  /// Counts the numerals laid out, so a test can see they are not laid out
  /// on every paint.
  @visibleForTesting
  static int debugNumeralLayouts = 0;

  /// Counts the paints of the tiles' layer, so a test can see a token's
  /// frame does not repaint it.
  @visibleForTesting
  static int debugStillPaints = 0;

  /// Counts the paints of the tokens' layer: the control for
  /// [debugStillPaints].
  @visibleForTesting
  static int debugTokenPaints = 0;

  @override
  State<SnakesTileBoard> createState() => _SnakesTileBoardState();
}

class _SnakesTileBoardState extends State<SnakesTileBoard> {
  /// One laid-out numeral per numbered square, for one pitch and font. A new
  /// map whenever one is laid out or dropped, so the painter sees the change.
  Map<int, TextPainter> _numerals = {};
  double? _numeralsPitch;
  String? _numeralsFamily;
  List<String>? _numeralsFallback;

  @override
  void dispose() {
    _disposeNumerals(_numerals.values);
    _numerals = {};
    super.dispose();
  }

  static void _disposeNumerals(Iterable<TextPainter> numerals) {
    for (final numeral in numerals) {
      numeral.dispose();
    }
  }

  Map<int, TextPainter> _numeralsFor(
    double pitch,
    TextStyle family,
    Set<int> wanted,
  ) {
    // Keyed on what a numeral is drawn with: the size and the font. The
    // colour or weight around the board changes nothing.
    var kept = _numerals;
    if (_numeralsPitch != pitch ||
        _numeralsFamily != family.fontFamily ||
        !listEquals(_numeralsFallback, family.fontFamilyFallback)) {
      _disposeNumerals(kept.values);
      kept = const {};
      _numeralsPitch = pitch;
      _numeralsFamily = family.fontFamily;
      _numeralsFallback = family.fontFamilyFallback;
    }
    if (identical(kept, _numerals) && setEquals(kept.keys.toSet(), wanted)) {
      return _numerals;
    }
    final face = pitch - 2 * pitch * 0.04 - pitch * 0.08;
    final style = _numeralStyle(face * 0.34, family);
    final next = <int, TextPainter>{
      for (final square in wanted)
        square:
            kept[square] ??
            () {
              SnakesTileBoard.debugNumeralLayouts++;
              return TextPainter(
                text: TextSpan(text: '$square', style: style),
                textDirection: TextDirection.ltr,
                textScaler: TextScaler.noScaling,
              )..layout();
            }(),
    };
    _disposeNumerals(
      kept.entries.where((e) => !wanted.contains(e.key)).map((e) => e.value),
    );
    return _numerals = next;
  }

  @override
  Widget build(BuildContext context) {
    final family = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = _sideOf(constraints);
        final pitch = side / kSnakesPerRow;
        final size = Size.square(side);
        final numerals = _numeralsFor(
          pitch,
          family,
          side > 0 ? snakesNumberedSquares(widget.board, side) : const {},
        );
        final burstAt = widget.burstAt;
        final burstCentre =
            burstAt == null
                ? size.center(Offset.zero)
                : snakesCellCentre(burstAt, size);
        final burstSize = pitch * 4;
        final label = widget.label;

        // One shape of tree whatever the inputs: the burst keeps its State
        // and plays when it is raised in the same build as anything else.
        return SizedBox.square(
          dimension: side,
          child: Semantics(
            container: label != null,
            image: label != null,
            excludeSemantics: true,
            label: label,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _StillPainter(
                        board: widget.board,
                        pitch: pitch,
                        numerals: numerals,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _TokensPainter(
                        mine: widget.mine.clamp(0, kSnakesCells),
                        theirs: widget.theirs.clamp(0, kSnakesCells),
                        moving: widget.moving,
                        pitch: pitch,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: burstCentre.dx - burstSize / 2,
                  top: burstCentre.dy - burstSize / 2,
                  child: GameBurst(
                    count: widget.burst,
                    color: widget.burstColor,
                    size: burstSize,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static double _sideOf(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    if (width.isFinite && height.isFinite) return math.min(width, height);
    if (width.isFinite) return width;
    if (height.isFinite) return height;
    return 0;
  }
}

/// The tiles, the numerals, the ladders and the snakes.
class _StillPainter extends CustomPainter {
  _StillPainter({
    required this.board,
    required this.pitch,
    required this.numerals,
  });

  final SnakesBoard board;
  final double pitch;
  final Map<int, TextPainter> numerals;

  @override
  void paint(Canvas canvas, Size size) {
    SnakesTileBoard.debugStillPaints++;
    if (pitch <= 0) return;
    final board = Size.square(pitch * kSnakesPerRow);
    _paintTiles(canvas, pitch, kSnakesPerRow);

    bool onBoard(int square) => square >= 1 && square <= kSnakesCells;
    for (final MapEntry(key: foot, value: top) in this.board.ladders.entries) {
      if (!onBoard(foot) || !onBoard(top)) continue;
      _paintLadder(
        canvas,
        snakesCellCentre(foot, board),
        snakesCellCentre(top, board),
        pitch,
      );
    }
    for (final MapEntry(key: head, value: tail) in this.board.snakes.entries) {
      if (!onBoard(head) || !onBoard(tail) || head == tail) continue;
      _paintSnake(canvas, [
        for (var i = 0; i < _snakeSamples; i++)
          snakesFeaturePoint(
            SnakesFeatureMotion(
              from: head,
              to: tail,
              progress: i / (_snakeSamples - 1),
              movement: SnakesMovement.snake,
            ),
            board,
          ),
      ], pitch);
    }

    // The numerals last, each on a plate of the tile's white the size of its
    // ink and a pixel more: a ladder or snake passing its corner never cuts
    // one down to another number.
    for (final MapEntry(key: square, value: numeral) in numerals.entries) {
      final face = _faceAround(snakesCellCentre(square, board), pitch);
      final fontSize = face.width * 0.34;
      final baseline = numeral.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      // The digits' ink, not the text box, has its top left there.
      final inkTop = face.top + face.width * 0.08;
      final at = Offset(
        face.left + face.width * 0.10,
        inkTop - (baseline - _digitHeight * fontSize),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            at.dx,
            inkTop,
            numeral.width,
            _digitHeight * fontSize,
          ).inflate(1),
          const Radius.circular(2),
        ),
        Paint()..color = GameTheme.tile,
      );
      numeral.paint(canvas, at);
    }
  }

  @override
  bool shouldRepaint(_StillPainter old) =>
      old.pitch != pitch ||
      !identical(old.numerals, numerals) ||
      !mapEquals(old.board.ladders, board.ladders) ||
      !mapEquals(old.board.snakes, board.snakes);
}

/// The two tokens: the partner's, the viewer's, then the one in motion.
class _TokensPainter extends CustomPainter {
  _TokensPainter({
    required this.mine,
    required this.theirs,
    required this.moving,
    required this.pitch,
  }) : super(repaint: moving);

  final int mine;
  final int theirs;
  final ValueListenable<SnakesMovingToken?>? moving;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    SnakesTileBoard.debugTokenPaints++;
    if (pitch <= 0) return;
    final board = Size.square(pitch * kSnakesPerRow);
    final inMotion = moving?.value;
    // Shared is decided by where the tokens rest, so the one left behind
    // stays put while the other sets off, until the resting squares change.
    final shared = mine == theirs;
    final r = _tokenRadius(pitch);
    final small = pitch * _sharedScale;

    // On a shared square both are drawn smaller, the disc low left and the
    // diamond high right, so neither covers the other; kept inside the
    // board as a pair, so they keep their spacing.
    ({Offset centre, double pitch}) rest(int square, bool isMine) {
      final centre = snakesCellCentre(square, board);
      if (!shared) {
        return (
          centre: _keepInside(centre, isMine, pitch, board),
          pitch: pitch,
        );
      }
      final disc = centre + Offset(-r * 0.55, r * 0.5);
      final diamond = centre + Offset(r * 0.6, -r * 0.5);
      final moveDisc = _keepInside(disc, true, small, board) - disc;
      final moveDiamond = _keepInside(diamond, false, small, board) - diamond;
      Offset larger(Offset a, Offset b) => Offset(
        a.dx.abs() >= b.dx.abs() ? a.dx : b.dx,
        a.dy.abs() >= b.dy.abs() ? a.dy : b.dy,
      );
      return (
        centre: (isMine ? disc : diamond) + larger(moveDisc, moveDiamond),
        pitch: small,
      );
    }

    void paintAtRest(int square, bool isMine) {
      final at = rest(square, isMine);
      _paintToken(canvas, at.centre, mine: isMine, pitch: at.pitch);
    }

    if (inMotion?.mine != false) paintAtRest(theirs, false);
    if (inMotion?.mine != true) paintAtRest(mine, true);
    if (inMotion != null) {
      _paintToken(
        canvas,
        _keepInside(
          snakesFeaturePoint(inMotion.motion, board),
          inMotion.mine,
          pitch,
          board,
        ),
        mine: inMotion.mine,
        pitch: pitch,
      );
    }
  }

  @override
  bool shouldRepaint(_TokensPainter old) =>
      old.mine != mine ||
      old.theirs != theirs ||
      old.pitch != pitch ||
      !identical(old.moving, moving);
}

// ---- The words' marks and the landing page's hero.

/// A token's shape, for the words under the board: a disc for the viewer,
/// a diamond for the partner. One node, labelled by the caller.
class SnakesTokenMark extends StatelessWidget {
  const SnakesTokenMark({super.key, required this.mine, this.size = 16});

  final bool mine;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MarkPainter(mine)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.mine);

  final bool mine;

  @override
  void paint(Canvas canvas, Size size) {
    final box = size.shortestSide;
    if (box <= 0) return;
    // The board's token, scaled so the diamond and its shadow fill the box;
    // the disc is drawn at the same scale, as on the board.
    final r = box / 2.38;
    final pitch = r / 0.27;
    final reach = _tokenReach(mine, pitch);
    final centre = Offset(
      (box - reach.right + reach.before) / 2,
      (box - reach.below + reach.before) / 2,
    );
    _paintToken(canvas, centre, mine: mine, pitch: pitch);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.mine != mine;
}

/// The landing page's hero: a still 5x5 of tiles, numbered as the board is,
/// with one ladder (3 to 14), one snake (22 to 9), the viewer's disc on 7
/// and the partner's diamond on 17; no numerals. Drawn by the board's own
/// tile, ladder, snake and token painting. Takes no touch; one node,
/// SnakesStrings.sampleLabel.
class SnakesSample extends StatelessWidget {
  const SnakesSample({super.key, this.side = 168});

  final double side;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label: SnakesStrings.sampleLabel,
      child: SizedBox.square(
        dimension: side,
        child: const RepaintBoundary(
          child: CustomPaint(painter: _SamplePainter()),
        ),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  const _SamplePainter();

  static const int _perRow = 5;

  @override
  void paint(Canvas canvas, Size size) {
    // Paints to the box it is given, whatever side it was asked for.
    final side = size.shortestSide;
    final pitch = side / _perRow;
    if (pitch <= 0) return;

    // The sample's squares are the bottom-left 5x5 of a board twice its
    // side, so the board's own geometry places them and bends the snake.
    final board = Size.square(side * 2);
    final up = Offset(0, side);
    int onBoard(int square) {
      final index = square - 1;
      final row = index ~/ _perRow;
      final within = index % _perRow;
      final col = row.isEven ? within : _perRow - 1 - within;
      return row * kSnakesPerRow + (row.isEven ? col + 1 : kSnakesPerRow - col);
    }

    Offset centre(int square) => snakesCellCentre(onBoard(square), board) - up;

    _paintTiles(canvas, pitch, _perRow);
    _paintLadder(canvas, centre(3), centre(14), pitch);
    _paintSnake(canvas, [
      for (var i = 0; i < _snakeSamples; i++)
        snakesFeaturePoint(
              SnakesFeatureMotion(
                from: onBoard(22),
                to: onBoard(9),
                progress: i / (_snakeSamples - 1),
                movement: SnakesMovement.snake,
              ),
              board,
            ) -
            up,
    ], pitch);
    _paintToken(canvas, centre(17), mine: false, pitch: pitch);
    _paintToken(canvas, centre(7), mine: true, pitch: pitch);
  }

  @override
  bool shouldRepaint(_SamplePainter old) => false;
}
