import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/widgets/app_radio.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One answer in a "choose one" list: the app's one choice card, in the
/// style of Welcome's path cards (owner 2026-11-30). 48 dp at least, read
/// as one item with its helper line, its radio state announced.
class AppChoiceCard extends StatelessWidget {
  const AppChoiceCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.helper,
    this.enabled = true,
    this.labelStyle,
    this.multiple = false,
    this.large = false,
    this.centered = false,
    this.leading,
    this.pill = false,
    this.indicator = true,
    this.trailing,
    this.helperStyle,
  });

  final String label;
  final String? helper;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  /// Where the list sits among smaller rows; null is the card's own.
  final TextStyle? labelStyle;

  /// One of several that may be chosen: a tick box, not a radio.
  final bool multiple;

  /// A little taller than the list's own, with Welcome's gap (owner
  /// 2026-12-02), for a
  /// question's few big answers.
  final bool large;

  /// The words in the card's middle (owner 2026-12-02); the radio stays
  /// at the end, balanced by a space as wide at the start.
  final bool centered;

  /// Before the words (e.g. an icon in a tinted circle). Null: none, as
  /// before.
  final Widget? leading;

  /// Fully rounded ends (owner 2026-12-08), instead of the card's corners.
  final bool pill;

  /// False: no radio or tick box, and no space kept for one (owner
  /// 2026-12-16): a tap moves straight on, so there is nothing to show
  /// as chosen. Read as a plain button.
  final bool indicator;

  /// After the words, where the radio would be (e.g. a forward arrow on a
  /// card that opens something, owner 2026-12-16). Null: none, as before.
  final Widget? trailing;

  /// The helper line's style; null is the card's own (bodyMedium).
  final TextStyle? helperStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final helper = this.helper;
    void tap() {
      // The app's one touch for choosing (owner 2026-12-02).
      if (!selected || multiple) selectionHaptic();
      onTap();
    }

    final ink = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return Padding(
      padding: EdgeInsets.only(bottom: large ? 10.h : Spacing.sm),
      child: Semantics(
        container: true,
        button: true,
        enabled: enabled,
        inMutuallyExclusiveGroup: multiple || !indicator ? null : true,
        checked: indicator ? selected : null,
        label: [label, if (helper != null) helper].join('. '),
        // A screen reader can choose it too.
        onTap: enabled ? tap : null,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: CardInkWell(
              onTap: enabled ? tap : null,
              margin: EdgeInsets.zero,
              elevation: 0.5,
              borderRadius:
                  pill
                      ? BorderRadius.circular(BorderRadiusTokens.full)
                      : BorderRadiusTokens.xlAll,
              borderColor: Colors.transparent,
              color: selected ? scheme.primaryContainer : scheme.surface,
              padding: EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: large ? 16.h : Spacing.smMd,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 24),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: Spacing.smMd),
                    ] else if (centered && indicator)
                      SizedBox(width: (multiple ? 22 : 18) + Spacing.sm),
                    Expanded(
                      // A tick box is smaller than the radio, so its text
                      // gets the height back (owner 2026-12-02).
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: multiple ? Spacing.xs : 0,
                        ),
                        child: Column(
                        crossAxisAlignment:
                            centered
                                ? CrossAxisAlignment.center
                                : CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            textAlign:
                                centered ? TextAlign.center : TextAlign.start,
                            style: (labelStyle ??
                                    theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ))
                                ?.copyWith(color: ink),
                          ),
                          if (helper != null) ...[
                            const SizedBox(height: Spacing.xs),
                            Text(
                              helper,
                              textAlign:
                                  centered
                                      ? TextAlign.center
                                      : TextAlign.start,
                              style: (helperStyle ??
                                      theme.textTheme.bodyMedium)
                                  ?.copyWith(
                                color:
                                    selected
                                        ? ink
                                        : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: Spacing.smMd),
                      trailing!,
                    ],
                    if (indicator) const SizedBox(width: Spacing.sm),
                    if (!indicator)
                      const SizedBox.shrink()
                    else if (multiple)
                      Icon(
                        selected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 22,
                        color: selected ? scheme.primary : scheme.outline,
                      )
                    else
                      AppRadio(
                      selected: selected,
                      duration:
                          reduceMotionOf(context)
                              ? Duration.zero
                              : kSelectionDuration,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
