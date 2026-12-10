// Ramadan, second version (owner 2026-12-10): the month's own drawings, so
// the pattern says Ramadan at a glance, and stays calm for a whole month.
// Twelve heroes (a fanous lantern, the crescent hung with a star and a
// lantern, a mosque, a lit window at night, iftar for two, the dallah and
// two cups, tea on a tray, a bowl of dates, the mesaharati's drum, sunset
// over the town, a prayer mat, two lanterns side by side) and round them
// the smaller things of the month.
//
// Kept respectful: no script or calligraphy of any kind, no holy book, no
// people, no animals; the stars are plain geometry.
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

var _clipIds = 0;

/// Draws [back] only outside [front] (path data): whatever stands in front
/// hides the lines behind it, as in a drawing.
String _behind(String front, Iterable<String> back) {
  final id = 'rm${_clipIds++}';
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
    pts.add(_q(cx + rr * math.cos(a), cy + rr * math.sin(a)));
  }
  return 'M${pts.join(' L')} Z';
}

/// A square's path data, [r] from its middle to each corner, its first
/// corner [turn] degrees round.
String _squareD(double cx, double cy, double r, double turn) {
  final pts = <String>[];
  for (var i = 0; i < 4; i++) {
    final a = (turn + i * 90) * math.pi / 180;
    pts.add(_q(cx + r * math.cos(a), cy + r * math.sin(a)));
  }
  return 'M${pts.join(' L')} Z';
}

/// The eight-point star two squares make, as one outline; [at] places a
/// point given across and down from the star's middle (a flat drawing
/// laid in a view).
String _star8D(
  double cx,
  double cy,
  double r, {
  String Function(double x, double y)? at,
}) {
  final place = at ?? _q;
  final pts = <String>[];
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 8;
    final rr = i.isEven ? r : r * 0.7654;
    pts.add(place(cx + rr * math.cos(a), cy + rr * math.sin(a)));
  }
  return 'M${pts.join(' L')} Z';
}

/// The geometric star: two squares laid over each other.
String _twoSquares(double cx, double cy, double r) =>
    _p(_squareD(cx, cy, r, 0)) + _p(_squareD(cx, cy, r, 45));

/// A crescent's path data: the disc of [r] at ([cx], [cy]) less a disc of
/// [cut] whose middle is [off] away, [toward] degrees round (0 is right,
/// 90 is down).
String _crescentD(
  double cx,
  double cy,
  double r, {
  required double cut,
  required double off,
  double toward = -30,
}) {
  final t = toward * math.pi / 180;
  final ux = math.cos(t), uy = math.sin(t);
  final a = (off * off + r * r - cut * cut) / (2 * off);
  final h = math.sqrt(r * r - a * a);
  final x1 = cx + a * ux - h * uy, y1 = cy + a * uy + h * ux;
  final x2 = cx + a * ux + h * uy, y2 = cy + a * uy - h * ux;
  return 'M${_q(x1, y1)} A${_n(r)} ${_n(r)} 0 1 1 ${_q(x2, y2)} '
      'A${_n(cut)} ${_n(cut)} 0 ${a > off ? 1 : 0} 0 ${_q(x1, y1)} Z';
}

/// A tiny crescent as one stroke: a ring open [gap] degrees [toward].
String _arcMoon(
  double cx,
  double cy,
  double r, {
  double toward = -35,
  double gap = 110,
}) {
  final a1 = (toward + gap / 2) * math.pi / 180;
  final a2 = (toward - gap / 2) * math.pi / 180;
  return _p(
    'M${_q(cx + r * math.cos(a1), cy + r * math.sin(a1))} '
    'A${_n(r)} ${_n(r)} 0 1 1 '
    '${_q(cx + r * math.cos(a2), cy + r * math.sin(a2))}',
  );
}

