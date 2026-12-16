// Eid, second version (owner 2026-12-10): the day's own drawings, so the
// pattern says Eid at a glance, and reads as the celebration after the
// quiet month (Ramadan keeps the lanterns and crescents; Eid is the party).
// One tile for both Eid al-Fitr and Eid al-Adha. Twelve heroes (a bunch of
// balloons, a pile of presents, a stand of sweets, tea being poured, a
// hand with henna, the family table, fireworks, the front door dressed for
// visitors, the eidi envelope, the new outfit, the fair's big wheel, a box
// of sweets) and round them the smaller things of the day.
//
// Kept respectful: no script or calligraphy of any kind, no faces, no
// animals; one small crescent only (in the fireworks' sky).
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

String _q(double x, double y) => '${_n(x)} ${_n(y)}';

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

/// An oval turned [turn] degrees, as path data (curves only, so it can be
/// turned without a transform).
String _ovalD(double cx, double cy, double rx, double ry, [double turn = 0]) {
  final a = turn * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  String q(double x, double y) => _q(cx + x * c - y * s, cy + x * s + y * c);
  const k = 0.5523;
  return 'M${q(rx, 0)} C${q(rx, ry * k)} ${q(rx * k, ry)} ${q(0, ry)} '
      'C${q(-rx * k, ry)} ${q(-rx, ry * k)} ${q(-rx, 0)} '
      'C${q(-rx, -ry * k)} ${q(-rx * k, -ry)} ${q(0, -ry)} '
      'C${q(rx * k, -ry)} ${q(rx, -ry * k)} ${q(rx, 0)} Z';
}

/// A rectangle turned [turn] degrees about (ox, oy), as path data.
String _turnedRectD(
  double x,
  double y,
  double w,
  double h,
  double turn,
  double ox,
  double oy,
) {
  final a = turn * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  String q(double px, double py) => _q(
    ox + (px - ox) * c - (py - oy) * s,
    oy + (px - ox) * s + (py - oy) * c,
  );
  return 'M${q(x, y)} L${q(x + w, y)} L${q(x + w, y + h)} L${q(x, y + h)} Z';
}

var _clipIds = 0;

