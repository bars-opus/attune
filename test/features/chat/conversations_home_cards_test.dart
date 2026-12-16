import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/chat/presentation/widgets/conversations_home_cards.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart' as quiz;
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart' as timeline;
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart'
    show appreciationEnabledProvider;
import 'package:attune/home/home_seams.dart' show homeAuthProvider;
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:attune/features/couple_profile/presentation/screens/together_since_screen.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_couple_profile.dart';
import '../../helpers/home_harness.dart' show FakeHomeAuth, testUser;
import 'package:go_router/go_router.dart';
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';

class _Journal extends JournalEntriesNotifier {
  _Journal(this.entries);
  final List<JournalEntry> entries;
  @override
  Future<List<JournalEntry>> build() async => entries;
}

final _edited = DateTime(2026, 10, 13, 9);
final _entry = JournalEntry(
  id: 'j1',
  userId: 'ama',
  content: 'A long walk',
  createdAt: _edited,
  updatedAt: _edited,
  title: 'Sunday thoughts',
);

PlanningRecentPage _recent(List<String> titles, DateTime at) => PlanningRecentPage(
  entries: [
    for (final t in titles)
      PlanningRecentEntry(
        entry: PlanningEntrySummary(
          id: 'e-$t',
          title: t,
          status: 'active',
          lastActivityAt: at,
          dateStart: null,
          dateEnd: null,
          checklistDone: 0,
          checklistTotal: 0,
        ),
        categoryId: 'c1',
        categoryName: 'Trips',
        categoryIcon: 'plane',
        categoryColor: 'teal',
      ),
  ],
  nextCursorAt: null,
  nextCursorId: null,
);

TogetherItem _item(String id, String title, DateTime day, {TogetherItemKind kind = TogetherItemKind.event}) =>
    TogetherItem(
      kind: kind,
      id: id,
      date: DateTime(day.year, day.month, day.day),
      allDay: true,
      title: title,
      participantIds: const ['ama', 'kofi'],
    );

PlanningCategory _category({bool hasNew = false, bool hidden = false}) =>
    PlanningCategory(
      id: 'c-$hasNew-$hidden',
      seedKey: null,
      name: 'Trips',
      icon: 'flight',
      color: 'blue',
      sortKey: 'a',
      hidden: hidden,
      templateEntryId: null,
      entryCount: 1,
      hasNew: hasNew,
    );

