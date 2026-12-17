import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/platform/feel/game_board_frame.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/foundation.dart' show immutable, setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The square drawn at [row] (0 = top) and [col] (0 = left) for [viewer]:
/// each player sees their own pieces at the bottom.
int chessSquareAt({
  required int row,
  required int col,
  required ChessSide viewer,
}) =>
    viewer == ChessSide.white
        ? chessSquare8(file: col, rank: 7 - row)
        : chessSquare8(file: 7 - col, rank: row);

/// The square on [file] and [rank], both 0–7.
int chessSquare8({required int file, required int rank}) => rank * 8 + file;

/// A piece between two squares.
@immutable
class ChessMovingPiece {
  const ChessMovingPiece({
    required this.piece,
    required this.from,
    required this.to,
    required this.t,
    this.fading,
    this.alongside,
  });

  final ChessPiece piece;
  final int from, to;

  /// 0 at [from], 1 at [to].
  final double t;

  /// A captured piece going out, at opacity 1 - [t].
  final ({ChessPiece piece, int square})? fading;

  /// A second piece crossing with it, at the same [t]: castling's rook.
  final ({ChessPiece piece, int from, int to})? alongside;
}

/// A piece on its way down to its square in the board's entrance
/// ([ChessBoardIntro.dropped]).
@immutable
class ChessPieceDrop {
  const ChessPieceDrop({
    required this.lift,
    required this.scale,
    required this.opacity,
    required this.shadow,
  });

  /// Standing on its square, as a board at rest draws it.
  static const ChessPieceDrop rest = ChessPieceDrop(
    lift: 0,
    scale: 1,
    opacity: 1,
    shadow: 0,
  );

  /// Not in sight yet.
  static const ChessPieceDrop unseen = ChessPieceDrop(
    lift: 0,
    scale: 1,
    opacity: 0,
    shadow: 0,
  );

  /// How far over its square it is, in squares.
  final double lift;

  /// Its size: over 1 while it is still in the air, nearer the eye.
  final double scale;

  final double opacity;

  /// The shadow it throws on its square, 0 to 1: it gathers as the piece
  /// comes down and is gone a moment after it has landed.
  final double shadow;

  bool get atRest => lift == 0 && scale == 1 && opacity == 1 && shadow == 0;
}

/// The board's entrance when the game opens (owner 2026-12-15), as shares
/// of one run of [length]: the frame comes up, the squares are laid in a
/// wave from the viewer's near left corner to the far right one, then the
/// pieces are set down where they stand -- the pawns first, left to right,
/// then the rooks, the knights, the bishops, the queens, and the kings
/// last, each with a soft shadow that goes as it lands and a ring that
/// spreads from a king's square. The last move's squares, the piece picked
/// up, check and the dots come in only once every piece stands. A board
/// given no run, or one at its end, is drawn exactly as it always was.
///
/// As SnakesBoardIntro. It goes by where a piece stands, not by the start
/// position: a game opened again part-way is set down as it is.
abstract final class ChessBoardIntro {
  static const Duration length = Duration(milliseconds: _ms);

  /// The whole entrance, in milliseconds; every time below is one of these.
  static const int _ms = 1300;

  /// The frame scales and fades in, over the first 300 ms.
  static const Interval frame = Interval(
    0,
    300 / _ms,
    curve: Curves.easeOutCubic,
  );

  /// How much of the square drawn at [row] (0 = top) and [col] (0 = left)
  /// is laid: each over 200 ms, a diagonal 16 ms after the one before, the
  /// near left corner from 80 ms; all laid by 504 ms.
  static double laid(double t, int row, int col) => Curves.easeOutCubic
      .transform(_span(t, 80 + 16.0 * ((7 - row) + col), _laying));

  static const double _laying = 200;

  /// When a piece of [kind] drawn in [col] (0 = left) leaves the hand: the
  /// pawns from 400 ms, each column 14 ms after the one to its left; then
  /// the back row from its corners in, to the king.
  static double _dropsAt(ChessKind kind, int col) => switch (kind) {
    ChessKind.pawn => 400 + 14.0 * col,
    ChessKind.rook => 540,
    ChessKind.knight => 600,
    ChessKind.bishop => 660,
    ChessKind.queen => 740,
    ChessKind.king => 820,
  };

  /// How long it falls: the queen and the king from higher.
  static double _falls(ChessKind kind) => switch (kind) {
    ChessKind.queen => 270,
    ChessKind.king => 300,
    _ => 240,
  };

  /// After it lands: a small hop, and its shadow goes.
  static const double _settling = 150;

