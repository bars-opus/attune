import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_board_frame.dart';
import 'package:attune/features/games/platform/feel/game_burst.dart';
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

  /// The lines that rule the white sheet into squares: quiet enough that a
  /// ladder, a snake or a numeral always reads over them.
  static const Color grid = Color(0xFFD2D2D8);
}

/// A token between squares.
@immutable
class SnakesMovingToken {
  const SnakesMovingToken({required this.mine, required this.motion});

  /// The viewer's token; false: the partner's.
  final bool mine;
  final SnakesFeatureMotion motion;
}

/// The squares that carry a numeral on a board [side] wide: all hundred, at
/// every width (owner 2026-12-14; under 400 wide only some were numbered).
Set<int> snakesNumberedSquares(SnakesBoard board, double side) => {
  for (var i = 1; i <= kSnakesCells; i++) i,
};

/// The board landing when the game opens (owner 2026-12-14), as shares of
/// one run of [length]: the frame comes up, the lines rule themselves
/// across the sheet, the numbers count in from 1 along the path, the
/// ladders grow from their feet, the snakes slither up from under the
/// bottom edge, and the tokens come last. A board given no run, or one at
/// its end, is drawn exactly as it always was.
abstract final class SnakesBoardIntro {
  static const Duration length = Duration(milliseconds: _ms);

  /// The whole landing, in milliseconds; every time below is one of these.
  static const int _ms = 2600;

  /// The frame scales and fades in, over the first 380 ms.
  static const Interval frame = Interval(
    0,
    380 / _ms,
    curve: Curves.easeOutCubic,
  );

  /// Line [i] of the eleven each way: ruled over 266 ms, each 30 ms after
  /// the one before; all done by 722 ms.
  static double ruled(double t, int i) =>
      Curves.easeOutCubic.transform(_span(t, 152 + 30.4 * i, 266));

  /// Square [square]'s numeral is in: 1 at 456 ms, 100 at 988 ms.
  static bool numbered(double t, int square) =>
      t * _ms >= 456 + 532 * (square - 1) / (kSnakesCells - 1);

  /// Ladder [i] of [count]: grown over 304 ms, the first from 798 ms, the
  /// last from 988 ms.
  static double grown(double t, int i, int count) => Curves.easeOutCubic
      .transform(_span(t, 798 + 190 * _share(i, count), 304));

  /// Snake [i] of [count]: crawls in over 1100 ms, the first from 900 ms,
  /// the last from 1300 ms (in place by 2400 ms). Not eased here:
  /// [snakesCrawling] slows it as it settles.
  static double crawled(double t, int i, int count) =>
      _span(t, 900 + 400 * _share(i, count), 1100);

  /// The tokens fade in, over the last 300 ms.
  static const Interval tokens = Interval(2300 / _ms, 1, curve: Curves.easeOut);

  static double _share(int i, int count) => count <= 1 ? 0 : i / (count - 1);

  /// How far [t] (0 to 1 of the whole) is through the [length] ms from [from].
  static double _span(double t, double from, double length) =>
      ((t * _ms - from) / length).clamp(0.0, 1.0);
}

// ---- The painting, shared by the board, the sample and the token marks.

/// A square board of [perRow] x [perRow] squares, [pitch] each, flat
/// (owner 2026-12-14): one white sheet, square-cornered, ruled into squares
/// by straight lines down and across, the outer ones inside the sheet. Each
/// line is a thin fill rather than a stroke, so it never mixes with a
/// ladder's lines or a snake's curve.
/// [ruled] says how much of line i is drawn yet (the board landing); null:
/// all of every line.
void _paintTiles(
  Canvas canvas,
  double pitch,
  int perRow, {
  double Function(int i)? ruled,
}) {
  final side = pitch * perRow;
  canvas.drawRect(
    Offset.zero & Size.square(side),
    Paint()..color = GameTheme.tile,
  );
  final width = math.max(1.0, pitch * 0.03);
  final line = Paint()..color = SnakesColors.grid;
  double at(int i) => (i * pitch - width / 2).clamp(0.0, side - width);
  for (var i = 0; i <= perRow; i++) {
    final part = ruled?.call(i) ?? 1.0;
    if (part <= 0) continue;
    canvas.drawRect(Rect.fromLTWH(at(i), 0, width, side * part), line);
  }
  for (var i = 0; i <= perRow; i++) {
    final part = ruled?.call(i) ?? 1.0;
    if (part <= 0) continue;
    canvas.drawRect(Rect.fromLTWH(0, at(i), side * part, width), line);
  }
}

/// A numeral's font size on a square of [pitch]: a third of the face a
/// raised tile once had, so the numerals kept their size when the board
/// went flat.
double _numeralSize(double pitch) =>
    (pitch - 2 * pitch * 0.04 - pitch * 0.08) * 0.34;

/// Ladders and snakes are drawn in black alone, like a printed board
/// (owner 2026-12-14): told apart by their shapes, never by a colour.
const Color _featureInk = GameTheme.tileInk;

