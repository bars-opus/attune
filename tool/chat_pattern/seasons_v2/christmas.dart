// Christmas, second version (owner 2026-12-10): the day's own drawings, so
// the pattern says Christmas at a glance. Twelve heroes (Santa, the tree,
// a snowman, a reindeer, a gingerbread house, the sleigh, the fireplace
// with two stockings, the tree on the car, cocoa for two, presents, a snow
// globe, a wreath) and round them the smaller things of the season.
//
// Same rules as motifs.dart: a 100 x 100 box centred on (50, 50), strokes
// only, one line weight (the renderer sets it), three-quarter views with a
// little depth. The detail in each tier is spaced for the size that tier
// is drawn at (heroes fine, mediums bolder, smalls and fillers plain).
import 'dart:math' as math;

import '../motifs.dart';

String _n(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

String _p(String d, {String extra = ''}) => '<path d="$d"$extra/>';

const _fill = ' fill="#000" stroke="none"';

String _dot(double cx, double cy, double r) =>
    '<circle cx="${_n(cx)}" cy="${_n(cy)}" r="${_n(r)}"$_fill/>';

String _c(double cx, double cy, double r) =>
    '<circle cx="${_n(cx)}" cy="${_n(cy)}" r="${_n(r)}"/>';

String _e(double cx, double cy, double rx, double ry) =>
    '<ellipse cx="${_n(cx)}" cy="${_n(cy)}" rx="${_n(rx)}" ry="${_n(ry)}"/>';

String _r(double x, double y, double w, double h, double rx) =>
    '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(w)}" height="${_n(h)}" rx="${_n(rx)}"/>';

String _g(String transform, Iterable<String> body) =>
    '<g transform="$transform">${body.join()}</g>';

/// [body] again on the other side of the box's middle.
String _mirror(Iterable<String> body) =>
    _g('translate(100 0) scale(-1 1)', body);

/// A rounded rectangle as path data (to hide what's behind it).
String _rectD(double x, double y, double w, double h, double rx) =>
    'M${_n(x + rx)} ${_n(y)} H${_n(x + w - rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x + w)} ${_n(y + rx)} V${_n(y + h - rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x + w - rx)} ${_n(y + h)} H${_n(x + rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x)} ${_n(y + h - rx)} V${_n(y + rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x + rx)} ${_n(y)} Z';

/// An ellipse as path data.
String _ellD(double cx, double cy, double rx, double ry) =>
    'M${_n(cx - rx)} ${_n(cy)} a${_n(rx)} ${_n(ry)} 0 1 0 ${_n(2 * rx)} 0 '
    'a${_n(rx)} ${_n(ry)} 0 1 0 ${_n(-2 * rx)} 0 Z';

String _discD(double cx, double cy, double r) => _ellD(cx, cy, r, r);

var _clipIds = 0;

/// Draws [back] only outside [front] (path data, turned by [transform]):
/// whatever stands in front hides the lines behind it, as in a drawing.
String _behind(String front, Iterable<String> back, {String transform = ''}) {
  final id = 'x${_clipIds++}';
  final t = transform.isEmpty ? '' : ' transform="$transform"';
  return '<clipPath id="$id"><path$t clip-rule="evenodd" '
      'd="M-400 -400 H500 V500 H-400 Z $front"/></clipPath>'
      '<g clip-path="url(#$id)">${back.join()}</g>';
}

/// [back] behind every one of [fronts] (which may overlap each other).
String _behindAll(Iterable<String> fronts, Iterable<String> back) {
  var body = back.join();
  for (final front in fronts) {
    body = _behind(front, [body]);
  }
  return body;
}

/// Draws [body] only inside [shape] (path data).
String _within(String shape, Iterable<String> body) {
  final id = 'x${_clipIds++}';
  return '<clipPath id="$id"><path d="$shape"/></clipPath>'
      '<g clip-path="url(#$id)">${body.join()}</g>';
}

/// The outline of [shapes] taken together (each a closed path).
String _union(List<String> shapes) =>
    [
      for (var i = 0; i < shapes.length; i++)
        _behindAll(
          [
            for (var j = 0; j < shapes.length; j++)
              if (j != i) shapes[j],
          ],
          [_p(shapes[i])],
        ),
    ].join();

/// A five-point star's path data, [r] to each point.
String _starD(double cx, double cy, double r, {double inner = 0.45}) {
  final pts = <String>[];
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rr = i.isEven ? r : r * inner;
    pts.add('${_n(cx + rr * math.cos(a))} ${_n(cy + rr * math.sin(a))}');
  }
  return 'M${pts.join(' L')} Z';
}

/// [n] soft bumps along the line from (x1, y1) to (x2, y2), each rising
/// [depth] to the left of the way it runs (so upward when drawn rightward).
String _bumps(
  double x1,
  double y1,
  double x2,
  double y2,
  int n,
  double depth, {
  bool move = true,
}) {
  final dx = (x2 - x1) / n;
  final dy = (y2 - y1) / n;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = dy / len * depth * 2;
  final ny = -dx / len * depth * 2;
  final out = StringBuffer('${move ? 'M' : 'L'}${_n(x1)} ${_n(y1)}');
  for (var i = 0; i < n; i++) {
    out.write(' q${_n(dx / 2 + nx)} ${_n(dy / 2 + ny)} ${_n(dx)} ${_n(dy)}');
  }
  return out.toString();
}

/// A fluffy closed outline: [n] even bumps round an ellipse, each [depth]
/// proud of it (negative: scooped into it), the first cusp [turn] round.
String _cloudD(
  double cx,
  double cy,
  double rx,
  double ry,
  int n,
  double depth, {
  double turn = 0,
}) {
  // Points evenly spaced along the ellipse (not by angle), so the bumps
  // are the same size on its flat and its tight parts.
  const steps = 720;
  final lengths = <double>[0];
  for (var i = 1; i <= steps; i++) {
    final a0 = turn + (i - 1) * 2 * math.pi / steps;
    final a1 = turn + i * 2 * math.pi / steps;
    final dx = rx * (math.cos(a1) - math.cos(a0));
    final dy = ry * (math.sin(a1) - math.sin(a0));
    lengths.add(lengths.last + math.sqrt(dx * dx + dy * dy));
  }
  double angleAt(double length) {
    var i = 1;
    while (i < steps && lengths[i] < length) {
      i++;
    }
    final t = (length - lengths[i - 1]) / (lengths[i] - lengths[i - 1]);
    return turn + (i - 1 + t) * 2 * math.pi / steps;
  }

  final total = lengths.last;
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final a = angleAt(total * i / n);
    final x = cx + rx * math.cos(a);
    final y = cy + ry * math.sin(a);
    if (i == 0) {
      out.write('M${_n(x)} ${_n(y)}');
      continue;
    }
    final before = angleAt(total * (i - 1) / n);
    final px = cx + rx * math.cos(before);
    final py = cy + ry * math.sin(before);
    final m = angleAt(total * (i - 0.5) / n);
    // The outward normal at the bump's middle.
    var nx = ry * math.cos(m);
    var ny = rx * math.sin(m);
    final nl = math.sqrt(nx * nx + ny * ny);
    nx /= nl;
    ny /= nl;
    final peakX = cx + rx * math.cos(m) + nx * depth;
    final peakY = cy + ry * math.sin(m) + ny * depth;
    out.write(
      ' Q${_n(2 * peakX - (px + x) / 2)} ${_n(2 * peakY - (py + y) / 2)} '
      '${_n(x)} ${_n(y)}',
    );
  }
  return '$out Z';
}

/// A stadium (a thick line with round ends) from (x1, y1) to (x2, y2).
String _capD(double x1, double y1, double x2, double y2, double r) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = -dy / len * r;
  final ny = dx / len * r;
  return 'M${_n(x1 + nx)} ${_n(y1 + ny)} L${_n(x2 + nx)} ${_n(y2 + ny)} '
      'A${_n(r)} ${_n(r)} 0 0 0 ${_n(x2 - nx)} ${_n(y2 - ny)} '
      'L${_n(x1 - nx)} ${_n(y1 - ny)} '
      'A${_n(r)} ${_n(r)} 0 0 0 ${_n(x1 + nx)} ${_n(y1 + ny)} Z';
}

