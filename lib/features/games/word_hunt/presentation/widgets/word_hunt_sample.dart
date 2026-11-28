import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:flutter/material.dart';

/// A still 4x4 of tiles -- rows 'LQTA', 'BOKR', 'MSVP', 'DXNE' -- with LOVE on
/// the diagonal from the top left, in the selected look. Takes no touch; one
/// node for a screen reader, labelled 'A sample grid with the word LOVE marked.'
class WordHuntSample extends StatelessWidget {
  const WordHuntSample({super.key, this.side = 168});

  final double side;

  static const List<String> _rows = ['LQTA', 'BOKR', 'MSVP', 'DXNE'];

  // The sentence is the brief's, word for word; WordHuntStrings is not
  // edited by the task that made this.
  static const String _label = 'A sample grid with the word LOVE marked.';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: _label,
      child: SizedBox.square(
        dimension: side,
        child: CustomPaint(
          painter: _SamplePainter(DefaultTextStyle.of(context).style),
        ),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  _SamplePainter(this.family);

  final TextStyle family;

  @override
  void paint(Canvas canvas, Size size) {
    final metrics = WordHuntTileMetrics(size.shortestSide / 4);
    if (metrics.pitch <= 0) return;
    final style = wordHuntLetterStyle(metrics.letterSize, family);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 4; col++) {
        final look =
            row == col ? WordHuntTileLook.selected : WordHuntTileLook.plain;
        final letter = TextPainter(
          text: TextSpan(text: WordHuntSample._rows[row][col], style: style),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        paintWordHuntTile(
          canvas,
          metrics,
          row,
          col,
          face: wordHuntTileFace(look),
          pressed: look == WordHuntTileLook.selected,
          letter: letter,
        );
        letter.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_SamplePainter old) => old.family != family;
}
