// The chat patterns, second version (owner 2026-12-10): composed as the
// reference wallpapers are: bigger and bolder pieces in outline only,
// packed by their real shapes so they nestle with even gaps, and the gaps
// filled with small pieces, sparkles and rings sized to each gap (no plus,
// cross or squiggle scatter). The tile is bigger (1536 x 2304) so a phone
// shows it without repeating across.
//
//   flutter test tool/chat_pattern/render_v2_test.dart
//       [--dart-define=SETS=standard,christmas]   (default: every set)
//       [--dart-define=SHEET=christmas]           (a drawing sheet only)
//
// Writes each set's tile (PatternV2.asset) and, to look over,
// build/chat_pattern/<key>_v2_preview.png. A sheet run writes
// build/chat_pattern/<key>_v2_sheet.png instead: every drawing at its tile
// size and line weight, named. The first version's tiles stay as they are.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter/material.dart' show TextPainter, TextSpan, TextStyle;
import 'package:flutter/painting.dart' show TextDirection;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'motifs.dart';
import 'seasons_v2.dart';

const int tileW = 1536;
const int tileH = 2304;
const int cell = 4;
const int gw = tileW ~/ cell;
const int gh = tileH ~/ cell;

/// How much of the tile's width a phone shows: 1024 tile pixels fill 85%
/// of the chat's width (attune_chat_wallpaper.dart), whatever the phone.
const double phoneView = 1024 / 0.85;

/// The line weight, the same on every piece whatever its size.
const double lineW = 4.2;

/// Clear space kept round every piece (on top of its own soft edge).
const double gap = 13;

/// The medium sizes tried in a wide gap, biggest first (box, tile pixels).
const List<double> mediumSizes = [225, 208, 192, 176, 160];

/// The default gap pieces: sparkles and hearts in the wider gaps, rings in
/// the narrow ones.
const List<String> defaultGapPieces = ['f_sparkle', 'f_heart', 'f_sparkle'];
const String defaultRingPiece = 'f_ring';

/// One pattern: its drawings, its heroes (and how big), which are small,
/// what fills the narrow gaps, its seed and where its tile goes.
class PatternV2 {
  const PatternV2({
    required this.motifs,
    required this.heroSizes,
    required this.heroOrder,
    required this.smalls,
    required this.seed,
    required this.asset,
    this.gapPieces = defaultGapPieces,
    this.ringPiece = defaultRingPiece,
    this.heroesInView = false,
  });

  /// A day pattern from its own drawings, by tier: large are the heroes
  /// (each [heroSize], listed again up to [heroCount] in all), medium
  /// fill the wide gaps and small the middling ones; filler-tier drawings,
  /// if any, take the sparkles' and hearts' place in the narrow gaps.
  factory PatternV2.season(
    List<Motif> own, {
    required int seed,
    required String asset,
    double heroSize = 300,
    int heroCount = 12,
    bool heroesInView = true,
  }) {
    final large = [
      for (final m in own)
        if (m.tier == MotifTier.large) m.name,
    ];
    final fillers = [
      for (final m in own)
        if (m.tier == MotifTier.filler) m.name,
    ];
    final order = <String>[];
    while (large.isNotEmpty && order.length < heroCount) {
      order.addAll(large.take(heroCount - order.length));
    }
    return PatternV2(
      motifs: [
        ...own,
        ...attuneMotifs.where((m) => m.tier == MotifTier.filler),
      ],
      heroSizes: {for (final name in large) name: heroSize},
      heroOrder: order,
      smalls: {
        for (final m in own)
          if (m.tier == MotifTier.small) m.name,
      },
      seed: seed,
      asset: asset,
      gapPieces: fillers.isEmpty ? defaultGapPieces : fillers,
      heroesInView: heroesInView,
    );
  }

  final List<Motif> motifs;
  final Map<String, double> heroSizes;

  /// The heroes to place, in order before the shuffle (a name may repeat).
  final List<String> heroOrder;
  final Set<String> smalls;
  final int seed;
  final String asset;
  final List<String> gapPieces;
  final String ringPiece;

  /// Heroes only where a phone shows them: the middle [phoneView] pixels
  /// of the tile's width (off by default: the standard and Christmas tiles
  /// were accepted as they are).
  final bool heroesInView;
}