/// A paddle leaf from its stalk end (x1, y1) to its round tip (x2, y2).
String _leafD(double x1, double y1, double x2, double y2, double w) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = -dy / len * w;
  final ny = dx / len * w;
  String pt(double t, double s) =>
      '${_n(x1 + dx * t + nx * s)} ${_n(y1 + dy * t + ny * s)}';
  return 'M${pt(0, 0)} C${pt(0.25, 1)} ${pt(1.04, 1)} ${pt(1, 0)} '
      'C${pt(1.04, -1)} ${pt(0.25, -1)} ${pt(0, 0)} Z';
}

/// A leaf pointed at both ends, from (x1, y1) to (x2, y2), [w] half across.
String _pointLeafD(double x1, double y1, double x2, double y2, double w) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = -dy / len * w * 2;
  final ny = dx / len * w * 2;
  final mx = x1 + dx * 0.45, my = y1 + dy * 0.45;
  return 'M${_n(x1)} ${_n(y1)} Q${_n(mx + nx)} ${_n(my + ny)} ${_n(x2)} ${_n(y2)} '
      'Q${_n(mx - nx)} ${_n(my - ny)} ${_n(x1)} ${_n(y1)} Z';
}

/// A holly leaf from its stalk end (x1, y1) to its tip (x2, y2): [w] half
/// across at its widest, with a spike at each of [at] along each side.
String _hollyD(
  double x1,
  double y1,
  double x2,
  double y2,
  double w, {
  List<double> at = const [0.24, 0.54, 0.82],
  List<double> wide = const [0.92, 1, 0.66],
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = -dy / len * w;
  final ny = dx / len * w;
  String pt(double t, double s) =>
      '${_n(x1 + dx * t + nx * s)} ${_n(y1 + dy * t + ny * s)}';
  final out = StringBuffer('M${pt(0, 0)}');
  for (final side in [1.0, -1.0]) {
    final ts = side > 0 ? at : at.reversed.toList();
    final ws = side > 0 ? wide : wide.reversed.toList();
    var from = side > 0 ? 0.0 : 1.0;
    var fromW = 0.0;
    for (var i = 0; i < ts.length; i++) {
      final scoop = math.min(fromW == 0 ? ws[i] : fromW, ws[i]) * 0.42;
      out.write(
        ' Q${pt((from + ts[i]) / 2, side * scoop)} ${pt(ts[i], side * ws[i])}',
      );
      from = ts[i];
      fromW = ws[i];
    }
    final end = side > 0 ? 1.0 : 0.0;
    out.write(' Q${pt((from + end) / 2, side * fromW * 0.42)} ${pt(end, 0)}');
  }
  return '$out Z';
}

/// The vein down a leaf drawn from (x1, y1) to (x2, y2).
String _vein(double x1, double y1, double x2, double y2) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  return 'M${_n(x1 + dx * 0.14)} ${_n(y1 + dy * 0.14)} '
      'L${_n(x1 + dx * 0.8)} ${_n(y1 + dy * 0.8)}';
}

/// A ribbon bow tied at ([cx], [cy]), [s] across its two loops: its
/// drawing, and its solid parts (to hide what it is tied on).
({String svg, List<String> fronts}) _bow(
  double cx,
  double cy,
  double s, {
  bool tails = true,
  bool creases = false,
}) {
  final k = s / 36;
  String q(double x, double y) => '${_n(cx + x * k)} ${_n(cy + y * k)}';
  final left =
      'M${q(0, 0)} C${q(-5, -9)} ${q(-17, -11)} ${q(-18, -3)} '
      'C${q(-19, 5)} ${q(-7, 5)} ${q(0, 0)} Z';
  final right =
      'M${q(0, 0)} C${q(5, -9)} ${q(17, -11)} ${q(18, -3)} '
      'C${q(19, 5)} ${q(7, 5)} ${q(0, 0)} Z';
  final knot = _discD(cx, cy, 3.4 * k);
  final tailD =
      'M${q(-2.6, 1.8)} L${q(-12, 13)} L${q(-8.3, 12.6)} L${q(-7.5, 16.6)} '
      'L${q(0, 6.5)} L${q(7.5, 16.6)} L${q(8.3, 12.6)} L${q(12, 13)} '
      'L${q(2.6, 1.8)} Z';
  return (
    svg:
        _behind(knot, [
          _p(left),
          _p(right),
          if (tails) _behindAll([left, right], [_p(tailD)]),
          if (creases)
            _p(
              'M${q(-3, -0.6)} C${q(-7, -3.4)} ${q(-10, -4.4)} ${q(-13, -4)} '
              'M${q(3, -0.6)} C${q(7, -3.4)} ${q(10, -4.4)} ${q(13, -4)}',
            ),
        ]) +
        _p(knot),
    fronts: [left, right, knot, if (tails) tailD],
  );
}

/// The point at [t] along a cubic curve, and the way it runs there (degrees).
({double x, double y, double angle}) _onCurve(
  List<double> a,
  List<double> b,
  List<double> c,
  List<double> d,
  double t,
) {
  final u = 1 - t;
  double f(int i) =>
      u * u * u * a[i] +
      3 * u * u * t * b[i] +
      3 * u * t * t * c[i] +
      t * t * t * d[i];
  double df(int i) =>
      3 * u * u * (b[i] - a[i]) +
      6 * u * t * (c[i] - b[i]) +
      3 * t * t * (d[i] - c[i]);
  return (x: f(0), y: f(1), angle: math.atan2(df(1), df(0)) * 180 / math.pi);
}

/// A snowflake: six arms [r] long from ([cx], [cy]), each with a pair of
/// barbs [len] long at every distance in [barbs].
String _flake(
  double cx,
  double cy,
  double r,
  Map<double, double> barbs, {
  double from = 0,
}) {
  final arm = StringBuffer('M0 ${_n(-from)} V${_n(-r)}');
  barbs.forEach((at, len) {
    final x = len * 0.866;
    final y = -at - len * 0.5;
    arm.write(
      ' M0 ${_n(-at)} L${_n(-x)} ${_n(y)} M0 ${_n(-at)} L${_n(x)} ${_n(y)}',
    );
  });
  return [
    for (var i = 0; i < 6; i++)
      _g('translate(${_n(cx)} ${_n(cy)}) rotate(${i * 60})', [_p('$arm')]),
  ].join();
}

// ---- The heroes ----

/// The tree: three tiers of boughs, a star, garlands and baubles.
String _tree() {
  const top =
      'M50 16.5 C46 25 38 33 29 38 q7 4.5 14 1 q7 4.5 14 0 q7 3.5 14 -1 '
      'C62 33 54 25 50 16.5 Z';
  const middle =
      'M44 30 C40 42 30 53 19 59 q7.8 5.5 15.5 1.5 q7.8 5 15.5 0.5 '
      'q7.7 4.5 15.5 -0.5 q7.7 4 15.5 -1.5 C70 53 60 42 56 30 Z';
  const bottom =
      'M40 52 C36 64 24 76 10 82 q8 5.5 16 1.5 q8 5 16 0.5 q8 4.5 16 0 '
      'q8 4.5 16 -0.5 q8 4 16 -1.5 C76 76 64 64 60 52 Z';
  return [
    _p(_starD(50, 10.5, 7)),
    _p(top),
    _behind(top, [_p(middle)]),
    _behind(middle, [_p(bottom)]),
    _p('M44.5 86 V93.5 H55.5 V86'),
    // Garlands.
    _p('M42 30.4 C46.6 34.4 53.4 34.4 58 30.4'),
    _p('M31 52 C41 57.8 59 57.8 69 52'),
    _p('M24.6 74 C38 80.8 62 80.8 75.4 74'),
    // Baubles.
    _dot(50, 25, 1.6),
    _c(41.5, 47.5, 2.4),
    _dot(50, 45.4, 1.7),
    _c(58.5, 47.5, 2.4),
    _dot(33, 70, 1.7),
    heart(50, 69.5, 6.5),
    _dot(67, 70, 1.7),
    sparkle(20, 24, 4.5),
    sparkle(81, 30, 3.6),
  ].join();
}

