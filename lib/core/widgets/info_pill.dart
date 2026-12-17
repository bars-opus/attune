import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// A small fact as a soft, fully rounded pill (owner 2026-12-06, after the
/// "Coffee catch up" reference): the card colour on the page, no hard
/// border, a quiet icon (or any [leading], such as a progress ring) and the
/// words. [error] puts the words and icon in the error colour; [onDismiss]
/// adds a close button; [onTap] makes the whole pill a button ([tapHint]
/// says where it goes, for screen readers).
class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.error = false,
    this.onDismiss,
    this.dismissTooltip,
    this.onTap,
    this.tapHint,
  });

  final String label;
  final IconData? icon;

  /// In place of [icon].
  final Widget? leading;
  final bool error;
  final VoidCallback? onDismiss;
  final String? dismissTooltip;
  final VoidCallback? onTap;
  final String? tapHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = error ? scheme.error : scheme.onSurfaceVariant;
    final lead =
        leading ?? (icon == null ? null : Icon(icon, size: 16, color: ink));
    final radius = BorderRadius.circular(BorderRadiusTokens.full);
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (lead != null) ...[lead, const SizedBox(width: Spacing.xs + 2)],
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: error ? scheme.error : scheme.onSurface,
            ),
          ),
        ),
        if (onDismiss != null)
          IconButton(
            tooltip: dismissTooltip ?? l10nOf(context).core_dismiss,
            onPressed: onDismiss,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Icon(Icons.close_rounded, size: 16, color: ink),
          ),
      ],
    );
    final padding = EdgeInsetsDirectional.only(
      start: Spacing.smMd,
      end: onDismiss == null ? Spacing.smMd : Spacing.xs,
      top: 6,
      bottom: 6,
    );
    final pill = Container(
      key: const ValueKey('info-pill-box'),
      padding: onTap == null ? padding : null,
      clipBehavior: onTap == null ? Clip.none : Clip.antiAlias,
      decoration: BoxDecoration(color: scheme.surface, borderRadius: radius),
      child:
          onTap == null
              ? row
              // The ripple inside the pill's own shape.
              : Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(padding: padding, child: row),
                ),
              ),
    );
    if (onTap == null) return Semantics(container: true, child: pill);
    // Tappable: the pill stays its size, the tap area is the full 48 tall
    // (the gap above and below it taps too). One button for screen
    // readers; a close button, if any, stays its own.
    return Semantics(
      container: true,
      button: true,
      label: onDismiss == null ? label : null,
      hint: tapHint,
      onTap: onTap,
      excludeSemantics: onDismiss == null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(widthFactor: 1, child: pill),
        ),
      ),
    );
  }
}
