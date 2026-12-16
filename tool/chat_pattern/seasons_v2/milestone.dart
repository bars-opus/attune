// Milestone, second version (owner 2026-12-11): the day's own drawings, so
// the pattern says "we made it" at a glance, and works for a birthday too
// (birthdays use this tile). Twelve heroes (the cup, a medal, the flag on
// the summit, a rocket, a birthday cake, balloons, a present bursting
// open, the two of them on the podium, stairs to a star, a laurel wreath,
// a bullseye, the road to the pin) and round them the smaller things of a
// win and of a party.
//
// Same rules as motifs.dart: a 100 x 100 box centred on (50, 50), strokes
// only, one line weight (the renderer sets it), three-quarter views with a
// little depth. The detail in each tier is spaced for the size that tier
// is drawn at (heroes fine, mediums bolder, smalls and fillers plain).
// No digits and no letters anywhere.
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
  final id = 'ms${_clipIds++}';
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
  final id = 'ms${_clipIds++}';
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

/// A balloon's outline round ([cx], [cy]): a little fuller at the top.
String _balloonD(double cx, double cy, double rx, double ry) {
  String q(double x, double y) => '${_n(cx + x * rx)} ${_n(cy + y * ry)}';
  return 'M${q(0, 1)} C${q(-0.6, 0.94)} ${q(-1, 0.4)} ${q(-1, -0.1)} '
      'C${q(-1, -0.62)} ${q(-0.56, -1)} ${q(0, -1)} '
      'C${q(0.56, -1)} ${q(1, -0.62)} ${q(1, -0.1)} '
      'C${q(1, 0.4)} ${q(0.6, 0.94)} ${q(0, 1)} Z';
}

/// The knot under a balloon, from its lowest point ([x], [y]).
String _knot(double x, double y, double s) =>
    _p('M${_n(x)} ${_n(y)} l${_n(-s)} ${_n(s * 1.5)} h${_n(2 * s)} Z');

/// A candle flame standing on ([x], [y]), [h] tall.
String _flameD(double x, double y, double h) {
  final w = h * 0.34;
  return 'M${_n(x)} ${_n(y)} '
      'C${_n(x - w * 1.5)} ${_n(y - h * 0.26)} ${_n(x - w)} ${_n(y - h * 0.66)} '
      '${_n(x)} ${_n(y - h)} '
      'C${_n(x + w)} ${_n(y - h * 0.66)} ${_n(x + w * 1.5)} ${_n(y - h * 0.26)} '
      '${_n(x)} ${_n(y)} Z';
}

/// Short rays round ([cx], [cy]) from [r1] to [r2] out, at each of [at]
/// (degrees).
String _rays(double cx, double cy, double r1, double r2, List<double> at) {
  final out = StringBuffer();
  for (final d in at) {
    final a = d * math.pi / 180;
    out.write(
      'M${_n(cx + r1 * math.cos(a))} ${_n(cy + r1 * math.sin(a))} '
      'L${_n(cx + r2 * math.cos(a))} ${_n(cy + r2 * math.sin(a))} ',
    );
  }
  return _p('$out'.trim());
}

// ---- The heroes ----

/// The cup: two handles, a star, a heart on its plinth.
String _trophy() {
  const bowl = 'M28 17 C28 40 37 52 46 56 H54 C63 52 72 40 72 17';
  final rim = _ellD(50, 17, 22, 4.8);
  final handle = [
    _p('M30 23.6 C15 20.6 10 31 13.6 39 C17 46.6 26 48.4 36 45'),
    _p('M30 29.4 C21.6 27.6 17.6 32.6 19.6 37.4 C21.6 42 27 42.8 34 40.6'),
  ];
  return [
    _behindAll(['$bowl Z', rim], [...handle, _mirror(handle)]),
    _p(rim),
    _p(bowl),
    _p('M34.6 27 C35.6 34.6 38.2 41 42.4 46.4'),
    _p(_starD(52, 35, 8.4)),
    // The stem and the plinth.
    _r(44, 56, 12, 4.8, 2.4),
    _p('M46.6 60.8 C46.6 66 43 69.6 37 72 H63 C57 69.6 53.4 66 53.4 60.8'),
    _p('M34 72 H66 V86 H34 Z'),
    _r(29, 86, 42, 7, 2),
    heart(50, 79.2, 8, filled: true),
    sparkle(12, 12, 5.6),
    sparkle(88, 11, 4.2),
    sparkle(86, 62, 4.6),
    heart(13, 64, 7),
  ].join();
}

