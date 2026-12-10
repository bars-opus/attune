// Valentine's Day, second version (owner 2026-12-10): the day's own
// drawings, so the pattern says Valentine's at a glance. Twelve heroes (a
// teddy holding a heart, the heart-shaped box of chocolates, a bouquet of
// roses, two hearts on one arrow, a love letter, a heart cake, heart
// balloons carrying a present, dinner for two by candlelight, two coffees
// with a heart in the foam, a love lock and its key, a mailbox of love
// letters, a love potion) and round them the smaller things of the day.
//
// Same rules as motifs.dart: a 100 x 100 box centred on (50, 50), strokes
// only, one line weight (the renderer sets it), three-quarter views with a
// little depth. The detail in each tier is spaced for the size that tier
// is drawn at (heroes fine, mediums bolder, smalls and fillers plain).
// No text anywhere.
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
    rx == 0
        ? 'M${_n(x)} ${_n(y)} H${_n(x + w)} V${_n(y + h)} H${_n(x)} Z'
        : 'M${_n(x + rx)} ${_n(y)} H${_n(x + w - rx)} '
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
  final id = 'v${_clipIds++}';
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
  final id = 'v${_clipIds++}';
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

/// A point in a frame centred on a middle: a unit across, [k] times that
/// down, turned.
typedef _Pt = String Function(double x, double y);

_Pt _frame(double cx, double cy, double u, {double k = 1, double turn = 0}) {
  final a = turn * math.pi / 180;
  final ca = math.cos(a), sa = math.sin(a);
  return (double x, double y) {
    final px = x * u, py = y * u * k;
    return '${_n(cx + px * ca - py * sa)} ${_n(cy + px * sa + py * ca)}';
  };
}

/// A plump heart's path data, centred on ([cx], [cy]), [s] across, [k]
/// times as tall as it is by nature (under 1: seen from above), turned
/// [turn] degrees.
String _heartD(
  double cx,
  double cy,
  double s, {
  double k = 1,
  double turn = 0,
}) {
  final q = _frame(cx, cy, s / 2, k: k, turn: turn);
  return 'M${q(0, 0.9)} C${q(-0.46, 0.5)} ${q(-1, 0.14)} ${q(-1, -0.36)} '
      'C${q(-1, -0.72)} ${q(-0.74, -0.92)} ${q(-0.48, -0.92)} '
      'C${q(-0.24, -0.92)} ${q(-0.08, -0.78)} ${q(0, -0.56)} '
      'C${q(0.08, -0.78)} ${q(0.24, -0.92)} ${q(0.48, -0.92)} '
      'C${q(0.74, -0.92)} ${q(1, -0.72)} ${q(1, -0.36)} '
      'C${q(1, 0.14)} ${q(0.46, 0.5)} ${q(0, 0.9)} Z';
}

String _h(double cx, double cy, double s, {double k = 1, double turn = 0}) =>
    _p(_heartD(cx, cy, s, k: k, turn: turn));

/// The light on a heart's left cheek.
String _shine(double cx, double cy, double s, {double k = 1, double turn = 0}) {
  final q = _frame(cx, cy, s / 2, k: k, turn: turn);
  return _p(
    'M${q(-0.72, -0.3)} C${q(-0.72, -0.54)} ${q(-0.6, -0.66)} ${q(-0.44, -0.66)}',
  );
}

/// The side of a heart-shaped slab [d] deep, under its top
/// (`_heartD(cx, cy, s, k: k)`).
String _heartSideD(double cx, double cy, double s, double d, {double k = 1}) {
  final q = _frame(cx, cy, s / 2, k: k);
  final b = _frame(cx, cy + d, s / 2, k: k);
  return 'M${q(-1, -0.36)} L${b(-1, -0.36)} '
      'C${b(-1, 0.14)} ${b(-0.46, 0.5)} ${b(0, 0.9)} '
      'C${b(0.46, 0.5)} ${b(1, 0.14)} ${b(1, -0.36)} L${q(1, -0.36)}';
}

/// [n] even bumps along an ellipse's arc from angle [a0] to [a1] (degrees,
/// clockwise from the right), each [depth] proud of it. A whole turn, and
/// [close], makes a fluffy closed outline.
String _scallops(
  double cx,
  double cy,
  double rx,
  double ry,
  double a0,
  double a1,
  int n,
  double depth, {
  bool move = true,
  bool close = false,
}) {
  const steps = 720;
  final r0 = a0 * math.pi / 180, r1 = a1 * math.pi / 180;
  double ax(double a) => cx + rx * math.cos(a);
  double ay(double a) => cy + ry * math.sin(a);
  double at(double i) => r0 + (r1 - r0) * i / steps;
  // Points evenly spaced along the arc (not by angle), so the bumps are
  // the same size on its flat and its tight parts.
  final lengths = <double>[0];
  for (var i = 1; i <= steps; i++) {
    final dx = ax(at(i.toDouble())) - ax(at(i - 1.0));
    final dy = ay(at(i.toDouble())) - ay(at(i - 1.0));
    lengths.add(lengths.last + math.sqrt(dx * dx + dy * dy));
  }
  double angleAt(double length) {
    var i = 1;
    while (i < steps && lengths[i] < length) {
      i++;
    }
    final t = (length - lengths[i - 1]) / (lengths[i] - lengths[i - 1]);
    return at(i - 1 + t);
  }

  final total = lengths.last;
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final a = angleAt(total * i / n);
    if (i == 0) {
      out.write('${move ? 'M' : 'L'}${_n(ax(a))} ${_n(ay(a))}');
      continue;
    }
    final b = angleAt(total * (i - 1) / n);
    final m = angleAt(total * (i - 0.5) / n);
    // The outward normal at the bump's middle.
    var nx = ry * math.cos(m);
    var ny = rx * math.sin(m);
    final nl = math.sqrt(nx * nx + ny * ny);
    nx /= nl;
    ny /= nl;
    final peakX = ax(m) + nx * depth;
    final peakY = ay(m) + ny * depth;
    out.write(
      ' Q${_n(2 * peakX - (ax(b) + ax(a)) / 2)} '
      '${_n(2 * peakY - (ay(b) + ay(a)) / 2)} ${_n(ax(a))} ${_n(ay(a))}',
    );
  }
  return close ? '$out Z' : '$out';
}

/// A fluffy closed outline: [n] bumps round a circle.
String _cloudD(double cx, double cy, double r, int n, double depth) =>
    _scallops(cx, cy, r, r, 0, 360, n, depth, close: true);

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

