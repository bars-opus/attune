// New Year, second version (owner 2026-12-10): the night's own drawings, so
// the pattern says New Year's Eve at a glance. Twelve heroes (the clock at
// midnight in a party hat, fireworks, the bottle popping, two glasses
// clinking, the city at midnight, a disco ball, the ice bucket, two party
// hats, rockets, a party popper, a bow tie and a sequinned shoe, balloons)
// and round them the smaller things of the night.
//
// Same rules as motifs.dart: a 100 x 100 box centred on (50, 50), strokes
// only, one line weight (the renderer sets it), three-quarter views with a
// little depth. The detail in each tier is spaced for the size that tier
// is drawn at (heroes fine, mediums bolder, smalls and fillers plain).
// No year numbers (the tile is used every year): the only digits are the
// clock's 12 and the countdown's 3, 2, 1.
import 'dart:math' as math;

import '../motifs.dart';

String _n(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

String _p(String d, {String extra = ''}) => '<path d="$d"$extra/>';

const _fill = ' fill="#000" stroke="none"';
const _dash = ' stroke-dasharray="3 4.5"';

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
  final id = 'y${_clipIds++}';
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
  final id = 'y${_clipIds++}';
  return '<clipPath id="$id"><path d="$shape"/></clipPath>'
      '<g clip-path="url(#$id)">${body.join()}</g>';
}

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