/// A medal on its ribbon.
String _medal() {
  const left = 'M20 6 H37 L58.5 38 H41.5 Z';
  const right = 'M80 6 H63 L41.5 38 H58.5 Z';
  final disc = _discD(50, 69, 23.6);
  return [
    _behind(left, [_p(right), _p('M74.3 6 L52.8 38 M68.7 6 L47.2 38')]),
    _p(left),
    _p('M25.7 6 L47.2 38 M31.3 6 L52.8 38'),
    _behind(disc, [_r(45, 38, 10, 10, 2)]),
    _c(50, 69, 23.6),
    _c(50, 69, 18.4),
    _p(_starD(50, 69.8, 11.6)),
    sparkle(14, 48, 5.4),
    sparkle(87, 46, 4.4),
    heart(86, 84, 7),
  ].join();
}

/// The summit: a flag on the peak, and the way up.
String _summit() {
  const front = 'M52 88 L72 52 L94 88 Z';
  return [
    // The flag.
    _p('M44 24 V6'),
    _p('M44 7 C49 4.4 54 9.6 60 7 V18 C54 20.6 49 15.4 44 18'),
    heart(52, 12.8, 6),
    // The big peak, its snow, and the way up it.
    _behind(front, [
      _p('M6 88 L44 24 L82 88'),
      _p('M34.1 40.6 L39 46 L43.6 40.6 L48.6 46.6 L54 41'),
      _p('M48.6 46.6 L52.4 60 L48 71'),
    ]),
    _p(
      'M17 88 C27 80.6 20 73.6 31 67.6 C41 62.6 33 55 39.6 48',
      extra: ' stroke-dasharray="3.2 3.8"',
    ),
    // The peak in front.
    _p('M52 88 L72 52 L94 88'),
    _p('M66.4 62 L70 66.4 L73 62 L76.2 66.4 L78.1 62'),
    _p('M4 88 H96'),
    // The sun and a cloud.
    _c(82, 24, 7),
    _rays(82, 24, 10.6, 14, const [-90, -45, 0, 45, 90, 135, 180, 225]),
    _p('M12 36 H30 a4.5 4.5 0 0 0 0 -9 a9.6 9.6 0 0 0 -18 1 a4 4 0 0 0 0 8 Z'),
  ].join();
}

/// A rocket lifting off, a heart at its window.
String _rocket() {
  final fin = [_p('M34 45 C24 50 20 60 20 73 L34 63.6')];
  return [
    _p('M50 6 C62 16 66 32 66 46 V64 H34 V46 C34 32 38 16 50 6 Z'),
    _p('M39.6 23.6 C46 26.6 54 26.6 60.4 23.6'),
    _c(50, 41, 7.8),
    heart(50, 41.4, 7.4, filled: true),
    _p('M34 56.6 C42 59.6 58 59.6 66 56.6'),
    ...fin,
    _mirror(fin),
    _p('M41 64 L38.6 70 H61.4 L59 64'),
    // The flame.
    _p('M40 70 C38 80 45 86 50 94 C55 86 62 80 60 70'),
    _p('M45.6 70 C45 76.6 48 81 50 85 C52 81 55 76.6 54.4 70'),
    // Smoke.
    _p(_cloudD(21, 86, 12.5, 6, 8, 2)),
    _p(_cloudD(79, 86, 12.5, 6, 8, 2)),
    // Stars.
    sparkle(14, 20, 5.4),
    _p(_starD(84, 16, 5.4)),
    sparkle(87, 62, 3.8),
  ].join();
}

/// A birthday cake: icing running down, three candles lit.
String _birthdayCake() {
  const side = 'M20 44 V72 A30 7 0 0 0 80 72 V44 Z';
  final candles = [
    (x: 35.0, top: 25.0, foot: 42.6),
    (x: 50.0, top: 21.0, foot: 46.0),
    (x: 65.0, top: 25.0, foot: 42.6),
  ];
  return [
    // The plate.
    _behind(side, [_e(50, 75, 41, 9)]),
    _p('M9.4 77.6 C15 91 85 91 90.6 77.6'),
    // The cake.
    _behindAll(
      [
        for (final c in candles)
          _rectD(c.x - 2.8, c.top, 5.6, c.foot - c.top, 1),
      ],
      [_e(50, 44, 30, 7)],
    ),
    _p('M20 44 V72 A30 7 0 0 0 80 72 V44'),
    // The icing.
    _p(
      'M20 60.6 a3.4 3.4 0 0 0 6.8 0 V59 c0 -3 6 -3 6 0 V64.4 '
      'a3.6 3.6 0 0 0 7.2 0 V59 c0 -3 6.4 -3 6.4 0 v2.6 '
      'a3.4 3.4 0 0 0 6.8 0 V59 c0 -3 6.4 -3 6.4 0 V64.4 '
      'a3.6 3.6 0 0 0 7.2 0 V59 c0 -3 6 -3 6 0 v1.6 a3.6 3.6 0 0 0 7.2 0',
    ),
    // The candles.
    for (final c in candles) ...[
      _r(c.x - 2.8, c.top, 5.6, c.foot - c.top, 1),
      _p(
        'M${_n(c.x - 2.8)} ${_n(c.top + 8.4)} l5.6 -3.2 '
        'M${_n(c.x - 2.8)} ${_n(c.top + 14)} l5.6 -3.2',
      ),
      _p('M${_n(c.x)} ${_n(c.top)} v-2'),
      _p(_flameD(c.x, c.top - 2, 10)),
    ],
    sparkle(11, 24, 5.2),
    sparkle(89, 30, 4.4),
    heart(84, 11, 6.4),
  ].join();
}