/// A snowman: top hat, scarf, carrot nose, twig arms.
String _snowman() {
  const turn = 'rotate(-9 50 20)';
  final brim = _ellD(50, 20, 15, 3.6);
  const scarf =
      'M36.5 45.5 C44 51 56 51 63.5 45.5 L66 52 C57 58.5 43 58.5 34 52 Z';
  const tail = 'M58 56 L61 70.5 L69 68.5 L65.5 53 Z';
  return [
    // The hat.
    _g(turn, [
      _behind('M40.5 8 H59.5 V19.5 H40.5 Z', [_e(50, 20, 15, 3.6)]),
      _e(50, 8, 9.5, 2.6),
      _p('M40.5 8 V19.5 A9.5 2.4 0 0 0 59.5 19.5 V8'),
      _p('M40.5 14.5 A9.5 2.4 0 0 0 59.5 14.5'),
    ]),
    // The head.
    _behind(brim, transform: turn, [
      _behind(scarf, [_c(50, 36, 14.5)]),
    ]),
    _dot(44.5, 33, 1.6),
    _dot(54.5, 32.5, 1.6),
    _p('M49.5 36.5 L62 39.6 L49.5 41.5 Z'),
    for (final d in [
      [41.6, 42.6],
      [44.6, 45.2],
      [48.6, 46.6],
      [52.8, 46.4],
      [56.4, 44.6],
    ])
      _dot(d[0], d[1], 0.9),
    // The scarf.
    _p(scarf),
    _p('M43 50.4 l-1 6.4 M50 51.2 v6.6 M57 50.4 l1 6.4'),
    _behind(scarf, [_p(tail), _p('M59.6 63.6 l8 -2')]),
    // The body.
    _behindAll([scarf, tail], [_c(50, 71, 21.5)]),
    _dot(47, 66, 1.7),
    _dot(46.5, 75.5, 1.7),
    // Twig arms.
    _p('M30 63.5 L13 50 M19.4 55 L18 47 M19.4 55 L11.5 56.5'),
    _p('M71.2 65 L88 52 M81.6 57 L83.5 49 M81.6 57 L90 58.5'),
    // Snow.
    _p('M6 92 C14 88.5 24 88.5 31 90.6 M69 90.6 C76 88.5 86 88.5 94 92'),
    _c(20, 26, 1.5),
    _c(82, 24, 1.5),
    _c(78, 38, 1.3),
    _c(14, 38, 1.3),
  ].join();
}

/// A reindeer: antlers hung with a bauble and a heart, a big nose, a scarf.
String _reindeer() {
  const head =
      'M50 29 C36 29 27 38 27 50 C27 58 31 62 33 66 C35 74 41 80 50 80 '
      'C59 80 65 74 67 66 C69 62 73 58 73 50 C73 38 64 29 50 29 Z';
  final antler = _union([
    _capD(41, 32, 31, 9, 2.3),
    _capD(36.5, 21, 43, 9.5, 2.3),
    _capD(33.6, 15.5, 21, 11.5, 2.3),
  ]);
  final ear = [
    _p('M29 43.5 C22 34 12 34 8 39 C11 47 20 50.5 28.5 48.5'),
    _p('M24.5 43.5 C20 40.5 16 40.5 13 41.5'),
  ];
  return [
    _behind(head, [
      antler,
      _mirror([antler]),
      ...ear,
      _mirror(ear),
      // The scarf.
      _p('M29.5 73 C38 78 62 78 70.5 73 L75 81 C64 91 36 91 25 81 Z'),
    ]),
    _p(head),
    _p(
      'M34 76.8 l-3.4 7.4 M44.5 80.2 l-1.4 7.8 M55.5 80.2 l1.4 7.8 '
      'M66 76.8 l3.4 7.4',
    ),
    _dot(40, 51, 2.3),
    _dot(60, 51, 2.3),
    for (final d in [
      [32.6, 58.0],
      [36.4, 60.4],
      [37.0, 56.4],
      [67.4, 58.0],
      [63.6, 60.4],
      [63.0, 56.4],
    ])
      _dot(d[0], d[1], 0.85),
    _e(50, 64, 6.5, 4.8),
    _p('M46.2 63 c0.8 -1.5 2.2 -2.2 3.8 -2.2'),
    _p('M50 68.8 V72 M44.5 72.5 C46 75.5 49 75 50 72 C51 75 54 75.5 55.5 72.5'),
    // Hung on the antlers.
    _p('M21 13.8 V18'),
    _c(21, 21.6, 3.6),
    _p('M79 13.8 V18'),
    heart(79, 22, 8),
  ].join();
}

/// A gingerbread house: iced roof, a heart over the door, gumdrops.
String _gingerbreadHouse() {
  const chimney = 'M67 30 V10.5 H75.5 V30 Z';
  return [
    // The iced gable.
    _p(
      'M18 56 L13.5 54.5 L37 21 L60.5 54.5 L56 56 '
      '${_bumps(56, 56, 37, 29.5, 4, 1.8, move: false)} '
      '${_bumps(37, 29.5, 18, 56, 4, 1.8, move: false)}',
    ),
    // The roof.
    _behind(chimney, [
      _p('M37 21 L68 15 L91 45.5'),
      _p(_bumps(44.8, 32.2, 75.7, 25.5, 5, -1.9)),
      _p(_bumps(52.7, 43.3, 83.4, 35.5, 5, -1.9)),
    ]),
    _p(_bumps(60.5, 54.5, 91, 45.5, 5, -2.2)),
    _c(52, 23.4, 1.7),
    _c(64.4, 33.6, 1.7),
    _c(80.6, 41.6, 1.7),
    _p('M67 26 V10.5 H75.5 V25'),
    _p('M65.5 10.5 c0 -4.4 11.5 -4.4 11.5 0 c0 3.4 -11.5 3.4 -11.5 0 z'),
    // The walls.
    _p('M19 56 V86 H56 V56'),
    _p('M56 86 L85 80 V49'),
    // The door, and a heart over it.
    _p('M30 86 V70.5 a7 7 0 0 1 14 0 V86'),
    _dot(40.6, 78, 1.2),
    heart(37, 47.5, 9, filled: true),
    _c(25, 62, 2),
    _c(49.5, 62, 2),
    _p('M20.5 86 a3.2 3.2 0 0 1 6.4 0 M47.6 86 a3.2 3.2 0 0 1 6.4 0'),
    // The side windows.
    _p(
      'M61.5 60.4 l7.5 -1.6 v11 l-7.5 1.6 z M65.25 59.6 v11 M61.5 66 l7.5 -1.6',
    ),
    _p(
      'M73.5 57.8 l7.5 -1.6 v11 l-7.5 1.6 z M77.25 57 v11 M73.5 63.4 l7.5 -1.6',
    ),
    // Snow on the ground.
    _p(
      'M4 89 c2 -1.6 4 -2.4 6 -2.8 M13 86 c2 -0.2 4 -0.2 6 0 '
      'M85 80.5 c4 -1.5 7.5 0 10 2.6',
    ),
    // A lollipop by the wall.
    _c(11, 70.6, 5.4),
    _p('M11 70.6 c1.6 -2 4 0.6 2 2.6 c-2.6 2.4 -6.4 -1.4 -3.6 -4.6'),
    _p('M11 76 V87'),
    heart(79, 6.5, 5),
  ].join();
}

