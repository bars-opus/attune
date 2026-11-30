import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';

/// A round icon button on a white circle with a soft shadow, as iOS sheets
/// and WhatsApp have for close and back (owner 2026-11-28). It sits on the
/// app's neutral background beside the white search field and cards. Use
/// it on plain pages; glass (lib/core/ui/glass) is for what floats over
/// content.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = defaultSize,
    this.iconSize = IconSizes.md,
  });

  static const double defaultSize = 48;

  final IconData icon;
  final VoidCallback? onPressed;

  /// Read by screen readers and shown on long press.
  final String tooltip;

  /// The circle, which is also the tap target (48: Android's minimum).
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        excludeSemantics: true,
        onTap: onPressed,
        child: DecoratedBox(
          // Softer than the search field's (owner 2026-11-30).
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            color: scheme.surface,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: size,
                child: Icon(
                  icon,
                  size: iconSize,
                  color:
                      enabled
                          ? scheme.onSurface
                          : scheme.onSurface.withValues(alpha: 0.38),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The platform's back arrow, centred for a circle (iOS's chevron, the
/// arrow elsewhere); both turn round right to left.
IconData circleBackIcon(BuildContext context) =>
    switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => Icons.arrow_back_ios_new,
      _ => Icons.arrow_back,
    };