/// A candle flame's path data, [h] tall, centred on ([cx], [cy]).
String _flameD(double cx, double cy, double h) {
  final w = h * 0.3;
  String q(double x, double y) => _q(cx + x * w, cy + y * h);
  return 'M${q(0, -0.5)} C${q(0.9, -0.15)} ${q(1.3, 0.1)} ${q(1, 0.28)} '
      'C${q(0.75, 0.45)} ${q(0.3, 0.5)} ${q(0, 0.5)} '
      'C${q(-0.3, 0.5)} ${q(-0.75, 0.45)} ${q(-1, 0.28)} '
      'C${q(-1.3, 0.1)} ${q(-0.9, -0.15)} ${q(0, -0.5)} Z';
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

/// [n] scallops along the front (lower) half of an ellipse, from its left
/// end to its right, each hanging [depth] proud of it.
String _hemD(double cx, double cy, double rx, double ry, int n, double depth) {
  final out = StringBuffer();
  for (var i = 0; i <= n; i++) {
    final a = math.pi - i * math.pi / n;
    final x = cx + rx * math.cos(a), y = cy + ry * math.sin(a);
    if (i == 0) {
      out.write('M${_q(x, y)}');
      continue;
    }
    final m = math.pi - (i - 0.5) * math.pi / n;
    var nx = ry * math.cos(m), ny = rx * math.sin(m);
    final nl = math.sqrt(nx * nx + ny * ny);
    nx /= nl;
    ny /= nl;
    final b = math.pi - (i - 1) * math.pi / n;
    final px = cx + rx * math.cos(b), py = cy + ry * math.sin(b);
    out.write(
      ' Q${_q((px + x) / 2 + nx * depth * 2, (py + y) / 2 + ny * depth * 2)} '
      '${_q(x, y)}',
    );
  }
  return '$out';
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

/// A polygon with its corners rounded by [r], as path data.
String _roundPolyD(List<List<double>> pts, double r) {
  final out = StringBuffer();
  for (var i = 0; i < pts.length; i++) {
    final p = pts[i];
    final before = pts[(i - 1 + pts.length) % pts.length];
    final after = pts[(i + 1) % pts.length];
    List<double> toward(List<double> q) {
      final dx = q[0] - p[0], dy = q[1] - p[1];
      final len = math.sqrt(dx * dx + dy * dy);
      return [p[0] + dx / len * r, p[1] + dy / len * r];
    }

    final a = toward(before), b = toward(after);
    out.write(
      '${i == 0 ? 'M' : ' L'}${_q(a[0], a[1])} '
      'Q${_q(p[0], p[1])} ${_q(b[0], b[1])}',
    );
  }
  return '$out Z';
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

/// A little hanging lantern (pointed roof, glass, foot), its tip at
/// ([x], [y]) and 22.5 x [s] tall: its drawing.
String _hangLantern(double x, double y, [double s = 1]) {
  String q(double dx, double dy) => _q(x + dx * s, y + dy * s);
  return [
    _p('M${q(0, 0)} L${q(7, 7.5)} L${q(-7, 7.5)} Z'),
    _p('M${q(-5.4, 7.5)} L${q(-4.2, 19.5)} L${q(4.2, 19.5)} L${q(5.4, 7.5)}'),
    _p('M${q(-6, 19.5)} L${q(6, 19.5)} L${q(6, 22.5)} L${q(-6, 22.5)} Z'),
    _p(_flameD(x, y + 13.6 * s, 6.4 * s)),
  ].join();
}

/// A date (the fruit), [turn] degrees round: its outline as path data.
String _dateD(
  double cx,
  double cy,
  double turn, {
  double rx = 8,
  double ry = 4.8,
}) => _ovalD(cx, cy, rx, ry, turn);

/// The marks on a date drawn by [_dateD]: the cap at its stalk end and a
/// wrinkle along it.
String _dateCrease(
  double cx,
  double cy,
  double turn, {
  double rx = 8,
  double ry = 4.8,
}) {
  final a = turn * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  String q(double x, double y) => _q(cx + x * c - y * s, cy + x * s + y * c);
  return _p(
    'M${q(-rx * 0.56, -ry * 0.8)} Q${q(-rx * 0.3, 0)} ${q(-rx * 0.56, ry * 0.8)} '
    'M${q(rx * 0.05, -ry * 0.2)} L${q(rx * 0.5, -ry * 0.2)}',
  );
}

// ---- The heroes ----

/// The fanous: a domed, six-sided lantern with a candle burning in it.
String _fanous() {
  // The roof's fringe hangs in six scallops; the body's edges run up to
  // its cusps.
  const left = 18.0, step = 64 / 6;
  final e1 = left + step, e2 = left + 2 * step;
  final e3 = left + 4 * step, e4 = left + 5 * step;
  return [
    _c(50, 9.6, 3.6),
    // The dome.
    _p('M38.5 31 C38.5 22 46 19.5 50 13.4 C54 19.5 61.5 22 61.5 31 Z'),
    _p('M46 31 C46 25.5 47.4 21.6 50 17.6 C52.6 21.6 54 25.5 54 31'),
    // The roof and its fringe.
    _p('M18 40.5 L38.5 31 H61.5 L82 40.5'),
    _p(_bumps(18, 40.5, 82, 40.5, 6, -2.4)),
    // The glass: three of its six sides.
    _p('M${_q(e1, 40.5)} L32.5 76 L41 79 H59 L67.5 76 L${_q(e4, 40.5)}'),
    _p('M${_q(e2, 40.5)} L41 79 M${_q(e3, 40.5)} L59 79'),
    // The candle.
    _p('M46.6 79 V68.5 H53.4 V79'),
    _p(_flameD(50, 59.4, 11)),
    _p('M50 65 V68.5'),
    // A diamond on each side pane.
    _p('M35.6 53.5 L37.5 58.5 L35.6 63.5 L33.7 58.5 Z'),
    _p('M64.4 53.5 L66.3 58.5 L64.4 63.5 L62.5 58.5 Z'),
    // The foot.
    _p('M32.5 76 L27.5 84.5 H72.5 L67.5 76'),
    _p('M27.5 84.5 V88.6 H72.5 V84.5'),
    _p('M45.5 88.6 L50 94 L54.5 88.6'),
    // Its glow.
    sparkle(12.5, 27, 4.8),
    sparkle(88, 62, 4),
    _c(86, 24, 1.5),
    _c(13, 68, 1.5),
  ].join();
}

/// The crescent, hung with a star, a lantern and a heart.
String _crescentHero() {
  const cx = 46.0, cy = 49.0, r = 39.0, cut = 33.0, off = 16.0, toward = 32.0;
  final t = toward * math.pi / 180;
  final ix = cx + off * math.cos(t), iy = cy + off * math.sin(t);
  // Where the inner curve is, straight above x.
  double roof(double x) => iy - math.sqrt(cut * cut - (x - ix) * (x - ix));
  return [
    _p(_crescentD(cx, cy, r, cut: cut, off: off, toward: toward)),
    // A soft line inside its back.
    _p('M16.6 68 A34.5 34.5 0 0 1 14.2 36.6'),
    // The star.
    _p('M44 ${_n(roof(44))} V41.4'),
    _p(_starD(44, 48.6, 7.4)),
    // The lantern.
    _p('M61 ${_n(roof(61))} V33'),
    _hangLantern(61, 33),
    _p('M61 55.5 V58.4'),
    _dot(61, 59.8, 1.2),
    // The heart.
    _p('M74.5 ${_n(roof(74.5))} V38.4'),
    heart(74.5, 43, 9.4),
    // The night round it.
    sparkle(66, 72, 4),
    _c(78.5, 60, 1.4),
    _c(55, 80.5, 1.4),
    sparkle(89, 14, 4.2),
    _c(92, 80, 1.5),
    _c(10, 12, 1.5),
  ].join();
}

/// A mosque: the dome, two minarets, the door and its windows.
String _mosque() {
  final half = [
    // The minaret.
    _p('M9 90 V46.5 M17 90 V46.5'),
    _r(6.5, 41.5, 13, 5, 1),
    _p('M10 41.5 V31.5 M16 41.5 V31.5'),
    _r(8, 27.5, 10, 4, 1),
    _p('M9.6 27.5 L13 16.6 L16.4 27.5'),
    _p('M13 16.6 V13'),
    _dot(13, 11.4, 1.3),
    _p('M13 54 V60 M13 70 V76'),
    // A small dome on the roof.
    _p('M27 55 C27 47.6 35.5 47.6 35.5 55'),
    // A window.
    _p('M30 83 V73.2 a3.9 3.9 0 0 1 7.8 0 V83 Z'),
  ];
  return [
    ...half,
    _mirror(half),
    // The hall.
    _p('M23 55 H77 V60 H23 Z'),
    _p('M25 60 V90 M75 60 V90'),
    // The dome on its drum.
    _p('M39.4 55 V49 H60.6 V55'),
    _p('M40.4 49 C33 40 42 32 50 22 C58 32 67 40 59.6 49'),
    _p('M50 22 C46 31 44.4 40 45.6 49 M50 22 C54 31 55.6 40 54.4 49'),
    _p('M50 22 V17'),
    _arcMoon(50, 12.6, 4.2, toward: -40),
    // The door.
    _p(
      'M42.5 90 V75.5 C42.5 69 47 66.5 50 63.4 C53 66.5 57.5 69 57.5 75.5 V90',
    ),
    _p('M50 69 V90'),
    _dot(47.4, 80.5, 0.9),
    _dot(52.6, 80.5, 0.9),
    _p('M3 90 H97'),
    // The night.
    sparkle(30.5, 27, 4.4),
    sparkle(71, 34, 3.6),
    _c(76, 17, 1.4),
    _c(26, 40, 1.3),
  ].join();
}

/// A window at night: a star in its arch, the crescent beyond, a lantern.
String _window() =>
    [
      // The arch, outside and in.
      _p('M20 88 V46 C20 30 36 22 50 7 C64 22 80 30 80 46 V88'),
      _p('M26 88 V46.5 C26 34 39 27 50 15.6 C61 27 74 34 74 46.5 V88'),
      _p('M12.5 88 H87.5 V94 H12.5 Z'),
      _p('M26 50 H74'),
      // The star in its head.
      _twoSquares(50, 36, 8.6),
      _dot(50, 36, 1.3),
      _c(34.6, 43.6, 1.6),
      _c(65.4, 43.6, 1.6),
      // The lantern, hung from the bar.
      _p('M38.5 50 V56'),
      _hangLantern(38.5, 56),
      // The crescent and its stars.
      _p(_crescentD(61, 64.5, 9.4, cut: 7.8, off: 4.6, toward: -35)),
      sparkle(54, 80.6, 3.4),
      _c(67.5, 80, 1.2),
      _c(52, 57, 1.2),
    ].join();

/// Iftar for two: a round table with soup, dates, water and two glasses.
String _iftarTable() {
  const jug =
      'M44.5 14 H55.5 L54.6 22 C60.6 27 61.6 36 58.4 44 H41.6 '
      'C38.4 36 39.4 27 45.4 22 Z';
  const glass = 'M27.5 33 L29 45 H36 L37.5 33 Z';
  const glass2 = 'M62.5 33 L64 45 H71 L72.5 33 Z';
  final dates = [
    _dateD(50, 56.6, -8, rx: 4.6, ry: 2.8),
    _dateD(45.4, 60, 12, rx: 4.6, ry: 2.8),
    _dateD(55, 60, -14, rx: 4.6, ry: 2.8),
  ];
  final bowl = [
    _e(24.5, 52.5, 11, 3.9),
    _p('M13.5 52.5 C14.5 61.5 34.5 61.5 35.5 52.5'),
    _steam(19, 45.5, h: 4, w: 2.2),
  ];
  return [
    // The table top, behind what stands on its far side.
    _behindAll([jug, glass, glass2], [_e(50, 50, 43, 17)]),
    _p('M7 50 V53.5 A43 17 0 0 0 93 53.5 V50'),
    // The cloth.
    _p('M7 53.5 V77 M93 53.5 V77'),
    _p(_hemD(50, 77, 43, 13.5, 7, 1.3)),
    _p('M22 71.5 V81 M38.5 75.5 V86.5 M61.5 75.5 V86.5 M78 71.5 V81'),
    // The water jug.
    _p(jug),
    _p('M44.5 14 L41 11.6'),
    _p('M56.4 17.4 C66 16.4 67.4 29.6 60.8 32.4'),
    _p('M40.6 31 C45 33.4 55 33.4 59.4 31'),
    // The glasses.
    _p(glass),
    _p('M28.2 38 H36.8'),
    _p(glass2),
    _p('M63.2 38 H71.8'),
    // The soup.
    ...bowl,
    _mirror(bowl),
    // The dates.
    _behindAll(dates, [_e(50, 61, 11, 3.9)]),
    _p(dates[2]),
    _behind(dates[2], [_p(dates[1])]),
    _behindAll([dates[1], dates[2]], [_p(dates[0])]),
    // The evening.
    _p(_crescentD(17, 21, 7.6, cut: 6.2, off: 3.8, toward: -35)),
    sparkle(29.5, 14, 3.2),
    heart(81, 22.5, 8.4),
    _c(88, 36, 1.3),
  ].join();
}

/// The dallah (the coffee pot) and two little cups.
String _dallah() {
  const cupA = 'M62.5 68.5 C62.5 78 65.5 84 70 84 C74.5 84 77.5 78 77.5 68.5 Z';
  final cup = [
    _e(70, 68.5, 7.5, 2.5),
    _p('M62.5 68.5 C62.5 78 65.5 84 70 84 C74.5 84 77.5 78 77.5 68.5'),
    _p('M66.6 84.4 V86.4 H73.4 V84.4'),
    _p('M63.2 74 C66 76.4 74 76.4 76.8 74'),
  ];
  return [
    // The belly.
    _p('M33 52 C22 57 19 70 25 81 H55 C61 70 58 57 47 52'),
    _p('M33 52 H47'),
    _p('M25 81 L23 86 H57 L55 81'),
    _p('M21.9 66 C30 70.5 50 70.5 58.1 66'),
    _p('M23.4 75 C31 78.6 49 78.6 56.6 75'),
    _dot(31.5, 73, 1.1),
    _dot(40, 73.8, 1.1),
    _dot(48.5, 73, 1.1),
    // The neck, behind the beak.
    _p('M33 52 C31.5 47 30 42 28.6 36 M51.4 36 C51.1 37.2 50.8 38.2 50.6 39'),
    _p('M48.4 47.6 C48 49.2 47.5 50.6 47 52'),
    // The beak.
    _p('M50.6 39 C58 38.5 66 33 73 21 C75.5 33 67 47.5 48.4 47.6'),
    // The rim and the lid.
    _r(27, 32, 26, 4, 1.2),
    _p('M29.6 32 C30 24 36 21.6 40 21.6 C44 21.6 50 24 50.4 32'),
    _p('M40 21.6 V18'),
    _c(40, 15.2, 2.8),
    _p('M40 12.4 V9'),
    // The handle.
    _p('M28.8 37 C9 33 6 60 22.6 64.5'),
    _p('M29.8 41.6 C15 39.5 13 55.5 24.2 59.8'),
    // The cups.
    ...cup,
    _behind(cupA, [
      _g('translate(16.5 -6)', [
        _e(70, 68.5, 7.5, 2.5),
        _p('M62.5 68.5 C62.5 78 65.5 84 70 84 C74.5 84 77.5 78 77.5 68.5'),
        _p('M66.6 84.4 V86.4 H73.4 V84.4'),
        _p('M63.2 74 C66 76.4 74 76.4 76.8 74'),
      ]),
    ]),
    _steam(70, 62.5, h: 4.2),
    _steam(86.5, 56.5, h: 4.2),
    heart(84, 36, 8.6),
    _c(91, 46, 1.3),
  ].join();
}

/// Tea on a tray: the pot and two glasses.
String _teaTray() {
  const pot = 'M29 72 C18 64 20 46 31 42 H45 C56 46 58 64 47 72 Z';
  const glass1 = 'M76 51 L77.8 70 H86.2 L88 51 Z';
  const glass2 = 'M61 62 L62.8 81 H72.2 L74 62 Z';
  final top1 = _ellD(82, 51, 6, 2);
  final top2 = _ellD(67.5, 62, 6.5, 2.1);
  return [
    // The tray.
    _behindAll([pot, glass1, glass2, top1, top2], [_e(50, 72, 44, 13)]),
    _p('M6 72 V75.6 A44 13 0 0 0 94 75.6 V72'),
    // The pot.
    _behindAll(
      [glass2, top2],
      [
        _p(pot),
        _p('M21.6 56 C30 60 46 60 54.4 56'),
        _p('M23.2 64 C31 67.4 45 67.4 52.8 64'),
        // The spout.
        _p('M54.6 60.6 C61 58 60 45 68 38.5 L64.6 35.4 C57 41 58 49 53.6 51'),
      ],
    ),
    _dot(30.5, 62, 1.1),
    _dot(38, 62.8, 1.1),
    _dot(45.5, 62, 1.1),
    // The lid.
    _p('M30.4 42 C32 35 36 31 38 27.4 C40 31 44 35 45.6 42'),
    _c(38, 24.6, 2.8),
    // The handle.
    _p('M22.6 48 C8 44 8 66 23.2 67.4'),
    _p('M21.6 52.6 C14 51 14 62 21.9 62.6'),
    // The glasses.
    _p(top1),
    _p('M76 51 L77.8 70 H86.2 L88 51'),
    _p('M76.8 58 C79.4 59.6 84.6 59.6 87.2 58'),
    _p(top2),
    _p('M61 62 L62.8 81 H72.2 L74 62'),
    _p('M61.8 69.4 C64.6 71 70.4 71 73.2 69.4'),
    // Steam, and a heart.
    _steam(82, 45, h: 4.4),
    heart(82, 26, 9),
    sparkle(13, 30, 4.4),
    _c(58, 22, 1.4),
  ].join();
}

/// A footed bowl heaped with dates.
String _datesBowl() {
  const front =
      'M13 56 A37 9 0 0 0 87 56 C85 73 67 81 50 81 C33 81 15 73 13 56 Z';
  // Front to back: each lies behind the ones before it.
  const pile = <List<double>>[
    [25, 50.5, -20],
    [40.5, 51.5, 10],
    [57, 51, -8],
    [73.5, 50, 22],
    [32.5, 42.5, 16],
    [48.5, 42.5, -6],
    [65, 42, -22],
    [41, 34, -14],
    [57.5, 33.6, 12],
    [49, 25.4, -5],
  ];
  final shapes = [for (final d in pile) _dateD(d[0], d[1], d[2])];
  return [
    // The dates.
    _behind(front, [
      for (var i = 0; i < pile.length; i++)
        _behindAll(shapes.take(i), [
          _p(shapes[i]),
          _dateCrease(pile[i][0], pile[i][1], pile[i][2]),
        ]),
      // The far rim.
      _behindAll(shapes, [_p('M13 56 A37 9 0 0 1 87 56')]),
    ]),
    // The bowl.
    _p('M13 56 A37 9 0 0 0 87 56'),
    _p('M13 56 C15 73 33 81 50 81 C67 81 85 73 87 56'),
    _p('M16.6 66.6 C28 76 72 76 83.4 66.6'),
    for (final d in [
      [30.0, 68.0],
      [40.0, 69.2],
      [50.0, 69.6],
      [60.0, 69.2],
      [70.0, 68.0],
    ])
      _dot(d[0], d[1], 1.1),
    _p('M41 81 C41 85 38 87.5 34 89 H66 C62 87.5 59 85 59 81'),
    // Two that rolled off.
    _p(_dateD(14, 87.5, -14, rx: 7, ry: 4.2)),
    _dateCrease(14, 87.5, -14, rx: 7, ry: 4.2),
    _p(_dateD(85, 87, 16, rx: 7, ry: 4.2)),
    _dateCrease(85, 87, 16, rx: 7, ry: 4.2),
    heart(20, 24, 8.4),
    sparkle(82, 27, 4.4),
    _c(88, 42, 1.4),
    _c(13, 40, 1.3),
  ].join();
}

/// The mesaharati's drum and its stick, under the last of the night.
String _drum() {
  const cx = 46.0, rx = 38.0, ry = 13.5;
  double front(double x, double base) =>
      base + ry * math.sqrt(1 - (x - cx) * (x - cx) / (rx * rx));
  final lacing = StringBuffer();
  for (var i = 0; i <= 8; i++) {
    final x = cx - rx + i * rx / 4;
    lacing.write(
      '${i == 0 ? 'M' : ' L'}${_q(x, front(x, i.isEven ? 51.6 : 69.4))}',
    );
  }
  final top = _ellD(cx, 46, rx, ry);
  final stick = _capD(49, 46, 93, 23, 1.9);
  final head = _discD(49, 46, 4.4);
  return [
    // The skin.
    _behindAll([stick, head], [_p(top)]),
    // The shell and its hoops.
    _p('M8 46 V75 A38 13.5 0 0 0 84 75 V46'),
    _p('M8 51.6 A38 13.5 0 0 0 84 51.6'),
    _p('M8 69.4 A38 13.5 0 0 0 84 69.4'),
    _p('$lacing'),
    // The stick.
    _union([stick, head]),
    // The call before dawn.
    _p(_crescentD(22, 17.5, 9.6, cut: 8, off: 4.8, toward: -35)),
    sparkle(42, 13, 3.6),
    _c(58, 22, 1.4),
    _c(8, 32, 1.4),
    sparkle(92, 50, 4),
  ].join();
}

/// Sunset over the town: time to break the fast.
String _sunset() {
  const blockR = 'M78 76 V68.5 H92 V76 Z';
  double rad(int a) => a * math.pi / 180;
  return [
    // The sun going down, and its rays.
    _behind(blockR, [_p('M16 76 A34 34 0 0 1 84 76')]),
    for (final a in [200, 220, 240, 260, 280, 300, 320, 340])
      _p(
        'M${_q(50 + 39.6 * math.cos(rad(a)), 76 + 39.6 * math.sin(rad(a)))} '
        'L${_q(50 + 46.6 * math.cos(rad(a)), 76 + 46.6 * math.sin(rad(a)))}',
      ),
    // The town against it.
    _p('M21 76 V67 H35 V76'),
    _p('M23.5 67 C23.5 60.6 32.5 60.6 32.5 67'),
    _r(26, 70, 4, 6, 0.6),
    _p('M38 76 V65 H62 V76'),
    _p('M40.5 65 C40.5 52.6 59.5 52.6 59.5 65'),
    _p('M50 55.7 V52'),
    _arcMoon(50, 48.4, 3.4, toward: -40),
    _p('M47 76 V71.6 a3 3 0 0 1 6 0 V76'),
    _p('M67.5 76 V62.5 M74.5 76 V62.5'),
    _r(65.5, 59, 11, 3.5, 0.8),
    _p('M68 59 L71 51.6 L74 59'),
    _p('M71 67 V72'),
    _p('M78 76 V68.5 H92 V76'),
    _r(83, 71, 4, 5, 0.6),
    _p('M3 76 H97'),
    // The water below.
    _p('M15 82.6 H38 M46 82.6 H58 M66 82.6 H86'),
    _p('M30 88.8 H46 M54 88.8 H72'),
    // The first of the night.
    _p(_crescentD(87, 19, 7.6, cut: 6.2, off: 3.8, toward: -35)),
    sparkle(72.5, 12, 3.4),
    sparkle(12, 22, 4),
    _c(28, 12, 1.4),
  ].join();
}

/// A prayer mat laid on the floor: an arch, a lamp, a star, its fringes.
String _prayerMat() {
  // The mat is 40 across and 70 long, laid at a slant: its far-left corner
  // at (54, 12), across running down to the right, its length toward us.
  String at(double x, double y) =>
      _q(54 + x * 0.9 - y * 0.657, 12 + x * 0.5 + y * 0.8);
  String box(double x1, double y1, double x2, double y2) =>
      'M${at(x1, y1)} L${at(x2, y1)} L${at(x2, y2)} L${at(x1, y2)} Z';
  String ring(double x, double y, double r) {
    final p = at(x, y).split(' ');
    return _c(double.parse(p[0]), double.parse(p[1]), r);
  }

  String spot(double x, double y, double r) {
    final p = at(x, y).split(' ');
    return _dot(double.parse(p[0]), double.parse(p[1]), r);
  }

  return [
    _p(box(0, 0, 40, 70)),
    _p(box(4.6, 4.6, 35.4, 65.4)),
    // The arch.
    _p(
      'M${at(9.6, 60.4)} L${at(9.6, 31)} '
      'C${at(9.6, 22)} ${at(16, 19)} ${at(20, 12.4)} '
      'C${at(24, 19)} ${at(30.4, 22)} ${at(30.4, 31)} L${at(30.4, 60.4)} Z',
    ),
    // The lamp hung in it.
    _p('M${at(20, 12.4)} L${at(20, 20)}'),
    _p(
      'M${at(20, 20)} L${at(22.8, 24.6)} L${at(20, 29.2)} L${at(17.2, 24.6)} Z',
    ),
    // The star.
    _p(_star8D(20, 42.6, 7, at: at)),
    spot(20, 42.6, 1.2),
    spot(14.4, 55, 1),
    spot(20, 55, 1),
    spot(25.6, 55, 1),
    ring(9, 10.4, 1.4),
    ring(31, 10.4, 1.4),
    // The fringes.
    for (var x = 2.0; x <= 38; x += 4.5) ...[
      _p('M${at(x, 0)} L${at(x, -4.2)}'),
      _p('M${at(x, 70)} L${at(x, 74.2)}'),
    ],
    sparkle(22, 24, 4.6),
    _c(34, 12, 1.4),
    sparkle(80, 76, 4.2),
    _c(68, 88, 1.4),
  ].join();
}

/// Two lanterns side by side, a heart hung between them.
String _lanternPair() =>
    [
      _p('M6 9 C30 17 70 17 94 9'),
      // The round one.
      _p('M30 13.7 V23.2'),
      _p('M23 28 C23 21.6 37 21.6 37 28 Z'),
      _p('M25.5 28 V31.5 M34.5 28 V31.5'),
      _p('M25.5 31.5 C7 37 9 66 24 70 H36 C51 66 53 37 34.5 31.5 Z'),
      _p('M14 42 C22 45.6 38 45.6 46 42'),
      _p('M14.2 61 C22 64.6 38 64.6 45.8 61'),
      _p(_flameD(30, 53.6, 9.6)),
      _p('M24 70 L22 75 H38 L36 70'),
      _p('M30 75 V79'),
      _p('M27.4 79 H32.6 L34 88 H26 Z'),
      _p('M30 82.6 V88'),
      // The heart.
      _p('M50 15 V28.4'),
      heart(50, 33, 9.4),
      // The square one.
      _p('M70 13.7 V32'),
      _p('M70 32 L83 46 H57 Z'),
      _p('M58.5 46 L61.5 76 H78.5 L81.5 46'),
      _twoSquares(70, 61, 6.6),
      _dot(70, 61, 1.2),
      _p('M61.5 76 L59 81 H81 L78.5 76'),
      _p('M65.6 81 L70 88 L74.4 81'),
      // Their glow.
      sparkle(12.5, 82, 4.2),
      sparkle(91, 30, 3.8),
      _c(89, 68, 1.5),
      _c(53.5, 62, 1.4),
      _c(9, 26, 1.4),
    ].join();

// ---- The medium pieces ----

/// A plain fanous: dome, roof, a flame behind its glass.
String _lantern() =>
    [
      _c(50, 9, 4.2),
      _p('M50 13.2 V17.6'),
      _p('M38.5 30.5 C38.5 22.5 46 22 50 17.6 C54 22 61.5 22.5 61.5 30.5 Z'),
      _p('M38.5 30.5 L23 42 H77 L61.5 30.5'),
      _p('M28 42 L34 77 H66 L72 42'),
      _p('M35.6 48.6 H64.4 L60.8 70.6 H39.2 Z'),
      _p(_flameD(50, 59.6, 12)),
      _p('M34 77 L29 85.5 H71 L66 77'),
      _p('M43.5 85.5 L50 93 L56.5 85.5'),
    ].join();

/// A round lantern: a star cut in it, a tassel under it.
String _globeLantern() =>
    [
      _c(50, 8.6, 4.2),
      _p('M50 12.8 V15.4'),
      _p('M41 23.5 L50 15.4 L59 23.5'),
      _r(41.5, 23.5, 17, 5, 1),
      _p('M43 28.5 C17 33 17 72 42 76.5 M58 76.5 C83 72 83 33 57 28.5'),
      _p('M25.6 42 C36 46.5 64 46.5 74.4 42'),
      _p('M25.4 62 C36 66.5 64 66.5 74.6 62'),
      _p(_star8D(50, 55.4, 6.6)),
      _dot(50, 55.4, 1.5),
      _r(42, 76.5, 16, 4.5, 1),
      _p('M50 81 V85'),
      _p('M46.5 85 H53.5 L55.5 94 H44.5 Z'),
    ].join();

/// Three little lanterns on a string.
String _lanternString() =>
    [
      _p('M5 12 C30 21 70 21 95 12'),
      // A pointed one.
      _p('M22 16.5 V26'),
      _p('M22 26 L32 37 H12 Z'),
      _p('M14.5 37 L17 56 H27 L29.5 37'),
      _dot(22, 46.5, 2.4),
      _p('M17 56 L15 61 H29 L27 56'),
      // A round one.
      _p('M50 18.75 V34'),
      _r(44.5, 34, 11, 4.5, 1),
      _p('M45 38.5 C29 42 29 66 45 69.5 M55 69.5 C71 66 71 42 55 38.5'),
      _p('M45 38.5 C41 48 41 60 45 69.5 M55 38.5 C59 48 59 60 55 69.5'),
      _r(45, 69.5, 10, 4, 1),
      _p('M50 73.5 V80'),
      _dot(50, 83, 2.2),
      // A square one.
      _p('M78 16.5 V32.8'),
      _p('M71 38 C71 31 85 31 85 38 Z'),
      _p('M70.5 38 V62 M85.5 38 V62'),
      _dot(78, 50, 2.4),
      _p('M68.5 62 H87.5 V66.5 H68.5 Z'),
      _p('M74 66.5 L78 72 L82 66.5'),
    ].join();

/// The crescent and a star.
String _moonStar() =>
    [
      _p(_crescentD(43, 54, 37, cut: 31, off: 17, toward: -35)),
      _p(_starD(68, 37, 12)),
      _c(88, 62, 2),
      _c(84, 14, 2),
    ].join();

/// The eight-point star: two squares, a ring at their heart.
String _star8() =>
    [_twoSquares(50, 50, 43), _c(50, 50, 14), sparkle(50, 50, 7)].join();

/// Prayer beads: a loop of beads, a long bead, a tassel.
String _misbaha() {
  const cx = 50.0, cy = 36.0, rx = 29.0, ry = 26.5, r = 3.6;
  final beads = <List<double>>[
    for (var i = 0; i < 17; i++)
      [
        cx + rx * math.cos(math.pi / 2 + i * 2 * math.pi / 17),
        cy + ry * math.sin(math.pi / 2 + i * 2 * math.pi / 17),
      ],
  ];
  String thread(List<double> a, List<double> b, double ra, double rb) {
    final dx = b[0] - a[0], dy = b[1] - a[1];
    final len = math.sqrt(dx * dx + dy * dy);
    return _p(
      'M${_q(a[0] + dx / len * ra, a[1] + dy / len * ra)} '
      'L${_q(b[0] - dx / len * rb, b[1] - dy / len * rb)}',
    );
  }

  return [
    for (var i = 1; i < 17; i++) _c(beads[i][0], beads[i][1], r),
    for (var i = 1; i < 16; i++) thread(beads[i], beads[i + 1], r, r),
    // Where the loop closes.
    _c(beads[0][0], beads[0][1], 4.4),
    thread(beads[16], beads[0], r, 4.4),
    thread(beads[0], beads[1], 4.4, r),
    _e(50, 72.6, 3.4, 5.6),
    _p('M50 78.2 V81.4'),
    _p('M46 81.4 H54 L56.5 94 H43.5 Z'),
    _p('M50 85.6 V94'),
  ].join();
}

/// A bowl of lentil soup, a spoon in it.
String _soup() {
  final spoon = _capD(61, 45, 87, 23, 2.7);
  return [
    _behind(spoon, [_e(50, 46, 38, 10.5)]),
    _p(spoon),
    _p('M12 46 C13 68 30 79 50 79 C70 79 87 68 88 46'),
    _p('M15.6 60 C30 73 70 73 84.4 60'),
    _p('M39 79 L36.5 86 H63.5 L61 79'),
    _dot(36, 47.5, 1.7),
    _dot(45, 44, 1.7),
    _dot(50, 50.5, 1.7),
    _steam(30, 31, h: 7, w: 3.6, turns: 3),
    _steam(45, 29, h: 7, w: 3.6, turns: 3),
  ].join();
}

/// Three samosas on a plate.
String _samosas() {
  final a = _roundPolyD([
    [16, 67],
    [37, 27],
    [56, 65],
  ], 4);
  final b = _roundPolyD([
    [44, 65],
    [64, 25],
    [84, 67],
  ], 4);
  final c = _roundPolyD([
    [28, 83],
    [50, 45],
    [72, 83],
  ], 4);
  return [
    _behindAll([a, b, c], [_e(50, 78, 45, 13)]),
    _behind(c, [
      _p(a),
      _behind(a, [_p(b)]),
    ]),
    _p(c),
    _p('M35.6 75 H64.4'),
    _p('M42.8 75 V80.6 M50 75 V80.6 M57.2 75 V80.6'),
    _dot(50, 58.5, 1.6),
    _dot(45, 66.5, 1.6),
    _dot(55, 66.5, 1.6),
    _dot(35, 43, 1.6),
    _dot(30.5, 52.5, 1.6),
    _dot(66, 41, 1.6),
    _dot(70.5, 50.5, 1.6),
    heart(50.5, 31, 9.4),
  ].join();
}

/// A jug of water and a glass.
String _waterJug() =>
    [
      _p(
        'M16.6 12.6 C21 15 24 16 27 16 H46.5 C46 21 45.6 26 46 30 '
        'C56 42 58 68 50 86 H22 C14 68 16 42 26 30 C26.6 26 25.6 21.6 23.6 19.4 Z',
      ),
      _p('M46.3 20.6 C63 18.6 66 44 53.8 50'),
      _p('M46 27.4 C56 26.4 58 39.5 51.6 43'),
      _p('M17.6 50 C26 54 46 54 54.4 50'),
      _c(29, 65, 2),
      _c(40, 73, 1.7),
      // The glass.
      _p('M64 52 L67 88 H85 L88 52 Z'),
      _p('M65 64 C71 67 81 67 87 64'),
    ].join();

/// A glass of mint tea on its saucer.
String _teaGlass() {
  const glass =
      'M33 28 C34 41 41 45 40 55 C39 63 34 67 36.5 78 H63.5 '
      'C66 67 61 63 60 55 C59 45 66 41 67 28 Z';
  final top = _ellD(50, 28, 17, 4.5);
  final cube = _rectD(70.5, 72.6, 7.4, 6.4, 1);
  return [
    _behindAll([glass, cube], [_e(50, 80, 36, 8.5)]),
    _p('M14 80 V82.6 A36 8.5 0 0 0 86 82.6 V80'),
    _p(cube),
    _p(
      'M33 28 C34 41 41 45 40 55 C39 63 34 67 36.5 78 H63.5 '
      'C66 67 61 63 60 55 C59 45 66 41 67 28',
    ),
    _p(top),
    _p('M34.8 38 C42 41.6 58 41.6 65.2 38'),
    // A mint leaf on its rim.
    _behind(top, [
      _p(_pointLeafD(36, 28.5, 19, 14, 3.6)),
      _p('M33.4 26.3 L24 18.3'),
    ]),
    _steam(51, 20, h: 5.2, w: 3.2),
    heart(66, 12, 9),
  ].join();
}

/// A garland of stars and crescents.
String _garland() {
  String moon(double x, double y) =>
      _p(_crescentD(x, y, 10.5, cut: 8.4, off: 5.4, toward: -10));
  return [
    _p('M5 10 C28 44 72 44 95 10'),
    _p('M15 21.5 V30.6'),
    _p(_starD(15, 41, 10.4)),
    _p('M32.5 32.2 V43'),
    moon(32.5, 53.5),
    _p('M50 35.5 V55.6'),
    _p(_starD(50, 67, 11.4)),
    _p('M67.5 32.2 V43'),
    moon(67.5, 53.5),
    _p('M85 21.5 V30.6'),
    _p(_starD(85, 41, 10.4)),
  ].join();
}

/// A sprig of dates.
String _dateBranch() {
  // Each date: its middle, and how far it leans.
  const dates = <List<double>>[
    [16, 60, 18],
    [33, 72, 10],
    [51, 78, 0],
    [69, 72, -10],
    [85, 58, -18],
  ];
  const bends = <List<double>>[
    [30, 30],
    [40, 40],
    [51, 45],
    [60, 40],
    [70, 30],
  ];
  return [
    _p('M61 5 C57 12 52.6 18 50 26'),
    for (var i = 0; i < dates.length; i++) ...[
      () {
        final d = dates[i];
        final a = d[2] * math.pi / 180;
        final tx = d[0] + 10.5 * math.sin(a), ty = d[1] - 10.5 * math.cos(a);
        return [
          _p('M50 26 Q${_q(bends[i][0], bends[i][1])} ${_q(tx, ty)}'),
          _p(_ovalD(d[0], d[1], 6.5, 10.5, d[2])),
          // The cap at its stalk end (the date drawn lying, then stood up).
          _dateCrease(d[0], d[1], d[2] + 90, rx: 10.5, ry: 6.5),
        ].join();
      }(),
    ],
  ].join();
}

/// Qatayef: little half-moon pancakes, pinched shut, on a plate.
String _qatayef() {
  const r = 20.0, rim = 6.6;
  ({String shape, String svg}) one(double cx, double cy, double turn) {
    final a = turn * math.pi / 180;
    final c = math.cos(a), s = math.sin(a);
    String q(double x, double y) => _q(cx + x * c - y * s, cy + x * s + y * c);
    final shape =
        'M${q(-r, 0)} A${_n(r)} ${_n(r)} 0 0 1 ${q(r, 0)} '
        'Q${q(0, 5)} ${q(-r, 0)} Z';
    final pinches = StringBuffer();
    for (var i = 1; i < 7; i++) {
      final t = math.pi + i * math.pi / 7;
      pinches.write(
        'M${q((r - rim) * math.cos(t), (r - rim) * math.sin(t))} '
        'L${q(r * math.cos(t), r * math.sin(t))} ',
      );
    }
    return (
      shape: shape,
      svg:
          _p(shape) +
          _p(
            'M${q(-r + rim, -0.6)} A${_n(r - rim)} ${_n(r - rim)} 0 0 1 '
            '${q(r - rim, -0.6)}',
          ) +
          _p('$pinches'.trim()),
    );
  }

  final front = one(50, 80, 0);
  final left = one(28.5, 62, -24);
  final right = one(71.5, 62, 24);
  return [
    _behindAll([front.shape, left.shape, right.shape], [_e(50, 77, 45, 13)]),
    front.svg,
    _behind(front.shape, [left.svg, right.svg]),
    sparkle(50, 35, 6),
    _c(34, 28, 2),
    _c(66, 28, 2),
  ].join();
}

/// A mosque's dome, the crescent on its tip.
String _dome() =>
    [
      _arcMoon(50, 10, 5, toward: -40),
      _p('M50 15 V22'),
      _p('M25 62 C10 46 34 36 50 22 C66 36 90 46 75 62'),
      _p('M50 22 C40 36 36 48 38.5 62 M50 22 C60 36 64 48 61.5 62'),
      _r(21, 62, 58, 7.5, 1.5),
      _p('M25 69.5 V90 M75 69.5 V90'),
      _p('M14 90 H86'),
      for (final x in [31.0, 46.0, 61.0])
        _p('M${_n(x)} 84.6 V79.6 a4 4 0 0 1 8 0 V84.6 Z'),
    ].join();

/// The crescent behind a cloud, a star by it.
String _nightCloud() {
  const cloud =
      'M22 86 C9 86 7 70 20 68 C19 55 38 53 42.6 63.6 C48 53 66 55 66.6 66 '
      'C79 62 91 72 85 82 C83 85 80 86 76 86 Z';
  return [
    _behind(cloud, [
      _p(_crescentD(42, 40, 27, cut: 22.5, off: 12.5, toward: -30)),
    ]),
    _p(cloud),
    _p('M34 77 C38 72.6 45 72.6 49 77'),
    _p(_starD(76, 31, 9)),
    _c(88, 50, 2),
    _c(14, 18, 2),
  ].join();
}

/// A minaret.
String _minaret() =>
    [
      _arcMoon(50, 8.4, 4.4, toward: -40),
      _p('M50 12.8 V16.4'),
      _p('M42 30 C42 22 48 21 50 16.4 C52 21 58 22 58 30 Z'),
      _r(38, 30, 24, 5.6, 1.2),
      _p('M42.5 35.6 V52 M57.5 35.6 V52'),
      _p('M50 40.6 V47'),
      _r(35, 52, 30, 6, 1.2),
      _p('M41 58 L39.5 92 M59 58 L60.5 92'),
      _p('M50 64.6 V71'),
      _p('M45.5 92 V83.6 a4.5 4.5 0 0 1 9 0 V92'),
      _p('M31 92 H69'),
      sparkle(22, 30, 5.6),
      sparkle(79, 47, 4.6),
      _c(76, 20, 2),
      _c(24, 62, 2),
    ].join();

/// A doorway's arch, a lantern hung in it.
String _arch() =>
    [
      _p('M19 92 V56 C7 34 24 10 50 10 C76 10 93 34 81 56 V92'),
      _p('M31 92 V56 C22 40 32 23 50 23 C68 23 78 40 69 56 V92'),
      _p('M19 56 H31 M69 56 H81'),
      _p('M10 92 H90'),
      _c(50, 16.5, 2),
      _c(30.5, 23, 2),
      _c(69.5, 23, 2),
      _c(21.4, 40, 2),
      _c(78.6, 40, 2),
      _p('M50 23 V33'),
      _hangLantern(50, 33, 1.5),
      _p('M50 66.75 V72'),
      _dot(50, 74.4, 2),
    ].join();

/// The month on the calendar: a crescent and a star on its page.
String _calendar() {
  final ringL = _capD(33, 9, 33, 24, 3);
  final ringR = _capD(67, 9, 67, 24, 3);
  return [
    _behindAll([ringL, ringR], [_r(13, 17, 74, 74, 8)]),
    _p(ringL),
    _p(ringR),
    _p('M13 36 H87'),
    _p(_crescentD(45, 63.5, 18, cut: 14.6, off: 9, toward: -30)),
    _p(_starD(58.5, 57, 6.4)),
    _dot(50, 27, 1.8),
  ].join();
}

// ---- The small pieces ----

String _miniLantern() =>
    [
      _p('M50 5 V15'),
      _p('M50 15 L24 37 H76 Z'),
      _p('M30 37 L36 81 H64 L70 37'),
      _dot(50, 59, 6.4),
      _p('M36 81 L29 93 H71 L64 81'),
    ].join();

String _miniCrescent() =>
    [
      _p(_crescentD(43, 51, 39, cut: 33, off: 19, toward: -30)),
      _dot(70, 36, 6),
    ].join();

String _miniStar8() => [_p(_star8D(50, 50, 44)), _dot(50, 50, 6.4)].join();

String _miniDome() =>
    [
      _dot(50, 8, 5),
      _p('M50 12 V24'),
      _p('M19 72 C5 52 34 42 50 24 C66 42 95 52 81 72'),
      _r(12, 72, 76, 17, 3),
    ].join();

String _miniMinaret() =>
    [
      _p('M39 36 V25 L50 6 L61 25 V36'),
      _r(28, 36, 44, 12, 3),
      _p('M36 48 V92 M64 48 V92'),
      _p('M24 92 H76'),
      _dot(50, 68, 5.6),
    ].join();

String _miniBeads() =>
    [
      for (var i = 1; i < 11; i++)
        _dot(
          50 + 30 * math.cos(math.pi / 2 + i * 2 * math.pi / 11),
          38 + 28 * math.sin(math.pi / 2 + i * 2 * math.pi / 11),
          5.4,
        ),
      _p('M50 62 V78'),
      _p('M42 78 H58 L62 94 H38 Z'),
    ].join();

String _miniStar() =>
    [_p('M50 5 V19'), _p(_starD(50, 58, 39, inner: 0.5))].join();

final List<Motif> ramadanV2Motifs = [
  // Heroes: twelve, so each is drawn once in the tile.
  Motif('ramadan_fanous', MotifTier.large, _fanous()),
  Motif('ramadan_crescent', MotifTier.large, _crescentHero()),
  Motif('ramadan_mosque', MotifTier.large, _mosque()),
  Motif('ramadan_iftar_table', MotifTier.large, _iftarTable()),
  Motif('ramadan_dates_bowl', MotifTier.large, _datesBowl()),
  Motif('ramadan_window', MotifTier.large, _window()),
  Motif('ramadan_dallah', MotifTier.large, _dallah()),
  Motif('ramadan_drum', MotifTier.large, _drum()),
  Motif('ramadan_lantern_pair', MotifTier.large, _lanternPair()),
  Motif('ramadan_sunset', MotifTier.large, _sunset()),
  Motif('ramadan_prayer_mat', MotifTier.large, _prayerMat()),
  Motif('ramadan_tea_tray', MotifTier.large, _teaTray()),
  // Medium.
  Motif('ramadan_lantern', MotifTier.medium, _lantern()),
  Motif('ramadan_moon_star', MotifTier.medium, _moonStar()),
  Motif('ramadan_misbaha', MotifTier.medium, _misbaha()),
  Motif('ramadan_date_branch', MotifTier.medium, _dateBranch()),
  Motif('ramadan_star8', MotifTier.medium, _star8()),
  Motif('ramadan_globe_lantern', MotifTier.medium, _globeLantern()),
  Motif('ramadan_tea_glass', MotifTier.medium, _teaGlass()),
  Motif('ramadan_dome', MotifTier.medium, _dome()),
  Motif('ramadan_garland', MotifTier.medium, _garland()),
  Motif('ramadan_soup', MotifTier.medium, _soup()),
  Motif('ramadan_samosas', MotifTier.medium, _samosas()),
  Motif('ramadan_lantern_string', MotifTier.medium, _lanternString()),
  Motif('ramadan_water_jug', MotifTier.medium, _waterJug()),
  Motif('ramadan_night_cloud', MotifTier.medium, _nightCloud()),
  Motif('ramadan_qatayef', MotifTier.medium, _qatayef()),
  Motif('ramadan_minaret', MotifTier.medium, _minaret()),
  Motif('ramadan_arch', MotifTier.medium, _arch()),
  Motif('ramadan_calendar', MotifTier.medium, _calendar()),
  // Small.
  Motif('ramadan_mini_lantern', MotifTier.small, _miniLantern()),
  Motif('ramadan_mini_crescent', MotifTier.small, _miniCrescent()),
  Motif('ramadan_mini_star8', MotifTier.small, _miniStar8()),
  Motif('ramadan_mini_dome', MotifTier.small, _miniDome()),
  Motif('ramadan_mini_minaret', MotifTier.small, _miniMinaret()),
  Motif('ramadan_mini_beads', MotifTier.small, _miniBeads()),
  Motif('ramadan_mini_star', MotifTier.small, _miniStar()),
  // In the narrow gaps: stars, crescents, little lantern lights.
  Motif('ramadan_f_star', MotifTier.filler, _p(_starD(50, 52, 42, inner: 0.5))),
  Motif(
    'ramadan_f_crescent',
    MotifTier.filler,
    _p(_crescentD(44, 50, 40, cut: 33, off: 21, toward: -30)),
  ),
  Motif(
    'ramadan_f_light',
    MotifTier.filler,
    _p('M50 8 L80 50 L50 92 L20 50 Z'),
  ),
  Motif('ramadan_f_sparkle', MotifTier.filler, sparkle(50, 50, 44)),
];
