import 'dart:math' as math;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';

/// 36 Questions' scene (owner 2026-12-11, after a photo of a notebook page
/// on a grid): a stack of paper, clipped, with "36", "questions" and a "?"
/// written large and bold down the top sheet, "36" and "questions" marked
/// over in highlighter. The word follows the person's language. A faint
/// grid on the game's colour behind; placed and sized as the other games'
/// scenes, and a little lower on the game's own page. No light beam.
Widget thirtySixQuestionsArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  final word = thirtySixQuestionsWord(
    Localizations.maybeLocaleOf(context)?.languageCode,
  );
  // The app's own font for the writing.
  final font = Theme.of(context).textTheme.titleLarge?.fontFamily;
  return GameArtScene(
    animate: animate,
    painter:
        (time) =>
            _NotebookPainter(theme: theme, time: time, font: font, word: word),
  );
}

/// "questions" in [language] (owner 2026-12-11: the writing follows the
/// language). English for any language the app doesn't have.
String thirtySixQuestionsWord(String? language) => switch (language) {
  'de' => 'Fragen',
  'es' => 'preguntas',
  'fr' => 'questions',
  'it' => 'domande',
  'pt' => 'perguntas',
  _ => 'questions',
};

class _NotebookPainter extends GameArtPainter {
  _NotebookPainter({
    required super.theme,
    required super.time,
    required this.font,
    required this.word,
  });

  final String? font;
  final String word;

  static const _paper = Color(0xFFF6F2EA);
  static const _sheet = Color(0xFFFFFFFF);
  static const _ink = Color(0xFF16161B);
  static const _lavender = Color(0xFFCDB8F5);
  static const _coral = Color(0xFFFF8E78);

  // The silver of Truth or Dare's seals, for the clips.
  static const _metalLight = Color(0xFFFFFFFF);
  static const _metal = Color(0xFFD5D9E0);
  static const _metalShade = Color(0xFF8E959F);

  /// How much narrower the writing is than the font: tall and condensed.
  static const _condense = 0.8;

