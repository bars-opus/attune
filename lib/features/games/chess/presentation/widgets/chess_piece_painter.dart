import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// The board's colours and the twelve pieces, drawn in code: flat
/// silhouettes in the games' tile style (white pieces white with an ink
/// outline, black pieces near ink with a white rim round them), no font
/// and no asset.

abstract final class ChessColors {
  static const Color light = Color(0xFFF3F6F6);
  static const Color dark = Color(0xFF7FBFC7);

  /// Over both squares of the last move.
  static const Color lastMove = Color(0x73FFC53D);

  /// Under the piece picked up.
  static const Color selected = Color(0xB3FFC53D);

  /// Where the piece picked up can go: a dot, or a ring round a capture.
  static const Color mark = Color(0x47111111);

  /// Under a king in check (with a ring: never said by colour alone).
  static const Color check = Color(0xFFE5484D);
}

/// Paints [piece] inside [box] (a square). Each piece is drawn in a 100 x
/// 100 box, y downward, and scaled to [box].
///
/// One set: every piece is one outline standing on the same rounded foot
/// (y 78 to 88), lit from the top left (a soft shade down its right
/// side), with a few inner lines of one weight.
void paintChessPiece(Canvas canvas, Rect box, ChessPiece piece) {
  final white = piece.side == ChessSide.white;
  final art = _art[piece.kind] ??= _PieceArt.of(piece.kind);
  final ink = white ? GameTheme.tileInk : GameTheme.tile;
  final fill = Paint()..color = white ? GameTheme.tile : _blackFace;
  final depth = Paint()..color = white ? _whiteShade : GameTheme.tileInk;
  final outline =
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..strokeWidth = white ? 3.6 : 1.2
        ..color = GameTheme.tileInk;
  final detail =
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..strokeWidth = white ? 3 : 2.4
        ..color = ink;
  final detailFill = Paint()..color = ink;

  canvas
    ..save()
    ..clipRect(box)
    ..translate(box.left, box.top)
    ..scale(box.width / 100, box.height / 100);

  if (!white) {
    // A black piece's light rim lies outside its outline, under it: on a
    // light square the piece keeps its whole shape.
    final rim =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 6
          ..color = GameTheme.tile;
    canvas.drawPath(art.body, rim);
    for (final bead in art.beads) {
      canvas.drawPath(bead, rim);
    }
  }

  // The face: the depth colour, then the piece's own colour over it, moved
  // toward the light, so the depth is left along the far edge.
  canvas
    ..drawPath(art.body, depth)
    ..save()
    ..clipPath(art.body)
    ..drawPath(art.lit, fill)
    ..restore()
    ..drawPath(art.body, outline);
  for (final bead in art.beads) {
    canvas
      ..drawPath(bead, fill)
      ..drawPath(bead, outline);
  }
  canvas
    ..drawPath(art.lines, detail)
    ..drawPath(art.dots, detailFill)
    ..restore();
}

/// The shade down the far side of a white piece.
const Color _whiteShade = Color(0xFFD3DBDE);

/// A black piece's face: a little off the ink, which is its shade.
const Color _blackFace = Color(0xFF2E3237);

/// How far a piece's own colour is moved over its shade, toward the light.
const Offset _lit = Offset(-5.5, -2);

/// The six drawings, made once.
final Map<ChessKind, _PieceArt> _art = {};

/// One kind's drawing in the 100 x 100 box: its outline, the beads that sit
/// on it (each outlined on its own), its inner lines and its dots.
class _PieceArt {
  _PieceArt(this.body, {this.beads = const [], Path? lines, Path? dots})
    : lit = body.shift(_lit),
      lines = lines ?? Path(),
      dots = dots ?? Path();

  factory _PieceArt.of(ChessKind kind) => switch (kind) {
    ChessKind.pawn => _pawn(),
    ChessKind.rook => _rook(),
    ChessKind.bishop => _bishop(),
    ChessKind.queen => _queen(),
    ChessKind.king => _king(),
    ChessKind.knight => _knight(),
  };

  final Path body;

  /// [body], moved toward the light.
  final Path lit;
  final List<Path> beads;
  final Path lines;
  final Path dots;

  static Path _circle(double x, double y, double r) =>
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