/// Two thin rails either side of the line from [foot] to [top], then close
/// rungs across them, about every fifth of a square (one at least). With
/// [grown] under 1 (the board landing) the rails reach only that share of
/// the way up, and only the rungs they have passed are drawn.
void _paintLadder(
  Canvas canvas,
  Offset foot,
  Offset top,
  double pitch, {
  double grown = 1,
}) {
  final along = top - foot;
  final length = along.distance;
  if (length == 0) return;
  final normal = Offset(-along.dy, along.dx) / length;
  final half = normal * (pitch * 0.13);
  final rails =
      Paint()
        ..color = _featureInk
        ..strokeWidth = math.max(1.0, pitch * 0.05)
        ..strokeCap = StrokeCap.butt;
  final reach = Offset.lerp(foot, top, grown)!;
  canvas
    ..drawLine(foot + half, reach + half, rails)
    ..drawLine(foot - half, reach - half, rails);
  final rungs = math.max(1, (length / (pitch * 0.18)).floor() - 1);
  final rung =
      Paint()
        ..color = _featureInk
        ..strokeWidth = math.max(1.0, pitch * 0.035)
        ..strokeCap = StrokeCap.butt;
  for (var i = 1; i <= rungs; i++) {
    if (i / (rungs + 1) > grown) break;
    final at = Offset.lerp(foot, top, i / (rungs + 1))!;
    canvas.drawLine(at + half, at - half, rung);
  }
}