/// Santa's sleigh, with his sack and a present.
String _sleigh() {
  const body =
      'M26 70 C14 67 9 50 13 37 C15 29 25 26 28 33 C30 42 34 50 45 50 H61 '
      'C71 50 77 46 79 38 C80.6 31 89 30 91 36.6 C93 48 84 70 68 70 Z';
  const gift = 'M61 52 V30.5 H59.5 V24.5 H79.5 V30.5 H78 V52 Z';
  return [
    _behind(body, [
      // The sack.
      _behind(gift, [
        _p(
          'M33.6 54 C28.6 41 31.6 27 42 23 C40 20.4 41 17 44 16 '
          'C47.6 18 52 18 55.6 16 C58.6 17 59.6 20.4 57.6 23 '
          'C68 27 71 41 66 54',
        ),
        _p('M42 23 C47 25 52.6 25 57.6 23'),
        _p('M39.6 31 c-2.4 4.6 -3.2 9.6 -2.8 14.6'),
        _p(_starD(50, 37.6, 5.2)),
      ]),
      // The present.
      _p('M61 52 V30.5 H78 V52'),
      _p('M59.5 24.5 H79.5 V30.5 H59.5 Z'),
      _p('M67 30.5 V52 M72 30.5 V52'),
      _p(
        'M69.5 24.5 c-2.4 -6.4 -10.4 -6 -8.4 -1.6 c1.2 2.4 5.4 2.2 8.4 1.6 z '
        'M69.5 24.5 c2.4 -6.4 10.4 -6 8.4 -1.6 c-1.2 2.4 -5.4 2.2 -8.4 1.6 z',
      ),
    ]),
    _p(body),
    // Its scrolls and trim.
    _p('M23 31.6 C19 30.6 16.4 34 17.8 37.2 C19 39.8 22.8 39 22.6 36.2'),
    _p('M85 35.4 C88 34.8 89.8 38.2 88.2 40.4 C86.8 42.2 84.2 41.4 84.4 39.4'),
    _p('M20.6 58 C24 63 30 64.6 38 64.6 H66 C74 64.6 80.6 60.6 84.4 54.6'),
    heart(53, 57.6, 8, filled: true),
    // The runner.
    _p(
      'M8 88 H74 C88 88 96.6 79 94.6 69 C93.4 63 86.6 62.4 85.6 67 '
      'C85 70 87.6 71.6 89.6 70.4',
    ),
    _p('M36 70.6 C36 80 30.6 86 23 88 M62 70.6 C62 80 67.4 86 75 88'),
  ].join();
}

/// The fireplace: a fire, two stockings, a photo of two on the mantel.
String _fireplace() {
  const flame =
      'M50 82 C41 78.5 41.5 70.5 46.5 66 C46.6 69.6 48 71 49.6 71.4 '
      'C48.6 66 51 62 54.4 59.6 C54.4 66 59.4 69.6 58.6 76 C58 80 54.4 82 50 82 Z';
  final stocking = [
    _p('M25 34 V37.5'),
    _r(19.5, 37.5, 11, 4.6, 1.4),
    _p(
      'M21 42.1 V51.5 c0 4.6 3.4 7.4 7.6 7.4 h3.2 c3.6 0 3.6 -5.6 0 -5.6 '
      'h-1.4 c-1 0 -1.4 -0.6 -1.4 -1.8 V42.1',
    ),
  ];
  return [
    // The mantel.
    _p('M10 27 L16 21 H84 L90 27'),
    _p('M10 27 H90 V34 H10 Z'),
    // The surround and hearth.
    _p('M16 34 V88 M84 34 V88'),
    _p('M10 88 H90 V94 H10 Z'),
    _p('M32.5 88 V66 C32.5 51.5 67.5 51.5 67.5 66 V88'),
    _p('M37 88 V66.5 C37 56.6 63 56.6 63 66.5 V88'),
    // The fire.
    _behind(flame, [_r(39.6, 81.6, 20.8, 6.4, 3.2)]),
    _p(flame),
    _p('M50.4 79.6 c-3.4 -1.8 -3.4 -5.4 -0.2 -8.4 c3.6 2.8 3.6 6.6 0.2 8.4 z'),
    // The stockings.
    ...stocking,
    _mirror(stocking),
    // Bricks.
    _p(
      'M16 68 H32.5 M16 78 H32.5 M25 68 V78 M21 78 V88 '
      'M84 68 H67.5 M84 78 H67.5 M75 68 V78 M79 78 V88',
    ),
    // On the mantel: a candle, a photo of two, a little tree.
    _p('M22 21 V12.5 H28 V21 M25 12.5 V10.5'),
    _p('M25 10 c-2.4 -1.6 -1.6 -4.4 0 -6.4 c1.6 2 2.4 4.8 0 6.4 z'),
    _r(41, 6.5, 18, 14.5, 1.5),
    heart(50, 14, 8),
    _p('M74 6 L68.5 13.5 H71 L66.5 19 H81.5 L77 13.5 H79.5 Z M74 19 V21'),
  ].join();
}

/// Santa: his hat, his nose, his beard.
String _santa() {
  final nose = _ellD(50, 56.5, 4.6, 3.9);
  final pom = _cloudD(85.4, 38.6, 5.6, 5.6, 7, 1.3);
  final brim =
      '${_bumps(26, 35, 74, 35, 6, 1.4)} a5 5 0 0 1 0 10 '
      '${_bumps(74, 45, 26, 45, 6, 1.4, move: false)} a5 5 0 0 1 0 -10 Z';
  const beard =
      'M24 45.6 C18 48 17 56 22 60 C18 65 20 72 26 74 C25 81 31 86 37.5 85 '
      'C40 91 47 93.4 50 89.4';
  const moustache =
      'M50 60 C46 55.6 37.4 56 31.4 62.4 C38 66.6 46.4 65.4 50 60 Z';
  return [
    // The hat.
    _behind(pom, [
      _p('M24.5 35 C22 22 38 8 56 9 C72 10 84 22 86 34'),
      _p('M75.5 35 C75 30 72 25.5 68 22.5 C74 23 79 28 81.5 34'),
    ]),
    _p('M68 22.5 C65 19.4 61.6 17.6 58 16.8'),
    _p(pom),
    _p(brim),
    // The face.
    _dot(41, 51.6, 1.9),
    _dot(59, 51.6, 1.9),
    _behind(nose, [
      _p(moustache),
      _mirror([_p(moustache)]),
    ]),
    _p(nose),
    _p('M45.6 66.4 c2 2.8 6.8 2.8 8.8 0'),
    // The beard.
    _p(beard),
    _mirror([_p(beard)]),
  ].join();
}

/// A box in three-quarter view: its front (x, y, w, h), and its top and
/// side going back by (dx, -dy). Its drawing, and its solid shape.
({String svg, String hull, String front}) _box(
  double x,
  double y,
  double w,
  double h,
  double dx,
  double dy,
) => (
  svg: _p(
    'M${_n(x)} ${_n(y)} h${_n(w)} v${_n(h)} h${_n(-w)} Z '
    'M${_n(x)} ${_n(y)} l${_n(dx)} ${_n(-dy)} h${_n(w)} l${_n(-dx)} ${_n(dy)} '
    'M${_n(x + w + dx)} ${_n(y - dy)} v${_n(h)} l${_n(-dx)} ${_n(dy)}',
  ),
  hull:
      'M${_n(x)} ${_n(y + h)} V${_n(y)} l${_n(dx)} ${_n(-dy)} h${_n(w)} '
      'v${_n(h)} l${_n(-dx)} ${_n(dy)} Z',
  front: 'M${_n(x)} ${_n(y)} h${_n(w)} v${_n(h)} h${_n(-w)} Z',
);

/// The two upright loops of a present's bow, tied at ([cx], [cy]), [s]
/// across: its drawing, and its solid parts.
({String svg, List<String> fronts}) _giftBow(double cx, double cy, double s) {
  final k = s / 36;
  String q(double x, double y) => '${_n(cx + x * k)} ${_n(cy + y * k)}';
  final left =
      'M${q(0, 0)} C${q(-4.4, -10.2)} ${q(-17.4, -14.8)} ${q(-18, -7.2)} '
      'C${q(-18.2, -1.2)} ${q(-7.4, 0.4)} ${q(0, 0)} Z';
  final right =
      'M${q(0, 0)} C${q(4.4, -10.2)} ${q(17.4, -14.8)} ${q(18, -7.2)} '
      'C${q(18.2, -1.2)} ${q(7.4, 0.4)} ${q(0, 0)} Z';
  final knot = _discD(cx, cy, 2.9 * k);
  return (
    svg: _behind(knot, [_p(left), _p(right)]) + _p(knot),
    fronts: [left, right, knot],
  );
}

