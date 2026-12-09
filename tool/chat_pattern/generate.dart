// Places Attune's own motifs (motifs.dart) into one seamless wallpaper
// tile (owner 2026-12-08): a few big pieces, medium ones between them, small
// pieces and fillers in the gaps, nothing touching, each turned a little.
// The positions come from a seeded scatter, so the arrangement is ours and
// the same seed always gives the same tile.
//
// Pure Dart; tool/chat_pattern/render_test.dart turns the SVG into the PNG.
import 'dart:math' as math;

import 'motifs.dart';

/// The tile, in pixels: the chat draws it repeated at 85% of its width.
const int tileWidth = 1024;
const int tileHeight = 1536;

/// The line weight in the tile, the same on every motif whatever its size.
const double lineWidth = 3.0;

/// Each tier's size across, in tile pixels.
const Map<MotifTier, double> tierSize = {
  MotifTier.large: 220,
  MotifTier.medium: 150,
  MotifTier.small: 74,
  MotifTier.filler: 26,
};

/// The space kept clear between two motifs' outlines.
const double _gap = 8;

class Placed {
  Placed(this.motif, this.x, this.y, this.size, this.angle);
  final Motif motif;
  final double x;
  final double y;
  final double size;
  final double angle;

  /// The circle the motif fits in.
  double get radius => size * 0.47;
}

/// The shortest distance across the tile's wrap-around (it repeats).
double _wrapDistance(double ax, double ay, double bx, double by) {
  var dx = (ax - bx).abs();
  var dy = (ay - by).abs();
  if (dx > tileWidth / 2) dx = tileWidth - dx;
  if (dy > tileHeight / 2) dy = tileHeight - dy;
  return math.sqrt(dx * dx + dy * dy);
}

List<Placed> scatter({required List<Motif> motifs, int seed = 7}) {
  final random = math.Random(seed);
  final placed = <Placed>[];
  List<Motif> of(MotifTier t) =>
      motifs.where((m) => m.tier == t).toList()..shuffle(random);

  bool fits(double x, double y, double r, Motif motif) {
    for (final p in placed) {
      final d = _wrapDistance(x, y, p.x, p.y);
      if (d < r + p.radius + _gap) return false;
      // The same drawing twice: well apart.
      if (p.motif.name == motif.name &&
          motif.tier != MotifTier.filler &&
          d < 330) {
        return false;
      }
    }
    return true;
  }

  void place(Motif motif, {required int tries, double jitter = 0.12}) {
    final base = tierSize[motif.tier]!;
    for (var i = 0; i < tries; i++) {
      final size = base * (1 - jitter + random.nextDouble() * jitter * 2);
      final x = random.nextDouble() * tileWidth;
      final y = random.nextDouble() * tileHeight;
      if (!fits(x, y, size * 0.47, motif)) continue;
      final turn = motif.tier == MotifTier.filler ? 60.0 : 22.0;
      final angle = (random.nextDouble() * 2 - 1) * turn;
      placed.add(Placed(motif, x, y, size, angle));
      return;
    }
  }

  // The big pieces once each, then the medium ones four times round, then small
  // pieces and fillers into whatever room is left.
  for (final m in of(MotifTier.large)) {
    place(m, tries: 4000);
  }
  for (var round = 0; round < 4; round++) {
    for (final m in of(MotifTier.medium)) {
      place(m, tries: 1500);
    }
  }
  final small = of(MotifTier.small);
  for (var i = 0; i < 90; i++) {
    place(small[i % small.length], tries: 600);
  }
  final fillers = of(MotifTier.filler);
  for (var i = 0; i < 650; i++) {
    place(fillers[random.nextInt(fillers.length)], tries: 60, jitter: 0.25);
  }
  return placed;
}

String _instance(Placed p, double x, double y) {
  final s = p.size / 100;
  String f(double v) => v.toStringAsFixed(2);
  return '<g transform="translate(${f(x)} ${f(y)}) rotate(${f(p.angle)}) '
      'scale(${f(s)}) translate(-50 -50)" stroke-width="${f(lineWidth / s)}">'
      '${p.motif.svg}</g>';
}

String _svg(
  int width,
  int height,
  Iterable<String> body, {
  String? background,
}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" width="$width" height="$height" '
    'viewBox="0 0 $width $height">'
    '${background == null ? '' : '<rect width="$width" height="$height" fill="$background"/>'}'
    '<g fill="none" stroke="#000" '
    'stroke-linecap="round" stroke-linejoin="round">${body.join()}</g></svg>';

/// The seamless tile: a motif over an edge is drawn again on the far side.
String buildTileSvg({
  required List<Motif> motifs,
  int seed = 7,
  String? background,
}) {
  final out = <String>[];
  for (final p in scatter(motifs: motifs, seed: seed)) {
    for (final dx in [-tileWidth, 0, tileWidth]) {
      for (final dy in [-tileHeight, 0, tileHeight]) {
        final x = p.x + dx;
        final y = p.y + dy;
        final r = p.radius + lineWidth;
        if (x + r < 0 || x - r > tileWidth || y + r < 0 || y - r > tileHeight) {
          continue;
        }
        out.add(_instance(p, x, y));
      }
    }
  }
  return _svg(tileWidth, tileHeight, out, background: background);
}

/// Every motif in a grid at one size, to look them over.
String buildSheetSvg(List<Motif> motifs) {
  const cell = 200;
  const cols = 8;
  final rows = (motifs.length / cols).ceil();
  final out = <String>[];
  for (var i = 0; i < motifs.length; i++) {
    final m = motifs[i];
    final p = Placed(m, 0, 0, 180, 0);
    out.add(
      _instance(p, (i % cols) * cell + cell / 2, (i ~/ cols) * cell + cell / 2),
    );
  }
  return _svg(cols * cell, rows * cell, out, background: '#fff');
}