  /// When a piece of [kind] in [col] touches its square, in milliseconds.
  static double landsAt(ChessKind kind, int col) =>
      _dropsAt(kind, col) + _falls(kind);

  /// A piece of [kind] drawn in [col] at [t]: it falls faster as it comes
  /// (from 0.34 of a square up, the queen 0.41, the king 0.46: little
  /// enough that a piece of the far row stays over the frame), a little
  /// large and faint at first, then hops once, barely, and stands.
  static ChessPieceDrop dropped(double t, ChessKind kind, int col) {
    final from = _dropsAt(kind, col);
    final fall = _span(t, from, _falls(kind));
    if (fall <= 0) return ChessPieceDrop.unseen;
    final grand = switch (kind) {
      ChessKind.king => 1.0,
      ChessKind.queen => 0.55,
      _ => 0.0,
    };
    if (fall < 1) {
      // Still to fall: all of it at first, none as it lands.
      final left = 1 - fall * fall;
      return ChessPieceDrop(
        lift: (0.34 + 0.12 * grand) * left,
        scale: 1 + (0.16 + 0.08 * grand) * left,
        opacity: (fall / 0.4).clamp(0.0, 1.0),
        shadow: fall,
      );
    }
    final settle = _span(t, from + _falls(kind), _settling);
    if (settle >= 1) return ChessPieceDrop.rest;
    return ChessPieceDrop(
      lift:
          (0.07 + 0.05 * grand) * math.sin(settle * math.pi) * (1 - settle),
      scale: 1,
      opacity: 1,
      shadow: 1 - Curves.easeOut.transform(settle),
    );
  }

  /// The ring from a king's square as it lands, 0 to 1 over 180 ms; 0
  /// before, and once it has gone.
  static double crowned(double t) {
    final ring = _span(t, landsAt(ChessKind.king, 0), 180);
    return ring >= 1 ? 0 : ring;
  }

  /// The last move's squares, the piece picked up, check, the dots and the
  /// rings fade in over the last 160 ms: every piece stands by then.
  static double marks(double t) =>
      Curves.easeOut.transform(_span(t, _ms - 160, 160));

  /// How far [t] (0 to 1 of the whole) is through the [length] ms from
  /// [from].
  static double _span(double t, double from, double length) =>
      ((t * _ms - from) / length).clamp(0.0, 1.0);
}

/// The chess board in the games' printed frame: squares, marks, pieces and
/// one tap target per square, each named for a screen reader.
class ChessBoard extends StatelessWidget {
  const ChessBoard({
    super.key,
    required this.position,
    required this.viewer,
    this.selected,
    this.targets = const {},
    this.captures = const {},
    this.saidTargets,
    this.saidCaptures,
    this.lastMove,
    this.checkSquare,
    this.moving,
    this.onSquare,
    this.coordinates = true,
    this.intro,
  });

  final ChessPosition position;

  /// Whose side is at the bottom.
  final ChessSide viewer;

  /// The piece picked up.
  final int? selected;

  /// Where the picked-up piece can go: dots on [targets], rings on
  /// [captures].
  final Set<int> targets, captures;

  /// What a screen reader says the picked-up piece can do ("Move knight to
  /// f3"), when it is not what is drawn: "Show where pieces can go" off
  /// hides the dots and rings, never the words. Null: [targets] and
  /// [captures].
  final Set<int>? saidTargets, saidCaptures;

  final ({int from, int to})? lastMove;
  final int? checkSquare;
  final ChessMovingPiece? moving;

  /// Null: the board takes no taps and offers no buttons.
  final ValueChanged<int>? onSquare;

  final bool coordinates;

  /// The board's entrance: one run from 0 to 1, see [ChessBoardIntro].
  /// Null, or at 1: at rest. Only the drawing moves: every square is in
  /// its place, named and tappable, from the first frame.
  final Animation<double>? intro;

  /// The tap target of [square], for tests.
  static Key squareKey(int square) => ValueKey('chess-square-$square');

  @override
  Widget build(BuildContext context) {
    final mover = selected == null ? null : position.at(selected!)?.kind;
    // The frame comes up as GameBoardFrame's own landing does (from 0.92,
    // fading in), but drawn here: its fade drops what is under it from a
    // screen reader while it is clear, and the squares are named from the
    // first frame. One shape of tree at rest and arriving: at rest both
    // transitions are whole.
    final landing = (intro ?? kAlwaysCompleteAnimation).drive(
      CurveTween(curve: ChessBoardIntro.frame),
    );
    return FadeTransition(
      opacity: landing,
      alwaysIncludeSemantics: true,
      child: ScaleTransition(
        scale: landing.drive(Tween(begin: 0.92, end: 1.0)),
        child: _framed(mover),
      ),
    );
  }

