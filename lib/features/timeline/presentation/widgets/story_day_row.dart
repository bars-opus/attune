/// The calendar's third source (Plan C, Task 5; spec §5.3;
/// task-5-brief.md). Stories are never copied into `timeline_events` —
/// this row is composed at read time from [storyDayCountsProvider] and
/// sits among the month's items in `timeline_screen.dart`, looking like
/// the Agenda's rows (owner 2026-12-08; spec §3.1).
///
/// **The one thing this widget must never do is filter by expiry.**
/// `storyDayCountsProvider`/`storyDayItemsProvider` already call
/// `list_story_day_counts`/`list_story_day_items`, which INCLUDE expired
/// items by contract (spec §5.5, `story_read_repository.dart`'s own
/// header) — that is the entire point of the feature (spec §1: "leaves
/// the reel... but stays in the couple's calendar forever"). This file
/// does no date arithmetic of its own and trusts the count/items the
/// provider returns exactly as given.
///
/// Tapping a day opens [StoryReelScreen.forDay] — the day-scoped mode
/// added by this task (see that file's header) rather than the
/// author-scoped mode Task 4 built, because a calendar day can hold
/// items from both partners and must show every non-deleted one,
/// expired or not.
library;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart'
    show togetherRowLines;
import 'package:attune/features/stories/presentation/providers/story_providers.dart';
import 'package:attune/features/stories/presentation/screens/story_reel_screen.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_indicators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// One row per calendar day that has at least one story
/// (`list_story_day_counts` omits days with zero, spec §5.5) —
/// [TimelineScreen] renders nothing at all for a day absent from that
/// list, the same "absence means don't draw" posture
/// `storyRingSummaryProvider` uses for authors with no active stories.
class StoryDayRow extends ConsumerWidget {
  const StoryDayRow({
    super.key,
    required this.relationshipId,
    required this.occurredOn,
    required this.itemCount,
    this.lead,
    this.last = false,
    this.thumbnailKey,
  });

  final String relationshipId;
  final DateTime occurredOn;

  /// A leading phrase for the subtitle ("Today", "Fri 5 Dec"), as the
  /// Agenda's rows have.
  final String? lead;

  /// The last row in its card: no divider under it.
  final bool last;

  /// The day's newest story thumbnail, shown as the calendar shows it
  /// (owner 2026-12-08); null keeps the camera icon.
  final String? thumbnailKey;

  /// From `list_story_day_counts` — includes expired, non-deleted items
  /// only (a deleted item's `deleted_at` is not null, so it is excluded
  /// server-side from both this count and the day's items; spec §3.1/
  /// §3.2). This widget does not recompute the count from a separately
  /// fetched item list.
  final int itemCount;

  void _openDay(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => StoryReelScreen.forDay(
              relationshipId: relationshipId,
              occurredOn: occurredOn,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = AppLocalizations.of(context)!.timeline_storyCount(itemCount);
    final lines = togetherRowLines(context);
    // The Agenda's row (TogetherItemRow's look): a tinted circle, the
    // count, and the day.
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.timeline_storiesFromDay(label),
      excludeSemantics: true,
      child: InfoRowWidget(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.xs,
        ),
        icon: Icons.photo_camera_outlined,
        leadingWidget:
            thumbnailKey == null
                ? null
                : CalendarStoryThumbnail(
                  thumbnailKey: thumbnailKey,
                  diameter: 40.h,
                ),
        iconColor: colorScheme.primary,
        backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
        title: label,
        subtitle: MyDateFormat.join([if (lead != null) lead!, AppLocalizations.of(context)!.timeline_storiesWord]),
        titleMaxLines: lines.title,
        subTitleMaxLines: lines.subtitle,
        showDivider: !last,
        disableTrailing: true,
        onTap: () => _openDay(context),
      ),
    );
  }
}

/// Wraps [StoryDayRow] with a loading/error/empty-safe read of
/// [storyDayCountsProvider] for exactly one day — [TimelineScreen] uses
/// this rather than watching the provider itself so its own build stays
/// unchanged for the loading/error branches it already has for events.
///
/// Renders nothing (not a spinner, not an error banner) while the count
/// is loading or fails: a day already shows only rows it has positive
/// data for (spec's own "date with stories shows a row"), so this
/// degrades the same way an empty result would rather than adding a new
/// visible failure mode to a date cell that otherwise only shows events/
/// reminders.
class StoryDayCountRow extends ConsumerWidget {
  const StoryDayCountRow({
    super.key,
    required this.relationshipId,
    required this.occurredOn,
  });

  final String relationshipId;
  final DateTime occurredOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthStart = DateTime(occurredOn.year, occurredOn.month, 1);
    final monthEnd = DateTime(occurredOn.year, occurredOn.month + 1, 0);
    final countsAsync = ref.watch(
      storyDayCountsProvider(
        StoryDayRangeKey(
          relationshipId: relationshipId,
          startOn: monthStart,
          endOn: monthEnd,
        ),
      ),
    );

    final counts = countsAsync.valueOrNull;
    if (counts == null) return const SizedBox.shrink();

    // Since 20260951010000 `list_story_day_counts` returns one row PER
    // AUTHOR per day, so a day both partners posted on yields two rows.
    // `dayItemCount` is the whole day's total and is identical across
    // them — read it from the first match rather than summing
    // `itemCount` (which is now per-author) over the rows.
    final match =
        counts.where((c) {
          final d = c.occurredOn;
          return d.year == occurredOn.year &&
              d.month == occurredOn.month &&
              d.day == occurredOn.day;
        }).toList();
    if (match.isEmpty || match.first.dayItemCount <= 0) {
      return const SizedBox.shrink();
    }

    return StoryDayRow(
      relationshipId: relationshipId,
      occurredOn: occurredOn,
      itemCount: match.first.dayItemCount,
    );
  }
}