/// Bringing the tree home: a little car, the tree tied on its roof.
String _treeCar() {
  const tree =
      'M7 27 L28 20.6 L28 24 L49 16.4 L49 20.6 L71 13 V41 L49 33.4 '
      'L49 37.6 L28 30 L28 33.4 Z';
  return [
    _p(
      'M10 79 v-12 c0 -4 3 -6 7 -6 l12 -16 c2 -2 4 -3 7 -3 h26 '
      'c3 0 5 1 7 3 l11 16 h4 c4 0 6 2 6 6 v12 c0 2 -2 3 -4 3 h-6.2 '
      'M22.2 82 H14 c-2 0 -4 -1 -4 -3 M37.8 82 H62.2',
    ),
    _p('M34 61 l7 -12 h10 v12 z M56 61 v-12 h9 l7 12 z'),
    _c(30, 81, 8),
    _c(30, 81, 3),
    _c(70, 81, 8),
    _c(70, 81, 3),
    _p('M54 61 V81.6 M57.6 67.4 h4.4'),
    _c(86, 68.4, 2),
    _p('M10 70.6 h3'),
    heart(43, 71.4, 8.6, filled: true),
    // The tree, and the ropes over it.
    _p(tree),
    _p('M71 23.4 H82 V30.6 H71'),
    _p('M40 42 V19.8 M59.6 42 V17'),
    // Snow.
    _c(89, 14, 1.5),
    _c(93, 40, 1.3),
    _c(84, 50, 1.3),
    _c(13, 48, 1.5),
    _c(18, 10, 1.3),
    _p('M4 91.6 C10 90.2 16 90 21 90.6 M79 90.6 C85 90 91 90.2 96 91.6'),
  ].join();
}

/// Cocoa for two: two mugs, cream on top, a heart in the steam.
String _cocoaForTwo() {
  const cream =
      'M-12.6 -0.6 C-16.6 -6 -11 -11.6 -6.4 -9 C-6 -15 3.4 -16 5.6 -10 '
      'C10.4 -12.6 16 -7 12.6 -0.6';
  const cane =
      'M2 -8 L6.6 -29 C8.4 -37 20 -34.4 18.4 -26.4 L17.6 -23 '
      'a2.8 2.8 0 0 1 -5.4 -1.2 L12.8 -27 C13.2 -29.4 10.6 -30 10 -27.6 '
      'L6.4 -8 Z';
  List<String> mug(List<String> top, String onIt) => [
    _behind('$cream Z', top),
    _p(cream),
    _p('M-8.6 -5 C-3.6 -2.6 3.6 -2.6 8.6 -5'),
    _p('M-14 0 A14 3.8 0 0 0 14 0'),
    _p('M-14 0 V25 C-14 31.6 -9.6 35 -3.6 35 H3.6 C9.6 35 14 31.6 14 25 V0'),
    _p('M14 6.6 C23 5.6 25.4 13 23.4 19 C22 23.6 17.6 24.8 14 23.8'),
    _p('M14 11.6 C18.6 11 20 14.6 19 17.4 C18.2 19.6 16 20 14 19.4'),
    _p('M-9.4 9 v12'),
    onIt,
  ];
  return [
    _g(
      'translate(31 51) rotate(4) scale(-1 1)',
      mug([
        _g('rotate(-14 -5 -13)', [_r(-8.6, -17, 7.2, 7.2, 1.8)]),
        _g('rotate(12 3.4 -15)', [_r(0, -19, 7.2, 7.2, 1.8)]),
      ], heart(1.4, 18, 11, filled: true)),
    ),
    _g(
      'translate(69 51) rotate(-4)',
      mug([
        _p(cane),
        _p('M5.4 -19.6 l5 -1.2 M4.2 -13.6 l5 -1.2 M10.6 -32.6 l3.6 3.6'),
      ], _p(_starD(1.4, 18, 6.4))),
    ),
    // Steam, and a heart in it.
    _p('M43.6 34 c-3 -3.6 2.6 -6.2 0 -10 M56.4 34 c3 -3.6 -2.6 -6.2 0 -10'),
    heart(50, 14.6, 13, filled: true),
  ].join();
}

/// A pile of presents.
String _giftPile() {
  final a = _box(8, 55, 40, 35, 13, 6.5);
  final b = _box(55, 66, 27, 24, 9, 4.5);
  final c = _box(15, 36, 26, 16, 10, 5);
  final bow = _giftBow(33, 33.4, 34);
  return [
    _behindAll(
      [b.hull, c.hull],
      [
        a.svg,
        _p('M24.5 55 V90 M31.5 55 V90 M24.5 55 l13 -6.5 M31.5 55 l13 -6.5'),
      ],
    ),
    for (final d in [
      [16.2, 63.0],
      [16.2, 81.0],
      [12.2, 72.0],
      [20.4, 72.0],
      [39.8, 63.0],
      [39.8, 81.0],
      [35.6, 72.0],
      [44.0, 72.0],
    ])
      _c(d[0], d[1], 1.5),
    // The striped one.
    b.svg,
    _within(b.front, [for (var x = 40; x <= 100; x += 7) _p('M$x 60 l-26 36')]),
    // The one on top, and its bow.
    _behindAll(bow.fronts, [
      c.svg,
      _p('M25 36 V52 M31 36 V52 M25 36 l10 -5 M31 36 l10 -5'),
    ]),
    bow.svg,
    sparkle(66, 40, 5),
    sparkle(80, 52, 3.4),
  ].join();
}

/// A snow globe: a cabin and a tree in the snow.
String _snowGlobe() =>
    [
      _p('M27.4 68 A34 34 0 1 1 72.6 68'),
      _p('M26 68.6 C35 72.8 65 72.8 74 68.6 L80 87 C66 93.6 34 93.6 20 87 Z'),
      _p('M23.6 76.6 C36 81.8 64 81.8 76.4 76.6'),
      heart(50, 85.4, 6.5, filled: true),
      // The cabin.
      _p('M25.6 49.4 L38.6 36 L51.6 49.4'),
      _p('M30 47 V61.4 M47.2 47 V61.4'),
      _p('M36 61.4 V54.4 a2.6 2.6 0 0 1 5.2 0 V61.4'),
      _p('M44.4 41.6 V37 H47.6 V45'),
      _c(38.6, 45.4, 1.5),
      // The tree.
      _p(
        'M62.4 26 L55.8 36.4 H59.4 L52.8 47 H56.8 L50.6 57.4 H74.2 L68 47 H72 '
        'L65.4 36.4 H69 Z',
      ),
      _p('M60.8 57.4 V61.4 M64 57.4 V61.4'),
      // The snow.
      _p('M18.4 55.6 C22 59.4 26 61.4 30 61.4 H75 C77.6 61 79.8 59 81.6 55.6'),
      for (final d in [
        [27.0, 36.0],
        [33.0, 25.0],
        [45.0, 19.0],
        [48.6, 30.0],
        [57.0, 15.6],
        [74.0, 27.0],
        [77.0, 41.0],
        [23.6, 47.0],
      ])
        _dot(d[0], d[1], 1.2),
      _p('M21.6 35 C24 26.6 30 19.6 37.6 16'),
    ].join();