  Widget _framed(ChessKind? mover) {
    return GameBoardFrame(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final unit = constraints.maxWidth / 8;
            return Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: _BoardPainter(
                        position: position,
                        viewer: viewer,
                        selected: selected,
                        targets: targets,
                        captures: captures,
                        lastMove: lastMove,
                        checkSquare: checkSquare,
                        moving: moving,
                        coordinates: coordinates,
                        intro: intro,
                      ),
                    ),
                  ),
                ),
                for (var row = 0; row < 8; row++)
                  for (var col = 0; col < 8; col++)
                    _target(context, row, col, unit, mover),
                if (moving != null)
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _MovingPainter(moving!, viewer),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _target(
    BuildContext context,
    int row,
    int col,
    double unit,
    ChessKind? mover,
  ) {
    final l = AppLocalizations.of(context)!;
    final square = chessSquareAt(row: row, col: col, viewer: viewer);
    final said = saidTargets ?? targets;
    final saidTaking = saidCaptures ?? captures;
    final reachable =
        mover != null &&
        (said.contains(square) || saidTaking.contains(square));
    final tap = onSquare;
    return Positioned(
      left: col * unit,
      top: row * unit,
      width: unit,
      height: unit,
      child: Semantics(
        key: squareKey(square),
        container: true,
        button: tap != null,
        sortKey: OrdinalSortKey(row * 8.0 + col),
        label: ChessStrings.squareLabel(l, 
          square: square,
          piece: position.at(square),
          selected: square == selected,
          inCheck: square == checkSquare,
          movingHere: reachable ? mover : null,
          capturesHere: reachable && saidTaking.contains(square),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tap == null ? null : () => tap(square),
        ),
      ),
    );
  }
}

Rect _squareRect(int square, ChessSide viewer, double unit) {
  final file = chessFile(square), rank = chessRank(square);
  final col = viewer == ChessSide.white ? file : 7 - file;
  final row = viewer == ChessSide.white ? 7 - rank : rank;
  return Rect.fromLTWH(col * unit, row * unit, unit, unit);
}

class _BoardPainter extends CustomPainter {
  const _BoardPainter({
    required this.position,
    required this.viewer,
    required this.selected,
    required this.targets,
    required this.captures,
    required this.lastMove,
    required this.checkSquare,
    required this.moving,
    required this.coordinates,
    this.intro,
  }) : super(repaint: intro);

  final ChessPosition position;
  final ChessSide viewer;
  final int? selected;
  final Set<int> targets, captures;
  final ({int from, int to})? lastMove;
  final int? checkSquare;
  final ChessMovingPiece? moving;
  final bool coordinates;

  /// The entrance ([ChessBoardIntro]). Null, or at 1: at rest.
  final Animation<double>? intro;

  static bool _isLight(int square) =>
      (chessFile(square) + chessRank(square)).isOdd;

  /// [color], [by] of the way in: itself at 1.
  static Color _faded(Color color, double by) =>
      by >= 1 ? color : color.withValues(alpha: color.a * by);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 8;
    Rect rect(int square) => _squareRect(square, viewer, unit);

    // Arriving: the squares, the marks and the pieces each as far in as
    // the entrance has them. At rest all of it is whole, drawn as ever.
    final t = intro?.value ?? 1.0;
    final arriving = t < 1;
    final marks = arriving ? ChessBoardIntro.marks(t) : 1.0;

    if (arriving) {
      _paintLaying(canvas, unit, t);
    } else {
      for (var square = 0; square < 64; square++) {
        canvas.drawRect(
          rect(square),
          Paint()
            ..color = _isLight(square) ? ChessColors.light : ChessColors.dark,
        );
      }
    }
    final last = lastMove;
    if (last != null && marks > 0) {
      final tint = Paint()..color = _faded(ChessColors.lastMove, marks);
      canvas
        ..drawRect(rect(last.from), tint)
        ..drawRect(rect(last.to), tint);
    }
    if (selected != null && marks > 0) {
      canvas.drawRect(
        rect(selected!),
        Paint()..color = _faded(ChessColors.selected, marks),
      );
    }
    if (checkSquare != null && marks > 0) {
      final box = rect(checkSquare!);
      canvas
        ..drawRect(
          box,
          Paint()..color = ChessColors.check.withValues(alpha: 0.55 * marks),
        )
        ..drawCircle(
          box.center,
          unit * 0.44,
          Paint()
            ..color = _faded(GameTheme.tileInk, marks)
            ..style = PaintingStyle.stroke
            ..strokeWidth = unit * 0.06,
        );
    }
    if (coordinates) _paintCoordinates(canvas, unit, arriving ? t : null);

