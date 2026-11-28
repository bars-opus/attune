import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A still 4x4 of tiles -- rows 'LQTA', 'BOKR', 'MSVP', 'DXNE' -- with LOVE on
/// the diagonal from the top left, in the selected look. Takes no touch; one
/// node for a screen reader, labelled 'A sample grid with the word LOVE marked.'
class WordHuntSample extends StatefulWidget {
  const WordHuntSample({super.key, this.side = 168});

  final double side;

  /// Counts the letters laid out, for a test.
  @visibleForTesting
  static int debugLetterLayouts = 0;

  static const List<String> _rows = ['LQTA', 'BOKR', 'MSVP', 'DXNE'];

  @override
  State<WordHuntSample> createState() => _WordHuntSampleState();
}

class _WordHuntSampleState extends State<WordHuntSample> {
  /// The sixteen letters, laid out once for a size and font: hero art sits
  /// under moving things, and is not to lay out its letters each frame.
  List<TextPainter> _letters = const [];
  double? _side;
  String? _family;
  List<String>? _fallback;

  @override
  void dispose() {
    _disposeLetters();
    super.dispose();
  }

  void _disposeLetters() {
    for (final letter in _letters) {
      letter.dispose();
    }
  }

  List<TextPainter> _lettersFor(double side, TextStyle family) {
    if (_side == side &&
        _family == family.fontFamily &&
        listEquals(_fallback, family.fontFamilyFallback)) {
      return _letters;
    }
    _disposeLetters();
    _side = side;
    _family = family.fontFamily;
    _fallback = family.fontFamilyFallback;
    final style = wordHuntLetterStyle(
      WordHuntTileMetrics(side / 4).letterSize,
      family,
    );
    _letters = [
      for (final row in WordHuntSample._rows)
        for (final letter in row.split(''))
          () {
            WordHuntSample.debugLetterLayouts++;
            return TextPainter(
              text: TextSpan(text: letter, style: style),
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.noScaling,
            )..layout();
          }(),
    ];
    return _letters;
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.side;
    final letters = _lettersFor(side, DefaultTextStyle.of(context).style);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: WordHuntStrings.sampleLabel,
      child: SizedBox.square(
        dimension: side,
        child: RepaintBoundary(
          child: CustomPaint(painter: _SamplePainter(side, letters)),
        ),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  _SamplePainter(this.side, this.letters);

  final double side;

  /// Row by row, laid out.
  final List<TextPainter> letters;

  @override
  void paint(Canvas canvas, Size size) {
    final metrics = WordHuntTileMetrics(side / 4);
    if (metrics.pitch <= 0 || letters.length < 16) return;
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 4; col++) {
        final look =
            row == col ? WordHuntTileLook.selected : WordHuntTileLook.plain;
        paintWordHuntTile(
          canvas,
          metrics,
          row,
          col,
          face: wordHuntTileFace(look),
          pressed: look == WordHuntTileLook.selected,
          letter: letters[row * 4 + col],
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SamplePainter old) =>
      old.side != side || !identical(old.letters, letters);
}
