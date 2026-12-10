// Easter, second version (owner 2026-12-10): the day's own drawings, so the
// pattern says Easter at a glance. The resurrection first (the empty tomb
// at sunrise, three crosses on the hill, the cross draped in linen with
// lilies, a dove, Easter lilies, the lamb with its banner, palms, the
// rolled-away stone, the folded burial cloth, sunrise over the garden),
// in symbols only: no person, and no face on any of them. Round them the
// spring of the day (eggs, bunnies, chicks, a nest, buns, a bonnet,
// flowers, butterflies, a picnic for two).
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

String _e(double cx, double cy, double rx, double ry) =>
    '<ellipse cx="${_n(cx)}" cy="${_n(cy)}" rx="${_n(rx)}" ry="${_n(ry)}"/>';

String _g(String transform, Iterable<String> body) =>
    '<g transform="$transform">${body.join()}</g>';

/// [body] again on the other side of the box's middle.
String _mirror(Iterable<String> body) =>
    _g('translate(100 0) scale(-1 1)', body);

/// An ellipse as path data.
String _ellD(double cx, double cy, double rx, double ry) =>
    'M${_n(cx - rx)} ${_n(cy)} a${_n(rx)} ${_n(ry)} 0 1 0 ${_n(2 * rx)} 0 '
    'a${_n(rx)} ${_n(ry)} 0 1 0 ${_n(-2 * rx)} 0 Z';

String _discD(double cx, double cy, double r) => _ellD(cx, cy, r, r);

var _clipIds = 0;

