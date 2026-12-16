// The Month tab lists its month's items as the Agenda shows them (owner
// 2026-12-08): the same rows on the same cards, still to come first.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart'
    as planning_providers;
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show partnerNameProvider;
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart'
    show RemindersListNotifier, remindersListProvider;
import 'package:attune/features/stories/data/story_read_repository.dart';
import 'package:attune/features/stories/presentation/providers/story_providers.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_indicators.dart'
    show CalendarStoryThumbnail;
import 'package:attune/features/timeline/presentation/widgets/story_day_row.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart';
import 'package:attune/features/timeline/presentation/screens/timeline_screen.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Reminders extends RemindersListNotifier {
  @override
  Future<List<ReminderModel>> build() async => const [];
}

TogetherItem _event(String id, DateTime day, String title) => TogetherItem(
  kind: TogetherItemKind.event,
  id: id,
  date: day,
  allDay: true,
  title: title,
  participantIds: const ['ama', 'kofi'],
);

Future<void> _pump(
  WidgetTester t,
  List<TogetherItem> items, {
  List<StoryDayCount> stories = const [],
}) async {
  t.view.physicalSize = const Size(1170, 4000);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        currentRelationshipIdProvider.overrideWith((ref) async => 'r1'),
        timelineAutoRefreshProvider.overrideWith((ref, id) {}),
        timelineEventsProvider.overrideWith((ref, month) async => const []),
        currentUserIdProvider.overrideWithValue('ama'),
        currentUserProvider.overrideWithValue(null),
        remindersListProvider.overrideWith(_Reminders.new),
        planning_providers.planningCalendarEntriesProvider.overrideWith(
          (ref, a) async => const [],
        ),
        togetherRangeProvider.overrideWith((ref, a) async => items),
        storyDayCountsProvider.overrideWith((ref, key) async => stories),
        togetherMeProvider.overrideWithValue('ama'),
        partnerNameProvider.overrideWith((ref) async => 'Kofi'),
        coupleNameProvider.overrideWith((ref, id) async => null),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: TimelineScreen(showAppBar: true, showOwnAppBar: false),
            ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime onDay(int d) => DateTime(now.year, now.month, d);

  testWidgets('the month is a card a week of Agenda rows, soonest first', (
    t,
  ) async {
    await _pump(t, [
      _event('b', onDay(10), 'Gym'),
      _event('a', onDay(3), 'Dinner'),
    ]);
    // Week 1 (1–7) and week 2 (8–14), titled with their days.
    final w1 = find.textContaining('1–7');
    final w2 = find.textContaining('8–14');
    expect(w1, findsOneWidget);
    expect(w2, findsOneWidget);
    expect(t.getTopLeft(w1).dy, lessThan(t.getTopLeft(w2).dy));
    expect(
      find.ancestor(
        of: find.text('Dinner'),
        matching: find.byType(TogetherItemRow),
      ),
      findsOneWidget,
    );
    expect(t.getTopLeft(find.text('Dinner')).dy, lessThan(t.getTopLeft(w2).dy));
    expect(t.getTopLeft(find.text('Gym')).dy, greaterThan(t.getTopLeft(w2).dy));
    // The week holding today says so.
    final current = ((today.day - 1) ~/ 7) + 1;
    if (current <= 2) expect(find.textContaining('This week'), findsOneWidget);
  });

  testWidgets('a week chip shows just that week; All shows them all', (
    t,
  ) async {
    await _pump(t, [
      _event('a', onDay(3), 'Dinner'),
      _event('b', onDay(10), 'Gym'),
    ]);
    expect(find.text('All'), findsOneWidget);
    // Weeks 1–4 always; a 5th only past the 28th.
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    expect(find.text('Week 5'), lastDay > 28 ? findsOneWidget : findsNothing);
    await t.tap(find.text('Week 2'));
    await t.pumpAndSettle();
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Dinner'), findsNothing);
    await t.tap(find.text('Week 3'));
    await t.pumpAndSettle();
    expect(find.text('Nothing in week 3.'), findsOneWidget);
    await t.tap(find.text('All'));
    await t.pumpAndSettle();
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
  });

  testWidgets('a month with nothing in it says so', (t) async {
    await _pump(t, const []);
    expect(find.textContaining('yet.'), findsOneWidget);
    expect(find.byType(TogetherItemRow), findsNothing);
    expect(find.text('All'), findsNothing);
  });

  testWidgets('a day\'s stories list in its week, first on their day', (
    t,
  ) async {
    await _pump(
      t,
      [_event('b', today, 'Gym')],
      stories: [
        // Two authors today: one row with the day's whole count.
        StoryDayCount(
          occurredOn: today,
          itemCount: 2,
          authorId: 'ama',
          dayItemCount: 3,
          newestThumbnailKey: 'story-media/ama-newest.jpg',
        ),
        StoryDayCount(
          occurredOn: today,
          itemCount: 1,
          authorId: 'kofi',
          dayItemCount: 3,
        ),
      ],
    );
    expect(find.text('3 stories'), findsOneWidget);
    expect(find.text('Today - Stories'), findsOneWidget);
    expect(find.byType(StoryDayRow), findsOneWidget);
    // The day's newest story, as the calendar draws it — not a camera icon.
    final thumb = t.widget<CalendarStoryThumbnail>(
      find.descendant(
        of: find.byType(StoryDayRow),
        matching: find.byType(CalendarStoryThumbnail),
      ),
    );
    expect(thumb.thumbnailKey, 'story-media/ama-newest.jpg');
    expect(find.textContaining('This week'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('3 stories')).dy,
      lessThan(t.getTopLeft(find.text('Gym')).dy),
    );
  });
}