/// A wreath of leaves: berries, a bell in it, a big bow.
String _wreath() {
  const cx = 50.0, cy = 44.0, vine = 27.0;
  final bow = _bow(cx, 72.4, 38, creases: true);
  (double, double) at(double degrees, double r) {
    final a = degrees * math.pi / 180;
    return (cx + r * math.cos(a), cy + r * math.sin(a));
  }

  String leaf(double a1, double r1, double a2, double r2, double w) {
    final from = at(a1, r1), to = at(a2, r2);
    return _pointLeafD(from.$1, from.$2, to.$1, to.$2, w);
  }

  final leaves = [
    for (final a in [66.0, 44.0, 22.0, 0.0, -22.0, -44.0, -66.0])
      leaf(a, vine, a - 21, 39.6, 3.3),
    for (final a in [66.0, 44.0, 22.0, 0.0, -22.0, -44.0])
      leaf(a - 9, vine, a - 31, 15.6, 2.9),
  ];
  final berries = [
    for (final a in [28.5, -15.5, -59.5])
      _discD(at(a, vine).$1, at(a, vine).$2, 1.9),
  ];
  final half = [
    _behindAll([...leaves, ...berries], [_p('M50 17 A27 27 0 0 1 50 71')]),
    for (final d in leaves) _p(d),
    for (final a in [28.5, -15.5, -59.5])
      _dot(at(a, vine).$1, at(a, vine).$2, 1.5),
  ];
  const bell =
      'M50 33.6 C45.6 33.6 43.4 37.4 43 42.4 C42.6 46.6 41.4 49.4 39 52 H61 '
      'C58.6 49.4 57.4 46.6 57 42.4 C56.6 37.4 54.4 33.6 50 33.6 Z';
  return [
    _behindAll(
      [...bow.fronts, _discD(50, 18.6, 5.6)],
      [...half, _mirror(half)],
    ),
    _dot(50, 15.6, 1.9),
    _dot(46.8, 20.2, 1.9),
    _dot(53.2, 20.2, 1.9),
    // The bell.
    _p('M50 24.4 V33.6'),
    _p(bell),
    _p('M47 52 a3 3 0 0 0 6 0'),
    _p('M43.4 45.6 C47.6 47.2 52.4 47.2 56.6 45.6'),
    bow.svg,
  ].join();
}

// ---- The medium pieces ----

/// Santa's hat.
String _santaHat() {
  final band = _cloudD(46, 77, 35, 10.6, 11, 2.6, turn: 0.3);
  final pom = _cloudD(83, 47, 8, 8, 8, 1.6);
  return [
    _behindAll(
      [band, pom],
      [
        _p('M16 74 C16 46 34 18 56 14 C72 11.4 84 24 85 40'),
        _p('M77 74 C77 58 73 44 65 35 C70 31.6 77 35 80 42'),
      ],
    ),
    _p('M65 35 C62 31 58.6 28.6 55 27.4'),
    _p('M30 52 c2.6 -7 6.6 -13 11.6 -17.6'),
    _p(band),
    _p(pom),
  ].join();
}

/// A stocking with a candy cane and a present in its top.
String _stocking() {
  const cuff = 'M34 22 H68 a6.5 6.5 0 0 1 0 13 H34 a6.5 6.5 0 0 1 0 -13 Z';
  return [
    _behind(cuff, [
      _p(
        'M34 30 V56 C34 61 30 64 25 67 C13 74 12 87 25 91 '
        'C37 94 52 87 60 79 C66 73 68 67 68 60 V30',
      ),
      // The candy cane and the present.
      _p(
        'M37 24 V13 C37 3.6 53 3.6 53 13 V15 a3 3 0 0 1 -6 0 V13 '
        'C47 10.6 43 10.6 43 13 V24',
      ),
      _p('M57.5 24 V12.5 H69.5 V24 M63.5 12.5 V22'),
      _p('M63.5 12.5 c-5 -6.6 -9 -1 0 0 c5 -6.6 9 -1 0 0'),
    ]),
    _p(cuff),
    _p('M68 57 C59.5 59 54 68 56.6 81'),
    _p('M16.6 73 C24 75 28 81 27 91'),
    heart(51, 46, 11, filled: true),
    _p('M73.6 25 c8 -5 12 4.4 0.6 7'),
  ].join();
}

/// A gingerbread man.
String _gingerbreadMan() =>
    [
      _p(
        'M58 39 A15.3 15.3 0 1 0 42 39 C36 40 26 41 20 42 C12 43 11 54 19 55.5 '
        'C25 56.5 32 55.5 37 55.5 C36 62 33 72 29 80 C25.6 88 35 94 40.6 88 '
        'C44.6 83 47.4 76.6 50 70.6 C52.6 76.6 55.4 83 59.4 88 '
        'C65 94 74.4 88 71 80 C67 72 64 62 63 55.5 C68 55.5 75 56.5 81 55.5 '
        'C89 54 88 43 80 42 C74 41 64 40 58 39 Z',
      ),
      _dot(44.5, 23.5, 1.9),
      _dot(55.5, 23.5, 1.9),
      _p('M44 30 c3 3.6 9 3.6 12 0'),
      // A bow tie and buttons.
      _p('M50 44 l-6.5 -3.6 v7.2 z M50 44 l6.5 -3.6 v7.2 z'),
      _dot(50, 53, 2),
      _dot(50, 62, 2),
      // Icing.
      _p('M25.5 42 c-2 4.4 -2 9 0 13.4 M74.5 42 c2 4.4 2 9 0 13.4'),
      _p('M30.6 77 c4 -0.6 8 1.4 10.6 4.6 M69.4 77 c-4 -0.6 -8 1.4 -10.6 4.6'),
    ].join();

/// Two baubles hung from a fir branch.
String _baubles() {
  const a = [8.0, 15.0], b = [30.0, 10.0], c = [70.0, 10.0], d = [92.0, 15.0];
  const round = [34.0, 62.0];
  final drop =
      'M71 33.5 C59 33.5 55 44 57 53 C59 64 67 72 71 87 C75 72 83 64 85 53 '
      'C87 44 83 33.5 71 33.5 Z';
  return [
    _p('M8 15 C30 10 70 10 92 15'),
    for (final t in [0.06, 0.15, 0.25, 0.44, 0.53, 0.63, 0.85, 0.94])
      () {
        final at = _onCurve(a, b, c, d, t);
        return _p(
          'M${_n(at.x)} ${_n(at.y)} l-4.6 -5 M${_n(at.x)} ${_n(at.y)} l-4.6 5',
        );
      }(),
    // The round one.
    _p('M34 12.4 V35'),
    _r(29.5, 35, 9, 6.5, 1.6),
    _behind(_rectD(29.5, 35, 9, 6.5, 1.6), [_c(round[0], round[1], 21)]),
    _within(_discD(round[0], round[1], 21), [
      _p('M10 60 C24 66 44 66 58 60 M10 73 C24 79 44 79 58 73'),
    ]),
    for (final x in [22.0, 30.0, 38.0, 46.0]) _dot(x, 69.6, 1.7),
    _p('M19.5 54 c1.6 -4.6 4.6 -8 8.6 -10'),
    // The drop.
    _p('M71 11.6 V27'),
    _r(66.5, 27, 9, 6.5, 1.6),
    _p(drop),
    _within(drop, [_p('M52 62 C64 67 78 67 90 62')]),
    heart(71, 50, 11, filled: true),
  ].join();
}

/// Two candy canes crossed, tied with a bow.
String _candyCanes() {
  const cane =
      'M56 84 V34 C56 14 26 14 26 34 V40 a5 5 0 0 0 10 0 V34 '
      'C36 27 46 27 46 34 V84 a5 5 0 0 0 10 0 Z';
  final one = [
    _p(cane),
    _within(cane, [
      for (var y = 8; y <= 130; y += 11) _p('M10 $y L90 ${y - 34}'),
    ]),
  ];
  final bow = _bow(50, 61, 30);
  return [
    _behindAll(bow.fronts, [
      _behind(cane, transform: 'rotate(-23 50 60)', [
        _g('rotate(23 50 60)', [_mirror(one)]),
      ]),
      _g('rotate(-23 50 60)', one),
    ]),
    bow.svg,
  ].join();
}

/// Two bells on a bow.
String _bells() {
  const body =
      'M0 2 C-9 2 -14 10 -15 22 C-16 33 -18 41 -24 48 H24 '
      'C18 41 16 33 15 22 C14 10 9 2 0 2 Z';
  const lip = 'M-25 48 h50 a3.5 3.5 0 0 1 0 7 h-50 a3.5 3.5 0 0 1 0 -7 z';
  final bell = [
    _p(body),
    _p(lip),
    _p('M-6 55 a6 6 0 0 0 12 0'),
    _p('M-16.4 34 C-6 38 6 38 16.4 34'),
    _p('M-8.6 12 c-1.6 3 -2.4 6.4 -2.6 10'),
  ];
  final bow = _bow(50, 21, 34, creases: true);
  return [
    _behindAll(bow.fronts, [
      _behind('$body $lip', transform: 'translate(50 24) rotate(22)', [
        _g('translate(50 24) rotate(-22)', bell),
      ]),
      _g('translate(50 24) rotate(22)', bell),
    ]),
    bow.svg,
  ].join();
}