/// A bunch of balloons, tied with a bow.
String _balloons() {
  final middle = _balloonD(52, 27, 17, 20.5);
  final bow = _bow(50, 79, 21);
  final left = _balloonD(28, 36, 14.5, 17.5);
  final right = _balloonD(75, 38, 14, 17);
  return [
    _behind(middle, [
      _g('rotate(-16 28 36)', [
        _p(left),
        _knot(28, 53.5, 2.2),
        _dot(22.6, 30, 1.4),
        _dot(31, 26, 1.4),
        _dot(20.4, 40.6, 1.4),
        _dot(29, 37.6, 1.4),
        _dot(25, 47, 1.4),
        _p('M17.6 29 C18.2 25.6 20 23 22.8 21.4'),
      ]),
      _g('rotate(16 75 38)', [
        _p(right),
        _knot(75, 55, 2.2),
        _within(right, [
          _p('M58 32.6 C66 36.6 84 36.6 92 32.6'),
          _p('M58 42.6 C66 46.6 84 46.6 92 42.6'),
        ]),
        _p('M80 23.6 C82.6 24.8 84.4 27 85.2 30'),
      ]),
    ]),
    _p(middle),
    _knot(52, 47.5, 2.2),
    _p(_starD(52, 28, 8.2)),
    _p('M40.4 20 C41.6 15.4 44.6 12.2 48.4 10.8'),
    // The strings and the bow.
    _behindAll(bow.fronts, [
      _p('M52 50.8 C53 60 49.4 69 50 79'),
      _p('M33.7 56 C37 64 46 70 50 79'),
      _p('M69.4 57.5 C66 66 54.6 71 50 79'),
    ]),
    bow.svg,
    sparkle(13, 72, 5),
    heart(86, 74, 7),
  ].join();
}

/// A present bursting open: the lid in the air, a star and a heart out.
String _gift() {
  final bow = _bow(11, -5.4, 21, tails: false);
  return [
    // The lid.
    _g('translate(27 31) rotate(-24)', [
      _behindAll(bow.fronts, [
        _p('M-22 0 L0 -8 H44'),
        _p('M-4 0 L18 -8 M4 0 L26 -8'),
      ]),
      _p('M-22 0 H22 V8 H-22 Z'),
      _p('M22 0 L44 -8 V0 L22 8'),
      _p('M-4 0 V8 M4 0 V8'),
      bow.svg,
    ]),
    // The box.
    _p('M18 60 H62 V92 H18 Z'),
    _p('M62 60 L84 52 V84 L62 92'),
    _p('M18 60 L40 52 H84 M40 52 V60'),
    _p('M36 60 V92 M44 60 V92'),
    _p('M70.1 57.05 V89.05 M75.9 54.95 V86.95'),
    _dot(27, 70, 1.5),
    _dot(27, 82, 1.5),
    _dot(53, 70, 1.5),
    _dot(53, 82, 1.5),
    // What flies out.
    _p('M43 47 l-2.4 -5 M51.6 45.6 v-5.6 M60.4 47 l2.4 -5'),
    _p(_starD(79, 22, 9.4)),
    heart(88, 44, 8, filled: true),
    sparkle(71, 40, 4.8),
    _p(_starD(56, 32, 4.2)),
    _p('M70 7 l2.4 3 M93 13 l-3 2.4'),
  ].join();
}

