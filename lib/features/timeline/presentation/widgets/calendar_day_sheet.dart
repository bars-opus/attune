/// The modal bottom sheet a calendar date opens: that day's stories as a
/// tappable thumbnail row, plus the day's logged moments and anything
/// scheduled on it.
///
/// Replaces the previous inline "selected day" section for everything
/// that already happened — the inline section below the calendar now
/// carries UPCOMING items only. Tapping a date is the way to look at a
/// past day.
///
/// Like every other stories read path, this filters nothing by expiry:
/// `list_story_day_items` includes expired items by contract, which is
/// the whole point of expiry hiding an item from the reel rather than
/// removing it from the calendar (stories spec §1, §3.2).
library;

import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/timeline/presentation/widgets/add_moment_or_reminder_sheet.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/stories/data/story_read_repository.dart'
    show StoryDayCount;
import 'package:attune/features/stories/domain/story_day_rings.dart';
import 'package:attune/features/stories/domain/story_ring_copy.dart';
import 'package:attune/features/stories/presentation/providers/story_providers.dart';
import 'package:attune/features/stories/presentation/screens/story_reel_screen.dart';
import 'package:attune/features/stories/presentation/widgets/story_ring.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart'
    show PlanningRowsCardSkeleton;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/together/presentation/widgets/together_item_list.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz_providers;

/// Opens the day sheet for [date].
/// The day sheet's height, as a share of the screen: the same for every
/// day, loading or loaded.
const double kCalendarDaySheetHeightFactor = 0.6;

Future<void> showCalendarDaySheet({
  required BuildContext context,
  required String? relationshipId,
  required DateTime date,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder:
        (sheetContext) => CalendarDaySheet(
          relationshipId: relationshipId,
          date: date,
          // The day closes first, so what's added shows on the calendar
          // rather than under a sheet that won't update.
          onAdd:
              relationshipId == null
                  ? null
                  : () {
                    Navigator.of(sheetContext).pop();
                    openAddFlow(
                      context,
                      relationshipId: relationshipId,
                      day: date,
                    );
                  },
        ),
  );
}

class CalendarDaySheet extends ConsumerWidget {
  const CalendarDaySheet({
    super.key,
    required this.relationshipId,
    required this.date,
    this.onAdd,
  });

  final String? relationshipId;
  final DateTime date;

  /// "Add to this day"; hidden when null.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final rel = relationshipId;
    // The day's items, from the same month read the calendar uses (so it's
    // usually there already), live: one deleted or added here shows.
    final monthItems =
        rel == null
            ? const AsyncValue<List<TogetherItem>>.data([])
            : ref.watch(
              togetherRangeProvider((
                relationshipId: rel,
                start: DateTime(date.year, date.month, 1),
                end: DateTime(date.year, date.month + 1, 0),
              )),
            );
    final day = DateTime(date.year, date.month, date.day);
    final items = withoutLinkedMoments([
      for (final i in monthItems.valueOrNull ?? const <TogetherItem>[])
        if (i.day == day) i,
    ])..sort(
      (a, b) => (a.startsAt ?? a.day).compareTo(b.startsAt ?? b.day),
    );
    final loading = monthItems.valueOrNull == null && !monthItems.hasError;
    // Until both the day's items and its stories are known, the skeleton;
    // then everything at once.
    final settled =
        !loading && (rel == null || !_dayStoriesLoading(ref, rel, date));
    // Read from the first frame, so the rings name the partner the moment
    // the day lands (not "Your partner" first).
    ref.watch(quiz_providers.partnerNameProvider);

    return SafeArea(
      // One height whatever the day holds (owner 2026-12-08): the sheet
      // doesn't jump as its stories and items load; a full day scrolls.
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * kCalendarDaySheetHeightFactor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          // Always the full width: while a day's stories are still loading
          // there's only short text here, and the sheet would otherwise
          // shrink around it until the stories arrive.
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              MyDateFormat.toDate(date),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (onAdd != null)
                            // The app's circle button, as in its bars
                            // (owner 2026-12-09).
                            CircleIconButton(
                              icon: Icons.add_rounded,
                              tooltip: AppLocalizations.of(context)!.timeline_addToThisDay,
                              onPressed: onAdd,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (rel != null && settled)
                        _StoriesSection(relationshipId: rel, date: date),
                    ],
                  ),
                ),
                // The day's plans, reminders and moments as the Agenda
                // shows them (owner 2026-12-08).
                if (!settled) const _DaySkeleton(),
                if (rel != null && settled)
                  AnimatedKeyedColumn(
                    children: [
                      if (items.isNotEmpty)
                        TogetherItemSection(
                          key: const ValueKey('day-items'),
                          title: AppLocalizations.of(context)!.timeline_whatsOn,
                          items: items,
                          relationshipId: rel,
                          closeFirst: true,
                        ),
                    ],
                  ),
                if (items.isEmpty && settled)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.timeline_dayEmpty,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The day's stories as one ring per author, matching the Conversations
