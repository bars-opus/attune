// Anniversary, second version (owner 2026-12-11): the day's own drawings,
// so the pattern says "our anniversary" at a glance. It leans on time
// together and celebrating us (rings, the day on the calendar, an hourglass
// of hearts, a toast, the cake, photos and keepsakes), so it does not read
// as Valentine's. Twelve heroes, and round them the smaller things.
//
// Same rules as motifs.dart: a 100 x 100 box centred on (50, 50), strokes
// only, one line weight (the renderer sets it), three-quarter views with a
// little depth. The detail in each tier is spaced for the size that tier
// is drawn at (heroes fine, mediums bolder, smalls and fillers plain).
// No text, letters or digits anywhere.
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

String _e(double cx, double cy, double rx, double ry, {bool filled = false}) =>
    '<ellipse cx="${_n(cx)}" cy="${_n(cy)}" rx="${_n(rx)}" ry="${_n(ry)}"'
    '${filled ? _fill : ''}/>';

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
  final id = 'an${_clipIds++}';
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
  final id = 'an${_clipIds++}';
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

/// A plump heart's path data, centred on ([cx], [cy]), [s] across, turned
/// [turn] degrees.
String _heartD(double cx, double cy, double s, {double turn = 0}) {
  final u = s / 2;
  final a = turn * math.pi / 180;
  final ca = math.cos(a), sa = math.sin(a);
  String q(double x, double y) =>
      '${_n(cx + x * u * ca - y * u * sa)} ${_n(cy + x * u * sa + y * u * ca)}';
  return 'M${q(0, 0.9)} C${q(-0.46, 0.5)} ${q(-1, 0.14)} ${q(-1, -0.36)} '
      'C${q(-1, -0.72)} ${q(-0.74, -0.92)} ${q(-0.48, -0.92)} '
      'C${q(-0.24, -0.92)} ${q(-0.08, -0.78)} ${q(0, -0.56)} '
      'C${q(0.08, -0.78)} ${q(0.24, -0.92)} ${q(0.48, -0.92)} '
      'C${q(0.74, -0.92)} ${q(1, -0.72)} ${q(1, -0.36)} '
      'C${q(1, 0.14)} ${q(0.46, 0.5)} ${q(0, 0.9)} Z';
}

String _h(double cx, double cy, double s, {double turn = 0}) =>
    _p(_heartD(cx, cy, s, turn: turn));

/// A fluffy closed outline: [n] even bumps round a circle, each [depth]
/// proud of it, the first cusp [turn] radians round.
String _cloudD(
  double cx,
  double cy,
  double r,
  int n,
  double depth, {
  double turn = 0,
}) {
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final a = turn + i * 2 * math.pi / n;
    final x = cx + r * math.cos(a);
    final y = cy + r * math.sin(a);
    if (i == 0) {
      out.write('M${_n(x)} ${_n(y)}');
      continue;
    }
    final b = turn + (i - 1) * 2 * math.pi / n;
    final px = cx + r * math.cos(b);
    final py = cy + r * math.sin(b);
    final m = (a + b) / 2;
    final peakX = cx + (r + depth) * math.cos(m);
    final peakY = cy + (r + depth) * math.sin(m);
    out.write(
      ' Q${_n(2 * peakX - (px + x) / 2)} ${_n(2 * peakY - (py + y) / 2)} '
      '${_n(x)} ${_n(y)}',
    );
  }
  return '$out Z';
}

/// [n] soft bumps along the line from (x1, y1) to (x2, y2), each rising
/// [depth] to the left of the way it runs (so upward when drawn rightward).
String _bumps(double x1, double y1, double x2, double y2, int n, double depth) {
  final dx = (x2 - x1) / n;
  final dy = (y2 - y1) / n;
  final len = math.sqrt(dx * dx + dy * dy);
  final nx = dy / len * depth * 2;
  final ny = -dx / len * depth * 2;
  final out = StringBuffer('M${_n(x1)} ${_n(y1)}');
  for (var i = 0; i < n; i++) {
    out.write(' q${_n(dx / 2 + nx)} ${_n(dy / 2 + ny)} ${_n(dx)} ${_n(dy)}');
  }
  return out.toString();
}

/// The height of the front of an ellipse (its lower arc) at [x].
double _frontY(double cx, double cy, double rx, double ry, double x) {
  final k = (x - cx) / rx;
  return cy + ry * math.sqrt(math.max(0, 1 - k * k));
}

/// Icing run down a cake's side: [n] drips along the front of the ellipse
/// (cx, cy, rx, ry), each hanging [depth] below it.
String _drips(double cx, double cy, double rx, double ry, int n, double depth) {
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final x = cx - rx + 2 * rx * i / n;
    final y = _frontY(cx, cy, rx, ry, x);
    if (i == 0) {
      out.write('M${_n(x)} ${_n(y)}');
      continue;
    }
    final mx = x - rx / n;
    final my = _frontY(cx, cy, rx, ry, mx);
    out.write(' Q${_n(mx)} ${_n(my + depth * 2)} ${_n(x)} ${_n(y)}');
  }
  return out.toString();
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

/// The vein down a leaf drawn from (x1, y1) to (x2, y2).
String _vein(double x1, double y1, double x2, double y2) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  return _p(
    'M${_n(x1 + dx * 0.14)} ${_n(y1 + dy * 0.14)} '
    'L${_n(x1 + dx * 0.8)} ${_n(y1 + dy * 0.8)}',
  );
}

/// A ribbon bow tied at ([cx], [cy]), [s] across its two loops: its
/// drawing, and its solid parts (to hide what it is tied on).
({String svg, List<String> fronts}) _bow(
  double cx,
  double cy,
  double s, {
  bool tails = true,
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
        ]) +
        _p(knot),
    fronts: [left, right, knot, if (tails) tailD],
  );
}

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