/// A paddle leaf from its stalk end (x1, y1) to its tip (x2, y2).
String _leafD(double x1, double y1, double x2, double y2, double w) {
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
    'M${_n(x1 + dx * 0.16)} ${_n(y1 + dy * 0.16)} '
    'L${_n(x1 + dx * 0.76)} ${_n(y1 + dy * 0.76)}',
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

/// A box in three-quarter view: its front (x, y, w, h), and its top and
/// side going back by (dx, -dy). Its drawing, and its solid shape.
({String svg, String hull}) _box(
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
);

/// A rose seen from above: three petals folding in, [start] degrees round.
String _roseTop(double cx, double cy, double r, double start) {
  String pt(double rr, double deg) {
    final a = (start + deg) * math.pi / 180;
    return '${_n(cx + r * rr * math.cos(a))} ${_n(cy + r * rr * math.sin(a))}';
  }

  return [
    _c(cx, cy, r),
    for (var i = 0; i < 3; i++)
      _p(
        'M${pt(1, i * 120.0)} C${pt(0.76, i * 120.0 + 50)} '
        '${pt(0.6, i * 120.0 + 104)} ${pt(0.34, i * 120.0 + 156)}',
      ),
  ].join();
}

/// The outline of a band along cubic curves (each of [segs] four points),
/// [half] its half-width at each part of the way (0 to 1).
String _bandD(List<List<List<double>>> segs, double Function(double t) half) {
  const steps = 16;
  final left = <String>[];
  final right = <String>[];
  final total = segs.length * steps;
  for (var s = 0; s < segs.length; s++) {
    final c = segs[s];
    for (var i = s == 0 ? 0 : 1; i <= steps; i++) {
      final t = i / steps;
      final u = 1 - t;
      double f(int k) =>
          u * u * u * c[0][k] +
          3 * u * u * t * c[1][k] +
          3 * u * t * t * c[2][k] +
          t * t * t * c[3][k];
      double df(int k) =>
          3 * u * u * (c[1][k] - c[0][k]) +
          6 * u * t * (c[2][k] - c[1][k]) +
          3 * t * t * (c[3][k] - c[2][k]);
      final len = math.sqrt(df(0) * df(0) + df(1) * df(1));
      final w = half((s * steps + i) / total);
      final nx = -df(1) / len * w, ny = df(0) / len * w;
      left.add('${_n(f(0) + nx)} ${_n(f(1) + ny)}');
      right.add('${_n(f(0) - nx)} ${_n(f(1) - ny)}');
    }
  }
  return 'M${left.join(' L')} L${right.reversed.join(' L')} Z';
}

/// An arrow from its tail (x1, y1) to the tip of its heart-shaped head
/// (x2, y2): the shaft, the head, the feathers.
({String shaft, String head, String feathers}) _arrow(
  double x1,
  double y1,
  double x2,
  double y2, {
  double head = 12,
  double feather = 6,
  int feathers = 3,
  double step = 4.6,
}) {
  final len = math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
  final dx = (x2 - x1) / len, dy = (y2 - y1) / len;
  final nx = -dy, ny = dx;
  final u = head / 2;
  final hx = x2 - dx * 0.9 * u, hy = y2 - dy * 0.9 * u;
  final turn = math.atan2(-dx, dy) * 180 / math.pi;
  final ex = hx - dx * 0.56 * u, ey = hy - dy * 0.56 * u;
  final f = StringBuffer();
  for (var i = 0; i < feathers; i++) {
    final s = feather + i * step;
    final px = x1 + dx * s, py = y1 + dy * s;
    final bx = px - dx * feather, by = py - dy * feather;
    f.write(
      'M${_n(bx + nx * feather * 0.72)} ${_n(by + ny * feather * 0.72)} '
      'L${_n(px)} ${_n(py)} '
      'L${_n(bx - nx * feather * 0.72)} ${_n(by - ny * feather * 0.72)} ',
    );
  }
  return (
    shaft: _p('M${_n(x1)} ${_n(y1)} L${_n(ex)} ${_n(ey)}'),
    head: _h(hx, hy, head, turn: turn),
    feathers: _p('$f'.trim()),
  );
}

// ---- The heroes ----

/// A teddy bear, sitting, hugging a heart.
String _teddy() {
  final head = _ellD(50, 30, 20, 17.5);
  final hug = _heartD(50, 67, 32);
  final arm = [
    _capD(33.5, 50.5, 28.5, 59.5, 4.7),
    _capD(28.5, 59.5, 38, 67, 4.7),
  ];
  final armR = [
    _capD(66.5, 50.5, 71.5, 59.5, 4.7),
    _capD(71.5, 59.5, 62, 67, 4.7),
  ];
  final footL = _discD(31, 86, 8.4);
  final footR = _discD(69, 86, 8.4);
  return [
    // The ears.
    _behind(head, [
      _c(33, 16.5, 7),
      _c(67, 16.5, 7),
      _c(33.8, 17.4, 3),
      _c(66.2, 17.4, 3),
    ]),
    // The head.
    _p(head),
    _dot(40.5, 28, 1.9),
    _dot(59.5, 28, 1.9),
    _e(50, 37, 8.6, 6.6),
    _e(50, 34.2, 2.8, 2, filled: true),
    _p(
      'M50 36.2 V38.6 M46.2 38.8 C47.2 41.2 49.6 40.8 50 38.6 '
      'C50.4 40.8 52.8 41.2 53.8 38.8',
    ),
    // The body.
    _behindAll(
      [head, hug, ...arm, ...armR, footL, footR],
      [_e(50, 66.5, 24.5, 22.5)],
    ),
    // The heart, and the arms round it.
    _behindAll([...arm, ...armR], [_p(hug), _shine(50, 67, 32)]),
    _union(arm),
    _union(armR),
    // The feet.
    _p(footL),
    _p(footR),
    for (final x in [31.0, 69.0]) ...[
      _e(x, 87.8, 3.8, 3.2),
      _dot(x - 4.6, 82.2, 1.05),
      _dot(x, 80.6, 1.05),
      _dot(x + 4.6, 82.2, 1.05),
    ],
    _h(13, 33, 9, turn: -15),
    _h(88, 29, 8, turn: 14),
  ].join();
}

/// A heart-shaped box of chocolates, its lid (and bow) off behind it.
String _chocolateBox() {
  const cx = 42.0, cy = 61.0, w = 66.0, k = 0.86, d = 6.0;
  final top = _heartD(cx, cy, w, k: k);
  final under = _heartD(cx, cy + d, w, k: k);
  final lid = _heartD(67, 31, 46);
  final bow = _bow(67, 29, 22, tails: false);
  return [
    // The lid.
    _behindAll(
      [top, under],
      [
        _g('rotate(16 67 31)', [
          _p(lid),
          _behindAll(bow.fronts, [
            _within(lid, [_p('M64.6 4 V58 M69.4 4 V58')]),
          ]),
          bow.svg,
        ]),
      ],
    ),
    // The tray.
    _p(top),
    _p(_heartSideD(cx, cy, w, d, k: k)),
    _p(_heartD(cx, cy, w - 9, k: k)),
    // The chocolates.
    _c(27, 53, 6.3),
    _p('M24.2 53.6 c0.4 -3.4 5.4 -3.4 5.6 0 c0 2.4 -3 2.6 -3.2 0.6'),
    _r(51.5, 47.5, 11, 11, 2.6),
    _p('M54.6 55.4 L59.4 50.6'),
    _h(42, 60.4, 9.6),
    _c(32.5, 68, 5),
    _dot(32.5, 68, 1.3),
    _c(51.5, 68, 5),
    _p('M48.7 68.4 q1.4 -2.2 2.8 0 t2.8 0'),
    _c(42, 75.4, 3.5),
    _h(16, 24, 10, turn: -12),
    sparkle(30, 13, 4.4),
  ].join();
}

/// A bouquet of roses in paper, tied with a bow.
String _bouquet() {
  const wrap = 'M12 46 L50 62 L88 46 L58 76 H42 Z';
  final a = _discD(36, 26, 10.5);
  final b = _discD(62, 25, 10.5);
  final c = _discD(49, 41, 11);
  final d = _discD(24, 38, 9);
  final e = _discD(76, 37, 9);
  final bow = _bow(50, 78, 24);
  return [
    // Leaves behind the roses, and two hearts on their picks.
    _behindAll(
      [a, b, c, d, e, wrap],
      [
        _p(_leafD(19, 34, 5, 23, 4)),
        _vein(19, 34, 5, 23),
        _p(_leafD(81, 33, 95, 22, 4)),
        _vein(81, 33, 95, 22),
        _p(_leafD(49, 19, 48.4, 3.6, 3.8)),
        _vein(49, 19, 48.4, 3.6),
        _p('M27.6 17.6 L24.4 11.6 M72 15.4 L75.2 10'),
      ],
    ),
    _h(22.4, 7.6, 9, turn: -16),
    _h(77, 6.2, 9, turn: 16),
    // The roses, the front one first.
    _behind(wrap, [
      _roseTop(49, 41, 11, 200),
      _behind(c, [
        _roseTop(36, 26, 10.5, 60),
        _roseTop(62, 25, 10.5, 150),
        _behindAll([a, b], [_roseTop(24, 38, 9, 280), _roseTop(76, 37, 9, 20)]),
      ]),
    ]),
    // The paper.
    _behindAll(bow.fronts, [
      _p(wrap),
      _p('M50 62 L51.6 71'),
      _p('M46.6 80 L42 93 M50 80 V94 M53.4 80 L58 93'),
    ]),
    _dot(30, 56.6, 1.1),
    _dot(39, 64, 1.1),
    _dot(70, 56.6, 1.1),
    _dot(62, 64, 1.1),
    bow.svg,
  ].join();
}

/// Two hearts on one arrow.
String _arrowHearts() {
  final front = _heartD(38, 58, 46, turn: -12);
  final back = _heartD(61, 44, 38, turn: 14);
  final arrow = _arrow(95, 17, 4, 82);
  return [
    _behind(front, [_p(back)]),
    _p(front),
    _shine(38, 58, 46, turn: -12),
    _behindAll([front, back], [arrow.shaft]),
    arrow.head,
    arrow.feathers,
    _h(19, 22, 10, turn: -14),
    sparkle(33, 13, 4.2),
    _h(80, 78, 9, turn: 12),
    sparkle(66, 88, 4),
  ].join();
}

/// A love letter: the envelope open, hearts flying out of it.
String _loveLetter() {
  final letter = _rectD(23, 22, 54, 60, 3);
  const pocket = 'M14 54 L50 75 L86 54 V92 H14 Z';
  final seal = _discD(50, 75, 8.6);
  return [
    // The flap, open behind the letter.
    _behind(letter, [_p('M14 54 L50 29 L86 54')]),
    // The letter.
    _behind(pocket, [
      _p(letter),
      _h(50, 39, 14),
      _p('M36 51.6 H64 M41 57.4 H59'),
    ]),
    // The envelope.
    _p('M14 54 V88 A4 4 0 0 0 18 92 H82 A4 4 0 0 0 86 88 V54'),
    _behind(seal, [
      _p('M14 54 L50 75 L86 54'),
      _p('M15.2 90.8 L42.3 70.5 M84.8 90.8 L57.7 70.5'),
    ]),
    _p(_cloudD(50, 75, 7.6, 9, 1)),
    _h(50, 75.3, 7.6),
    // Out of it.
    _h(50, 10.6, 12),
    _h(29, 13, 9, turn: -18),
    _h(72, 14, 9, turn: 16),
    sparkle(10.5, 36, 4.4),
    sparkle(90, 40, 3.6),
  ].join();
}

/// A heart-shaped cake on its stand, the icing running down its side.
String _cake() {
  const cx = 50.0, cy = 36.0, w = 72.0, k = 0.7, d = 19.0;
  final u = w / 2;
  final top = _heartD(cx, cy, w, k: k);
  final under = _heartD(cx, cy + d, w, k: k);
  final slab = _rectD(cx - u, cy - 0.36 * u * k, w, d, 0);
  // A point along the lower half of the top's edge (0 left, 1 right).
  List<double> edge(double s) {
    final right = s > 0.5;
    final t = right ? 2 * s - 1 : 2 * s;
    final pts =
        right
            ? [
              [0.0, 0.9],
              [0.46, 0.5],
              [1.0, 0.14],
              [1.0, -0.36],
            ]
            : [
              [-1.0, -0.36],
              [-1.0, 0.14],
              [-0.46, 0.5],
              [0.0, 0.9],
            ];
    final v = 1 - t;
    double f(int i) =>
        v * v * v * pts[0][i] +
        3 * v * v * t * pts[1][i] +
        3 * v * t * t * pts[2][i] +
        t * t * t * pts[3][i];
    return [cx + f(0) * u, cy + f(1) * u * k];
  }

  // The icing: a run down the side at each of [runs], arches between.
  const runs = [6.0, 10.0, 5.0, 11.0, 5.0, 10.0, 6.0];
  const base = 4.6;
  final n = runs.length;
  final icing = StringBuffer();
  final start = edge(0);
  icing.write('M${_n(start[0])} ${_n(start[1])}');
  var from = 0.0;
  for (var j = 0; j < n; j++) {
    final mid = 0.07 + 0.86 * (j + 0.5) / n;
    final a = edge(mid - 0.26 / n);
    final b = edge(mid + 0.26 / n);
    final over = edge((from + mid - 0.26 / n) / 2);
    icing.write(
      ' Q${_n(over[0])} ${_n(over[1] + base - (j == 0 ? 0 : 2.2))} '
      '${_n(a[0])} ${_n(a[1] + base)} '
      'C${_n(a[0])} ${_n(a[1] + base + runs[j])} '
      '${_n(b[0])} ${_n(b[1] + base + runs[j])} '
      '${_n(b[0])} ${_n(b[1] + base)}',
    );
    from = mid + 0.26 / n;
  }
  final end = edge(1);
  final over = edge((from + 1) / 2);
  icing.write(
    ' Q${_n(over[0])} ${_n(over[1] + base)} ${_n(end[0])} ${_n(end[1])}',
  );
  return [
    // The stand.
    _behindAll(
      [top, under, slab],
      [_e(50, 65, 45, 16.5), _p('M5 65 V69.6 A45 16.5 0 0 0 95 69.6 V65')],
    ),
    _p('M45 86 C45 89 43 91.8 37 93.6 H63 C57 91.8 55 89 55 86'),
    // The cake.
    _p(top),
    _p(_heartSideD(cx, cy, w, d, k: k)),
    _p('$icing'),
    // On top: piping, and a heart.
    _p(_heartD(cx, cy + 0.4, w - 22, k: k)),
    _h(cx, cy + 1, 15, k: 0.76),
  ].join();
}

/// Three heart balloons carrying a present.
String _balloons() {
  final front = _heartD(50, 25, 34);
  final left = _heartD(25, 35, 28, turn: -20);
  final right = _heartD(76, 34, 28, turn: 20);
  String knot(double cx, double cy, double s, double turn) {
    final q = _frame(cx, cy, s / 2, turn: turn);
    return _p('M${q(0, 0.9)} L${q(-0.15, 1.1)} L${q(0.15, 1.1)} Z');
  }

  final box = _box(36.5, 77, 26, 16.5, 6.5, 4.2);
  final bow = _giftBow(52.8, 74.6, 20);
  return [
    // The strings.
    _behindAll(
      [...bow.fronts, front, left, right],
      [
        _p('M50 44 C48.6 54 53.6 63 52.8 74.6'),
        _p('M29.7 49.5 C33 60 51 63 52.8 74.6'),
        _p('M71.5 48.4 C68 59 55 63 52.8 74.6'),
      ],
    ),
    // The balloons.
    _behind(front, [
      _p(left),
      _shine(25, 35, 28, turn: -20),
      _p(right),
      _shine(76, 34, 28, turn: 20),
    ]),
    knot(25, 35, 28, -20),
    knot(76, 34, 28, 20),
    _p(front),
    _shine(50, 25, 34),
    knot(50, 25, 34, 0),
    // The present.
    _behindAll(bow.fronts, [
      box.svg,
      _p('M46.8 77 V93.5 M52.2 77 V93.5'),
      _p('M46.8 77 l6.5 -4.2 M52.2 77 l6.5 -4.2'),
    ]),
    bow.svg,
    sparkle(10.5, 12, 4.4),
    sparkle(90.5, 12, 3.6),
    _h(16, 70, 9, turn: -12),
    _h(85, 72, 8, turn: 12),
  ].join();
}

/// Dinner for two by candlelight.
String _dinner() {
  final candle = _rectD(46.6, 29, 6.8, 20, 1.6);
  const cup = 'M44.6 49 H55.4 L53.6 52.6 H46.4 Z';
  const flame =
      'M50 26.4 C45.6 23.4 47.2 18 50 14 C52.8 18 54.4 23.4 50 26.4 Z';
  final glass = [
    _e(27, 53, 5.6, 1.9),
    _p('M27 51.1 V43'),
    _p('M19.6 27 C19.6 38 22.6 43 27 43 C31.4 43 34.4 38 34.4 27'),
    _e(27, 27, 7.4, 2.2),
    _p('M20.5 33.6 C24 35.8 30 35.8 33.5 33.6'),
  ];
  return [
    // The table, under its cloth.
    _behindAll(
      [candle, cup, _capD(27, 44, 27, 50, 1), _capD(73, 44, 73, 50, 1)],
      [_e(50, 58, 38, 11)],
    ),
    _p(
      'M12 58 V80.8 '
      '${_scallops(50, 76, 40.4, 14, 160, 20, 9, 2, move: false)} V58',
    ),
    _p('M29 68.6 V84 M71 68.6 V84'),
    _h(50, 80, 9.6),
    // The candle.
    _e(50, 56, 6.6, 2.2),
    _p('M48.2 53.9 V52.6 M51.8 53.9 V52.6'),
    _p(cup),
    _p(candle),
    _p('M48.8 30.6 v4.6'),
    _p('M50 29 V26.4'),
    _p(flame),
    _p(
      'M42.4 20.4 l-3.2 -1.2 M57.6 20.4 l3.2 -1.2 M44 14 l-2.2 -2.4 M56 14 l2.2 -2.4',
    ),
    // Two glasses, two plates.
    ...glass,
    _mirror(glass),
    _e(35, 62.6, 9.5, 3),
    _e(65, 62.6, 9.5, 3),
    _h(29, 12, 9, turn: -14),
    _h(72, 10, 8, turn: 12),
  ].join();
}

/// Two coffees, a heart drawn in the foam of each.
String _coffeeTwo() {
  // A cup with its top's middle at (cx, ty), its handle to [side].
  ({String svg, String hull, String saucer}) cup(
    double cx,
    double ty,
    double side,
  ) {
    String x(double v) => _n(cx + v * side);
    String y(double v) => _n(ty + v);
    final hull =
        'M${_n(cx - 18)} ${y(0)} A18 9.5 0 0 1 ${_n(cx + 18)} ${y(0)} '
        'C${_n(cx + 18)} ${y(13)} ${_n(cx + 13)} ${y(22)} ${_n(cx + 5)} ${y(24)} '
        'H${_n(cx - 5)} C${_n(cx - 13)} ${y(22)} ${_n(cx - 18)} ${y(13)} '
        '${_n(cx - 18)} ${y(0)} Z';
    return (
      svg:
          [
            _behind(hull, [
              _p(
                'M${x(17)} ${y(4.6)} C${x(27)} ${y(2.6)} ${x(29)} ${y(15.6)} '
                '${x(13)} ${y(17)}',
              ),
              _p(
                'M${x(17)} ${y(9)} C${x(22)} ${y(8.2)} ${x(22.6)} ${y(13.4)} '
                '${x(15)} ${y(13.6)}',
              ),
            ]),
            _e(cx, ty, 18, 9.5),
            _p(
              'M${_n(cx - 18)} ${y(0)} C${_n(cx - 18)} ${y(13)} ${_n(cx - 13)} ${y(22)} '
              '${_n(cx - 5)} ${y(24)} H${_n(cx + 5)} '
              'C${_n(cx + 13)} ${y(22)} ${_n(cx + 18)} ${y(13)} ${_n(cx + 18)} ${y(0)}',
            ),
            _h(cx, ty + 0.4, 17, k: 0.6),
            _p(
              'M${x(-12.8)} ${y(11)} C${x(-12)} ${y(15)} ${x(-10)} ${y(18.4)} '
              '${x(-7.4)} ${y(20.4)}',
            ),
          ].join(),
      hull: hull,
      saucer: _ellD(cx, ty + 25, 25, 8.5),
    );
  }

  final near = cup(30, 50, -1);
  final far = cup(69, 36, 1);
  return [
    // The far cup.
    _behindAll(
      [near.hull, near.saucer],
      [
        _behind(far.hull, [_p(far.saucer)]),
        far.svg,
      ],
    ),
    // The near cup.
    _behind(near.hull, [_p(near.saucer)]),
    near.svg,
    // Steam, and a heart in it.
    _p('M26.6 36.4 c-3 -3.4 3 -5.6 0 -9 M34 36.4 c-3 -3.4 3 -5.6 0 -9'),
    _p('M66 22.6 c-3 -3.4 3 -5.6 0 -9 M73.4 22.6 c-3 -3.4 3 -5.6 0 -9'),
    _h(47.6, 16.6, 13),
    sparkle(12, 22, 4.4),
    // Sugar hearts.
    _h(74, 83, 12, turn: 12),
    _h(88.6, 76, 7, turn: -10),
  ].join();
}

/// A love lock (a heart-shaped padlock), and its key.
String _loveLock() {
  const cx = 43.0, cy = 63.0, w = 60.0, k = 0.94, d = 5.0;
  final top = _heartD(cx, cy, w, k: k);
  final hole = _discD(43, 60, 4.2);
  const slot = 'M40.6 62 L39 72.6 H47 L45.4 62 Z';
  final keyHeart = _heartD(81, 20, 20);
  final keyShaft = _rectD(78.8, 24, 4.4, 58, 2.2);
  const keyBits = 'M80 64 H72.6 V69.4 H80 Z M80 73.4 H74.2 V78.8 H80 Z';
  return [
    // The shackle.
    _behind(top, [
      _p('M25.8 44 V25 C25.8 3.6 60.2 3.6 60.2 25 V44'),
      _p('M32.2 44 V25 C32.2 12 53.8 12 53.8 25 V44'),
    ]),
    // The lock.
    _p(top),
    _p(_heartSideD(cx, cy, w, d, k: k)),
    _shine(cx, cy, w, k: k),
    _union([hole, slot]),
    // The key.
    _g('rotate(-10 81 50)', [
      _union([keyHeart, keyShaft]),
      _behind(keyShaft, [_p(keyBits)]),
      _c(81, 18.6, 2.6),
    ]),
    _h(11, 22, 10, turn: -14),
    sparkle(9, 82, 4.2),
  ].join();
}

/// A mailbox, its door down, a love letter coming out, its flag (a heart) up.
String _mailbox() {
  const front = 'M18 62 V42 A12 12 0 0 1 42 42 V62 Z';
  const hull =
      'M18 62 V42 A12 12 0 0 1 28.45 30.1 L74.45 24.1 A12 12 0 0 1 88 36 '
      'V56 L42 62 Z';
  const turn = 'rotate(-12 25 52)';
  final letter = _rectD(13, 44, 24, 16, 1.6);
  final flag = _heartD(58, 12.6, 15);
  return [
    // The post.
    _behind(hull, [_p('M53 56 V93 H62 V56 M62 93 L66 92.4 V56')]),
    _p('M36 93 H48 M71 92.6 H89'),
    _p(
      'M40 93 l-1.8 -4.2 M43 93 l1.2 -4.8 M77 92.6 l-1.6 -4.2 M80.2 92.6 l1.4 -4.6',
    ),
    // The box.
    _behind(letter, transform: turn, [
      _p(front),
      _p(
        'M18 62 C12 64 7 69 8 73.6 C9.4 78.6 22 78 32 74 C38 71.4 42 67 42 62',
      ),
    ]),
    _p('M28.45 30.1 L74.45 24.1 A12 12 0 0 1 88 36 V56 L42 62'),
    _h(73, 42, 12),
    // The flag.
    _behind(flag, [_p('M58 47 V12')]),
    _p(flag),
    _dot(58, 47, 1.7),
    // The letter.
    _g(turn, [_p(letter), _p('M13.6 45 L25 53.4 L36.4 45')]),
    // Out of it.
    _h(10, 30, 9, turn: -15),
    _h(21, 16, 8, turn: 10),
    _h(37, 9.6, 7, turn: -8),
    sparkle(88, 12, 4),
  ].join();
}

/// A love potion: a heart-shaped bottle, a bow at its neck.
String _potion() {
  final body = _heartD(50, 64, 56);
  final neck = _rectD(44.6, 28, 10.8, 24, 0);
  final lip = _rectD(42, 25.4, 16, 5.2, 2.4);
  final bow = _bow(50, 37, 20);
  return [
    _behindAll(
      [lip, ...bow.fronts],
      [
        _union([body, neck]),
      ],
    ),
    _p(lip),
    bow.svg,
    _shine(50, 64, 56),
    // What's in it.
    _within(body, [_p('M20 61 q5 -3 10 0 t10 0 t10 0 t10 0 t10 0 t10 0')]),
    _h(49.6, 71, 11),
    _c(36, 70.6, 3),
    _c(62, 68.6, 2.2),
    _c(44.6, 80.6, 2.2),
    // Rising from it.
    _h(50, 15, 11),
    _h(62.6, 8.4, 7, turn: 14),
    _h(38.6, 7.6, 6, turn: -14),
    sparkle(13, 42, 4.6),
    sparkle(88, 46, 3.8),
  ].join();
}

// ---- The medium pieces ----

/// A single rose.
String _rose() => _g('rotate(18 50 50)', [
  // The stem and its leaves.
  _p('M50 48 C49 62 52 76 50 93'),
  _p(_leafD(50.4, 68, 25, 57, 5)),
  _vein(50.4, 68, 25, 57),
  _p(_leafD(50.8, 78, 77, 65, 5)),
  _vein(50.8, 78, 77, 65),
  // The bloom: two petals round the bud.
  _p('M50 46 C38 46 29 38 29 26 C29 21 27 17 24 13 C30 12.6 35 14 39 18'),
  _p('M50 46 C62 46 71 38 71 26 C71 21 73 17 76 13 C70 12.6 65 14 61 18'),
  _p('M39 18 C40 10 45 6 50 6 C55 6 60 10 61 18'),
  _p('M39 18 C40 26 45 33 52 36 C58 33 61 25 61 18'),
  _p('M45 18 C45 12.6 55 12.6 55 18 C55 22 48.6 22.6 48.6 19'),
  _p(
    'M44 45 C43 49 41 51 38 52 C42 53.4 46 52 50 48 C54 52 58 53.4 62 52 '
    'C59 51 57 49 56 45',
  ),
]);

/// Cupid's bow, an arrow on the string.
String _cupidBow() {
  final limb = _bandD([
    [
      [64, 9],
      [50, 4],
      [29, 12],
      [27, 28],
    ],
    [
      [27, 28],
      [26, 38],
      [34, 42],
      [34, 50],
    ],
    [
      [34, 50],
      [34, 58],
      [26, 62],
      [27, 72],
    ],
    [
      [27, 72],
      [29, 88],
      [50, 96],
      [64, 91],
    ],
  ], (t) => 0.9 + 2.4 * math.sin(math.pi * t));
  final arrow = _arrow(
    100,
    50,
    -8,
    50,
    head: 17,
    feather: 7.6,
    feathers: 2,
    step: 7.6,
  );
  return _g('rotate(135 50 50)', [
    _p(limb),
    _within(limb, [_p('M26 44.6 H44 M26 55.4 H44')]),
    _p('M64 9 V91'),
    _behind(limb, [arrow.shaft]),
    arrow.head,
    arrow.feathers,
    _h(50, 30, 11, turn: -135),
    _h(50, 70, 11, turn: -135),
  ]);
}

/// A heart lollipop, a bow on its stick.
String _lollipop() {
  final sweet = _heartD(50, 33, 58);
  final bow = _bow(50, 67, 26);
  return _g('rotate(14 50 50)', [
    _behindAll([sweet, ...bow.fronts], [_p(_capD(50, 56, 50, 92, 2.6))]),
    _behindAll(bow.fronts, [_p(sweet)]),
    _h(50, 33.6, 33),
    bow.svg,
  ]);
}

/// A love letter, sealed with a heart.
String _sealedLetter() {
  final seal = _discD(50, 55, 13);
  return [
    _g('rotate(-8 50 52)', [
      _r(9, 26, 82, 54, 5),
      _behind(seal, [
        _p('M10.6 28.6 L50 58 L89.4 28.6'),
        _p('M10.6 77.4 L40.25 50.7 M89.4 77.4 L59.75 50.7'),
      ]),
      _p(_cloudD(50, 55, 11.4, 10, 1.6)),
      _h(50, 55.4, 11),
    ]),
    _h(31, 14, 11, turn: -12),
    _h(50, 9, 7, turn: 8),
  ].join();
}

/// A key to a heart.
String _key() {
  final bow = _heartD(50, 25, 40);
  final shaft = _rectD(46.6, 38, 6.8, 55, 3.4);
  const bits = 'M52 68 H63 V75 H58.6 V80 H63 V87 H52 Z';
  final collar = _rectD(43.4, 44.6, 13.2, 5.6, 2);
  return [
    _g('rotate(38 50 50)', [
      _behind(collar, [
        _union([bow, shaft, bits]),
      ]),
      _p(collar),
      _h(50, 24.4, 17),
    ]),
    sparkle(24, 27, 6),
    _h(80, 77, 11, turn: 10),
  ].join();
}

/// A ring in its box, a heart for its stone.
String _ringBox() {
  final gem = _heartD(50, 34, 17);
  return [
    // The lid, open behind.
    _p('M21 62 L19 30 C19 22 26 18 34 18 H66 C74 18 81 22 81 30 L79 62'),
    // The base.
    _p('M18 64 V84 C18 88 21 90 25 90 H75 C79 90 82 88 82 84 V64'),
    _p('M18 64 C32 69.6 68 69.6 82 64 C68 58.4 32 58.4 18 64 Z'),
    _h(50, 79.4, 9),
    // The ring.
    _within(_rectD(30, 30, 40, 33.6, 0), [
      _behind(gem, [_c(50, 51, 12), _c(50, 51, 6)]),
    ]),
    _p('M38.6 63.6 H61.4'),
    _p(gem),
    sparkle(69, 37, 5),
    sparkle(31, 42, 4),
  ].join();
}

/// A strawberry's body and its leafy top, in [q]'s frame.
({String body, String top}) _berryD(_Pt q) => (
  body:
      'M${q(0, -0.7)} C${q(0.6, -0.74)} ${q(1.02, -0.44)} ${q(0.98, 0.02)} '
      'C${q(0.92, 0.62)} ${q(0.4, 1.1)} ${q(0, 1.3)} '
      'C${q(-0.4, 1.1)} ${q(-0.92, 0.62)} ${q(-0.98, 0.02)} '
      'C${q(-1.02, -0.44)} ${q(-0.6, -0.74)} ${q(0, -0.7)} Z',
  top:
      'M${q(-0.84, -0.48)} Q${q(-0.38, -0.76)} ${q(-0.48, -1.1)} '
      'Q${q(0, -0.82)} ${q(0.48, -1.1)} Q${q(0.38, -0.76)} ${q(0.84, -0.48)} '
      'L${q(0.5, -0.52)} L${q(0.36, -0.26)} L${q(0.17, -0.5)} L${q(0, -0.2)} '
      'L${q(-0.17, -0.5)} L${q(-0.36, -0.26)} L${q(-0.5, -0.52)} Z',
);

/// A strawberry, [u] half across, its lower half dipped in chocolate.
String _berry(double cx, double cy, double u, double turn) {
  final q = _frame(cx, cy, u, turn: turn);
  final d = _berryD(q);
  return [
    _behind(d.top, [_p(d.body)]),
    _p(d.top),
    _p('M${q(0, -0.94)} L${q(0.05, -1.3)}'),
    _within(d.body, [
      _p(
        'M${q(-1.1, 0.2)} C${q(-0.66, 0.46)} ${q(-0.4, -0.02)} ${q(0, 0.22)} '
        'C${q(0.4, 0.46)} ${q(0.66, 0)} ${q(1.1, 0.2)}',
      ),
      _p('M${q(-0.9, 0.74)} L${q(0.9, 0.44)} M${q(-0.8, 1.1)} L${q(0.8, 0.8)}'),
    ]),
    _p('M${q(-0.6, -0.2)} L${q(-0.6, -0.1)}'),
    _p('M${q(0.6, -0.2)} L${q(0.6, -0.1)}'),
  ].join();
}

/// Two strawberries dipped in chocolate.
String _strawberries() {
  final near = _berryD(_frame(34, 53, 24, turn: -14));
  return [
    _behindAll([near.body, near.top], [_berry(69, 53, 21.5, 18)]),
    _berry(34, 53, 24, -14),
  ].join();
}

/// A cupcake, a heart on top.
String _cupcake() {
  const low = 'M30 62 C20 62 20 49 30 49 H70 C80 49 80 62 70 62 Z';
  const mid =
      'M37 49 C28.4 49 28.4 37.6 37 37.6 H63 C71.6 37.6 71.6 49 63 49 Z';
  const high =
      'M43 37.6 C36 37.6 36 27.6 43 27.6 H57 C64 27.6 64 37.6 57 37.6 Z';
  return [
    // The case.
    _p('M27 62 L33 91 H67 L73 62'),
    _p(
      'M36.2 62 L39.8 91 M45.4 62 L46.6 91 M54.6 62 L53.4 91 M63.8 62 L60.2 91',
    ),
    // The icing.
    _p(low),
    _behind(low, [_p(mid)]),
    _behind(mid, [_p(high)]),
    _p('M37 51.8 L33 59.2 M52 51.8 L48 59.2 M67 51.8 L63 59.2'),
    _p('M45 40.2 L42 46.4 M59 40.2 L56 46.4'),
    // The heart on its pick.
    _p('M50 27.6 V22.6'),
    _h(50, 14.6, 18),
  ].join();
}

/// A snapshot of the two of them (from behind, no faces).
String _polaroid() {
  final near = _discD(41, 43.5, 7.5);
  const nearBody = 'M27.5 67 C27.5 56 33 50 41 50 C49 50 54.5 56 54.5 67 Z';
  final far = _discD(60, 45, 7);
  const farBody = 'M46 67 C46 57 52 51.6 60 51.6 C68 51.6 72.6 57 72.6 67 Z';
  final tape = _rectD(40, 3.6, 20, 9, 1);
  return _g('rotate(-7 50 50)', [
    _behind(tape, transform: 'rotate(-10 50 8)', [_r(17, 8, 66, 84, 3)]),
    _g('rotate(-10 50 8)', [_p(tape)]),
    _r(24, 15, 52, 52, 1.5),
    _behindAll(
      [near, nearBody],
      [
        _union([far, farBody]),
      ],
    ),
    _union([near, nearBody]),
    _h(50.5, 25.4, 10.6),
    _h(50, 79.6, 10.6),
  ]);
}

/// Heart-shaped sunglasses.
String _heartGlasses() {
  final lens = [_h(28.5, 50, 40), _h(28.5, 50.4, 25), _p('M25.4 53 l6 -6.6')];
  return _g('rotate(-8 50 50)', [
    ...lens,
    _g('translate(43 0)', lens),
    _p('M46.6 40.6 C48.6 37.6 51.4 37.6 53.4 40.6'),
    _p('M9.6 40.6 L4 36.6 M90.4 40.6 L96 36.6'),
  ]);
}

/// A kiss.
String _lips() =>
    [
      _g('rotate(-10 50 50)', [
        _p(
          'M7 50 C18 41 28 29 39 29 C44 29 47.4 31.6 50 34.4 '
          'C52.6 31.6 56 29 61 29 C72 29 82 41 93 50 '
          'C82 65 66 74 50 74 C34 74 18 65 7 50 Z',
        ),
        _p('M7 50 C22 48 36 48 50 51.6 C64 48 78 48 93 50'),
        _p('M36 63.6 C44 67.4 54 67.6 62 65'),
      ]),
      _h(84, 20, 11, turn: 12),
    ].join();

/// A heart-shaped biscuit, iced.
String _cookie() {
  const cx = 50.0, cy = 46.0, w = 80.0, d = 5.0;
  return _g('rotate(8 50 50)', [
    _h(cx, cy, w),
    _p(_heartSideD(cx, cy, w, d)),
    _h(cx, cy + 0.6, w - 22),
    _p(
      'M36 36 l4 -3 M59 33.6 l3.6 3.6 M47.6 47.4 h5 M38.6 54.6 l3 3.8 '
      'M61.6 52 l-3 3.8 M50 62.4 v4.6',
    ),
  ]);
}

/// The day, on a calendar: a heart where the date goes.
String _calendar() =>
    [
      _behindAll(
        [_capD(33, 9, 33, 23, 2.6), _capD(67, 9, 67, 23, 2.6)],
        [_r(15, 16, 70, 70, 7), _p('M15 34 H85')],
      ),
      _p(_capD(33, 9, 33, 23, 2.6)),
      _p(_capD(67, 9, 67, 23, 2.6)),
      _dot(50, 25, 2),
      _dot(43.6, 25, 2),
      _dot(56.4, 25, 2),
      _h(50, 59.6, 36),
      _p('M21 91.6 C22 94.4 24.6 95 27 95 H73 C75.4 95 78 94.4 79 91.6'),
    ].join();

/// Two lovebirds on a branch, beak to beak.
String _lovebirds() {
  final bird = [
    _p(
      'M45.5 50 C45.5 41 38.6 35 30.6 35.6 C21 36.4 15.6 45 17.4 55.4 '
      'L9 69 L23.6 64.6 C33 68.6 45.5 62 45.5 50 Z',
    ),
    _p('M45 45.2 L49.4 48.2 L45.3 51.4'),
    _dot(37.6, 45, 1.8),
    _p(_leafD(36.6, 53, 20.6, 55.6, 3.8)),
    _p('M29.6 65.8 V73.4 M36 65.2 V73'),
  ];
  return [
    ...bird,
    _mirror(bird),
    _p('M7 74 C30 77 70 71 93 74'),
    _p(_leafD(13, 74.8, 5, 85, 2.4)),
    _p(_leafD(87, 73.4, 96, 83, 2.4)),
    _h(50, 23, 19),
  ].join();
}

/// A love message, and one being typed back.
String _message() =>
    [
      _p(
        'M22 8 H58 A14 14 0 0 1 72 22 V38 A14 14 0 0 1 58 52 H31 L14 64 '
        'L19.6 51.8 A14 14 0 0 1 8 38 V22 A14 14 0 0 1 22 8 Z',
      ),
      _h(40, 30.4, 24),
      _p(
        'M56 60 H80 A12 12 0 0 1 92 72 V73 A12 12 0 0 1 82.4 84.76 L88 94 '
        'L72 85 H56 A12 12 0 0 1 44 73 V72 A12 12 0 0 1 56 60 Z',
      ),
      _dot(58, 72.6, 2.6),
      _dot(68, 72.6, 2.6),
      _dot(78, 72.6, 2.6),
    ].join();

/// A present in heart paper.
String _gift() {
  final box = _box(16, 44, 50, 44, 16, 10);
  final bow = _giftBow(49, 38.6, 40);
  return [
    _behindAll(bow.fronts, [
      box.svg,
      _p('M36.5 44 V88 M45.5 44 V88'),
      _p('M36.5 44 l16 -10 M45.5 44 l16 -10'),
    ]),
    bow.svg,
    _h(26.2, 58, 10),
    _h(26.2, 75, 10),
    _h(55.8, 58, 10),
    _h(55.8, 75, 10),
  ].join();
}

/// A heart with wings, and a halo.
String _wingedHeart() {
  final heartD = _heartD(50, 56, 40);
  final wing = [
    _p(
      'M31.4 47 C24 35 12 30 4 32 C5.6 37.6 8 41 12 43.4 C8.6 43.6 6.6 45 6 47.4 '
      'C8.6 51.6 12.6 53.6 17 54 C14.6 55 13.4 56.6 13.6 58.6 '
      'C19 62 27 61.6 33 57.6',
    ),
    _p('M12 43.4 C17 44.6 21 46.4 24 49 M17 54 C21 54.4 24.6 54 27.6 53'),
  ];
  return [
    _behind(heartD, [...wing, _mirror(wing)]),
    _p(heartD),
    _shine(50, 56, 40),
    _e(50, 23, 13, 4),
  ].join();
}

/// A jar of hearts.
String _heartJar() =>
    [
      _r(27, 9, 46, 14, 4),
      _p('M27 16 H73'),
      _p(
        'M30 23 V28 C24 32 20 37 20 44 V84 C20 89 24 92 29 92 H71 C76 92 80 89 80 84 '
        'V44 C80 37 76 32 70 28 V23',
      ),
      _h(38, 55, 17, turn: -14),
      _h(62, 51, 13, turn: 16),
      _h(55, 74, 19, turn: 8),
      _h(34, 78, 10, turn: -10),
    ].join();

// ---- The small pieces ----

String _miniRose() =>
    [
      _roseTop(50, 31, 24, 200),
      _p('M50 55 V93'),
      _p('M50 81 C56 65 72 61 85 63 C82 78 68 87 50 81 Z'),
    ].join();

String _miniArrowHeart() {
  final heartD = _heartD(50, 52, 62);
  return [
    _p(heartD),
    _behind(heartD, [_p('M88 16 L17.3 77.7')]),
    _p('M9 85 L21.9 83 L12.7 72.4 Z'),
    _p('M92.6 21.3 L81.2 21.9 L83.4 10.7'),
  ].join();
}

String _miniEnvelope() {
  final seal = _heartD(50, 57, 26);
  return [
    _r(8, 22, 84, 58, 7),
    _behind(seal, [_p('M10 27 L50 56 L90 27')]),
    _p(seal),
  ].join();
}

String _miniLock() {
  final body = _heartD(50, 59, 68);
  return [
    _behind(body, [_p('M33 40 V26 C33 5 67 5 67 26 V40')]),
    _p(body),
    _dot(50, 54, 5.6),
    _p('M50 54 V68'),
  ].join();
}

String _miniBalloon() =>
    [
      _h(50, 36, 66),
      _p('M50 65.7 l-5.4 7.3 h10.8 z'),
      _p('M50 73 C43 80 57 87 50 94'),
    ].join();

String _miniHearts() {
  final front = _heartD(37, 43, 52, turn: -10);
  return [
    _behind(front, [_h(66, 60, 44, turn: 12)]),
    _p(front),
  ].join();
}

String _miniKiss() =>
    [
      _p(
        'M6 50 C18 40 28 26 39 26 C44 26 47.4 29.6 50 33 C52.6 29.6 56 26 61 26 '
        'C72 26 82 40 94 50 C82 66 66 76 50 76 C34 76 18 66 6 50 Z',
      ),
      _p('M6 50 C24 47 38 48 50 52 C62 48 76 47 94 50'),
    ].join();

final List<Motif> valentinesV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile.
  Motif('val_teddy', MotifTier.large, _teddy()),
  Motif('val_chocolate_box', MotifTier.large, _chocolateBox()),
  Motif('val_bouquet', MotifTier.large, _bouquet()),
  Motif('val_arrow_hearts', MotifTier.large, _arrowHearts()),
  Motif('val_love_letter', MotifTier.large, _loveLetter()),
  Motif('val_cake', MotifTier.large, _cake()),
  Motif('val_balloons', MotifTier.large, _balloons()),
  Motif('val_dinner', MotifTier.large, _dinner()),
  Motif('val_coffee_two', MotifTier.large, _coffeeTwo()),
  Motif('val_love_lock', MotifTier.large, _loveLock()),
  Motif('val_mailbox', MotifTier.large, _mailbox()),
  Motif('val_potion', MotifTier.large, _potion()),
  // Medium.
  Motif('val_rose', MotifTier.medium, _rose()),
  Motif('val_cupid_bow', MotifTier.medium, _cupidBow()),
  Motif('val_lollipop', MotifTier.medium, _lollipop()),
  Motif('val_sealed_letter', MotifTier.medium, _sealedLetter()),
  Motif('val_key', MotifTier.medium, _key()),
  Motif('val_ring_box', MotifTier.medium, _ringBox()),
  Motif('val_strawberries', MotifTier.medium, _strawberries()),
  Motif('val_cupcake', MotifTier.medium, _cupcake()),
  Motif('val_polaroid', MotifTier.medium, _polaroid()),
  Motif('val_heart_glasses', MotifTier.medium, _heartGlasses()),
  Motif('val_lips', MotifTier.medium, _lips()),
  Motif('val_cookie', MotifTier.medium, _cookie()),
  Motif('val_calendar', MotifTier.medium, _calendar()),
  Motif('val_lovebirds', MotifTier.medium, _lovebirds()),
  Motif('val_message', MotifTier.medium, _message()),
  Motif('val_gift', MotifTier.medium, _gift()),
  Motif('val_winged_heart', MotifTier.medium, _wingedHeart()),
  Motif('val_heart_jar', MotifTier.medium, _heartJar()),
  // Small.
  Motif('val_mini_rose', MotifTier.small, _miniRose()),
  Motif('val_mini_arrow_heart', MotifTier.small, _miniArrowHeart()),
  Motif('val_mini_envelope', MotifTier.small, _miniEnvelope()),
  Motif('val_mini_lock', MotifTier.small, _miniLock()),
  Motif('val_mini_balloon', MotifTier.small, _miniBalloon()),
  Motif('val_mini_hearts', MotifTier.small, _miniHearts()),
  Motif('val_mini_kiss', MotifTier.small, _miniKiss()),
  // In the narrow gaps: hearts (one of them shining) and sparkles.
  Motif('val_f_heart', MotifTier.filler, _h(50, 52, 84)),
  Motif('val_f_spark', MotifTier.filler, sparkle(50, 50, 44)),
  Motif(
    'val_f_heart_shine',
    MotifTier.filler,
    _h(41, 60, 66, turn: -12) + _p('M72 21 L79 8 M86 38 L98 32'),
  ),
];
