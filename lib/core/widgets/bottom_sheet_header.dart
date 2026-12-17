import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// Half of what the 44 dp target adds over the label's own height.
const double _tapSlack = 10;

class BottomSheetHeader extends StatelessWidget {
  final String title;

  /// What the button does. Without it, the button closes the sheet.
  final VoidCallback? onPressed;

  /// The button's word: "Done" by default. A sheet whose button saves what
  /// was entered says "Save", so people know to tap it.
  final String? actionLabel;

  /// False for a sheet that closes when something is chosen (a list of
  /// choices): no button, the header keeps its height.
  final bool showAction;

  /// A round close (✕) on the left, before the title, in place of the
  /// word (owner 2026-12-07): "Done" only where something is done. Null
  /// decides it: a plain "Done" that only closes the sheet becomes the
  /// close. True forces it ([onPressed] then closes, as the sheet needs).
  final bool? close;

  /// False greys the action and ignores taps until there is something to
  /// save (Contacts 2026-12-11). True by default: unchanged elsewhere.
  final bool actionEnabled;

  /// With the close only: a button on the right in place of the empty
  /// space (e.g. the location picker's refresh, 2026-12-11). Keep it a
  /// 44 dp target so the header is no taller.
  final Widget? trailing;

  /// An icon before the title, in the primary colour (as Share a win and
  /// I noticed draw theirs, owner 2026-12-12).
  final IconData? icon;
  const BottomSheetHeader({
    super.key,
    required this.title,
    this.onPressed,
    this.actionLabel,
    this.showAction = true,
    this.close,
    this.actionEnabled = true,
    this.trailing,
    this.icon,
  });

  /// Whether the header shows the close in place of its word.
  bool get closes =>
      showAction && (close ?? (onPressed == null && actionLabel == null));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Spec 5 (R5-13, plan review I5): the action is a 44 x 44 dp target
    // (AppTextButton stays shrink-wrapped everywhere else); the vertical
    // padding gives back the difference so the header is no taller.
    final vertical = (Spacing.md.w - _tapSlack).clamp(0.0, double.infinity);
    return Padding(
      // The close sits on the sheet's own edge, in line with the content
      // under it (owner 2026-12-07); a word keeps its inset.
      padding: EdgeInsetsDirectional.fromSTEB(
        closes ? 0 : Spacing.md.w,
        vertical,
        Spacing.md.w,
        vertical,
      ),
      child: Row(
        children: [
          if (closes) ...[
            // The app bar's round close, at the 44 dp target so the header
            // is no taller.
            CircleIconButton(
              icon: Icons.close,
              size: 44,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onPressed ?? () => Navigator.maybePop(context),
            ),
            SizedBox(width: Spacing.sm.w),
          ],
          if (icon case final icon?) ...[
            ExcludeSemantics(child: Icon(icon, color: colorScheme.primary)),
            SizedBox(width: Spacing.sm.w),
          ],
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
          // Every action (Done, Save…) is the white pill with a soft shadow,
          // as the round back button (owner 2026-12-06); 44 dp at least.
          // The close keeps the header's height on its own.
          if (closes)
            trailing ?? const SizedBox(height: 44)
          else if (showAction)
            PillTextButton(
              label: actionLabel ?? l10nOf(context).commonDone,
              enabled: actionEnabled,
              onPressed: onPressed ?? () => Navigator.pop(context),
            )
          else
            const SizedBox(height: 44),
        ],
      ),
    );
  }
}