    final hidden = {
      if (moving != null) moving!.from,
      if (moving?.fading != null) moving!.fading!.square,
      if (moving?.alongside != null) moving!.alongside!.from,
    };
    if (arriving) {
      _paintDropping(canvas, unit, t, hidden);
    } else {
      for (var square = 0; square < 64; square++) {
        final piece = position.at(square);
        if (piece == null || hidden.contains(square)) continue;
        paintChessPiece(canvas, rect(square), piece);
      }
    }

    if (marks <= 0) return;
    final dot = Paint()..color = _faded(ChessColors.mark, marks);
    for (final square in targets) {
      if (captures.contains(square)) continue;
      canvas.drawCircle(rect(square).center, unit * 0.16, dot);
    }
    final ring =
        Paint()
          ..color = _faded(ChessColors.mark, marks)
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * 0.09;
    for (final square in captures) {
      canvas.drawCircle(rect(square).center, unit * 0.44, ring);
    }
  }

  /// Where [square] is drawn: its row (0 = top) and column (0 = left).
  ({int row, int col}) _placeOf(int square) {
    final file = chessFile(square), rank = chessRank(square);
    return viewer == ChessSide.white
        ? (row: 7 - rank, col: file)
        : (row: rank, col: 7 - file);
  }

  /// The squares being laid ([ChessBoardIntro.laid]): each grows from its
  /// middle, round-cornered and faint at first, square and whole once
  /// laid. Then the ring from each king's square as the king lands.
  void _paintLaying(Canvas canvas, double unit, double t) {
    for (var square = 0; square < 64; square++) {
      final place = _placeOf(square);
      final laid = ChessBoardIntro.laid(t, place.row, place.col);
      if (laid <= 0) continue;
      final box = _squareRect(square, viewer, unit);
      final color = _isLight(square) ? ChessColors.light : ChessColors.dark;
      if (laid >= 1) {
        canvas.drawRect(box, Paint()..color = color);
        continue;
      }
      final side = unit * (0.35 + 0.65 * laid);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: box.center, width: side, height: side),
          Radius.circular(unit * 0.32 * (1 - laid)),
        ),
        Paint()..color = _faded(color, laid),
      );
    }
    final crowned = ChessBoardIntro.crowned(t);
    if (crowned <= 0) return;
    final spread = Curves.easeOutCubic.transform(crowned);
    final ring =
        Paint()
          ..color = ChessColors.selected.withValues(alpha: 0.8 * (1 - crowned))
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * (0.10 - 0.07 * crowned);
    for (var square = 0; square < 64; square++) {
      if (position.at(square)?.kind != ChessKind.king) continue;
      canvas.drawCircle(
        _squareRect(square, viewer, unit).center,
        unit * (0.36 + 0.5 * spread),
        ring,
      );
    }
  }

  /// The pieces being set down ([ChessBoardIntro.dropped]): every shadow
  /// first, then the pieces that stand, then the ones still in the air,
  /// over them. A piece is drawn by [paintChessPiece] alone, in a box that
  /// is larger and higher while it falls.
  void _paintDropping(Canvas canvas, double unit, double t, Set<int> hidden) {
    final drops = <({Rect box, ChessPiece piece, ChessPieceDrop drop})>[];
    for (var square = 0; square < 64; square++) {
      final piece = position.at(square);
      if (piece == null || hidden.contains(square)) continue;
      final drop = ChessBoardIntro.dropped(
        t,
        piece.kind,
        _placeOf(square).col,
      );
      if (drop.opacity <= 0) continue;
      drops.add((
        box: _squareRect(square, viewer, unit),
        piece: piece,
        drop: drop,
      ));
    }
    for (final (:box, piece: _, :drop) in drops) {
      if (drop.shadow <= 0) continue;
      // Under the foot: small and faint from high up, gathered as it lands.
      final reach = 0.55 + 0.45 * drop.shadow;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(box.center.dx, box.top + unit * 0.87),
          width: unit * 0.66 * reach,
          height: unit * 0.17 * reach,
        ),
        Paint()
          ..color = GameTheme.tileInk.withValues(alpha: 0.30 * drop.shadow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.035),
      );
    }
    for (final (:box, :piece, :drop) in drops) {
      if (drop.lift == 0 && drop.scale == 1 && drop.opacity >= 1) {
        paintChessPiece(canvas, box, piece);
      }
    }
    for (final (:box, :piece, :drop) in drops) {
      if (drop.lift == 0 && drop.scale == 1 && drop.opacity >= 1) continue;
      // Its foot stays over the middle of its square's bottom edge.
      final side = unit * drop.scale;
      final held = Rect.fromLTWH(
        box.center.dx - side / 2,
        box.bottom - side - unit * drop.lift,
        side,
        side,
      );
      if (drop.opacity < 1) {
        canvas.saveLayer(
          held,
          Paint()..color = Color.fromRGBO(0, 0, 0, drop.opacity),
        );
        paintChessPiece(canvas, held, piece);
        canvas.restore();
      } else {
        paintChessPiece(canvas, held, piece);
      }
    }
  }

  /// File letters along the viewer's bottom row (bottom right of each
  /// square), rank numbers up the viewer's left column (top left), in the
  /// other square colour, at a fixed size: text scale never moves them.
  ///
  /// [arriving]: where the entrance is; each comes in with its square.
  void _paintCoordinates(Canvas canvas, double unit, double? arriving) {
    final pad = unit * 0.06;
    double shown(int square) {
      if (arriving == null) return 1;
      // With the last of its square: no letter stands on bare ground.
      final place = _placeOf(square);
      final laid = ChessBoardIntro.laid(arriving, place.row, place.col);
      return ((laid - 0.85) / 0.15).clamp(0.0, 1.0);
    }

    for (var i = 0; i < 8; i++) {
      final file = viewer == ChessSide.white ? i : 7 - i;
      final bottom = chessSquare8(
        file: file,
        rank: viewer == ChessSide.white ? 0 : 7,
      );
      final fileBox = _squareRect(bottom, viewer, unit);
      final fileShown = shown(bottom);
      if (fileShown > 0) {
        final letter = _text(
          String.fromCharCode(0x61 + file),
          bottom,
          unit,
          fileShown,
        );
        letter.paint(
          canvas,
          fileBox.bottomRight -
              Offset(letter.width + pad, letter.height + pad * 0.5),
        );
        letter.dispose();
      }

      final rank = viewer == ChessSide.white ? i : 7 - i;
      final left = chessSquare8(
        file: viewer == ChessSide.white ? 0 : 7,
        rank: rank,
      );
      final rankBox = _squareRect(left, viewer, unit);
      final rankShown = shown(left);
      if (rankShown > 0) {
        final number = _text('${rank + 1}', left, unit, rankShown);
        number.paint(canvas, rankBox.topLeft + Offset(pad, pad * 0.5));
        number.dispose();
      }
    }
  }

  TextPainter _text(
    String text,
    int square,
    double unit, [
    double shown = 1,
  ]) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: unit * 0.22,
        height: 1,
        fontWeight: FontWeight.w700,
        color: _faded(
          _isLight(square) ? ChessColors.dark : ChessColors.light,
          shown,
        ),
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
  )..layout();

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.position != position ||
      old.viewer != viewer ||
      old.selected != selected ||
      !setEquals(old.targets, targets) ||
      !setEquals(old.captures, captures) ||
      old.lastMove != lastMove ||
      old.checkSquare != checkSquare ||
      old.moving?.from != moving?.from ||
      old.moving?.fading != moving?.fading ||
      old.moving?.alongside != moving?.alongside ||
      old.coordinates != coordinates ||
      !identical(old.intro, intro);
}