/// A present: a lid, a ribbon, a bow, a heart.
String _giftBox() {
  final body = _box(20, 54, 42, 36, 17, 8);
  final lid = _box(16, 42, 48, 12, 20, 9);
  final bow = _giftBow(50, 37.4, 40);
  return [
    _behind(lid.hull, [body.svg]),
    _p('M37 54 V90 M45 54 V90'),
    heart(54, 72, 10, filled: true),
    _behindAll(bow.fronts, [
      lid.svg,
      _p('M37 42 V54 M45 42 V54 M37 42 l20 -9 M45 42 l20 -9'),
    ]),
    bow.svg,
  ].join();
}

/// A bobble hat.
String _bobbleHat() {
  final pom = _cloudD(50, 16, 9, 9, 8, 1.7);
  const dome = 'M22 66 C21 40 33 24 50 24 C67 24 79 40 78 66 Z';
  const cuff =
      'M21 64 H79 a6 6 0 0 1 6 6 V79 a6 6 0 0 1 -6 6 H21 '
      'a6 6 0 0 1 -6 -6 V70 a6 6 0 0 1 6 -6 Z';
  return [
    _behindAll([pom, cuff], [_p(dome)]),
    _within(dome, [
      _p(
        'M17.6 54 l6.5 -7 l6.5 7 l6.5 -7 l6.5 7 l6.5 -7 l6.5 7 l6.5 -7 '
        'l6.5 7 l6.5 -7 l6.5 7',
      ),
    ]),
    _dot(38, 37.6, 1.9),
    _dot(50, 35.6, 1.9),
    _dot(62, 37.6, 1.9),
    _p(pom),
    _p(cuff),
    _p('M25 64 V85 M35 64 V85 M45 64 V85 M55 64 V85 M65 64 V85 M75 64 V85'),
  ].join();
}

/// A star to hang on the tree.
String _starOrnament() =>
    [
      _p('M50 6 V14.6'),
      _c(50, 17.4, 2.8),
      _behind(_discD(50, 17.4, 2.8), [_p(_starD(50, 57, 37, inner: 0.52))]),
      _p(_starD(50, 58, 20, inner: 0.52)),
    ].join();

/// A pair of mittens on their string.
String _mittens() {
  final mitten = [
    _p('M17 46 V68 C17 82 21.6 91 28 91 C34.4 91 39 82 39 68 V46'),
    _p('M39 53 C44.6 50.4 49.6 54.6 48 60.6 C47 64.6 43 66.4 39 64.6'),
    _r(14.5, 35.5, 27, 10.5, 2.6),
    _p('M23.5 35.5 V46 M32.5 35.5 V46'),
    heart(28, 69, 11, filled: true),
  ];
  return [
    _p('M27.4 36 C27.4 6 72.6 6 72.6 36'),
    _g('rotate(13 28 36)', mitten),
    _mirror([_g('rotate(13 28 36)', mitten)]),
  ].join();
}

/// A Christmas jumper.
String _jumper() {
  final half = [
    _p('M38 18.5 L25 24.5 C18 29 11.6 46 8 61 L18.6 65.4 L30.5 42'),
    _p('M9.4 55.6 L20.4 60'),
    _p('M30.5 38 V87 H50'),
    _p('M30.5 80.6 H50'),
  ];
  return [
    ...half,
    _mirror(half),
    _p(
      'M38 18.5 C43 26.6 57 26.6 62 18.5 M42.4 16.6 C46 21.4 54 21.4 57.6 16.6',
    ),
    _p('M38 18.5 L42.4 16.6 M62 18.5 L57.6 16.6'),
    _p('M30.5 40 l6.5 6.4 l6.5 -6.4 l6.5 6.4 l6.5 -6.4 l6.5 6.4 l6.5 -6.4'),
    _flake(50, 63, 11.6, {7.2: 4.8}),
  ].join();
}

/// A string of fairy lights.
String _fairyLights() {
  const a = [9.0, 27.0], b = [31.0, 53.0], c = [69.0, 53.0], d = [91.0, 27.0];
  return [
    _p('M9 27 C31 53 69 53 91 27'),
    for (final t in [0.12, 0.31, 0.5, 0.69, 0.88])
      () {
        final at = _onCurve(a, b, c, d, t);
        return _g('translate(${_n(at.x)} ${_n(at.y)}) rotate(${_n(at.angle)})', [
          _p('M-4.2 0 V6.6 H4.2 V0'),
          _p(
            'M-4.2 6.6 C-11.6 12 -10.4 25.6 0 30.6 C10.4 25.6 11.6 12 4.2 6.6',
          ),
          _p('M-4.6 15.6 c-0.4 3.6 0.8 6.6 3 8.6'),
        ]);
      }(),
  ].join();
}

/// An ice skate.
String _iceSkate() {
  final cuff = _cloudD(42, 16, 15.5, 6, 8, 1.8);
  return [
    _behind(cuff, [
      _p(
        'M30.6 16 C29.6 34 29 52 29 68 H81 C87.6 68 87 58 80.6 54.4 '
        'C70 48.6 58 46 54 37.6 V16',
      ),
    ]),
    _p(cuff),
    _p('M29 68 V76.6 H45 V73 H81 C85 73 85.6 68.6 83.6 67.4'),
    // Laces.
    _p('M54 26.6 h-9.6 M54 34 h-9.6 M58.6 43.4 l-8 4.6 M66.6 48 l-6 6'),
    // The blade.
    _p('M36.6 76.6 V86.6 M71 73 V86.6'),
    _p('M22 86.6 H80 C86 86.6 90.6 82.6 91 77'),
    heart(40, 56, 10, filled: true),
  ].join();
}

/// A candle in holly.
String _candle() {
  final left = _hollyD(42, 82, 9, 70, 8.6);
  final right = _hollyD(58, 82, 91, 70, 8.6);
  const pillar = 'M36 38 V81 H64 V38 Z';
  return [
    _behind(pillar, [
      _p(left),
      _p(_vein(42, 82, 9, 70)),
      _p(right),
      _p(_vein(58, 82, 91, 70)),
    ]),
    _e(50, 38, 14, 4.4),
    _p('M36 38 V80 A14 4.4 0 0 0 64 80 V38'),
    _p('M41.4 41.4 v8.6 a2.6 2.6 0 0 0 5.2 0 v-7.4'),
    _p('M50 37.6 V31'),
    _p('M50 31 C41.4 25.4 43.6 15 50 6.6 C56.4 15 58.6 25.4 50 31 Z'),
    _p('M58 60 v13'),
    _dot(45, 87, 3.6),
    _dot(54.6, 88, 3.6),
    _dot(50, 80.6, 3.6),
    _p('M30 14 l4.6 4 M70 14 l-4.6 4 M27 28 h6 M67 28 h6'),
  ].join();
}

/// Mistletoe on a bow, a heart under it.
String _mistletoe() {
  final bow = _bow(50, 15, 30);
  final leaves = [
    _leafD(35, 39, 9, 46, 6.6),
    _leafD(35, 39, 21, 66, 6.6),
    _leafD(65, 39, 91, 46, 6.6),
    _leafD(65, 39, 79, 66, 6.6),
    _leafD(50, 48, 37.4, 80, 6.6),
    _leafD(50, 48, 62.6, 80, 6.6),
  ];
  final berries = [
    _discD(50, 46, 3.6),
    _discD(37, 37.4, 3.6),
    _discD(63, 37.4, 3.6),
  ];
  return [
    _behindAll(
      [...bow.fronts, ...berries],
      [
        _p('M50 17 V46 M50 28 C45 30 40 33 36 38 M50 28 C55 30 60 33 64 38'),
        _union(leaves.sublist(0, 2)),
        _union(leaves.sublist(2, 4)),
        _union(leaves.sublist(4, 6)),
      ],
    ),
    for (final b in berries) _p(b),
    _c(50, 56.4, 3.6),
    bow.svg,
    heart(50, 87, 10, filled: true),
  ].join();
}

