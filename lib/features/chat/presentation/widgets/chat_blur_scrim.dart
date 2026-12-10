import 'dart:ui';

import 'package:flutter/material.dart';

/// The chat's blurred, darkened backdrop behind a floating menu: the
/// attach menu and Quick actions (owner 2026-12-10) share it. [progress]
/// (0 to 1) fades the blur and the shade in; a tap anywhere on it calls
/// [onTap].
class ChatBlurScrim extends StatelessWidget {
  const ChatBlurScrim({super.key, required this.progress, this.onTap});

  final double progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 10 * progress,
            sigmaY: 10 * progress,
          ),
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.52 * progress),
          ),
        ),
      ),
    );
  }
}