/// A rose from above: a soft five-lobed bloom, its petals winding in from
/// [start] degrees round. Its drawing, and its solid shape.
({String svg, String hull}) _rose(
  double cx,
  double cy,
  double r,
  double start,
) {
  final from = start * math.pi / 180;
  final hull = _cloudD(cx, cy, r, 5, r * 0.13, turn: from);
  final pts = <String>[];
  const steps = 32;
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final a = from + t * 1.3 * 2 * math.pi;
    final rr = r * (0.12 + 0.54 * t);
    pts.add('${_n(cx + rr * math.cos(a))} ${_n(cy + rr * math.sin(a))}');
  }
  return (svg: _p(hull) + _p('M${pts.join(' L')}'), hull: hull);
}

// ---- The heroes ----

/// Two rings linked, one with its stone.
String _rings() {
  // The line through both centres: above it the first ring lies over the
  // second, below it under.
  const upper = 'M-100 75.27 L200 48 V-200 H-100 Z';
  const lower = 'M-100 75.27 L200 48 V300 H-100 Z';
  final a = [_c(35, 63, 25), _c(35, 63, 19)];
  final b = [_c(68, 60, 22.5), _c(68, 60, 16.5)];
  final bandA = '${_discD(35, 63, 25)} ${_discD(35, 63, 19)}';
  final bandB = '${_discD(68, 60, 22.5)} ${_discD(68, 60, 16.5)}';
  const gem = 'M28 19 H42 L48 27 L35 42 L22 27 Z';
  return [
    _within(upper, [_behind(gem, a), _behind(bandA, b)]),
    _within(lower, [_behind(bandB, a), ...b]),
    // The stone, and its light.
    _p(gem),
    _p('M22 27 H48 M28 19 L31 27 L35 42 M42 19 L39 27 L35 42'),
    _p('M35 13.5 V8.5 M46.6 15.6 L50 11.6 M23.4 15.6 L20 11.6'),
    _h(67, 24, 9, turn: 12),
    sparkle(87, 30, 5),
    sparkle(9, 33, 4),
  ].join();
}

/// A toast: two flutes meeting, a heart in each.
String _toast() {
  final flute = [
    _e(0, 0, 10.5, 2.8),
    _p('M-10.5 0 C-10.5 20 -7 33 0 38 C7 33 10.5 20 10.5 0'),
    _p('M-10.3 8 A10.3 2.6 0 0 0 10.3 8'),
    _h(0.3, 19.5, 8),
    _p('M0 38 V61.8'),
    _e(0, 64.4, 10.5, 2.6),
  ];
  final left = _g('translate(39.4 26) rotate(16)', flute);
  return [
    left,
    _mirror([left]),
    // The clink.
    _p('M50 23 V17 M45.4 24.4 L42 19.8 M54.6 24.4 L58 19.8'),
    _h(50, 9.4, 9.5),
    _c(35, 16, 1.7),
    _c(29, 11.6, 1.3),
    _c(65, 16, 1.7),
    _c(71, 11.6, 1.3),
    sparkle(11, 46, 4.6),
    sparkle(89, 46, 4.6),
  ].join();
}

/// The calendar: the days crossed off up to the day, a heart round it.
String _calendar() {
  const page =
      'M18 16 H82 a5 5 0 0 1 5 5 V79 L74 92 H18 a5 5 0 0 1 -5 -5 V21 '
      'a5 5 0 0 1 5 -5 Z';
  final rings = [_capD(32, 9, 32, 23, 2.6), _capD(68, 9, 68, 23, 2.6)];
  const cols = [26.0, 38.0, 50.0, 62.0, 74.0];
  const rows = [45.0, 57.0, 69.0, 81.0];
  final days = <String>[];
  for (var row = 0; row < 4; row++) {
    for (var col = 0; col < 5; col++) {
      if (row == 0 && col < 2) continue;
      if (row == 3 && col > 2) continue;
      final x = cols[col], y = rows[row];
      final day = row * 5 + col;
      if (day == 13) {
        days.add(_h(x, y, 13));
      } else if (day < 13) {
        days.add(_p('M${_n(x - 2)} ${_n(y + 2)} L${_n(x + 2)} ${_n(y - 2)}'));
      } else {
        days.add(_dot(x, y, 1.4));
      }
    }
  }
  return _g('rotate(-5 50 50)', [
    _behindAll(rings, [_p(page), _p('M13 34 H87')]),
    for (final d in rings) _p(d),
    // The corner turned up.
    _p('M87 79 H78 a4 4 0 0 0 -4 4 V92'),
    _dot(44, 28, 1.5),
    _dot(50, 28, 1.5),
    _dot(56, 28, 1.5),
    ...days,
  ]);
}

