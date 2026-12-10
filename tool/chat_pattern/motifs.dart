// Attune's own chat wallpaper motifs (owner 2026-12-08): line illustrations
// of a couple's life in Attune (date nights, planning, the journal, games,
// home, trips, little rituals) and general romance. Drawn here from
// scratch, so the wallpaper is ours, not a copy of another app's pattern.
//
// Style (owner 2026-12-09, "professionally and nicely drawn"): objects in
// a three-quarter view with depth (ellipse tops, sides, thickness), inner
// detail (stripes, drips, highlights, texture) and one thin line weight.
//
// Each motif is SVG markup in a 100 x 100 box, centred on (50, 50), drawn
// with strokes (the group sets stroke, round caps and the width); a filled
// shape says so with `fill="#000" stroke="none"`.
//
// Pure Dart: tool/chat_pattern/generate.dart places these into a tile.

import 'dart:math' as math;

/// How big a motif is drawn in the tile.
enum MotifTier { large, medium, small, filler }

class Motif {
  const Motif(this.name, this.tier, this.svg);

  final String name;
  final MotifTier tier;

  /// Markup in the 100 x 100 box.
  final String svg;
}

String _n(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

String _p(String d, {String extra = ''}) => '<path d="$d"$extra/>';

const _fill = ' fill="#000" stroke="none"';
const _dash = ' stroke-dasharray="3 4.5"';

/// A heart centred on ([cx], [cy]), [s] across.
String heart(double cx, double cy, double s, {bool filled = false}) {
  final d = _heartD(cx, cy, s);
  return filled ? _p(d, extra: _fill) : _p(d);
}

/// The path data of [heart].
String _heartD(double cx, double cy, double s) {
  final h = s / 2;
  return 'M${_n(cx)} ${_n(cy + h * 0.8)} '
      'C${_n(cx - h * 1.3)} ${_n(cy - h * 0.1)} ${_n(cx - h * 0.7)} ${_n(cy - h * 1.1)} ${_n(cx)} ${_n(cy - h * 0.45)} '
      'C${_n(cx + h * 0.7)} ${_n(cy - h * 1.1)} ${_n(cx + h * 1.3)} ${_n(cy - h * 0.1)} ${_n(cx)} ${_n(cy + h * 0.8)} Z';
}

/// A four-point sparkle centred on ([cx], [cy]), [r] to each point.
String sparkle(double cx, double cy, double r) {
  final k = r * 0.18;
  String q(double x, double y) => '${_n(x)} ${_n(y)}';
  return _p(
    'M${q(cx, cy - r)} C${q(cx + k, cy - k)} ${q(cx + k, cy - k)} ${q(cx + r, cy)} '
    'C${q(cx + k, cy + k)} ${q(cx + k, cy + k)} ${q(cx, cy + r)} '
    'C${q(cx - k, cy + k)} ${q(cx - k, cy + k)} ${q(cx - r, cy)} '
    'C${q(cx - k, cy - k)} ${q(cx - k, cy - k)} ${q(cx, cy - r)} Z',
  );
}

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

/// The near half of an ellipse (its lower arc), as seen from a little above.
String _front(double cx, double cy, double rx, double ry) =>
    'M${_n(cx - rx)} ${_n(cy)} A${_n(rx)} ${_n(ry)} 0 0 0 ${_n(cx + rx)} ${_n(cy)}';

/// Only the arc of [_front], to continue a path already at its left end.
String _arc(double cx, double cy, double rx, double ry) =>
    'A${_n(rx)} ${_n(ry)} 0 0 0 ${_n(cx + rx)} ${_n(cy)}';

/// An upright cylinder seen from a little above: the whole top, the sides
/// and the near half of the bottom.
String _cylinder(double cx, double top, double bottom, double rx, double ry) =>
    _e(cx, top, rx, ry) +
    _p(
      'M${_n(cx - rx)} ${_n(top)} V${_n(bottom)} '
      '${_arc(cx, bottom, rx, ry)} V${_n(top)}',
    );

/// A rounded rectangle as path data (to hide what's behind it).
String _rectD(double x, double y, double w, double h, double rx) =>
    'M${_n(x + rx)} ${_n(y)} H${_n(x + w - rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x + w)} ${_n(y + rx)} V${_n(y + h - rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x + w - rx)} ${_n(y + h)} H${_n(x + rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x)} ${_n(y + h - rx)} V${_n(y + rx)} '
    'A${_n(rx)} ${_n(rx)} 0 0 1 ${_n(x + rx)} ${_n(y)} Z';

var _clipIds = 0;

/// Draws [back] only outside [front] (path data, turned by [transform]):
/// whatever stands in front hides the lines behind it, as in a drawing.
String _behind(String front, Iterable<String> back, {String transform = ''}) {
  final id = 'k${_clipIds++}';
  final t = transform.isEmpty ? '' : ' transform="$transform"';
  return '<clipPath id="$id"><path$t clip-rule="evenodd" '
      'd="M-400 -400 H500 V500 H-400 Z $front"/></clipPath>'
      '<g clip-path="url(#$id)">${back.join()}</g>';
}

typedef _Face = List<List<double>>;

/// A cube in three-quarter view: its top and two sides, [s] its edge.
({String svg, _Face top, _Face left, _Face right}) _cube(
  double cx,
  double cy,
  double s,
) {
  final w = s * 0.87;
  final top = [
    [cx, cy - s],
    [cx + w, cy - s / 2],
    [cx, cy],
    [cx - w, cy - s / 2],
  ];
  final left = [
    [cx - w, cy - s / 2],
    [cx, cy],
    [cx, cy + s],
    [cx - w, cy + s / 2],
  ];
  final right = [
    [cx, cy],
    [cx + w, cy - s / 2],
    [cx + w, cy + s / 2],
    [cx, cy + s],
  ];
  String poly(_Face pts) =>
      'M${pts.map((p) => '${_n(p[0])} ${_n(p[1])}').join(' L')} Z';
  return (
    svg: _p('${poly(top)} ${poly(left)} ${poly(right)}'),
    top: top,
    left: left,
    right: right,
  );
}

/// A pip on a cube face: [u] along its first edge, [v] down its last.
String _pip(_Face face, double u, double v, double r) {
  final a = face[0], b = face[1], d = face[3];
  final x = a[0] + u * (b[0] - a[0]) + v * (d[0] - a[0]);
  final y = a[1] + u * (b[1] - a[1]) + v * (d[1] - a[1]);
  return _dot(x, y, r);
}

/// A tulip head whose base is at ([cx], [cy]), [s] tall.
String _tulip(double cx, double cy, double s) {
  final k = s / 26;
  String q(double x, double y) => '${_n(cx + x * k)} ${_n(cy + y * k)}';
  return _p(
    'M${q(-12, -24)} L${q(-6, -16)} L${q(0, -26)} L${q(6, -16)} L${q(12, -24)} '
    'C${q(16, -12)} ${q(12, 0)} ${q(0, 0)} C${q(-12, 0)} ${q(-16, -12)} ${q(-12, -24)} Z '
    'M${q(0, -26)} C${q(-4, -18)} ${q(-4, -8)} ${q(0, 0)}',
  );
}

final List<Motif> attuneMotifs = [
  // ---- Date nights ----
  Motif(
    'wine_glasses',
    MotifTier.large,
    [
      for (final side in [-1, 1])
        _g('rotate(${side * 13} ${50 + side * 15} 56)', [
          _e(50.0 + side * 15, 22, 13, 4),
          _p('M${37 + side * 15} 22 c0 17 5 28 13 28 c8 0 13 -11 13 -28'),
          _p(_front(50.0 + side * 15, 33, 12, 3.4)),
          _p('M${42 + side * 15} 27 c0 6 1 11 3 14'),
          _p('M${50 + side * 15} 50 v24'),
          _e(50.0 + side * 15, 76, 11, 3.2),
        ]),
      _p('M50 6 v7 M42 9 l3.5 4.5 M58 9 l-3.5 4.5'),
      _c(47, 19, 1.4),
      _c(53.5, 17, 1.1),
    ].join(),
  ),
  Motif(
    'popcorn',
    MotifTier.large,
    [
      _p(_front(50, 42, 24, 6)),
      _p('M26 42 l6 44 M74 42 l-6 44'),
      _p(_front(50, 86, 18, 4.5)),
      _p('M38.5 47.5 l3 42.6 M61.5 47.5 l-3 42.6 M50 48 v42.5'),
      heart(50, 64, 9, filled: true),
      _p(
        'M27 40 c-6 -4 -3 -13 4 -11 c0 -8 10 -10 13 -4 c3 -8 14 -7 15 1 '
        'c5 -5 14 -1 12 6 c6 1 6 8 2 10',
      ),
      _p('M35 31 c2 -2 5 -1 5 2 M50 26 c2 -2 5 -1 5 2 M63 32 c2 -1 4 0 4 2'),
      _p(
        'M80 22 c-3 -2 -1 -6 2 -5 c2 -3 6 -1 5 2 c2 2 0 5 -3 4 '
        'c-1 2 -4 1 -4 -1 z M15 26 c-3 -2 -1 -6 2 -5 c2 -3 6 -1 5 2 '
        'c2 2 0 5 -3 4 c-1 2 -4 1 -4 -1 z',
      ),
    ].join(),
  ),
  Motif(
    'tickets',
    MotifTier.medium,
    [
      _behind(
        'M10 40 h68 v10 a8 8 0 0 0 0 16 v10 h-68 v-10 a8 8 0 0 0 0 -16 z',
        transform: 'rotate(-10 46 58)',
        [
          _g('rotate(14 56 44)', [
            _p('M24 26 h64 v9 a7 7 0 0 0 0 14 v9 h-64 v-9 a7 7 0 0 0 0 -14 z'),
            _p('M70 28 v28', extra: _dash),
          ]),
        ],
      ),
      _g('rotate(-10 46 58)', [
        _p('M10 40 h68 v10 a8 8 0 0 0 0 16 v10 h-68 v-10 a8 8 0 0 0 0 -16 z'),
        _p('M62 42 v32', extra: _dash),
        _r(16, 46, 40, 24, 3),
        heart(28, 58, 11, filled: true),
        _p('M38 54 h12 M38 60 h9 M38 66 h12'),
        sparkle(70, 58, 5),
      ]),
    ].join(),
  ),
  Motif(
    'clapperboard',
    MotifTier.medium,
    [
      _r(14, 44, 70, 42, 4),
      _p('M14 44 h70 v-10 h-70 z'),
      _p(
        'M24 34 l-6 10 M38 34 l-6 10 M52 34 l-6 10 M66 34 l-6 10 M80 34 l-6 10',
      ),
      _g('rotate(-16 16 33)', [
        _p('M14 23 h70 v10 h-70 z'),
        _p(
          'M28 23 l-6 10 M42 23 l-6 10 M56 23 l-6 10 M70 23 l-6 10 M84 23 l-6 10',
        ),
      ]),
      _c(17, 33, 2.4),
      _p('M14 56 h70 M50 56 v30'),
      _p('M22 66 h20 M22 74 h14'),
      heart(67, 71, 12),
    ].join(),
  ),
  Motif(
    'candle',
    MotifTier.medium,
    [
      _cylinder(50, 42, 80, 11, 3.2),
      _p(
        'M43 44.5 v9 a2.2 2.2 0 0 0 4.4 0 v-7.6 '
        'M53 45.2 v5 a2 2 0 0 0 4 0 v-6.4',
      ),
      _p('M50 42 v-5'),
      _p('M50 37 c-8 -5 -6 -15 0 -24 c6 9 8 19 0 24 z'),
      _p('M50 33 c-3 -2 -2 -7 0 -10 c2 3 3 8 0 10 z'),
      _p('M42 58 v16'),
      _behind('M39 30 H61 V81 H39 Z', [_e(50, 84, 22, 5.5)]),
      _p(_front(50, 82, 12, 3)),
      _p('M28 18 l4 4 M72 18 l-4 4 M24 32 h6 M70 32 h6'),
    ].join(),
  ),
  Motif(
    'dinner',
    MotifTier.medium,
    [
      _e(50, 60, 31, 13),
      _e(50, 60, 21, 8.5),
      heart(50, 59, 11, filled: true),
      _p('M10 22 v13 M14 22 v13 M18 22 v13 M10 35 c0 5 8 5 8 0 M14 40 v42'),
      _p('M86 22 c-6 6 -6 19 0 23 v37'),
      _e(73, 28, 7, 2.2),
      _p('M66 28 c0 8 3 12 7 12 c4 0 7 -4 7 -12 M73 40 v8 M68 49 h10'),
    ].join(),
  ),
  Motif(
    'picnic_basket',
    MotifTier.large,
    [
      _p('M30 44 c0 -26 40 -26 40 0 M35 44 c0 -20 30 -20 30 0'),
      _p('M16 52 l8 -8 h52 l8 8'),
      _p('M16 52 h68 l-6 34 h-56 z'),
      _p('M21 63 h19 M60 63 h19 M22 75 h18 M60 75 h18'),
      _p('M28 52 l1.6 34 M72 52 l-1.6 34'),
      _p('M40 52 l3 15 l7 -4 l7 4 l3 -15'),
      _p('M44 56 h12 M43 61 h14 M47 52 v12 M53 52 v12'),
      _p(
        'M22 44 l-7 -18 c-1.5 -4 4 -6 6 -2 l7 18 '
        'M17 32 l4 -1.5 M19.5 38 l4 -1.5',
      ),
      _p('M68 44 v-14 h7 v14 M69 30 v-5 h5 v5'),
    ].join(),
  ),
  Motif(
    'champagne',
    MotifTier.medium,
    [
      _p(
        'M45 26 h10 v8 c0 6 11 10 11 22 v30 a4 4 0 0 1 -4 4 h-24 '
        'a4 4 0 0 1 -4 -4 v-30 c0 -12 11 -16 11 -22 z',
      ),
      _p('M45 32 h10 M42.5 42 c5 3 10 3 15 0'),
      _r(34, 56, 32, 22, 2),
      heart(50, 64, 9, filled: true),
      _p('M40 72 h20'),
      _p('M40 46 c-2 3 -3 6 -3 8'),
      _g('rotate(28 60 12)', [_p('M56 6 h8 l-1 9 h-6 z M56 9 h8')]),
      _p('M50 22 l-4 -6 M52.5 21 l1 -8 M45 24 l-7 -2'),
      _c(42, 14, 1.4),
      _c(48, 9, 1.1),
    ].join(),
  ),
  Motif(
    'pizza',
    MotifTier.medium,
    [
      _p('M20 34 l30 56 l30 -56'),
      _p('M20 34 c20 -10 40 -10 60 0'),
      _p('M17 29 c22 -13 44 -13 66 0 l-3 5 M17 29 l3 5'),
      _p('M30 52 c0 6 4 7 4 1 M66 56 c0 5 3 6 3 1'),
      _c(43, 48, 6),
      _dot(41, 46, 1),
      _dot(45, 50, 1),
      _c(57, 63, 5),
      _dot(56, 62, 1),
      heart(59, 43, 9, filled: true),
      _c(49, 74, 3),
      _c(49, 74, 1),
      _p('M33 40 c4 -4 9 -3 10 0 c-4 4 -8 3 -10 0 z'),
    ].join(),
  ),

  // ---- Planning ----
  Motif(
    'calendar',
    MotifTier.medium,
    [
      _p(
        'M22 26 h56 a6 6 0 0 1 6 6 v42 l-12 12 h-50 a6 6 0 0 1 -6 -6 '
        'v-48 a6 6 0 0 1 6 -6 z',
      ),
      _p('M84 74 h-8 a4 4 0 0 0 -4 4 v8'),
      _p('M16 40 h68'),
      for (final x in [28.0, 42.0, 56.0, 70.0]) _r(x - 2, 18, 4, 14, 2),
      for (final x in [28.0, 39.0, 50.0, 61.0, 72.0])
        for (final y in [50.0, 60.0, 70.0])
          if (!(x == 61 && y == 60) && !(x == 72 && y == 70)) _dot(x, y, 1.6),
      heart(61, 60, 9, filled: true),
      _p('M54 60 c0 -6 4 -8 8 -8 c6 0 8 4 7 8 c-1 5 -6 7 -10 6'),
    ].join(),
  ),
  Motif(
    'checklist',
    MotifTier.medium,
    [
      _behind('M60 94 l26 -26 l5 5 l-26 26 l-7 2 z', [_r(20, 18, 58, 72, 6)]),
      _p('M38 22 v-4 a4 4 0 0 1 4 -4 h14 a4 4 0 0 1 4 4 v4 h4 v7 h-30 v-7 z'),
      _c(49, 16, 1.8),
      _r(26, 32, 46, 52, 2),
      _r(31, 36, 8, 8, 1.5),
      _r(31, 50, 8, 8, 1.5),
      _p('M32 40 l3 3 l7 -8 M32 54 l3 3 l7 -8'),
      _p('M45 40 h20 M45 54 h16'),
      _r(31, 64, 8, 8, 1.5),
      _p('M45 68 h12'),
      _p('M60 94 l26 -26 l5 5 l-26 26 l-7 2 z M80 69 l5 5'),
    ].join(),
  ),
  Motif(
    'sticky_note',
    MotifTier.medium,
    _g('rotate(6 50 50)', [
      _p('M18 22 h64 v50 l-14 14 h-50 z'),
      _p('M82 72 h-10 a4 4 0 0 0 -4 4 v10'),
      _p('M28 40 h44 M28 50 h38 M28 60 h26'),
      heart(60, 62, 8, filled: true),
      _e(50, 20, 7, 3.5),
      _p('M43 20 v4 ${_arc(50, 24, 7, 2)} v-4 M50 26 v7'),
    ]),
  ),
  Motif(
    'alarm_clock',
    MotifTier.medium,
    [
      _c(50, 56, 26),
      _c(50, 56, 21),
      _p('M50 38 v4 M50 70 v4 M32 56 h4 M64 56 h4'),
      _p('M50 56 v-12 M50 56 l9 5'),
      _dot(50, 56, 2),
      _p('M33 46 a21 21 0 0 1 8 -8'),
      _g('rotate(-35 30 27)', [_p('M20 31 a10 10 0 0 1 20 0 z')]),
      _g('rotate(35 70 27)', [_p('M60 31 a10 10 0 0 1 20 0 z')]),
      _p('M38 26 c4 -7 20 -7 24 0'),
      _p('M33 78 l-6 9 M67 78 l6 9'),
      _p('M12 44 l-4 -2 M12 58 h-5 M88 44 l4 -2 M88 58 h5'),
    ].join(),
  ),
  Motif(
    'hourglass',
    MotifTier.medium,
    [
      _e(50, 14, 23, 4.5),
      _e(50, 86, 23, 4.5),
      _p('M30 17 v66 M70 17 v66'),
      _p(
        'M36 18 c0 18 12 24 12 32 c0 8 -12 14 -12 32 '
        'M64 18 c0 18 -12 24 -12 32 c0 8 12 14 12 32',
      ),
      _p(
        'M38.5 28 c6 3 17 3 23 0 c-3 9 -9 14 -11.5 18 '
        'c-2.5 -4 -8.5 -9 -11.5 -18 z',
      ),
      _p('M50 50 v20', extra: ' stroke-dasharray="2 3"'),
      _p('M38 82 c4 -10 20 -10 24 0'),
      _p('M33 24 v10'),
    ].join(),
  ),
  Motif(
    'piggy_bank',
    MotifTier.medium,
    [
      _e(47, 58, 30, 22),
      _e(79, 58, 5, 8),
      _dot(78.5, 55.5, 1.3),
      _dot(78.5, 60.5, 1.3),
      _p('M32 40 l2 -12 l10 8 M46 37 l7 -10 l5 11'),
      _dot(63, 50, 2.2),
      _p('M28 76 v10 h7 v-7 M56 79 v8 h7 v-9'),
      _p('M17 54 c-6 0 -8 -6 -4 -8 c4 -2 6 4 2 6'),
      _p('M40 38 h14'),
      _p('M28 52 c2 -6 6 -10 12 -12'),
      _c(48, 16, 8),
      _p('M48 12 v8'),
      _e(66, 26, 2.5, 6.5),
    ].join(),
  ),
  Motif(
    'grocery_bag',
    MotifTier.medium,
    [
      _p('M24 46 h52 l-3 42 h-46 z'),
      _p('M24 46 v-6 h52 v6'),
      _p('M33 46 l1 42 M66 46 l-1 42'),
      _behind('M44 40 c-3 -8 3 -12 7 -9 c4 -3 10 1 7 9 Z', [
        _p(
          'M60 40 l10 -26 c2 -4 7 -2 6 2 l-8 24 '
          'M64 30 l4 1.5 M66.5 23 l4 1.5',
        ),
        _p(
          'M30 40 c-4 -10 0 -20 6 -22 c0 8 -2 14 -6 22 '
          'M36 40 c2 -10 8 -16 14 -16 c-2 8 -6 13 -14 16',
        ),
      ]),
      _p('M44 40 c-3 -8 3 -12 7 -9 c4 -3 10 1 7 9 M51 31 c0 -3 1 -5 3 -6'),
      heart(50, 66, 13, filled: true),
    ].join(),
  ),
  Motif(
    'keys',
    MotifTier.medium,
    [
      _c(50, 16, 10),
      _behind('M50 42 C37 33 43 23 50 29.5 C57 23 63 33 50 42 Z', [
        _g('rotate(24 50 16)', [
          _c(50, 38, 9),
          _c(50, 38, 3.5),
          _p('M50 47 v38 M50 70 h7 v4 h-4 v4 h5 v4 h-8'),
        ]),
        _g('rotate(-26 50 16)', [
          _r(42, 28, 16, 19, 6),
          _p('M46.5 34 h7 M50 47 v34 M50 66 h-6 v4 h4 v4 h-6 v4 h8'),
        ]),
      ]),
      heart(50, 34, 20),
      _c(50, 28.5, 1.8),
    ].join(),
  ),

  // ---- Journal ----
  Motif(
    'notebook',
    MotifTier.large,
    [
      _p('M50 30 c-12 -6 -26 -6 -38 -2 v50 c12 -4 26 -4 38 2'),
      _behind('M58 96 l26 -26 l6 6 l-26 26 l-8 2 z', [
        _p('M50 30 c12 -6 26 -6 38 -2 v50 c-12 -4 -26 -4 -38 2'),
        _p('M12 78 v4 c12 -4 26 -4 38 2 c12 -6 26 -6 38 -2 v-4'),
      ]),
      for (final y in [36, 46, 56, 66]) _p('M47 $y a3 3 0 0 0 6 0'),
      _p(
        'M19 40 c8 -2 16 -2 23 0.5 M19 50 c8 -2 16 -2 23 0.5 '
        'M19 60 c8 -2 16 -2 23 0.5 M19 70 c6 -1.6 12 -1.6 16 0',
      ),
      heart(68, 46, 14, filled: true),
      _p('M60 62 c3 -3 5 3 8 0 c3 -3 5 3 8 0'),
      _p('M58 96 l26 -26 l6 6 l-26 26 l-8 2 z M80 74 l6 6'),
    ].join(),
  ),
  Motif(
    'love_letter',
    MotifTier.medium,
    [
      _p('M14 42 l36 -22 l36 22'),
      _p('M23 50 v-28 h54 v28'),
      _p('M31 30 h26 M31 37 h18'),
      heart(65, 34, 10, filled: true),
      _p('M14 42 v40 h72 v-40'),
      _p('M14 82 l29 -22 M86 82 l-29 -22'),
      _p('M14 42 l36 26 l36 -26'),
      _c(50, 66, 6.5),
      heart(50, 66, 6, filled: true),
    ].join(),
  ),
  Motif(
    'polaroids',
    MotifTier.medium,
    [
      _behind(_rectD(30, 18, 50, 62, 3), transform: 'rotate(9 56 52)', [
        _g('rotate(-12 44 52)', [
          _r(20, 20, 50, 62, 3),
          _p('M26 26 h38 v38 h-38 z'),
        ]),
      ]),
      _g('rotate(9 56 52)', [
        _r(30, 18, 50, 62, 3),
        _p('M36 24 h38 v38 h-38 z'),
        _p('M37 58 l11 -13 l7 7 l8 -10 l11 15'),
        _c(66, 33, 3.6),
        _p('M41 71 c5 -2.5 10 2.5 15 0 c5 -2.5 10 2.5 14 0'),
      ]),
      _g('rotate(-8 54 14)', [
        _p(
          'M42 9 h24 v10 h-24 z M42 9 l-2 2.5 l2 2.5 l-2 2.5 l2 2.5 '
          'M66 9 l2 2.5 l-2 2.5 l2 2.5 l-2 2.5',
        ),
      ]),
    ].join(),
  ),
  Motif(
    'pencil',
    MotifTier.small,
    [
      _p('M22 78 l48 -48 l8 8 l-48 48 z M26 82 l48 -48'),
      _p('M70 30 l8 8 M73 27 l8 8'),
      _p('M73 27 l5 -5 a5 5 0 0 1 7 0 l1 1 a5 5 0 0 1 0 7 l-5 5'),
      _p('M22 78 l-7 15 l15 -7'),
      _p('M17 88 l-2 5 l5 -2 z', extra: _fill),
    ].join(),
  ),
  Motif(
    'chat_bubbles',
    MotifTier.medium,
    [
      _behind(
        'M18 42 h34 a8 8 0 0 1 8 8 v20 a8 8 0 0 1 -8 8 h-20 l-12 10 v-10 '
        'h-2 a8 8 0 0 1 -8 -8 v-20 a8 8 0 0 1 8 -8 z',
        [
          _p(
            'M44 14 h38 a8 8 0 0 1 8 8 v20 a8 8 0 0 1 -8 8 h-4 v10 l-11 -10 '
            'h-23 a8 8 0 0 1 -8 -8 v-20 a8 8 0 0 1 8 -8 z',
          ),
        ],
      ),
      heart(63, 32, 14, filled: true),
      _p(
        'M18 42 h34 a8 8 0 0 1 8 8 v20 a8 8 0 0 1 -8 8 h-20 l-12 10 v-10 '
        'h-2 a8 8 0 0 1 -8 -8 v-20 a8 8 0 0 1 8 -8 z',
      ),
      _dot(25, 60, 3),
      _dot(35, 60, 3),
      _dot(45, 60, 3),
    ].join(),
  ),

  // ---- Games ----
  Motif('dice', MotifTier.medium, () {
    final a = _cube(34, 56, 22);
    final b = _cube(70, 38, 18);
    return [
      a.svg,
      _pip(a.top, 0.5, 0.5, 2.6),
      _pip(a.left, 0.3, 0.3, 2.3),
      _pip(a.left, 0.7, 0.7, 2.3),
      _pip(a.right, 0.25, 0.25, 2.3),
      _pip(a.right, 0.5, 0.5, 2.3),
      _pip(a.right, 0.75, 0.75, 2.3),
      _g('rotate(14 70 38)', [
        b.svg,
        _pip(b.top, 0.3, 0.3, 2.1),
        _pip(b.top, 0.7, 0.7, 2.1),
        _pip(b.left, 0.5, 0.5, 2),
        for (final u in [0.28, 0.72])
          for (final v in [0.28, 0.72]) _pip(b.right, u, v, 1.9),
      ]),
    ].join();
  }()),
  Motif(
    'cards',
    MotifTier.medium,
    [
      _behind(_rectD(33, 22, 34, 50, 4), transform: 'rotate(20 50 84)', [
        _behind(_rectD(33, 18, 34, 50, 4), [
          _g('rotate(-20 50 84)', [
            _r(33, 22, 34, 50, 4),
            _p('M50 38 l6 9 l-6 9 l-6 -9 z'),
          ]),
        ]),
        _r(33, 18, 34, 50, 4),
        _p(
          'M50 34 c-9 7 -11 13 -6 16 c3 2 6 0 6 -3 c0 3 3 5 6 3 '
          'c5 -3 3 -9 -6 -16 z M50 47 l-3 8 h6 z',
        ),
      ]),
      _g('rotate(20 50 84)', [
        _r(33, 22, 34, 50, 4),
        heart(50, 47, 16, filled: true),
        _p('M37 33 l3 -7 l3 7 M38 31 h4'),
        heart(40, 38, 4.5, filled: true),
      ]),
    ].join(),
  ),
  Motif(
    'controller',
    MotifTier.large,
    [
      _p(
        'M26 38 h48 c10 0 15 15 15 26 c0 10 -9 14 -15 8 l-8 -8 h-32 '
        'l-8 8 c-6 6 -15 2 -15 -8 c0 -11 5 -26 15 -26 z',
      ),
      _p('M28 38 c2 -4 9 -6 14 -4 M72 38 c-2 -4 -9 -6 -14 -4'),
      _p('M26 50 h4 v-4 h4 v4 h4 v4 h-4 v4 h-4 v-4 h-4 z'),
      _c(66, 46, 2.6),
      _c(72, 52, 2.6),
      _c(66, 58, 2.6),
      _c(60, 52, 2.6),
      _c(41, 63, 5),
      _c(41, 63, 2),
      _c(59, 63, 5),
      _c(59, 63, 2),
      _p('M45 49 h3 M52 49 h3'),
      _p('M50 34 c0 -10 6 -14 12 -16 c6 -2 8 -8 4 -12'),
    ].join(),
  ),
  Motif(
    'puzzle',
    MotifTier.medium,
    [
      _g('rotate(-8 36 50)', [
        _p(
          'M14 30 h12 a6 6 0 1 1 12 0 h12 v12 a6 6 0 1 0 0 12 v12 h-12 '
          'a6 6 0 1 1 -12 0 h-12 v-12 a6 6 0 1 1 0 -12 z',
        ),
        heart(32, 48, 12, filled: true),
      ]),
      _g('rotate(10 70 56)', [
        _p(
          'M56 42 h12 a6 6 0 1 0 12 0 h8 v28 h-8 a6 6 0 1 0 -12 0 h-12 '
          'v-8 a6 6 0 1 1 0 -12 z',
        ),
      ]),
    ].join(),
  ),

  // ---- Home ----
  Motif(
    'house',
    MotifTier.large,
    [
      _p('M18 50 l20 -24 l20 24'),
      _behind('M68 33 V18 H75 V31 Z', [
        _p('M38 26 l28 -6 l20 22 l-28 8'),
        _p('M44 25 l27 -5.8 M50 32 l27 -5.8 M55 38 l27 -5.8 M60 44 l24 -5.4'),
      ]),
      _p('M22 46 v40 h36 v-40'),
      _p('M58 50 l24 -7 v38 l-24 5'),
      _p('M32 86 v-16 a6 6 0 0 1 12 0 v16'),
      _dot(41, 78, 1.3),
      heart(40, 42, 9, filled: true),
      _p('M63 56 l7 -2 v9 l-7 2 z M66.5 55 v9 M63 60.5 l7 -2'),
      _p('M73 53 l6 -1.8 v9 l-6 1.8 z M76 52 v9 M73 57.5 l6 -1.8'),
      _p('M68 30 v-12 h7 v10'),
      _p('M71 14 c-4 -3 2 -6 -1 -9 M77 12 c-3 -2 2 -5 0 -7'),
      _p('M8 86 h84'),
      _p('M62 86 c-2 -6 4 -9 7 -6 c2 -5 9 -3 8 2 c4 0 5 3 3 4'),
    ].join(),
  ),
  Motif(
    'plant',
    MotifTier.medium,
    [
      _e(50, 60, 20, 4),
      _p('M30 60 v7 ${_arc(50, 67, 20, 4)} v-7'),
      _p('M33 70 l4 18 ${_arc(50, 88, 13, 3)} l4 -18'),
      heart(50, 79, 9, filled: true),
      _p(
        'M48 58 c-6 -10 -20 -12 -28 -6 c6 8 18 10 28 6 z '
        'M48 58 c-8 -4 -16 -5 -24 -5',
      ),
      _p(
        'M52 58 c4 -12 18 -16 28 -12 c-4 10 -16 14 -28 12 z '
        'M52 58 c6 -6 14 -9 24 -11',
      ),
      _p(
        'M50 58 c-4 -14 0 -30 8 -40 c4 12 0 30 -8 40 z '
        'M50 58 c2 -12 4 -26 8 -40',
      ),
    ].join(),
  ),
  Motif(
    'mugs',
    MotifTier.medium,
    [
      _cylinder(28, 42, 74, 14, 4),
      _p('M42 50 c9 -1 11 13 0 15 M42 54 c4 0 5 6 0 7'),
      heart(28, 42, 7, filled: true),
      _cylinder(70, 42, 74, 14, 4),
      _p('M84 50 c9 -1 11 13 0 15 M84 54 c4 0 5 6 0 7'),
      _p(_front(70, 56, 14, 4)),
      _p(_front(70, 62, 14, 4)),
      _p(
        'M24 34 c-3 -4 3 -7 0 -11 M32 34 c-3 -4 3 -7 0 -11 '
        'M70 34 c-3 -4 3 -7 0 -11',
      ),
      heart(50, 18, 10),
    ].join(),
  ),
  Motif(
    'sleeping_cat',
    MotifTier.large,
    [
      _p('M30 46 c0 -12 9 -20 20 -20 c11 0 20 8 20 20'),
      _p('M32 36 l-3 -16 l13 9 M68 36 l3 -16 l-13 9'),
      _p('M33 32 l-1 -7 l5 3.5 M67 32 l1 -7 l-5 3.5'),
      _p('M46 29 v4 M50 28 v5 M54 29 v4'),
      _p('M30 46 c-12 7 -16 18 -14 32 h68 c2 -14 -2 -25 -14 -32'),
      _p('M37 44 c3 3 7 3 10 0 M53 44 c3 3 7 3 10 0'),
      _p('M47 50 l3 3 l3 -3'),
      _p('M36 50 l-10 -2 M36 53 l-10 2 M64 50 l10 -2 M64 53 l10 2'),
      _p('M38 78 v-6 M62 78 v-6'),
      _p('M84 78 c8 -1 10 -10 4 -14'),
      _p(
        'M8 84 c0 -5 12 -7 42 -7 c30 0 42 2 42 7 c0 4 -12 6 -42 6 '
        'c-30 0 -42 -2 -42 -6 z',
      ),
      _p('M78 14 h7 l-7 7 h7 M89 4 h5 l-5 5 h5'),
    ].join(),
  ),
  Motif(
    'paws',
    MotifTier.small,
    [
      _g('rotate(-18 34 62)', [
        _p('M34 70 c-9 0 -14 7 -11 12 c3 5 19 5 22 0 c3 -5 -2 -12 -11 -12 z'),
        _e(23, 60, 3.6, 4.6),
        _e(30, 53, 3.6, 4.6),
        _e(38, 53, 3.6, 4.6),
        _e(45, 60, 3.6, 4.6),
      ]),
      _g('rotate(18 68 34)', [
        _p('M68 42 c-9 0 -14 7 -11 12 c3 5 19 5 22 0 c3 -5 -2 -12 -11 -12 z'),
        _e(57, 32, 3.6, 4.6),
        _e(64, 25, 3.6, 4.6),
        _e(72, 25, 3.6, 4.6),
        _e(79, 32, 3.6, 4.6),
      ]),
    ].join(),
  ),

  // ---- Trips ----
  Motif(
    'plane',
    MotifTier.medium,
    [
      _g('rotate(-20 50 50)', [
        _p(
          'M12 56 c0 -4 4 -6 10 -7 l52 -6 c8 -1 14 1 14 5 c0 4 -6 6 -14 7 '
          'l-52 6 c-6 0.5 -10 -1 -10 -5 z',
        ),
        _p('M78 45 c-2 2 -2 6 1 7'),
        _p('M44 52 l-8 20 h6 l16 -21'),
        _p('M46 49 l-4 -14 h5 l10 13'),
        _p('M18 50 l-6 -14 h5 l11 13'),
        _e(48, 60, 5, 2.6),
        for (final x in [28.0, 34.0, 40.0, 58.0, 64.0, 70.0])
          _dot(x, 50 - (x - 28) * 0.1, 1.3),
      ]),
      _p(
        'M54 90 c-2 -6 6 -9 9 -5 c2 -5 11 -4 11 2 c4 0 5 5 1 5 h-20 '
        'c-3 0 -3 -2 -1 -2 z',
      ),
      _p('M12 84 c-1 -4 4 -6 6 -3 c1 -3 7 -3 7 1 c3 0 3 3 1 3 h-13 z'),
    ].join(),
  ),
  Motif(
    'suitcase',
    MotifTier.large,
    [
      _r(14, 38, 60, 46, 7),
      _p(
        'M74 44 c0 -3 1 -4 3 -5.2 l7 -4.4 c1.5 -1 3 0 3 2 v38 '
        'c0 2 -1 3 -2.5 4 l-7.5 4.6',
      ),
      _p('M21 38 l8 -5 h50 c3 0 5 1 5 2'),
      _p('M38 36 v-10 a4 4 0 0 1 4 -4 h12 a4 4 0 0 1 4 4 v10'),
      _p('M24 38 v46 M64 38 v46'),
      _c(39, 56, 9),
      heart(39, 56, 9, filled: true),
      _g('rotate(-12 48 72)', [_r(42, 67, 14, 9, 1.5), _p('M45 71.5 h8')]),
      _c(24, 88, 3.4),
      _c(64, 88, 3.4),
    ].join(),
  ),
  Motif(
    'map_pin',
    MotifTier.medium,
    [
      _behind(
        'M50 68 c-12 -15 -20 -24 -20 -35 a20 20 0 0 1 40 0 c0 11 -8 20 -20 35 z',
        [
          _p('M8 72 l26 -8 l28 8 l30 -8 v22 l-30 8 l-28 -8 l-26 8 z'),
          _p('M34 64 v22 M62 72 v22'),
          _p('M16 84 c8 -6 18 2 26 -2 c8 -4 10 -8 7 -12', extra: _dash),
        ],
      ),
      _p('M12 82 l4 4 M16 82 l-4 4'),
      _p(
        'M50 68 c-12 -15 -20 -24 -20 -35 a20 20 0 0 1 40 0 '
        'c0 11 -8 20 -20 35 z',
      ),
      heart(50, 33, 14, filled: true),
    ].join(),
  ),
  Motif(
    'camera',
    MotifTier.medium,
    [
      _r(10, 34, 80, 50, 9),
      _p('M10 46 h80 M10 74 h80'),
      _p('M32 34 l5 -9 h18 l5 9'),
      _c(50, 60, 18),
      _c(50, 60, 12.5),
      _c(50, 60, 6),
      _p('M44 54 a8 8 0 0 1 6 -3'),
      _p('M70 34 v-4 h9 v4'),
      _r(16, 38, 10, 5, 1.5),
      _dot(81, 40.5, 2),
    ].join(),
  ),
  Motif(
    'palm_island',
    MotifTier.large,
    [
      _p('M14 82 c12 -10 52 -12 72 0'),
      _p(
        'M4 90 c6 -4 10 4 16 0 c6 -4 10 4 16 0 '
        'M60 92 c6 -4 10 4 16 0 c6 -4 10 4 16 0',
      ),
      _p('M38 80 c-2 -14 0 -28 8 -40 M43 80 c-1 -14 2 -26 8 -38'),
      _p('M39 70 l4.5 0.5 M39.5 62 l4.6 0 M41.5 54 l4.6 0 M44 47 l4.4 0'),
      _p('M49 40 c-8 -8 -20 -8 -28 0 c8 -2 18 -2 28 0 z'),
      _p('M49 40 c-4 -11 -15 -16 -24 -12 c8 1 17 5 24 12 z'),
      _p('M49 40 c5 -11 17 -14 26 -8 c-9 0 -18 3 -26 8 z'),
      _p('M49 40 c11 -3 22 2 25 11 c-7 -5 -16 -8 -25 -11 z'),
      _c(46, 44, 2.8),
      _c(51.5, 44.5, 2.8),
      _c(80, 16, 6),
      for (var a = 0; a < 360; a += 45)
        _g('rotate($a 80 16)', [_p('M80 6 v-3')]),
      _p(
        'M12 22 c3 -3 5 -3 7 0 c2 -3 4 -3 7 0 '
        'M22 32 c2 -2 4 -2 5 0 c1.5 -2 3 -2 5 0',
      ),
    ].join(),
  ),
  Motif(
    'hot_air_balloon',
    MotifTier.large,
    [
      _p(
        'M50 8 c-22 0 -32 15 -32 30 c0 14 14 24 22 34 h20 '
        'c8 -10 22 -20 22 -34 c0 -15 -10 -30 -32 -30 z',
      ),
      _p('M50 8 c-10 10 -12 40 -7 64 M50 8 c10 10 12 40 7 64'),
      _p('M19 44 c18 6 44 6 62 0'),
      _p('M22 52 l5 -4 l5 5 l5 -4 l5 5 l5 -4 l5 5 l5 -4 l5 5 l5 -4 l5 5 l5 -4'),
      _p('M40 72 l2 10 M60 72 l-2 10 M47 72 l1 10 M53 72 l-1 10'),
      _p('M40 82 h20 l-2 10 h-16 z M41 86.5 h18 M46 82 v10 M54 82 v10'),
      _p('M80 82 c-1 -4 4 -6 6 -3 c1 -3 7 -3 7 1 c3 0 3 3 1 3 h-13 z'),
    ].join(),
  ),
  Motif(
    'tent',
    MotifTier.large,
    [
      _p('M12 82 l26 -48 l26 48 z'),
      _p('M38 34 l34 -4 l18 48 l-26 4'),
      _p('M30 82 l8 -26 l8 26'),
      _p('M38 56 c-3 -6 -3 -14 0 -22 M38 56 c3 -6 3 -14 0 -22'),
      _p('M38 34 v-10 l9 4 l-9 4'),
      _p('M12 82 l-6 4 M64 82 l4 6 M90 78 l4 5'),
      _p('M4 88 h92'),
      sparkle(16, 20, 5),
      sparkle(84, 14, 4),
      _p('M76 40 v4 M74 42 h4'),
    ].join(),
  ),
  Motif(
    'road_trip_car',
    MotifTier.large,
    [
      _p(
        'M10 72 v-12 c0 -4 3 -6 7 -6 l12 -16 c2 -2 4 -3 7 -3 h26 c3 0 5 1 7 3 '
        'l11 16 h4 c4 0 6 2 6 6 v10 c0 2 -2 3 -4 3 h-6 '
        'M22 75 h-8 c-2 0 -4 -1 -4 -3 M38 75 h24',
      ),
      _c(30, 74, 8),
      _c(30, 74, 3),
      _c(70, 74, 8),
      _c(70, 74, 3),
      _p('M34 54 l7 -12 h10 v12 z M56 54 v-12 h9 l7 12 z'),
      _p('M54 54 v18 M58 60 h4'),
      _p('M85 60 h4'),
      _p('M30 35 v-3 h40 v3'),
      _p('M36 32 v-10 h16 v10 M41 22 v-3 h6 v3 M56 32 v-7 h10 v7'),
      heart(14, 44, 7, filled: true),
      heart(8, 34, 5),
    ].join(),
  ),

  // ---- Little rituals ----
  Motif(
    'moon',
    MotifTier.medium,
    [
      _p('M58 14 a34 34 0 1 0 28 52 a28 28 0 1 1 -28 -52 z'),
      _c(32, 58, 4),
      _c(30, 42, 2.4),
      _c(44, 74, 3),
      sparkle(70, 30, 7),
      sparkle(84, 46, 4),
      _dot(76, 14, 1.8),
    ].join(),
  ),
  Motif(
    'teacup',
    MotifTier.medium,
    [
      _e(44, 46, 24, 6),
      _p(_front(44, 48, 20, 4)),
      _p('M20 46 c0 20 10 32 24 32 c14 0 24 -12 24 -32'),
      _p('M67 52 c10 -2 12 12 0 16 M66 56 c5 0 5 7 -1 8'),
      _e(44, 82, 34, 7),
      _p(_front(44, 80, 16, 3)),
      _p('M36 46 c0 -12 8 -18 14 -24'),
      _g('rotate(18 56 18)', [
        _r(50, 12, 12, 12, 2),
        heart(56, 18, 7, filled: true),
      ]),
      _p('M30 36 c-3 -4 3 -7 0 -11 M40 34 c-3 -4 3 -7 0 -11'),
    ].join(),
  ),
  Motif(
    'headphones',
    MotifTier.medium,
    [
      _p('M22 58 v-8 a28 28 0 0 1 56 0 v8'),
      _p('M28 54 a22 22 0 0 1 44 0'),
      _p('M37 31 l2 4 M50 27 v4.5 M63 31 l-2 4'),
      _r(13, 52, 15, 26, 6),
      _p('M28 55 c4 0 6 4 6 10 c0 6 -2 10 -6 10'),
      _r(72, 52, 15, 26, 6),
      _p('M72 55 c-4 0 -6 4 -6 10 c0 6 2 10 6 10'),
      _p('M20 78 c0 8 6 12 14 10 c8 -2 12 4 8 8'),
      heart(50, 66, 9, filled: true),
    ].join(),
  ),
  Motif(
    'music_notes',
    MotifTier.small,
    [
      _p('M32 72 v-40 l34 -9 v40 M32 40 l34 -9'),
      _g('rotate(-20 26 72)', [_e(26, 72, 7, 5, filled: true)]),
      _g('rotate(-20 60 63)', [_e(60, 63, 7, 5, filled: true)]),
    ].join(),
  ),

  // ---- Romance ----
  Motif(
    'tulips',
    MotifTier.medium,
    [
      _behind(
        'M38 6 L44 15 L50 4 L56 15 L62 6 C66 18 62 30 50 30 C38 30 34 18 38 6 Z',
        [_tulip(34, 40, 22), _tulip(66, 42, 22)],
      ),
      _tulip(50, 30, 24),
      _p('M34 40 c2 14 8 24 16 34 M50 30 v44 M66 42 c-2 14 -8 22 -16 32'),
      _p('M40 58 c-10 0 -16 -8 -16 -14 c8 0 14 6 16 14'),
      _p(
        'M50 74 c-8 -6 -14 0 -8 4 c4 2 8 -2 8 -4 c0 2 4 6 8 4 '
        'c6 -4 0 -10 -8 -4 z',
      ),
      _p('M50 76 l-6 14 M50 76 l6 14'),
    ].join(),
  ),
  Motif(
    'daisy',
    MotifTier.small,
    [
      for (var a = 0; a < 360; a += 40)
        _g('rotate($a 50 34)', [_e(50, 19, 5.5, 10)]),
      _c(50, 34, 6),
      _dot(48, 32, 1),
      _dot(52.5, 35, 1),
      _p('M50 48 v42 M50 76 c8 -2 12 -8 12 -14 c-8 2 -12 8 -12 14'),
    ].join(),
  ),
  Motif(
    'ring_box',
    MotifTier.medium,
    [
      _behind(
        'M39 47 a9 9 0 1 0 18 0 a9 9 0 1 0 -18 0 Z M42 36 l3 -5 h6 l3 5 l-6 5 z',
        [
          _p('M32 54 l4 -28 h46 l-4 28'),
          _p('M38 30 h40 l-3 20 h-34 z'),
          _p('M30 58 c10 -3 28 -3 36 0'),
        ],
      ),
      _p('M20 62 l10 -8 h48 l-10 8'),
      _r(20, 62, 48, 24, 3),
      _p('M68 62 l10 -8 v22 l-10 10'),
      _c(48, 47, 9),
      _c(48, 47, 6.5),
      _p('M42 36 l3 -5 h6 l3 5 l-6 5 z M42 36 h12'),
      sparkle(16, 40, 5),
      sparkle(86, 18, 4),
    ].join(),
  ),
  Motif(
    'heart_balloons',
    MotifTier.medium,
    [
      heart(34, 30, 24),
      _p('M25 24 c1 -3 3 -5 6 -5'),
      heart(64, 24, 24),
      _p('M55 18 c1 -3 3 -5 6 -5'),
      heart(52, 50, 20, filled: true),
      _p(
        'M34 41 c2 16 8 26 16 40 M64 35 c-2 16 -8 30 -12 46 '
        'M52 59 c0 8 -2 15 -2 22',
      ),
      _p(
        'M50 81 c-6 0 -9 3 -7 6 c2 2 7 -1 7 -6 c0 5 5 8 7 6 '
        'c2 -3 -1 -6 -7 -6 z',
      ),
      _p('M50 82 c-3 6 -1 10 2 14'),
    ].join(),
  ),
  Motif(
    'cake',
    MotifTier.large,
    [
      _behind('M32 30 H68 V60 H32 Z', [_e(50, 60, 32, 7)]),
      _p('M18 60 v22 ${_arc(50, 82, 32, 7)} v-22'),
      _p(
        'M18 62 q2.5 9 5 2 q3 10 7 3 q3 8 6 2 q3 10 7 3 q3 8 6 2 '
        'q3 10 7 3 q3 8 6 2 q3 10 7 3 q2 6 3 -2',
      ),
      _e(50, 40, 18, 5),
      _p('M32 40 v18 M68 40 v18'),
      _p('M32 44 c4 3 8 3 10 0 c3 3 7 3 9 0 c3 3 7 3 9 0 c3 3 6 3 8 0'),
      _p('M44 39 v-10 M56 39 v-10'),
      _p(
        'M44 28 c-4 -3 -2 -8 0 -11 c2 3 4 8 0 11 z '
        'M56 28 c-4 -3 -2 -8 0 -11 c2 3 4 8 0 11 z',
      ),
      heart(50, 39, 6, filled: true),
      for (final x in [26, 38, 62, 74]) _p('M$x 76 l2 -2'),
      _e(50, 90, 40, 5),
    ].join(),
  ),
  Motif(
    'bra',
    MotifTier.large,
    [
      _p('M16 60 c-2 -17 10 -30 30 -31 c4 8 4 21 4 31'),
      _p('M84 60 c2 -17 -10 -30 -30 -31 c-4 8 -4 21 -4 31'),
      _p('M21 56 c0 -11 8 -20 21 -22 M79 56 c0 -11 -8 -20 -21 -22'),
      for (final pt in [
        [24.0, 46.0],
        [29.0, 40.0],
        [36.0, 37.0],
        [76.0, 46.0],
        [71.0, 40.0],
        [64.0, 37.0],
      ])
        _dot(pt[0], pt[1], 1.2),
      _p(
        'M10 60 c14 6 28 6 40 0 c12 6 26 6 40 0 v10 c-14 5 -28 5 -40 -1 '
        'c-12 6 -26 6 -40 1 z',
      ),
      _p('M14 64 v5 M86 64 v5'),
      _p('M24 37 l-5 -19 M76 37 l5 -19 M19 25 h5 M81 25 h-5'),
      heart(50, 58, 8, filled: true),
    ].join(),
  ),
  Motif(
    'eggplant',
    MotifTier.medium,
    [
      _p(
        'M32 28 c-14 10 -18 34 -4 50 c14 16 40 18 50 6 c8 -10 0 -20 -12 -26 '
        'c-12 -6 -18 -16 -20 -26 c-2 -6 -8 -8 -14 -4 z',
      ),
      _p(
        'M26 36 c-6 -6 -4 -14 4 -14 c2 -7 12 -7 14 0 c7 0 9 8 3 12 '
        'c-4 -4 -10 -4 -14 0 c-2 -2 -5 -1 -7 2 z',
      ),
      _p('M30 22 l4 6 M40 22 l-2 6'),
      _p('M37 22 c-1 -7 3 -12 8 -14'),
      _p('M34 50 c1 10 6 18 14 22 M30 58 c0 4 1 7 3 10'),
    ].join(),
  ),
  Motif(
    'cat_mask',
    MotifTier.medium,
    [
      _p(
        'M12 40 c9 -4 17 -4 23 0 c4 2 7 2 9 0 h12 c2 2 5 2 9 0 c6 -4 14 -4 23 0 '
        'c0 16 -8 26 -20 26 c-8 0 -12 -6 -16 -10 c-4 4 -8 10 -16 10 '
        'c-12 0 -20 -10 -24 -26 z',
      ),
      _p('M16 40 l4 -17 l13 13 M84 40 l-4 -17 l-13 13'),
      _p('M20 33 l1.5 -6 l5 5 M80 33 l-1.5 -6 l-5 5'),
      _p('M24 47 c4 -4 11 -4 15 0 c-4 4 -11 4 -15 0 z'),
      _p('M61 47 c4 -4 11 -4 15 0 c-4 4 -11 4 -15 0 z'),
      for (final x in [20.0, 30.0, 70.0, 80.0]) _dot(x, 58, 1.2),
      _p(
        'M84 40 c6 -10 12 -16 18 -16 c-2 7 -8 14 -18 16 z '
        'M86 38 c4 -5 8 -9 12 -11',
      ),
      _p('M82 58 l9 30 M84 64 l5 -2 M86 70 l5 -2 M88 76 l5 -2'),
    ].join(),
  ),

  // ---- Small pieces between the rest ----
  Motif(
    'heart',
    MotifTier.small,
    [heart(50, 52, 60), _p('M30 38 c2 -6 6 -9 11 -9')].join(),
  ),
  Motif(
    'sparkle',
    MotifTier.small,
    [sparkle(46, 54, 30), sparkle(78, 22, 12)].join(),
  ),
  Motif(
    'leaf',
    MotifTier.small,
    [
      _p('M22 80 c0 -32 22 -52 56 -56 c0 34 -22 56 -56 56 z'),
      _p(
        'M22 80 l40 -40 M38 64 l-2 -10 M38 64 l10 2 M50 52 l-2 -9 M50 52 l9 2',
      ),
    ].join(),
  ),

  // ---- Fillers ----
  Motif('f_heart', MotifTier.filler, heart(50, 52, 70)),
  Motif('f_heart_filled', MotifTier.filler, heart(50, 52, 64, filled: true)),
  Motif('f_sparkle', MotifTier.filler, sparkle(50, 50, 42)),
  Motif('f_dot', MotifTier.filler, _dot(50, 50, 13)),
  Motif('f_ring', MotifTier.filler, _c(50, 50, 22)),
  Motif('f_plus', MotifTier.filler, _p('M50 22 v56 M22 50 h56')),
  Motif('f_kiss', MotifTier.filler, _p('M28 28 l44 44 M72 28 l-44 44')),
  Motif(
    'f_squiggle',
    MotifTier.filler,
    _p('M12 54 c10 -18 20 18 30 0 c10 -18 20 18 30 0 c6 -10 12 -4 16 2'),
  ),
];

// ===== Day patterns (seasonal chat patterns, owner 2026-12-09) =====
// Kept out of [attuneMotifs]: the standard tile's scatter depends on that
// list, and it must stay exactly as it is.

/// A filled circle's path data, to hide what's behind it.
String _discD(double cx, double cy, double r) =>
    'M${_n(cx - r)} ${_n(cy)} a${_n(r)} ${_n(r)} 0 1 0 ${_n(2 * r)} 0 '
    'a${_n(r)} ${_n(r)} 0 1 0 ${_n(-2 * r)} 0 Z';

/// Draws [body] only inside [shape] (path data).
String _within(String shape, Iterable<String> body) {
  final id = 'k${_clipIds++}';
  return '<clipPath id="$id"><path d="$shape"/></clipPath>'
      '<g clip-path="url(#$id)">${body.join()}</g>';
}

/// The point at [t] along a cubic curve from [a] to [d].
List<double> _onCurve(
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
  return [f(0), f(1)];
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

/// A rose head seen from above: a cup and a spiral of petals.
String _roseHead(double cx, double cy, double r) {
  String a(double rr, double dx) => 'a${_n(rr)} ${_n(rr)} 0 0 1 ${_n(dx)} 0';
  return _c(cx, cy, r) +
      _p(
        'M${_n(cx)} ${_n(cy)} ${a(r * .15, r * .3)} ${a(r * .375, -r * .75)} '
        '${a(r * .6, r * 1.2)}',
      );
}

/// A ribbon bow tied at ([cx], [cy]), [s] across.
String _bow(double cx, double cy, double s) {
  final k = s / 24;
  String q(double x, double y) => '${_n(x * k)} ${_n(y * k)}';
  return _p(
        'M${_n(cx)} ${_n(cy)} c${q(-6, -7)} ${q(-12, -4)} ${q(-11, 0)} '
        'c${q(1, 4)} ${q(7, 3)} ${q(11, 0)} '
        'c${q(4, 3)} ${q(10, 4)} ${q(11, 0)} '
        'c${q(1, -4)} ${q(-5, -7)} ${q(-11, 0)} z',
      ) +
      _p('M${_n(cx)} ${_n(cy)} l${q(-5, 9)} M${_n(cx)} ${_n(cy)} l${q(5, 9)}');
}

String _pt(List<double> p) => '${_n(p[0])} ${_n(p[1])}';

Motif _reused(String name) => attuneMotifs.firstWhere((m) => m.name == name);

List<Motif> _withReused(List<Motif> own, List<String> reused) => [
  ...own,
  for (final name in reused) _reused(name),
  ...attuneMotifs.where((m) => m.tier == MotifTier.filler),
];

// ---- Anniversary ----
final List<Motif> _anniversaryOwn = [
  Motif(
    'champagne_toast',
    MotifTier.large,
    [
      for (final side in [-1, 1])
        _g('rotate(${-side * 14} ${50 + side * 24} 84)', [
          _e(50.0 + side * 24, 14, 7, 2.2),
          _p('M${43 + side * 24} 14 c0 20 2 32 7 32 c5 0 7 -12 7 -32'),
          _p(_front(50.0 + side * 24, 24, 6.6, 2)),
          _dot(48.0 + side * 24, 30, 0.9),
          _dot(51.5 + side * 24, 36, 0.8),
          _dot(49.5 + side * 24, 41, 0.7),
          _p('M${48 + side * 24} 18 c0 4 0 8 1 11'),
          _p('M${50 + side * 24} 46 v28'),
          _e(50.0 + side * 24, 76, 9, 2.6),
        ]),
      _p('M50 0 v6 M41 3 l3 4 M59 3 l-3 4'),
      sparkle(30, 6, 3.5),
      sparkle(72, 4, 3),
    ].join(),
  ),
  Motif(
    'ring_box_two',
    MotifTier.medium,
    [
      _behind('${_discD(42, 44, 11)} ${_discD(56, 46, 11)}', [
        _p('M30 52 l4 -32 h48 l-4 32'),
        _p('M36 50 l3 -25 h38 l-3 25'),
      ]),
      _p('M20 60 l10 -8 h1.5 M68 52 h14 l-10 8'),
      _r(20, 60, 52, 24, 3),
      _p('M82 52 v22 l-10 10'),
      _p('M26 66 h40'),
      _c(42, 44, 11),
      _c(42, 44, 8),
      _c(56, 46, 11),
      _c(56, 46, 8),
      _p('M38 31 l2 -4 h4 l2 4 l-4 4 z M38 31 h8'),
      sparkle(12, 34, 4),
      sparkle(90, 22, 3.5),
    ].join(),
  ),
  Motif(
    'years_banner',
    MotifTier.medium,
    [
      _behind('M16 38 C34 32 66 32 84 38 V58 C66 52 34 52 16 58 Z', [
        _p('M24 50 H4 L10 59 L4 68 H24 Z'),
        _p('M76 50 H96 L90 59 L96 68 H76 Z'),
      ]),
      _p('M16 38 C34 32 66 32 84 38 V58 C66 52 34 52 16 58 Z'),
      _p('M16 58 L24 68 M84 58 L76 68'),
      _p('M20 41.5 C36 36.5 64 36.5 80 41.5', extra: _dash),
      _p('M20 54.5 C36 49.5 64 49.5 80 54.5', extra: _dash),
      heart(50, 45.5, 10, filled: true),
      _p('M28 46 h12 M60 46 h12'),
      sparkle(50, 18, 5),
      sparkle(30, 22, 3),
      sparkle(70, 22, 3),
    ].join(),
  ),
  Motif('heart_garland', MotifTier.large, () {
    const a = [4.0, 30.0], b = [30.0, 62.0], c = [70.0, 62.0], d = [96.0, 30.0];
    final out = <String>[
      _p('M${_pt(a)} C${_pt(b)} ${_pt(c)} ${_pt(d)}'),
      _p('M4 30 c-3 -5 2 -9 5 -5 M96 30 c3 -5 -2 -9 -5 -5'),
    ];
    final ts = [0.12, 0.31, 0.5, 0.69, 0.88];
    for (var i = 0; i < ts.length; i++) {
      final p = _onCurve(a, b, c, d, ts[i]);
      final len = i.isEven ? 8.0 : 4.0;
      out
        ..add(_dot(p[0], p[1], 1.4))
        ..add(_p('M${_pt(p)} v${_n(len)}'))
        ..add(heart(p[0], p[1] + len + 6, 14, filled: i.isOdd));
    }
    return out.join();
  }()),
  Motif(
    'framed_photo',
    MotifTier.medium,
    _g('rotate(-6 50 50)', [
      _p('M60 80 l8 12'),
      _r(24, 14, 50, 66, 3),
      _p('M74 16 l4 3 v62 l-4 -1'),
      _r(30, 20, 38, 54, 1.5),
      _behind(
        'M35 64 c0 -10 3 -16 8 -16 c5 0 8 6 8 16 Z ${_discD(42, 40, 5.5)}',
        [_c(56, 38, 5.5), _p('M48 64 c0 -11 3 -17 8 -17 c5 0 8 6 8 17')],
      ),
      _c(42, 40, 5.5),
      _p('M35 64 c0 -10 3 -16 8 -16 c5 0 8 6 8 16'),
      heart(49, 27, 7, filled: true),
      _p('M34 70 h30'),
    ]),
  ),
  Motif(
    'bouquet',
    MotifTier.large,
    [
      _behind('M22 44 L50 94 L78 44 C68 52 60 50 50 56 C40 50 32 52 22 44 Z', [
        _p('M30 34 c-8 -2 -14 -10 -12 -18 c8 2 14 10 12 18 z M24 24 l6 10'),
        _p('M70 34 c8 -2 14 -10 12 -18 c-8 2 -14 10 -12 18 z M76 24 l-6 10'),
        _behind(_discD(50, 40, 10), [
          _behind('${_discD(38, 30, 9)} ${_discD(62, 30, 9)}', [
            _roseHead(50, 18, 9),
          ]),
          _roseHead(38, 30, 9),
          _roseHead(62, 30, 9),
        ]),
        _roseHead(50, 40, 10),
      ]),
      _p('M22 44 L50 94 L78 44 C68 52 60 50 50 56 C40 50 32 52 22 44 Z'),
      _p('M50 56 L50 94 M36 51 L50 94'),
      _bow(50, 74, 22),
    ].join(),
  ),
  Motif(
    'gift_tag',
    MotifTier.medium,
    [
      _p('M21 54 V86 H59 V54 M59 86 L75 76 V44'),
      _p('M36 54 V86 M44 54 V86 M66 81 V51 M70 78 V48'),
      _p('M18 44 H62 V54 H18 Z M62 44 L78 34 V44 L62 54 M18 44 L34 34 H78'),
      _p('M36 44 V54 M44 44 V54 M68 40 V50 M72 37.5 V47.5'),
      _p('M22.8 41 H66.8 M29.2 37 H73.2'),
      _bow(48, 39, 24),
      _p('M48 39 C58 26 68 20 76 20'),
      _g('rotate(-18 84 21)', [
        _p('M78 15 h14 v12 h-14 l-4 -6 z'),
        _c(79, 21, 1.2),
      ]),
      heart(86, 20, 5, filled: true),
    ].join(),
  ),
];

final List<Motif> anniversaryMotifs = _withReused(_anniversaryOwn, [
  'cake',
  'love_letter',
  'polaroids',
  'candle',
  'tulips',
  'heart_balloons',
  'champagne',
  'ring_box',
  'heart',
  'sparkle',
  'daisy',
]);

// ---- Milestone ----
final List<Motif> _milestoneOwn = [
  Motif(
    'number_balloons',
    MotifTier.large,
    [
      _p(
        'M20 57 C22 72 40 80 48 92 M44 53 C42 68 50 80 48 92 '
        'M72 51 C70 70 54 80 48 92',
      ),
      _p('M12 22 L20 14 H25 V48 H29 V54 H11 V48 H16 V26 L13 28 Z'),
      _p('M22 19 v10'),
      _p('M18 57 h4 l-2 -3 z'),
      _e(44, 32, 11, 18),
      _e(44, 32, 4.5, 10),
      _p('M36 22 c1 -3 3 -5 5 -6'),
      _p('M42 53 h4 l-2 -3 z'),
      _g('rotate(8 72 30)', [
        _e(72, 30, 11, 18),
        _e(72, 30, 4.5, 10),
        _p('M64 20 c1 -3 3 -5 5 -6'),
      ]),
      _p('M70 51 h4 l-2 -3 z'),
      _bow(48, 90, 12),
      sparkle(90, 62, 5),
      sparkle(10, 72, 4),
    ].join(),
  ),
  Motif('confetti_burst', MotifTier.medium, () {
    final out = <String>[sparkle(50, 50, 9)];
    for (var i = 0; i < 12; i++) {
      final r = i.isEven ? 36.0 : 24.0;
      final body = switch (i % 3) {
        0 => _r(48, 50 - r - 5, 4, 10, 1),
        1 => _dot(50, 50 - r, 2.2),
        _ => _p('M50 ${_n(50 - r + 4)} c3 -3 -3 -5 0 -8'),
      };
      out.add(_g('rotate(${i * 30 + 15} 50 50)', [body]));
    }
    return out.join();
  }()),
  Motif(
    'party_popper',
    MotifTier.medium,
    [
      _p('M14 88 L30.8 52.8 M14 88 L49.2 71.2'),
      _g('rotate(45 40 62)', [_e(40, 62, 13, 5)]),
      _p('M20.7 73.9 Q26 76 28.1 81.3 M25.8 63.4 Q36 68 38.6 76.2'),
      _p('M42 56 C50 40 38 30 52 18'),
      _p('M48 62 C60 54 70 64 86 52'),
      _p('M46 58 C60 42 66 34 78 30 c4 -1 6 3 2 5'),
      _dot(62, 14, 2),
      _dot(90, 68, 2),
      _g('rotate(30 78 42)', [_r(76, 37, 4, 10, 1)]),
      _p('M60 36 l5 -2 l-1 5 z'),
      sparkle(88, 22, 5),
      sparkle(30, 30, 3.5),
    ].join(),
  ),
  Motif(
    'heart_medal',
    MotifTier.medium,
    [
      _behind('${_discD(50, 64, 20)} M44 36 H56 V44 H44 Z', [
        _behind('M30 6 H42 L54 40 H42 Z', [_p('M70 6 H58 L46 40 H58 Z')]),
        _p('M30 6 H42 L54 40 H42 Z'),
        _p('M34 6 L46 40', extra: _dash),
      ]),
      _r(44, 38, 12, 6, 2),
      _c(50, 64, 20),
      _c(50, 64, 15),
      heart(50, 65, 14, filled: true),
      _p('M37 56 a15 15 0 0 1 6 -6'),
    ].join(),
  ),
  Motif('pennant_string', MotifTier.large, () {
    const a = [4.0, 30.0], b = [32.0, 52.0], c = [68.0, 52.0], d = [96.0, 30.0];
    final out = <String>[_p('M${_pt(a)} C${_pt(b)} ${_pt(c)} ${_pt(d)}')];
    final ts = [0.12, 0.31, 0.5, 0.69, 0.88];
    for (var i = 0; i < ts.length; i++) {
      final p1 = _onCurve(a, b, c, d, ts[i] - 0.075);
      final p2 = _onCurve(a, b, c, d, ts[i] + 0.075);
      final tip = [(p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2 + 24];
      out.add(_p('M${_pt(p1)} L${_pt(tip)} L${_pt(p2)}'));
      final cx = (p1[0] + p2[0] + tip[0]) / 3;
      final cy = (p1[1] + p2[1] + tip[1]) / 3;
      out.add(
        i.isEven
            ? heart(cx, cy - 1, 7, filled: true)
            : _p(
              'M${_n(p1[0] + 3)} ${_n(p1[1] + 5)} L${_n(p2[0] - 3)} ${_n(p2[1] + 5)}',
            ),
      );
    }
    return out.join();
  }()),
  Motif(
    'star_topper',
    MotifTier.medium,
    [
      _p('M44 42 L40 72 M56 42 L60 72'),
      _behind(_starD(50, 26, 24), [_p('M44 42 L46 30 M56 42 L54 30')]),
      _p(_starD(50, 26, 24)),
      _p(_starD(50, 27, 14)),
      _e(50, 74, 32, 8),
      _p('M18 74 V94 M82 74 V94'),
      _p(
        'M18 77 c2 6 6 6 7 0 c1 8 7 8 8 0 c1 6 7 6 8 0 c1 8 7 8 8 0 '
        'c1 6 7 6 8 0 c1 8 7 8 8 0 c1 6 6 6 7 -1',
      ),
      sparkle(84, 16, 4),
      sparkle(16, 22, 3.5),
    ].join(),
  ),
];

// ---- New Year ----
final List<Motif> _newYearOwn = [
  Motif('firework_burst', MotifTier.medium, () {
    final out = <String>[_dot(50, 44, 2.5)];
    for (var i = 0; i < 12; i++) {
      out.add(
        _g('rotate(${i * 30} 50 44)', [
          if (i.isEven) ...[
            _p('M50 36 V14'),
            _dot(50, 9, 2),
          ] else ...[
            _p('M50 32 V22'),
            _c(50, 17, 1.6),
          ],
        ]),
      );
    }
    out.add(_p('M50 96 C48 84 52 74 50 62', extra: _dash));
    return out.join();
  }()),
  Motif('firework_peony', MotifTier.medium, () {
    final out = <String>[sparkle(50, 40, 6)];
    for (var i = 0; i < 8; i++) {
      out.add(_g('rotate(${i * 45} 50 40)', [_dot(50, 28, 1.6)]));
    }
    for (var i = 0; i < 12; i++) {
      out.add(_g('rotate(${i * 30 + 15} 50 40)', [_p('M50 22 V16')]));
    }
    for (var i = 0; i < 16; i++) {
      out.add(_g('rotate(${i * 22.5} 50 40)', [_dot(50, 8, 1.3)]));
    }
    out.add(
      _p(
        'M24 64 c-2 6 -2 12 0 18 M76 64 c2 6 2 12 0 18 '
        'M50 74 v16',
        extra: _dash,
      ),
    );
    return out.join();
  }()),
  Motif('midnight_clock', MotifTier.large, () {
    final out = <String>[
      _behind(_discD(50, 54, 34), [_c(54, 54, 34)]),
      _c(50, 54, 34),
      _c(50, 54, 29),
      _p('M46 20 l-2 -6 h12 l-2 6'),
      _c(50, 9, 4),
    ];
    for (var i = 0; i < 12; i++) {
      out.add(
        _g('rotate(${i * 30} 50 54)', [_p('M50 28 v${i % 3 == 0 ? 6 : 3}')]),
      );
    }
    out
      ..add(_p('M50 54 L47.5 42 L50 36 L52.5 42 Z', extra: _fill))
      ..add(_p('M50 54 L50 31'))
      ..add(_dot(50, 54, 2.5))
      ..add(_p('M30 40 a24 24 0 0 1 8 -9'))
      ..add(sparkle(10, 16, 5))
      ..add(sparkle(92, 20, 4))
      ..add(sparkle(90, 92, 3.5));
    return out.join();
  }()),
  Motif(
    'party_hat',
    MotifTier.medium,
    [
      _p('M28 82 C32 94 68 94 72 82'),
      _p('M26 80 L50 16 L74 80'),
      _e(50, 80, 24, 6),
      _p(_front(50, 60, 16.5, 4.2)),
      _p(_front(50, 40, 9, 2.4)),
      _dot(43, 70, 1.6),
      _dot(57, 69, 1.6),
      _dot(50, 50, 1.6),
      _dot(46, 31, 1.3),
      for (var a = 0; a < 360; a += 45)
        _g('rotate($a 50 12)', [_p('M50 8 V3')]),
      _c(50, 12, 3),
    ].join(),
  ),
  Motif(
    'noisemaker',
    MotifTier.medium,
    [
      _g('rotate(-28 50 50)', [
        _r(6, 46, 14, 8, 2),
        _p('M20 47 L60 36 M20 53 L60 64'),
        _e(60, 50, 4, 14),
        _p('M33 43.4 V56.6 M46 39.9 V60.1'),
        _p('M64 40 l8 -4 M65 46 l9 -1 M65 54 l9 1 M64 60 l8 4'),
      ]),
      _p('M82 16 l6 -4 M86 26 l8 -1 M76 10 l1 -7'),
      sparkle(18, 22, 4),
    ].join(),
  ),
  Motif('disco_ball', MotifTier.large, () {
    final out = <String>[
      _p('M50 0 V14'),
      _r(45, 14, 10, 5, 1.5),
      _c(50, 53, 34),
    ];
    for (final dy in [-24.0, -12.0, 0.0, 12.0, 24.0]) {
      final w = math.sqrt(34 * 34 - dy * dy);
      out.add(
        _p(
          'M${_n(50 - w)} ${_n(53 + dy)} Q50 ${_n(53 + dy + 5)} ${_n(50 + w)} ${_n(53 + dy)}',
        ),
      );
    }
    out
      ..add(_e(50, 53, 12, 34))
      ..add(_e(50, 53, 25, 34))
      ..add(_p('M50 19 V87'))
      ..add(
        _g('rotate(-20 38 38)', [
          '<rect x="34" y="34" width="6" height="5" fill="#000" stroke="none"/>',
        ]),
      )
      ..add(_dot(31, 50, 1.6))
      ..add(sparkle(12, 20, 6))
      ..add(sparkle(88, 84, 5))
      ..add(sparkle(88, 22, 3.5))
      ..add(_p('M8 60 h6 M10 70 l5 -3'));
    return out.join();
  }()),
  Motif('calendar_last_page', MotifTier.medium, () {
    final out = <String>[
      _p('M24 86 v3 h52 v-3'),
      _r(22, 24, 56, 62, 3),
      _r(22, 18, 56, 12, 3),
      _p('M34 23 v-9 a2 2 0 0 1 4 0 v9 M62 23 v-9 a2 2 0 0 1 4 0 v9'),
    ];
    for (var j = 0; j < 3; j++) {
      for (var i = 0; i < 5; i++) {
        if (j == 2 && i == 4) continue;
        out.add(_dot(30.0 + 10 * i, 40.0 + 10 * j, 1.4));
      }
    }
    out
      ..add(heart(70, 60, 8, filled: true))
      ..add(_c(70, 60, 6.5))
      ..add(_p('M54 86 Q66 80 88 76 L78 64'))
      ..add(_p('M54 86 L78 64', extra: _dash))
      ..add(sparkle(90, 14, 4));
    return out.join();
  }()),
  Motif(
    'sparkler',
    MotifTier.small,
    [
      _p('M20 88 L54 42'),
      _p('M20 88 l5 -7', extra: ' stroke-width="7"'),
      for (var a = 0; a < 360; a += 45)
        _g('rotate($a 58 36)', [_p('M58 28 V18')]),
      sparkle(58, 36, 6),
      _dot(80, 20, 1.6),
      _dot(36, 16, 1.6),
      _dot(84, 52, 1.4),
    ].join(),
  ),
];

// ---- Valentine's ----
final List<Motif> _valentinesOwn = [
  Motif(
    'chocolate_box',
    MotifTier.large,
    [
      _behind(_heartD(50, 44, 64), [_p(_heartD(50, 54, 64))]),
      _p('M25.5 35.1 v10 M74.5 35.1 v10'),
      _p(_heartD(50, 44, 64)),
      _within(_heartD(50, 44, 64), [
        _p('M46 0 V100 M54 0 V100 M0 40 H100 M0 48 H100'),
      ]),
      _bow(50, 44, 30),
      sparkle(12, 14, 5),
      sparkle(90, 12, 4),
    ].join(),
  ),
  Motif(
    'single_rose',
    MotifTier.medium,
    [
      _p('M50 48 C50 64 48 78 50 94'),
      _p('M49.5 62 l-4 -2 M50.5 76 l4 -2'),
      _p('M50 70 C40 70 32 62 32 56 C42 56 48 62 50 70 z M50 70 L38 59'),
      _p('M50 82 C60 82 68 74 68 68 C58 68 52 74 50 82 z M50 82 L62 71'),
      _p('M42 46 l-4 6 M58 46 l4 6 M50 48 v5'),
      _behind(_discD(50, 28, 15), [
        _p('M32 30 C32 42 40 48 50 48 C60 48 68 42 68 30'),
      ]),
      _roseHead(50, 28, 15),
      _p('M38 40 c3 3 7 5 11 5'),
    ].join(),
  ),
  Motif(
    'cupids_bow',
    MotifTier.medium,
    _g('rotate(-35 50 50)', [
      _behind('M57 44 H63 V56 H57 Z', [_p('M40 14 C66 26 66 74 40 86')]),
      _p('M40 14 l-4 -3 M40 86 l-4 3'),
      _r(57, 44, 6, 12, 2),
      _p('M40 14 L24 50 L40 86'),
      _p('M24 50 H86'),
      _p('M92 50 L80 44 L83 50 L80 56 Z'),
      _p('M24 50 l-6 -7 h7 l7 7 l-7 7 h-7 z M31 50 l-4 -4 M31 50 l-4 4'),
    ]),
  ),
  Motif(
    'heart_lollipop',
    MotifTier.medium,
    [
      _p('M50 54 V94'),
      heart(50, 34, 48),
      heart(50, 35, 32),
      heart(50, 36, 16, filled: true),
      _p('M33 26 c1 -4 4 -7 8 -8'),
      _bow(50, 68, 22),
    ].join(),
  ),
  Motif(
    'plush_heart',
    MotifTier.medium,
    [
      _behind(_heartD(50, 48, 72), [_e(40, 79, 7, 5), _e(60, 79, 7, 5)]),
      _p('M17 52 c-6 2 -8 8 -4 11 c3 1 6 -1 8 -4'),
      _p('M83 52 c6 2 8 8 4 11 c-3 1 -6 -1 -8 -4'),
      heart(50, 48, 72),
      _p(_heartD(50, 49, 58), extra: _dash),
      _dot(42, 44, 2.2),
      _dot(58, 44, 2.2),
      _p('M45 52 c2 3 8 3 10 0'),
      _e(36, 52, 3, 1.6),
      _e(64, 52, 3, 1.6),
    ].join(),
  ),
  Motif(
    'love_note_string',
    MotifTier.medium,
    [
      _behind(_rectD(47, 16, 6, 20, 2), [
        _p('M4 18 C30 30 70 30 96 18'),
        _g('rotate(6 50 34)', [
          _p('M30 32 H70 V68 L58 80 H30 Z'),
          _p('M58 80 V68 H70'),
          _p('M36 44 h26 M36 52 h28 M36 60 h18'),
          heart(42, 70, 9, filled: true),
        ]),
      ]),
      _r(47, 16, 6, 20, 2),
      _p('M47 25 h6'),
      sparkle(84, 40, 4),
    ].join(),
  ),
  Motif(
    'lips_sticker',
    MotifTier.small,
    _g('rotate(-10 50 50)', [
      _p(_rectD(14, 24, 72, 52, 12)),
      _p(
        'M24 50 C30 40 38 36 44 40 C47 42 49 43 50 43 C51 43 53 42 56 40 '
        'C62 36 70 40 76 50 C66 66 34 66 24 50 Z',
      ),
      _p('M24 50 C36 54 44 50 50 52 C56 50 64 54 76 50'),
      _p('M58 58 c3 0 6 -1 8 -3'),
    ]),
  ),
];

final List<Motif> milestoneMotifs = _withReused(
  [..._milestoneOwn, _newYearOwn.firstWhere((m) => m.name == 'sparkler')],
  [
    'cake',
    'heart_balloons',
    'champagne',
    'camera',
    'polaroids',
    'music_notes',
    'heart',
    'sparkle',
    'leaf',
  ],
);

final List<Motif> newYearMotifs = _withReused(
  [
    ..._newYearOwn,
    ..._milestoneOwn.where(
      (m) => m.name == 'confetti_burst' || m.name == 'party_popper',
    ),
  ],
  ['wine_glasses', 'champagne', 'moon', 'music_notes', 'heart', 'sparkle'],
);

final List<Motif> valentinesMotifs = _withReused(_valentinesOwn, [
  'wine_glasses',
  'bra',
  'tulips',
  'ring_box',
  'heart_balloons',
  'love_letter',
  'candle',
  'eggplant',
  'cat_mask',
  'heart',
  'daisy',
  'sparkle',
]);

// ---- Faith and holiday seasons (owner 2026-12-09, all off by default) ----
// Drawn with care to stay respectful: no scripture, no sacred text, no
// people; everyday things of the season (lanterns, dates, sweets, eggs,
// gifts). Cultural review of these tiles gates production.

/// An egg's path data, [r] its half-width, standing on ([cx], [cy] + r).
String _eggD(double cx, double cy, double r) {
  String q(double x, double y) => '${_n(cx + x * r)} ${_n(cy + y * r)}';
  return 'M${q(0, -1.35)} C${q(-0.72, -1.35)} ${q(-1, -0.25)} ${q(-1, 0.25)} '
      'C${q(-1, 0.75)} ${q(-0.55, 1)} ${q(0, 1)} '
      'C${q(0.55, 1)} ${q(1, 0.75)} ${q(1, 0.25)} '
      'C${q(1, -0.25)} ${q(0.72, -1.35)} ${q(0, -1.35)} Z';
}

/// A crescent: the disc at ([cx], [cy]) less a disc up and to the right.
String _crescent(double cx, double cy, double r) {
  final ix = cx + r * 0.42;
  final iy = cy - r * 0.2;
  final ir = r * 0.8;
  return _behind(_discD(ix, iy, ir), [_c(cx, cy, r)]) +
      _within(_discD(cx, cy, r), [_c(ix, iy, ir)]);
}

/// A small hanging lantern, its top ring at ([cx], [cy]), [s] tall.
String _smallLantern(double cx, double cy, double s) {
  final k = s / 40;
  String q(double x, double y) => '${_n(cx + x * k)} ${_n(cy + y * k)}';
  return _c(cx, cy + 2 * k, 2 * k) +
      _p('M${q(-6, 10)} C${q(-6, 5)} ${q(6, 5)} ${q(6, 10)} Z') +
      _p(
        'M${q(-7, 10)} L${q(-10, 24)} L${q(-6, 34)} L${q(6, 34)} '
        'L${q(10, 24)} L${q(7, 10)} Z M${q(-10, 24)} L${q(10, 24)} '
        'M${q(0, 10)} L${q(0, 34)}',
      ) +
      _p('M${q(-2, 34)} L${q(0, 40)} L${q(2, 34)}');
}

final List<Motif> _christmasOwn = [
  Motif(
    'christmas_tree',
    MotifTier.large,
    [
      _p('M50 18 L32 40 H41 L26 61 H37 L20 82 H80 L63 61 H74 L59 40 H68 Z'),
      _p(_starD(50, 13, 8), extra: _fill),
      _p('M38 49 C46 55 56 53 63 47', extra: _dash),
      _p('M31 72 C44 78 58 76 70 68', extra: _dash),
      _dot(43, 44, 2.2),
      _dot(57, 57, 2.2),
      _dot(39, 66, 2.2),
      _dot(62, 75, 2.2),
      _dot(50, 64, 2.2),
      _r(44, 82, 12, 10, 1.5),
      sparkle(14, 22, 5),
      sparkle(86, 30, 4),
    ].join(),
  ),
  Motif(
    'bauble',
    MotifTier.medium,
    [
      _p('M46 14 C46 5 54 5 54 14'),
      _r(43, 14, 14, 9, 1.5),
      _behind(_rectD(43, 14, 14, 9, 1.5), [_c(50, 54, 32)]),
      _within(_discD(50, 54, 32), [
        _p('M10 46 C30 40 70 40 90 46 M10 62 C30 56 70 56 90 62'),
        _p(
          'M16 54 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 '
          'l6 -5 l6 5',
        ),
        _dot(36, 74, 1.8),
        _dot(50, 77, 1.8),
        _dot(64, 74, 1.8),
      ]),
      _p('M30 38 c4 -6 10 -9 16 -10'),
    ].join(),
  ),
  Motif(
    'gift_box',
    MotifTier.medium,
    [
      _r(20, 46, 60, 44, 2),
      _r(15, 35, 70, 12, 2),
      _p('M44 47 V90 M56 47 V90 M44 35 V47 M56 35 V47'),
      _bow(50, 35, 34),
    ].join(),
  ),
  Motif(
    'stocking',
    MotifTier.medium,
    [
      _p(
        'M36 24 V58 C36 64 31 67 25 71 C14 78 18 93 31 90 '
        'C41 88 52 81 59 73 C63 69 64 65 64 60 V24',
      ),
      _r(31, 10, 38, 14, 4),
      _p('M66 13 c8 -6 14 0 8 6'),
      _p('M20 76 c5 2 8 7 8 13', extra: _dash),
      sparkle(50, 44, 7),
      _dot(40, 17, 1.6),
      _dot(50, 17, 1.6),
      _dot(60, 17, 1.6),
    ].join(),
  ),
  Motif('candy_cane', MotifTier.medium, () {
    const shape =
        'M64 92 V36 C64 12 28 12 28 34 V42 H40 V34 '
        'C40 24 52 24 52 36 V92 Z';
    return [
      _p(shape),
      _within(shape, [
        for (var y = -20; y <= 120; y += 13) _p('M10 ${y + 30} L90 ${y - 10}'),
      ]),
    ].join();
  }()),
  Motif('snowflake', MotifTier.small, () {
    final out = <String>[_c(50, 50, 5)];
    for (var i = 0; i < 6; i++) {
      out.add(
        _g('rotate(${i * 60} 50 50)', [
          _p(
            'M50 45 V8 M50 22 l-9 -9 M50 22 l9 -9 '
            'M50 34 l-6 -6 M50 34 l6 -6',
          ),
        ]),
      );
    }
    return out.join();
  }()),
  Motif(
    'mistletoe',
    MotifTier.small,
    [
      _p('M50 12 V30'),
      _p('M50 30 C36 30 22 44 20 60 C36 58 48 46 50 30 Z M50 30 L30 52'),
      _p('M50 30 C64 30 78 44 80 60 C64 58 52 46 50 30 Z M50 30 L70 52'),
      _dot(44, 38, 4),
      _dot(56, 38, 4),
      _dot(50, 45, 4),
      _bow(50, 22, 26),
    ].join(),
  ),
];

final List<Motif> christmasMotifs = _withReused(_christmasOwn, [
  'mugs',
  'candle',
  'house',
  'music_notes',
  'love_letter',
  'heart',
  'sparkle',
]);

// ---- Easter ----
final List<Motif> _easterOwn = [
  Motif('decorated_egg', MotifTier.large, () {
    final egg = _eggD(50, 56, 34);
    return [
      _p(egg),
      _within(egg, [
        _p('M0 44 H100 M0 58 H100'),
        _p('M10 51 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 l6 -5 l6 5 l6 -5'),
        for (var x = 22.0; x <= 78; x += 11) _dot(x, 30, 2),
        _p('M0 76 C10 71 20 81 30 76 C40 71 50 81 60 76 C70 71 80 81 90 76 C95 74 98 76 100 77'),
      ]),
      _p('M32 24 c3 -5 7 -8 11 -9'),
      sparkle(86, 16, 5),
    ].join();
  }()),
  Motif(
    'bunny',
    MotifTier.medium,
    [
      _behind(_discD(50, 62, 24), [
        _p('M41 42 C30 22 32 6 38 6 C45 6 49 22 47 40'),
        _p('M59 42 C70 22 68 6 62 6 C55 6 51 22 53 40'),
        _p('M41 32 C37 22 37 14 39 12 M59 32 C63 22 63 14 61 12'),
      ]),
      _c(50, 62, 24),
      _dot(41, 58, 2.4),
      _dot(59, 58, 2.4),
      _p('M47 65 h6 l-3 3.5 z', extra: _fill),
      _p('M50 68.5 v3 M50 71.5 c-2 3 -6 3 -7 0 M50 71.5 c2 3 6 3 7 0'),
      _p('M37 67 h-14 M37 71 l-13 4 M63 67 h14 M63 71 l13 4'),
    ].join(),
  ),
  Motif('egg_basket', MotifTier.large, () {
    const front =
        'M12 56 A38 9 0 0 0 88 56 C86 76 74 90 50 90 C26 90 14 76 12 56 Z';
    return [
      _p('M14 56 C14 14 86 14 86 56'),
      _behind(front, [
        _e(50, 56, 38, 9),
        _p(_eggD(34, 50, 9)),
        _p(_eggD(66, 50, 9)),
        _behind('${_eggD(34, 50, 9)} ${_eggD(66, 50, 9)}', [
          _p(_eggD(50, 46, 10)),
        ]),
        _within(_eggD(50, 46, 10), [_p('M30 44 H70 M30 50 H70')]),
        _within(_eggD(66, 50, 9), [
          _dot(62, 46, 1.6),
          _dot(70, 48, 1.6),
          _dot(64, 54, 1.6),
        ]),
      ]),
      _p(front),
      _within(front, [
        _p('M0 70 H100 M0 80 H100'),
        _p('M30 56 V100 M50 56 V100 M70 56 V100'),
      ]),
    ].join();
  }()),
  Motif('chick', MotifTier.medium, () {
    const shell =
        'M22 58 L29 50 L36 58 L43 50 L50 58 L57 50 L64 58 L71 50 L78 58 '
        'C78 80 67 92 50 92 C33 92 22 80 22 58 Z';
    return [
      _behind(shell, [_c(50, 40, 21)]),
      _p(shell),
      _dot(43, 36, 2.3),
      _dot(57, 36, 2.3),
      _p('M46.5 43 L50 48 L53.5 43 Z'),
      _p('M48 19 c-2 -6 1 -9 3 -9 M52 19 c1 -5 5 -6 6 -3'),
      _p('M38 70 l5 6 l-3 6'),
    ].join();
  }()),
  Motif('daffodil', MotifTier.medium, () {
    final out = <String>[
      _p('M50 58 C50 70 48 82 50 95'),
      _p('M50 95 C40 82 36 68 38 56 C45 68 48 82 50 95'),
      _p('M50 95 C61 84 66 72 64 62 C58 72 52 84 50 95'),
    ];
    final petals = <String>[];
    for (var i = 0; i < 6; i++) {
      petals.add(
        _g('rotate(${i * 60} 50 34)', [
          _p('M50 34 C43 26 43 15 50 10 C57 15 57 26 50 34 Z'),
        ]),
      );
    }
    out
      ..add(_behind(_discD(50, 34, 9), petals))
      ..add(_c(50, 34, 9))
      ..add(_c(50, 34, 4.5));
    return out.join();
  }()),
  Motif(
    'hot_cross_bun',
    MotifTier.small,
    [
      _p(
        'M14 66 C12 42 32 30 50 30 C68 30 88 42 86 66 '
        'C86 74 70 78 50 78 C30 78 14 74 14 66 Z',
      ),
      _p('M24 50 C40 44 60 44 76 50 M25 57 C40 51 60 51 75 57'),
      _p('M46 31 C43 46 43 62 46 77 M54 31 C57 46 57 62 54 77'),
      _p('M6 80 C22 92 78 92 94 80'),
    ].join(),
  ),
];

final List<Motif> easterMotifs = _withReused(_easterOwn, [
  'tulips',
  'daisy',
  'picnic_basket',
  'teacup',
  'heart',
  'sparkle',
  'leaf',
]);

// ---- Ramadan ----
final List<Motif> _ramadanOwn = [
  Motif(
    'lantern',
    MotifTier.large,
    [
      _c(50, 7, 4),
      _p('M36 26 C36 16 44 11 50 11 C56 11 64 16 64 26 Z'),
      _r(32, 26, 36, 6, 1.5),
      _p('M34 32 L28 62 L36 78 H64 L72 62 L66 32 Z'),
      _p('M44 32 L42 62 L46 78 M56 32 L58 62 L54 78 M28 62 H72'),
      _p('M47 56 V45 C47 40 53 40 53 45 V56'),
      _r(36, 78, 28, 6, 1.5),
      _p('M46 84 L50 93 L54 84'),
      sparkle(15, 42, 5),
      sparkle(86, 52, 4),
    ].join(),
  ),
  Motif(
    'crescent_star',
    MotifTier.medium,
    [
      _crescent(44, 52, 32),
      _p(_starD(66, 42, 8)),
      sparkle(86, 16, 4),
      _dot(18, 16, 1.6),
    ].join(),
  ),
  Motif(
    'hanging_lanterns',
    MotifTier.medium,
    [
      _p('M4 12 C30 26 70 26 96 12'),
      _p('M24 20.5 V30 M50 23.5 V40 M76 20.5 V30'),
      _smallLantern(24, 30, 34),
      _smallLantern(50, 40, 40),
      _smallLantern(76, 30, 34),
    ].join(),
  ),
  Motif('dates_bowl', MotifTier.medium, () {
    const front =
        'M14 54 A36 9 0 0 0 86 54 C84 74 68 86 50 86 C32 86 16 74 14 54 Z';
    return [
      _behind(front, [
        _e(50, 54, 36, 9),
        _g('rotate(-20 34 48)', [_e(34, 48, 10, 5.5), _p('M27 48 h10')]),
        _g('rotate(-5 66 48)', [_e(66, 48, 10, 5.5), _p('M60 48 h10')]),
        _behind(
          '${_discD(34, 48, 7)} ${_discD(66, 48, 7)}',
          [_e(50, 43, 10, 5.5), _p('M44 43 h10')],
          transform: '',
        ),
      ]),
      _p(front),
      _within(front, [_p('M0 70 H100', extra: _dash)]),
      _p('M38 86 l-3 6 h30 l-3 -6'),
    ].join();
  }()),
  Motif(
    'dallah',
    MotifTier.medium,
    [
      _p('M38 42 C30 54 30 72 34 84 H66 C70 72 70 54 62 42 Z'),
      _p('M42 42 C44 33 44 27 42 21 H58 C56 27 56 33 58 42'),
      _p('M40 21 C40 12 60 12 60 21 Z'),
      _p('M50 12 V7'),
      _c(50, 5, 2),
      _p('M37 52 C25 48 16 36 11 25 L15 23 C21 33 28 41 38 47'),
      _p('M64 47 C80 47 80 72 66 76'),
      _p('M34 76 H66 M40 30 H60'),
    ].join(),
  ),
  Motif(
    'tea_glass',
    MotifTier.small,
    [
      _p('M36 28 L41 82 H59 L64 28 Z'),
      _within('M36 28 L41 82 H59 L64 28 Z', [
        _p('M30 42 H70 M30 68 H70'),
        _p('M37 55 l4 -4 l4 4 l4 -4 l4 4 l4 -4 l4 4 l4 -4'),
      ]),
      _p('M34 86 C40 90 60 90 66 86'),
      _p('M46 22 c-4 -5 4 -8 0 -14 M54 22 c-4 -5 4 -8 0 -14'),
    ].join(),
  ),
];

final List<Motif> ramadanMotifs = _withReused(_ramadanOwn, [
  'moon',
  'teacup',
  'dinner',
  'candle',
  'mugs',
  'heart',
  'sparkle',
]);

// ---- Eid (al-Fitr and al-Adha share one tile) ----
final List<Motif> _eidOwn = [
  Motif('sweets_plate', MotifTier.large, () {
    final out = <String>[
      _e(50, 62, 42, 12),
      _p(_front(50, 66, 42, 12)),
      _p('M8 62 V66 M92 62 V66'),
    ];
    for (final x in [30.0, 50.0, 70.0]) {
      final y = x == 50 ? 50.0 : 58.0;
      out
        ..add(
          _p(
            'M${_n(x - 11)} ${_n(y)} C${_n(x - 11)} ${_n(y - 14)} '
            '${_n(x + 11)} ${_n(y - 14)} ${_n(x + 11)} ${_n(y)} '
            'C${_n(x + 6)} ${_n(y + 3)} ${_n(x - 6)} ${_n(y + 3)} '
            '${_n(x - 11)} ${_n(y)} Z',
          ),
        )
        ..add(
          _p(
            'M${_n(x - 5)} ${_n(y - 2)} L${_n(x - 3)} ${_n(y - 9)} '
            'M${_n(x)} ${_n(y - 1)} V${_n(y - 10)} '
            'M${_n(x + 5)} ${_n(y - 2)} L${_n(x + 3)} ${_n(y - 9)}',
          ),
        );
    }
    out
      ..add(sparkle(16, 24, 5))
      ..add(sparkle(84, 20, 4));
    return out.join();
  }()),
  Motif(
    'eid_balloons',
    MotifTier.medium,
    [
      _p('M36 52 C34 66 40 78 46 94 M64 46 C66 64 58 78 48 94'),
      _behind(_eggD(64, 30, 17), [
        _p(_eggD(36, 36, 17)),
        _p('M33 54 l3 4 l3 -4 z'),
      ]),
      _p(_eggD(64, 30, 17)),
      _p('M61 48 l3 4 l3 -4 z'),
      _within(_eggD(36, 36, 17), [_p(_starD(32, 32, 6))]),
      _within(_eggD(64, 30, 17), [_crescent(62, 28, 9)]),
    ].join(),
  ),
  Motif('bunting', MotifTier.medium, () {
    final out = <String>[_p('M4 20 C30 34 70 34 96 20')];
    const xs = [14.0, 32.0, 50.0, 68.0, 86.0];
    for (var i = 0; i < xs.length; i++) {
      final x = xs[i];
      final top = 20 + 10 * (1 - ((x - 50) / 46) * ((x - 50) / 46));
      out.add(
        _p(
          'M${_n(x - 7)} ${_n(top)} L${_n(x)} ${_n(top + 22)} '
          'L${_n(x + 7)} ${_n(top)}',
        ),
      );
      if (i.isEven) {
        out.add(_dot(x, top + 7, 1.8));
      } else {
        out.add(_p(_starD(x, top + 7, 3.5)));
      }
    }
    out
      ..add(_p('M30 70 C42 76 58 76 70 70', extra: _dash))
      ..add(sparkle(50, 82, 5));
    return out.join();
  }()),
  Motif(
    'eid_card',
    MotifTier.medium,
    [
      _r(16, 22, 68, 56, 3),
      _r(22, 28, 56, 44, 2),
      _crescent(46, 48, 13),
      _p(_starD(60, 42, 4.5)),
      sparkle(86, 14, 4),
    ].join(),
  ),
];

final List<Motif> eidMotifs = _withReused(
  [
    ..._eidOwn,
    ..._ramadanOwn.where(
      (m) =>
          m.name == 'lantern' ||
          m.name == 'crescent_star' ||
          m.name == 'dates_bowl',
    ),
    _christmasOwn.firstWhere((m) => m.name == 'gift_box'),
  ],
  ['cake', 'dinner', 'teacup', 'heart_balloons', 'heart', 'sparkle'],
);