class _MovingPainter extends CustomPainter {
  const _MovingPainter(this.moving, this.viewer);

  final ChessMovingPiece moving;
  final ChessSide viewer;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 8;
    final fading = moving.fading;
    if (fading != null) {
      final box = _squareRect(fading.square, viewer, unit);
      canvas.saveLayer(
        box,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, (1 - moving.t).clamp(0.0, 1.0)),
      );
      paintChessPiece(canvas, box, fading.piece);
      canvas.restore();
    }
    final alongside = moving.alongside;
    if (alongside != null) {
      paintChessPiece(
        canvas,
        Rect.lerp(
          _squareRect(alongside.from, viewer, unit),
          _squareRect(alongside.to, viewer, unit),
          moving.t,
        )!,
        alongside.piece,
      );
    }
    final from = _squareRect(moving.from, viewer, unit);
    final to = _squareRect(moving.to, viewer, unit);
    paintChessPiece(canvas, Rect.lerp(from, to, moving.t)!, moving.piece);
  }

  @override
  bool shouldRepaint(_MovingPainter old) =>
      old.moving.t != moving.t ||
      old.moving.piece != moving.piece ||
      old.moving.from != moving.from ||
      old.moving.to != moving.to ||
      old.moving.alongside != moving.alongside ||
      old.viewer != viewer;
}
