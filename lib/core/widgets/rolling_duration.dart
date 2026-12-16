import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';

import 'animated_rolling_counter.dart';

/// A duration whose digits roll rather than cut when they change.
///
/// Reads as plain seconds below a minute and m:ss above it — a single
/// rolling seconds counter reaches "300" at the recorder's five-minute
/// ceiling, which reads as a raw number rather than a duration. Each
/// segment is its own counter so both keep the rolling animation.
///
/// Universal: knows nothing about voice messages. Used by the recording
/// scrim and the playback bubble, so a recording and its playback show
/// their time the same way.
class RollingDuration extends StatelessWidget {
  const RollingDuration({
    super.key,
    required this.value,
    this.style,
    this.keyPrefix = 'rolling-duration',
    this.alwaysShowMinutes = false,
  });

  final Duration value;
  final TextStyle? style;

  /// Distinguishes the counters when several are on screen at once.
  final String keyPrefix;

  /// Keeps short values in clock form (for example, 0:23). Recording
  /// surfaces retain the compact seconds-only default.
  final bool alwaysShowMinutes;

  @override
  Widget build(BuildContext context) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds % 60;

    if (minutes == 0 && !alwaysShowMinutes) {
      return AnimatedRollingCounter(
        key: ValueKey('$keyPrefix-seconds'),
        count: value.inSeconds,
        style: style,
      );
    }

    // The colon and the padding 0 sit in the same fixed slot as a rolling
    // digit (AnimatedRollingCounter's digit height), so every character is
    // centred alike. As plain text at the style's own line height they sat
    // a little off the digits (owner 2026-12-12, a playing voice note's
    // "0:06"). Not baseline alignment: the bubble measures this row with
    // IntrinsicWidth, which cannot ask a digit slot for a dry baseline.
    final slotStyle = style ?? DefaultTextStyle.of(context).style;
    // Under reduce motion the counters are plain text too: so is this.
    final slotted = !reduceMotionOf(context);
    Widget plain(String text) =>
        slotted
            ? SizedBox(
              height: (slotStyle.fontSize ?? 24) * 1.2,
              child: Center(child: Text(text, style: style)),
            )
            : Text(text, style: style);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedRollingCounter(
          key: ValueKey('$keyPrefix-minutes'),
          count: minutes,
          style: style,
        ),
        plain(':'),
        // Zero-padded: "1:5" reads as one-and-a-half minutes to as many
        // people as read it as one minute five.
        if (seconds < 10) plain('0'),
        AnimatedRollingCounter(
          key: ValueKey('$keyPrefix-seconds'),
          count: seconds,
          style: style,
        ),
      ],
    );
  }
}
