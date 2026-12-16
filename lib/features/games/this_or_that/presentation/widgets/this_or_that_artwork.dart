import 'dart:math' as math;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';

/// This or That's scene (owner 2026-12-11, after a photo of two playing
/// cards in the air): two cards, two choices. On each, a pointing hand in
/// the middle, the red one ("this") and the black one ("that") pointing at each
/// other, and in the corners the initial of its word in the
/// person's language. Plain white cards, no outline, a soft shadow; placed
/// and sized as Truth or Dare's envelopes, and a little lower on the
/// game's own page. No light beam or glow on the background.
Widget thisOrThatArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  final (thisLetter, thatLetter) = thisOrThatInitials(
    Localizations.maybeLocaleOf(context)?.languageCode,
  );
  // The app's own font for the corner letters.
  final font = Theme.of(context).textTheme.titleLarge?.fontFamily;
  return GameArtScene(
    animate: animate,
    painter:
        (time) => _CardsPainter(
          theme: theme,
          time: time,
          font: font,
          thisLetter: thisLetter,
          thatLetter: thatLetter,
        ),
  );
}

/// The game's two playing cards, as its art draws them and as the cards a
/// player chooses between are made: cream paper, "this" in red, "that" in
/// black.
const Color thisOrThatCardPaper = Color(0xFFFBF8F3);
const Color thisOrThatCardRed = Color(0xFFC8102E);
const Color thisOrThatCardBlack = Color(0xFF15151A);

/// The initials of "This" and "That" as the game is called in [language]
/// (owner 2026-12-11: the letters follow the language, as Truth or Dare's).
/// English for any language the app doesn't have.
(String, String) thisOrThatInitials(String? language) => switch (language) {
  'de' => ('D', 'D'), // Dies oder Das
  'es' => ('E', 'A'), // Esto o Aquello
  'fr' => ('C', 'C'), // Ceci ou Cela
  'it' => ('Q', 'Q'), // Questo o Quello
  'pt' => ('I', 'A'), // Isto ou Aquilo
  _ => ('T', 'T'),
};

class _CardsPainter extends GameArtPainter {
  _CardsPainter({
    required super.theme,
    required super.time,
    required this.font,
    required this.thisLetter,
    required this.thatLetter,
  });

  final String? font;
  final String thisLetter;
  final String thatLetter;

  static const _paper = thisOrThatCardPaper;
  static const _red = thisOrThatCardRed;
  static const _black = thisOrThatCardBlack;

  @override
  void paintScene(Canvas canvas, GameArtFrame frame) {
    final u = frame.unit;
    final small = frame.small;
    final width = (small ? 0.46 : 0.5) * u;
    final spread = small ? 0.16 : 0.2;
    // As Truth or Dare: lower on the page (wider than tall), not on cards.
    final page = ((frame.size.width / frame.size.height - 1.02) / 0.08).clamp(
      0.0,
      1.0,
    );
    final low = small ? 0.0 : 0.26 * page;

    // 36 Questions' faint grid behind (owner 2026-12-11: on every game).
    if (!small) gameArtGrid(canvas, frame);

    // "This" behind, a little higher, tipped left, its hand pointing at "that".
    _card(
      canvas,
      centre: frame.at(-spread, -0.08 + low) + Offset(0, wave(1) * u * 0.02),
      width: width,
      turn: -0.3 + wave(1, 0.25) * 0.03,
      pointsLeft: false,
      letter: thisLetter,
      ink: _red,
    );
    // "That" in front, a little lower, tipped right, pointing back at "this".
    _card(
      canvas,
      centre:
          frame.at(spread * 0.95, 0.14 + low) +
          Offset(0, wave(1, 0.5) * u * 0.02),
      width: width,
      turn: 0.5 + wave(1, 0.75) * 0.03,
      pointsLeft: true,
      letter: thatLetter,
      ink: _black,
    );
  }