/// The two of them on top of the podium.
String _podium() {
  const one = 'M37 43.6 V40.6 C37 30.6 51 30.6 51 40.6 V43.6 Z';
  const two = 'M49 43.6 V40.6 C49 30.6 63 30.6 63 40.6 V43.6 Z';
  final heads = [_discD(44, 28.4, 4.8), _discD(56, 28.4, 4.8)];
  return [
    // The two of them, side by side, an arm up each.
    _behindAll(heads, [
      _p(one),
      _behind(one, [_p(two)]),
    ]),
    _c(44, 28.4, 4.8),
    _c(56, 28.4, 4.8),
    _p('M38.2 36 L32.6 27 M61.8 36 L67.4 27'),
    heart(50, 14.6, 9),
    // The middle step.
    _behindAll([one, two], [_p('M36 46 L41 41 H69 L64 46')]),
    _p('M36 46 H64 V90 H36 Z'),
    _p('M69 41 V63'),
    _p(_starD(50, 66.6, 9.4)),
    // The side steps.
    _p('M36 60 H10 V90 H36'),
    _p('M10 60 L15 55 H36'),
    _p('M64 68 H90 V90 H64'),
    _p('M64 68 L69 63 H95 L90 68'),
    _p('M95 63 V85 L90 90'),
    heart(23, 75, 9, filled: true),
    heart(77, 79.4, 8, filled: true),
    sparkle(14, 36, 5.2),
    sparkle(86, 42, 4.4),
    _p(_starD(24, 17, 5)),
    _p(_starD(80, 19, 4.4)),
  ].join();
}

/// Stairs climbed, a star at the top.
String _stairs() =>
    [
      _p('M16 92 V80 H31 V68 H46 V56 H61 V44 H90 V92 Z'),
      _p('M8 86 V74 H23 V62 H38 V50 H53 V38 H82 L90 44'),
      _p(
        'M16 92 L8 86 M16 80 L8 74 M31 80 L23 74 M31 68 L23 62 '
        'M46 68 L38 62 M46 56 L38 50 M61 56 L53 50 M61 44 L53 38',
      ),
      heart(72, 70, 13, filled: true),
      // The star.
      _p(_starD(72, 21, 12.4)),
      _rays(72, 21, 12.6, 16.6, const [-54, 18, 162, 234]),
      sparkle(33, 30, 5.2),
      sparkle(47, 13, 4),
      heart(15, 52, 7),
    ].join();

/// A laurel wreath round a star, tied with a bow.
String _laurel() {
  const cx = 50.0, cy = 45.0, vine = 32.0;
  final bow = _bow(cx, 79.6, 26);
  (double, double) at(double degrees, double r) {
    final a = degrees * math.pi / 180;
    return (cx + r * math.cos(a), cy + r * math.sin(a));
  }

  String leaf(double a1, double r1, double a2, double r2, double w) {
    final from = at(a1, r1), to = at(a2, r2);
    return _pointLeafD(from.$1, from.$2, to.$1, to.$2, w);
  }

  const nodes = [112.0, 133.0, 154.0, 175.0, 196.0, 217.0];
  final leaves = [
    for (final a in nodes) leaf(a, vine, a + 21, 43.6, 3.4),
    for (final a in nodes) leaf(a + 9, vine, a + 31, 20.6, 3),
    leaf(238, vine, 257, 33.4, 3.2),
  ];
  final end = at(238, vine);
  final half = [
    _behindAll(leaves, [_p('M50 77 A32 32 0 0 1 ${_n(end.$1)} ${_n(end.$2)}')]),
    for (final d in leaves) _p(d),
  ];
  return [
    _behindAll(bow.fronts, [...half, _mirror(half)]),
    bow.svg,
    _p(_starD(50, 45, 15.6, inner: 0.48)),
    sparkle(50, 13.6, 4.2),
  ].join();
}

/// A bullseye, the arrow dead centre.
String _target() {
  const cx = 44.0, cy = 50.0;
  const tx = 85.0, ty = 12.0;
  final shaft = _capD(cx, cy, tx, ty, 2.8);
  final len = math.sqrt((tx - cx) * (tx - cx) + (ty - cy) * (ty - cy));
  final ux = (tx - cx) / len, uy = (ty - cy) / len;
  final barbs = StringBuffer();
  for (final s in [0.0, 4.8, 9.6]) {
    final x = tx - ux * s, y = ty - uy * s;
    for (final turn in [38.0, -38.0]) {
      final a = turn * math.pi / 180;
      final bx = ux * math.cos(a) - uy * math.sin(a);
      final by = ux * math.sin(a) + uy * math.cos(a);
      barbs.write('M${_n(x)} ${_n(y)} l${_n(bx * 6.6)} ${_n(by * 6.6)} ');
    }
  }
  return [
    // Its legs.
    _p('M29 76 L22 94 M59 76 L66 94 M44 80 V90'),
    _behind(shaft, [_c(cx, cy, 30), _c(cx, cy, 21), _c(cx, cy, 12)]),
    _c(cx, cy, 3.6),
    _p('M${_n(cx)} ${_n(cy)} L${_n(tx)} ${_n(ty)}'),
    _p('$barbs'.trim()),
    sparkle(12, 13, 5.4),
    heart(88, 48, 7),
    _p(_starD(86, 79, 5)),
  ].join();
}