Future<void> _pump(
  WidgetTester t,
  Widget child, {
  String? relationshipId = 'rel-1',
  List<JournalEntry> journal = const [],
  PlanningRecentPage? recent,
  List<PlanningCategory> home = const [],
  void Function()? onHomeRead,
  List<TogetherItem> together = const [],
  bool appreciation = false,
  bool aboutUs = false,
  FakeCoupleProfileServer? aboutUsServer,
}) async {
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        timeline.currentRelationshipIdProvider.overrideWith((ref) async => relationshipId),
        journalEntriesProvider.overrideWith(() => _Journal(journal)),
        planningRecentProvider.overrideWith(
          (ref, id) async => recent ?? _recent(const [], DateTime.now()),
        ),
        planningHomeProvider.overrideWith((ref, id) async {
          onHomeRead?.call();
          return home;
        }),
        coupleNameProvider.overrideWith((ref, id) async => 'The Harolds'),
        togetherRangeProvider.overrideWith((ref, a) async => together),
        togetherMeProvider.overrideWithValue('ama'),
        quiz.partnerNameProvider.overrideWith((ref) async => 'Kofi'),
        appreciationEnabledProvider.overrideWith((ref) async => appreciation),
        // About us (the days together) is off unless a test turns it on.
        coupleProfileEnabledProvider.overrideWithValue(aboutUs),
        coupleProfileRpcProvider.overrideWithValue((aboutUsServer ?? FakeCoupleProfileServer()).rpc),
        if (aboutUs) homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser('ama'))),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  group('the journals card', () {
    testWidgets('reflection on top, a divider, then the couples journal; each shows its latest', (t) async {
      final now = DateTime.now();
      await _pump(t, const JournalsCard(), journal: [_entry], recent: _recent(['Lisbon'], now));
      final reflection = find.widgetWithText(InfoRowWidget, 'Sunday thoughts');
      final couples = find.widgetWithText(InfoRowWidget, 'Lisbon');
      expect(reflection, findsOneWidget);
      expect(couples, findsOneWidget);
      expect(t.getTopLeft(reflection).dy, lessThan(t.getTopLeft(couples).dy));
      expect(t.widget<InfoRowWidget>(reflection).showDivider, isTrue);
      expect(find.text(MyDateFormat.join(['Reflection journal', MyDateFormat.toDate(_edited)])), findsOneWidget);
      expect(
        find.text(MyDateFormat.join(["The Harolds' journal", 'Trips', planningRowDate(now, DateTime.now())])),
        findsOneWidget,
      );
    });

    testWidgets('nothing planned yet: an invitation, under the journal\'s name', (t) async {
      await _pump(t, const JournalsCard(), journal: [_entry]);
      expect(find.text('Start planning together'), findsOneWidget);
      expect(find.text("The Harolds' journal"), findsOneWidget);
    });

    // The same dot as Planning's category rows: something new from the
    // partner in a plan this person hasn't opened since.
    testWidgets('new from the partner: the couples journal row carries the dot', (t) async {
      final now = DateTime.now();
      await _pump(t, const JournalsCard(),
          journal: [_entry], recent: _recent(['Lisbon'], now), home: [_category(), _category(hasNew: true)]);
      expect(
        find.descendant(of: find.widgetWithText(InfoRowWidget, 'Lisbon'), matching: find.byType(PlanningNewDot)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.widgetWithText(InfoRowWidget, 'Lisbon'), matching: find.byIcon(Icons.chevron_right)),
        findsOneWidget,
      );
    });

    testWidgets('nothing new: no dot, just the arrow', (t) async {
      final now = DateTime.now();
      await _pump(t, const JournalsCard(), journal: [_entry], recent: _recent(['Lisbon'], now), home: [_category()]);
      expect(find.byType(PlanningNewDot), findsNothing);
      expect(
        find.descendant(of: find.widgetWithText(InfoRowWidget, 'Lisbon'), matching: find.byIcon(Icons.chevron_right)),
        findsOneWidget,
      );
    });

    // The home RPC seeds the starter categories; with no plan yet, nothing
    // can be new, so Conversations leaves that to Planning's first visit.
    testWidgets('no plans yet: Planning\'s categories are not asked for', (t) async {
      var reads = 0;
      await _pump(t, const JournalsCard(), journal: [_entry], onHomeRead: () => reads++);
      expect(find.text('Start planning together'), findsOneWidget);
      expect(reads, 0);
    });

    testWidgets('a hidden category never lights the dot', (t) async {
      final now = DateTime.now();
      await _pump(t, const JournalsCard(),
          journal: [_entry], recent: _recent(['Lisbon'], now), home: [_category(hasNew: true, hidden: true)]);
      expect(find.byType(PlanningNewDot), findsNothing);
    });

    // Moved from the Agenda's Good things (owner 2026-12-08).
    testWidgets('with appreciation on, the jar is last, under the couples journal', (t) async {
      await _pump(t, const JournalsCard(), journal: [_entry], appreciation: true);
      final jar = find.widgetWithText(InfoRowWidget, 'Your appreciation jar');
      final couples = find.widgetWithText(InfoRowWidget, 'Start planning together');
      expect(jar, findsOneWidget);
      expect(t.getTopLeft(couples).dy, lessThan(t.getTopLeft(jar).dy));
      expect(t.widget<InfoRowWidget>(couples).showDivider, isTrue);
      expect(t.widget<InfoRowWidget>(jar).showDivider, isFalse);
    });

    testWidgets('with appreciation off, no jar row', (t) async {
      await _pump(t, const JournalsCard(), journal: [_entry]);
      expect(find.text('Your appreciation jar'), findsNothing);
    });

    testWidgets('without a couple, just the reflection journal', (t) async {
      await _pump(t, const JournalsCard(), relationshipId: null, journal: [_entry]);
      expect(find.text('Sunday thoughts'), findsOneWidget);
      expect(find.textContaining('journal - Trips'), findsNothing);
      expect(find.text('Start planning together'), findsNothing);
      expect(t.widget<InfoRowWidget>(find.widgetWithText(InfoRowWidget, 'Sunday thoughts')).showDivider, isFalse);
    });
  });

  group('the together card', () {
    DateTime inDays(int n) {
      final today = DateTime.now();
      return DateTime(today.year, today.month, today.day + n);
    }

    testWidgets('the big number, with "days" over "together" small at its right; Calendar on the right', (t) async {
      await _pump(t, const TogetherCard());
      final number = find.text('0');
      final daysWord = find.text('days');
      final together = find.text('together');
      expect(number, findsOneWidget);
      // Stacked, tight, their left edges lined up, just right of the number.
      expect(t.getTopLeft(together).dy, greaterThan(t.getTopLeft(daysWord).dy));
      expect(t.getTopLeft(together).dy - t.getBottomLeft(daysWord).dy, lessThanOrEqualTo(2));
      expect(t.getTopLeft(daysWord).dx, t.getTopLeft(together).dx);
      expect(t.getTopLeft(daysWord).dx - t.getTopRight(number).dx, inInclusiveRange(0, 8));
      // Smaller than the number.
      expect(t.getSize(daysWord).height * 1.5, lessThan(t.getSize(number).height + t.getSize(daysWord).height));
      expect(t.widget<Text>(daysWord).style!.fontSize!, lessThan(t.widget<Text>(number).style!.fontSize!));
      final calendar = find.widgetWithText(TextButton, 'Calendar');
      expect(calendar, findsOneWidget);
      expect(t.getCenter(calendar).dx, greaterThan(t.getCenter(together).dx));
    });

    testWidgets('this week\'s plans and events, then birthdays further out; three rows', (t) async {
      await _pump(
        t,
        const TogetherCard(),
        together: [
          _item('ev', 'Dinner', inDays(0)),
          _item('m', 'A memory', inDays(0), kind: TogetherItemKind.moment),
          _item('plan', 'Pack for Lisbon', inDays(1), kind: TogetherItemKind.planningItem),
          _item('next', 'Next week', inDays(9)),
          _item('r2', "Mum's birthday", inDays(40), kind: TogetherItemKind.reminder),
          _item('r3', "Kofi's birthday", inDays(60), kind: TogetherItemKind.reminder),
        ],
      );
      expect(find.byType(TogetherItemRow), findsNWidgets(3));
      for (final shown in ['Dinner', 'Pack for Lisbon', "Mum's birthday"]) {
        expect(find.text(shown), findsOneWidget, reason: shown);
      }
      for (final hidden in ['A memory', 'Next week', "Kofi's birthday"]) {
        expect(find.text(hidden), findsNothing, reason: hidden);
      }
      expect(find.textContaining('In 40 days'), findsOneWidget);
      // More than three: the top right says See all, not Calendar.
      expect(find.widgetWithText(TextButton, 'See all'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Calendar'), findsNothing);
    });

    testWidgets('three or fewer: the top right stays Calendar', (t) async {
      await _pump(t, const TogetherCard(), together: [_item('ev', 'Dinner', inDays(1))]);
      expect(find.byType(TogetherItemRow), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Calendar'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'See all'), findsNothing);
    });

    testWidgets('nothing coming up: just the days together', (t) async {
      await _pump(t, const TogetherCard(), together: [_item('ev', 'Dinner', inDays(8))]);
      expect(find.text('together'), findsOneWidget);
      expect(find.byType(TogetherItemRow), findsNothing);
    });

    test('the days count up from the start date, one a day', () {
      final since = DateTime(2025, 2, 14);
      expect(daysTogether(DateTime(2025, 2, 14), since: since), 0);
      expect(daysTogether(DateTime(2025, 2, 15, 23), since: since), 1);
      expect(daysTogether(DateTime(2025, 2, 14 + 400), since: since), 400);
      // Never a made-up date: not given yet is 0, and so is a future one.
      expect(daysTogether(DateTime(2026, 1, 1)), 0);
      expect(daysTogether(DateTime(2025, 2, 1), since: since), 0);
    });

    // Owner 2026-12-08: the count is the couple's own, from About us.
    testWidgets('the count is About us\'s "Together since"', (t) async {
      final since = DateTime.now().subtract(const Duration(days: 400));
      final server = FakeCoupleProfileServer(profiles: {
        'rel-1': aboutUsJson(
          togetherSince: '${since.year.toString().padLeft(4, '0')}-${since.month.toString().padLeft(2, '0')}-${since.day.toString().padLeft(2, '0')}',
          precision: 'day',
        ),
      });
      await _pump(t, const TogetherCard(), aboutUs: true, aboutUsServer: server);
      expect(find.text('400'), findsOneWidget);
    });

    testWidgets('given: the count opens your time together', (t) async {
      final since = DateTime.now().subtract(const Duration(days: 400));
      final server = FakeCoupleProfileServer(profiles: {
        'rel-1': aboutUsJson(
          togetherSince: '${since.year.toString().padLeft(4, '0')}-${since.month.toString().padLeft(2, '0')}-${since.day.toString().padLeft(2, '0')}',
          precision: 'day',
        ),
      });
      await _pump(t, const TogetherCard(), aboutUs: true, aboutUsServer: server);
      await t.tap(find.byKey(const ValueKey('days-together')));
      await t.pumpAndSettle();
      expect(find.byType(TogetherSinceScreen), findsOneWidget);
      expect(find.text('Our time together'), findsNothing);
    });

    testWidgets('not given yet: 0 days, and the count asks for it', (t) async {
      await _pump(t, const TogetherCard(), aboutUs: true);
      expect(find.text('0'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('days-together')));
      await t.pumpAndSettle();
      expect(find.byType(AboutUsQuestionFlow), findsOneWidget);
    });

    testWidgets('About us off: 0 days, never a placeholder date', (t) async {
      await _pump(t, const TogetherCard());
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('without a couple, no together card', (t) async {
      await _pump(t, const TogetherCard(), relationshipId: null);
      expect(find.text('together'), findsNothing);
    });
  });

  group('tapping the together card', () {
    Future<void> pumpRouted(WidgetTester t, List<TogetherItem> together) async {
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const Scaffold(body: SingleChildScrollView(child: TogetherCard()))),
          GoRoute(path: '/together', name: 'together', builder: (_, __) => const Scaffold(body: Text('Together screen'))),
        ],
      );
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            timeline.currentRelationshipIdProvider.overrideWith((ref) async => 'rel-1'),
            coupleNameProvider.overrideWith((ref, id) async => 'The Harolds'),
            togetherRangeProvider.overrideWith((ref, a) async => together),
            togetherMeProvider.overrideWithValue('ama'),
            quiz.partnerNameProvider.overrideWith((ref) async => 'Kofi'),
            remindersListProvider.overrideWith(_NoReminders.new),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('anywhere but an event opens the calendar', (t) async {
      await pumpRouted(t, const []);
      await t.tap(find.text('together'));
      await t.pumpAndSettle();
      expect(find.text('Together screen'), findsOneWidget);
    });

    testWidgets('an event row opens the event, not the calendar', (t) async {
      final today = DateTime.now();
      await pumpRouted(t, [
        _item('r1', 'Our anniversary', DateTime(today.year, today.month, today.day + 3), kind: TogetherItemKind.reminder),
      ]);
      await t.tap(find.text('Our anniversary'));
      await t.pumpAndSettle();
      expect(find.text('Together screen'), findsNothing);
    });
  });
}

class _NoReminders extends RemindersListNotifier {
  @override
  Future<List<ReminderModel>> build() async => const [];
}