/// A fluffy closed outline: [n] even bumps round a circle of [r], each
/// [depth] proud of it.
String _pomD(double cx, double cy, double r, int n, double depth) {
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final a = i * 2 * math.pi / n;
    final x = cx + r * math.cos(a), y = cy + r * math.sin(a);
    if (i == 0) {
      out.write('M${_n(x)} ${_n(y)}');
      continue;
    }
    final m = (i - 0.5) * 2 * math.pi / n;
    final peak = r * math.cos(math.pi / n) + depth;
    // The control point that takes the curve through the bump's peak.
    final qx = cx + (2 * peak - r * math.cos(math.pi / n)) * math.cos(m);
    final qy = cy + (2 * peak - r * math.cos(math.pi / n)) * math.sin(m);
    out.write(' Q${_n(qx)} ${_n(qy)} ${_n(x)} ${_n(y)}');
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

/// A square turned by [degrees] about its middle, as path data.
String _squareD(double cx, double cy, double s, double degrees) {
  final a = degrees * math.pi / 180;
  final h = s / 2;
  final pts = [
    for (final c in [
      [-h, -h],
      [h, -h],
      [h, h],
      [-h, h],
    ])
      '${_n(cx + c[0] * math.cos(a) - c[1] * math.sin(a))} '
          '${_n(cy + c[0] * math.sin(a) + c[1] * math.cos(a))}',
  ];
  return 'M${pts.join(' L')} Z';
}

/// The point [r] from ([cx], [cy]), [degrees] clockwise from straight up.
(double, double) _at(double cx, double cy, double r, double degrees) {
  final a = degrees * math.pi / 180;
  return (cx + r * math.sin(a), cy - r * math.cos(a));
}

/// A ray of a burst round ([cx], [cy]): from [from] out to [to].
String _ray(double cx, double cy, double from, double to, double degrees) {
  final a = _at(cx, cy, from, degrees), b = _at(cx, cy, to, degrees);
  return 'M${_n(a.$1)} ${_n(a.$2)} L${_n(b.$1)} ${_n(b.$2)}';
}

/// A teardrop of a burst round ([cx], [cy]): its point [from] out, its
/// round end [to] out, [w] half across.
String _petal(
  double cx,
  double cy,
  double from,
  double to,
  double w,
  double degrees,
) {
  final mid = from + (to - from) * 0.55;
  return _g('translate(${_n(cx)} ${_n(cy)}) rotate(${_n(degrees)})', [
    _p(
      'M0 ${_n(-from)} C${_n(w)} ${_n(-mid)} ${_n(w)} ${_n(-to)} 0 ${_n(-to)} '
      'C${_n(-w)} ${_n(-to)} ${_n(-w)} ${_n(-mid)} 0 ${_n(-from)} Z',
    ),
  ]);
}

/// A crescent moon, its horns to the upper right.
String _crescentD(double cx, double cy, double r) =>
    'M${_n(cx + 0.35 * r)} ${_n(cy - 0.94 * r)} '
    'A${_n(r)} ${_n(r)} 0 1 0 ${_n(cx + 0.94 * r)} ${_n(cy + 0.35 * r)} '
    'A${_n(r * 0.8)} ${_n(r * 0.8)} 0 0 1 ${_n(cx + 0.35 * r)} ${_n(cy - 0.94 * r)} Z';

/// The point at [t] along a cubic curve.
({double x, double y}) _onCurve(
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
  return (x: f(0), y: f(1));
}

/// [d] (path data without arcs) drawn [k] times as big, from the origin.
String _scaleD(String d, double k) => d.replaceAllMapped(
  RegExp(r'-?\d+(\.\d+)?'),
  (m) => _n(double.parse(m[0]!) * k),
);

// ---- Shared: the champagne bottle and its cork ----

/// The bottle upright, its mouth at (0, 0), its base at y 60 (times [k]):
/// its solid shape.
String _bottleHull(double k) => _scaleD(
  'M-5.2 0 H5.2 V3.4 H4.2 V18 C4.2 26 11 26 11 35 V56.4 '
  'C11 58.8 9.2 60 6.8 60 H-6.8 C-9.2 60 -11 58.8 -11 56.4 V35 '
  'C-11 26 -4.2 26 -4.2 18 V3.4 H-5.2 Z',
  k,
);

/// The bottle's drawing: lip, foil, shoulders, a label with a heart.
List<String> _bottle(double k, {bool label = true}) => [
  _p(_scaleD('M-5.2 0 H5.2 V3.4 H-5.2 Z', k)),
  _p(
    _scaleD(
      'M-4.2 3.4 V18 C-4.2 26 -11 26 -11 35 V56.4 C-11 58.8 -9.2 60 -6.8 60 '
      'H6.8 C9.2 60 11 58.8 11 56.4 V35 C11 26 4.2 26 4.2 18 V3.4',
      k,
    ),
  ),
  _p(
    _scaleD(
      'M-4.2 9 C-2 10.4 2 10.4 4.2 9 M-4.2 14.6 C-2 16 2 16 4.2 14.6 '
      'M-11 38 C-5 40.6 5 40.6 11 38',
      k,
    ),
  ),
  if (label) ...[
    _p(_scaleD('M-11 53 C-5 55.6 5 55.6 11 53', k)),
    heart(0, 46.8 * k, 8.6 * k, filled: true),
  ],
];

/// The cork, its head up, the foot of its head at (0, 0).
const _corkHead = 'M-6.4 -1 C-8 -10 8 -10 6.4 -1 C5.8 0.8 -5.8 0.8 -6.4 -1 Z';
const _corkStem = 'M-4.2 0.2 L-5 8.4 C-2.4 10 2.4 10 5 8.4 L4.2 0.2';

// ---- The heroes ----

/// The clock at midnight, a party hat on it.
String _clock() {
  const cx = 50.0, cy = 58.0;
  const hat = 'M-11.5 0 L0 -23 L11.5 0 A11.5 3.6 0 0 1 -11.5 0 Z';
  const turn = 'translate(36.4 28.6) rotate(-24)';
  final pom = _discD(0, -25.6, 3.5);
  return [
    _behind(hat, transform: turn, [_c(cx, cy, 34), _c(cx, cy, 29.5)]),
    // The party hat.
    _g(turn, [
      _behind(pom, [_p(hat)]),
      _p(pom),
      _p('M-7.5 -8 A7.5 2.4 0 0 0 7.5 -8 M-4 -15 A4 1.3 0 0 0 4 -15'),
    ]),
    // The hours: 12 at the top, the rest as marks.
    _p('M44.8 33.6 L46.6 32 V38.4'),
    _p(
      'M50.4 33.6 C50.6 31.4 55 31.4 55 33.8 C55 35.6 51.6 36.6 50.4 38.4 H55.2',
    ),
    for (var i = 1; i < 12; i++)
      if (i % 3 == 0)
        _p(_ray(cx, cy, 20.6, 24.8, i * 30))
      else
        _dot(_at(cx, cy, 23.4, i * 30).$1, _at(cx, cy, 23.4, i * 30).$2, 1),
    // Both hands at twelve.
    _p('M50 58 L47 51.6 L50 45.6 L53 51.6 Z'),
    _p('M50 45.6 V42.4'),
    _dot(cx, cy, 2.1),
    // It strikes.
    _p('M90.6 45 C93.6 53 93.6 63 90.6 71 M9.4 45 C6.4 53 6.4 63 9.4 71'),
    sparkle(76, 13, 6.5),
    sparkle(89, 31, 4.2),
  ].join();
}

/// Fireworks: four bursts, each its own kind.
String _fireworks() {
  const ax = 38.0, ay = 37.0;
  const bx = 76.0, by = 71.0;
  const cx = 23.0, cy = 81.0;
  const dx = 83.0, dy = 19.0;
  return [
    // The big one: rays tipped with dots and rings.
    sparkle(ax, ay, 5),
    for (var i = 0; i < 12; i++)
      if (i.isEven) ...[
        _p(_ray(ax, ay, 9, 24, 15.0 + i * 30)),
        _dot(
          _at(ax, ay, 28, 15.0 + i * 30).$1,
          _at(ax, ay, 28, 15.0 + i * 30).$2,
          1.5,
        ),
      ] else ...[
        _p(_ray(ax, ay, 13, 20.2, 15.0 + i * 30)),
        _c(
          _at(ax, ay, 22.4, 15.0 + i * 30).$1,
          _at(ax, ay, 22.4, 15.0 + i * 30).$2,
          2.2,
        ),
      ],
    // A peony of teardrops.
    _dot(bx, by, 1.5),
    for (var i = 0; i < 8; i++) ...[
      _petal(bx, by, 5, 13.4, 3.2, i * 45.0),
      _dot(
        _at(bx, by, 16.6, 22.5 + i * 45).$1,
        _at(bx, by, 16.6, 22.5 + i * 45).$2,
        1.2,
      ),
    ],
    // A small one, two rings of sparks.
    for (var i = 0; i < 6; i++) _p(_ray(cx, cy, 4.4, 7.6, i * 60.0)),
    for (var i = 0; i < 12; i++) _p(_ray(cx, cy, 10.4, 13.4, 15.0 + i * 30)),
    // A little star of a burst.
    _dot(dx, dy, 1.3),
    for (var i = 0; i < 8; i++)
      _p(_ray(dx, dy, 5.6, i.isEven ? 11.4 : 9, i * 45.0)),
    // The big one's trail.
    _p('M52 93 C52 84 47.6 76 44.4 69', extra: _dash),
  ].join();
}

/// The bottle pops: the cork flies, the foam sprays.
String _champagnePop() {
  final foam = _pomD(0, -3.6, 7, 7, 1.8);
  return [
    _g('translate(55 38) rotate(42)', [
      _behind(foam, _bottle(1.08)),
      _p(foam),
      // The spray.
      _p('M0 -13.6 V-20.6 M-7.6 -11.4 L-12.4 -17.6 M7.6 -11.4 L12.4 -17.6'),
      _c(-16.6, -24, 2.3),
      _dot(-7.4, -26.6, 1.3),
      _dot(10.4, -23.6, 1.3),
      // The cork.
      _g('translate(1.6 -35) rotate(16)', [_p(_corkHead), _p(_corkStem)]),
    ]),
    // Drops falling back.
    _c(71, 36, 2.7),
    _c(80.6, 47, 2.3),
    _dot(87, 59, 1.5),
    _dot(64, 48, 1.3),
    sparkle(26, 30, 7),
  ].join();
}

/// Two glasses clink, a heart over them.
String _toast() {
  final glass = [
    _e(0, 0, 12.5, 3.4),
    _p('M-12.5 0 C-12.5 23 -8 39 0 46 C8 39 12.5 23 12.5 0'),
    _p('M-11.8 12 C-6 14.6 6 14.6 11.8 12'),
    _p('M0 46 V64.6'),
    _e(0, 68, 13, 3.4),
    _dot(-4, 21.6, 1.2),
    _dot(3.4, 27.6, 1.2),
    _dot(-0.6, 35.6, 1.2),
    _dot(5, 19, 1.2),
  ];
  final one = _g('translate(37.9 24.6) rotate(15)', glass);
  return [
    one,
    _mirror([one]),
    // The clink.
    _p('M50 21.4 V16.4 M44.6 19.6 L42 15.2 M55.4 19.6 L58 15.2'),
    heart(50, 8, 10.5, filled: true),
    sparkle(50, 56, 7),
    _c(44, 73, 2.3),
    _c(56.6, 79, 2.7),
  ].join();
}

/// The city at midnight: the clock tower, the moon, fireworks over the roofs.
String _skyline() {
  const fx = 76.0, fy = 25.0;
  const gx = 35.0, gy = 16.0;
  return [
    _p('M4 91 H96'),
    _p('M7 91 V64 H21 V50 H35 V70 H41 V46 H59 V70 H64 V55 H79 V66 H93 V91'),
    // The clock tower.
    _p('M39.4 46 H60.6 M41.6 46 L50 26 L58.4 46 M50 26 V21'),
    _dot(50, 19.4, 1.4),
    _c(50, 56, 6.4),
    _p('M50 56 V51.2'),
    _dot(50, 56, 1.1),
    _p('M46.4 68.4 V76.6 M53.6 68.4 V76.6'),
    _p('M46.2 91 V84.6 a3.8 3.8 0 0 1 7.6 0 V91'),
    // Windows.
    for (final y in [70.0, 76.5, 83.0])
      for (final x in [11.6, 16.6]) _dot(x, y, 1),
    for (final y in [56.6, 63.2, 69.8, 76.4, 83.0]) _p('M25 $y H31'),
    _p('M28 50 V41.4'),
    _dot(28, 40, 1.2),
    for (final y in [61.0, 67.5, 74.0, 80.5])
      for (final x in [68.6, 74.4]) _dot(x, y, 1),
    _p('M67 55 V50 H76 V55'),
    for (final y in [72.0, 78.5, 85.0])
      for (final x in [83.6, 88.6]) _dot(x, y, 1),
    // The moon.
    _p(_crescentD(15, 28, 9)),
    // Fireworks.
    for (var i = 0; i < 10; i++)
      if (i.isEven) ...[
        _p(_ray(fx, fy, 5, 12.6, i * 36.0)),
        _dot(_at(fx, fy, 16.2, i * 36).$1, _at(fx, fy, 16.2, i * 36).$2, 1.2),
      ] else
        _p(_ray(fx, fy, 7.4, 11.4, i * 36.0)),
    for (var i = 0; i < 6; i++) _p(_ray(gx, gy, 3.6, 8.4, 30.0 + i * 60)),
  ].join();
}

/// A disco ball, turning.
String _discoBall() {
  const cx = 50.0, cy = 58.0, r = 34.0;
  final cap = _rectD(44.2, 14.4, 11.6, 10, 2);
  return [
    _p('M50 4 V14.4'),
    _p(cap),
    _behind(cap, [_c(cx, cy, r)]),
    _within(_discD(cx, cy, r), [
      for (final dy in [-22.0, -11.0, 0.0, 11.0, 22.0])
        _p(
          'M14 ${_n(cy + dy - 2.6)} Q50 ${_n(cy + dy + 5.2)} '
          '86 ${_n(cy + dy - 2.6)}',
        ),
    ]),
    _behind(cap, [
      _p('M50 24 V92'),
      for (final a in [12.0, 24.0]) ...[
        _p('M50 24 A${_n(a)} 34 0 0 0 50 92'),
        _p('M50 24 A${_n(a)} 34 0 0 1 50 92'),
      ],
    ]),
    // Its light.
    for (final a in [57.0, 122.0, 238.0, 303.0]) _p(_ray(cx, cy, 38, 43, a)),
    sparkle(87, 20, 7),
    sparkle(13, 22, 5.5),
  ].join();
}

/// The ice bucket, the bottle in it.
String _iceBucket() {
  const front = 'M19 50 A31 7.4 0 0 0 81 50 L74 86 A24 5.6 0 0 1 26 86 Z';
  const lean = 'translate(68 8) rotate(24)';
  final bottle = _bottleHull(1);
  final cubeA = _squareD(30.6, 44, 12, -16);
  final cubeB = _squareD(72, 45.6, 11, 20);
  final cubeC = _squareD(41, 39.6, 11, 9);
  return [
    // The ring handles.
    _behind(front, [_c(17.6, 63, 4.8), _c(82.4, 63, 4.8)]),
    // The far rim, behind the ice and the bottle.
    _behind(bottle, transform: lean, [
      _behindAll([cubeA, cubeB, cubeC], [_p('M19 50 A31 7.4 0 0 1 81 50')]),
    ]),
    _behind(front, [
      _behind(bottle, transform: lean, [
        _behind(cubeA, [_p(cubeC)]),
        _p(cubeA),
        _p(cubeB),
        _p('M27.6 41 l3 -1 M69.6 43 l2.6 1.2'),
      ]),
      _g(lean, _bottle(1, label: false)),
    ]),
    // The bucket.
    _p('M19 50 A31 7.4 0 0 0 81 50'),
    _p('M19 50 L26 86 A24 5.6 0 0 0 74 86 L81 50'),
    _p('M19.9 54.8 A31 7.4 0 0 0 80.1 54.8'),
    heart(50, 73.6, 11, filled: true),
    // Cold drops.
    _p('M32 66.6 c-2 3 -2.6 4.6 0 5.6 c2.6 -1 2 -2.6 0 -5.6 z'),
    _p('M67.6 71 c-2 3 -2.6 4.6 0 5.6 c2.6 -1 2 -2.6 0 -5.6 z'),
    sparkle(24, 22, 7),
  ].join();
}

/// Two party hats, one striped, one spotted, a heart between them.
String _partyHats() {
  const cone = 'M-19 0 L0 -68 L19 0 A19 5.6 0 0 1 -19 0 Z';
  final pom = _pomD(0, -70.6, 5.6, 7, 1.5);
  List<String> hat(List<String> pattern) => [
    _behind(pom, [_p(cone)]),
    _within(cone, pattern),
    _p(pom),
  ];
  return [
    _g(
      'translate(29 85.4) rotate(-9)',
      hat([for (var y = -52; y <= 24; y += 12) _p('M-30 $y L30 ${y - 22}')]),
    ),
    _g(
      'translate(71 86.6) rotate(9)',
      hat([
        _p('M-16.8 -8 A16.8 4.9 0 0 0 16.8 -8'),
        _dot(-7.6, -19, 1.5),
        _c(4.4, -21, 2.4),
        _dot(-1.6, -31, 1.5),
        _c(0.6, -42, 2.4),
        _dot(0, -53, 1.5),
      ]),
    ),
    heart(50, 38, 15, filled: true),
    sparkle(50, 15, 6),
    _c(50, 58, 2.4),
  ].join();
}

/// Three rockets, ready to go up.
String _rockets() {
  const nose = 'M-8.4 -17 L0 -32 L8.4 -17 A8.4 2.6 0 0 1 -8.4 -17 Z';
  const body = 'M-6.6 -17 V12 A6.6 2.2 0 0 0 6.6 12 V-17 Z';
  List<String> rocket(List<String> pattern, {bool fuse = true}) => [
    _p(nose),
    _behind(nose, [
      _p('M-6.6 -17 V12 A6.6 2.2 0 0 0 6.6 12 V-17'),
      _within(body, pattern),
    ]),
    _p('M0 14.2 V46'),
    if (fuse) ...[
      _p('M-4 13.8 C-5 18 -9.4 17.6 -10.4 22'),
      sparkle(-11, 27, 4),
    ],
  ];
  return [
    _g(
      'translate(50 42)',
      rocket([
        for (final y in [-4, 5, 14, 23]) _p('M-10 $y L10 ${y - 10}'),
      ], fuse: false),
    ),
    _g(
      'translate(25 48) rotate(-22)',
      rocket([
        _p(
          'M-6.6 -6.4 A6.6 2.2 0 0 0 6.6 -6.4 M-6.6 3.6 A6.6 2.2 0 0 0 6.6 3.6',
        ),
        _dot(0, 0.8, 1.3),
      ]),
    ),
    _g(
      'translate(75 48) rotate(22) scale(-1 1)',
      rocket([
        heart(0, -2.4, 8.4, filled: true),
        _p('M-6.6 5.6 A6.6 2.2 0 0 0 6.6 5.6'),
      ]),
    ),
    sparkle(31.6, 11, 5.5),
    sparkle(69, 13, 4.6),
  ].join();
}

/// A party popper going off: streamers, a star, a heart, confetti.
String _popper() =>
    [
      _g('translate(10 92) rotate(42)', [
        _p('M-17 -52 L0 0 L17 -52'),
        _e(0, -52, 17, 5.6),
        _p(
          'M-5.6 -17 A5.6 1.9 0 0 0 5.6 -17 M-11.2 -34 A11.2 3.7 0 0 0 11.2 -34',
        ),
        _dot(0, -26, 1.4),
        _dot(-5, -43.6, 1.4),
        _dot(5.4, -44, 1.4),
      ]),
      // Streamers.
      _p('M36 40 C29 33 42 28 36 20 C30 12 42 8 38 3'),
      _p(
        'M52 44 C61 45 58 33 66 31.4 C74 30 72 19.4 80 17.6 C85.6 16.4 88.6 12 89.6 7',
      ),
      _p('M60 60 C67 67 72 54 80 60 C88 66 90 55 96 58'),
      // Confetti.
      _p(_starD(51, 13, 7.6)),
      heart(83, 38, 12, filled: true),
      _c(71, 46, 3),
      _c(22, 27, 2.6),
      _dot(93, 26, 1.4),
      _dot(25, 12, 1.4),
      _dot(47, 29, 1.4),
      _c(72, 76, 2.6),
      _p('M19 45 l3.6 -3 M84 73 l4 2.6 M62 76 l-1.2 4.6 M70 5 l3.4 2.6'),
    ].join();

/// Dressed up for the night: a bow tie and a sequinned shoe.
String _dressedUp() {
  final wing = [
    _p(
      'M-5 -4.4 L-27 -13.4 C-30.6 -14.8 -33 -12.6 -33 -9.4 V9.4 '
      'C-33 12.6 -30.6 14.8 -27 13.4 L-5 4.4',
    ),
    _dot(-25, -5.6, 1.2),
    _dot(-18, 1.6, 1.2),
    _dot(-26.4, 6.6, 1.2),
    _dot(-12.4, -3.6, 1.2),
  ];
  return [
    _g('translate(50 22) rotate(-8)', [
      ...wing,
      _g('scale(-1 1)', wing),
      _r(-5, -7.4, 10, 14.8, 3),
    ]),
    // The shoe.
    _p(
      'M16 43 C22 58 40 68 56 67 C70 66 88 70 93 80 C94.6 84 91.6 86 87 86 '
      'H62 C51 86 43 78 30 69 C27.6 76 26 84 25.6 92 H21 '
      'C19.6 80 15.6 68 12.6 58 C11.4 52 12.6 46.6 16 43 Z',
    ),
    _p('M93 81.4 H62.6 C52 81.4 44 71.6 30 64.6 C24 61.8 18 60.6 13.2 60.2'),
    // Sequins.
    _dot(57.6, 73.6, 1.2),
    _dot(64.6, 76.6, 1.2),
    _dot(71.6, 73.4, 1.2),
    _dot(78.6, 77, 1.2),
    _dot(85.4, 76, 1.2),
    _dot(49.6, 71.6, 1.2),
    sparkle(86, 55, 6.5),
    sparkle(45, 52, 4.6),
  ].join();
}

/// Balloons: a star, a round one, a heart.
String _balloons() {
  final star = _starD(50, 27, 22, inner: 0.56);
  return [
    _behind(star, [_e(27, 48, 15, 18.5), heart(73, 47, 34)]),
    _p(star),
    // Knots.
    _p('M25.4 66.4 L24 70.4 H30 L28.6 66.4'),
    _p('M71.6 60.4 L70 64.4 H76 L74.4 60.4'),
    _dot(50, 40.6, 1.5),
    // Strings, tied together.
    _p(
      'M27 70.4 C28 77 40 79 50 84 M50 41.6 C52.4 55 47.6 69 50 84 '
      'M73 64.4 C72 73 60 79 50 84',
    ),
    _dot(50, 84, 1.7),
    _p('M50 84 C46 87.6 49.6 90.6 46 94.6 M50 84 C54 87.6 50.4 90.6 54 94.6'),
    // Shine.
    _p('M17.4 43.6 C18 38.6 21 35 25 33.8'),
    _p('M62.6 44 c0.2 -3.4 2 -5.6 4.8 -6.4'),
    _p('M41 24.6 L45.6 21'),
  ].join();
}

// ---- The medium pieces ----

/// A firework of rays.
String _burstRays() {
  const cx = 50.0, cy = 50.0;
  return [
    sparkle(cx, cy, 7),
    for (var i = 0; i < 12; i++)
      if (i.isEven) ...[
        _p(_ray(cx, cy, 13, 35.6, i * 30.0)),
        _dot(_at(cx, cy, 42, i * 30).$1, _at(cx, cy, 42, i * 30).$2, 2.3),
      ] else ...[
        _p(_ray(cx, cy, 20, 30, i * 30.0)),
        _dot(_at(cx, cy, 36.6, i * 30).$1, _at(cx, cy, 36.6, i * 30).$2, 1.7),
      ],
  ].join();
}

/// A firework of teardrops.
String _burstPeony() {
  const cx = 50.0, cy = 50.0;
  return [
    _c(cx, cy, 4.6),
    for (var i = 0; i < 8; i++) ...[
      _petal(cx, cy, 12.6, 39, 5, i * 45.0),
      _p(_ray(cx, cy, 30, 37, 22.5 + i * 45)),
      _dot(
        _at(cx, cy, 43, 22.5 + i * 45).$1,
        _at(cx, cy, 43, 22.5 + i * 45).$2,
        2,
      ),
    ],
  ].join();
}

/// A heart of a clock at midnight: the kiss.
String _heartClock() =>
    [
      heart(50, 50, 110),
      heart(50, 50.66, 92),
      _p('M50 52 L45.8 43 L50 35 L54.2 43 Z'),
      _dot(50, 52, 2.6),
      _dot(29, 52, 2.1),
      _dot(71, 52, 2.1),
      _dot(50, 73, 2.1),
      for (final a in [45.0, 135.0, 225.0, 315.0])
        _dot(_at(50, 52, 20, a).$1, _at(50, 52, 20, a).$2, 1.5),
    ].join();

/// A party blower, unrolled and curling.
String _blower() => _g('rotate(-24 50 50)', [
  _r(0, 55, 12, 10, 3),
  _p('M12 55.6 L51.6 52.2 M12 64.4 L54 68.6'),
  _p('M22 54.8 l1.6 10.6 M32 54 l1.6 12.4 M42 53.2 l1.6 14.2'),
  _p(
    'M54 68.6 C68 72 94 66 94 46 C94 32 84 24 72 24 C60 24 50 33 50 45 '
    'C50 55 58 62 68 62 C77 62 83 55.6 83 47 C83 40.6 78 36 72 36 '
    'C67 36 63.6 39.6 63.6 44 C63.6 47.6 66 50 69.6 50',
  ),
]);

/// A party horn with a tinsel fringe.
String _horn() => _g('translate(1 4) rotate(-32 50 50)', [
  _r(-4, 45.6, 9, 8.8, 2.6),
  _p('M5 46.8 L80 26 M5 53.2 L80 74'),
  _e(80, 50, 7, 24),
  _p('M28 40.4 A3 9.6 0 0 1 28 59.6 M54 33.2 A5 16.8 0 0 1 54 66.8'),
  _dot(41.6, 50, 2.2),
  _dot(66, 50, 2.2),
  for (final a in [-62.0, -37.0, -12.0, 12.0, 37.0, 62.0])
    () {
      final rad = a * math.pi / 180;
      final x = 80 + 7 * math.cos(rad), y = 50 + 24 * math.sin(rad);
      var nx = 24 * math.cos(rad), ny = 7 * math.sin(rad);
      final nl = math.sqrt(nx * nx + ny * ny);
      nx /= nl;
      ny /= nl;
      return _p(
        'M${_n(x + nx * 3.6)} ${_n(y + ny * 3.6)} '
        'L${_n(x + nx * 11)} ${_n(y + ny * 11)}',
      );
    }(),
]);

/// Two sparklers crossed, a heart between their handles.
String _sparklers() {
  final one = [
    for (var i = 0; i < 8; i++)
      _p(_ray(72, 24, 8, i.isEven ? 18.6 : 13.6, 10.4 + i * 45)),
    _dot(72, 24, 2.2),
    _p('M69.8 27.4 L40.7 72.3'),
    _p(_capD(40.7, 72.3, 27.4, 92.9, 2.8)),
  ];
  return [...one, _mirror(one), heart(50, 83, 15, filled: true)].join();
}

/// An hourglass, the last of the year's sand running out.
String _hourglass() => _g('rotate(8 50 50)', [
  _r(16, 6, 68, 9, 3.6),
  _r(16, 85, 68, 9, 3.6),
  _p('M26.6 15 C26.6 37 45 42 45 50 C45 58 26.6 63 26.6 85'),
  _p('M73.4 15 C73.4 37 55 42 55 50 C55 58 73.4 63 73.4 85'),
  _p('M32.4 31 C40 34 60 34 67.6 31'),
  _dot(50, 55.6, 1.8),
  _dot(50, 63.6, 1.8),
  _p('M31 85 C38 69.6 62 69.6 69 85'),
]);

/// A top hat.
String _topHat() {
  const crown =
      'M25 20 A25 6.4 0 0 1 75 20 C73 36 72.4 50 72.6 66 '
      'C61 72 39 72 27.4 66 C27.6 50 27 36 25 20 Z';
  return _g('rotate(-10 50 50)', [
    _behind(crown, [_e(50, 69, 44, 11)]),
    _e(50, 20, 25, 6.4),
    _p(
      'M25 20 C27 36 27.6 50 27.4 66 C39 72 61 72 72.6 66 '
      'C72.4 50 73 36 75 20',
    ),
    _p('M27.5 52 C39 58 61 58 72.5 52'),
    _p('M34.6 30 C35.6 37 36 42 36 46'),
  ]);
}

/// A party crown.
String _crown() {
  final balls = [
    _discD(11, 29.6, 3.5),
    _discD(50, 18, 4),
    _discD(89, 29.6, 3.5),
  ];
  return _g('rotate(-8 50 50)', [
    _behindAll(balls, [
      _p('M13.6 70 L11 31 L30 52 L50 20 L70 52 L89 31 L86.4 70'),
    ]),
    for (final b in balls) _p(b),
    _p('M13.6 70 C30 76 70 76 86.4 70 M13.6 70 V82 C30 88 70 88 86.4 82 V70'),
    _dot(30, 79.6, 2),
    _dot(50, 80.6, 2),
    _dot(70, 79.6, 2),
    heart(50, 56, 12, filled: true),
  ]);
}

/// A masquerade mask on its stick.
String _mask() {
  const mask =
      'M8 47 C8 32 25 28 38 32 C44 34 47 38 50 38 C53 38 56 34 62 32 '
      'C75 28 92 32 92 47 C92 62 77 68 64 64 C58 62 54 55 50 55 '
      'C46 55 42 62 36 64 C23 68 8 62 8 47 Z';
  const eye = 'M19.6 48.6 C24 41 35 41 39.6 48.6 C35 54 24 54 19.6 48.6 Z';
  return [
    _behind(mask, [
      _p(_pointLeafD(22, 33, 5, 13, 2.8)),
      _p(_pointLeafD(26.6, 32, 25, 3, 2.8)),
      _p(_pointLeafD(31, 33, 45, 11, 2.8)),
      _p(_capD(85, 58, 91, 93, 2.7)),
    ]),
    _p(mask),
    _p(eye),
    _mirror([_p(eye)]),
    _dot(50, 46.6, 2),
  ].join();
}

/// A coupe of champagne, bubbles and a heart rising.
String _coupe() =>
    [
      _e(50, 40, 36, 8.4),
      _p('M14 40 C14 58 34 66 50 66 C66 66 86 58 86 40'),
      _p('M50 66 V84'),
      _e(50, 89, 21, 5),
      _p('M22.6 50.6 C26 57 31.6 60.6 38 62.4'),
      _c(36, 22, 3.6),
      _c(64, 19, 3.2),
      _dot(50, 26, 2),
      heart(50, 10.4, 12, filled: true),
    ].join();

/// A string of party lights.
String _stringLights() {
  const a = [6.0, 22.0], b = [30.0, 46.0], c = [70.0, 46.0], d = [94.0, 22.0];
  return [
    _p('M6 22 C30 46 70 46 94 22'),
    for (final t in [0.13, 0.375, 0.625, 0.87])
      () {
        final at = _onCurve(a, b, c, d, t);
        final gy = at.y + 5.6 + 8;
        return [_r(at.x - 3.4, at.y, 6.8, 5.6, 1.4), _c(at.x, gy, 8)].join();
      }(),
  ].join();
}

/// The moon at midnight, in a party hat.
String _partyMoon() {
  const hat = 'M-12 0 L0 -24 L12 0 A12 3.8 0 0 1 -12 0 Z';
  const turn = 'translate(38.4 28.8) rotate(-17)';
  final pom = _discD(0, -26.8, 3.7);
  return [
    _behind(hat, transform: turn, [_p(_crescentD(48, 60, 33))]),
    _g(turn, [
      _behind(pom, [_p(hat)]),
      _p(pom),
      _p('M-7.6 -8.8 A7.6 2.4 0 0 0 7.6 -8.8'),
    ]),
    // Asleep, smiling.
    _p('M25.6 56.6 c2.6 3.2 6.8 3.2 9.4 0'),
    _p('M32.6 70 c3.4 2.8 7.8 2.8 11.2 0'),
    _p(_starD(68, 47.6, 8.6)),
    _dot(80, 31, 2),
  ].join();
}

/// Star glasses for the photo.
String _starGlasses() => _g('rotate(-10 50 50)', [
  _p(_starD(28, 50, 19.6, inner: 0.56)),
  _p(_starD(28, 50, 9.6, inner: 0.56)),
  _p(_starD(72, 50, 19.6, inner: 0.56)),
  _p(_starD(72, 50, 9.6, inner: 0.56)),
  _p('M46.6 43.9 C48.6 41.6 51.4 41.6 53.4 43.9'),
  _p('M9.4 43.9 C6 40 5 34 6.6 29 M90.6 43.9 C94 40 95 34 93.4 29'),
]);

/// The countdown: three, two, one.
String _countdown() {
  String card(double x, double y, double turn, String digit) => _g(
    'translate(${_n(x)} ${_n(y)}) rotate(${_n(turn)})',
    [_r(-13.5, -18, 27, 36, 4.6), _p(digit)],
  );
  return [
    card(
      20.5,
      26,
      -8,
      'M-5.8 -7 C-3.4 -10.8 5.8 -10.4 5.8 -5 C5.8 -1.2 2.4 0 -1.2 0 '
      'C2.8 0 6.4 1.6 6.4 5.4 C6.4 11 -4 11.2 -6.4 6.4',
    ),
    card(
      50,
      50,
      0,
      'M-5.8 -5.4 C-5.4 -11 5.8 -11 5.8 -4.6 C5.8 0 -3.4 3.4 -6.2 9.2 H6.4',
    ),
    card(79.5, 74, 8, 'M-4.6 -5 L1.2 -9.2 V9.2 M-4.2 9.2 H6.4'),
    sparkle(76, 24, 9),
    sparkle(24, 76, 7),
  ].join();
}

/// Photo props: a moustache and lips on sticks.
String _props() {
  const moustache =
      'M0 -3.4 C3.8 -8.6 12.2 -8.6 15.8 -3.6 C17.4 -1.4 20.4 -1.6 21.6 -4.8 '
      'C22.8 2.8 16.4 8.4 9.4 6.6 C5 5.2 1.8 3 0 0.6 C-1.8 3 -5 5.2 -9.4 6.6 '
      'C-16.4 8.4 -22.8 2.8 -21.6 -4.8 C-20.4 -1.6 -17.4 -1.4 -15.8 -3.6 '
      'C-12.2 -8.6 -3.8 -8.6 0 -3.4 Z';
  const lips =
      'M-19.6 0 C-13.4 -8.8 -6.4 -11 0 -6.6 C6.4 -11 13.4 -8.8 19.6 0 '
      'C12.6 12 -12.6 12 -19.6 0 Z';
  const mTurn = 'translate(28 25) rotate(-14)';
  const lTurn = 'translate(73 31) rotate(12)';
  final stickA = _capD(30.4, 30, 63.4, 92, 2.8);
  final stickB = _capD(70.6, 36, 37.4, 92, 2.8);
  return [
    _behind(moustache, transform: mTurn, [
      _p(stickA),
      _behind(lips, transform: lTurn, [
        _behind(stickA, [_p(stickB)]),
      ]),
    ]),
    _g(mTurn, [_p(moustache)]),
    _g(lTurn, [_p(lips), _p('M-13.6 0.4 C-6.4 3.4 6.4 3.4 13.6 0.4')]),
    heart(51, 51, 12, filled: true),
  ].join();
}

/// The calendar's last page, its corner lifting.
String _calendar() {
  final rings = [_capD(34, 9, 34, 22, 2.7), _capD(66, 9, 66, 22, 2.7)];
  return _g('rotate(-6 50 50)', [
    _behindAll(rings, [
      _p(
        'M20 16 H80 a6 6 0 0 1 6 6 V76 L72 90 H20 a6 6 0 0 1 -6 -6 V22 '
        'a6 6 0 0 1 6 -6 Z',
      ),
      _p('M14 34 H86'),
    ]),
    for (final ring in rings) _p(ring),
    _p('M86 76 H78 a6 6 0 0 0 -6 6 V90'),
    for (final y in [45.0, 56.0, 67.0])
      for (final x in [28.0, 42.6, 57.4, 72.0])
        if (y != 67 || x != 72) _dot(x, y, 2),
    _p(_starD(72, 66.6, 6.6)),
  ]);
}

/// The cork, flying.
String _cork() => _g('translate(55 40) rotate(24)', [
  _p('M-20 -4 C-25 -36 25 -36 20 -4 C18.4 2 -18.4 2 -20 -4 Z'),
  _p('M-13.6 0.2 L-16.4 31 C-8 36.6 8 36.6 16.4 31 L13.6 0.2'),
  _p('M-15 15 C-7 19.6 7 19.6 15 15'),
  _p('M-13 -21 c2 -4.4 5.6 -7 10.4 -8'),
  _p('M-9 43 V51 M0 45 V58 M9 43 V51'),
]);

// ---- The small pieces ----

String _miniBurst() =>
    [
      for (var i = 0; i < 8; i++)
        _p(_ray(50, 50, i.isEven ? 12 : 20, i.isEven ? 43 : 33, i * 45.0)),
    ].join();

String _miniHat() {
  const cone = 'M18 82 L50 22 L82 82 C66 92 34 92 18 82 Z';
  return _g('rotate(12 50 50)', [
    _behind(_discD(50, 15, 8), [_p(cone)]),
    _p('M30.6 60 C40 66 60 66 69.4 60'),
    _c(50, 15, 8),
  ]);
}

String _miniFlute() => _g('rotate(12 50 50)', [
  _p('M31 8 H69 C69 38 61 55 50 59 C39 55 31 38 31 8 Z'),
  _p('M50 59 V90 M32 90 H68'),
  _dot(50, 35, 3.8),
  _dot(57, 21, 3),
]);

String _miniClock() =>
    [
      _c(50, 50, 40),
      _p('M50 50 V24'),
      _dot(50, 50, 5),
      _dot(77, 50, 3.4),
      _dot(50, 77, 3.4),
      _dot(23, 50, 3.4),
    ].join();

String _miniCork() => _g('rotate(-14 50 50)', [
  _p('M24 42 C18 6 82 6 76 42 C74 50 26 50 24 42 Z'),
  _p('M34 48 L30 90 H70 L66 48'),
]);

String _miniBottle() => _g('rotate(10 50 50)', [
  _p(
    'M42 6 H58 V30 C58 42 72 42 72 56 V88 C72 92 69 94 66 94 H34 '
    'C31 94 28 92 28 88 V56 C28 42 42 42 42 30 Z',
  ),
  _p('M42 19 H58 M28 62 H72'),
  _dot(50, 78, 4.4),
]);

String _miniBowTie() {
  final wing = _p('M40 43 L14 27 C9 24 5 27 5 33 V67 C5 73 9 76 14 73 L40 57');
  return _g('rotate(-12 50 50)', [
    wing,
    _mirror([wing]),
    _r(40, 35, 20, 30, 7),
  ]);
}

final List<Motif> newYearV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile.
  Motif('ny_clock', MotifTier.large, _clock()),
  Motif('ny_fireworks', MotifTier.large, _fireworks()),
  Motif('ny_champagne_pop', MotifTier.large, _champagnePop()),
  Motif('ny_toast', MotifTier.large, _toast()),
  Motif('ny_skyline', MotifTier.large, _skyline()),
  Motif('ny_disco_ball', MotifTier.large, _discoBall()),
  Motif('ny_ice_bucket', MotifTier.large, _iceBucket()),
  Motif('ny_party_hats', MotifTier.large, _partyHats()),
  Motif('ny_rockets', MotifTier.large, _rockets()),
  Motif('ny_popper', MotifTier.large, _popper()),
  Motif('ny_dressed_up', MotifTier.large, _dressedUp()),
  Motif('ny_balloons', MotifTier.large, _balloons()),
  // Medium.
  Motif('ny_burst_rays', MotifTier.medium, _burstRays()),
  Motif('ny_burst_peony', MotifTier.medium, _burstPeony()),
  Motif('ny_heart_clock', MotifTier.medium, _heartClock()),
  Motif('ny_blower', MotifTier.medium, _blower()),
  Motif('ny_horn', MotifTier.medium, _horn()),
  Motif('ny_sparklers', MotifTier.medium, _sparklers()),
  Motif('ny_hourglass', MotifTier.medium, _hourglass()),
  Motif('ny_top_hat', MotifTier.medium, _topHat()),
  Motif('ny_crown', MotifTier.medium, _crown()),
  Motif('ny_mask', MotifTier.medium, _mask()),
  Motif('ny_coupe', MotifTier.medium, _coupe()),
  Motif('ny_string_lights', MotifTier.medium, _stringLights()),
  Motif('ny_party_moon', MotifTier.medium, _partyMoon()),
  Motif('ny_star_glasses', MotifTier.medium, _starGlasses()),
  Motif('ny_countdown', MotifTier.medium, _countdown()),
  Motif('ny_props', MotifTier.medium, _props()),
  Motif('ny_calendar', MotifTier.medium, _calendar()),
  Motif('ny_cork', MotifTier.medium, _cork()),
  // Small.
  Motif('ny_mini_burst', MotifTier.small, _miniBurst()),
  Motif('ny_mini_hat', MotifTier.small, _miniHat()),
  Motif('ny_mini_flute', MotifTier.small, _miniFlute()),
  Motif('ny_mini_clock', MotifTier.small, _miniClock()),
  Motif('ny_mini_cork', MotifTier.small, _miniCork()),
  Motif('ny_mini_bottle', MotifTier.small, _miniBottle()),
  Motif('ny_mini_bow_tie', MotifTier.small, _miniBowTie()),
  // In the narrow gaps: stars, the moon, little hearts.
  Motif('ny_f_star', MotifTier.filler, _p(_starD(50, 52, 42, inner: 0.5))),
  Motif('ny_f_moon', MotifTier.filler, _p(_crescentD(44, 54, 38))),
  Motif('ny_f_heart', MotifTier.filler, heart(50, 50, 104)),
];