  static _PieceArt _pawn() {
    final body =
        _Half(50, 28)
          // The head, a ball.
          ..curve(56.9, 28, 62.5, 33.6, 62.5, 40.5)
          ..curve(62.5, 44.6, 60.5, 48.4, 57.2, 50.7)
          // The collar under it.
          ..curve(61.5, 50.9, 65.5, 52, 65.5, 54.6)
          ..curve(65.5, 57.2, 62, 58.2, 58, 58.2)
          // The skirt, out to the foot.
          ..curve(58.5, 66, 62, 72.5, 68, 78)
          ..foot(23);
    return _PieceArt(body.close());
  }

  static _PieceArt _rook() {
    final body =
        _Half(50, 19)
          // Three merlons.
          ..to(55, 19)
          ..to(55, 26.5)
          ..to(63.5, 26.5)
          ..to(63.5, 19)
          ..to(75, 19)
          ..to(75, 34.5)
          // In under the top, down the wall, and out to the foot.
          ..curve(75, 38.5, 68.5, 39.5, 66, 42.5)
          ..to(67.5, 67)
          ..curve(68, 72.5, 70, 76, 73, 78)
          ..foot(27);
    return _PieceArt(
      body.close(),
      lines:
          Path()
            ..moveTo(27, 35)
            ..lineTo(73, 35)
            ..moveTo(34.5, 68.5)
            ..lineTo(65.5, 68.5),
    );
  }

  static _PieceArt _bishop() {
    final body =
        _Half(50, 11.5)
          // The ball on top.
          ..curve(53, 11.5, 55.2, 13.7, 55.2, 16.5)
          ..curve(55.2, 18.5, 54.2, 20.1, 52.8, 20.9)
          // The mitre.
          ..curve(59.5, 25, 66.5, 32.5, 66.5, 41)
          ..curve(66.5, 46.5, 62.5, 51, 57.5, 53.2)
          // The collar.
          ..curve(62, 53.2, 66.5, 54.2, 66.5, 56.8)
          ..curve(66.5, 59.6, 62.5, 60.6, 58.5, 60.6)
          // The skirt.
          ..curve(59, 68, 63, 73.5, 69.5, 78)
          ..foot(27);
    return _PieceArt(
      body.close(),
      // The cut in the mitre.
      lines:
          Path()
            ..moveTo(57, 29.5)
            ..lineTo(48.5, 41),
    );
  }

  /// A king's and a queen's waist band and lower body, from where the head
  /// ends (about x 69, y 62).
  static void _waist(_Half half) {
    half
      ..curve(72, 62.3, 73.5, 63.6, 73.5, 65.4)
      ..curve(73.5, 67.6, 71.5, 68.6, 68.5, 68.6)
      ..curve(69, 72.5, 71, 76, 74, 78)
      ..foot(28.5);
  }

  static _PieceArt _queen() {
    final body =
        _Half(50, 23)
          // The coronet: five points.
          ..to(57.5, 41.5)
          ..to(65.5, 25.5)
          ..to(71.5, 43.5)
          ..to(81, 31.5)
          ..to(69, 62);
    _waist(body);
    return _PieceArt(
      body.close(),
      beads: [
        _circle(50, 19, 4.8),
        _circle(34.5, 21.5, 4.4),
        _circle(65.5, 21.5, 4.4),
        _circle(18.5, 28, 4.4),
        _circle(81.5, 28, 4.4),
      ],
      lines:
          Path()
            ..moveTo(33.5, 61.5)
            ..lineTo(66.5, 61.5),
    );
  }

  static _PieceArt _king() {
    final body =
        _Half(53.3, 5.5)
          // The cross.
          ..to(53.3, 11.3)
          ..to(59.8, 11.3)
          ..to(59.8, 17.9)
          ..to(53.3, 17.9)
          ..to(53.3, 25)
          // The crown: its cap out to the brim, round the brim's corner,
          // and in down its side to the waist.
          ..curve(62, 25.5, 71, 28, 76.5, 32)
          ..curve(78.5, 33.5, 79, 35.5, 78.2, 37.5)
          ..to(69, 62);
    _waist(body);
    return _PieceArt(
      body.close(),
      // The brim's front edge, and the band.
      lines:
          Path()
            ..moveTo(25, 38)
            ..quadraticBezierTo(50, 47.5, 75, 38)
            ..moveTo(33.5, 61.5)
            ..lineTo(66.5, 61.5),
    );
  }