/// rings, each opening that author's own stories (04 #4). Counts come from
/// the whole day (`list_story_day_counts`), not the first page; expired
/// stories are included (spec §1/§3.2). A failed read says so, with Retry
/// (04 #5); a read in flight holds the place.
class _StoriesSection extends ConsumerWidget {
  const _StoriesSection({required this.relationshipId, required this.date});

  final String relationshipId;
  final DateTime date;

  void _openReel(BuildContext context, String authorId) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => StoryReelScreen.forDay(
              relationshipId: relationshipId,
              occurredOn: date,
              dayAuthorId: authorId,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final myId = ref.watch(currentUserProvider)?.id;
    // Watched from the first frame, so the partner's real name is ready
    // when the rings land (as on the Conversations rings).
    final partnerName =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull;
    final dayKey = StoryDayKey(
      relationshipId: relationshipId,
      occurredOn: date,
    );
    final monthKey = StoryDayRangeKey.month(
      relationshipId: relationshipId,
      day: date,
    );
    final itemsAsync = ref.watch(storyDayItemsProvider(dayKey));
    final countsAsync = ref.watch(storyDayCountsProvider(monthKey));
    final day = storyDayAuthorRings(
      day: date,
      counts: countsAsync.valueOrNull,
      items: itemsAsync.valueOrNull,
      myId: myId,
    );

    // The month's counts are usually cached by the grid. From a Wave 5
    // server they carry the partner's unviewed count, so the rings draw
    // right without the day's items. An older server's do not: until the
    // items first land, hold the place rather than draw the ring all-seen,
    // then bright (fix round 1, M-3). A failed items read falls through to
    // the counts. The day's items are still read with Wave 5 counts: on a
    // day of 50 stories or fewer they are the fresher read and win over a
    // month cached before a view (storyDayAuthorRings).
    final countsKnowUnviewed = _countsKnowUnviewed(
      day,
      countsAsync.valueOrNull,
      date,
      myId,
    );
    if (_storiesStillLoading(
      day: day,
      countsAsync: countsAsync,
      itemsAsync: itemsAsync,
      countsKnowUnviewed: countsKnowUnviewed,
    )) {
      return const _StoriesLoading();
    }

    if (day.rings.isEmpty) {
      final known = countsAsync.hasValue || itemsAsync.hasValue;
      if (known) return const SizedBox.shrink();
      return _StoriesLoadError(
        onRetry: () {
          ref.invalidate(storyDayCountsProvider(monthKey));
          unawaited(ref.read(storyDayItemsProvider(dayKey).notifier).refresh());
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.timeline_storyCount(day.total),
          style: textTheme.labelLarge,
        ),
        const SizedBox(height: Spacing.sm),
        SizedBox(
          height: kStoryRingOuterDiameter + 4,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: day.rings.length,
            separatorBuilder: (_, __) => const SizedBox(width: Spacing.md),
            itemBuilder: (_, index) {
              final ring = day.rings[index];
              return _AuthorDayRing(
                key: ValueKey('day-story-ring-${ring.authorId}'),
                ring: ring,
                isMine: ring.authorId == myId,
                partnerName: partnerName,
                onTap: () => _openReel(context, ring.authorId),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// One author's ring for one calendar day.
class _AuthorDayRing extends ConsumerWidget {
  const _AuthorDayRing({
    super.key,
    required this.ring,
    required this.isMine,
    required this.partnerName,
    required this.onTap,
  });

  final StoryDayAuthorRing ring;
  final bool isMine;
  final String? partnerName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = ring.thumbnailKey;
    final url =
        key == null
            ? null
            : ref.watch(storyMediaSignedUrlProvider(key)).valueOrNull;
    return StoryRing(
      isMine: isMine,
      hasStories: true,
      // No + on a past day: a capture posts to today.
      showPlusBadge: false,
      segmentCount: ring.count,
      unviewedCount: ring.unviewed,
      thumbnailUrl: url,
      thumbnailCacheKey: key,
      onTap: onTap,
      semanticLabel: storyDayRingLabel(
        AppLocalizations.of(context)!,
        mine: isMine,
        count: ring.count,
        partnerName: partnerName,
      ),
    );
  }
}

/// Whether a day's stories are still on their way: nothing to draw yet,
/// and no failure to say. The section holds its place by it, and the sheet
/// shows its skeleton by it.
bool _storiesStillLoading({
  required ({int total, List<StoryDayAuthorRing> rings}) day,
  required AsyncValue<List<StoryDayCount>> countsAsync,
  required AsyncValue<Object?> itemsAsync,
  required bool countsKnowUnviewed,
}) {
  if (!itemsAsync.hasValue && !itemsAsync.hasError && !countsKnowUnviewed) {
    return true;
  }
  return day.rings.isEmpty &&
      !(countsAsync.hasValue || itemsAsync.hasValue) &&
      (countsAsync.isLoading || itemsAsync.isLoading);
}

/// [date]'s stories, read as [_StoriesSection] reads them: still loading?
bool _dayStoriesLoading(WidgetRef ref, String relationshipId, DateTime date) {
  final myId = ref.watch(currentUserProvider)?.id;
  final itemsAsync = ref.watch(
    storyDayItemsProvider(
      StoryDayKey(relationshipId: relationshipId, occurredOn: date),
    ),
  );
  final countsAsync = ref.watch(
    storyDayCountsProvider(
      StoryDayRangeKey.month(relationshipId: relationshipId, day: date),
    ),
  );
  final day = storyDayAuthorRings(
    day: date,
    counts: countsAsync.valueOrNull,
    items: itemsAsync.valueOrNull,
    myId: myId,
  );
  final countsKnowUnviewed = _countsKnowUnviewed(
    day,
    countsAsync.valueOrNull,
    date,
    myId,
  );
  return _storiesStillLoading(
    day: day,
    countsAsync: countsAsync,
    itemsAsync: itemsAsync,
    countsKnowUnviewed: countsKnowUnviewed,
  );
}

/// The month's counts carry the partner's unviewed count (a Wave 5
/// server), so the rings can draw right before the day's items land.
bool _countsKnowUnviewed(
  ({int total, List<StoryDayAuthorRing> rings}) day,
  List<StoryDayCount>? counts,
  DateTime date,
  String? myId,
) =>
    day.rings.isNotEmpty &&
    (counts ?? const <StoryDayCount>[])
        .where(
          (c) =>
              c.occurredOn.year == date.year &&
              c.occurredOn.month == date.month &&
              c.occurredOn.day == date.day &&
              c.authorId != myId,
        )
        .every((c) => c.unviewedCount != null);

/// The whole day on its way (owner 2026-12-08): the app's skeleton in the
/// shape of the day's card, then the day at once — nothing grows, shrinks
/// or moves as its parts arrive.
class _DaySkeleton extends StatelessWidget {
  const _DaySkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.timeline_loadingDay,
    child: const ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SchimmerSkeletonBar(widthFactor: 0.22),
            SizedBox(height: Spacing.sm),
            PlanningRowsCardSkeleton(rows: [0.6, 0.45, 0.7]),
          ],
        ),
      ),
    ),
  );
}

/// A read in flight: one neutral ring in the place the rings will take.
class _StoriesLoading extends StatelessWidget {
  const _StoriesLoading();

  // Nothing drawn while the day's stories load (owner 2026-12-08: the grey
  // circle read as an empty ring), but the rings' space is kept so what's
  // below doesn't move when they arrive. A screen reader still hears it.
  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.timeline_loadingStories,
    child: const Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: SizedBox.square(dimension: kStoryRingOuterDiameter),
    ),
  );
}

/// The day's stories could not be read (04 #5): say so, offer Retry.
class _StoriesLoadError extends StatelessWidget {
  const _StoriesLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.error_outline_rounded,
                size: IconSizes.sm,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.timeline_dayStoriesFailed,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(AppLocalizations.of(context)!.timeline_retry),
            ),
          ],
        ),
      ),
    );
  }
}