/// The default pattern's heroes, and how big each is drawn (its box, in
/// tile pixels).
const Map<String, double> standardHeroes = {
  'cake': 330,
  'hot_air_balloon': 340,
  'house': 330,
  'picnic_basket': 300,
  'road_trip_car': 310,
  'suitcase': 290,
  'notebook': 310,
  'sleeping_cat': 300,
  'tent': 310,
  'palm_island': 300,
  'popcorn': 290,
  'controller': 290,
  'wine_glasses': 280,
};

const Set<String> standardSmalls = {
  'pencil',
  'paws',
  'music_notes',
  'daisy',
  'heart',
  'sparkle',
  'leaf',
};

/// Every pattern: the default one (exactly as accepted) and each day
/// pattern from seasons_v2.dart.
final Map<String, PatternV2> patternSetsV2 = {
  'standard': PatternV2(
    motifs: attuneMotifs,
    heroSizes: standardHeroes,
    heroOrder: standardHeroes.keys.toList(),
    smalls: standardSmalls,
    seed: 7,
    asset: 'assets/images/attune_chat_pattern_v2.png',
  ),
  for (final entry in seasonsV2.entries)
    entry.key: PatternV2.season(
      entry.value.motifs,
      seed: entry.value.seed,
      heroesInView: entry.value.heroesInView,
      asset: 'assets/images/chat_patterns/${entry.key}_v2.png',
    ),
};

/// Outline only, as the references: a filled shape (a heart on a mug)
/// becomes its outline. Dots stay dots.
String outlined(String svg) => svg.replaceAllMapped(
  RegExp(r'<path ([^>]*?) fill="#000" stroke="none"'),
  (m) => '<path ${m[1]}',
);

class Shape {
  Shape(this.motif, this.svg, this.points, this.extent);
  final Motif motif;
  final String svg;

  /// The piece's solid shape: points a unit apart, from its centre.
  final Float32List points;

  /// Its furthest point from the centre, in units.
  final double extent;
}

class Placed {
  Placed(this.shape, this.x, this.y, this.size, this.angle);
  final Shape shape;
  final double x;
  final double y;
  final double size;
  final double angle;
}

Future<ui.Image> _picture(String svg, int width, int height) async {
  final info = await vg.loadPicture(SvgStringLoader(svg), null);
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawPicture(info.picture);
  final image = await recorder.endRecording().toImage(width, height);
  info.picture.dispose();
  return image;
}

/// A piece's solid shape: its lines thickened (so loose bits join and it
/// keeps a soft edge), then everything they enclose.
Future<Shape> _shape(Motif motif) async {
  const px = 2; // per unit
  const from = -25;
  const span = 150;
  const n = span * px;
  final svg = outlined(motif.svg);
  final image = await _picture(
    '<svg xmlns="http://www.w3.org/2000/svg" width="$n" height="$n" '
    'viewBox="0 0 $n $n"><g transform="scale($px) translate(${-from} ${-from})" '
    'fill="none" stroke="#000" '
    'stroke-width="6" stroke-linecap="round" stroke-linejoin="round">'
    '$svg</g></svg>',
    n,
    n,
  );
  final bytes = (await image.toByteData())!;
  final ink = Uint8List(n * n);
  for (var i = 0; i < n * n; i++) {
    if (bytes.getUint8(i * 4 + 3) > 40) ink[i] = 1;
  }
  // Outside: reached from the border without crossing ink.
  final outside = Uint8List(n * n);
  final stack = <int>[];
  void push(int x, int y) {
    if (x < 0 || y < 0 || x >= n || y >= n) return;
    final i = y * n + x;
    if (ink[i] == 1 || outside[i] == 1) return;
    outside[i] = 1;
    stack.add(i);
  }

  for (var i = 0; i < n; i++) {
    push(i, 0);
    push(i, n - 1);
    push(0, i);
    push(n - 1, i);
  }
  while (stack.isNotEmpty) {
    final i = stack.removeLast();
    final x = i % n;
    final y = i ~/ n;
    push(x + 1, y);
    push(x - 1, y);
    push(x, y + 1);
    push(x, y - 1);
  }
  final points = <double>[];
  var extent = 0.0;
  for (var y = 0; y < n; y += px) {
    for (var x = 0; x < n; x += px) {
      if (outside[y * n + x] == 1) continue;
      final ux = x / px + from - 50;
      final uy = y / px + from - 50;
      points
        ..add(ux)
        ..add(uy);
      extent = math.max(extent, math.sqrt(ux * ux + uy * uy));
    }
  }
  return Shape(motif, svg, Float32List.fromList(points), extent);
}

