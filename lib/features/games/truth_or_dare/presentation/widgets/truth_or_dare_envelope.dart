import 'dart:math' as math;

import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_kind.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_artwork.dart';
import 'package:flutter/material.dart';

export 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_kind.dart';

/// A metal for a wax seal: its light, its body and its shadow.
typedef _Metal = ({Color light, Color body, Color shade});

const _Metal _silver = (
  light: Color(0xFFFFFFFF),
  body: Color(0xFFD5D9E0),
  shade: Color(0xFF8E959F),
);

const _Metal _goldMetal = (
  light: Color(0xFFF8DE94),
  body: Color(0xFFCFA143),
  shade: Color(0xFF8A6220),
);

const _navy = Color(0xFF1F3A6E);
const _burgundy = Color(0xFF7A1C2E);

/// The width over the height of one envelope.
const double truthOrDareEnvelopeAspect = 1 / 0.66;

/// One envelope, as the game's artwork draws it, in a box of any size.
///
/// [flapOpen] 0 is the flap shut; 1 is it turned right up about its top
/// edge, over the top of the envelope. [sealCrack] 0 is the seal whole; 1 is
/// it split in two halves a little apart. The paint spills past the box
/// (the shadow, an open flap), so leave room round it.
class TruthOrDareEnvelope extends StatelessWidget {
  const TruthOrDareEnvelope({
    super.key,
    required this.kind,
    this.flapOpen = 0,
    this.sealCrack = 0,
    this.part = TruthOrDareEnvelopePart.whole,
  });

  final TruthOrDareKind kind;
  final double flapOpen;
  final double sealCrack;

  /// The layer drawn: all of it, unless a paper lies between its two.
  final TruthOrDareEnvelopePart part;

  @override
  Widget build(BuildContext context) {
    final (truth, dare) = truthOrDareInitials(
      Localizations.maybeLocaleOf(context)?.languageCode,
    );
    final font = Theme.of(context).textTheme.titleLarge?.fontFamily;
    final letter = kind == TruthOrDareKind.truth ? truth : dare;
    return AspectRatio(
      aspectRatio: truthOrDareEnvelopeAspect,
      child: CustomPaint(
        painter: _EnvelopePainter(
          kind: kind,
          flapOpen: flapOpen,
          sealCrack: sealCrack,
          letter: letter,
          font: font,
          part: part,
        ),
      ),
    );
  }
}

class _EnvelopePainter extends CustomPainter {
  _EnvelopePainter({
    required this.kind,
    required this.flapOpen,
    required this.sealCrack,
    required this.letter,
    required this.font,
    required this.part,
  });

  final TruthOrDareKind kind;
  final double flapOpen;
  final double sealCrack;
  final String letter;
  final String? font;
  final TruthOrDareEnvelopePart part;

  @override
  void paint(Canvas canvas, Size size) => paintTruthOrDareEnvelope(
    canvas,
    Offset.zero & size,
    kind: kind,
    flapOpen: flapOpen,
    sealCrack: sealCrack,
    letter: letter,
    font: font,
    part: part,
  );

  @override
  bool shouldRepaint(_EnvelopePainter old) =>
      old.part != part ||
      old.kind != kind ||
      old.flapOpen != flapOpen ||
      old.sealCrack != sealCrack ||
      old.letter != letter ||
      old.font != font;
}

/// Which of an envelope's layers to paint. An opening envelope is drawn in
/// two, so that its paper can lie between them, in the pocket: the [back]
/// is the shadow, the inside of the pocket and the flap once it is up; the
/// [front] is the three lower flaps, and the top flap and its seal until
/// the flap is up.
enum TruthOrDareEnvelopePart { whole, back, front }

/// Paints one envelope into [rect]: its soft shadow, body, flaps and the
/// metal seal with its letter. [letter] defaults to T or D; [font] is the
/// letter's font. [part] paints one layer of it alone.
void paintTruthOrDareEnvelope(
  Canvas canvas,
  Rect rect, {
  required TruthOrDareKind kind,
  double flapOpen = 0,
  double sealCrack = 0,
  String? letter,
  String? font,
  TruthOrDareEnvelopePart part = TruthOrDareEnvelopePart.whole,
}) {
  final open = flapOpen.clamp(0.0, 1.0);
  void layer({required bool back, required bool front}) => _paintEnvelope(
    canvas,
    rect,
    kind: kind,
    open: open,
    crack: sealCrack.clamp(0.0, 1.0),
    letter: letter,
    font: font,
    back: back,
    front: front,
  );
  switch (part) {
    case TruthOrDareEnvelopePart.back:
      layer(back: true, front: false);
    case TruthOrDareEnvelopePart.front:
      layer(back: false, front: true);
    case TruthOrDareEnvelopePart.whole:
      if (open == 0) {
        layer(back: true, front: true);
      } else {
        // Open, the whole is its two layers with nothing between them.
        layer(back: true, front: false);
        layer(back: false, front: true);
      }
  }
}

