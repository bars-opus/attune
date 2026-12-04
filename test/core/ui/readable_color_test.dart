// Owner 2026-12-02: coloured words keep their colour and still read.
import 'package:attune/core/ui/readable_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const light = Color(0xFFF5F1E8);
  const dark = Color(0xFF121212);

  for (final color in [
    Colors.pink,
    Colors.amber.shade800,
    Colors.deepPurple,
    Colors.teal,
  ]) {
    test('$color reads at 4.5:1 on a light and a dark page', () {
      for (final page in [light, dark]) {
        final shade = readableOn(color, page);
        expect(contrastRatio(shade, page), greaterThanOrEqualTo(4.5));
        // The same colour, only lighter or darker.
        final from = HSLColor.fromColor(color).hue;
        expect((HSLColor.fromColor(shade).hue - from).abs(), lessThan(3));
      }
    });
  }

  test('a colour that already reads is kept', () {
    expect(readableOn(Colors.black, light), Colors.black);
  });
}
