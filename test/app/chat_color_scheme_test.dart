import 'dart:math' as math;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app themes register their semantic chat palettes', () {
    expect(AppTheme.lightTheme.chatColors, same(ChatColorScheme.light));
    expect(AppTheme.darkTheme.chatColors, same(ChatColorScheme.dark));
  });

  test('bubble foreground pairs meet WCAG AA contrast', () {
    for (final palette in [
      for (final (light, dark) in ChatColorScheme.presets.values) ...[
        light,
        dark,
      ],
    ]) {
      expect(
        _contrastRatio(palette.onSenderBubble, palette.senderBubble),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(palette.onReceiverBubble, palette.receiverBubble),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  test('the start palette is kept as it was, to go back to', () {
    expect(ChatColorScheme.startLight.background, const Color(0xFFF7F4EF));
    expect(
      ChatColorScheme.startLight.backgroundAccent,
      const Color(0xFFA9D8BE),
    );
    expect(ChatColorScheme.startLight.pattern, const Color(0xFFE6DACA));
    expect(ChatColorScheme.startLight.patternOpacity, 1.0);
    expect(ChatColorScheme.startLight.senderBubble, const Color(0xFFDCFFC2));
    expect(ChatColorScheme.startLight.receiverBubble, const Color(0xFFFFFEFC));
    expect(ChatColorScheme.startLight.voiceAccent, const Color(0xFF2296F3));
    // Dark keeps its own green rather than the light blue: tried and
    // reverted, the blue read worse against the dark bubble. Pinned so the
    // divergence is deliberate rather than drift.
    expect(ChatColorScheme.startDark.voiceAccent, const Color(0xFFB6FD9D));
  });

  test('time and tick text stays readable on every new bubble', () {
    // The start palette's lime bubble fell short (2.75:1); kept as it was.
    for (final MapEntry(key: name, value: (light, dark))
        in ChatColorScheme.presets.entries) {
      // Neutral keeps the start bubbles, only the background differs.
      if (name == 'start' || name == 'neutral') continue;
      for (final palette in [light, dark]) {
        expect(
          _contrastRatio(palette.senderMetadata, palette.senderBubble),
          greaterThanOrEqualTo(3),
        );
        expect(
          _contrastRatio(palette.receiverMetadata, palette.receiverBubble),
          greaterThanOrEqualTo(3),
        );
      }
    }
  });
}

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = _relativeLuminance(foreground);
  final backgroundLuminance = _relativeLuminance(background);
  final high = math.max(foregroundLuminance, backgroundLuminance);
  final low = math.min(foregroundLuminance, backgroundLuminance);
  return (high + 0.05) / (low + 0.05);
}

double _relativeLuminance(Color color) {
  double linearize(double channel) {
    return channel <= 0.04045
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linearize(color.r) +
      0.7152 * linearize(color.g) +
      0.0722 * linearize(color.b);
}