/// The envelope's [back] layer, its [front], or (shut) both as one.
void _paintEnvelope(
  Canvas canvas,
  Rect rect, {
  required TruthOrDareKind kind,
  required double open,
  required double crack,
  required String? letter,
  required String? font,
  required bool back,
  required bool front,
}) {
  final truth = kind == TruthOrDareKind.truth;
  final paper = truth ? _navy : _burgundy;
  final metal = truth ? _silver : _goldMetal;
  final mark = letter ?? (truth ? 'T' : 'D');

  final w = rect.width;
  final h = rect.height;
  final c = rect.center;
  final body = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.018));

  // A soft shadow under it.
  if (back) {
    gameArtShadow(
      canvas,
      Path()..addRRect(body.shift(Offset(w * 0.015, h * 0.09))),
      const Color(0xFF000000).withValues(alpha: 0.3),
      w * 0.06,
    );
  }

  final tl = rect.topLeft;
  final tr = rect.topRight;
  final bl = rect.bottomLeft;
  final br = rect.bottomRight;

  // The flap turns about its top edge: its point rides from its shut place
  // up and over to the same distance above the top edge, rising towards us
  // on the way, so it is edge-on early (at about 66 degrees) and its
  // inside is in view for most of the turn.
  final turn = open * math.pi;
  final shutPoint = c + Offset(0, h * 0.16);
  final reach = shutPoint.dy - rect.top;
  final point =
      open == 0
          ? shutPoint
          : Offset(
            c.dx,
            rect.top + reach * math.cos(turn) - h * 0.3 * math.sin(turn),
          );
  // Past its top edge it shows its inside, above the envelope. It is a
  // line as it crosses, so nothing is seen to change.
  final flapUp = open > 0 && point.dy <= rect.top;

  // The three lower flaps meet a little under the middle.
  final meet = c + Offset(0, h * 0.06);

  canvas
    ..save()
    ..clipRRect(body);

  // Shut, the layers are the whole envelope's own strokes, shared out, so
  // one over the other they are the whole to the pixel.
  if (back && open > 0) {
    // The inside of the pocket, in the mouth the lower flaps leave: out of
    // the light, darkest at the top under the fold.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gameArtDarken(paper, 0.42), gameArtDarken(paper, 0.26)],
          stops: const [0, 0.6],
        ).createShader(rect),
    );
  }

  if (front) {
    // The paper, lit a touch from the top left. In a layer of its own it
    // stops at the lower flaps, so the mouth of the pocket is clear.
    final lit =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gameArtLighten(paper, 0.06), gameArtDarken(paper, 0.08)],
          ).createShader(rect);
    if (open == 0) {
      canvas.drawRect(rect, lit);
    } else {
      canvas.drawPath(Path()..addPolygon([tl, bl, br, tr, meet], true), lit);
    }

    // The lower flaps: the sides a shade deeper, the bottom a shade
    // lighter.
    void face(List<Offset> points, Color colour) {
      canvas.drawPath(
        Path()..addPolygon(points, true),
        Paint()..color = colour,
      );
    }

    face([tl, bl, meet], gameArtDarken(paper, 0.1));
    face([tr, br, meet], gameArtDarken(paper, 0.14));
    face([bl, br, meet], gameArtLighten(paper, 0.03));

    // The top flap down to its point, with its soft shadow on the flaps
    // below.
    if (open == 0) {
      final flap = Path()..addPolygon([tl, point, tr], true);
      gameArtShadow(
        canvas,
        flap.shift(Offset(0, h * 0.025)),
        const Color(0xFF000000).withValues(alpha: 0.28),
        w * 0.02,
      );
      canvas.drawPath(
        flap,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [gameArtLighten(paper, 0.04), paper],
          ).createShader(rect),
      );
    }
  }

  canvas.restore();

  // A flap on its way open is drawn whole, not held inside the body: in
  // front until it is up, behind the paper from then on.
  if (open > 0 && (flapUp ? back : front)) {
    final flap = Path()..addPolygon([tl, point, tr], true);
    gameArtShadow(
      canvas,
      flap.shift(Offset(w * 0.01, h * 0.03)),
      const Color(0xFF000000).withValues(alpha: 0.25),
      w * 0.03,
    );
    final top = math.min(point.dy, rect.top);
    canvas.drawPath(
      flap,
      Paint()
        ..shader = LinearGradient(
          begin: flapUp ? Alignment.bottomCenter : Alignment.topCenter,
          end: flapUp ? Alignment.topCenter : Alignment.bottomCenter,
          colors:
              flapUp
                  ? [gameArtDarken(paper, 0.2), gameArtDarken(paper, 0.08)]
                  : [gameArtLighten(paper, 0.04), paper],
        ).createShader(
          Rect.fromLTRB(tl.dx, top, tr.dx, math.max(point.dy, rect.top + 1)),
        ),
    );
  }

  // The seal rides on the flap's point and turns with it: flat as the flap
  // comes edge-on, and out of sight once it is over on its back.
  if (front && !flapUp) {
    final squash =
        open == 0 ? 1.0 : ((point.dy - rect.top) / reach).clamp(0.0, 1.0);
    final at = point + Offset(0, -h * 0.02);
    if (squash != 1.0) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(1, squash)
        ..translate(-at.dx, -at.dy);
    }
    _paintSeal(canvas, at, w * 0.115, metal, mark, font, crack);
    if (squash != 1.0) canvas.restore();
  }
}