/// An hourglass, hearts for its sand.
String _hourglass() {
  const glass =
      'M29 20.7 C29 41 47 44 47 51 C47 58 29 61 29 81.3 '
      'A21 3.6 0 0 0 71 81.3 C71 61 53 58 53 51 C53 44 71 41 71 20.7 Z';
  return [
    // The top.
    _e(50, 13, 29, 4.8),
    _p('M21 13 V17.4 A29 4.8 0 0 0 79 17.4 V13'),
    // The glass.
    _p(
      'M29 20.7 C29 41 47 44 47 51 C47 58 29 61 29 81.3 '
      'A21 3.6 0 0 0 71 81.3 C71 61 53 58 53 51 C53 44 71 41 71 20.7',
    ),
    // The posts.
    _p('M24 19.6 V48.4 M24 53.6 V85.4 M76 19.6 V48.4 M76 53.6 V85.4'),
    _c(24, 51, 2.6),
    _c(76, 51, 2.6),
    // The base.
    _behind(glass, [_e(50, 85.5, 29, 4.8)]),
    _p('M21 85.5 V89.9 A29 4.8 0 0 0 79 89.9 V85.5'),
    // The hearts still to fall, the one falling, the ones fallen.
    _h(43.5, 32.5, 8.6),
    _h(56.5, 32.5, 8.6),
    _h(50, 41.6, 7.4),
    _dot(50, 52, 1.1),
    _h(50, 58.6, 6.2),
    _h(44.6, 67.6, 8.4),
    _h(55.4, 67.6, 8.4),
    _h(39.4, 77.2, 8.4),
    _h(50, 77.2, 8.4),
    _h(60.6, 77.2, 8.4),
    sparkle(9, 44, 4.6),
    _h(91, 38, 8, turn: 12),
    sparkle(91, 64, 3.6),
  ].join();
}

/// The cake: three tiers, icing running down, a heart on top.
String _cake() {
  const tier1 = 'M38 32 V46 A12 2.6 0 0 0 62 46 V32 A12 2.6 0 0 0 38 32 Z';
  const tier2 = 'M29 48 V63 A21 3.6 0 0 0 71 63 V48 A21 3.6 0 0 0 29 48 Z';
  const tier3 = 'M20 65.5 V80 A30 5 0 0 0 80 80 V65.5 A30 5 0 0 0 20 65.5 Z';
  return [
    // The stand.
    _behind(tier3, [_e(50, 81, 39, 6.4)]),
    _p('M11 81 V83.2 A39 6.4 0 0 0 89 83.2 V81'),
    _p('M43 89.5 C43 92 40 94 35 95 H65 C60 94 57 92 57 89.5'),
    // The tiers.
    _behind(tier2, [_e(50, 65.5, 30, 5)]),
    _p('M20 65.5 V80 A30 5 0 0 0 80 80 V65.5'),
    _p(_drips(50, 69.6, 30, 5, 8, 2)),
    for (final x in [30.0, 40.0, 50.0, 60.0, 70.0])
      _dot(x, _frontY(50, 76.4, 30, 5, x), 1.2),
    _behind(tier1, [_e(50, 48, 21, 3.6)]),
    _p('M29 48 V63 A21 3.6 0 0 0 71 63 V48'),
    _p(_drips(50, 52, 21, 3.6, 6, 1.8)),
    for (final x in [38.0, 50.0, 62.0])
      _dot(x, _frontY(50, 58.6, 21, 3.6, x), 1.2),
    _e(50, 32, 12, 2.6),
    _p('M38 32 V46 A12 2.6 0 0 0 62 46 V32'),
    _p(_drips(50, 35.6, 12, 2.6, 4, 1.6)),
    // The heart on top.
    _p('M50 24.4 V31.6'),
    _h(50, 17.4, 15),
    sparkle(26, 22, 4.6),
    sparkle(76, 30, 3.6),
    _h(82, 52, 7, turn: 14),
  ].join();
}

/// Photos on the wall: the two of us, a heart, a place we went.
String _frames() {
  final inner = _rectD(16, 17, 40, 64, 1.5);
  final oval = _ellD(78, 65, 16, 21);
  final headA = _discD(30, 50, 7.2);
  const bodyA =
      'M15 84 V75 C15 65 21.6 60.6 30 60.6 C38.4 60.6 44 65 44 75 V84 Z';
  return [
    _behind(oval, [
      _r(9, 10, 54, 78, 3),
      _p(inner),
      _within(inner, [
        _p(headA),
        _p(bodyA),
        _behindAll(
          [headA, bodyA],
          [
            _c(45.5, 41.5, 7.2),
            _p(
              'M32 84 V68 C32 57.6 38 52.4 45.5 52.4 C53 52.4 59 57.6 59 68 '
              'V84',
            ),
          ],
        ),
      ]),
      _h(35, 27.4, 8, turn: -8),
    ]),
    // The oval one.
    _p(oval),
    _e(78, 65, 10.5, 15.5),
    _h(78, 65.6, 12),
    // The little one.
    _g('rotate(5 80.5 23.5)', [
      _r(69, 11, 23, 25, 2),
      _r(73.5, 15.5, 14, 16, 1),
      _p('M73.5 28 C76 23.6 78.6 23.6 80.6 26.4 C82.4 23 85 23 87.5 26.4'),
      _dot(84.4, 19.6, 1.2),
    ]),
  ].join();
}

