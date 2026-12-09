import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const double _minTarget = 44;

/// A word ("Done") in a white pill with a soft shadow, as the round back
/// button (owner 2026-11-28): the sheets' and the manual's Done. Without
/// [onPressed] it closes what it is on.
class PillTextButton extends StatelessWidget {
  const PillTextButton({super.key, this.label = 'Done', this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Its own button node, so a screen reader finds it by its word and
    // never runs it into a header's title.
    return Semantics(
      container: true,
      button: true,
      child: DecoratedBox(
      // The round back button's soft shadow.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(BorderRadiusTokens.full),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: scheme.surface,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed ?? () => Navigator.maybePop(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _minTarget,
              minWidth: _minTarget,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