/// A snake along [points], head first: a forked tongue out of the head, a
/// black body thick at the head and tapering to a point at the tail, the
/// head a black disc on the first point, and two white eyes.
void _paintSnake(Canvas canvas, List<Offset> points, double pitch) {
  if (points.length < 2) return;
  final n = points.length;
  final head = points.first;
  // Thinner 2026-12-14 (owner); the head stays wider than the neck.
  final radius = pitch * 0.13;

  Offset unit(Offset v) => v.distance == 0 ? Offset.zero : v / v.distance;
  final forward = unit(points[0] - points[1]);
  final across = Offset(-forward.dy, forward.dx);

  // The tongue, drawn first so the head covers its root.
  final base = head + forward * (radius * 0.9);
  final tip = base + forward * (pitch * 0.10);
  final fork = tip + forward * (pitch * 0.05);
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy)
      ..lineTo(tip.dx, tip.dy)
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((fork + across * (pitch * 0.035)).dx,
          (fork + across * (pitch * 0.035)).dy)
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((fork - across * (pitch * 0.035)).dx,
          (fork - across * (pitch * 0.035)).dy),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = _featureInk
      ..strokeWidth = math.max(1.0, pitch * 0.025)
      ..strokeCap = StrokeCap.butt,
  );

  // The body: each point pushed out either side by a half-width that
  // narrows from the head to nothing at the tail.
  final left = <Offset>[];
  final right = <Offset>[];
  for (var i = 0; i < n; i++) {
    final s = i / (n - 1);
    final tangent = unit(points[math.min(i + 1, n - 1)] - points[math.max(i - 1, 0)]);
    final normal = Offset(-tangent.dy, tangent.dx);
    final halfWidth = pitch * 0.10 * math.pow(1 - s, 0.6);
    left.add(points[i] + normal * halfWidth);
    right.add(points[i] - normal * halfWidth);
  }
  final body = Path()..moveTo(left.first.dx, left.first.dy);
  for (final point in [...left.skip(1), ...right.reversed]) {
    body.lineTo(point.dx, point.dy);
  }
  body.close();
  canvas
    ..drawPath(body, Paint()..color = _featureInk)
    ..drawCircle(head, radius, Paint()..color = _featureInk);

  // The eyes, a little forward of the head's centre.
  final eyes = Paint()..color = GameTheme.tile;
  for (final side in [1.0, -1.0]) {
    canvas.drawCircle(
      head + forward * (pitch * 0.035) + across * (pitch * 0.055 * side),
      pitch * 0.028,
      eyes,
    );
  }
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
  // Plain, like a printed board (owner 2026-12-14).
  fontWeight: FontWeight.w400,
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
    this.intro,
  });

  /// The board landing: one run from 0 to 1, see [SnakesBoardIntro]. Null,
  /// or at 1: the board at rest. The owner runs it (and skips it under
  /// Reduce Motion).
  final Animation<double>? intro;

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
  AppLocalizations get l => AppLocalizations.of(context)!;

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
    final style = _numeralStyle(_numeralSize(pitch), family);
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
                        intro: widget.intro,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  // The tokens come last as the board lands; at rest the
                  // fade is whole and costs nothing.
                  child: FadeTransition(
                    opacity: (widget.intro ?? kAlwaysCompleteAnimation).drive(
                      CurveTween(curve: SnakesBoardIntro.tokens),
                    ),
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
    this.intro,
  }) : super(repaint: intro);

  final SnakesBoard board;
  final double pitch;
  final Map<int, TextPainter> numerals;

  /// The board landing; null or at 1: at rest.
  final Animation<double>? intro;

  @override
  void paint(Canvas canvas, Size size) {
    SnakesTileBoard.debugStillPaints++;
    if (pitch <= 0) return;
    final board = Size.square(pitch * kSnakesPerRow);
    // Landing: every piece asks how far in it is. At rest (no run, or a run
    // at its end) every answer is "all of it" and nothing below differs
    // from a board that never moved: no clip, no save.
    final t = intro?.value ?? 1.0;
    final landing = t < 1;
    _paintTiles(
      canvas,
      pitch,
      kSnakesPerRow,
      ruled: landing ? (i) => SnakesBoardIntro.ruled(t, i) : null,
    );

    bool onBoard(int square) => square >= 1 && square <= kSnakesCells;
    final ladders = this.board.ladders.entries.toList();
    for (final (i, MapEntry(key: foot, value: top)) in ladders.indexed) {
      if (!onBoard(foot) || !onBoard(top)) continue;
      final grown =
          landing ? SnakesBoardIntro.grown(t, i, ladders.length) : 1.0;
      if (grown <= 0) continue;
      _paintLadder(
        canvas,
        snakesCellCentre(foot, board),
        snakesCellCentre(top, board),
        pitch,
        grown: grown,
      );
    }
    // A snake crawling in is under the bottom edge at first: kept to the
    // board, so it comes out of the edge and never crosses the frame.
    if (landing) {
      canvas
        ..save()
        ..clipRect(Offset.zero & board);
    }
    final snakes = this.board.snakes.entries.toList();
    for (final (i, MapEntry(key: head, value: tail)) in snakes.indexed) {
      if (!onBoard(head) || !onBoard(tail) || head == tail) continue;
      final crawled =
          landing ? SnakesBoardIntro.crawled(t, i, snakes.length) : 1.0;
      if (crawled <= 0) continue;
      final points = [
        for (var k = 0; k < _snakeSamples; k++)
          snakesFeaturePoint(
            SnakesFeatureMotion(
              from: head,
              to: tail,
              progress: k / (_snakeSamples - 1),
              movement: SnakesMovement.snake,
            ),
            board,
          ),
      ];
      _paintSnake(
        canvas,
        crawled < 1 ? snakesCrawling(points, crawled, board) : points,
        pitch,
      );
    }
    if (landing) canvas.restore();

    // The numerals last, each on a plate of the tile's white the size of its
    // ink and a pixel more: a ladder or snake passing its corner never cuts
    // one down to another number.
    for (final MapEntry(key: square, value: numeral) in numerals.entries) {
      if (landing && !SnakesBoardIntro.numbered(t, square)) continue;
      final centre = snakesCellCentre(square, board);
      final cell = Rect.fromLTWH(
        (centre.dx / pitch).floor() * pitch,
        (centre.dy / pitch).floor() * pitch,
        pitch,
        pitch,
      );
      final fontSize = _numeralSize(pitch);
      final baseline = numeral.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      // At the square's bottom left, like a printed board (owner
      // 2026-12-14): the digits sit on a line pitch * 0.08 above the
      // square's bottom, pitch * 0.08 in from its left.
      final inkBottom = cell.bottom - pitch * 0.08;
      final at = Offset(cell.left + pitch * 0.08, inkBottom - baseline);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            at.dx,
            inkBottom - _digitHeight * fontSize,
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
      !identical(old.intro, intro) ||
      !identical(old.numerals, numerals) ||
      !mapEquals(old.board.ladders, board.ladders) ||
      !mapEquals(old.board.snakes, board.snakes);
}

/// The board's thick frame, like a chess or ludo board's (owner 2026-12-14):
/// a thin white rim, so it stands off the dark game background, then a
/// black band, then [child] (the squares) inside, square-cornered. Takes
/// the largest square it is given; the squares get that less the band on
/// each side, so their geometry is their own and nothing inside changes.
class SnakesBoardFrame extends StatelessWidget {
  const SnakesBoardFrame({super.key, required this.child, this.intro});

  final Widget child;

  /// The board landing ([SnakesBoardIntro]): the frame scales up and fades
  /// in first. Null, or at 1: at rest.
  final Animation<double>? intro;

  /// The white rim's width, inside the band's.
  static const double rim = GameBoardFrame.rim;

  /// The whole border, rim included, on a board [side] wide: see
  /// [GameBoardFrame.thickness] (the squares keep the 280 a small phone
  /// needs).
  static double thickness(double side) => GameBoardFrame.thickness(side);

  /// The platform's printed frame (lifted there for Chess, 2026-12-14).
  @override
  Widget build(BuildContext context) => GameBoardFrame(
    intro: intro,
    introCurve: SnakesBoardIntro.frame,
    child: child,
  );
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
      // Hopping square to square, climbing its ladder, or sliding through
      // its snake (and smaller while inside it): owner 2026-12-14.
      _paintToken(
        canvas,
        _keepInside(
          snakesTokenPoint(inMotion.motion, board),
          inMotion.mine,
          pitch,
          board,
        ),
        mine: inMotion.mine,
        pitch: pitch * snakesTokenScale(inMotion.motion),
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
/// SnakesStrings.sampleLabel(l).
class SnakesSample extends StatelessWidget {
  const SnakesSample({super.key, this.side = 168});

  final double side;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label: SnakesStrings.sampleLabel(AppLocalizations.of(context)!),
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