  @override
  void paintScene(Canvas canvas, GameArtFrame frame) {
    final u = frame.unit;
    final small = frame.small;
    // As the other games: lower on the page (wider than tall), not on cards.
    final page = ((frame.size.width / frame.size.height - 1.02) / 0.08).clamp(
      0.0,
      1.0,
    );
    final low = small ? 0.0 : 0.26 * page;

    if (!small) gameArtGrid(canvas, frame);

    final w = (small ? 0.64 : 0.64) * u;
    final h = w * 1.28;
    final centre =
        frame.at(0, (small ? 0.0 : 0.04) + low) +
        Offset(0, wave(1) * u * 0.015);

    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(-0.05 + wave(1, 0.25) * 0.012);

    final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final body = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.025));

    // Two loose sheets under the top one, each turned a little its own way.
    for (final (turn, shift) in [
      (0.09, Offset(w * 0.05, h * 0.015)),
      (-0.06, Offset(-w * 0.03, h * 0.02)),
    ]) {
      canvas
        ..save()
        ..translate(shift.dx, shift.dy)
        ..rotate(turn);
      _sheetOf(canvas, body, rect, _sheet, w);
      canvas.restore();
    }
    // The top sheet.
    _sheetOf(canvas, body, rect, _paper, w);

    _writing(canvas, rect, small: small);

    if (!small) {
      gameArtPaperclip(
        canvas,
        rect.topLeft + Offset(w * 0.2, h * 0.005),
        w * 0.34,
        wire: _metalShade,
        shine: _metal,
      );
      _binderClip(canvas, Offset(rect.right, rect.top + h * 0.3), w);
    }

    canvas.restore();
  }

  void _sheetOf(Canvas canvas, RRect body, Rect rect, Color colour, double w) {
    gameArtShadow(
      canvas,
      Path()..addRRect(body.shift(Offset(w * 0.015, w * 0.04))),
      const Color(0xFF000000).withValues(alpha: 0.24),
      w * 0.05,
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colour, Color.lerp(colour, const Color(0xFFD8D1C6), 0.45)!],
        ).createShader(rect),
    );
  }

  TextPainter _text(String text, double size) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: font,
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: _ink,
        height: 1,
        letterSpacing: -size * 0.02,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  /// "36", the word, and "?" down the sheet, centred, each condensed.
  void _writing(Canvas canvas, Rect rect, {required bool small}) {
    final w = rect.width;
    final h = rect.height;
    final room = w * 0.76;

    // The word fills the width; "36" and "?" are as tall as they look best.
    final probe = _text(word, 100);
    final wordSize = math.min(h * 0.2, 100 * room / (probe.width * _condense));
    probe.dispose();
    final number = _text('36', h * 0.27);
    final label = _text(word, wordSize);
    final mark = _text('?', h * 0.24);

    final gap = h * 0.035;
    final total = number.height + label.height + mark.height + gap * 2;
    var top = -total / 2 + h * 0.04;

    _line(
      canvas,
      number,
      top,
      highlight: _lavender,
      body: 0.72,
      below: 0.04,
      handles: !small,
    );
    top += number.height + gap;
    _line(
      canvas,
      label,
      top,
      highlight: _coral,
      body: 0.58,
      below: 0.16,
      handles: !small,
    );
    top += label.height + gap;
    _line(canvas, mark, top);

    for (final painter in [number, label, mark]) {
      painter.dispose();
    }
  }

  /// Paints [text] centred at [top], condensed; behind it, if [highlight]
  /// is given, a block of highlighter from [body] of the font size above
  /// the baseline to [below] under it, with a selection handle at each
  /// end.
  void _line(
    Canvas canvas,
    TextPainter text,
    double top, {
    Color? highlight,
    double body = 0,
    double below = 0,
    bool handles = false,
  }) {
    final size = text.text!.style!.fontSize!;
    final metrics = text.computeLineMetrics();
    final baseline =
        top + (metrics.isEmpty ? size * 0.8 : metrics.first.baseline);
    final width = text.width * _condense;

    if (highlight != null) {
      final pad = size * 0.08;
      final block = Rect.fromLTRB(
        -width / 2 - pad,
        baseline - size * body - pad * 0.6,
        width / 2 + pad,
        baseline + size * below + pad * 0.4,
      );
      canvas.drawRect(block, Paint()..color = highlight);
      if (handles) _handles(canvas, block, gameArtDarken(highlight, 0.28));
    }

    canvas
      ..save()
      ..translate(0, top)
      ..scale(_condense, 1);
    text.paint(canvas, Offset(-text.width / 2, 0));
    canvas.restore();
  }

  /// A text-selection handle at each end of [block]: a thin upright line,
  /// with a dot on top at the start and underneath at the end.
  void _handles(Canvas canvas, Rect block, Color colour) {
    final stroke =
        Paint()
          ..color = colour
          ..strokeWidth = block.height * 0.035;
    final dot = Paint()..color = colour;
    final r = block.height * 0.075;
    canvas
      ..drawLine(block.topLeft, block.bottomLeft, stroke)
      ..drawCircle(block.topLeft - Offset(0, r * 0.9), r, dot)
      ..drawLine(block.topRight, block.bottomRight, stroke)
      ..drawCircle(block.bottomRight + Offset(0, r * 0.9), r, dot);
  }

  /// A small binder clip gripping the right edge at [at]: a dark body on
  /// the paper and two silver wire handles folded out past the edge.
  void _binderClip(Canvas canvas, Offset at, double w) {
    final bw = w * 0.11; // how far it reaches over the paper
    final bh = w * 0.2; // along the edge
    canvas
      ..save()
      ..translate(at.dx, at.dy);

    // The handles first, under the body: two wire loops out to the right.
    final handle =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.014
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    for (final (y, reach) in [
      (-bh * 0.32, bw * 1.05),
      (bh * 0.32, bw * 0.95),
    ]) {
      final loop =
          Path()
            ..moveTo(-bw * 0.1, y - bh * 0.16)
            ..lineTo(reach, y - bh * 0.1)
            ..arcToPoint(
              Offset(reach, y + bh * 0.1),
              radius: Radius.circular(bh * 0.1),
            )
            ..lineTo(-bw * 0.1, y + bh * 0.16);
      canvas
        ..drawPath(
          loop.shift(Offset(0, w * 0.012)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.014
            ..color = const Color(0xFF000000).withValues(alpha: 0.22)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.006),
        )
        ..drawPath(loop, handle..color = _metalShade)
        ..drawPath(
          loop,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.006
            ..strokeCap = StrokeCap.round
            ..color = _metalLight,
        );
    }

    // The body: a narrow wedge over the edge, wider at the fold.
    final body =
        Path()
          ..moveTo(-bw, -bh * 0.44)
          ..lineTo(bw * 0.14, -bh / 2)
          ..lineTo(bw * 0.14, bh / 2)
          ..lineTo(-bw, bh * 0.44)
          ..close();
    final box = Rect.fromLTRB(-bw, -bh / 2, bw * 0.14, bh / 2);
    gameArtShadow(
      canvas,
      body.shift(Offset(w * 0.008, w * 0.02)),
      const Color(0xFF000000).withValues(alpha: 0.3),
      w * 0.02,
    );
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_metal, _metalLight, _metalShade],
          stops: const [0, 0.45, 1],
        ).createShader(box),
    );
    // The rolled fold along the paper's edge.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(bw * 0.02, -bh / 2, bw * 0.2, bh / 2),
        Radius.circular(bw * 0.09),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [_metalShade, _metalLight, _metalShade],
        ).createShader(Rect.fromLTRB(bw * 0.02, -bh / 2, bw * 0.2, bh / 2)),
    );
    canvas.restore();
  }
}