/// The road so far: a signpost by the way, a pin where it leads.
String _road() {
  const pin =
      'M42.6 36 C36.6 29 32.6 24.6 32.6 18.6 a10 10 0 0 1 20 0 '
      'C52.6 24.6 48.6 29 42.6 36 Z';
  const sign = 'M7 50 H26 L32.6 57 L26 64 H7 Z';
  return [
    // The road.
    _behind(pin, [
      _p('M8 94 C22 76 58 76 58 64 C58 55 38 52 40 37'),
      _p('M44 94 C50 84 74 78 74 64 C74 52 46 50 45 37'),
      _p(
        'M26 94 C36 80 66 77 66 64 C66 53.6 42 51 42.5 39',
        extra: ' stroke-dasharray="3.4 4"',
      ),
      // The hills behind.
      _p('M4 44 C12 37 24 36 35 40 M50 40 C62 31 82 32 96 44'),
    ]),
    // The pin.
    _p(pin),
    heart(42.6, 18.8, 8.6, filled: true),
    // The signpost: this way.
    _behind(sign, [_p('M18 46 V79')]),
    _p(sign),
    heart(17, 57.2, 7.6, filled: true),
    _p('M11 79 H25'),
    // A tree, a cloud, a bush.
    _p(_cloudD(86, 56, 6.4, 7.4, 7, 1.6)),
    _p('M86 65 V72 M82 72 H90'),
    _p('M62 20 H80 a4.5 4.5 0 0 0 0 -9 a9.6 9.6 0 0 0 -18 1 a4 4 0 0 0 0 8 Z'),
    _p('M66 92 a6 6 0 0 1 9.6 -6 a6.6 6.6 0 0 1 12 1.4 a4.4 4.4 0 0 1 3.4 4.6'),
    _p('M62 92 H95'),
    sparkle(16, 22, 4.8),
  ].join();
}

// ---- The medium pieces ----

/// A party popper going off.
String _popper() =>
    [
      _g('translate(88 92) rotate(-40)', [
        _p('M-16 -50 L0 0 L16 -50'),
        _e(0, -50, 16, 5.4),
        _p(
          'M-6.4 -20 A6.4 2.2 0 0 0 6.4 -20 '
          'M-11.5 -36 A11.5 3.9 0 0 0 11.5 -36',
        ),
      ]),
      // Streamers.
      _p('M49 45 C41 39 51 31 43 25 C36 19.6 45 13 40 7'),
      _p('M40 58 C30 60 32 48 22 48 C13 48 14 38 7 36'),
      // Confetti.
      _p(_starD(24, 22, 9)),
      heart(62, 23, 12, filled: true),
      _c(29, 37, 3),
      _dot(55, 10, 1.9),
      _dot(14, 58, 1.9),
      _p('M74 15 l-3.4 4 M27 70 l4.4 -2.4'),
    ].join();

/// A party hat with a pompom.
String _partyHat() {
  const cone = 'M22 82 L50 18 L78 82 A28 7 0 0 1 22 82 Z';
  final pom = _cloudD(50, 15, 8.4, 8.4, 8, 1.8);
  return _g('rotate(-10 50 50)', [
    _behind(pom, [
      _p(cone),
      _within(cone, [_p('M10 77 L90 55 M10 59 L90 37 M10 41 L90 19')]),
    ]),
    _p(pom),
    _dot(45, 62.6, 2.1),
    _dot(57, 73, 2.1),
    _dot(52, 45, 2.1),
  ]);
}

/// A winner's rosette.
String _rosette() {
  final frill = _cloudD(50, 37, 26.6, 26.6, 12, 3.2);
  const left = 'M38 54 L24 88 L34.6 86.4 L40 95 L52 62 Z';
  const right = 'M62 54 L76 88 L65.4 86.4 L60 95 L48 62 Z';
  return [
    _behind(frill, [
      _behind(left, [_p(right)]),
      _p(left),
    ]),
    _p(frill),
    for (var i = 0; i < 12; i++)
      _g('rotate(${i * 30} 50 37)', [_p('M68.6 37 H76.6')]),
    _c(50, 37, 18.6),
    _p(_starD(50, 37.6, 10.6, inner: 0.5)),
  ].join();
}

