import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// The contrast ratio of [a] and [b] (WCAG 2), from 1 to 21.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [color], or the nearest shade of it that reads at [minimum] on
/// [background] (owner 2026-12-02: coloured words that still read, §2.3):
/// darker on a light page, lighter on a dark one, the hue kept.
Color readableOn(Color color, Color background, {double minimum = 4.5}) {
  if (contrastRatio(color, background) >= minimum) return color;
  final lighten = background.computeLuminance() < 0.18;
  var hsl = HSLColor.fromColor(color);
  for (var i = 0; i < 40; i++) {
    final l = (hsl.lightness + (lighten ? 0.025 : -0.025)).clamp(0.0, 1.0);
    hsl = hsl.withLightness(l);
    final shade = hsl.toColor();
    if (contrastRatio(shade, background) >= minimum || l == 0 || l == 1) {
      return shade;
    }
  }
  return hsl.toColor();
}