/// Two love locks on a rail.
String _loveLocks() {
  final rail = _capD(5, 25, 95, 25, 2.6);
  const turnL = 'rotate(4 30 22.4)';
  const turnR = 'rotate(-5 72 22.4)';
  final bodyL = _rectD(12, 50, 36, 33, 5);
  final bodyR = _rectD(56, 46, 32, 30, 4.6);
  // Each shackle goes behind the rail on its left and over it on its right.
  const overL =
      'M30 17 A12 12 0 0 1 42 29 V52 H36.6 V29 A6.6 6.6 0 0 0 30 22.4 Z';
  const overR =
      'M72 17.4 A10.4 10.4 0 0 1 82.4 27.8 V48 H77.4 V27.8 '
      'A5.4 5.4 0 0 0 72 22.4 Z';
  final keyhole = _discD(72, 57.4, 3.4);
  const slot = 'M70 59.6 L68.6 67.6 H75.4 L74 59.6 Z';
  return [
    _behind(overL, transform: turnL, [
      _behind(overR, transform: turnR, [_p(rail)]),
    ]),
    // The big one, a heart on it.
    _behind('M10 22.4 H30 V27.6 H10 Z', [
      _g(turnL, [
        _behind(bodyL, [
          _p('M18 52 V29 A12 12 0 0 1 42 29 V52'),
          _p('M23.4 52 V29 A6.6 6.6 0 0 1 36.6 29 V52'),
        ]),
      ]),
    ]),
    _g(turnL, [
      _p(bodyL),
      _p('M12 78 V81.6 a5 5 0 0 0 5 5 h26 a5 5 0 0 0 5 -5 V78'),
      _h(30, 65.4, 17),
    ]),
    // The small one, with its keyhole.
    _behind('M52 22.4 H72 V27.6 H52 Z', [
      _g(turnR, [
        _behind(bodyR, [
          _p('M61.6 48 V27.8 A10.4 10.4 0 0 1 82.4 27.8 V48'),
          _p('M66.6 48 V27.8 A5.4 5.4 0 0 1 77.4 27.8 V48'),
        ]),
      ]),
    ]),
    _g(turnR, [
      _p(bodyR),
      _p(
        'M56 71.4 V74.4 a4.6 4.6 0 0 0 4.6 4.6 h22.8 a4.6 4.6 0 0 0 4.6 -4.6 '
        'V71.4',
      ),
      _union([keyhole, slot]),
    ]),
    _h(52, 42, 8.6),
    _h(62, 90, 7.4, turn: -12),
    sparkle(84, 90, 4.4),
  ].join();
}

/// Roses in a vase, a bow at its neck.
String _roses() {
  final middle = _rose(50, 22.5, 12.5, 200);
  final left = _rose(32.5, 34, 11.5, 60);
  final right = _rose(67.5, 33.5, 11.5, 320);
  final bow = _bow(50, 65, 20);
  return [
    // The leaves and stems.
    _behindAll(
      [middle.hull, left.hull, right.hull],
      [
        _p('M50 30 V55.6 M36 42 C41 48 43.6 52 44.4 55.6'),
        _p('M64 42 C59 48 56.4 52 55.6 55.6'),
        _p(_pointLeafD(41, 49.6, 17, 54, 4.2)),
        _vein(41, 49.6, 17, 54),
        _p(_pointLeafD(59, 49.6, 83, 53, 4.2)),
        _vein(59, 49.6, 83, 53),
      ],
    ),
    // The roses, the middle one in front.
    _behind(middle.hull, [left.svg, right.svg]),
    middle.svg,
    // The vase.
    _e(50, 56, 12, 2.8),
    _behindAll(bow.fronts, [
      _p(
        'M38 56 C38 60 41 61 41 64 C41 68 28 68 28 79 C28 87 34 93 42 93 H58 '
        'C66 93 72 87 72 79 C72 68 59 68 59 64 C59 61 62 60 62 56',
      ),
    ]),
    bow.svg,
    _h(50, 82.4, 11),
    // Two petals fallen.
    _p('M79 92 c2.4 -4.4 7.6 -4 9.6 0 c-3 2.6 -6.6 2.6 -9.6 0 z'),
    _p('M11 90 c2 -3.6 6.4 -3.2 8 0 c-2.6 2.2 -5.6 2.2 -8 0 z'),
  ].join();
}

/// Two mugs on a tray, one heart across the pair.
String _mugs() {
  const front =
      'M14 40 A16.5 4.2 0 0 0 47 40 V73 C47 81 42 86 34 86 H27 '
      'C19 86 14 81 14 73 Z';
  const hull =
      'M14 40 A16.5 4.2 0 0 1 47 40 V73 C47 81 42 86 34 86 H27 '
      'C19 86 14 81 14 73 Z';
  final mug = [
    _e(30.5, 40, 16.5, 4.2),
    _p('M14 40 V73 C14 81 19 86 27 86 H34 C42 86 47 81 47 73 V40'),
    _p('M14 47 C6 45 3.6 55 5.2 64 C6.6 70.6 10.4 73 14 72'),
    _p('M14 53.4 C10.6 52.6 9 57 9.8 62 C10.4 65.6 12 66.6 14 66.4'),
    _within(front, [_h(50, 63, 33)]),
    _p('M30.5 30 c-4.5 -4.5 4.5 -8 0 -13'),
  ];
  return [
    // The tray.
    _behindAll(
      [hull, 'M46 44 H54 V84 H46 Z'],
      [
        _behind(hull, transform: 'translate(100 0) scale(-1 1)', [
          _e(50, 83, 44, 7.5),
        ]),
      ],
    ),
    _p('M6 83 V85.4 A44 7.5 0 0 0 94 85.4 V83'),
    ...mug,
    _mirror(mug),
    _h(50, 14, 12),
  ].join();
}

/// The memory box: a photo, a letter and a rose kept in it.
String _memoryBox() {
  // What shows above the box's front edges.
  const above = 'M-50 -50 H150 V50 H84 L68 58 H16 L-50 58 Z';
  const turnPhoto = 'translate(33 41) rotate(-10)';
  const turnLetter = 'translate(59 40) rotate(9)';
  final photo = _rectD(-13, -18, 26, 36, 1.6);
  final letter = _rectD(-17, -13, 34, 34, 1.6);
  final seal = _heartD(0, 3.6, 9);
  final rose = _rose(82, 22, 8.5, 40);
  return [
    _within(above, [
      // The photo, in front.
      _g(turnPhoto, [_p(photo), _r(-9.5, -14.5, 19, 18, 1), _h(0, -5.5, 10)]),
      _behind(photo, transform: turnPhoto, [
        // The letter.
        _g(turnLetter, [
          _p(letter),
          _behind(seal, [_p('M-17 -12 L0 3 L17 -12')]),
          _p(seal),
        ]),
        _behind(letter, transform: turnLetter, [
          // The rose, and the back of the box.
          rose.svg,
          _behind(rose.hull, [
            _p('M82 29 C83.6 38 82 46 80 53'),
            _p(_pointLeafD(82.6, 41, 93, 36.4, 2.6)),
          ]),
          _p('M16 58 L32 50 H84'),
        ]),
      ]),
    ]),
    // The box.
    _p('M16 58 H68 V90 H16 Z M68 58 L84 50 V82 L68 90'),
    _r(30, 67, 24, 15, 2),
    _h(42, 74.5, 8),
    _h(57, 13, 8, turn: 10),
    sparkle(8, 46, 4),
    _h(10, 16, 7, turn: -12),
  ].join();
}

