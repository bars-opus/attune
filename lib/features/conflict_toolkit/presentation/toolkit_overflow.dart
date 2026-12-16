import 'package:attune/core/widgets/line_with_read_more.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/features/safety/presentation/outside_perspective_screen.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Every toolkit tool's overflow carries the outside-perspective card
/// (research 06 B10; plan review I17).
class ToolkitOverflowButton extends StatelessWidget {
  const ToolkitOverflowButton({super.key, this.circle = false});

  /// The app's white circle button (CircleIconButton's look), as app bars
  /// have it, instead of a bare icon (owner 2026-12-16: In a hard moment).
  final bool circle;

  @override
  Widget build(BuildContext context) => GlassMenuButton<int>(
    tooltip: AppLocalizations.of(context)!.toolkit_more,
    circleIcon: circle ? Icons.more_vert : null,
    icon: circle ? null : Icon(Icons.more_vert, color: IconTheme.of(context).color),
    onSelected:
        (_) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const OutsidePerspectiveScreen(),
          ),
        ),
    itemBuilder:
        (_) => [
          GlassMenuItem(value: 0, label: AppLocalizations.of(context)!.toolkit_outsidePerspective),
        ],
  );
}

/// The shared top row of a toolkit sheet.
class ToolkitSheetTitle extends StatelessWidget {
  const ToolkitSheetTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.circleMore = true,
    this.onReadMore,
  });

  final String title;
  final String? subtitle;

  /// "Read more" on its own line under [subtitle] (owner 2026-12-16).
  final VoidCallback? onReadMore;

  /// More as the app's white circle button: every hard-moment sheet
  /// (owner 2026-12-16).
  final bool circleMore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                if (onReadMore case final readMore?)
                  LineWithReadMore(
                    line: subtitle!,
                    onReadMore: readMore,
                    ownLine: true,
                    style: text.bodySmall,
                    color: scheme.onSurfaceVariant,
                  )
                else
                  Text(
                    subtitle!,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ],
          ),
        ),
        ToolkitOverflowButton(circle: circleMore),
      ],
    );
  }
}