class Packer {
  Packer(this.random, this.heroSizes, {this.inView = false});
  final math.Random random;
  final Map<String, double> heroSizes;
  final bool inView;
  final blocked = Uint8List(gw * gh);
  final dead = Uint8List(gw * gh);
  final placed = <Placed>[];
  Float32List field = Float32List(gw * gh);

  bool fits(Shape shape, double x, double y, double size, double angle) {
    final s = size / 100;
    final c = math.cos(angle) * s;
    final sn = math.sin(angle) * s;
    final p = shape.points;
    for (var i = 0; i < p.length; i += 2) {
      final qx = x + p[i] * c - p[i + 1] * sn;
      final qy = y + p[i] * sn + p[i + 1] * c;
      final gx = (qx / cell).floor() % gw;
      final gy = (qy / cell).floor() % gh;
      if (blocked[gy * gw + gx] == 1) return false;
    }
    return true;
  }

  /// How snug: the mean clear distance under the piece (lower is closer to
  /// its neighbours).
  double slack(Shape shape, double x, double y, double size, double angle) {
    final s = size / 100;
    final c = math.cos(angle) * s;
    final sn = math.sin(angle) * s;
    final p = shape.points;
    var sum = 0.0;
    var count = 0;
    for (var i = 0; i < p.length; i += 14) {
      final qx = x + p[i] * c - p[i + 1] * sn;
      final qy = y + p[i] * sn + p[i + 1] * c;
      final gx = (qx / cell).floor() % gw;
      final gy = (qy / cell).floor() % gh;
      sum += field[gy * gw + gx];
      count++;
    }
    return count == 0 ? 0 : sum / count;
  }