  /// The knight faces left: two ears, a long face down to a blunt muzzle,
  /// the jaw back to the throat, the chest out and down to the foot, and
  /// the mane's arch behind.
  static _PieceArt _knight() {
    final body =
        Path()
          ..moveTo(71.5, 78)
          // Up the back of the neck, over the mane to the poll.
          ..cubicTo(73, 70, 75.5, 62, 75, 52)
          ..cubicTo(74, 37, 66.5, 25, 55.5, 20)
          // The ears.
          ..lineTo(51, 9.5)
          ..lineTo(46.5, 18.5)
          ..lineTo(41.5, 13)
          ..lineTo(39, 23)
          // The face, down to the nose.
          ..cubicTo(32, 28, 23.5, 37, 19, 45)
          // The muzzle.
          ..cubicTo(16.5, 50, 18, 57.5, 25, 58.5)
          // Under the jaw to the throat.
          ..cubicTo(31, 59.5, 38.5, 57, 43.5, 50.5)
          // The chest.
          ..cubicTo(41, 58, 30.5, 63, 30.5, 76)
          ..lineTo(30.5, 78)
          // The foot.
          ..lineTo(26.5, 78)
          ..cubicTo(24.6, 78, 23, 79.6, 23, 81.5)
          ..lineTo(23, 84.5)
          ..cubicTo(23, 86.4, 24.6, 88, 26.5, 88)
          ..lineTo(73.5, 88)
          ..cubicTo(75.4, 88, 77, 86.4, 77, 84.5)
          ..lineTo(77, 81.5)
          ..cubicTo(77, 79.6, 75.4, 78, 73.5, 78)
          ..close();
    return _PieceArt(
      body,
      // The mane's line.
      lines:
          Path()
            ..moveTo(57, 29)
            ..cubicTo(64.5, 37, 67.5, 52, 64, 70),
      dots: _circle(37, 33.5, 2.5),
    );
  }
}

/// An outline that is the same both sides of the piece's middle (x 50):
/// its right half is given from the top down, and the left half follows it
/// back up.
class _Half {
  _Half(double x, double y) : _start = Offset(x, y);

  final Offset _start;

  /// Each a straight line (its end) or a curve (two handles and its end).
  final List<List<Offset>> _parts = [];

  void to(double x, double y) => _parts.add([Offset(x, y)]);

  void curve(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) => _parts.add([Offset(x1, y1), Offset(x2, y2), Offset(x, y)]);

  /// The foot every piece stands on, [half] wide each side of the middle:
  /// out along its top, round its corners and in along the ground.
  void foot(double half) {
    const r = 3.5, k = 1.6;
    final x = 50 + half;
    to(x - r, 78);
    curve(x - k, 78, x, 78 + k, x, 78 + r);
    to(x, 88 - r);
    curve(x, 88 - k, x - k, 88, x - r, 88);
  }

  Path close() {
    Offset over(Offset p) => Offset(100 - p.dx, p.dy);
    final path = Path()..moveTo(_start.dx, _start.dy);
    for (final part in _parts) {
      if (part.length == 1) {
        path.lineTo(part[0].dx, part[0].dy);
      } else {
        path.cubicTo(
          part[0].dx,
          part[0].dy,
          part[1].dx,
          part[1].dy,
          part[2].dx,
          part[2].dy,
        );
      }
    }
    final last = over(_parts.last.last);
    path.lineTo(last.dx, last.dy);
    for (var i = _parts.length - 1; i >= 0; i--) {
      final part = _parts[i];
      final end = over(i == 0 ? _start : _parts[i - 1].last);
      if (part.length == 1) {
        path.lineTo(end.dx, end.dy);
      } else {
        final a = over(part[1]), b = over(part[0]);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
      }
    }
    return path..close();
  }
}

/// One piece at a size, for sheets, rows and pickers. Says nothing: what it
/// stands for is said by what holds it.
class ChessPieceMark extends StatelessWidget {
  const ChessPieceMark({super.key, required this.piece, required this.size});

  final ChessPiece piece;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _PiecePainter(piece)),
    ),
  );
}

class _PiecePainter extends CustomPainter {
  const _PiecePainter(this.piece);

  final ChessPiece piece;

  @override
  void paint(Canvas canvas, Size size) =>
      paintChessPiece(canvas, Offset.zero & size, piece);

  @override
  bool shouldRepaint(_PiecePainter old) => old.piece != piece;
}