/// A pine cone on a fir sprig.
String _pineCone() {
  const cone =
      'M50 32 C36 32 29 44 30.6 57 C32.4 72 42 85 50 91 C58 85 67.6 72 69.4 57 '
      'C71 44 64 32 50 32 Z';
  String sprig(double x1, double y1, double x2, double y2) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final len = math.sqrt(dx * dx + dy * dy);
    final ux = dx / len, uy = dy / len;
    final out = StringBuffer('M${_n(x1)} ${_n(y1)} L${_n(x2)} ${_n(y2)}');
    for (var s = 9.0; s < len - 2; s += 7.4) {
      final x = x1 + ux * s, y = y1 + uy * s;
      for (final side in [1, -1]) {
        final nx = ux * 0.56 - side * uy * 0.83;
        final ny = uy * 0.56 + side * ux * 0.83;
        out.write(' M${_n(x)} ${_n(y)} l${_n(nx * 7)} ${_n(ny * 7)}');
      }
    }
    return _p('$out');
  }

  return [
    sprig(48, 31, 14, 12),
    sprig(52, 31, 88, 14),
    _p(cone),
    _within(cone, [
      for (var row = 0; row < 5; row++)
        _p(
          _bumps(
            row.isEven ? 20 : 25,
            43.0 + row * 10.6,
            row.isEven ? 80 : 85,
            43.0 + row * 10.6,
            6,
            -3.4,
          ),
        ),
    ]),
  ].join();
}

/// The twenty-fifth, on a calendar.
String _twentyFifth() =>
    [
      _behindAll(
        [_capD(33, 11, 33, 25, 2.6), _capD(67, 11, 67, 25, 2.6)],
        [_r(15, 18, 70, 73, 7), _p('M15 36 H85')],
      ),
      _p(_capD(33, 11, 33, 25, 2.6)),
      _p(_capD(67, 11, 67, 25, 2.6)),
      _dot(50, 27, 2),
      _dot(44, 27, 2),
      _dot(56, 27, 2),
      // 25.
      _p('M28.6 54.6 C29 45 45 44 45.6 53.6 C46 61 33 68 28.6 79.4 H47'),
      _p(
        'M70.6 47.6 H56.6 L54.6 61.6 C60.6 57.4 71.6 58.6 71.6 68 C71.6 79.6 58 82 53 74.6',
      ),
    ].join();

// ---- The small pieces ----

String _hollySprig() =>
    [
      _p(
        _hollyD(
          47,
          60,
          10,
          22,
          13,
          at: const [0.3, 0.68],
          wide: const [1, 0.86],
        ),
      ),
      _p(
        _hollyD(
          53,
          60,
          90,
          22,
          13,
          at: const [0.3, 0.68],
          wide: const [1, 0.86],
        ),
      ),
      _dot(50, 66, 6.6),
      _dot(40, 80, 6.6),
      _dot(60, 80, 6.6),
    ].join();

String _miniTree() =>
    [
      _p('M50 8 L30 36 H41 L21 62 H33 L12 86 H88 L67 62 H79 L59 36 H70 Z'),
      _p('M43 86 V94 H57 V86'),
      _dot(45, 54, 3.6),
      _dot(58, 73, 3.6),
    ].join();

String _miniBauble() =>
    [
      _c(50, 12.6, 5.4),
      _r(41, 18, 18, 11, 3),
      _behind(_rectD(41, 18, 18, 11, 3), [_c(50, 60, 31)]),
      _within(_discD(50, 60, 31), [
        _p('M14 52 C36 62 64 62 86 52 M14 68 C36 78 64 78 86 68'),
      ]),
    ].join();

String _miniBell() =>
    [
      _c(50, 12, 5.6),
      _behind(_discD(50, 12, 5.6), [
        _p(
          'M50 16 C36 16 30 28 29 44 C28 58 24 67 15 75 H85 '
          'C76 67 72 58 71 44 C70 28 64 16 50 16 Z',
        ),
      ]),
      _p('M40 75 a10 10 0 0 0 20 0'),
      _p('M28.6 54 C40 60 60 60 71.4 54'),
    ].join();

String _miniCane() {
  const cane =
      'M62 86 V36 C62 6 22 6 22 36 V42 a8 8 0 0 0 16 0 V36 '
      'C38 26 46 26 46 36 V86 a8 8 0 0 0 16 0 Z';
  return [
    _p(cane),
    _within(cane, [
      for (var y = 34; y <= 130; y += 21) _p('M10 $y L90 ${y - 36}'),
    ]),
  ].join();
}

String _miniGift() =>
    [
      _r(16, 46, 68, 44, 4),
      _r(10, 31, 80, 15, 4),
      _p('M43 31 V90 M57 31 V90'),
      _p(
        'M50 31 C44 14 24 9 25 20 C26 28 40 31 50 31 Z '
        'M50 31 C56 14 76 9 75 20 C74 28 60 31 50 31 Z',
      ),
    ].join();

final List<Motif> christmasV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile. The generator
  // shuffles them into its twelve places by this order, and three of those
  // places fall off the side of a phone: this order keeps Santa, the tree,
  // the snowman and the reindeer mid-screen and puts the snow globe, the
  // presents and the wreath in the side places.
  Motif('snowman', MotifTier.large, _snowman()),
  Motif('gingerbread_house', MotifTier.large, _gingerbreadHouse()),
  Motif('reindeer', MotifTier.large, _reindeer()),
  Motif('xmas_tree', MotifTier.large, _tree()),
  Motif('santa', MotifTier.large, _santa()),
  Motif('gift_pile', MotifTier.large, _giftPile()),
  Motif('wreath', MotifTier.large, _wreath()),
  Motif('sleigh', MotifTier.large, _sleigh()),
  Motif('tree_car', MotifTier.large, _treeCar()),
  Motif('fireplace', MotifTier.large, _fireplace()),
  Motif('cocoa_for_two', MotifTier.large, _cocoaForTwo()),
  Motif('snow_globe', MotifTier.large, _snowGlobe()),
  // Medium.
  Motif('santa_hat', MotifTier.medium, _santaHat()),
  Motif('xmas_stocking', MotifTier.medium, _stocking()),
  Motif('gingerbread_man', MotifTier.medium, _gingerbreadMan()),
  Motif('gift_box', MotifTier.medium, _giftBox()),
  Motif('baubles', MotifTier.medium, _baubles()),
  Motif('candy_canes', MotifTier.medium, _candyCanes()),
  Motif('jingle_bells', MotifTier.medium, _bells()),
  Motif('mittens', MotifTier.medium, _mittens()),
  Motif('xmas_jumper', MotifTier.medium, _jumper()),
  Motif('bobble_hat', MotifTier.medium, _bobbleHat()),
  Motif('fairy_lights', MotifTier.medium, _fairyLights()),
  Motif('ice_skate', MotifTier.medium, _iceSkate()),
  Motif('holly_candle', MotifTier.medium, _candle()),
  Motif('mistletoe_bunch', MotifTier.medium, _mistletoe()),
  Motif('pine_cone', MotifTier.medium, _pineCone()),
  Motif('star_ornament', MotifTier.medium, _starOrnament()),
  Motif('big_snowflake', MotifTier.medium, _flake(50, 50, 42, {16: 8, 29: 11})),
  Motif('twenty_fifth', MotifTier.medium, _twentyFifth()),
  // Small.
  Motif('holly_sprig', MotifTier.small, _hollySprig()),
  Motif('small_snowflake', MotifTier.small, _flake(50, 50, 42, {27: 12})),
  Motif('mini_tree', MotifTier.small, _miniTree()),
  Motif('mini_bauble', MotifTier.small, _miniBauble()),
  Motif('mini_bell', MotifTier.small, _miniBell()),
  Motif('mini_cane', MotifTier.small, _miniCane()),
  Motif('mini_gift', MotifTier.small, _miniGift()),
  // In the narrow gaps: snow, stars, tiny baubles.
  Motif('f_snow', MotifTier.filler, _flake(50, 50, 40, {})),
  Motif('f_star', MotifTier.filler, _p(_starD(50, 52, 42, inner: 0.5))),
  Motif(
    'f_bauble',
    MotifTier.filler,
    _c(50, 58, 30) + _p('M41 28 V15 H59 V28'),
  ),
];