/// Draws [back] only outside [front] (path data): whatever stands in front
/// hides the lines behind it, as in a drawing.
String _behind(String front, Iterable<String> back) {
  final id = 'ed${_clipIds++}';
  return '<clipPath id="$id"><path clip-rule="evenodd" '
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
  final id = 'ed${_clipIds++}';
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

/// The path data of motifs.dart's heart: centred on (cx, cy), [s] across.
String _heartD(double cx, double cy, double s) {
  final h = s / 2;
  return 'M${_n(cx)} ${_n(cy + h * 0.8)} '
      'C${_n(cx - h * 1.3)} ${_n(cy - h * 0.1)} ${_n(cx - h * 0.7)} ${_n(cy - h * 1.1)} ${_n(cx)} ${_n(cy - h * 0.45)} '
      'C${_n(cx + h * 0.7)} ${_n(cy - h * 1.1)} ${_n(cx + h * 1.3)} ${_n(cy - h * 0.1)} ${_n(cx)} ${_n(cy + h * 0.8)} Z';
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

/// The point [r] from (cx, cy), [deg] degrees round (0 right, 90 down).
List<double> _polar(double cx, double cy, double r, double deg) {
  final a = deg * math.pi / 180;
  return [cx + r * math.cos(a), cy + r * math.sin(a)];
}

/// A ray of a burst: the line from [r1] to [r2] out of (cx, cy) at [deg].
String _ray(double cx, double cy, double r1, double r2, double deg) {
  final a = _polar(cx, cy, r1, deg);
  final b = _polar(cx, cy, r2, deg);
  return 'M${_q(a[0], a[1])} L${_q(b[0], b[1])}';
}

/// A scalloped ring: [n] round bumps, each [depth] proud of the circle.
String _scallopD(
  double cx,
  double cy,
  double r,
  int n,
  double depth, {
  double turn = 0,
}) {
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final p = _polar(cx, cy, r, turn + i * 360 / n);
    if (i == 0) {
      out.write('M${_q(p[0], p[1])}');
      continue;
    }
    final m = _polar(cx, cy, r + depth * 2, turn + (i - 0.5) * 360 / n);
    out.write(' Q${_q(m[0], m[1])} ${_q(p[0], p[1])}');
  }
  return '$out Z';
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

/// A wisp of steam rising [turns] curls from ([x], [y]), each [h] tall.
String _steam(
  double x,
  double y, {
  double h = 4.3,
  double w = 2.6,
  int turns = 2,
}) {
  final out = StringBuffer('M${_q(x, y)}');
  for (var i = 0; i < turns; i++) {
    out.write(
      ' c${_n(-w)} ${_n(-h * 0.37)} ${_n(w)} ${_n(-h * 0.63)} 0 ${_n(-h)}',
    );
  }
  return _p('$out');
}

/// A box in three-quarter view: its front (x, y, w, h), its top and right
/// side going back by (dx, dy). Its drawing, its whole outline, its front.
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

/// A ribbon bow tied at ([cx], [cy]), [s] across its two loops, with two
/// tails: its drawing, and its solid parts (to hide what it is tied on).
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

/// The point at [t] along a cubic curve, the way it runs there (degrees)
/// and how fast (units per unit of t).
({double x, double y, double angle, double speed}) _onCurve(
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
  return (
    x: f(0),
    y: f(1),
    angle: math.atan2(df(1), df(0)) * 180 / math.pi,
    speed: math.sqrt(df(0) * df(0) + df(1) * df(1)),
  );
}

/// Bunting: a string sagging from [a] to [d] (a cubic through [b], [c])
/// with a pennant hung at each of [at] along it, [half] wide each side and
/// [drop] long; every other pennant holds a dot [dot] big (0: none).
String _bunting(
  List<double> a,
  List<double> b,
  List<double> c,
  List<double> d,
  List<double> at,
  double half,
  double drop, {
  double dot = 0,
  double ends = 0,
}) {
  final out = <String>[
    _p(
      'M${_q(a[0], a[1])} C${_q(b[0], b[1])} ${_q(c[0], c[1])} '
      '${_q(d[0], d[1])}',
    ),
  ];
  for (var i = 0; i < at.length; i++) {
    final m = _onCurve(a, b, c, d, at[i]);
    final dt = half / m.speed;
    final l = _onCurve(a, b, c, d, at[i] - dt);
    final r = _onCurve(a, b, c, d, at[i] + dt);
    final rad = m.angle * math.pi / 180;
    final tipX = m.x - math.sin(rad) * drop;
    final tipY = m.y + math.cos(rad) * drop;
    out.add(_p('M${_q(l.x, l.y)} L${_q(tipX, tipY)} L${_q(r.x, r.y)}'));
    if (dot > 0 && i.isEven) {
      out.add(
        _dot(
          m.x - math.sin(rad) * drop * 0.34,
          m.y + math.cos(rad) * drop * 0.34,
          dot,
        ),
      );
    }
  }
  if (ends > 0) {
    out
      ..add(_c(a[0] - ends * 0.8, a[1] - ends * 0.5, ends))
      ..add(_c(d[0] + ends * 0.8, d[1] - ends * 0.5, ends));
  }
  return out.join();
}

/// A balloon centred on (cx, cy), turned [turn] degrees about its middle:
/// its body, its knot and a shine as path data, and where its string ties.
({String body, String knot, String shine, double kx, double ky}) _balloon(
  double cx,
  double cy,
  double rx,
  double ry, [
  double turn = 0,
]) {
  final a = turn * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  String q(double x, double y) => _q(cx + x * c - y * s, cy + x * s + y * c);
  final k = rx * 0.17, kh = rx * 0.22;
  return (
    body:
        'M${q(0, ry)} C${q(-rx * 0.62, ry * 0.72)} ${q(-rx, ry * 0.2)} '
        '${q(-rx, -ry * 0.18)} C${q(-rx, -ry * 0.68)} ${q(-rx * 0.56, -ry)} '
        '${q(0, -ry)} C${q(rx * 0.56, -ry)} ${q(rx, -ry * 0.68)} '
        '${q(rx, -ry * 0.18)} C${q(rx, ry * 0.2)} ${q(rx * 0.62, ry * 0.72)} '
        '${q(0, ry)} Z',
    knot: 'M${q(0, ry)} L${q(-k, ry + kh)} L${q(k, ry + kh)} Z',
    shine:
        'M${q(-rx * 0.62, -ry * 0.16)} C${q(-rx * 0.62, -ry * 0.46)} '
        '${q(-rx * 0.44, -ry * 0.68)} ${q(-rx * 0.2, -ry * 0.76)}',
    kx: cx - (ry + kh) * s,
    ky: cy + (ry + kh) * c,
  );
}

/// A wrapped sweet centred on (cx, cy), [turn] degrees round: a round
/// middle [r] big and a twist of paper [end] long each side. Its drawing
/// and its solid parts.
({String svg, List<String> fronts}) _candy(
  double cx,
  double cy,
  double turn, {
  double r = 5.2,
  double end = 5.4,
  bool stripe = true,
}) {
  final a = turn * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  String q(double x, double y) => _q(cx + x * c - y * s, cy + x * s + y * c);
  String fan(double d) =>
      'M${q(d * r * 0.94, -r * 0.34)} L${q(d * (r + end), -r * 0.9)} '
      'Q${q(d * (r + end * 0.55), 0)} ${q(d * (r + end), r * 0.9)} '
      'L${q(d * r * 0.94, r * 0.34)}';
  final body = _discD(cx, cy, r);
  return (
    svg:
        [
          _p(body),
          _p(fan(1)),
          _p(fan(-1)),
          if (stripe)
            _p(
              'M${q(-r * 0.3, -r * 0.95)} C${q(r * 0.36, -r * 0.3)} '
              '${q(r * 0.36, r * 0.3)} ${q(-r * 0.3, r * 0.95)}',
            ),
        ].join(),
    fronts: [body, '${fan(1)} Z', '${fan(-1)} Z'],
  );
}

/// A diamond of baklava standing on (bx, by): [w] and [d] half across its
/// top, [h] thick. Its drawing (a nut on top) and its outline.
({String svg, String hull}) _baklava(
  double bx,
  double by, {
  double w = 8,
  double d = 3.8,
  double h = 5.5,
  double nut = 1.1,
}) {
  final hull =
      'M${_q(bx - w, by - h)} L${_q(bx, by - h - d)} L${_q(bx + w, by - h)} '
      'V${_n(by)} L${_q(bx, by + d)} L${_q(bx - w, by)} Z';
  return (
    svg:
        [
          _p(hull),
          _p(
            'M${_q(bx - w, by - h)} L${_q(bx, by - h + d)} L${_q(bx + w, by - h)} '
            'M${_q(bx, by - h + d)} V${_n(by + d)}',
          ),
          if (nut > 0) _dot(bx, by - h, nut),
        ].join(),
    hull: hull,
  );
}

/// A maamoul (a domed, ridged biscuit) standing on (cx, cy), [r] across
/// its half. Its drawing and its outline.
({String svg, String hull}) _maamoul(double cx, double cy, double r) {
  final hull =
      'M${_q(cx - r, cy)} C${_q(cx - r, cy - r * 1.3)} '
      '${_q(cx + r, cy - r * 1.3)} ${_q(cx + r, cy)} '
      'A${_n(r)} ${_n(r * 0.35)} 0 0 1 ${_q(cx - r, cy)} Z';
  return (
    svg:
        [
          _p(hull),
          _p('M${_q(cx, cy - r * 0.975)} V${_n(cy + r * 0.35)}'),
          _p(
            'M${_q(cx, cy - r * 0.975)} C${_q(cx - r * 0.56, cy - r * 0.8)} '
            '${_q(cx - r * 0.64, cy - r * 0.2)} ${_q(cx - r * 0.56, cy + r * 0.29)}',
          ),
          _p(
            'M${_q(cx, cy - r * 0.975)} C${_q(cx + r * 0.56, cy - r * 0.8)} '
            '${_q(cx + r * 0.64, cy - r * 0.2)} ${_q(cx + r * 0.56, cy + r * 0.29)}',
          ),
        ].join(),
    hull: hull,
  );
}

/// A date (the fruit), [turn] degrees round, with its cap and a wrinkle.
String _date(double cx, double cy, double turn, {double rx = 6.5}) {
  final ry = rx * 0.6;
  final a = turn * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  String q(double x, double y) => _q(cx + x * c - y * s, cy + x * s + y * c);
  return [
    _p(_ovalD(cx, cy, rx, ry, turn)),
    _p(
      'M${q(-rx * 0.56, -ry * 0.8)} Q${q(-rx * 0.3, 0)} '
      '${q(-rx * 0.56, ry * 0.8)} M${q(rx * 0.05, -ry * 0.2)} '
      'L${q(rx * 0.5, -ry * 0.2)}',
    ),
  ].join();
}

/// A burst of fireworks at (cx, cy): [n] long rays from [r1] to [r2] each
/// ending in a drop, and a short ray between each pair.
String _burst(
  double cx,
  double cy,
  double r1,
  double r2, {
  int n = 8,
  double drop = 1.7,
  double gap = 3.4,
  double shortFrom = 0.42,
  double shortTo = 0.76,
  double turn = -90,
}) {
  final out = <String>[];
  final d = StringBuffer();
  for (var i = 0; i < n; i++) {
    final a = turn + i * 360 / n;
    d.write('${_ray(cx, cy, r1, r2, a)} ');
    if (drop > 0) {
      final p = _polar(cx, cy, r2 + gap, a);
      out.add(_c(p[0], p[1], drop));
    }
    final b = a + 180 / n;
    d.write(
      '${_ray(cx, cy, r1 + (r2 - r1) * shortFrom, r1 + (r2 - r1) * shortTo, b)} ',
    );
  }
  return _p('$d'.trim()) + out.join();
}

/// A small crescent: the moon [r] big at (cx, cy), opening [toward] degrees.
String _crescentD(double cx, double cy, double r, {double toward = 0}) {
  const half = 50.0;
  final d = r * 0.46;
  final a = _polar(cx, cy, r, toward - half);
  final b = _polar(cx, cy, r, toward + half);
  final o = _polar(cx, cy, d, toward);
  final ri = math.sqrt(
    math.pow(a[0] - o[0], 2).toDouble() + math.pow(a[1] - o[1], 2).toDouble(),
  );
  return 'M${_q(a[0], a[1])} A${_n(r)} ${_n(r)} 0 1 0 ${_q(b[0], b[1])} '
      'A${_n(ri)} ${_n(ri)} 0 1 1 ${_q(a[0], a[1])} Z';
}

/// A small diamond.
String _diamond(double cx, double cy, double r) =>
    'M${_q(cx, cy - r)} L${_q(cx + r * 0.86, cy)} L${_q(cx, cy + r)} '
    'L${_q(cx - r * 0.86, cy)} Z';

// ---- The heroes ----

/// A bunch of balloons tied with a bow: a star on one, a heart in front.
String _balloons() {
  final l = _balloon(27, 37, 14, 17, -22);
  final r = _balloon(73, 37, 14, 17, 22);
  final m = _balloon(50, 24, 14.5, 17.5);
  final h = _heartD(50, 61, 24);
  final bow = _bow(50, 85, 15);
  return [
    // The two at the sides, behind the middle one.
    _behind(m.body, [
      _p(l.body),
      _p(l.knot),
      _p(l.shine),
      _p(r.body),
      _p(r.knot),
      _within(r.body, [
        _g('rotate(22 73 37)', [
          _p('M55 31 C63 35.6 83 35.6 91 31'),
          _p('M55 40.4 C63 45 83 45 91 40.4'),
        ]),
      ]),
    ]),
    _dot(22, 41, 1.2),
    _dot(28.6, 46.4, 1.2),
    _dot(30.4, 36, 1.2),
    // The middle one, a star on it.
    _p(m.body),
    _p(m.knot),
    _p(m.shine),
    _p(_starD(51.5, 25.4, 6.4, inner: 0.5)),
    // The heart in front.
    _behind(h, [_p('M50 ${_n(m.ky)} V62')]),
    _p(h),
    _p('M42.4 58.6 C42.2 55.8 43.8 53.8 46 53.4'),
    _p('M50 70.6 l-1.9 2.8 h3.8 Z'),
    // The strings, gathered in a bow.
    _behindAll(bow.fronts, [
      _p('M${_q(l.kx, l.ky)} C34 68 44 76 50 85'),
      _p('M${_q(r.kx, r.ky)} C66 68 56 76 50 85'),
      _p('M50 73.4 V85'),
    ]),
    bow.svg,
    sparkle(86, 78, 4),
    _c(14, 70, 1.5),
  ].join();
}

/// A pile of presents: a big one with a bow, a round box, a little one on
/// top of it.
String _gifts() {
  final a = _box(8, 56, 38, 34, 11, 5.5);
  final lid = _box(5, 46, 44, 10, 12, 6);
  final bowA = _giftBow(33, 41.6, 34);
  final c = _box(66, 44.5, 18, 10, 6, 3);
  final bowC = _giftBow(78, 42.4, 21);
  const top = 56.0, rim = 63.5, foot = 86.0, cx = 77.0;
  double lidY(double x) =>
      rim + 4.6 * math.sqrt(1 - math.pow((x - cx) / 16, 2).toDouble());
  double footY(double x) =>
      foot + 4.2 * math.sqrt(1 - math.pow((x - cx) / 14.5, 2).toDouble());
  return [
    // The big one.
    _behind(lid.hull, [a.svg, _p('M23.5 56 V90 M30.5 56 V90')]),
    for (final d in [
      [15.7, 66.0],
      [15.7, 80.0],
      [38.2, 66.0],
      [38.2, 80.0],
    ])
      _p(_diamond(d[0], d[1], 2.7)),
    _behindAll(bowA.fronts, [
      lid.svg,
      _p('M23.5 46 V56 M30.5 46 V56 M23.5 46 l12 -6 M30.5 46 l12 -6'),
    ]),
    bowA.svg,
    // The round box.
    _behind(c.hull, [_e(cx, top, 16, 4.6)]),
    _p('M61 $top V$rim A16 4.6 0 0 0 93 $rim V$top'),
    _p(
      'M62.5 ${_n(lidY(62.5))} V$foot A14.5 4.2 0 0 0 91.5 $foot '
      'V${_n(lidY(91.5))}',
    ),
    for (final x in [68.3, 74.1, 79.9, 85.7])
      _p('M$x ${_n(lidY(x))} V${_n(footY(x))}'),
    // The little one on top, and its bow.
    _behindAll(bowC.fronts, [
      c.svg,
      _p('M72.9 44.5 V54.5 M77.1 44.5 V54.5 M72.9 44.5 l6 -3 M77.1 44.5 l6 -3'),
    ]),
    bowC.svg,
    heart(73, 21, 9),
    sparkle(58, 27, 3.8),
    _c(89, 30, 1.5),
  ].join();
}

/// A two-tier stand of sweets: maamoul on top; baklava, maamoul and dates
/// below.
String _sweetsStand() {
  // Front to back, each behind the ones before it.
  final lowFront = [_baklava(50, 79.5), _baklava(30, 77), _baklava(70, 77)];
  final lowBack = [_maamoul(37, 70.5, 7), _maamoul(63, 70.5, 7)];
  final low = [
    for (final b in lowFront) (svg: b.svg, hull: b.hull),
    for (final m in lowBack) (svg: m.svg, hull: m.hull),
  ];
  final high = [
    _maamoul(50, 40.5, 7.5),
    _maamoul(37, 37, 7.5),
    _maamoul(63, 37, 7.5),
  ];
  const post = 'M48 12 H52 V76 H48 Z';
  const highPlate = 'M25 38 A25 6.5 0 0 1 75 38 V41.6 A25 6.5 0 0 1 25 41.6 Z';
  final lowHulls = [for (final s in low) s.hull];
  final highHulls = [for (final s in high) s.hull];
  return [
    // The ring to carry it by, and the post.
    _c(50, 9.4, 3.6),
    _behindAll(
      [...highHulls, highPlate, ...lowHulls],
      [_p('M48 13 V74 M52 13 V74')],
    ),
    // The top plate and what's on it.
    for (var i = 0; i < high.length; i++)
      _behindAll(highHulls.take(i), [high[i].svg]),
    _behindAll([...highHulls, post], [_e(50, 38, 25, 6.5)]),
    _p('M25 38 V41.6 A25 6.5 0 0 0 75 41.6 V38'),
    // The bottom plate and what's on it.
    for (var i = 0; i < low.length; i++)
      _behindAll(lowHulls.take(i), [low[i].svg]),
    _behindAll(lowHulls, [_date(15, 73.5, -14), _date(85, 73.5, 14)]),
    _behindAll(
      [
        ...lowHulls,
        post,
        _ovalD(15, 73.5, 6.5, 3.9, -14),
        _ovalD(85, 73.5, 6.5, 3.9, 14),
      ],
      [_e(50, 74, 43, 10.5)],
    ),
    _p('M7 74 V77.6 A43 10.5 0 0 0 93 77.6 V74'),
    // The foot.
    _p('M41 87.6 C41 90 39 92 35.6 93.4 H64.4 C61 92 59 90 59 87.6'),
    heart(82, 22, 9),
    sparkle(17, 24, 4.6),
    _c(88, 52, 1.4),
  ].join();
}

/// Tea poured from high into a small glass, a second glass waiting, mint
/// on the tray.
String _teaPour() {
  const pot =
      'M-13.44 17.92 C-24.64 10.08 -22.4 -7.84 -10.64 -11.2 H10.64 C22.4 -7.84 24.64 10.08 13.44 17.92 Z';
  const glassA = 'M71.6 62 L73.4 81 H82.6 L84.4 62 Z';
  const glassB = 'M50.2 67 L52.1 87 H61.9 L63.8 67 Z';
  final topA = _ellD(78, 62, 6.4, 2.1);
  final topB = _ellD(57, 67, 6.8, 2.2);
  final leaves = [
    _pointLeafD(40, 85.6, 31.6, 81.4, 1.9),
    _pointLeafD(40.6, 85.4, 34, 89.4, 1.8),
    _pointLeafD(41.4, 85, 46.6, 80.4, 1.8),
  ];
  return [
    // The pot, tipped.
    _g('translate(33 33) rotate(24)', [
      _p(pot),
      _p('M-20.83 0 C-10.08 4.93 10.08 4.93 20.83 0'),
      _p('M-19.71 9.18 C-8.96 13.44 8.96 13.44 19.71 9.18'),
      _dot(-8.96, 6.27, 0.95),
      _dot(0, 7.39, 0.95),
      _dot(8.96, 6.27, 0.95),
      // The spout.
      _p(
        'M19.49 10.08 C28 6.72 26.32 -7.84 34.72 -15.12 L30.91 -18.82 C22.4 -12.32 24.08 -3.36 19.04 -0.9',
      ),
      // The lid.
      _p('M-10.64 -11.2 C-10.08 -20.61 10.08 -20.61 10.64 -11.2'),
      _c(0, -21.17, 2.91),
      // The handle.
      _p('M-20.38 -4.03 C-35.84 -7.84 -35.84 15.12 -19.49 13.89'),
      _p('M-21.73 0.9 C-29.57 -0.67 -29.57 10.3 -21.28 9.63'),
      // The foot.
      _p('M-10.08 17.92 V21.28 H10.08 V17.92'),
    ]),
    // The tea.
    _p('M70.2 31 C76.6 37 78.6 50 78 68.6'),
    // The tray.
    _behindAll([glassA, glassB, topA, topB, ...leaves], [_e(60, 84.5, 33, 7)]),
    _p('M27 84.5 V87.5 A33 7 0 0 0 93 87.5 V84.5'),
    // The glasses.
    _behindAll(
      [glassB, topB],
      [_p(topA), _p('M71.6 62 L73.4 81 H82.6 L84.4 62')],
    ),
    _p('M72.3 69.4 C75 71 81 71 83.7 69.4'),
    _p(topB),
    _p('M50.2 67 L52.1 87 H61.9 L63.8 67'),
    _p('M50.9 74.6 C54 76.3 60 76.3 63.1 74.6'),
    // The mint.
    for (final leaf in leaves) _p(leaf),
    // Steam, and a heart.
    _steam(57, 62.4, h: 4.2),
    heart(86, 20, 10),
    sparkle(12, 66, 4.4),
    _c(91, 44, 1.4),
  ].join();
}

/// An open hand dressed with henna: a flower in the palm, bands on the
/// fingers, bangles at the wrist.
String _hennaHand() {
  // Each: its base, its tip, half its width. The thumb is last.
  const fingers = <List<double>>[
    [35.5, 48, 31, 22, 4.8],
    [45, 46, 44.5, 10.5, 5],
    [54.5, 46, 57.5, 14.5, 4.8],
    [63.2, 50, 70, 29, 4.3],
    [37, 68, 17.5, 46, 5.4],
  ];
  final palm = _rectD(30.7, 42, 37, 38, 11);
  final wrist = _rectD(37.5, 70, 24, 18, 2);
  final band = _rectD(34.5, 81.5, 30, 11, 3);
  // The point [from] along a finger from its tip, and half the way across.
  ({double x, double y, double nx, double ny}) at(List<double> f, double from) {
    final dx = f[0] - f[2], dy = f[1] - f[3];
    final len = math.sqrt(dx * dx + dy * dy);
    return (
      x: f[2] + dx / len * from,
      y: f[3] + dy / len * from,
      nx: -dy / len * f[4],
      ny: dx / len * f[4],
    );
  }

  String across(List<double> f, double from) {
    final m = at(f, from);
    return 'M${_q(m.x + m.nx, m.y + m.ny)} L${_q(m.x - m.nx, m.y - m.ny)}';
  }

  const mx = 49.2, my = 61.0;
  return [
    _g('translate(6.5 1)', [
      _behind(band, [
        _union([
          palm,
          wrist,
          for (final f in fingers) _capD(f[0], f[1], f[2], f[3], f[4]),
        ]),
      ]),
      // The bangles.
      _p(band),
      _p('M34.5 87 H64.5'),
      for (final x in [39.5, 44.5, 49.5, 54.5, 59.5]) ...[
        _dot(x, 84.3, 0.9),
        _dot(x, 89.7, 0.9),
      ],
      // The henna: bands and a dot on every finger.
      for (final f in fingers) ...[
        _p(across(f, 5.6)),
        _p(across(f, 13.4)),
        _dot(at(f, 9.5).x, at(f, 9.5).y, 1),
      ],
      // The flower in the palm.
      _dot(mx, my, 1.3),
      _c(mx, my, 4.2),
      _p(_scallopD(mx, my, 8, 8, 1.5, turn: 22.5)),
      for (var i = 0; i < 8; i++)
        _dot(
          _polar(mx, my, 14.4, i * 45.0)[0],
          _polar(mx, my, 14.4, i * 45.0)[1],
          0.95,
        ),
    ]),
    heart(88, 60, 9),
    sparkle(11, 24, 4.4),
    _c(12, 76, 1.4),
  ].join();
}

/// The family table: a cloth, a heap of rice, a jug and a bowl of fruit, a
/// chair at each end and bunting over it.
String _feastTable() {
  const chair =
      'M5 44 a2.2 2.2 0 0 1 4.4 0 V66 H17 V92 H12.8 V70.4 H9.4 V92 H5 Z';
  const mound = 'M38 57.4 C38.6 45.4 61.4 45.4 62 57.4 Z';
  const jug =
      'M26 58 C24 52.5 25.5 46.5 27.6 42.5 H33.4 C35.5 46.5 37 52.5 35 58 Z';
  const dish =
      'M63.6 52 H77.4 C77.4 56.4 75.2 59.2 72.6 59.2 H68.4 C65.8 59.2 63.6 56.4 63.6 52 Z';
  final fruit = [
    _discD(67.2, 49, 3),
    _discD(73.8, 49, 3),
    _discD(70.5, 44.4, 3),
  ];
  return [
    // The bunting.
    _bunting(
      [8, 9],
      [30, 21],
      [70, 21],
      [92, 9],
      [0.13, 0.38, 0.62, 0.87],
      4.6,
      10,
      ends: 1.6,
    ),
    // The chairs.
    _p(chair),
    _mirror([_p(chair)]),
    // The table and its cloth.
    _behindAll([mound, jug, dish], [_p('M21 62 L27 54 H73 L79 62 Z')]),
    _p('M79 62 V75 ${_bumps(79, 75, 21, 75, 8, 1.5, move: false)} V62'),
    heart(50, 68.6, 7),
    _p('M25 78 V92 H29.2 V78 M70.8 78 V92 H75 V78'),
    // The rice.
    _behind(mound, [_e(50, 58, 13.5, 3.3)]),
    _p('M38 57.4 C38.6 45.4 61.4 45.4 62 57.4'),
    _dot(44.6, 53.6, 0.9),
    _dot(50, 51.4, 0.9),
    _dot(55.4, 53.6, 0.9),
    // The jug.
    _p(jug),
    _p('M27.6 42.5 L26.4 39.8 H34.6 L33.4 42.5'),
    _p('M25.4 45.6 C20.4 44.6 20.4 54 25 54'),
    _p('M25.4 50.4 C28 51.8 33 51.8 35.6 50.4'),
    // The fruit.
    _behind(dish, [
      _p(fruit[0]),
      _behind(fruit[0], [_p(fruit[1])]),
      _behindAll([fruit[0], fruit[1]], [_p(fruit[2])]),
    ]),
    _p(dish),
    // Steam, and a heart.
    _steam(46.6, 44, h: 3.6, w: 2.2),
    _steam(53.4, 44, h: 3.6, w: 2.2),
    heart(50, 29.4, 8),
  ].join();
}

/// Fireworks over the night of the feast, and the new moon (the one small
/// crescent in the pattern).
String _fireworks() {
  return [
    // The big one.
    _burst(37, 34, 9, 21),
    sparkle(37, 34, 4.6),
    _p('M45 93 C47 82 39 74 38 63'),
    // The flower.
    for (var i = 0; i < 8; i++)
      _p(
        _pointLeafD(
          _polar(75, 53, 5, i * 45.0)[0],
          _polar(75, 53, 5, i * 45.0)[1],
          _polar(75, 53, 16.5, i * 45.0)[0],
          _polar(75, 53, 16.5, i * 45.0)[1],
          1.9,
        ),
      ),
    _dot(75, 53, 1.3),
    _p('M71 93 C69 86 76 80 75.5 73'),
    // The little one.
    _p(
      [for (var i = 0; i < 8; i++) _ray(19, 71, 5.4, 10.4, i * 45.0)].join(' '),
    ),
    _c(19, 71, 1.8),
    _p('M14 93 C15 90 18 87.6 18.6 85'),
    // The new moon, and stars.
    _p(_crescentD(85, 17, 6.6, toward: -25)),
    sparkle(64, 13, 3.8),
    _c(10, 46, 1.4),
    sparkle(57, 80, 3.4),
  ].join();
}

/// The front door dressed for visitors: bunting over it, a star on it, a
/// plant, and a present left with two balloons.
String _door() {
  final gift = _box(74, 80, 12, 10, 5, 2.5);
  final bow = _giftBow(82.5, 77.8, 14);
  final b1 = _balloon(78.5, 50, 8, 10, -10);
  final b2 = _balloon(86, 28, 7.4, 9.4, 14);
  final leaves = [
    _pointLeafD(13, 73, 13, 53, 2.2),
    _pointLeafD(12, 73, 5.6, 60, 1.9),
    _pointLeafD(14, 73, 20, 61, 1.9),
  ];
  return [
    // The bunting.
    _bunting(
      [14, 7],
      [30, 17],
      [60, 17],
      [76, 7],
      [0.14, 0.38, 0.62, 0.86],
      4.2,
      8.6,
      ends: 1.5,
    ),
    // The frame and the fanlight.
    _p('M24 90 V26 H66 V90'),
    _p('M28.4 90 V30.4 H61.6 V90'),
    _p('M28.4 40 H61.6 M39.5 30.4 V40 M50.5 30.4 V40'),
    // The door: two panels, a star hung on it.
    _r(33, 45, 22, 22, 2),
    _r(33, 72, 22, 13.6, 2),
    _p('M44 45 V51.6'),
    _p(_starD(44, 58, 6.2, inner: 0.5)),
    _dot(58.3, 69.4, 1.3),
    // The step.
    _p('M19 90 H71 V94.4 H19 Z'),
    // The plant.
    _behindAll([leaves[1], leaves[2]], [_p(leaves[0])]),
    _p(leaves[1]),
    _p(leaves[2]),
    _p('M6.8 73 H19.2 V76.8 H6.8 Z M8 76.8 L9.2 90 H16.8 L18 76.8'),
    // The present, and its balloons.
    _behindAll(bow.fronts, [
      gift.svg,
      _p('M78.6 80 V90 M82.4 80 V90'),
      _behind(b1.body, [_p('M${_q(b2.kx, b2.ky)} L82.5 77.8')]),
      _p('M${_q(b1.kx, b1.ky)} L82.5 77.8'),
    ]),
    bow.svg,
    _behind(b1.body, [_p(b2.body), _p(b2.knot), _p(b2.shine)]),
    _p(b1.body),
    _p(b1.knot),
    _p(b1.shine),
    heart(79.6, 51, 6),
    sparkle(9, 40, 3.6),
  ].join();
}

/// Eidi: an open envelope of notes, coins beside it.
String _eidi() {
  final env = _rectD(14, 48, 56, 38, 3);
  final noteA = _turnedRectD(21, 14, 30, 46, -10, 36, 54);
  final noteB = _turnedRectD(36, 17, 30, 46, 9, 51, 56);
  const top = 70.0, foot = 82.6;
  return [
    // The notes.
    _behind(env, [
      _p(noteA),
      _p(_turnedRectD(25.2, 18.2, 21.6, 40, -10, 36, 54)),
      _g('rotate(-10 36 54)', [_c(36, 32, 4.6)]),
      _behind(noteA, [
        _p(noteB),
        _p(_turnedRectD(40.2, 21.2, 21.6, 40, 9, 51, 56)),
        _g('rotate(9 51 56)', [_c(51, 35, 4.6)]),
        // The flap, open.
        _behind(noteB, [_p('M14.6 50 L42 29 L69.4 50')]),
      ]),
    ]),
    // The envelope.
    _p(env),
    _behind(_heartD(42, 71, 12), [_p('M15 49.6 L42 71 L69 49.6')]),
    heart(42, 71, 12),
    // The coins.
    _e(84, top, 10, 3.2),
    _p('M74 $top V$foot A10 3.2 0 0 0 94 $foot V$top'),
    _p('M74 74.2 A10 3.2 0 0 0 94 74.2 M74 78.4 A10 3.2 0 0 0 94 78.4'),
    _c(84, 53, 7),
    _p(_starD(84, 53.2, 3.9, inner: 0.5)),
    sparkle(86, 30, 4.4),
    sparkle(9, 34, 4),
  ].join();
}

/// The new outfit on its hanger: an embroidered tunic.
String _outfit() {
  const body =
      'M43 22 L30 26.5 L11 57 L20.5 62.5 L33 43 L25 90 '
      'C40 93.6 60 93.6 75 90 L67 43 L79.5 62.5 L89 57 L70 26.5 L57 22 '
      'C54 27 46 27 43 22 Z';
  return [
    // The hanger's hook.
    _p('M50 25.6 V17 C50 13 56.5 12.6 56.5 8.6 C56.5 4.4 49.4 4.2 48.8 8.4'),
    _p(body),
    // The embroidered front.
    _p('M40.4 23 C42 35 46 45 50 52 C54 45 58 35 59.6 23'),
    _p('M50 26 V41.6'),
    _dot(50, 45.6, 1.1),
    _dot(45.6, 33, 0.9),
    _dot(54.4, 33, 0.9),
    // Cuffs and hem.
    _p('M13.4 53.1 L22.9 58.6 M86.6 53.1 L77.1 58.6'),
    _p('M25.8 85.4 C40 89 60 89 74.2 85.4'),
    for (final d in [
      [38.0, 62.0],
      [62.0, 62.0],
      [50.0, 69.0],
      [37.0, 77.0],
      [63.0, 77.0],
    ])
      _p(_diamond(d[0], d[1], 2.2)),
    sparkle(17, 17, 5),
    heart(82, 17, 9),
  ].join();
}

/// The big wheel at the fair.
String _ferrisWheel() {
  const cx = 50.0, cy = 44.0;
  final pivots = [for (var i = 0; i < 8; i++) _polar(cx, cy, 33, i * 45.0)];
  String car(List<double> p) =>
      'M${_q(p[0] - 4.4, p[1] + 1.6)} H${_n(p[0] + 4.4)} V${_n(p[1] + 5)} '
      'a4.4 4.4 0 0 1 -8.8 0 Z';
  final cars = [for (final p in pivots) car(p)];
  final legs = [_capD(cx, cy, 31, 91, 2.1), _capD(cx, cy, 69, 91, 2.1)];
  final hub = _discD(cx, cy, 5);
  return [
    // The wheel.
    _behindAll(
      [...cars, ...legs, hub],
      [
        _c(cx, cy, 33),
        _c(cx, cy, 26),
        _p(
          [for (var i = 0; i < 8; i++) _ray(cx, cy, 5, 33, i * 45.0)].join(' '),
        ),
      ],
    ),
    // The cars.
    for (final c in cars) _p(c),
    // The legs and the hub.
    _behind(hub, [_union(legs)]),
    _p(hub),
    _dot(cx, cy, 1.4),
    _p('M21 93.2 H79'),
    sparkle(11, 16, 4.4),
    heart(89, 16, 9),
  ].join();
}

/// A box of sweets to take visiting, open, its lid stood behind it.
String _sweetBox() {
  // The box's open top: [u] along its front, [d] back from it.
  List<double> on(double u, double d) => [6 + u + 0.75 * d, 74 - d];
  String round(List<double> c) =>
      _e(c[0], c[1], 5.2, 3) + _dot(c[0], c[1], 0.95);
  String diamond(List<double> c) => _p(
    'M${_q(c[0] - 5.6, c[1])} L${_q(c[0] + 0.6, c[1] - 3.2)} '
    'L${_q(c[0] + 5.6, c[1])} L${_q(c[0] - 0.6, c[1] + 3.2)} Z',
  );
  const columns = [8.4, 22.8, 37.2, 51.6];
  final bow = _bow(56.6, 35.6, 21);
  return [
    // The lid, tied with a bow.
    _p('M24 50 L28 22 H88 L84 50'),
    _p('M28 22 L32 18.4 H92 L88 22 M92 18.4 L88 46.4 L84 50'),
    _behindAll(bow.fronts, [
      _p('M51 50 L55 22 M57.4 50 L61.4 22'),
      _p('M26.3 33.6 H86.3 M25.5 39.6 H85.5'),
    ]),
    bow.svg,
    // The box.
    _p('M6 74 H66 V87 H6 Z M6 74 L24 50 H84 L66 74 M84 50 V63 L66 87'),
    for (var i = 0; i < columns.length; i++) ...[
      i.isEven ? round(on(columns[i], 6.5)) : diamond(on(columns[i], 6.5)),
      i.isEven ? diamond(on(columns[i], 17.5)) : round(on(columns[i], 17.5)),
    ],
    heart(36, 80.6, 7),
    _dot(16, 80.6, 0.95),
    _dot(26, 80.6, 0.95),
    _dot(46, 80.6, 0.95),
    _dot(56, 80.6, 0.95),
    heart(11, 40, 9),
    sparkle(14, 22, 4.4),
    sparkle(90, 73, 3.6),
  ].join();
}

// ---- Medium ----

/// A string of bunting.
String _buntingString() => _bunting(
  [6, 20],
  [30, 50],
  [70, 50],
  [94, 20],
  [0.1, 0.3, 0.5, 0.7, 0.9],
  8,
  21,
  dot: 2.2,
  ends: 2.8,
);

/// A present with a big bow.
String _giftBox() {
  final body = _box(17, 54, 44, 36, 18, 8);
  final lid = _box(13, 42, 52, 12, 20, 9);
  final bow = _giftBow(49, 37.2, 44);
  return [
    _behind(lid.hull, [body.svg]),
    _p('M33 54 V90 M43 54 V90'),
    _dot(25, 65, 2),
    _dot(25, 79, 2),
    _dot(52, 65, 2),
    _dot(52, 79, 2),
    _behindAll(bow.fronts, [
      lid.svg,
      _p('M33 42 V54 M43 42 V54 M33 42 l20 -9 M43 42 l20 -9'),
    ]),
    bow.svg,
  ].join();
}

/// Two balloons, a star on one and a heart on the other.
String _balloonPair() {
  final a = _balloon(34, 33, 18, 22, -12);
  final b = _balloon(69, 39, 16, 19.5, 14);
  return [
    _behind(a.body, [_p(b.body), _p(b.knot)]),
    heart(70.4, 38, 13),
    _p(a.body),
    _p(a.knot),
    _p(a.shine),
    _p(_starD(36.5, 35, 8, inner: 0.5)),
    _p('M${_q(a.kx, a.ky)} C43 68 49 74 51 80 C49 85 45 88 43 93'),
    _p('M${_q(b.kx, b.ky)} C58 70 53 75 51 80 C53 85 57 88 59 93'),
  ].join();
}

/// One burst of fireworks.
String _firework() =>
    [_burst(50, 50, 13, 31, drop: 3.4, gap: 7), _c(50, 50, 4.4)].join();

/// Two sparklers, crossed, and a heart between their sparks.
String _sparklers() {
  String sparks(double x, double y) => _p(
    [
      for (var i = 0; i < 8; i++)
        _ray(x, y, 7.6, i.isEven ? 17.5 : 12.5, -90 + i * 45.0),
    ].join(' '),
  );
  return [
    _p('M37 94 L71 33 M63 94 L29 37'),
    sparks(73, 29.4),
    sparks(27, 33.4),
    _c(73, 29.4, 2.2),
    _c(27, 33.4, 2.2),
    heart(50, 17, 12),
  ].join();
}

/// The cap that goes with the new clothes, its tassel swinging.
String _cap() {
  double band(double x) =>
      68 + 9 * math.sqrt(1 - math.pow((x - 50) / 33.7, 2).toDouble());
  double brim(double x) =>
      78 + 9.6 * math.sqrt(1 - math.pow((x - 50) / 36, 2).toDouble());
  final head = _discD(67.4, 55.4, 3.2);
  const skirt = 'M65 58.4 L62.6 70.4 H72.2 L69.8 58.4 Z';
  return [
    _e(50, 26, 24, 6.6),
    _dot(50, 26, 1.9),
    _p('M26 26 L14 78 A36 9.6 0 0 0 86 78 L74 26'),
    _p('M16.3 68 A33.7 9 0 0 0 83.7 68'),
    for (final x in [23.0, 36.5, 50.0, 63.5, 77.0])
      _dot(x, (band(x) + brim(x)) / 2, 1.9),
    // The tassel.
    _p('M50 26 C56 27 62 29.6 64 32.4 C66.6 39 67.4 46 67.4 52.2'),
    _p(head),
    _behind(head, [_p(skirt)]),
  ].join();
}

/// A carrier of food to share with the neighbours: three dishes stacked
/// under one handle.
String _tiffin() {
  const body = 'M26 31 A24 6.4 0 0 1 74 31 V81 A24 6.4 0 0 1 26 81 Z';
  return [
    // The handle.
    _behind(body, [_p('M35 30 C35 5 65 5 65 30')]),
    // The dishes.
    _e(50, 31, 24, 6.4),
    _p('M26 31 V81 A24 6.4 0 0 0 74 81 V31'),
    _p('M26 47.6 A24 6.4 0 0 0 74 47.6 M26 64.4 A24 6.4 0 0 0 74 64.4'),
    _dot(50, 31, 2),
    heart(50, 62.4, 11),
  ].join();
}

/// Two glasses of something sweet and cold, raised to each other.
String _drinks() {
  final rim = _ellD(0, -20, 11.5, 3.5);
  List<String> one() => [
    // The straw.
    _behind(rim, [_p('M3.4 -6 L-6 -40')]),
    _p(rim),
    _p('M-11.5 -20 L-8.4 22 H8.4 L11.5 -20'),
    _p('M-10.6 -7 C-6 -4 6 -4 10.6 -7'),
    _c(-2.6, 6.4, 2.6),
    _c(3.4, 13.4, 2.2),
  ];
  return [
    _g('translate(31 62) rotate(9)', one()),
    _g('translate(69 62) rotate(-9) scale(-1 1)', one()),
    heart(50, 21, 13),
    _p('M46 39.6 L44.4 34.4 M54 39.6 L55.6 34.4'),
  ].join();
}

/// A tray of dates, an almond in each.
String _dates() {
  // Front to back: where, and how far round.
  const pile = <List<double>>[
    [50, 70, -6],
    [26, 66, 16],
    [74, 66, -16],
    [37, 55, -14],
    [63, 55, 14],
  ];
  final shapes = [for (final d in pile) _ovalD(d[0], d[1], 11.4, 6.6, d[2])];
  String almond(List<double> d) {
    final a = d[2] * math.pi / 180;
    final c = math.cos(a), s = math.sin(a);
    return 'M${_q(d[0] - 5 * c, d[1] - 5 * s)} L${_q(d[0] + 5 * c, d[1] + 5 * s)}';
  }

  return [
    for (var i = 0; i < pile.length; i++)
      _behindAll(shapes.take(i), [_p(shapes[i]), _p(almond(pile[i]))]),
    _behindAll(shapes, [_e(50, 67, 44, 14)]),
    _p('M6 67 V72.6 A44 14 0 0 0 94 72.6 V67'),
    heart(50, 33, 13),
  ].join();
}

/// Two skewers off the grill.
String _skewers() {
  List<String> one() {
    final chunks = [
      _rectD(-28.5, -6.5, 13, 13, 3.4),
      _discD(-4, 0, 6.6),
      _rectD(7.5, -6.5, 13, 13, 3.4),
      _discD(32, 0, 6.6),
    ];
    return [
      _behindAll(chunks, [_p('M-38 0 H45')]),
      _c(-42, 0, 4),
      for (final c in chunks) _p(c),
      _p('M-24.4 -2.6 l4.8 5.2 M11.6 -2.6 l4.8 5.2'),
    ];
  }

  return [
    _g('translate(46 36) rotate(-28)', one()),
    _g('translate(55 66) rotate(-28)', one()),
  ].join();
}

/// A bottle of scent for the morning, cut like a jewel.
String _perfume() =>
    [
      _c(50, 14.6, 6.6),
      _r(42, 22.8, 16, 6, 2),
      _p('M45 28.8 V35 M55 28.8 V35'),
      _p('M38 35 H62 L78 50 V76 L62 91 H38 L22 76 V50 Z'),
      _p('M50 46 L64 63 L50 80 L36 63 Z'),
      sparkle(21, 30, 5.4),
      sparkle(81, 32, 4.4),
    ].join();

/// Two wrapped sweets.
String _candies() {
  final a = _candy(37, 35, -25, r: 12.4, end: 13);
  String q(double x, double y) {
    const t = 18 * math.pi / 180;
    return _q(
      61 + x * math.cos(t) - y * math.sin(t),
      67 + x * math.sin(t) + y * math.cos(t),
    );
  }

  String fan(double d) =>
      'M${q(d * 13, -4.4)} L${q(d * 26, -10.6)} Q${q(d * 20.6, 0)} '
      '${q(d * 26, 10.6)} L${q(d * 13, 4.4)}';
  return [
    a.svg,
    _g('translate(61 67) rotate(18)', [
      _r(-13, -9, 26, 18, 4.4),
      _p('M-5 -9 V9 M5 -9 V9'),
    ]),
    _p(fan(1)),
    _p(fan(-1)),
  ].join();
}

/// A plate of baklava.
String _baklavaPlate() {
  // Front to back.
  final pieces = [
    _baklava(50, 59, w: 15, d: 6.5, h: 9, nut: 1.9),
    _baklava(50, 72, w: 15, d: 6.5, h: 9, nut: 0),
    _baklava(31.5, 64, w: 15, d: 6.5, h: 9, nut: 0),
    _baklava(68.5, 64, w: 15, d: 6.5, h: 9, nut: 0),
  ];
  final hulls = [for (final p in pieces) p.hull];
  return [
    for (var i = 0; i < pieces.length; i++)
      _behindAll(hulls.take(i), [pieces[i].svg]),
    _behindAll(hulls, [_e(50, 69, 43, 13)]),
    _p('M7 69 V74.6 A43 13 0 0 0 93 74.6 V69'),
    heart(50, 28, 12),
  ].join();
}

/// Three biscuits: a stamped one, a star, one with a heart of jam.
String _cookies() =>
    [
      _p(_scallopD(30, 32, 17.6, 10, 1.7)),
      _c(30, 32, 7),
      _dot(30, 32, 1.9),
      _p(_starD(71, 45, 22, inner: 0.56)),
      _dot(71, 45.6, 2),
      _c(42, 75, 17),
      heart(42, 75.6, 15),
    ].join();

/// A pile of coins, and one stood against it.
String _coins() {
  final coin = _discD(73, 66, 18.4);
  return [
    _behind(coin, [
      _e(38, 34, 24, 8),
      _p('M14 34 V76 A24 8 0 0 0 62 76 V34'),
      for (final y in [41.0, 48.0, 55.0, 62.0, 69.0])
        _p('M14 $y A24 8 0 0 0 62 $y'),
    ]),
    _p(coin),
    _p(_starD(73, 66.6, 10.4, inner: 0.5)),
  ].join();
}

/// A new dress for the day.
String _dress() =>
    [
      _p(
        'M41 13 L32 16 L21 30 L32.4 36 L37 30.6 L38.5 46 L17 85 '
        'C38 93 62 93 83 85 L61.5 46 L63 30.6 L67.6 36 L79 30 L68 16 L59 13 '
        'C55 20.6 45 20.6 41 13 Z',
      ),
      _p('M38.5 46 C46 49.6 54 49.6 61.5 46'),
      _p('M20.6 78.4 C39 85.6 61 85.6 79.4 78.4'),
      heart(50, 33.4, 10),
      _dot(50, 60, 1.9),
      _dot(38, 68, 1.9),
      _dot(62, 68, 1.9),
    ].join();

/// Two small glasses of tea on a tray, a heart in the steam.
String _teaGlasses() {
  const a = 'M22 44 L25.4 76 H42.6 L46 44 Z';
  const b = 'M54 49 L57.4 81 H74.6 L78 49 Z';
  final topA = _ellD(34, 44, 12, 4);
  final topB = _ellD(66, 49, 12, 4);
  return [
    _behindAll([a, b, topA, topB], [_e(50, 80, 43, 9.4)]),
    _p('M7 80 V85 A43 9.4 0 0 0 93 85 V80'),
    _p(topA),
    _p('M22 44 L25.4 76 H42.6 L46 44'),
    _p('M23.2 56 C28 59 40 59 44.8 56'),
    _p(topB),
    _p('M54 49 L57.4 81 H74.6 L78 49'),
    _p('M55.2 61 C60 64 72 64 76.8 61'),
    _steam(34, 35, h: 6.4, w: 3.6),
    _steam(66, 40, h: 6.4, w: 3.6),
    heart(50, 20, 14),
  ].join();
}

/// The big pot the feast is cooked in, steaming under its lid.
String _pot() {
  const lid = 'M19 50 C21 35 79 35 81 50 A31 7 0 0 1 19 50 Z';
  final knob = _discD(50, 34, 4.6);
  return [
    // The pot and its two ears.
    _behind(lid, [_e(50, 52, 34, 8)]),
    _p('M16 52 V70 C16 82 29 89 50 89 C71 89 84 82 84 70 V52'),
    _p('M16 58 C5 58 5 71 16 71 M84 58 C95 58 95 71 84 71'),
    heart(50, 73, 13),
    // The lid.
    _behind(knob, [_p(lid)]),
    _p(knob),
    // Steam.
    _steam(33, 27, h: 6.4, w: 3.6),
    _steam(67, 27, h: 6.4, w: 3.6),
  ].join();
}

// ---- Small ----

String _miniBalloon() {
  final b = _balloon(50, 39, 27, 32);
  return [
    _p(b.body),
    _p(b.knot),
    _p('M33 37 C33 27 39 20 47 18.4'),
    _p('M50 77 C45 83 55 89 50 95'),
  ].join();
}

String _miniGift() =>
    [
      _r(17, 50, 66, 40, 4),
      _r(11, 35, 78, 15, 4),
      _p('M50 35 V90'),
      _p(
        'M50 35 C40 16 20 12 22 24 C23 32 40 35 50 35 Z '
        'M50 35 C60 16 80 12 78 24 C77 32 60 35 50 35 Z',
      ),
    ].join();

String _miniCandy() =>
    _g('rotate(-18 50 50)', [_candy(50, 50, 0, r: 19, end: 23).svg]);

String _miniCoin() =>
    [_c(50, 50, 41), _p(_starD(50, 51.6, 23, inner: 0.5))].join();

String _miniTeapot() =>
    [
      _c(48, 23, 5.6),
      _p('M34 86 C18 74 22 49 37 43 C41 33 55 33 59 43 C74 49 78 74 62 86 Z'),
      _p('M73 68 C84 64 82 46 93 40 L88 33 C77 40 79 52 72.4 54'),
      _p('M24.6 53 C4 49 4 79 26 77'),
      _p('M23 65 C36 71 60 71 73 65'),
    ].join();

String _miniFlags() => _bunting(
  [7, 22],
  [28, 40],
  [72, 40],
  [93, 22],
  [0.29, 0.71],
  14.5,
  38,
  ends: 4,
);

String _miniGlass() =>
    [
      _e(50, 30, 27, 8),
      _p('M23 30 L30 88 H70 L77 30'),
      _p('M25.6 52 C36 59 64 59 74.4 52'),
      _p('M50 14 c-6 -3 6 -6 0 -10'),
    ].join();

/// The burst in the narrow gaps.
String _fillerBurst() => _p(
  [for (var i = 0; i < 8; i++) _ray(50, 50, 22, 44, -90 + i * 45.0)].join(' '),
);

final List<Motif> eidV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile.
  Motif('eid_balloon_bunch', MotifTier.large, _balloons()),
  Motif('eid_sweets_stand', MotifTier.large, _sweetsStand()),
  Motif('eid_henna_hand', MotifTier.large, _hennaHand()),
  Motif('eid_gifts', MotifTier.large, _gifts()),
  Motif('eid_tea_pour', MotifTier.large, _teaPour()),
  Motif('eid_feast_table', MotifTier.large, _feastTable()),
  Motif('eid_fireworks', MotifTier.large, _fireworks()),
  Motif('eid_door', MotifTier.large, _door()),
  Motif('eid_eidi', MotifTier.large, _eidi()),
  Motif('eid_outfit', MotifTier.large, _outfit()),
  Motif('eid_ferris_wheel', MotifTier.large, _ferrisWheel()),
  Motif('eid_sweet_box', MotifTier.large, _sweetBox()),
  // Medium.
  Motif('eid_bunting', MotifTier.medium, _buntingString()),
  Motif('eid_gift_box', MotifTier.medium, _giftBox()),
  Motif('eid_balloon_pair', MotifTier.medium, _balloonPair()),
  Motif('eid_firework', MotifTier.medium, _firework()),
  Motif('eid_sparklers', MotifTier.medium, _sparklers()),
  Motif('eid_cap', MotifTier.medium, _cap()),
  Motif('eid_tiffin', MotifTier.medium, _tiffin()),
  Motif('eid_drinks', MotifTier.medium, _drinks()),
  Motif('eid_dates', MotifTier.medium, _dates()),
  Motif('eid_skewers', MotifTier.medium, _skewers()),
  Motif('eid_perfume', MotifTier.medium, _perfume()),
  Motif('eid_candies', MotifTier.medium, _candies()),
  Motif('eid_baklava', MotifTier.medium, _baklavaPlate()),
  Motif('eid_cookies', MotifTier.medium, _cookies()),
  Motif('eid_coins', MotifTier.medium, _coins()),
  Motif('eid_dress', MotifTier.medium, _dress()),
  Motif('eid_tea_glasses', MotifTier.medium, _teaGlasses()),
  Motif('eid_pot', MotifTier.medium, _pot()),
  // Small.
  Motif('eid_mini_balloon', MotifTier.small, _miniBalloon()),
  Motif('eid_mini_gift', MotifTier.small, _miniGift()),
  Motif('eid_mini_candy', MotifTier.small, _miniCandy()),
  Motif('eid_mini_coin', MotifTier.small, _miniCoin()),
  Motif('eid_mini_teapot', MotifTier.small, _miniTeapot()),
  Motif('eid_mini_flags', MotifTier.small, _miniFlags()),
  Motif('eid_mini_glass', MotifTier.small, _miniGlass()),
  // In the narrow gaps: sparks, stars, hearts.
  Motif('eid_f_burst', MotifTier.filler, _fillerBurst()),
  Motif('eid_f_star', MotifTier.filler, _p(_starD(50, 52, 42, inner: 0.5))),
  Motif('eid_f_heart', MotifTier.filler, heart(50, 52, 84)),
];
