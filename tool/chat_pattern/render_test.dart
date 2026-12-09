// Renders the chat wallpaper tile (and a sheet of every motif) to PNG.
//
//   flutter test tool/chat_pattern/render_test.dart
//
// Writes assets/images/attune_chat_pattern.png (the tile the chat repeats;
// only its alpha matters, the chat tints it) and, to look over, the motif
// sheet in build/chat_pattern/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generate.dart';
import 'pattern_sets.dart';

Future<void> _render(String svg, int width, int height, String path) async {
  final info = await vg.loadPicture(SvgStringLoader(svg), null);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  // Drawn at the SVG's own size (the viewBox scales to it).
  canvas.drawPicture(info.picture);
  final image = await recorder.endRecording().toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
  info.picture.dispose();
}

void main() {
  testWidgets('render the chat patterns', (tester) async {
    await tester.runAsync(() async {
      for (final entry in chatPatternSets.entries) {
        final set = entry.value;
        await _render(
          buildTileSvg(motifs: set.motifs, seed: set.seed),
          tileWidth,
          tileHeight,
          chatPatternAssetPath(entry.key),
        );
        // On white, to look over (the asset itself is see-through).
        await _render(
          buildTileSvg(motifs: set.motifs, seed: set.seed, background: '#fff'),
          tileWidth,
          tileHeight,
          'build/chat_pattern/${entry.key}_preview.png',
        );
        const cell = 200;
        await _render(
          buildSheetSvg(set.motifs),
          8 * cell,
          ((set.motifs.length + 7) ~/ 8) * cell,
          'build/chat_pattern/${entry.key}_sheet.png',
        );
      }
    });
  });
}