/// A small metallic wax seal of radius [r] at [at]: an uneven rim, a
/// raised ring, and [letter] pressed into it. [crack] splits it down the
/// middle into two halves that part and tip a little.
void _paintSeal(
  Canvas canvas,
  Offset at,
  double r,
  _Metal metal,
  String letter,
  String? font,
  double crack,
) {
  if (crack == 0) {
    _sealWhole(canvas, at, r, metal, letter, font);
    return;
  }
  final apart = r * 0.22 * crack;
  final tip = 0.12 * crack;
  for (final side in [-1.0, 1.0]) {
    canvas
      ..save()
      ..clipRect(
        side < 0
            ? Rect.fromLTRB(at.dx - r * 3, at.dy - r * 3, at.dx, at.dy + r * 3)
            : Rect.fromLTRB(at.dx, at.dy - r * 3, at.dx + r * 3, at.dy + r * 3),
      )
      ..translate(at.dx + side * apart, at.dy)
      ..rotate(side * tip)
      ..translate(-at.dx, -at.dy);
    _sealWhole(canvas, at, r, metal, letter, font);
    canvas.restore();
  }
}

void _sealWhole(
  Canvas canvas,
  Offset at,
  double r,
  _Metal metal,
  String letter,
  String? font,
) {
  final wax = Path();
  for (var i = 0; i <= 60; i++) {
    final a = i / 60 * 2 * math.pi;
    final rr = r * (1 + 0.07 * math.sin(a * 7 + 0.6) + 0.04 * math.sin(a * 3));
    final p = at + Offset(math.cos(a), math.sin(a)) * rr;
    i == 0 ? wax.moveTo(p.dx, p.dy) : wax.lineTo(p.dx, p.dy);
  }
  wax.close();
  final box = Rect.fromCircle(center: at, radius: r * 1.1);

  gameArtShadow(
    canvas,
    wax.shift(Offset(0, r * 0.12)),
    const Color(0xFF000000).withValues(alpha: 0.35),
    r * 0.18,
  );
  canvas.drawPath(
    wax,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [metal.light, metal.body, metal.shade],
        stops: const [0, 0.45, 1],
      ).createShader(box),
  );

  // The pressed middle, a little lower than the rim.
  final inner = r * 0.74;
  canvas
    ..drawCircle(
      at,
      inner,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [metal.shade, metal.body, metal.light],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: at, radius: inner)),
    )
    ..drawCircle(at, inner * 0.9, Paint()..color = metal.body);

  // The letter, pressed in: a dark edge above left, a light one below
  // right, and the letter a shade deeper than the metal so it reads.
  void emboss(Offset shift, Color colour) {
    final text = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontFamily: font,
          fontSize: r * 1.0,
          fontWeight: FontWeight.w700,
          color: colour,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, at + shift - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  final step = math.max(0.5, r * 0.05);
  emboss(Offset(step, step), metal.light);
  emboss(Offset(-step, -step), metal.shade);
  emboss(Offset.zero, Color.lerp(metal.body, metal.shade, 0.55)!);
}