/// A cupcake with one candle.
String _cupcake() {
  final low = _capD(31, 61.6, 69, 61.6, 7.6);
  final mid = _capD(37, 49, 63, 49, 6.6);
  final top = _capD(44.4, 38.4, 55.6, 38.4, 5.6);
  return [
    _behind(low, [
      _p('M28 66 L33.6 93 H66.4 L72 66'),
      _p('M41 66 L43 93 M50 66 V93 M59 66 L57 93'),
      _behind(mid, [
        _p(top),
        _behind(top, [
          _p('M46.6 19 H53.4 V38 H46.6 Z'),
          _p('M46.6 29 l6.8 -4'),
        ]),
      ]),
      _p(mid),
    ]),
    _p(low),
    _p('M50 19 v-2.4'),
    _p(_flameD(50, 16.6, 11)),
    _p('M37.6 61 l3.6 -2 M48.6 63.4 l4 0.8 M59.6 59.4 l3.4 2'),
    _dot(45, 49, 1.7),
    _dot(55.6, 49.6, 1.7),
  ].join();
}

/// The chequered flag.
String _finishFlag() {
  const flag = 'M20 12 C36 2 56 22 84 12 V52 C56 62 36 42 20 52 Z';
  return _g('rotate(5 50 50)', [
    _p('M20 7 V94'),
    _p(flag),
    _within(flag, [
      _p('M36 0 V70 M52 0 V70 M68 0 V70'),
      _p('M20 25.3 C36 15.3 56 35.3 84 25.3 M20 38.7 C36 28.7 56 48.7 84 38.7'),
    ]),
    _dot(28, 15.9, 3.4),
    _dot(60, 21.1, 3.4),
    _dot(44, 31.1, 3.4),
    _dot(76, 34.2, 3.4),
    _dot(28, 42.6, 3.4),
    _dot(60, 47.8, 3.4),
  ]);
}

/// A shooting star.
String _shootingStar() {
  final star = _starD(64, 36, 27, inner: 0.5);
  const turn = 'rotate(14 64 36)';
  return [
    _behind(star, transform: turn, [
      _p('M48 40 C32 50 18 64 11 80'),
      _p('M60 52 C46 62 36 76 31 92'),
      _p('M44 26 C30 30 16 40 7 54'),
    ]),
    _g(turn, [_p(star)]),
    heart(64, 36.6, 12, filled: true),
    sparkle(84, 78, 6.4),
    _c(60, 84, 2.6),
  ].join();
}

/// The list, every line ticked.
String _checklist() {
  final clip = _rectD(37, 7, 26, 13, 3.4);
  return _g('rotate(-6 50 50)', [
    _behind(clip, [_r(19, 14, 62, 80, 6)]),
    _p(clip),
    for (final row in [
      (y: 38.0, to: 71.0),
      (y: 57.0, to: 65.0),
      (y: 76.0, to: 69.0),
    ]) ...[
      _p('M27.6 ${_n(row.y)} l4.8 5.4 l8.6 -10.6'),
      _p('M50 ${_n(row.y + 1)} H${_n(row.to)}'),
    ],
  ]);
}

/// A torch, lit.
String _torch() {
  const flame =
      'M50 45 C34 41 33 24 43.6 12 C44 20 47 23 50 24.6 C49 15 54 8 61 4 '
      'C59.6 14 68 21 66.6 32 C65.6 40 58 45 50 45 Z';
  return [
    _behind(flame, [_e(50, 44, 15, 4.5)]),
    _p(flame),
    _p('M50 41 c-5.6 -2.6 -5.6 -8.6 0 -13 c5.6 4.4 5.6 10.4 0 13 z'),
    _p('M35 44 V51 A15 4.5 0 0 0 65 51 V44'),
    _p('M38.6 54.6 L46 90 C46 93.6 54 93.6 54 90 L61.4 54.6'),
    _p('M41.6 68 C46 70.2 54 70.2 58.4 68'),
  ].join();
}

/// Three birthday candles in their holders.
String _candles() {
  final candles = [
    (x: 26.0, top: 40.0),
    (x: 50.0, top: 27.0),
    (x: 74.0, top: 44.0),
  ];
  return [
    for (final c in candles) ...[
      _p('M${_n(c.x - 6.5)} 84 V${_n(c.top)} H${_n(c.x + 6.5)} V84'),
      _within(_rectD(c.x - 6.5, c.top, 13, 84 - c.top, 0.1), [
        for (var y = c.top + 12; y < 92; y += 13)
          _p('M${_n(c.x - 8)} ${_n(y)} l16 -8'),
      ]),
      _p('M${_n(c.x - 9.6)} 84 h19.2 l-3 9 h-13.2 Z'),
      _p('M${_n(c.x)} ${_n(c.top)} v-3.6'),
      _p(_flameD(c.x, c.top - 3.6, 14)),
    ],
  ].join();
}