/// A bicycle made for two.
String _tandem() =>
    [
      // The wheels.
      _c(22, 70, 15.6),
      _c(22, 70, 11.2),
      _c(22, 70, 2.2),
      _c(78, 70, 15.6),
      _c(78, 70, 11.2),
      _c(78, 70, 2.2),
      // The frame.
      _p('M33.4 46 H70.6'),
      _p('M22 70 L33.4 46 M22 70 L38 68 H57 L70.8 47.4'),
      _p('M32 37 L38 68 M51 37 L57 68'),
      _p('M69.4 39 L71 47 C72.4 57 75 64 78 70'),
      // The saddles and the handlebars.
      _p(_capD(26.4, 35, 37.4, 35, 2)),
      _p(_capD(45.4, 35, 56.4, 35, 2)),
      _p('M69.4 39 L68.4 31.4 M62 30.6 H70 C74.4 30.6 74.4 36.6 70.4 36.6'),
      _p('M51.8 41 H58 C61 41 61 37.4 58.6 37.4'),
      // The pedals.
      _c(38, 68, 3.6),
      _p('M39.4 71.2 L42 77 M39 77.4 H45'),
      _c(57, 68, 3.6),
      _p('M55.6 64.8 L53 59 M50 58.6 H56'),
      // The basket, flowers in it.
      _p('M71.6 41.6 H78 M77.4 35 H93.6 L91.6 47.6 H79.4 Z'),
      _p('M78.4 41 H92.6'),
      _h(85.4, 25, 9),
      _p(
        'M85.4 29.4 V35 M80 35 C80 31.6 78.6 29.6 77 28.4 M91 35 C91 31.6 92.4 29.6 94 28.4',
      ),
      // The road, and hearts trailing behind.
      _p('M8 88.6 H36 M44 88.6 H52 M64 88.6 H92'),
      _h(11, 43, 7.4, turn: -14),
      _h(19, 27, 10, turn: -8),
      _h(38, 19, 7, turn: 10),
      sparkle(54, 14, 4.4),
    ].join();

/// The card, and the envelope it came in.
String _card() {
  const turn = 'translate(66 72) rotate(-10)';
  final envelope = _rectD(-22, -14, 44, 28, 2);
  final seal = _heartD(0, 3.6, 9);
  return [
    _behind(envelope, transform: turn, [
      // The card, standing open.
      _p('M16 22 L56 16 V80 L16 86 Z'),
      _p('M56 25.1 L68 26 V83 L16 86'),
      _p('M21 27.3 L51 22.8 V74.6 L21 79.1 Z'),
      _h(36, 50.4, 18),
    ]),
    // The envelope.
    _g(turn, [
      _p(envelope),
      _behind(seal, [_p('M-22 -13 L0 3 L22 -13')]),
      _p(seal),
    ]),
    _h(83, 36, 10, turn: 14),
    sparkle(85, 15, 4.6),
    sparkle(8, 10, 3.6),
  ].join();
}

// ---- The medium pieces ----

/// A sealed envelope.
String _envelope() {
  final seal = _cloudD(50, 55, 9.6, 9, 1.4);
  return _g('rotate(-8 50 50)', [
    _r(10, 24, 80, 56, 4),
    _behind(seal, [
      _p('M11.5 26.5 L50 56 L88.5 26.5'),
      _p('M11.5 77.5 L37 46 M88.5 77.5 L63 46'),
    ]),
    _p(seal),
    _h(50, 55.4, 9.6),
    _h(78, 11, 10, turn: 12),
    _h(62, 13.6, 6, turn: -10),
  ]);
}

/// A round present, a bow on its lid.
String _gift() {
  final bow = _giftBow(50, 39, 44);
  const lid = 'M17 40 V50 A33 8.5 0 0 0 83 50 V40 A33 8.5 0 0 0 17 40 Z';
  return [
    _behind(lid, [_p('M21 54 V82 A29 7.5 0 0 0 79 82 V54')]),
    _behindAll(bow.fronts, [
      _e(50, 40, 33, 8.5),
      _p('M44 48.4 L47 41 M56 48.4 L53 41'),
    ]),
    _p('M17 40 V50 A33 8.5 0 0 0 83 50 V40'),
    _p('M44 48.4 V89.3 M56 48.4 V89.3'),
    _h(31.4, 71, 10),
    _h(68.6, 71, 10),
    bow.svg,
  ].join();
}

/// The photo album.
String _album() => _g('rotate(6 50 50)', [
  _r(19, 9, 58, 72, 4),
  _p('M77 15 L83.6 20.6 V84 a3.6 3.6 0 0 1 -3.6 3.6 H26.6 L20.4 80'),
  _p('M27.6 9 V81'),
  _p('M67 9 L77 19 M67 81 L77 71'),
  _e(52, 40, 14, 16.4),
  _h(52, 40.8, 14),
  _p('M41 66.6 H63'),
  _p('M44 87.6 V95.4 l3.6 -3.2 l3.6 3.2 V87.6'),
]);

