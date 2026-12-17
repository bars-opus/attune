// lib/features/timeline/presentation/screens/timeline_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/features/together/presentation/widgets/together_item_list.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart'
    as planning_providers;
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart'
    as reminders_providers;
import 'package:attune/features/timeline/presentation/widgets/upcoming_reminders_section.dart'
    show remindersByDateInMonth;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart';
import 'package:attune/features/timeline/presentation/widgets/add_moment_or_reminder_sheet.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_strip.dart';
import 'package:attune/features/timeline/presentation/screens/calendar_all_months_screen.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_sheet.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_month_data.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:attune/features/stories/data/story_read_repository.dart'
    show StoryDayCount;
import 'package:attune/features/stories/presentation/providers/story_providers.dart'
    show StoryDayRangeKey, storyDayCountsProvider;
import 'package:attune/features/timeline/presentation/widgets/story_day_row.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({
    super.key,
    this.showAppBar = false,
    this.showOwnAppBar = true,
  });

  /// Whether this instance owns its own Scaffold/scroll controller rather
  /// than relying on an ancestor `NestedScrollView` (see the controller
  /// note below).
  final bool showAppBar;

  /// Whether to render the timeline's own `AppBar` when [showAppBar] is
  /// true. Embedded as a tab under a host screen that already supplies an
  /// `AppBar` (Planning's Calendar tab), this is false so the two do not
  /// stack — while the standalone `/couples-calendar` route keeps its own
  /// bar.
  final bool showOwnAppBar;

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen>
    with AutomaticKeepAliveClientMixin {
  DateTime _focusedMonth = timelineMonthKey(DateTime.now());
  DateTime? _selectedDate;

  /// The week chip picked under the calendar (1–5); null: all of them.
  int? _week;
  final ScrollController _scrollController = ScrollController();

  // Keeps this tab's state (focused month, selected date, scroll position)
  // alive when TabBarView scrolls it off-screen switching tabs, instead of
  // disposing and rebuilding from scratch every time the user comes back
  // to Timeline.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  void _selectDate(DateTime date) => setState(() => _selectedDate = date);

  /// Tapping a date opens that day in a sheet: its stories as a
  /// tappable row, plus the moments and scheduled items on it.
  void _openDaySheet({
    required DateTime date,
    required String? relationshipId,
  }) {
    showCalendarDaySheet(
      context: context,
      relationshipId: relationshipId,
      date: date,
    );
  }

  /// Every month, vertically, with the same marks (the calendar card's
  /// All months button).
  void _openAllMonths(String relationshipId) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CalendarAllMonthsScreen(relationshipId: relationshipId),
    ),
  );

  Map<DateTime, List<ReminderModel>> _remindersByDate(
    List<ReminderModel> reminders,
  ) => remindersByDateInMonth(reminders, _focusedMonth);


  /// Planning dates and to-dos plus this month's Together events, by day:
  /// the calendar's "scheduled" rings and the day sheet's Scheduled list.
  Map<DateTime, List<Object>> _scheduledByDate(
    List<PlanningCalendarEntry> entries,
    List<TogetherItem> together,
  ) => scheduledByDay(entries, together);

  /// The focused month's items in Agenda rows, a card a week (soonest
  /// first), with chips to show all weeks or one.
  Widget _monthItems(
    AsyncValue<List<TogetherItem>> async,
    String relationshipId,
  ) {
    final loaded = async.valueOrNull;
    if (loaded == null) {
      if (async.hasError) {
        return Padding(
          padding: Spacing.allMd,
          child: ErrorStateWidget.from(async.error!),
        );
      }
      return SizedBox(
        height: 200,
        child: PlanningEntriesSkeleton(label: AppLocalizations.of(context)!.timeline_loadingMonth),
      );
    }
    // A reminder's logged memory on its day shows once, as the reminder.
    final items = withoutLinkedMoments(loaded);
    // The month's stories, one row a day (owner 2026-12-08): they're on
    // the calendar too, so they list here, always today or before.
    // Expired ones included, as the calendar keeps them.
    final counts =
        ref
            .watch(
              storyDayCountsProvider(
                StoryDayRangeKey.month(
                  relationshipId: relationshipId,
                  day: _focusedMonth,
                ),
              ),
            )
            .valueOrNull ??
        const <StoryDayCount>[];
    final storyDays = <DateTime, int>{
      for (final c in counts)
        if (c.dayItemCount > 0)
          DateTime(c.occurredOn.year, c.occurredOn.month, c.occurredOn.day):
              c.dayItemCount,
    };
    // Each day's newest thumbnail: the RPC lists its newest-posting
    // author first, so the first one seen for a day.
    final storyThumbs = <DateTime, String?>{};
    for (final c in counts) {
      final d = DateTime(c.occurredOn.year, c.occurredOn.month, c.occurredOn.day);
      storyThumbs.putIfAbsent(d, () => c.newestThumbnailKey);
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final month = _focusedMonth;
    final thisMonth = month.year == now.year && month.month == now.month;
    final monthName = DateFormat.MMMM().format(month);
    int byTime(TogetherItem a, TogetherItem b) {
      final d = a.day.compareTo(b.day);
      if (d != 0) return d;
      return (a.startsAt ?? a.day).compareTo(b.startsAt ?? b.day);
    }

    String dayLead(DateTime day) {
      final diff = day.difference(today).inDays;
      if (diff == 0) return AppLocalizations.of(context)!.timeline_today;
      if (diff == 1) return AppLocalizations.of(context)!.timeline_tomorrow;
      return DateFormat('EEE d MMM').format(day);
    }

    CalendarExtraRow storyRow(DateTime day, int count) => (
      key: 'stories-${day.toIso8601String()}',
      day: day,
      build:
          (last) => StoryDayRow(
            relationshipId: relationshipId,
            occurredOn: day,
            itemCount: count,
            thumbnailKey: storyThumbs[day],
            lead: dayLead(day),
            last: last,
          ),
    );
    if (items.isEmpty && storyDays.isEmpty) {
      return Padding(
        padding: Spacing.allMd,
        child: EmptyStateWidget(
          icon: Icons.calendar_today_outlined,
          title: AppLocalizations.of(context)!.timeline_emptyMonth(monthName),
          subtitle: AppLocalizations.of(context)!.timeline_emptyMonthSub,
        ),
      );
    }
    // The month by week (owner 2026-12-08): days 1–7 are week 1, 8–14
    // week 2, and so on; a 5th only when the month runs past the 28th.
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final weekCount = (lastDay / 7).ceil();
    int weekOf(DateTime day) => ((day.day - 1) ~/ 7) + 1;
    final week = _week != null && _week! <= weekCount ? _week : null;
    final shortMonth = DateFormat.MMM().format(month);
    String weekTitle(int w) {
      final first = (w - 1) * 7 + 1;
      final last = w * 7 > lastDay ? lastDay : w * 7;
      final range = '$first–$last $shortMonth';
      final current = thisMonth && weekOf(today) == w;
      return current ? AppLocalizations.of(context)!.timeline_thisWeek(range) : AppLocalizations.of(context)!.timeline_weekRange(w, range);
    }

    final weeks = [
      for (var w = 1; w <= weekCount; w++)
        if (week == null || week == w)
          (
            week: w,
            items: [
              for (final i in items)
                if (i.day.month == month.month && weekOf(i.day) == w) i,
            ]..sort(byTime),
            stories: [
              for (final e in storyDays.entries)
                if (weekOf(e.key) == w) storyRow(e.key, e.value),
            ],
          ),
    ];
    final shown = [
      for (final w in weeks)
        if (w.items.isNotEmpty || w.stories.isNotEmpty) w,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // All, or one week: sorting chips (owner 2026-12-08).
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            Spacing.md,
            Spacing.md,
            Spacing.md,
            0,
          ),
          child: Row(
            children: [
              for (final w in [null, for (var n = 1; n <= weekCount; n++) n])
                Padding(
                  padding: const EdgeInsets.only(right: Spacing.xs),
                  child: AppFilterChip(
                    key: ValueKey('week-chip-${w ?? 'all'}'),
                    label: w == null ? AppLocalizations.of(context)!.timeline_all : AppLocalizations.of(context)!.timeline_week(w),
                    selected: week == w,
                    // Lighter than the neutral page behind it.
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) => setState(() => _week = w),
                  ),
                ),
            ],
          ),
        ),
        // Week cards open and close as items come and go, or as the
        // chip changes, as on the Agenda.
        AnimatedKeyedColumn(
          children: [
            for (final w in shown)
              TogetherItemSection(
                key: ValueKey('month-week-${w.week}'),
                title: weekTitle(w.week),
                items: w.items,
                extras: w.stories,
                relationshipId: relationshipId,
                lead: (i) => dayLead(i.day),
                today: (i) => i.day.difference(today).inDays == 0,
              ),
            if (shown.isEmpty)
              Padding(
                key: ValueKey('week-empty-$week'),
                padding: const EdgeInsets.all(Spacing.lg),
                child: Text(
                  AppLocalizations.of(context)!.timeline_emptyWeek(week ?? 0),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // AutomaticKeepAliveClientMixin requirement
    final eventsAsync = ref.watch(timelineEventsProvider(_focusedMonth));
    final relationshipIdAsync = ref.watch(currentRelationshipIdProvider);
    final remindersAsync = ref.watch(reminders_providers.remindersListProvider);
    // Range is exactly the focused month's first-to-last day — the ONLY
    // dates CalendarStrip's grid actually renders day numbers for; its
    // leading/trailing offset cells for adjacent months are
    // SizedBox.shrink() and never show a dot, so fetching entries for
    // those dates would fetch data that's never displayed. This also
    // keeps every range comfortably under the 42-day cap (Plan A).
    final planningEntriesAsync =
        relationshipIdAsync.valueOrNull == null
            ? const AsyncValue<List<PlanningCalendarEntry>>.data([])
            : ref.watch(
              planning_providers.planningCalendarEntriesProvider((
                relationshipId: relationshipIdAsync.valueOrNull!,
                start: DateTime(_focusedMonth.year, _focusedMonth.month, 1),
                end: DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0),
              )),
            );

    // This month's Together events, for the calendar and its day sheet.
    final togetherEventsAsync =
        relationshipIdAsync.valueOrNull == null
            ? const AsyncValue<List<TogetherItem>>.data([])
            : ref.watch(
              togetherRangeProvider((
                relationshipId: relationshipIdAsync.valueOrNull!,
                start: DateTime(_focusedMonth.year, _focusedMonth.month, 1),
                end: DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0),
              )),
            );
    final togetherEvents =
        togetherEventsAsync.valueOrNull ?? const <TogetherItem>[];

    return relationshipIdAsync.when(
      data: (relationshipId) {
        if (relationshipId == null) {
          return Center(child: Text(AppLocalizations.of(context)!.timeline_noRelationship));
        }

        // Live: a partner's new moment or reminder refetches this screen.
        ref.watch(timelineAutoRefreshProvider(relationshipId));

        return Scaffold(
          appBar:
              widget.showAppBar && widget.showOwnAppBar
                  ? CircleAppBar(
                    backgroundColor: Colors.transparent,
                  )
                  : null,
          floatingActionButton: Builder(
            // The glass menu grows out of the + button.
            builder:
                (fab) => AppFab(
                  icon: Icons.add,
                  onPressed:
                      () => openAddFlow(
                        context,
                        relationshipId: relationshipId,
                        anchor: globalRectOf(fab),
                      ),
                ),
          ),

          body: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(timelineEventsProvider);
              ref.invalidate(reminders_providers.remindersListProvider);
              ref.invalidate(togetherRangeProvider);
              ref.invalidate(
                planning_providers.planningCalendarEntriesProvider,
              );
            },
            child: CustomScrollView(
              // Standalone (showAppBar: true, own route/Scaffold) keeps its
              // own explicit controller. Embedded (showAppBar: false, the
              // only way PulseTab hosts this) must NOT pass one:
              // NestedScrollView's own doc is explicit that its `body` is
              // built expecting descendants to default to the
              // PrimaryScrollController it provides — an explicit
              // controller here would opt this scrollable out of that
              // coordination entirely, silently reproducing the exact
              // "header doesn't scroll with this tab" bug being fixed.
              controller: widget.showAppBar ? _scrollController : null,
              slivers: [
                if (!widget.showAppBar)
                  // Required only when embedded inside PulseTab's
                  // NestedScrollView — calling this with no NestedScrollView
                  // ancestor (the standalone route) would assert.
                  SliverOverlapInjector(
                    handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                      context,
                    ),
                  ),
                // Calendar strip as SliverToBoxAdapter
                SliverToBoxAdapter(
                  child: eventsAsync.when(
                    data: (events) {
                      // Moments by day for the calendar, less any a
                      // reminder on the same day already stands for.
                      final eventsByDate = momentsByDay(
                        events,
                        remindersByDate: _remindersByDate(
                          remindersAsync.valueOrNull ?? const [],
                        ),
                      );

                      return CardInkWell(
                        padding: const EdgeInsets.only(top: Spacing.lg),
                        child: CalendarStrip(
                          focusedMonth: _focusedMonth,
                          relationshipId: relationshipId,
                          eventsByDate: eventsByDate,
                          remindersByDate: _remindersByDate(
                            remindersAsync.valueOrNull ?? const [],
                          ),
                          planningEntriesByDate: _scheduledByDate(
                            planningEntriesAsync.valueOrNull ?? const [],
                            togetherEvents,
                          ),
                          selectedDate: _selectedDate,
                          onShowAll: () => _openAllMonths(relationshipId),
                          onDaySelected: (date) {
                            _selectDate(date);
                            _openDaySheet(
                              date: date,
                              relationshipId: relationshipId,
                            );
                          },
                          onMonthChanged: (month) {
                            setState(() {
                              _focusedMonth = timelineMonthKey(month);
                              _week = null;
                            });
                            ref.invalidate(
                              timelineEventsProvider(timelineMonthKey(month)),
                            );
                          },
                        ),
                      );
                    },
                    loading:
                        () => CardInkWell(
                          padding: const EdgeInsets.only(top: Spacing.lg),
                          child: CalendarStrip(
                            focusedMonth: _focusedMonth,
                            relationshipId: relationshipId,
                            remindersByDate: _remindersByDate(
                              remindersAsync.valueOrNull ?? const [],
                            ),
                            planningEntriesByDate: _scheduledByDate(
                              planningEntriesAsync.valueOrNull ?? const [],
                              togetherEvents,
                            ),
                            selectedDate: _selectedDate,
                            onShowAll: () => _openAllMonths(relationshipId),
                            onDaySelected: (date) {
                              _selectDate(date);
                            },
                            onMonthChanged: (month) {
                              setState(() {
                                _focusedMonth = timelineMonthKey(month);
                              _week = null;
                              });
                              ref.invalidate(
                                timelineEventsProvider(timelineMonthKey(month)),
                              );
                            },
                            eventsByDate: {},
                          ),
                        ),
                    error:
                        (error, stack) => Center(
                          child: ErrorStateWidget(
                            title: '',
                            subtitle: AppLocalizations.of(context)!.timeline_loadFailed(error.toString()),
                          ),
                        ),
                  ),
                ),
                // The month's items, as the Agenda shows them (owner
                // 2026-12-08): the same rows on the same cards, still to
                // come first, then what's been. A tapped day's own list is
                // its day sheet.
                SliverToBoxAdapter(
                  child: _monthItems(togetherEventsAsync, relationshipId),
                ),
                // Bottom padding
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        );
      },
      loading:
          () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:
          (error, stack) =>
              Scaffold(body: Center(child: ErrorStateWidget.from(error))),
    );
  }
}