/// A present with a big bow.
String _present() {
  final bow = _bow(50, 30, 46, tails: false);
  return [
    _behindAll(bow.fronts, [
      _r(12, 31, 76, 15, 4),
      _p('M43 31 V46 M57 31 V46'),
    ]),
    _r(18, 46, 64, 47, 4),
    _p('M43 46 V93 M57 46 V93'),
    bow.svg,
    _dot(30.5, 61, 2.2),
    _dot(30.5, 79, 2.2),
    _dot(69.5, 61, 2.2),
    _dot(69.5, 79, 2.2),
  ].join();
}

/// A balloon dog.
String _balloonDog() {
  final body = _capD(27, 58, 57, 58, 9);
  final head = _capD(66, 30, 83, 33, 7.4);
  final ear = _capD(62, 23, 57, 11.6, 5.6);
  final farEar = _capD(71.6, 21, 74, 10.6, 5.2);
  final neck = _capD(63, 52, 66, 40, 6.4);
  return [
    _behind(body, [
      _p(_capD(25, 66, 21, 86, 6.8)),
      _p(_capD(60, 66, 64, 86, 6.8)),
      _p(_capD(21, 51, 13, 32, 5)),
      _behind(head, [_p(neck)]),
    ]),
    _p(body),
    _behind(head, [
      _p(ear),
      _behind(ear, [_p(farEar)]),
    ]),
    _p(head),
    _dot(92.6, 34.8, 1.9),
    _dot(11.4, 25.4, 1.7),
  ].join();
}

/// A star trophy on its block.
String _starAward() {
  final star = _starD(50, 37, 31, inner: 0.5);
  return [
    _behind(star, [_p('M45 50 V72 H55 V50')]),
    _p(star),
    _p(_starD(50, 37.6, 15.6, inner: 0.5)),
    _r(27, 72, 46, 21, 4),
    heart(50, 82.8, 11, filled: true),
  ].join();
}

/// A heart medal on its pin ribbon.
String _heartMedal() {
  final ring = _discD(50, 44.6, 3.6);
  return [
    _r(30, 6, 40, 7.6, 3),
    _p('M36 13.6 V33 L50 40.4 L64 33 V13.6'),
    _p('M45.4 13.6 V37.6 M54.6 13.6 V37.6'),
    _p(ring),
    _behind(ring, [_p('M50 44.6 V56.8')]),
    heart(50, 69, 54),
    _p(_starD(50, 68, 10, inner: 0.5)),
  ].join();
}

/// Three stars.
String _starTrio() =>
    [
      _g('rotate(-8 38 58)', [_p(_starD(38, 58, 29, inner: 0.5))]),
      _g('rotate(10 76 28)', [_p(_starD(76, 28, 16, inner: 0.5))]),
      _g('rotate(-14 75 79)', [_p(_starD(75, 79, 11.6, inner: 0.5))]),
      sparkle(28, 17, 7),
    ].join();

/// A ribbon banner under three stars.
String _banner() {
  const band = 'M18 50 C38 40 62 40 82 50 V72 C62 62 38 62 18 72 Z';
  final tail = [_p('M30 58 H5 L11 69 L5 80 H30')];
  return [
    _behind(band, [...tail, _mirror(tail)]),
    _p(band),
    _p('M18 72 L30 80 M82 72 L70 80'),
    heart(50, 55.6, 12, filled: true),
    _dot(32, 58, 2),
    _dot(68, 58, 2),
    _p(_starD(50, 23, 11, inner: 0.5)),
    _p(_starD(25, 33, 6.4, inner: 0.5)),
    _p(_starD(75, 33, 6.4, inner: 0.5)),
  ].join();
}

/// A star balloon on its ribbon.
String _starBalloon() =>
    [
      _g('rotate(-10 50 37)', [
        _p(_starD(50, 37, 32, inner: 0.56)),
        _p('M39 30 C40.6 26 43.6 23 47.4 21.4'),
      ]),
      _p('M50 55 l-3.4 5.4 h6.8 Z'),
      _p('M50 60.4 C43 68 57 76 50 84 C47 88 49 92 53 94'),
    ].join();

// ---- The small pieces ----

String _miniTrophy() =>
    [
      _p('M30 12 H70 V32 C70 48 61 56 50 56 C39 56 30 48 30 32 Z'),
      _p('M30 20 C11 18 12 42 33 43 M70 20 C89 18 88 42 67 43'),
      _p('M50 56 V75'),
      _r(31, 75, 38, 14, 4),
    ].join();