/// Two photos pegged on a line.
String _photoString() {
  const turnL = 'translate(29 55) rotate(-7)';
  const turnR = 'translate(71 55) rotate(6)';
  final photo = _rectD(-15, -19, 30, 38, 2);
  final peg = _capD(0, -30.4, 0, -15, 2.7);
  List<String> pegged(Iterable<String> picture) => [
    _behind(peg, [_p(photo)]),
    _p(peg),
    _r(-10.5, -11.5, 21, 20, 1),
    ...picture,
  ];
  return [
    _behind(peg, transform: turnL, [
      _behind(peg, transform: turnR, [_p('M5 17 C30 28 70 28 95 17')]),
    ]),
    _g(turnL, pegged([_h(0, -1.5, 12)])),
    _g(
      turnR,
      pegged([
        _p('M-10.5 4 C-6 -3 -1.6 -3 1.4 2 C4 -2.6 8 -2.6 10.5 1'),
        _c(4.6, -6, 2.2),
      ]),
    ),
  ].join();
}

/// The ring in its box.
String _ringBox() {
  const gem = 'M43.5 35 H56.5 L61 41 L50 52.4 L39 41 Z';
  return [
    // The lid, open.
    _p('M22 58 V35 C22 27 30 22 50 22 C70 22 78 27 78 35 V58'),
    _p(
      'M28.5 58 V36.6 C28.5 31.6 34 28.6 50 28.6 C66 28.6 71.5 31.6 71.5 36.6 '
      'V58',
    ),
    // The ring.
    _behind(gem, [_p('M40.5 58 A9.5 9.5 0 0 1 59.5 58')]),
    _p(gem),
    _p('M39 41 H61'),
    // The box.
    _r(19, 58, 62, 31, 5),
    _h(50, 73.6, 11),
    sparkle(89, 24, 6),
    sparkle(10, 36, 4.6),
  ].join();
}

/// A rosette for the two of us.
String _rosette() {
  final frill = _cloudD(50, 37, 26, 12, 3);
  const tailL = 'M38 58 L27 93 L38 86.6 L46 95 L53 60 Z';
  const tailR = 'M62 58 L73 93 L62 86.6 L54 95 L47 60 Z';
  return [
    _behind(frill, [
      _union([tailL, tailR]),
    ]),
    _p(frill),
    for (var i = 0; i < 12; i++)
      _g('rotate(${i * 30} 50 37)', [_p('M69.6 37 H74.6')]),
    _c(50, 37, 16.4),
    _h(50, 37.6, 16),
  ].join();
}

/// A bottle, a bow at its neck.
String _bottle() {
  final bow = _bow(50, 37, 26);
  return _g('rotate(13 50 50)', [
    _behindAll(bow.fronts, [
      _p(
        'M36 52 C36 45 45 42 45 32 V18 H55 V32 C55 42 64 45 64 52 V88 '
        'a5 5 0 0 1 -5 5 H41 a5 5 0 0 1 -5 -5 Z',
      ),
    ]),
    _r(43.4, 8, 13.2, 10, 2.6),
    _p('M45 26 l2.5 3 l2.5 -3 l2.5 3 l2.5 -3'),
    _p('M36 61 H64 M36 83 H64'),
    _h(50, 72, 12),
    bow.svg,
    sparkle(22, 30, 5.6),
    sparkle(78, 58, 4.6),
  ]);
}

/// Two candles lit, leaning in.
String _candles() {
  List<String> candle(double x, double top, double lean) => [
    _p(
      'M${_n(x - 5.5)} 70 V${_n(top)} C${_n(x - 3)} ${_n(top - 2.6)} '
      '${_n(x + 3)} ${_n(top - 2.6)} ${_n(x + 5.5)} ${_n(top)} V70',
    ),
    _p('M${_n(x)} ${_n(top - 2)} V${_n(top - 6)}'),
    _p(
      'M${_n(x)} ${_n(top - 6)} C${_n(x - 8)} ${_n(top - 12)} '
      '${_n(x - 3 + lean)} ${_n(top - 21)} ${_n(x + 2 * lean)} ${_n(top - 28)} '
      'C${_n(x + 4 + lean)} ${_n(top - 21)} ${_n(x + 8)} ${_n(top - 12)} '
      '${_n(x)} ${_n(top - 6)} Z',
    ),
    // The holder.
    _p(
      'M${_n(x - 13)} 70 H${_n(x + 13)} C${_n(x + 13)} 76 ${_n(x + 7)} 78.6 '
      '${_n(x)} 78.6 C${_n(x - 7)} 78.6 ${_n(x - 13)} 76 ${_n(x - 13)} 70 Z',
    ),
    _p('M${_n(x)} 78.6 V86.4'),
    _p(
      'M${_n(x - 10)} 92 C${_n(x - 10)} 84.6 ${_n(x + 10)} 84.6 '
      '${_n(x + 10)} 92 Z',
    ),
  ];
  return [
    ...candle(29, 44, 2.4),
    ...candle(71, 36, -2.4),
    _h(50, 53, 13),
  ].join();
}

/// A heart locket on its chain.
String _locket() =>
    [
      _p('M14 6 C20 24 34 33 45.9 36.4'),
      _p('M86 6 C80 24 66 33 54.1 36.4'),
      sparkle(50, 16, 6),
      _c(50, 37, 4.2),
      _p('M50 41.2 V48.6'),
      _p(_heartD(50, 65, 56)),
      _p(_heartD(50, 65, 36)),
      sparkle(50, 63.6, 6),
      sparkle(87, 48, 5),
    ].join();