/// Draws [back] only outside [front] (path data, turned by [transform]):
/// whatever stands in front hides the lines behind it, as in a drawing.
String _behind(String front, Iterable<String> back, {String transform = ''}) {
  final id = 'ea${_clipIds++}';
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
  final id = 'ea${_clipIds++}';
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

/// A fluffy closed outline: [n] even bumps round an ellipse, each [depth]
/// proud of it, the first cusp [turn] round.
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
  return 'M${_n(x1 + dx * 0.16)} ${_n(y1 + dy * 0.16)} '
      'L${_n(x1 + dx * 0.78)} ${_n(y1 + dy * 0.78)}';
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

/// Path data written about (0, 0) with M, L, C, Q and Z only, moved to
/// ([x], [y]): [k] times as big, turned [deg], and [flip]ped left to right
/// first. (A plain scale in the markup would thicken the line.)
String _at(
  String d,
  double x,
  double y, {
  double k = 1,
  double deg = 0,
  bool flip = false,
}) {
  final a = deg * math.pi / 180;
  final cs = math.cos(a), sn = math.sin(a);
  final tokens =
      RegExp(
        r'[MLCQZ]|-?\d+(?:\.\d+)?',
      ).allMatches(d).map((m) => m[0]!).toList();
  final out = StringBuffer();
  for (var i = 0; i < tokens.length; i++) {
    final t = tokens[i];
    if ('MLCQZ'.contains(t)) {
      out.write(t);
      continue;
    }
    var px = double.parse(t) * k;
    final py = double.parse(tokens[++i]) * k;
    if (flip) px = -px;
    out.write('${_n(x + px * cs - py * sn)} ${_n(y + px * sn + py * cs)} ');
  }
  return out.toString().trim();
}

/// The point (px, py) of a drawing made with [_at].
({double x, double y}) _pt(
  double px,
  double py,
  double x,
  double y, {
  double k = 1,
  double deg = 0,
}) {
  final a = deg * math.pi / 180;
  final cs = math.cos(a), sn = math.sin(a);
  return (x: x + (px * cs - py * sn) * k, y: y + (px * sn + py * cs) * k);
}

/// An egg standing on its round end: [r] half across, centred a little
/// below its middle, leaning [turn] degrees.
String _eggD(double cx, double cy, double r, {double turn = 0}) => _at(
  'M0 -1.35 C-0.72 -1.35 -1 -0.25 -1 0.25 C-1 0.75 -0.55 1 0 1 '
  'C0.55 1 1 0.75 1 0.25 C1 -0.25 0.72 -1.35 0 -1.35 Z',
  cx,
  cy,
  k: r,
  deg: turn,
);

/// Rays of light from ([cx], [cy]): one at each of [degs], from [r1] out
/// to [r2] (every other one to [r2b]).
String _rays(
  double cx,
  double cy,
  List<double> degs,
  double r1,
  double r2, [
  double? r2b,
]) {
  final out = StringBuffer();
  for (var i = 0; i < degs.length; i++) {
    final a = degs[i] * math.pi / 180;
    final r = i.isOdd && r2b != null ? r2b : r2;
    out.write(
      'M${_n(cx + r1 * math.cos(a))} ${_n(cy + r1 * math.sin(a))} '
      'L${_n(cx + r * math.cos(a))} ${_n(cy + r * math.sin(a))} ',
    );
  }
  return _p(out.toString().trim());
}

/// A zigzag from ([x], [y]) rightward: [n] teeth, each [w] wide and
/// [amp] up and down.
String _zig(double x, double y, int n, double w, double amp) {
  final out = StringBuffer('M${_n(x)} ${_n(y + amp)}');
  for (var i = 0; i < n; i++) {
    out.write(' l${_n(w / 2)} ${_n(-2 * amp)} l${_n(w / 2)} ${_n(2 * amp)}');
  }
  return out.toString();
}

/// A wave from ([x], [y]) rightward: [n] crests, each [w] wide.
String _wave(double x, double y, int n, double w, double amp) {
  final out = StringBuffer('M${_n(x)} ${_n(y)}');
  for (var i = 0; i < n; i++) {
    out.write(
      ' q${_n(w / 4)} ${_n(-2 * amp)} ${_n(w / 2)} 0 '
      'q${_n(w / 4)} ${_n(2 * amp)} ${_n(w / 2)} 0',
    );
  }
  return out.toString();
}

/// Three blades of grass standing at ([x], [y]), [h] tall.
String _tuft(double x, double y, double h) =>
    'M${_n(x - h * 0.42)} ${_n(y)} l${_n(-h * 0.4)} ${_n(-h * 0.8)} '
    'M${_n(x)} ${_n(y)} v${_n(-h)} '
    'M${_n(x + h * 0.42)} ${_n(y)} l${_n(h * 0.4)} ${_n(-h * 0.8)}';

/// A blossom of five round petals, [r] to their tips.
String _blossom(double cx, double cy, double r, {double turn = -1.57}) =>
    _p(_cloudD(cx, cy, r * 0.56, r * 0.56, 5, r * 0.44, turn: turn));

// ---- Flowers ----

const _lilyOutline =
    'M-1.8 0 C-2.4 -9 -5 -19 -10 -24.5 C-13.5 -26.5 -18 -25.5 -20.5 -21 '
    'C-19.5 -27 -14.5 -31.5 -8 -31 C-6 -35 -3 -38.5 0 -40 '
    'C3 -38.5 6 -35 8 -31 C14.5 -31.5 19.5 -27 20.5 -21 '
    'C18 -25.5 13.5 -26.5 10 -24.5 C5 -19 2.4 -9 1.8 0 Z';

/// An Easter lily's trumpet seen from the side: its foot at ([x], [y]),
/// opening [deg] round from straight up, [k] times the 41 x 40 drawing.
/// [stamens] are drawn only where the trumpet is big enough for them.
({String svg, String hull}) _lily(
  double x,
  double y,
  double k,
  double deg, {
  bool stamens = false,
}) {
  String at(String d) => _at(d, x, y, k: k, deg: deg);
  final hull = at(_lilyOutline);
  return (
    svg:
        [
          _p(hull),
          _p(at('M-10 -24.5 C-5 -21.4 5 -21.4 10 -24.5')),
          _p(at('M-8 -31 C-4 -28.4 4 -28.4 8 -31')),
          if (stamens) ...[
            _p(
              at(
                'M-3.4 -26.4 L-6.4 -33.6 M0 -26 L0 -35.6 M3.4 -26.4 L6.4 -33.6',
              ),
            ),
            for (final d in [
              [-6.4, -33.6],
              [0.0, -35.6],
              [6.4, -33.6],
            ])
              () {
                final c = _pt(d[0], d[1], x, y, k: k, deg: deg);
                return _dot(c.x, c.y, 0.95 * k);
              }(),
          ],
        ].join(),
    hull: hull,
  );
}

const _tulipOutline =
    'M0 3 C-7 3 -9.5 -4 -8 -14 C-6 -12.5 -4 -10 -3 -7 C-2.5 -11 -1.5 -14.5 0 -17 '
    'C1.5 -14.5 2.5 -11 3 -7 C4 -10 6 -12.5 8 -14 C9.5 -4 7 3 0 3 Z';

/// A tulip's cup: its foot at ([x], [y]), [k] times the 17 x 20 drawing.
({String svg, String hull}) _tulip(
  double x,
  double y,
  double k,
  double deg, {
  bool petals = true,
}) {
  String at(String d) => _at(d, x, y, k: k, deg: deg);
  final hull = at(_tulipOutline);
  return (
    svg:
        [
          _p(hull),
          if (petals) _p(at('M-3 -7 C-4.6 -2 -3 1.4 0 3 C3 1.4 4.6 -2 3 -7')),
        ].join(),
    hull: hull,
  );
}

/// A daffodil seen from the front: six petals [r] long round its frilled
/// cup.
({String svg, String hull}) _daffodil(
  double cx,
  double cy,
  double r, {
  double turn = -90,
  bool throat = true,
}) {
  String petal(int i) {
    final a = (turn + i * 60) * math.pi / 180;
    return _pointLeafD(
      cx,
      cy,
      cx + r * math.cos(a),
      cy + r * math.sin(a),
      r * 0.3,
    );
  }

  final cup = _cloudD(cx, cy, r * 0.36, r * 0.36, 8, r * 0.07);
  final front = [petal(0), petal(2), petal(4)];
  final back = [petal(1), petal(3), petal(5)];
  return (
    svg:
        [
          _behind(cup, [
            for (final d in front) _p(d),
            _behindAll(front, [for (final d in back) _p(d)]),
          ]),
          _p(cup),
          if (throat) _c(cx, cy, r * 0.17) else _dot(cx, cy, r * 0.09),
        ].join(),
    hull: [...front, ...back, cup].join(' '),
  );
}

/// A little butterfly at ([x], [y]), [k] times its 20 x 18 drawing.
String _butterfly(double x, double y, double k, double deg) {
  const upper = 'M0 -1 C3 -9 11 -10 10.5 -4 C10 0.5 5 1.6 0 1 Z';
  const lower = 'M0 1 C5 1.6 9 5 6.5 8.4 C4 11 1 7 0 3 Z';
  return [
    for (final flip in [false, true]) ...[
      _p(_at(upper, x, y, k: k, deg: deg, flip: flip)),
      _p(_at(lower, x, y, k: k, deg: deg, flip: flip)),
    ],
    _p(_at('M0 -3.6 L0 6', x, y, k: k, deg: deg)),
    _p(
      _at(
        'M0 -3.6 C-0.6 -6.4 -2.4 -8 -4 -8 M0 -3.6 C0.6 -6.4 2.4 -8 4 -8',
        x,
        y,
        k: k,
        deg: deg,
      ),
    ),
  ].join();
}

// ---- The heroes: the resurrection ----

/// The empty tomb: the stone rolled away, the sun rising behind it.
String _emptyTomb() {
  const mound = 'M12 88 C11 60 24 37 47 35 C69 33.5 86 52 89 88 Z';
  final stone = _ellD(75, 71, 14, 17);
  final rim = _ellD(80.5, 71, 14, 17);
  return [
    // The sunrise.
    _behind(mound, [_c(47, 36, 12.5)]),
    _rays(47, 36, [-165, -140, -115, -90, -65, -40, -15], 17.5, 28, 23),
    // The rock.
    _behindAll(
      [stone, rim],
      [_p('M12 88 C11 60 24 37 47 35 C69 33.5 86 52 89 88'), _p('M3 88 H97')],
    ),
    _p('M21 68 l4.6 2 l-1 4.6 M61.6 45 l-3.4 4 l4 3 M32 45.6 l4.4 -2.6'),
    // The open doorway.
    _p('M27 88 V66 a13 13 0 0 1 26 0 V88'),
    _p('M48.4 88 V66.6 C48.4 60.4 44.6 55.6 39 53.4'),
    // The stone, rolled aside.
    _behind(stone, [_p(rim)]),
    _p(stone),
    _p('M67 63 c1.4 -3.6 4 -6.4 7.4 -7.6'),
    _p('M76.6 79.4 l3 2.6 l-1.4 3.6'),
    _dot(70, 73, 0.9),
    _dot(79, 68, 0.9),
    // The garden round it.
    _p(_tuft(17.5, 88, 6.4)),
    _p('M7 88 C7.4 83 7 80 6.4 77.6'),
    _c(6.2, 74.4, 3),
    _dot(6.2, 74.4, 0.9),
  ].join();
}

/// Three crosses on the hill, the sun coming up behind them.
String _threeCrosses() {
  const hill = 'M4 90 C20 64 38 55 50 55 C62 55 80 64 96 90 Z';
  const mid =
      'M46.8 9 H53.2 V21 H64 V27.4 H53.2 V60 H46.8 V27.4 H36 V21 H46.8 Z';
  const side =
      'M-2.6 0 H2.6 V8.6 H10.4 V13.8 H2.6 V42 H-2.6 V13.8 H-10.4 V8.6 H-2.6 Z';
  const left = 'translate(23.5 31) rotate(-5)';
  const right = 'translate(76.5 31) rotate(5)';
  return [
    _behind(hill, [
      _behind(mid, [
        _behind(side, transform: left, [
          _behind(side, transform: right, [
            _c(50, 62, 27),
            _rays(
              50,
              62,
              [for (var a = -165.0; a <= -15; a += 15) a],
              32,
              42,
              37,
            ),
          ]),
        ]),
      ]),
      _p(mid),
      _g(left, [_p(side)]),
      _g(right, [_p(side)]),
    ]),
    _p(hill),
    _p(_tuft(35, 80, 5.6)),
    _p(_tuft(68, 84, 5.6)),
    _p(_tuft(15, 87, 4.6)),
    _p('M47 74 c2 -1.6 4.6 -1.6 6.6 0 M80 86 c1.6 -1.4 3.6 -1.4 5.2 0'),
  ].join();
}

/// The cross draped with a linen cloth, Easter lilies at its foot.
String _drapedCross() {
  const cross = 'M45.5 6 H54.5 V24 H80 V33 H54.5 V91 H45.5 V33 H20 V24 H45.5 Z';
  const cloth =
      'M25 22.5 H34 L34.5 25 C39 36 44.5 40 50 40 C55.5 40 61 36 65.5 25 '
      'L66 22.5 H75 L75 34.5 C76 43 74 51 76 58 L71 55 L66.5 59 '
      'C65.5 51 66.5 43 65.8 36.5 C61 46 55.5 49.5 50 49.5 '
      'C44.5 49.5 39 46 34.2 36.5 C33.5 43 34.5 49 33.5 55 L29 52 L24 56 '
      'C26 49 24 42 25 34.5 Z';
  const mound = 'M27 93.5 C36 86.4 64 86.4 73 93.5 Z';
  final lilyL = _lily(31, 86, 0.72, -38);
  final lilyR = _lily(69, 86, 0.72, 38);
  final leafL = _pointLeafD(40.6, 90, 40.4, 68, 2.2);
  final leafR = _pointLeafD(59.4, 90, 59.6, 68, 2.2);
  return [
    _behindAll(
      [cloth, mound],
      [_p(cross), _p('M50 11 V18.5 M50 58 V70 M50 76 V82')],
    ),
    _p(cloth),
    _p('M29.5 25 C29 32 30 40 29.2 47.6 M70.5 25 C71 33 70 42 70.8 50.4'),
    _p('M41.5 38.6 C44.5 43 47.5 44.8 50 44.8 C52.5 44.8 55.5 43 58.5 38.6'),
    // The lilies.
    _behind(mound, [
      _p('M31 86 C34 86.6 37 88.6 39 91'),
      _p('M69 86 C66 86.6 63 88.6 61 91'),
      _p(leafL),
      _p(leafR),
    ]),
    lilyL.svg,
    lilyR.svg,
    _p('M27 93.5 C36 86.4 64 86.4 73 93.5'),
    sparkle(13, 13, 4.6),
    sparkle(87, 11, 3.6),
  ].join();
}

/// A dove flying up, an olive sprig in its beak.
String _dove() {
  const body =
      'M13 40 L21 35.5 C23 30 30 27.5 35.5 30.5 C40 33 43 37 46 40 '
      'C54 43 62 45 68 46 C76 46 84 43 92 38 C91 41 90 43 89 45.5 '
      'C91.5 45.5 93.5 46 95 47.5 C93 49 91.5 51 90.5 53 '
      'C92.5 54 94 55.5 94.5 57.5 C86 58 78 60 72 63 '
      'C62 68 48 67 38 58 C33 53.5 28 49 22.5 44.5 Z';
  const wing =
      'M44 41 C43 28 49 14 62 6 Q68.9 9.6 66.5 17 Q73.3 20 71 27 '
      'Q76.9 31 73 37 Q74.9 43.9 68 46 C60 45 52 43 44 41 Z';
  const far =
      'M37 32 C31 22 32 10 40 3 Q45.5 5.5 45.5 12 Q50 15 49 22 L46 34 Z';
  final leaves = [
    _pointLeafD(14, 40.3, 9, 31.6, 2.1),
    _pointLeafD(10.6, 42, 16.6, 50.4, 2.1),
    _pointLeafD(7, 46.4, 2.6, 38.6, 2.1),
    _pointLeafD(5.6, 51.4, 12, 58.6, 2.1),
    _pointLeafD(5, 57.6, 4.4, 67.6, 2.1),
  ];
  return _g('translate(0 14)', [
    _behindAll([body, wing], [_p(far)]),
    _behind(wing, [_p(body)]),
    _p(wing),
    _p('M50.6 38.4 C50.6 29 55 19.6 62 13'),
    _p('M66.5 17 L60.4 21.6 M71 27 L60.6 30.4 M73 37 L62 38'),
    _p('M77 51 C81 50.4 85 49.6 88.6 48.6 M77.6 56 C81.6 55.6 85.6 55 89.6 54'),
    // The olive sprig.
    _behindAll(leaves, [_p('M20 40.2 C13 40 8 43 5.6 50 C4.6 53 4.6 56 5 58')]),
    for (final d in leaves) _p(d),
  ]);
}

/// Easter lilies, tied in a bunch.
String _lilies() {
  final mid = _lily(51, 50, 1.05, -3, stamens: true);
  final left = _lily(41, 63, 0.92, -68);
  final right = _lily(61, 63, 0.92, 62);
  final bow = _bow(50, 77, 24);
  final leafL = _pointLeafD(48, 83, 21, 93, 2.6);
  final leafR = _pointLeafD(52, 83, 79, 93, 2.6);
  return [
    _behindAll(
      [...bow.fronts, mid.hull],
      [
        _p('M51 50 C50.6 60 50 70 50 77 V92'),
        _p('M41 63 C45 64 48 70 48.4 77 L47 92'),
        _p('M61 63 C56.6 64.6 52.4 70 51.6 77 L53 92'),
        _p(leafL),
        _p(leafR),
        _p(_vein(48, 83, 21, 93)),
        _p(_vein(52, 83, 79, 93)),
      ],
    ),
    _behind(mid.hull, [left.svg, right.svg]),
    mid.svg,
    bow.svg,
  ].join();
}

// ---- The heroes: the spring of the day ----

/// Two bunnies nose to nose over an egg.
String _bunnyPair() {
  final head = _discD(36.5, 47, 11);
  const ear1 = 'M29 40 C22 30 18 16 21.5 10.5 C27 12 33 26 35 36.6 Z';
  const ear2 =
      'M35.4 36.4 C33.5 26 33.5 13 37.5 9.5 C41.5 13 42.5 26 41 37.6 Z';
  const body =
      'M28.5 54 C17 58 11 68 12 78 C12.6 85 18 89 26 89 H40 '
      'C44.4 89 44.6 84.4 41 83.4 C43.6 76 43.4 66 40 57 Z';
  final tail = _cloudD(9.6, 79, 4.6, 4.6, 6, 1.2);
  final egg = _eggD(50, 80, 7.6);
  final bunny = [
    _behind(head, [
      _behind(ear1, [_p(ear2)]),
      _p(ear1),
      _p('M26.6 31 C24 24.5 23 19 23.6 15.5'),
      _p(body),
      _behind(body, [_p(tail)]),
    ]),
    _p(head),
    _dot(41.5, 45, 1.5),
    '<ellipse cx="46.3" cy="47.8" rx="1.4" ry="1.1"$_fill/>',
    _p('M45.4 50 c-1 1.6 -3 1.8 -4.2 0.6'),
    _p('M17.5 85 C16 76 24 70.5 31 75 C35 77.6 36 84 33.4 89'),
    _p('M36.5 64 C38.4 70 38.6 77 36.8 83.4'),
  ];
  final bow = _bow(67.6, 37.4, 13, tails: false);
  return [
    _behind(egg, [
      ...bunny,
      _behindAll(bow.fronts, [_mirror(bunny)]),
    ]),
    bow.svg,
    _p(egg),
    _within(egg, [_p(_zig(40, 80.6, 5, 4.2, 1.5))]),
    heart(50, 27.6, 10, filled: true),
    _p(_tuft(4.6, 90.6, 3.6)),
    _p(_tuft(95.4, 90.6, 3.6)),
  ].join();
}

/// A basket of decorated eggs, a bow on its handle.
String _eggBasket() {
  const front =
      'M16 52 A34 9 0 0 0 84 52 C84 62 81 74 77 81 C75 87 64 90 50 90 '
      'C36 90 25 87 23 81 C19 74 16 62 16 52 Z';
  final e1 = _eggD(29.5, 52, 10.5, turn: -14);
  final e2 = _eggD(50, 51, 11.5);
  final e3 = _eggD(70.5, 52, 10.5, turn: 14);
  final e4 = _eggD(40, 44.6, 9, turn: -6);
  final e5 = _eggD(60.6, 44.6, 9, turn: 6);
  final bow = _bow(50, 11, 25);
  double arc(double x, double y0) =>
      y0 + 9 * math.sqrt(1 - math.pow((x - 50) / 34, 2));
  final rows = [57.0, 65.5, 74.0, 82.5];
  return [
    // The handle.
    _behindAll(
      [...bow.fronts, e1, e2, e3, e4, e5],
      [
        _p('M15.5 52 C15.5 -6.4 84.5 -6.4 84.5 52'),
        _p('M21 50 C21 0.6 79 0.6 79 50'),
      ],
    ),
    bow.svg,
    // The eggs.
    _behind(front, [
      _behindAll([e1, e2, e3, e4, e5], [_e(50, 52, 34, 9)]),
      _behindAll(
        [e1, e2, e3],
        [
          _p(e4),
          _p(e5),
          _within(e4, [_p(_wave(28, 40, 4, 6, 1.1))]),
          _within(e5, [
            _dot(57, 40, 1.2),
            _dot(63.6, 38, 1.2),
            _dot(62, 44, 1.2),
          ]),
        ],
      ),
      _behind(e2, [
        _p(e1),
        _p(e3),
        _within(e1, [
          _g('rotate(-14 29.5 52)', [
            for (final d in [
              [26.0, 43.0],
              [32.6, 45.4],
              [24.0, 49.6],
              [30.0, 52.0],
              [35.6, 51.0],
            ])
              _dot(d[0], d[1], 1.3),
          ]),
        ]),
        _within(e3, [
          _g('rotate(14 70.5 52)', [
            for (var x = 52.0; x <= 96; x += 6) _p('M${_n(x)} 60 l-9 -24'),
          ]),
        ]),
      ]),
      _p(e2),
      _within(e2, [
        _p('M36 43.4 H64 M36 54.4 H64'),
        _p(_zig(37.6, 48.9, 5, 5, 2.1)),
        _dot(45.6, 39, 1.2),
        _dot(50, 37.6, 1.2),
        _dot(54.4, 39, 1.2),
      ]),
    ]),
    // The basket.
    _p(front),
    _within(front, [
      for (final y in rows) _p('M16 ${_n(y)} A34 9 0 0 0 84 ${_n(y)}'),
      for (var r = 0; r < rows.length - 1; r++)
        for (var x = r.isEven ? 26.0 : 32.0; x <= 76; x += 12)
          _p(
            'M${_n(x)} ${_n(arc(x, rows[r]))} '
            'V${_n(arc(x, rows[r + 1]))}',
          ),
    ]),
  ].join();
}

/// Chicks: one hatching, its shell for a hat, one come to see.
String _chicks() {
  const shell =
      'M11 62 L17.5 55 L24 62.5 L30.5 55 L37 62.5 L43.5 55 L50 62.5 '
      'L55.5 56 L59 62 C59 80 49 91 35 91 C21 91 11 80 11 62 Z';
  const cap =
      'M21 34 C22 19 46 16 50 31 L45.5 35 L41 30 L36.5 35.5 L32 30.5 '
      'L27 35.5 Z';
  const turn = 'rotate(-10 35 30)';
  final head2 = _discD(77, 54, 9.5);
  final body2 = _ellD(78.6, 73, 13, 12.4);
  return [
    // The hatching one.
    _behind(shell, [
      _behind(cap, transform: turn, [_c(35, 47, 17)]),
    ]),
    _g(turn, [_p(cap)]),
    _p(shell),
    _dot(29, 45.6, 1.7),
    _dot(41, 45.6, 1.7),
    _p('M31.6 50.4 L35 48 L38.4 50.4 L35 54 Z M31.6 50.4 H38.4'),
    _p('M21 73 l4.6 3.6 l-2.6 4.6'),
    _p('M49.6 79 c2 -3 3.4 -6.4 3.8 -10'),
    // The other.
    _union([head2, body2]),
    _dot(74, 52, 1.6),
    _p('M68.2 51.6 L61.6 54.4 L68.4 57.4'),
    _p(
      'M75.6 44.6 c-1.6 -3.6 -0.6 -6 1.4 -7 M78 44.6 c0.4 -3 2.4 -4.6 4.6 -4.2',
    ),
    _p('M73 70 C77 65.4 85.4 66.4 87 72.6 C83.4 77.6 76 76.6 73 70 Z'),
    _p(
      'M74 85 V90.6 M70.4 92.4 L74 90.6 L77.6 92.4 '
      'M83 85 V90.6 M79.4 92.4 L83 90.6 L86.6 92.4',
    ),
    heart(58, 30, 9, filled: true),
    _p(_tuft(93.6, 92, 4.6)),
    _p(_tuft(5, 92, 4)),
  ].join();
}

/// Three decorated eggs in the grass.
String _eggTrio() {
  final mid = _eggD(50, 55, 25);
  final left = _eggD(23, 62, 18.5, turn: -14);
  final right = _eggD(77, 62, 18.5, turn: 14);
  final grass = StringBuffer('M4 86');
  final heights = [7.0, 4.6, 8.4, 5.6, 9.0, 5.0, 7.6, 4.6, 8.6, 5.6, 7.0];
  for (var i = 0; i < heights.length; i++) {
    final x = 4 + i * 8.36;
    grass.write(' L${_n(x + 4.18)} ${_n(86 - heights[i])} L${_n(x + 8.36)} 86');
  }
  final hull = '$grass L96 100 L4 100 Z';
  return [
    _behind(hull, [
      _behind(mid, [
        _p(left),
        _p(right),
        _within(left, [
          _g('rotate(-14 23 62)', [
            for (final d in [
              [17.0, 46.0],
              [28.0, 49.0],
              [12.0, 58.0],
              [23.0, 60.0],
              [33.0, 62.0],
              [15.0, 71.0],
              [27.0, 73.0],
            ])
              _c(d[0], d[1], 2.6),
          ]),
        ]),
        _within(right, [
          _g('rotate(14 77 62)', [
            _p('M55 50 H99 M55 68.6 H99'),
            heart(69.6, 59.6, 7.6, filled: true),
            heart(84.4, 59.6, 7.6, filled: true),
            _dot(77, 43, 1.4),
            _dot(70.6, 44.6, 1.4),
            _dot(83.4, 44.6, 1.4),
          ]),
        ]),
      ]),
      _p(mid),
      _within(mid, [
        _p('M20 36.5 H80 M20 50.5 H80 M20 64.5 H80'),
        _p(_zig(23, 43.5, 9, 6, 2.5)),
        for (var x = 32.0; x <= 68; x += 9) _c(x, 57.5, 2.6),
        _p(_wave(24, 71, 5, 10.4, 1.3)),
        _dot(43, 31, 1.4),
        _dot(50, 29, 1.4),
        _dot(57, 31, 1.4),
      ]),
    ]),
    _p('$grass'),
    _butterfly(17, 24, 1.15, -18),
    sparkle(84, 26, 4.6),
  ].join();
}

/// A picnic for two: the hamper, two glasses, a bun and eggs on the rug.
String _picnic() {
  const rug = 'M3 91 L21 67 H97 L85 91 Z';
  const hamper = 'M20 76 V48 L29 42 H63 V69.5 L54 76 Z';
  const lid = 'M29 42 L26 22 H60 L63 42 Z';
  const bottle =
      'M37 46 V34 C37 30.5 40 29.5 40 26 V19 H45 V26 C45 29.5 48 30.5 48 34 '
      'V46 Z';
  const glass1 = 'M63 56 L64.6 74 C66 76.6 74 76.6 75.4 74 L77 56 Z';
  const glass2 = 'M79.6 54 L81.2 72 C82.6 74.6 90.6 74.6 92 72 L93.6 54 Z';
  const bun = 'M35 85 C35 78.5 39 76.5 44 76.5 C49 76.5 53 78.5 53 85 Z';
  final plate = _ellD(44, 86, 13, 3.4);
  final egg1 = _eggD(16.6, 85, 4.2, turn: -20);
  final egg2 = _eggD(25.6, 86.6, 4.2, turn: 12);
  final tulipA = _tulip(15, 32, 0.9, -30);
  final tulipB = _tulip(25, 23, 0.9, -8);
  return [
    // The rug.
    _behindAll(
      [hamper, glass1, glass2, plate, bun, egg1, egg2],
      [
        _p(rug),
        _within(rug, [
          _p('M0 75 H100 M0 83 H100'),
          _p('M19 91 L37 67 M35 91 L53 67 M51 91 L69 67 M67 91 L85 67'),
        ]),
      ],
    ),
    // The hamper.
    _behindAll(
      [bottle, tulipA.hull, tulipB.hull],
      [_p(lid), _p('M30.6 37.6 L29 26.4 H57 L58.6 37.6 Z')],
    ),
    _behindAll(
      [plate, bun],
      [
        _p('M20 48 H54 V76 H20 Z'),
        _p('M54 48 L63 42 V69.5 L54 76'),
        _p('M20 48 L29 42 H63'),
        _p('M20 55 H54 M20 62 H54 M20 69 H54'),
        _p(
          'M28.5 48 V55 M37 48 V55 M45.5 48 V55 '
          'M24.25 55 V62 M32.75 55 V62 M41.25 55 V62 M49.75 55 V62 '
          'M28.5 62 V69 M37 62 V69 M45.5 62 V69 '
          'M24.25 69 V76 M32.75 69 V76 M41.25 69 V76 M49.75 69 V76',
        ),
        _p('M54 55 L63 49 M54 62 L63 56 M54 69 L63 63'),
      ],
    ),
    // What's in it.
    _p(
      'M37 46 V34 C37 30.5 40 29.5 40 26 V19 H45 V26 C45 29.5 48 30.5 48 34 V46',
    ),
    _p('M40.4 19 V15.6 H44.6 V19 M37 37 H48'),
    _behind(tulipB.hull, [_p('M28 46 C24 41 19 37 15 32'), tulipA.svg]),
    _p('M31 45 C29.6 38 27 30 25 23'),
    tulipB.svg,
    // Two glasses.
    _p(glass1),
    _e(70, 56, 7, 2.2),
    _p('M63.5 61.6 C66 63.4 74 63.4 76.5 61.6'),
    _p('M72.6 56 L76.6 43'),
    _p(glass2),
    _e(86.6, 54, 7, 2.2),
    _p('M80.1 59.6 C82.6 61.4 90.6 61.4 93.1 59.6'),
    _p('M84 54 L80.6 41'),
    heart(78.6, 32, 9, filled: true),
    // A hot cross bun, and eggs.
    _behind(bun, [_p(plate)]),
    _p(bun),
    _p('M38 81 C42 79.4 46 79.4 50 81 M44 76.6 V85'),
    _p(egg1),
    _p(egg2),
  ].join();
}

/// Daffodils and tulips in a watering can.
String _wateringCan() {
  final daffodil = _daffodil(44, 23, 14.5);
  final tulipL = _tulip(21.6, 37, 1.15, -18);
  final tulipR = _tulip(67.6, 35, 1.15, 16);
  final leafL = _pointLeafD(35, 59, 12.6, 46, 2.8);
  final leafR = _pointLeafD(54, 59, 73, 47, 2.8);
  const can = 'M24 58 V84 C24 91 64 91 64 84 V58 Z';
  return [
    // The flowers.
    _behindAll(
      [daffodil.hull, tulipL.hull, tulipR.hull],
      [
        _p('M44 36 V59'),
        _p('M37 59 C36 51 28.6 43 21.6 37'),
        _p('M51.6 59 C53.6 51 61 42 67.6 35'),
        _p(leafL),
        _p(leafR),
        _p(_vein(35, 59, 12.6, 46)),
        _p(_vein(54, 59, 73, 47)),
      ],
    ),
    daffodil.svg,
    tulipL.svg,
    tulipR.svg,
    // The can.
    _behindAll([leafL, leafR], [_p('M24 58 C24 51.4 64 51.4 64 58')]),
    _p('M24 58 C24 64.6 64 64.6 64 58'),
    _p('M24 58 V84 C24 91 64 91 64 84 V58'),
    _p('M24 66.6 C24 73.2 64 73.2 64 66.6'),
    heart(44, 79.6, 9, filled: true),
    // Its handle and spout.
    _p('M24 61 C7 58 5 82 24 82'),
    _p('M24 66 C13.6 65 12.6 77.6 24 77.4'),
    _behind(can, [_p('M62 70 L82.4 47.6 M62 80 L87.4 52.6')]),
    _p(
      'M80 43.4 L91.6 55 C93.6 53 94.4 50 93.6 47 C92.6 43.6 89 40.6 85.4 40.4 C83.4 40.4 81.4 41.6 80 43.4 Z',
    ),
    _dot(87, 46, 0.9),
    _dot(90, 49.4, 0.9),
    _dot(85, 43.6, 0.9),
    // A drop or two.
    _p('M95 61 c-1.6 2.4 -1.6 4.6 0 4.6 c1.6 0 1.6 -2.2 0 -4.6 z'),
    _p('M90.4 68 c-1.6 2.4 -1.6 4.6 0 4.6 c1.6 0 1.6 -2.2 0 -4.6 z'),
  ].join();
}

/// A nest of eggs on a blossoming branch.
String _nest() {
  const front =
      'M20 58 A30 8 0 0 0 80 58 C79 71 68 82 50 82 C32 82 21 71 20 58 Z';
  final e1 = _eggD(36.6, 53.6, 8.6, turn: -10);
  final e2 = _eggD(50, 52, 9.6);
  final e3 = _eggD(63.4, 53.6, 8.6, turn: 10);
  final leaves = [
    _pointLeafD(90, 62, 97, 52.6, 2.3),
    _pointLeafD(87.6, 54, 80, 46, 2.3),
    _pointLeafD(10.6, 74, 3.6, 66, 2.3),
    _pointLeafD(12.4, 68, 19.6, 60, 2.3),
  ];
  return [
    // The branch.
    _behind(front, [
      _p('M3 87 C26 88.6 62 87.6 97 78 C62 92.6 26 93.4 3 87 Z'),
      _p('M86 80 C89.6 70 90.6 58 88.6 46'),
      _p('M13 85.6 C10.6 78 9.6 70 10.6 62'),
    ]),
    for (final d in leaves) _p(d),
    _blossom(88, 39.6, 6.6),
    _dot(88, 39.6, 1.1),
    _blossom(10.6, 55.4, 6.6),
    _dot(10.6, 55.4, 1.1),
    // The eggs.
    _behind(front, [
      _behindAll([e1, e2, e3], [_e(50, 58, 30, 8)]),
      _behind(e2, [_p(e1), _p(e3)]),
      _p(e2),
      for (final d in [
        [47.0, 46.0],
        [53.6, 49.6],
        [49.0, 54.0],
        [35.0, 49.0],
        [39.0, 54.6],
        [62.0, 48.0],
        [66.0, 53.6],
      ])
        _dot(d[0], d[1], 0.9),
    ]),
    // The nest.
    _p(front),
    _within(front, [
      _p(
        'M22 66 L33 70.6 M29 62.6 L42 68 M38 73 L50 70 M45 64.6 L58 68.6 '
        'M54 75 L66 71 M61 64 L73 67.6 M69 73.6 L78 68.6 M30 75.6 L40 79 '
        'M46 78.6 L57 80 M62 78.4 L70 76',
      ),
    ]),
    _p(
      'M20.6 60 L13.6 55.6 M22 66 L14.6 67.6 M79.4 60 L86.4 55.6 M78 66 L84.6 69',
    ),
    // A butterfly come to look.
    _butterfly(33, 24, 1.3, -16),
    heart(62, 26, 8, filled: true),
  ].join();
}

// ---- Medium: the resurrection ----

/// The lamb, with the banner of the resurrection.
String _lamb() {
  final wool = _cloudD(55, 61, 25, 14.5, 12, 3.4);
  const head =
      'M22 39 C29 37.6 35 42 35 49 C35 55 31 59.6 25 61.6 '
      'C20 63.6 13.6 66 10.6 62.6 C8 59.6 11 55.6 13.6 52 '
      'C15.6 48 16 40.6 22 39 Z';
  final ear = _pointLeafD(31, 45, 41.6, 53.6, 3.1);
  final tuft = _cloudD(26, 38.6, 6.6, 3.4, 5, 2);
  return [
    // The banner.
    _behind(wool, [_p('M61 54 L69.6 8')]),
    _p('M69.4 9 L93.6 10.4 L88 17.6 L92.6 25.4 L66.6 24'),
    _p('M79.6 12 V22.4 M75 15.8 H84.2'),
    // The lamb.
    _behindAll([head, ear, tuft], [_p(wool)]),
    _behind(wool, [
      _p('M38 73 V91 H45.6 V75'),
      _p('M65 75 V91 H72.6 V73'),
      _p('M79 58 C86.6 56.6 90 63 86 68'),
    ]),
    _behindAll([ear, tuft], [_p(head)]),
    _p(ear),
    _p(tuft),
  ].join();
}

/// A palm branch: its rib from (x1, y1) by (qx, qy) to (x2, y2), with
/// leaflets in [pairs], none nearer than a little to the line x = [axis].
String _frond(
  double x1,
  double y1,
  double qx,
  double qy,
  double x2,
  double y2, {
  int pairs = 9,
  double from = 0.36,
  double len = 22,
  double? axis,
}) {
  final out = StringBuffer(
    'M${_n(x1)} ${_n(y1)} Q${_n(qx)} ${_n(qy)} ${_n(x2)} ${_n(y2)}',
  );
  for (var i = 0; i < pairs; i++) {
    final t = from + (0.96 - from) * i / (pairs - 1);
    final u = 1 - t;
    final px = u * u * x1 + 2 * u * t * qx + t * t * x2;
    final py = u * u * y1 + 2 * u * t * qy + t * t * y2;
    var tx = 2 * u * (qx - x1) + 2 * t * (x2 - qx);
    var ty = 2 * u * (qy - y1) + 2 * t * (y2 - qy);
    final tl = math.sqrt(tx * tx + ty * ty);
    tx /= tl;
    ty /= tl;
    final l = len * (0.5 + 0.5 * math.sin(math.pi * (i + 0.8) / (pairs + 0.6)));
    for (final side in [1.0, -1.0]) {
      final a = side * 46 * math.pi / 180;
      final dx = tx * math.cos(a) - ty * math.sin(a);
      final dy = tx * math.sin(a) + ty * math.cos(a);
      var f = 1.0;
      if (axis != null) {
        final ex = px + l * dx;
        if ((px - axis) * (ex - axis) < 0 || (ex - axis).abs() < 4) {
          f = math.max(0, ((px - axis).abs() - 4) / (l * dx.abs()));
          if (f < 0.4) continue;
        }
      }
      final b = side * 84 * math.pi / 180;
      final cx = px + l * f * 0.5 * (tx * math.cos(b) - ty * math.sin(b));
      final cy = py + l * f * 0.5 * (tx * math.sin(b) + ty * math.cos(b));
      out.write(
        ' M${_n(px)} ${_n(py)} Q${_n(cx)} ${_n(cy)} '
        '${_n(px + l * f * dx)} ${_n(py + l * f * dy)}',
      );
    }
  }
  return out.toString();
}

/// Two palm branches, crossed and tied.
String _palms() {
  final bow = _bow(50, 70, 21);
  return [
    _behindAll(bow.fronts, [
      _p(_frond(60, 95, 46, 46, 20, 8, axis: 50)),
      _p(_frond(40, 95, 54, 46, 80, 8, axis: 50)),
    ]),
    bow.svg,
  ].join();
}

/// The stone, rolled away.
String _rolledStone() {
  const round =
      'M-2 -31 C10 -32 22 -22 24.6 -8 C27 6 22 22 10 29 C0 34 -14 32 -22 22 '
      'C-30 12 -31 -4 -26 -16 C-21 -26 -12 -30.4 -2 -31 Z';
  final face = _at(round, 46, 53);
  final rim = _at(round, 56.6, 53);
  return [
    _behindAll([face, rim], [_p('M4 85.4 H96')]),
    _behind(face, [_p(rim)]),
    _p(face),
    // Its rough face.
    _p('M27.6 41 c2.6 -6.6 7.6 -11 13.6 -13'),
    _p('M50 61 l5.6 4.6 l-2.4 6.6 M36 58 l-3.6 5'),
    _dot(43, 49, 1.5),
    _dot(59, 43, 1.5),
    _dot(41, 72, 1.5),
    // The way it rolled.
    _p('M8.6 40 C5 48 5 59 8.6 67 M15.6 46 C13.4 51 13.4 57 15.6 62'),
    _p(_tuft(90, 85.4, 6.4)),
    sparkle(88, 26, 6.4),
    sparkle(12, 22, 4.6),
  ].join();
}

/// The burial cloth, folded where it lay.
String _burialCloth() {
  const cloth =
      'M26 55 L37 45 H80 V57 L69 67 H58 C58 74 59.6 80 58 87.6 L53.4 85 '
      'L48 88.6 L42.6 85 L37 87.6 C35 80 36 74 36 67 H26 '
      'C23.4 65.4 23.4 62.6 26 61 C23.4 59.4 23.4 56.6 26 55 Z';
  return [
    // The stone ledge.
    _behind(cloth, [
      _p('M8 73 L24 60 H92 L76 73 Z'),
      _p('M8 73 V84 H76 V73'),
      _p('M76 84 L92 71 V60'),
    ]),
    // The cloth.
    _p(cloth),
    _p('M26 55 H69 L80 45 M69 55 V67 M26 61 H69 L80 51 M36 67 H58'),
    _p('M47 67 C46.6 72 47.4 77 47 81.6'),
    // The light on it.
    _rays(54, 47, [-150, -120, -90, -60, -30], 15, 26, 22),
    sparkle(17, 36, 5.6),
    sparkle(90, 34, 4.6),
  ].join();
}

/// Sunrise over the garden.
String _gardenSunrise() {
  const land = 'M4 82 C20 72 36 70 52 74 C68 78 84 77 96 72 L96 120 L4 120 Z';
  final tall = _pointLeafD(14, 78, 14, 24, 5.6);
  final low = _pointLeafD(89, 76, 89, 38, 5);
  return [
    _behind(land, [
      _c(52, 75, 20),
      _p(tall),
      _p(low),
      _p('M14 60 V82 M89 62 V80'),
    ]),
    _rays(52, 75, [-150, -130, -110, -90, -70, -50, -30], 26, 32, 38),
    _p('M4 82 C20 72 36 70 52 74 C68 78 84 77 96 72'),
    // Flowers in the grass.
    for (final x in [33.0, 52.0, 71.0]) ...[
      _p('M${_n(x)} 97 V${_n(91.6)}'),
      _tulip(x, 90, 0.62, 0, petals: false).svg,
    ],
    _p('M42.6 97 l-1.6 -5.6 M61.4 97 l1.6 -5.6'),
  ].join();
}

/// One Easter lily on its stem, and a bud.
String _lilyStem() {
  final bloom = _lily(55, 57, 1.1, -20, stamens: true);
  final bud = _pointLeafD(63.6, 62, 84, 38, 4.4);
  final leafL = _pointLeafD(51.6, 80, 24, 68, 3.3);
  final leafR = _pointLeafD(51.4, 88, 79, 77, 3.3);
  return [
    _behindAll(
      [bloom.hull, bud],
      [
        _p('M55 57 C55 70 52 82 51 95'),
        _p('M54 72 C57 69.6 60.6 66 63.6 62'),
        _p(leafL),
        _p(leafR),
      ],
    ),
    _behind(bloom.hull, [_p(bud)]),
    bloom.svg,
  ].join();
}

// ---- Medium: the spring of the day ----

/// A bunny in a bow tie.
String _bunny() {
  const head =
      'M50 43 C64 43 73 51 73 62 C73 74 63 82 50 82 C37 82 27 74 27 62 '
      'C27 51 36 43 50 43 Z';
  const ear = 'M37 47 C29 33 28 13 35.6 7 C43 11 46.6 30 45.6 44 Z';
  final bow = _bow(50, 88, 27, tails: false);
  final half = [_p(ear), _p('M38.6 37 C36 28 35.6 20 37 15.6')];
  return [
    _behind(head, [...half, _mirror(half)]),
    _behindAll(bow.fronts, [_p(head)]),
    _dot(40.6, 59.6, 2.3),
    _dot(59.4, 59.6, 2.3),
    '<ellipse cx="50" cy="66.4" rx="2.8" ry="2"$_fill/>',
    _p('M50 68.6 V71 M44.4 71 C46 74.6 49 74 50 71 C51 74 54 74.6 55.6 71'),
    _p(
      'M34 66.6 L20 64 M34.6 71 L21.6 74.6 M66 66.6 L80 64 M65.4 71 L78.4 74.6',
    ),
    bow.svg,
  ].join();
}

/// Two hot cross buns.
String _hotCrossBuns() {
  const dome =
      'M-30 4 C-30 -12 -18 -22 0 -22 C18 -22 30 -12 30 4 C30 11 18 16 0 16 '
      'C-18 16 -30 11 -30 4 Z';
  const along =
      'M-36 -5.6 C-12 -13.6 12 -13.6 36 -5.6 L36 1.4 C12 -6.6 -12 -6.6 -36 1.4 Z';
  const across = 'M-4 -30 C-6.4 -10 -6.4 4 -4 24 L4 24 C6.4 4 6.4 -10 4 -30 Z';
  ({String svg, String hull}) bun(double x, double y, double k) {
    final hull = _at(dome, x, y, k: k);
    return (
      svg:
          _p(hull) +
          _within(hull, [
            _union([_at(along, x, y, k: k), _at(across, x, y, k: k)]),
          ]),
      hull: hull,
    );
  }

  final front = bun(39, 67, 1.1);
  final back = bun(66, 41, 0.94);
  return [
    _behind(front.hull, [back.svg]),
    front.svg,
    _dot(22, 62, 1.5),
    _dot(55, 58, 1.5),
    _dot(26, 77, 1.5),
    _dot(56, 77, 1.5),
    _dot(80, 34, 1.4),
    _dot(52, 31, 1.4),
    // Warm from the oven.
    _p('M17 36 c-3.4 -4.6 3.4 -6.6 0 -11.6 M28 31 c-3.4 -4.6 3.4 -6.6 0 -11.6'),
  ].join();
}

/// An Easter bonnet: flowers on its band, ribbons to tie it.
String _bonnet() {
  final brim = _ellD(50, 60, 43, 15);
  const crown =
      'M27 56 C26 36 36 24 50 24 C64 24 74 36 73 56 C66 63 34 63 27 56 Z';
  const tailA =
      'M66 58 C63 68 67 78 61 90 L66.6 88 L69 93.6 C73 81 69 70 71.6 59 Z';
  const tailB =
      'M72 59 C76 68 82 76 80 88 L84.6 85 L88.4 89.6 C89 76 82 66 77 57 Z';
  final bow = _bow(71.6, 55, 22, tails: false);
  final flowerA = _cloudD(31, 54, 4.2, 4.2, 5, 3.3, turn: -1.57);
  final flowerB = _cloudD(44, 59.6, 4.2, 4.2, 5, 3.3, turn: -0.9);
  final leaf = _pointLeafD(24.6, 57, 12, 55, 2.8);
  return _g('rotate(-7 50 55)', [
    _behindAll(
      [crown, tailA, tailB, flowerA, flowerB, leaf, ...bow.fronts],
      [_p(brim)],
    ),
    _behindAll(
      [flowerA, flowerB, ...bow.fronts],
      [
        _p(crown),
        _within(crown, [_p('M20 45.6 C34 55 66 55 80 45.6')]),
      ],
    ),
    _behindAll(bow.fronts, [
      _behind(tailA, [_p(tailB)]),
      _p(tailA),
    ]),
    bow.svg,
    _behind(flowerA, [_p(leaf)]),
    _behind(flowerB, [_p(flowerA)]),
    _p(flowerB),
    _dot(31, 54, 1.5),
    _dot(44, 59.6, 1.5),
  ]);
}

/// A chocolate egg in its foil, tied with a ribbon.
String _foilEgg() {
  final egg = _eggD(50, 59, 29);
  final bow = _bow(50, 60, 31);
  return [
    _behindAll(bow.fronts, [
      _p(egg),
      _within(egg, [
        _p('M0 56.4 H100 M0 63.6 H100'),
        _p(_zig(17, 37, 8, 8.4, 2.8)),
      ]),
    ]),
    bow.svg,
    // The chocolate where the foil is off.
    _p('M38.6 30.6 C40.4 27.4 43.4 25.2 47 24.4'),
    // Creases in the foil.
    _p('M27 47 l5.6 3 M69 44.6 l-4.6 4.6'),
    _p('M28 71 l6.6 2.6 l-2.6 6 M66 69 l3.6 6 l-6 4 M45 82.6 l6 -2.6 l5 3'),
    sparkle(84, 22, 5.6),
  ].join();
}

/// The egg hunt: a pail filling up, one more egg in the grass.
String _huntPail() {
  const pail = 'M17 46 L24 84 C26 90.6 62 90.6 64 84 L71 46 Z';
  final e1 = _eggD(30.6, 41, 9, turn: -12);
  final e2 = _eggD(44, 37.6, 10);
  final e3 = _eggD(57.4, 41, 9, turn: 12);
  final found = _eggD(85.6, 82, 7, turn: 62);
  return [
    _behindAll([e1, e2, e3], [_p('M17 46 C13 2 75 2 71 46')]),
    _behind(pail, [
      _behindAll([e1, e2, e3], [_e(44, 46, 27, 6.6)]),
      _behind(e2, [_p(e1), _p(e3)]),
      _p(e2),
      _within(e2, [_p(_zig(31.6, 37.6, 4, 6.2, 2.6))]),
      _dot(28.6, 36, 1.5),
      _dot(59.4, 36, 1.5),
    ]),
    _p('M17 46 C17 54.8 71 54.8 71 46'),
    _p('M17 46 L24 84 C26 90.6 62 90.6 64 84 L71 46'),
    heart(44, 70.6, 15),
    _p(found),
    _within(found, [_p('M78 84.6 L92 77')]),
    _p(_tuft(80, 92, 5.6)),
    _p(_tuft(93, 92, 4.6)),
  ].join();
}

/// A lamb cake on its stand, a bow at its neck.
String _lambCake() {
  final wool = _cloudD(58, 57, 22, 13, 11, 3.2);
  final head = _discD(28, 50, 11);
  final tuft = _cloudD(28, 39, 6, 3.2, 5, 2);
  final earL = _pointLeafD(19.6, 45, 8.6, 41, 2.9);
  final earR = _pointLeafD(36.4, 45, 47.4, 41, 2.9);
  final bow = _bow(37, 64, 16);
  final plate = _ellD(50, 78, 41, 7.4);
  return [
    _behindAll([wool, head, ...bow.fronts], [_p(plate)]),
    _p('M43.4 85.2 C44 89 41 91.4 35 93.4 H65 C59 91.4 56 89 56.6 85.2'),
    _behindAll([head, earR, tuft, ...bow.fronts], [_p(wool)]),
    _behindAll([tuft, earR, ...bow.fronts], [_p(head)]),
    _behind(head, [_p(earL)]),
    _p(earR),
    _p(tuft),
    _dot(23.6, 50, 1.7),
    _dot(32.4, 50, 1.7),
    _p('M26 55.6 L28 57.6 L30 55.6'),
    bow.svg,
  ].join();
}

/// A butterfly, wings open.
String _bigButterfly() {
  const upper = 'M50 45 C42 20 16 9 10 26 C5 40 24 54 48 51.6';
  const lower = 'M48 53 C32 54 17 62 21.6 77 C26 90 45 83 49.6 63';
  final body = _capD(50, 39, 50, 69, 3.2);
  final half = [
    _p(upper),
    _p(lower),
    _c(25.6, 32.6, 6.4),
    _c(32.6, 69, 4.4),
    _p('M49 31 C47 24 43 20 38 19.6'),
  ];
  return _g('rotate(13 50 50)', [
    _behind(body, [...half, _mirror(half)]),
    _p(body),
    _c(50, 33.6, 3.4),
  ]);
}

/// A daffodil.
String _daffodilStem() {
  final bloom = _daffodil(50, 33, 26);
  final leafL = _pointLeafD(48, 95, 20, 54, 3.8);
  final leafR = _pointLeafD(52, 95, 81, 62, 3.8);
  return [
    _behind(bloom.hull, [
      _p('M50 50 C51.4 66 49 82 50 95'),
      _p(leafL),
      _p(leafR),
    ]),
    bloom.svg,
  ].join();
}

/// Three tulips, tied.
String _tulips() {
  final mid = _tulip(50, 31, 1.5, 0);
  final left = _tulip(26, 39, 1.4, -24);
  final right = _tulip(74, 39, 1.4, 24);
  final bow = _bow(50, 79, 21);
  final leafL = _pointLeafD(47, 80, 13, 64, 4.4);
  final leafR = _pointLeafD(53, 80, 87, 64, 4.4);
  return [
    _behindAll(
      [...bow.fronts, mid.hull, left.hull, right.hull],
      [
        _p('M50 35 V79 L50 94'),
        _p('M27.6 43 C34 54 44 66 48.4 79 L44 94'),
        _p('M72.4 43 C66 54 56 66 51.6 79 L56 94'),
        _behind('M27.6 43 C34 54 44 66 48.4 79 L47 80 Z', [_p(leafL)]),
        _p(leafR),
      ],
    ),
    _behind(mid.hull, [left.svg, right.svg]),
    mid.svg,
    bow.svg,
  ].join();
}

/// A decorated egg.
String _zigzagEgg() {
  final egg = _eggD(50, 59, 29, turn: 13);
  return [
    _p(egg),
    _within(egg, [
      _g('rotate(13 50 59)', [
        _p('M10 39 H90 M10 59 H90'),
        _p(_zig(14, 49, 9, 8, 3.6)),
        _dot(42, 29.6, 1.8),
        _dot(50, 27, 1.8),
        _dot(58, 29.6, 1.8),
        _p(_wave(15, 69, 5, 14, 1.9)),
        _dot(40, 79, 1.8),
        _dot(50, 80.6, 1.8),
        _dot(60, 79, 1.8),
      ]),
    ]),
    sparkle(14, 22, 6),
  ].join();
}

/// Painting an egg: the egg in its cup, the brush.
String _eggPainting() {
  final egg = _eggD(36, 45, 18);
  const cup =
      'M16 50 C16 67 26 75 36 75 C46 75 56 67 56 50 C50 56.6 22 56.6 16 50 Z';
  final handle = _capD(73.6, 27, 91, 9, 2.9);
  final bristles = _pointLeafD(68, 32.6, 57, 43.6, 3.6);
  return [
    _behind(cup, [
      _behindAll([bristles], [_p(egg)]),
      _within(egg, [
        _p('M10 44.6 H60'),
        _p(_zig(18.6, 35.6, 5, 7, 3)),
        _dot(36, 26, 1.7),
      ]),
    ]),
    // The cup.
    _behind(egg, [_p('M16 50 C22 43.4 50 43.4 56 50')]),
    _p(cup),
    _p('M32 75 V83 M40 75 V83'),
    _p('M21 91 C21 85.6 27 83 32 83 H40 C45 83 51 85.6 51 91 Z'),
    // The brush.
    _p(bristles),
    _p('M68 32.6 L70.6 26.4 L74.6 30 Z'),
    _behind('M68 32.6 L70.6 26.4 L74.6 30 Z', [_p(handle)]),
    _dot(79, 47, 1.8),
    _dot(86.6, 54, 1.4),
    _dot(76, 58, 1.2),
  ].join();
}

// ---- The small pieces ----

String _miniLamb() {
  final wool = _cloudD(60, 46, 26, 18, 9, 5.6, turn: 0.2);
  final head = _at(
    'M0 -15 C8 -15 12 -8 11 1 C10 10 5 16 -1 16 C-7 16 -11 9 -11 0 '
    'C-11 -9 -7 -15 0 -15 Z',
    21,
    53,
    deg: 24,
  );
  return [
    _behind(wool, [_p('M48 60 V88 M72 60 V88')]),
    _behind(head, [_p(wool)]),
    _p(head),
  ].join();
}

String _miniDove() =>
    [
      _p(
        'M7 44 L20 37 C25 27 38 27 44 37 C46 22 56 11 72 8 C75 20 71 32 62 42 '
        'C72 45 84 43 94 36 C93 50 85 62 73 66 C56 72 36 68 26 54 L20 47 Z',
      ),
      _p('M44 37 C49 45 55 47 62 42'),
    ].join();

String _miniEgg() {
  final egg = _eggD(50, 60, 30);
  return [
    _p(egg),
    _within(egg, [_p(_zig(14, 58, 4, 18, 6.6))]),
  ].join();
}

String _miniChick() =>
    [
      _c(50, 54, 30),
      _dot(39, 48, 3.8),
      _dot(61, 48, 3.8),
      _p('M43 58 L50 67 L57 58 Z'),
      _p('M40 83.6 V93 M60 83.6 V93'),
      _p('M50 24 C45 17 48 10 54 9'),
    ].join();

String _miniBunny() {
  final head = _discD(50, 65, 25);
  const ear = 'M36 48 C27 30 28 8 37 7 C46 8 48 28 46 44 Z';
  return [
    _behind(head, [
      _p(ear),
      _mirror([_p(ear)]),
    ]),
    _p(head),
    _dot(40, 62, 3.6),
    _dot(60, 62, 3.6),
    _dot(50, 73, 3),
  ].join();
}

String _miniTulip() {
  final bloom = _tulip(50, 49, 2.5, 0, petals: false);
  return [
    bloom.svg,
    _p('M50 56.6 V93'),
    _p('M50 90 C34 88 25 77 24 62 C39 64 49 76 50 90 Z'),
  ].join();
}

String _miniButterfly() {
  final half = [
    _p('M50 47 C40 16 9 15 11 38 C12 52 34 57 50 53'),
    _p('M50 57 C36 58 19 66 25 80 C31 91 46 81 50 63'),
  ];
  return [...half, _mirror(half), _p('M50 36 V74')].join();
}

final List<Motif> easterV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile. The generator
  // shuffles them into its twelve places by this order: this one spreads
  // the resurrection pieces down the screen, between the spring ones.
  Motif('easter_nest', MotifTier.large, _nest()),
  Motif('easter_bunny_pair', MotifTier.large, _bunnyPair()),
  Motif('easter_three_crosses', MotifTier.large, _threeCrosses()),
  Motif('easter_egg_basket', MotifTier.large, _eggBasket()),
  Motif('easter_egg_trio', MotifTier.large, _eggTrio()),
  Motif('easter_chicks', MotifTier.large, _chicks()),
  Motif('easter_dove', MotifTier.large, _dove()),
  Motif('easter_draped_cross', MotifTier.large, _drapedCross()),
  Motif('easter_lilies', MotifTier.large, _lilies()),
  Motif('easter_picnic', MotifTier.large, _picnic()),
  Motif('easter_spring_can', MotifTier.large, _wateringCan()),
  Motif('easter_empty_tomb', MotifTier.large, _emptyTomb()),
  // Medium: the resurrection.
  Motif('easter_lamb', MotifTier.medium, _lamb()),
  Motif('easter_palms', MotifTier.medium, _palms()),
  Motif('easter_rolled_stone', MotifTier.medium, _rolledStone()),
  Motif('easter_burial_cloth', MotifTier.medium, _burialCloth()),
  Motif('easter_garden_sunrise', MotifTier.medium, _gardenSunrise()),
  Motif('easter_lily', MotifTier.medium, _lilyStem()),
  // Medium: the spring of the day.
  Motif('easter_bunny', MotifTier.medium, _bunny()),
  Motif('easter_hot_cross_buns', MotifTier.medium, _hotCrossBuns()),
  Motif('easter_bonnet', MotifTier.medium, _bonnet()),
  Motif('easter_foil_egg', MotifTier.medium, _foilEgg()),
  Motif('easter_hunt_pail', MotifTier.medium, _huntPail()),
  Motif('easter_lamb_cake', MotifTier.medium, _lambCake()),
  Motif('easter_butterfly', MotifTier.medium, _bigButterfly()),
  Motif('easter_daffodil', MotifTier.medium, _daffodilStem()),
  Motif('easter_tulips', MotifTier.medium, _tulips()),
  Motif('easter_zigzag_egg', MotifTier.medium, _zigzagEgg()),
  Motif('easter_egg_painting', MotifTier.medium, _eggPainting()),
  // Small.
  Motif('easter_mini_lamb', MotifTier.small, _miniLamb()),
  Motif('easter_mini_dove', MotifTier.small, _miniDove()),
  Motif('easter_mini_egg', MotifTier.small, _miniEgg()),
  Motif('easter_mini_chick', MotifTier.small, _miniChick()),
  Motif('easter_mini_bunny', MotifTier.small, _miniBunny()),
  Motif('easter_mini_tulip', MotifTier.small, _miniTulip()),
  Motif('easter_mini_butterfly', MotifTier.small, _miniButterfly()),
  // In the narrow gaps: tiny eggs, blossoms, new shoots.
  Motif('easter_f_egg', MotifTier.filler, _p(_eggD(50, 60, 30))),
  Motif(
    'easter_f_blossom',
    MotifTier.filler,
    _p(_cloudD(50, 50, 22, 22, 5, 15, turn: -1.57)) + _dot(50, 50, 7),
  ),
  Motif(
    'easter_f_sprout',
    MotifTier.filler,
    _p(
      'M50 92 V56 C28 56 16 44 15 24 C37 24 50 36 50 56 '
      'C50 36 63 24 85 24 C84 44 72 56 50 56',
    ),
  ),
];
