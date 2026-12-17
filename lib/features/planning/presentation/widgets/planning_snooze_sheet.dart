// "Remind me again" (plan
// docs/superpowers/plans/2026-12-04-planning-workspace-round1.md, Task 12):
// offered once when a plan is opened from a single-item reminder push.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// When to be reminded again: in an hour, or at 09:00 tomorrow (local).
/// Not now (or put away): null.
Future<DateTime?> showPlanningSnoozeSheet(BuildContext context) =>
    showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      builder: (_) => const _SnoozeSheet(),
    );

class _SnoozeSheet extends StatelessWidget {
  const _SnoozeSheet();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.add(const Duration(hours: 1));
    final morning = DateTime(now.year, now.month, now.day + 1, 9);
    final primary = Theme.of(context).colorScheme.primary;
    final l = AppLocalizations.of(context)!;
    Widget row(IconData icon, String title, DateTime at) => InfoRowWidget(
      icon: icon,
      showAvatar: false,
      iconSize: 20.h,
      iconColor: primary,
      title: title,
      subtitle: MyDateFormat.toTime(at),
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      showDivider: false,
      onTap: () => Navigator.of(context).pop(at),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          0,
          Spacing.lg,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BottomSheetHeader(
              title: l.planning_snoozeTitle,
              actionLabel: l.planning_snoozeNotNow,
              onPressed: () => Navigator.of(context).pop(),
            ),
            row(Icons.schedule_rounded, l.planning_snoozeInHour, hour),
            row(Icons.wb_sunny_outlined, l.planning_snoozeTomorrow, morning),
          ],
        ),
      ),
    );
  }
}