  void place(Shape shape, double x, double y, double size, double angle) {
    placed.add(Placed(shape, x % tileW, y % tileH, size, angle));
    final s = size / 100;
    final c = math.cos(angle) * s;
    final sn = math.sin(angle) * s;
    final p = shape.points;
    final r = (gap / cell).ceil();
    for (var i = 0; i < p.length; i += 2) {
      final qx = x + p[i] * c - p[i + 1] * sn;
      final qy = y + p[i] * sn + p[i + 1] * c;
      final gx = (qx / cell).floor();
      final gy = (qy / cell).floor();
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          if (dx * dx + dy * dy > r * r + 1) continue;
          blocked[((gy + dy) % gh) * gw + (gx + dx) % gw] = 1;
        }
      }
    }
  }

  /// The clear distance at every cell (in cells), wrapping round the tile.
  void measure() {
    const far = 1e9;
    final d = field;
    for (var i = 0; i < d.length; i++) {
      d[i] = blocked[i] == 1 ? 0 : far;
    }
    const diagonal = 1.41421;
    for (var round = 0; round < 2; round++) {
      for (var y = 0; y < gh; y++) {
        final up = ((y - 1) % gh) * gw;
        final row = y * gw;
        for (var x = 0; x < gw; x++) {
          final l = (x - 1) % gw;
          final r = (x + 1) % gw;
          var v = d[row + x];
          v = math.min(v, d[row + l] + 1);
          v = math.min(v, d[up + x] + 1);
          v = math.min(v, d[up + l] + diagonal);
          v = math.min(v, d[up + r] + diagonal);
          d[row + x] = v;
        }
      }
      for (var y = gh - 1; y >= 0; y--) {
        final down = ((y + 1) % gh) * gw;
        final row = y * gw;
        for (var x = gw - 1; x >= 0; x--) {
          final l = (x - 1) % gw;
          final r = (x + 1) % gw;
          var v = d[row + x];
          v = math.min(v, d[row + r] + 1);
          v = math.min(v, d[down + x] + 1);
          v = math.min(v, d[down + l] + diagonal);
          v = math.min(v, d[down + r] + diagonal);
          d[row + x] = v;
        }
      }
    }
  }

  /// The widest gap left: its centre and clear radius in pixels.
  ({double x, double y, double radius, int index})? widestGap() {
    var best = -1;
    var bestValue = 0.0;
    for (var i = 0; i < field.length; i++) {
      if (dead[i] == 1) continue;
      if (field[i] > bestValue) {
        bestValue = field[i];
        best = i;
      }
    }
    if (best < 0) return null;
    return (
      x: (best % gw + 0.5) * cell,
      y: (best ~/ gw + 0.5) * cell,
      radius: bestValue * cell,
      index: best,
    );
  }

  void giveUp(int index) {
    final x = index % gw;
    final y = index ~/ gw;
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        dead[((y + dy) % gh) * gw + (x + dx) % gw] = 1;
      }
    }
  }

  double _wrapDistance(double ax, double ay, double bx, double by) {
    var dx = (ax - bx).abs() % tileW;
    var dy = (ay - by).abs() % tileH;
    if (dx > tileW / 2) dx = tileW - dx;
    if (dy > tileH / 2) dy = tileH - dy;
    return math.sqrt(dx * dx + dy * dy);
  }

  bool apartFromItself(Shape shape, double x, double y, double apart) {
    for (final p in placed) {
      if (p.shape.motif.name != shape.motif.name) continue;
      if (_wrapDistance(x, y, p.x, p.y) < apart) return false;
    }
    return true;
  }

  double _turn(double degrees) =>
      (random.nextDouble() * 2 - 1) * degrees * math.pi / 180;

  /// The heroes, each as far from the others as it can be.
  void placeHeroes(List<Shape> shapes) {
    final centres = <(double, double)>[];
    for (final shape in shapes) {
      final size =
          heroSizes[shape.motif.name]! * (0.95 + random.nextDouble() * 0.1);
      (double, double, double)? best;
      var bestApart = -1.0;
      for (var i = 0; i < 500; i++) {
        // In view: a hero's centre at least 40% of its size inside the
        // phone's edges, so most of it shows.
        final margin = size * 0.4;
        final x =
            inView
                ? (tileW - phoneView) / 2 +
                    margin +
                    random.nextDouble() * (phoneView - 2 * margin)
                : random.nextDouble() * tileW;
        final y = random.nextDouble() * tileH;
        final angle = _turn(20);
        if (!fits(shape, x, y, size, angle)) continue;
        var apart = double.infinity;
        for (final c in centres) {
          apart = math.min(apart, _wrapDistance(x, y, c.$1, c.$2));
        }
        if (apart > bestApart) {
          bestApart = apart;
          best = (x, y, angle);
        }
      }
      if (best == null) continue;
      place(shape, best.$1, best.$2, size, best.$3);
      centres.add((best.$1, best.$2));
    }
  }

  /// One piece into the gap at ([gx], [gy]): the biggest of [sizes] that
  /// fits, turned and nudged to sit closest to its neighbours.
  ({double x, double y, double size, double angle, double slack})? seat(
    Shape shape,
    double gx,
    double gy,
    double radius,
    List<double> sizes, {
    required double turn,
    int tries = 70,
  }) {
    for (final size in sizes) {
      ({double x, double y, double size, double angle, double slack})? best;
      for (var i = 0; i < tries; i++) {
        final reach = i == 0 ? 0.0 : random.nextDouble() * radius * 0.55;
        final direction = random.nextDouble() * math.pi * 2;
        final x = gx + math.cos(direction) * reach;
        final y = gy + math.sin(direction) * reach;
        final angle = _turn(turn);
        if (!fits(shape, x, y, size, angle)) continue;
        final value = slack(shape, x, y, size, angle);
        if (best == null || value < best.slack) {
          best = (x: x, y: y, size: size, angle: angle, slack: value);
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  void fill({
    required List<Shape> mediums,
    required List<Shape> smallShapes,
    required List<Shape> gapShapes,
    required Shape ring,
  }) {
    final queue = [...mediums]..shuffle(random);
    var given = 0;
    for (var step = 0; step < 4000; step++) {
      measure();
      final hole = widestGap();
      if (hole == null || hole.radius < 13) break;
      var done = false;

      // A wide gap: the best-fitting of the next few medium pieces.
      if (hole.radius >= 58) {
        ({double x, double y, double size, double angle, double slack})? best;
        Shape? bestShape;
        for (var k = 0; k < math.min(6, queue.length); k++) {
          final shape = queue[(given + k) % queue.length];
          if (!apartFromItself(shape, hole.x, hole.y, 780)) continue;
          final seated = seat(shape, hole.x, hole.y, hole.radius, const [
            225,
            208,
            192,
            176,
            160,
          ], turn: 32);
          if (seated == null) continue;
          if (best == null ||
              seated.size > best.size ||
              (seated.size == best.size && seated.slack < best.slack)) {
            best = seated;
            bestShape = shape;
          }
        }
        if (best != null) {
          place(bestShape!, best.x, best.y, best.size, best.angle);
          queue.remove(bestShape);
          queue.add(bestShape);
          given = 0;
          done = true;
        }
      }

      // A middling gap: a small piece, as big as the gap takes.
      if (!done && hole.radius >= 30) {
        final order = [...smallShapes]..shuffle(random);
        for (final shape in order) {
          if (!apartFromItself(shape, hole.x, hole.y, 260)) continue;
          final most = (hole.radius * 1.5 * 100 / shape.extent).clamp(
            64.0,
            128.0,
          );
          final seated = seat(
            shape,
            hole.x,
            hole.y,
            hole.radius,
            [most, most * 0.86, most * 0.74, most * 0.62],
            turn: 50,
            tries: 40,
          );
          if (seated == null) continue;
          place(shape, seated.x, seated.y, seated.size, seated.angle);
          done = true;
          break;
        }
      }

      // A narrow gap: a sparkle or a heart; the narrowest, a ring.
      if (!done) {
        final shape =
            hole.radius >= 19
                ? gapShapes[random.nextInt(gapShapes.length)]
                : ring;
        // Its drawing across, in tile pixels.
        final across =
            hole.radius >= 19
                ? (hole.radius * 1.8).clamp(30.0, 46.0)
                : (hole.radius * 1.3).clamp(15.0, 20.0);
        final most = across * 50 / shape.extent;
        final seated = seat(
          shape,
          hole.x,
          hole.y,
          hole.radius * 0.5,
          [most, most * 0.82, most * 0.66],
          turn: 40,
          tries: 12,
        );
        if (seated != null) {
          place(shape, seated.x, seated.y, seated.size, seated.angle);
          done = true;
        }
      }
      if (!done) giveUp(hole.index);
    }
  }
}

String _instance(Placed p, double x, double y) {
  final s = p.size / 100;
  String f(double v) => v.toStringAsFixed(2);
  return '<g transform="translate(${f(x)} ${f(y)}) '
      'rotate(${f(p.angle * 180 / math.pi)}) scale(${f(s)}) '
      'translate(-50 -50)" stroke-width="${f(lineW / s)}">${p.shape.svg}</g>';
}

/// The tile's drawing: a piece over an edge is drawn again on the far side.
String tileBody(List<Placed> placed) {
  final out = StringBuffer();
  for (final p in placed) {
    final reach = p.shape.extent * p.size / 100 + lineW;
    for (final dx in [-tileW, 0, tileW]) {
      for (final dy in [-tileH, 0, tileH]) {
        final x = p.x + dx;
        final y = p.y + dy;
        if (x + reach < 0 ||
            x - reach > tileW ||
            y + reach < 0 ||
            y - reach > tileH) {
          continue;
        }
        out.write(_instance(p, x, y));
      }
    }
  }
  return out.toString();
}

String _group(String body, String stroke) =>
    '<g fill="none" stroke="$stroke" stroke-linecap="round" '
    'stroke-linejoin="round">$body</g>';

Future<void> _write(ui.Image image, String path) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<Map<String, Shape>> _shapes(List<Motif> motifs) async => {
  for (final motif in motifs) motif.name: await _shape(motif),
};

Future<void> _render(String key, PatternV2 set) async {
  final shapes = await _shapes(set.motifs);
  final random = math.Random(set.seed);
  final packer = Packer(random, set.heroSizes, inView: set.heroesInView);
  final heroShapes = [for (final name in set.heroOrder) shapes[name]!]
    ..shuffle(random);
  packer.placeHeroes(heroShapes);
  packer.fill(
    mediums: [
      for (final motif in set.motifs)
        if (motif.tier != MotifTier.filler &&
            !set.heroSizes.containsKey(motif.name) &&
            !set.smalls.contains(motif.name))
          shapes[motif.name]!,
    ],
    smallShapes: [for (final name in set.smalls) shapes[name]!],
    gapShapes: [for (final name in set.gapPieces) shapes[name]!],
    ring: shapes[set.ringPiece]!,
  );
  final counts = <String, int>{};
  for (final p in packer.placed) {
    counts[p.shape.motif.name] = (counts[p.shape.motif.name] ?? 0) + 1;
  }
  // ignore: avoid_print
  print('$key placed ${packer.placed.length}: $counts');

  final body = tileBody(packer.placed);
  final shown = body.replaceAll('#000', '#C9C9C9');
  await _write(
    await _picture(
      '<svg xmlns="http://www.w3.org/2000/svg" width="$tileW" '
      'height="$tileH" viewBox="0 0 $tileW $tileH">'
      '${_group(body, '#000')}</svg>',
      tileW,
      tileH,
    ),
    set.asset,
  );

  // As a phone shows it (the tile at 85% of the chat's width per 1024
  // pixels, centred, repeating down), in the chat's light colours.
  const phoneW = 1205;
  const phoneH = 2607;
  final shift = -(tileW - phoneW) / 2;
  await _write(
    await _picture(
      '<svg xmlns="http://www.w3.org/2000/svg" width="$phoneW" '
      'height="$phoneH" viewBox="0 0 $phoneW $phoneH">'
      '<rect width="$phoneW" height="$phoneH" fill="#F5F5F5"/>'
      '<g transform="translate($shift 0)">${_group(shown, '#C9C9C9')}</g>'
      '<g transform="translate($shift $tileH)">'
      '${_group(shown, '#C9C9C9')}</g></svg>',
      phoneW,
      phoneH,
    ),
    'build/chat_pattern/${key}_v2_preview.png',
  );
}

/// Every drawing of a set at the size the tile draws it (heroes at their
/// size, mediums at the biggest medium size, smalls at 110, fillers at 46),
/// in the tile's line weight, with its name and tier under it.
Future<void> _sheet(String key, PatternV2 set) async {
  double sizeOf(Motif m) {
    if (set.heroSizes.containsKey(m.name)) return set.heroSizes[m.name]!;
    if (set.smalls.contains(m.name)) return 110;
    if (m.tier == MotifTier.filler) return 46;
    return mediumSizes.first;
  }

  final own = [
    for (final m in set.motifs)
      if (!attuneMotifs.contains(m) || key == 'standard') m,
  ];
  const cellSize = 380.0;
  const columns = 5;
  final rows = (own.length / columns).ceil();
  const label = 36.0;
  final width = (cellSize * columns).toInt();
  final height = (rows * (cellSize + label)).toInt();
  final out = StringBuffer(
    '<svg xmlns="http://www.w3.org/2000/svg" width="$width" '
    'height="$height" viewBox="0 0 $width $height">'
    '<rect width="$width" height="$height" fill="#F5F5F5"/>',
  );
  for (var i = 0; i < own.length; i++) {
    final m = own[i];
    final size = sizeOf(m);
    final cx = (i % columns + 0.5) * cellSize;
    final cy = (i ~/ columns) * (cellSize + label) + cellSize / 2;
    out
      ..write(
        '<rect x="${cx - size / 2}" y="${cy - size / 2}" '
        'width="$size" height="$size" fill="none" stroke="#E2E2E2" '
        'stroke-width="1"/>',
      )
      ..write(
        _group(
          _instance(
            Placed(
              Shape(m, outlined(m.svg), Float32List(0), 0),
              cx,
              cy,
              size,
              0,
            ),
            cx,
            cy,
          ).replaceAll('#000', '#8A8A8A'),
          '#8A8A8A',
        ),
      );
  }
  out.write('</svg>');
  final picture = await _picture(out.toString(), width, height);
  // Names under each drawing.
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawImage(picture, ui.Offset.zero, ui.Paint());
  for (var i = 0; i < own.length; i++) {
    final m = own[i];
    final painter = TextPainter(
      text: TextSpan(
        text: '${m.name} (${m.tier.name}, ${sizeOf(m).round()})',
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 22,
          color: ui.Color(0xFF333333),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: cellSize - 10);
    painter.paint(
      canvas,
      ui.Offset(
        (i % columns) * cellSize + 8,
        (i ~/ columns) * (cellSize + label) + cellSize + 4,
      ),
    );
  }
  await _write(
    await recorder.endRecording().toImage(width, height),
    'build/chat_pattern/${key}_v2_sheet.png',
  );
}

void main() {
  const only = String.fromEnvironment('SETS');
  const sheet = String.fromEnvironment('SHEET');
  testWidgets(
    'render the chat patterns, version 2',
    (tester) async {
      await tester.runAsync(() async {
        if (sheet.isNotEmpty) {
          // A real font for the names (tests draw text in blocks).
          final font = File(
            '${Platform.environment['FLUTTER_ROOT'] ?? '/Users/user/Documents/flutter'}'
            '/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
          );
          if (font.existsSync()) {
            await (FontLoader('Roboto')..addFont(
              Future.value(ByteData.sublistView(font.readAsBytesSync())),
            )).load();
          }
          for (final key in sheet.split(',')) {
            await _sheet(key, patternSetsV2[key]!);
          }
          return;
        }
        final keys =
            only.isEmpty ? patternSetsV2.keys.toList() : only.split(',');
        for (final key in keys) {
          await _render(key, patternSetsV2[key]!);
        }
      });
    },
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