/// The tree with our heart cut in it.
String _carvedTree() {
  final crown = _cloudD(50, 33, 27, 9, 4.4, turn: 0.35);
  return [
    _behind(crown, [_p('M39 50 C39 70 37 83 30 93 H70 C63 83 61 70 61 50')]),
    _p(crown),
    _p('M31 28 c3 -6 9 -9 15 -8 M56 40 c5 2 10 1 14 -3'),
    _h(50, 75, 13),
    _p('M14 93 H30 M70 93 H86'),
  ].join();
}

/// The keys to our home.
String _keys() {
  const turn = 'translate(42.3 20.3) rotate(40)';
  final bow = _discD(0, 8.5, 8.5);
  final hole = _discD(0, 5, 2.8);
  final key = [
    _p(bow),
    _p(hole),
    _behind(bow, [_p('M-3 12 V50 a3 3 0 0 0 6 0 V12')]),
    _p('M-3 31 h-7 v6.4 h7 M-3 42 h-5 v5.6 h5'),
  ];
  const mirrored = 'translate(100 0) scale(-1 1) $turn';
  return [
    // The ring, through both keys.
    _behind('$bow $hole', transform: turn, [
      _behind('$bow $hole', transform: mirrored, [_c(50, 19, 12)]),
    ]),
    _g(turn, key),
    _g(mirrored, key),
    // The little house on it.
    _p('M50 31 V52.6'),
    _p('M36.6 66.6 L50 52.6 L63.4 66.6'),
    _p('M41 62 V83 H59 V62'),
    _h(50, 72.6, 9.6),
  ].join();
}

/// A slice of the cake.
String _cakeSlice() {
  const slice = 'M12 50 L66 30 L88 46 V70 L12 74 Z';
  return [
    // The plate.
    _behind(slice, [_e(50, 76, 44, 9)]),
    _p('M6 76 V78.4 A44 9 0 0 0 94 78.4 V76'),
    // The slice.
    _p(slice),
    _p('M12 50 L88 46'),
    _p(_bumps(88, 51, 12, 55, 6, 2.2)),
    _p('M12 65.6 L88 61.6'),
    // The heart on it.
    _p('M61 28.6 V39'),
    _h(61, 20.4, 15),
  ].join();
}

/// An instant camera, a photo coming out.
String _camera() =>
    [
      _r(13, 21, 74, 46, 8),
      _p('M63 21 V16.4 H77 V21'),
      _c(50, 44, 15),
      _c(50, 44, 8),
      _r(19, 27.4, 11, 8, 2),
      _c(77, 32.4, 3.4),
      // The photo.
      _p(
        'M33 67 V91.5 a2.5 2.5 0 0 0 2.5 2.5 H64.5 a2.5 2.5 0 0 0 2.5 -2.5 '
        'V67',
      ),
      _h(50, 80.4, 13),
      sparkle(88, 9.6, 6),
      sparkle(20, 9, 4),
    ].join();

/// Our song: a record, a heart on its label.
String _record() =>
    [
      _c(45, 55, 37),
      _p('M24.5 34.5 A29 29 0 0 1 45 26 M65.5 75.5 A29 29 0 0 1 45 84'),
      _p('M30.2 40.2 A21 21 0 0 1 45 34 M59.8 69.8 A21 21 0 0 1 45 76'),
      _c(45, 55, 13),
      _h(45, 55.6, 12),
      // Two notes.
      _p('M79 22.6 V6.6 L92 4 V19'),
      _e(75.6, 23, 3.6, 2.9, filled: true),
      _e(88.6, 19.4, 3.6, 2.9, filled: true),
    ].join();

/// Two toothbrushes in one cup.
String _toothbrushes() {
  const front =
      'M28 54 A22 4.6 0 0 0 72 54 L67.5 89 C67.2 91.6 65.4 93 63 93 H37 '
      'C34.6 93 32.8 91.6 32.5 89 Z';
  const turn = 'translate(43 59) rotate(-18)';
  const mirrored = 'translate(100 0) scale(-1 1) $turn';
  final handle = _capD(0, 4, 0, -50, 3);
  final head = _rectD(3, -50, 8.4, 19, 2);
  final brush = [
    _p(handle),
    _behind(handle, [_p(head)]),
    _p('M3 -40.5 H11.4'),
  ];
  return [
    _behind(front, [
      _behind(handle, transform: turn, [
        _behind(handle, transform: mirrored, [
          _p('M28 54 A22 4.6 0 0 1 72 54'),
        ]),
      ]),
      _g(turn, brush),
      _g(mirrored, brush),
    ]),
    _p(front),
    _h(50, 75, 15),
    _h(50, 13, 9),
  ].join();
}

/// Dinner under a dome, a heart for its handle.
String _cloche() =>
    [
      _p('M16 68 C16 42 31 28 50 28 C69 28 84 42 84 68'),
      _r(6, 68, 88, 8.6, 4.3),
      _p('M31 76.6 L35 84 H65 L69 76.6'),
      _p('M26 60 C27 47 34 39.6 44 36'),
      _p('M50 22 V28'),
      _h(50, 15, 14),
      sparkle(88, 30, 6),
      sparkle(12, 36, 4.6),
    ].join();

/// Two tickets kept from a night out.
String _tickets() {
  const stub =
      'M-32 -15 H32 V-5 a5 5 0 0 0 0 10 V15 H-32 V5 a5 5 0 0 0 0 -10 Z';
  const back = 'translate(49 40) rotate(-17)';
  const front = 'translate(51 65) rotate(7)';
  final ticket = [
    _p(stub),
    for (final y in [-9.6, -3.2, 3.2, 9.6]) _dot(15, y, 1.2),
    _h(-9, 0.4, 15),
  ];
  return [
    _behind(stub, transform: front, [_g(back, ticket)]),
    _g(front, ticket),
  ].join();
}

// ---- The small pieces ----