String _miniBalloon() =>
    [
      _p(_balloonD(50, 37, 27, 31)),
      _p('M50 68 l-5 7.6 h10 Z'),
      _p('M50 75.6 C42 82 58 88 50 95'),
      _p('M37 34 C37 26 42 20.6 50 19.6'),
    ].join();

String _miniFlag() =>
    [
      _p('M27 7 V94'),
      _p('M27 11 L85 30.6 L27 50'),
      _dot(44, 30.6, 4),
      _p('M13 94 H43'),
    ].join();

String _miniMedal() {
  final disc = _discD(50, 65, 26);
  return [
    _behind(disc, [_p('M26 6 H44 L50 21 L56 6 H74 L60 46 H40 Z')]),
    _p(disc),
    _p(_starD(50, 66, 14, inner: 0.5)),
  ].join();
}

String _miniCandle() {
  final body = _rectD(36, 40, 28, 54, 5);
  return [
    _p(body),
    _within(body, [_p('M30 68 L70 52 M30 90 L70 74')]),
    _p('M50 40 V33'),
    _p(_flameD(50, 33, 27)),
  ].join();
}

String _miniHat() {
  const cone = 'M18 84 L50 22 L82 84 C70 95 30 95 18 84 Z';
  final pom = _discD(50, 15, 8.6);
  return [
    _behind(pom, [
      _p(cone),
      _within(cone, [_p('M10 70 L90 46')]),
    ]),
    _p(pom),
  ].join();
}

String _miniRocket() =>
    [
      _p('M50 6 C65 20 68 40 66 68 H34 C32 40 35 20 50 6 Z'),
      _c(50, 36, 7.6),
      _p('M33.6 50 L18 70 V82 L34 68 M66.4 50 L82 70 V82 L66 68'),
      _p('M42 76 L50 94 L58 76'),
    ].join();

final List<Motif> milestoneV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile.
  Motif('ms_trophy', MotifTier.large, _trophy()),
  Motif('ms_birthday_cake', MotifTier.large, _birthdayCake()),
  Motif('ms_summit', MotifTier.large, _summit()),
  Motif('ms_balloons', MotifTier.large, _balloons()),
  Motif('ms_medal', MotifTier.large, _medal()),
  Motif('ms_gift', MotifTier.large, _gift()),
  Motif('ms_rocket', MotifTier.large, _rocket()),
  Motif('ms_podium', MotifTier.large, _podium()),
  Motif('ms_laurel', MotifTier.large, _laurel()),
  Motif('ms_stairs', MotifTier.large, _stairs()),
  Motif('ms_target', MotifTier.large, _target()),
  Motif('ms_road', MotifTier.large, _road()),
  // Medium.
  Motif('ms_popper', MotifTier.medium, _popper()),
  Motif('ms_party_hat', MotifTier.medium, _partyHat()),
  Motif('ms_rosette', MotifTier.medium, _rosette()),
  Motif('ms_cupcake', MotifTier.medium, _cupcake()),
  Motif('ms_finish_flag', MotifTier.medium, _finishFlag()),
  Motif('ms_shooting_star', MotifTier.medium, _shootingStar()),
  Motif('ms_checklist', MotifTier.medium, _checklist()),
  Motif('ms_torch', MotifTier.medium, _torch()),
  Motif('ms_candles', MotifTier.medium, _candles()),
  Motif('ms_present', MotifTier.medium, _present()),
  Motif('ms_balloon_dog', MotifTier.medium, _balloonDog()),
  Motif('ms_star_award', MotifTier.medium, _starAward()),
  Motif('ms_heart_medal', MotifTier.medium, _heartMedal()),
  Motif('ms_star_trio', MotifTier.medium, _starTrio()),
  Motif('ms_banner', MotifTier.medium, _banner()),
  Motif('ms_star_balloon', MotifTier.medium, _starBalloon()),
  // Small.
  Motif('ms_mini_trophy', MotifTier.small, _miniTrophy()),
  Motif('ms_mini_balloon', MotifTier.small, _miniBalloon()),
  Motif('ms_mini_flag', MotifTier.small, _miniFlag()),
  Motif('ms_mini_medal', MotifTier.small, _miniMedal()),
  Motif('ms_mini_candle', MotifTier.small, _miniCandle()),
  Motif('ms_mini_hat', MotifTier.small, _miniHat()),
  Motif('ms_mini_rocket', MotifTier.small, _miniRocket()),
  // In the narrow gaps: stars, sparkles, hearts.
  Motif('ms_f_star', MotifTier.filler, _p(_starD(50, 52, 42, inner: 0.5))),
  Motif('ms_f_spark', MotifTier.filler, sparkle(50, 50, 44)),
  Motif('ms_f_heart', MotifTier.filler, heart(50, 52, 84)),
];
