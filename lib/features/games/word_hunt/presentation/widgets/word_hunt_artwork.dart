import 'dart:math' as math;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';

/// Word Hunt's scene (owner 2026-12-11, after a photo of a printed word
/// search): a card of letters, and across one row
/// the game's own name, found and marked over in highlighter. The name
/// follows the person's language. Placed and sized as the other games'
/// scenes, and a little lower on the game's own page, on 36 Questions'
/// faint grid. No light beam.
Widget wordHuntArtwork(
  BuildContext context,
  GameTheme theme, {
  required bool animate,
}) {
  final word = wordHuntHiddenWord(
    Localizations.maybeLocaleOf(context)?.languageCode,
  );
  // The app's own font for the letters.
  final font = Theme.of(context).textTheme.titleLarge?.fontFamily;
  return GameArtScene(
    animate: animate,
    painter:
        (time) => _WordSearchPainter(
          theme: theme,
          time: time,
          font: font,
          word: word,
        ),
  );
}

/// The game's name as a word search writes it in [language]: capitals, no
/// spaces, no accents (owner 2026-12-11: the writing follows the
/// language). English for any language the app doesn't have.
String wordHuntHiddenWord(String? language) => switch (language) {
  'de' => 'WORTSUCHE',
  'es' => 'SOPADELETRAS',
  'fr' => 'MOTSMELES',
  'it' => 'CERCAPAROLE',
  'pt' => 'CACAPALAVRAS',
  _ => 'WORDHUNT',
};

class _WordSearchPainter extends GameArtPainter {
  _WordSearchPainter({
    required super.theme,
    required super.time,
    required this.font,
    required this.word,
  }) : _letters = _fill(word);

  final String? font;
  final String word;

  /// The grid, row by row; the word across [_wordRow] from the first column.
  final List<String> _letters;

  static const _frame = Color(0xFFEEF2F6);
  static const _panel = Color(0xFFF8F2E6);
  static const _ink = Color(0xFF1B1E24);
  static const _highlighter = Color(0xFFFFD84D);

  /// Rows and columns: as many as the word has letters, eight at least.
  static int _sizeFor(String word) => math.max(8, word.length);

  static int _wordRowFor(int n) => n ~/ 2 - 1;

  /// A fixed scatter of letters, the same every time, with [word] across
  /// one row.
  static List<String> _fill(String word) {
    const pool = 'EEEEAAAOOOIIINNNRRSSTTLLCCDHMUPBGYF';
    final n = _sizeFor(word);
    final random = math.Random(11);
    return [
      for (var row = 0; row < n; row++)
        if (row == _wordRowFor(n))
          word.padRight(n, 'E').substring(0, n)
        else
          String.fromCharCodes([
            for (var col = 0; col < n; col++)
              pool.codeUnitAt(random.nextInt(pool.length)),
          ]),
    ];
  }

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

    final w = (small ? 0.8 : 0.74) * u;
    final h = w * 0.96;
    final centre =
        frame.at(0, (small ? 0.0 : 0.04) + low) +
        Offset(0, wave(1) * u * 0.015);

    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(-0.06 + wave(1, 0.25) * 0.012);

    // The card: a pale frame, softly shadowed.
    final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final card = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.035));
    gameArtShadow(
      canvas,
      Path()..addRRect(card.shift(Offset(w * 0.015, w * 0.045))),
      const Color(0xFF000000).withValues(alpha: 0.3),
      w * 0.05,
    );
    canvas.drawRRect(
      card,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_frame, Color.lerp(_frame, const Color(0xFFC9D0D8), 0.5)!],
        ).createShader(rect),
    );

    // The puzzle's panel inside it, edged with a dashed line.
    final panel = rect.deflate(w * 0.075);
    canvas.drawRect(panel, Paint()..color = _panel);
    if (!small) _dashed(canvas, panel, w);

    _grid(canvas, panel.deflate(w * 0.03), small: small);

    canvas.restore();
  }

  /// A thin dashed line round [box].
  void _dashed(Canvas canvas, Rect box, double w) {
    final paint =
        Paint()
          ..color = _ink.withValues(alpha: 0.55)
          ..strokeWidth = math.max(0.5, w * 0.0035);
    final dash = w * 0.012;
    void side(Offset a, Offset b) {
      final length = (b - a).distance;
      final along = (b - a) / length;
      for (var d = 0.0; d < length; d += dash * 2) {
        canvas.drawLine(
          a + along * d,
          a + along * math.min(d + dash, length),
          paint,
        );
      }
    }

    side(box.topLeft, box.topRight);
    side(box.topRight, box.bottomRight);
    side(box.bottomRight, box.bottomLeft);
    side(box.bottomLeft, box.topLeft);
  }

  /// The letters, evenly in [box], with the word's row marked behind.
  void _grid(Canvas canvas, Rect box, {required bool small}) {
    final n = _letters.length;
    final cell = Size(box.width / n, box.height / n);
    final wordRow = _wordRowFor(n);

    // The highlighter: a soft-ended stroke under the found word.
    final rowTop = box.top + cell.height * wordRow;
    final band = Rect.fromLTRB(
      box.left + cell.width * 0.08,
      rowTop + cell.height * 0.1,
      box.left + cell.width * (word.length - 0.08),
      rowTop + cell.height * 0.9,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(band, Radius.circular(band.height / 2)),
      Paint()..color = _highlighter,
    );

    final size = math.min(cell.width, cell.height) * (small ? 0.62 : 0.56);
    for (var row = 0; row < n; row++) {
      for (var col = 0; col < n; col++) {
        final found = row == wordRow && col < word.length;
        final text = TextPainter(
          text: TextSpan(
            text: _letters[row][col],
            style: TextStyle(
              fontFamily: font,
              fontSize: size,
              fontWeight: found ? FontWeight.w800 : FontWeight.w600,
              color: _ink,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final middle =
            box.topLeft +
            Offset(cell.width * (col + 0.5), cell.height * (row + 0.5));
        text.paint(canvas, middle - Offset(text.width / 2, text.height / 2));
        text.dispose();
      }
    }
  }
}