String _miniRings() {
  const gem = 'M35 17 L46.6 29.6 L35 43 L23.4 29.6 Z';
  return [
    _behind(gem, [_c(35, 62, 22)]),
    _p(gem),
    _c(66, 62, 22),
  ].join();
}

String _miniFlute() => _g('rotate(12 50 50)', [
  _p('M30 10 H70 C70 38 62 52 50 56 C38 52 30 38 30 10 Z'),
  _p('M50 56 V86 M33 89 H67'),
  _dot(44, 24, 3.4),
  _dot(55.6, 36, 2.8),
]);

String _miniLock() =>
    [
      _r(20, 44, 60, 46, 8),
      _p('M32 44 V30 a18 18 0 0 1 36 0 V44'),
      _h(50, 67, 23),
    ].join();

String _miniCake() =>
    [
      _r(13, 60, 74, 30, 5),
      _p('M28 60 V41 a5 5 0 0 1 5 -5 H67 a5 5 0 0 1 5 5 V60'),
      _p('M50 27.6 V36'),
      _h(50, 17, 21),
    ].join();

String _miniHourglass() =>
    [
      _p('M23 10 H77 M23 90 H77'),
      _p('M31 10 C31 34 45 40 45 50 C45 60 31 66 31 90'),
      _p('M69 10 C69 34 55 40 55 50 C55 60 69 66 69 90'),
      _dot(50, 27, 3.8),
      _h(50, 75.6, 18),
    ].join();

String _miniRose() {
  final pts = <String>[];
  for (var i = 0; i <= 24; i++) {
    final t = i / 24;
    final a = 0.6 + t * 2.3 * math.pi;
    final rr = 4 + 10 * t;
    pts.add('${_n(50 + rr * math.cos(a))} ${_n(33 + rr * math.sin(a))}');
  }
  return [
    _c(50, 33, 23),
    _p('M${pts.join(' L')}'),
    _p('M50 56 V92'),
    _p(_pointLeafD(50, 80, 77, 64, 6.4)),
  ].join();
}

String _miniGift() =>
    [
      _r(18, 47, 64, 43, 5),
      _r(11, 32, 78, 15, 4),
      _p('M50 32 V90'),
      _p(
        'M50 32 C43 14 23 10 25 21 C26 29 40 32 50 32 Z '
        'M50 32 C57 14 77 10 75 21 C74 29 60 32 50 32 Z',
      ),
    ].join();

String _miniCalendar() =>
    [
      _r(14, 20, 72, 70, 8),
      _p('M14 42 H86 M34 10 V27 M66 10 V27'),
      _h(50, 66, 26),
    ].join();

final List<Motif> anniversaryV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile.
  Motif('anniv_rings', MotifTier.large, _rings()),
  Motif('anniv_calendar', MotifTier.large, _calendar()),
  Motif('anniv_toast', MotifTier.large, _toast()),
  Motif('anniv_cake', MotifTier.large, _cake()),
  Motif('anniv_hourglass', MotifTier.large, _hourglass()),
  Motif('anniv_frames', MotifTier.large, _frames()),
  Motif('anniv_love_locks', MotifTier.large, _loveLocks()),
  Motif('anniv_roses', MotifTier.large, _roses()),
  Motif('anniv_mugs', MotifTier.large, _mugs()),
  Motif('anniv_memory_box', MotifTier.large, _memoryBox()),
  Motif('anniv_tandem', MotifTier.large, _tandem()),
  Motif('anniv_card', MotifTier.large, _card()),
  // Medium.
  Motif('anniv_envelope', MotifTier.medium, _envelope()),
  Motif('anniv_gift', MotifTier.medium, _gift()),
  Motif('anniv_album', MotifTier.medium, _album()),
  Motif('anniv_photo_string', MotifTier.medium, _photoString()),
  Motif('anniv_ring_box', MotifTier.medium, _ringBox()),
  Motif('anniv_rosette', MotifTier.medium, _rosette()),
  Motif('anniv_bottle', MotifTier.medium, _bottle()),
  Motif('anniv_candles', MotifTier.medium, _candles()),
  Motif('anniv_locket', MotifTier.medium, _locket()),
  Motif('anniv_carved_tree', MotifTier.medium, _carvedTree()),
  Motif('anniv_keys', MotifTier.medium, _keys()),
  Motif('anniv_cake_slice', MotifTier.medium, _cakeSlice()),
  Motif('anniv_camera', MotifTier.medium, _camera()),
  Motif('anniv_record', MotifTier.medium, _record()),
  Motif('anniv_toothbrushes', MotifTier.medium, _toothbrushes()),
  Motif('anniv_cloche', MotifTier.medium, _cloche()),
  Motif('anniv_tickets', MotifTier.medium, _tickets()),
  // Small.
  Motif('anniv_mini_rings', MotifTier.small, _miniRings()),
  Motif('anniv_mini_flute', MotifTier.small, _miniFlute()),
  Motif('anniv_mini_lock', MotifTier.small, _miniLock()),
  Motif('anniv_mini_cake', MotifTier.small, _miniCake()),
  Motif('anniv_mini_hourglass', MotifTier.small, _miniHourglass()),
  Motif('anniv_mini_rose', MotifTier.small, _miniRose()),
  Motif('anniv_mini_gift', MotifTier.small, _miniGift()),
  Motif('anniv_mini_calendar', MotifTier.small, _miniCalendar()),
  // In the narrow gaps: a ring with its stone, a heart, a sparkle.
  Motif('anniv_f_ring', MotifTier.filler, _c(50, 60, 30) + _dot(50, 21, 10)),
  Motif('anniv_f_heart', MotifTier.filler, _h(50, 52, 84)),
  Motif('anniv_f_spark', MotifTier.filler, sparkle(50, 50, 44)),
];