  void _card(
    Canvas canvas, {
    required Offset centre,
    required double width,
    required double turn,
    required bool pointsLeft,
    required String letter,
    required Color ink,
  }) {
    final w = width;
    final h = width * 1.4;
    final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final body = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.06));

    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(turn);

    gameArtShadow(
      canvas,
      Path()..addRRect(body.shift(Offset(w * 0.02, h * 0.06))),
      const Color(0xFF000000).withValues(alpha: 0.32),
      w * 0.07,
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_paper, Color.lerp(_paper, const Color(0xFFD9D2C8), 0.5)!],
        ).createShader(rect),
    );
    // The pointing hand in the middle.
    _hand(canvas, w * 0.7, pointsLeft: pointsLeft, ink: ink);

    // The corner letter, top left and, turned round, bottom right.
    for (final flip in [false, true]) {
      canvas.save();
      if (flip) canvas.rotate(math.pi);
      final corner = rect.topLeft + Offset(w * 0.13, h * 0.1);
      final text = TextPainter(
        text: TextSpan(
          text: letter,
          style: TextStyle(
            fontFamily: font,
            fontSize: w * 0.17,
            fontWeight: FontWeight.w700,
            color: ink,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, corner - Offset(text.width / 2, text.height / 2));
      text.dispose();
      canvas.restore();
    }

    canvas.restore();
  }

  /// A pointing hand [length] long, centred: a cuff, a closed hand and
  /// the forefinger out straight, in [ink], with the folds drawn in the
  /// card's paper colour. Drawn pointing right, or mirrored to the left.
  void _hand(
    Canvas canvas,
    double length, {
    required bool pointsLeft,
    required Color ink,
  }) {
    final l = length;
    canvas.save();
    if (pointsLeft) canvas.scale(-1, 1);
    // Centre the whole hand (cuff to fingertip) on the card.
    canvas.translate(-l * 0.02, 0);

    final fill = Paint()..color = ink;
    RRect box(double l0, double t0, double r0, double b0, double radius) =>
        RRect.fromLTRBR(
          l0 * l,
          t0 * l,
          r0 * l,
          b0 * l,
          Radius.circular(radius * l),
        );

    // The cuff, the fist, the forefinger, and the three folded fingers
    // under it, all soft and round.
    canvas
      ..drawRRect(box(-0.5, -0.15, -0.36, 0.19, 0.035), fill)
      ..drawRRect(box(-0.35, -0.19, 0.06, 0.22, 0.16), fill)
      ..drawRRect(box(-0.1, -0.205, 0.5, -0.07, 0.068), fill);
    for (final (y, reach) in const [(0.0, 0.15), (0.08, 0.13), (0.155, 0.1)]) {
      canvas.drawRRect(box(-0.04, y - 0.042, reach, y + 0.042, 0.042), fill);
    }

    // The folds, in the paper's colour.
    final fold =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = l * 0.016
          ..color = _paper;
    Offset p(double x, double y) => Offset(x * l, y * l);
    canvas
      // Under the forefinger.
      ..drawLine(p(-0.02, -0.06), p(0.1, -0.06), fold)
      // Between the folded fingers.
      ..drawLine(p(0.02, 0.04), p(0.11, 0.04), fold)
      ..drawLine(p(0.02, 0.118), p(0.09, 0.118), fold);
    // The thumb, curving across the fist.
    canvas.drawPath(
      Path()
        ..moveTo(p(-0.26, -0.06).dx, p(-0.26, -0.06).dy)
        ..quadraticBezierTo(
          p(-0.12, -0.04).dx,
          p(-0.12, -0.04).dy,
          p(-0.04, 0.01).dx,
          p(-0.04, 0.01).dy,
        ),
      fold,
    );
    // Where the cuff meets the hand.
    canvas.drawLine(p(-0.355, -0.13), p(-0.355, 0.17), fold);
    canvas.restore();
  }
}
