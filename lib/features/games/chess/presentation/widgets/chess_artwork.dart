import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/feel/game_board_frame.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/widgets.dart';

/// The landing page's hero: White's king's-side corner of the start
/// position (files e to h, ranks 1 to 4) in the board's frame, the g1
/// knight picked up with its two dots, on f3 and h3. It takes no taps and
/// says nothing to a screen reader.
class ChessSample extends StatelessWidget {
  const ChessSample({super.key, required this.side});

  final double side;

  static final int _g1 = chessSquare8(file: 6, rank: 0);
  static final int _f3 = chessSquare8(file: 5, rank: 2);
  static final int _h3 = chessSquare8(file: 7, rank: 2);

  /// The outer side of a whole ChessBoard whose four files and four ranks
  /// fill [window]: its inside, less its own frame, is twice [window].
  static double _boardFor(double window) {
    double inner(double board) => board - 2 * GameBoardFrame.thickness(board);
    var low = 2 * window, high = 2 * window + 1;
    while (inner(high) < 2 * window) {
      high *= 2;
    }
    for (var i = 0; i < 40; i++) {
      final mid = (low + high) / 2;
      if (inner(mid) < 2 * window) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return high;
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox.square(
          dimension: side,
          child: GameBoardFrame(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final window = constraints.biggest.shortestSide;
                if (window <= 0) return const SizedBox.shrink();
                // A whole board, framed, of which the window shows the
                // bottom-right quarter: its own frame stays outside.
                final board = _boardFor(window);
                final band = GameBoardFrame.thickness(board);
                final unit = (board - 2 * band) / 8;
                final offset = band + 4 * unit;
                return ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: board,
                    maxWidth: board,
                    minHeight: board,
                    maxHeight: board,
                    child: Transform.translate(
                      offset: Offset(-offset, -offset),
                      child: ChessBoard(
                        position: ChessPosition.start,
                        viewer: ChessSide.white,
                        selected: _g1,
                        targets: {_f3, _h3},
                        coordinates: false,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Chess's scene (owner 2026-12-15): the game's cyan laid out in straight
/// checks, square to the box, and in the middle one flat cream knight
/// wearing a crown, the game's mark. No board in perspective, no light
/// beam, no words.
///
/// With [animate], the knight lifts a little and settles, a whole turn of
/// the scene's clock. Still, the clock's first frame.
Widget chessArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  return GameArtScene(
    animate: animate,
    painter: (time) => _ChessScenePainter(theme: theme, time: time),
  );
}

class _ChessScenePainter extends GameArtPainter {
  _ChessScenePainter({required super.theme, required super.time});

  /// The mark's cream, warm against the cyan.
  static const _cream = Color(0xFFFBF1DC);

  @override
  void paintScene(Canvas canvas, GameArtFrame frame) {
    final u = frame.unit;
    final small = frame.small;
    _checks(canvas, frame, small: small);

    // The mark: its 100 x 100 drawing, [side] tall, on the focus.
    final side = u * (small ? 1.05 : 0.95);
    final lift = (1 + wave(1, 0.75)) / 2 * side * 0.025;
    // As the other games: lower on the game's page (wider than tall).
    final page = ((frame.size.width / frame.size.height - 1.02) / 0.08).clamp(
      0.0,
      1.0,
    );
    final low = small ? 0.0 : 0.06 + 0.24 * page;
    final box = Rect.fromCenter(
      center: frame.at(0, low) - Offset(0, lift),
      width: side,
      height: side,
    );
    final mark = small ? _smallMark : _mark;
    canvas
      ..save()
      ..translate(box.left, box.top)
      ..scale(side / 100);
    // A soft shadow lifts it off the checks.
    gameArtShadow(
      canvas,
      mark.shift(Offset(1.5, 3 + lift / side * 100)),
      const Color(0xFF000000).withValues(alpha: 0.28),
      small ? 2 : 3,
    );
    canvas.drawPath(mark, Paint()..color = _cream);
    // The cuts, in the cyan under it: the eye, and on a large mark the
    // mane and the collar's line.
    final cut = Paint()..color = gameArtDarken(theme.primary, 0.2);
    if (!small) {
      canvas
        // The mane: one long cut down the neck, fine at both ends.
        ..drawPath(
          Path()
            ..moveTo(46, 32.5)
            ..cubicTo(36.5, 42, 34.5, 60, 42.5, 76)
            ..cubicTo(38.2, 60, 39.8, 43.5, 46, 32.5)
            ..close(),
          cut,
        )
        ..drawRRect(
          RRect.fromLTRBR(34.9, 82.4, 65.1, 84.6, const Radius.circular(1.1)),
          cut,
        );
    }
    canvas.drawCircle(const Offset(62.5, 38), small ? 3 : 2.5, cut);
    canvas.restore();
  }

  /// Straight checks over the game's gradient, lined up so the mark stands
  /// in the middle of four squares: every other square a little lighter,
  /// the rest a little darker.
  void _checks(Canvas canvas, GameArtFrame frame, {required bool small}) {
    final step = frame.unit * (small ? 0.16 : 0.11);
    final light =
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.10);
    final dark =
        Paint()..color = const Color(0xFF000000).withValues(alpha: 0.08);
    final x0 = frame.focus.dx - (frame.focus.dx / step).ceil() * step;
    final y0 = frame.focus.dy - (frame.focus.dy / step).ceil() * step;
    final cols = ((frame.size.width - x0) / step).ceil();
    final rows = ((frame.size.height - y0) / step).ceil();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        // Squares counted from the focus, so its four meet there.
        final i = ((x0 - frame.focus.dx) / step).round() + c;
        final j = ((y0 - frame.focus.dy) / step).round() + r;
        canvas.drawRect(
          Rect.fromLTWH(x0 + c * step, y0 + r * step, step, step),
          (i + j).isEven ? light : dark,
        );
      }
    }
  }

  /// The mark, made once: as drawn large, and as a thumbnail.
  static final Path _mark = _knightMark(small: false);
  static final Path _smallMark = _knightMark(small: true);

  /// The crowned knight, facing right, in a 100 x 100 box: the head and
  /// neck (the board's knight, turned round, without its ears), the collar
  /// and the foot, and a three-pointed crown on its head. [small] closes
  /// the cut between the crown's band and its points.
  static Path _knightMark({required bool small}) {
    final head =
        Path()
          ..moveTo(35, 80)
          // Up the back of the neck, over the crest to the poll.
          ..cubicTo(31, 72, 26.5, 62, 26.5, 51)
          ..cubicTo(26.5, 38, 31.5, 28, 43, 23)
          // The top of the head, under the crown.
          ..lineTo(57.5, 25.5)
          // The face, straight down to the nose.
          ..cubicTo(63, 28, 72, 37, 78.5, 45.5)
          // The muzzle's blunt end, the mouth (a small notch) and the chin.
          ..cubicTo(80.3, 47.9, 81.6, 50.4, 81.8, 53)
          ..lineTo(79.4, 54.4)
          ..lineTo(80.9, 56.2)
          ..cubicTo(79.6, 59, 76, 60.3, 73, 59.5)
          // Back under the jaw, round the cheek and up to the throat.
          ..lineTo(67.5, 57)
          ..cubicTo(63.5, 58.5, 58, 55.5, 54.5, 49.5)
          // The front of the neck: in under the throat, out over the chest.
          ..cubicTo(56.5, 60, 68, 64, 65.5, 80)
          ..close();
    final foot =
        Path()
          ..addRRect(RRect.fromLTRBR(30, 80, 70, 87, const Radius.circular(2)))
          ..addRRect(RRect.fromLTRBR(23, 87, 77, 96, const Radius.circular(3)));
    // The crown, drawn about the middle of its band's lower edge: the band,
    // and over it three points with a ball on each.
    final crown =
        Path()
          ..addRect(Rect.fromLTRB(-12.4, small ? -6.5 : -4.5, 12.4, 0))
          ..moveTo(-12.4, -5.9)
          ..lineTo(-14.6, -17.3)
          ..lineTo(-5.9, -11.3)
          ..lineTo(0, -20.5)
          ..lineTo(5.9, -11.3)
          ..lineTo(14.6, -17.3)
          ..lineTo(12.4, -5.9)
          ..close()
          ..addOval(
            Rect.fromCircle(center: const Offset(-14.8, -17.9), radius: 2.8),
          )
          ..addOval(
            Rect.fromCircle(center: const Offset(0, -21.3), radius: 2.8),
          )
          ..addOval(
            Rect.fromCircle(center: const Offset(14.8, -17.9), radius: 2.8),
          );
    // Seated on the head's top, tipped forward with it.
    final placed = crown.transform(
      (Matrix4.translationValues(50.6, 26.2, 0)..rotateZ(0.16)).storage,
    );
    return Path.combine(
      PathOperation.union,
      Path.combine(PathOperation.union, head, foot),
      placed,
    );
  }
}
