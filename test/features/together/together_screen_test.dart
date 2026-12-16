import 'dart:ui' show Locale;
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'dart:async';

import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    as timeline;
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/together/data/together_repository.dart';
import 'package:attune/features/together/presentation/screens/together_screen.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart';
import 'package:attune/home/home_seams.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/app_toggle_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:attune/features/reminders/presentation/screens/add_edit_reminder_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:attune/features/together/data/together_calendar_mirror.dart';
import 'package:attune/features/together/data/together_live_activity.dart';
import 'package:attune/features/together/data/together_widget_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'busy_sync_test.dart' show FakeBusySource;
import 'together_calendar_mirror_test.dart' show FakeMirrorCalendar;
import 'together_live_activity_test.dart' show FakeLiveStore;
import 'together_widget_sync_test.dart' show FakeWidgetStore;
import 'together_repository_test.dart' show FakeTogetherGateway;
import '../../helpers/fake_couple_profile.dart';
import '../../helpers/home_harness.dart' show FakeHomeAuth, testUser;
import '../../helpers/tap_in_reach.dart';

final _l = lookupAppLocalizations(const Locale('en'));

Map<String, dynamic> _row(
  String id,
  String date, {
  String kind = 'event',
  String? startsAt,
  String title = '',
}) => {
  'item_kind': kind,
  'item_id': id,
  'item_date': date,
  'starts_at': startsAt,
  'ends_at': null,
  'all_day': startsAt == null,
  'tz': startsAt == null ? null : 'UTC',
  'title': title.isEmpty ? id : title,
  'participant_ids': ['ama', 'kofi'],
  'owner_id': null,
  'created_by': 'ama',
  'visibility': 'shared',
  'status': 'confirmed',
  'source_ref': {'kind': 'event'},
};

Future<FakeTogetherGateway> _pump(
  WidgetTester t, {
  List<Map<String, dynamic>> upcoming = const [],
  List<Map<String, dynamic>> past = const [],
  String? relationshipId = 'r1',
  bool failFirst = false,
  List<Map<String, dynamic>> needs = const [],
  List<Map<String, dynamic>> rituals = const [],
  List<Map<String, dynamic>> prompts = const [],
  List<Map<String, dynamic>> onThisDay = const [],
  List<Map<String, dynamic>> windows = const [],
  List<Map<String, dynamic>> strips = const [],
  FakeLiveStore? live,
  FakeMirrorCalendar? mirror,
  bool embedded = false,
  String? coupleName,
  bool appreciation = false,
  List<Map<String, dynamic>> wins = const [],
  bool aboutUs = false,
  FakeCoupleProfileServer? aboutUsServer,
}) async {
  // Never the real lock-screen channel or phone calendar in tests.
  TogetherLiveActivity.store = live ?? FakeLiveStore();
  TogetherMirror.calendar = mirror ?? FakeMirrorCalendar();
  // And never the real home-screen widget plugin (test order must not
  // matter); a test that installed its own fake keeps it.
  if (TogetherWidgetSync.store is! FakeWidgetStore) {
    TogetherWidgetSync.store = FakeWidgetStore();
  }
  var failing = failFirst;
  final g = FakeTogetherGateway({
    'list_together_items': (p) {
      if (failing) throw Exception('offline');
      return p['p_start'] == '2026-11-02' ? upcoming : past;
    },
    'list_together_needs_you': (_) => needs,
    'list_together_rituals': (_) => rituals,
    'list_together_memory_prompts': (_) => prompts,
    'list_together_on_this_day': (_) => onThisDay,
    'dismiss_memory_prompt': (_) => null,
    'list_together_moments': (_) => const [],
    'list_together_free_windows': (_) => windows,
    'list_together_busy_strips': (_) => strips,
    'get_together_overlay': (_) => {'level': 'free_windows'},
    'replace_my_busy_blocks': (_) => 0,
    'set_planning_timezone': (_) => {'timezone': 'UTC'},
    'list_win_cards': (_) => wins,
    'dismiss_win_card': (_) => null,
  });
  _stopFailing = () => failing = false;
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        togetherRepositoryProvider.overrideWithValue(TogetherRepository(g)),
        togetherClockProvider.overrideWithValue(() => DateTime(2026, 11, 2, 9)),
        togetherMeProvider.overrideWithValue('ama'),
        deviceBusySourceProvider.overrideWithValue(
          FakeBusySource(access: false),
        ),
        togetherPartnerIdProvider.overrideWith((ref) async => 'kofi'),
        togetherDeviceTimezoneProvider.overrideWith((ref) async => 'UTC'),
        quiz.partnerNameProvider.overrideWith((ref) async => 'Kofi'),
        coupleNameProvider.overrideWith((ref, id) async => coupleName),
        timeline.currentRelationshipIdProvider.overrideWith(
          (ref) async => relationshipId,
        ),
        // The Month view (TimelineScreen) reads these.
        timeline.currentUserIdProvider.overrideWithValue(null),
        timeline.timelineEventsProvider.overrideWith((ref, month) async => []),
        timeline.togetherChangeSignalProvider.overrideWith(
          (ref, id) => const Stream.empty(),
        ),
        planningChangeSignalProvider.overrideWith(
          (ref, id) => const Stream.empty(),
        ),
        remindersListProvider.overrideWith(_Reminders.new),
        appreciationEnabledProvider.overrideWith((ref) async => appreciation),
        winsEnabledProvider.overrideWith((ref) async => wins.isNotEmpty),
        // Spec 1 W5: About us is off unless a test turns it on.
        coupleProfileEnabledProvider.overrideWithValue(aboutUs),
        coupleProfileRpcProvider.overrideWithValue(
          (aboutUsServer ?? FakeCoupleProfileServer()).rpc,
        ),
        if (aboutUs)
          homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser('ama'))),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, __) => MaterialApp(
              localizationsDelegates:
                  AppLocalizations.localizationsDelegates,
              supportedLocales:
                  aboutUs
                      ? AppLocalizations.supportedLocales
                      : const [Locale('en', 'US')],
              home: TogetherScreen(embedded: embedded),
            ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return g;
}

void Function() _stopFailing = () {};

class _Reminders extends RemindersListNotifier {
  @override
  Future<List<ReminderModel>> build() async => [
    ReminderModel(
      id: 'rem-1',
      relationshipId: 'r1',
      createdBy: 'ama',
      reminderType: 'birthday',
      title: "Mum's birthday",
      remindAt: DateTime(2020, 11, 6),
      recurrence: 'yearly',
      sent: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
  ];
}

// Spec 1b: these tests exercise the screen's wiring with plan titles on;
// the titles-off default is pinned in together_surface_titles_test.dart.
const _titlesOn = <String, Object>{
  'together_widget_titles': true,
  'together_live_titles': true,
  'together_mirror_titles': true,
};

void main() {
  for (final embedded in [false, true])
    testWidgets(
      'the header above the tabs: Together, a welcome line and settings'
      '${embedded ? ' (Planning\'s Calendar tab)' : ' (empty app bar)'}',
      (t) async {
        await _pump(t, embedded: embedded);
        expect(find.text('A journey together'), findsOneWidget);
        expect(_l.together_tagline, 'Your plans, rituals and moments, side by side. A journey through time.');
        expect(find.text(_l.together_tagline), findsOneWidget);
        final settings = find.byTooltip('Calendar preferences');
        expect(settings, findsOneWidget);
        // Family is gone (owner 2026-12-08): birthdays are reminders.
        expect(find.byTooltip('Family'), findsNothing);
        // Room between the words and the icon.
        expect(
          t.getTopLeft(settings).dx - t.getTopRight(find.text(_l.together_tagline)).dx,
          greaterThanOrEqualTo(16),
        );
        expect(t.getBottomLeft(settings).dy, lessThanOrEqualTo(t.getTopLeft(find.text('Agenda')).dy));
        // Nothing left in the app bar.
        expect(find.descendant(of: find.byType(AppBar), matching: find.text('A journey together')), findsNothing);
        expect(find.descendant(of: find.byType(AppBar), matching: settings), findsNothing);
      },
    );

  // A long agenda to scroll.
  final longAgenda = [
    for (var d = 2; d <= 28; d++)
      _row('e$d', '2026-11-${d.toString().padLeft(2, '0')}', title: 'Plan $d'),
  ];
  Finder agendaList() => find
      .descendant(of: find.byType(RefreshIndicator), matching: find.byType(Scrollable))
      .first;

  testWidgets('scrolling down tucks the header and tabs away; scrolling up brings them back', (t) async {
    await _pump(t, upcoming: longAgenda);
    final top = t.getTopLeft(agendaList()).dy;
    expect(find.text('Agenda').hitTestable(), findsOneWidget);

    await t.drag(agendaList(), const Offset(0, -300));
    await t.pumpAndSettle();
    // The list takes the room; the header and tabs can't be tapped.
    expect(t.getTopLeft(agendaList()).dy, lessThan(top - 60));
    expect(find.text('Agenda').hitTestable(), findsNothing);
    expect(find.byTooltip('Calendar preferences').hitTestable(), findsNothing);

    // A small pull back up is enough.
    await t.drag(agendaList(), const Offset(0, 40));
    await t.pumpAndSettle();
    expect(t.getTopLeft(agendaList()).dy, closeTo(top, 1));
    expect(find.text('Agenda').hitTestable(), findsOneWidget);
  });

  testWidgets('with a screen reader on, the header stays put', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(t, upcoming: longAgenda);
    await t.drag(agendaList(), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(find.text('Agenda').hitTestable(), findsOneWidget);
  });

  testWidgets('an empty section\'s card still spans the full width', (t) async {
    await _pump(t, upcoming: [_row('lisbon', '2026-11-20', title: 'Lisbon')]);
    final empty = find.ancestor(of: find.text('Nothing planned today.'), matching: find.byType(CardInkWell));
    final full = find.ancestor(of: find.text('Lisbon'), matching: find.byType(CardInkWell));
    expect(t.getSize(empty).width, t.getSize(full).width);
  });

  testWidgets('after the reminder sheet closes, the Agenda refetches straight away', (t) async {
    final g = await _pump(t, upcoming: [_row('rent', '2026-11-02', title: 'Rent')]);
    int fetches() => g.calls.where((c) => c.$1 == 'list_together_items').length;
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Add a reminder'));
    await t.pumpAndSettle();
    final before = fetches();
    // Closed without saving (the sheet has no close button; it's dismissed).
    Navigator.of(t.element(find.byType(AddEditReminderScreen))).pop();
    await t.pumpAndSettle();
    expect(fetches(), greaterThan(before));
  });

  testWidgets('switching Agenda and Month keeps the Agenda loaded (no refetch)', (t) async {
    final g = await _pump(t, upcoming: [_row('rent', '2026-11-02', title: 'Rent')]);
    // The Agenda's own reads (upcoming and past); Month fetches its month.
    int fetches() => g.calls
        .where((c) => c.$1 == 'list_together_items')
        .where((c) => c.$2['p_start'] == '2026-11-02' || c.$2['p_start'] == '2026-08-01')
        .length;
    final before = fetches();
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    await t.tap(find.text('Agenda'));
    await t.pumpAndSettle();
    expect(find.text('Rent'), findsOneWidget);
    expect(fetches(), before);
  });

  testWidgets('sections: today, this week, coming up, our story', (t) async {
    await _pump(
      t,
      upcoming: [
        _row('rent', '2026-11-02', title: 'Rent'),
        _row('gym', '2026-11-04', title: 'Gym'),
        _row('lisbon', '2026-11-20', title: 'Lisbon'),
      ],
      past: [_row('beach', '2026-10-20', kind: 'moment', title: 'Beach day')],
    );
    expect(find.text('A journey together'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Gym'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Beach day'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.textContaining('In 18 days'), findsOneWidget);
    expect(find.text('Our story'), findsOneWidget);
  });

  testWidgets('the Agenda has no Good things block: the note and the win '
      'are in the + menu, the jar on Conversations (owner 2026-12-08)', (t) async {
    await _pump(t, appreciation: true);
    expect(find.text('Good things'), findsNothing);
    expect(find.text('Notice something'), findsNothing);
    expect(find.text('Your appreciation jar'), findsNothing);
  });

  testWidgets('a partner\'s win: an in-app card to ask about it, put aside on dismiss (Spec 7, B2)', (t) async {
    final g = await _pump(t, wins: [
      {'event_id': 'w1', 'title': 'Got the grant!', 'created_at': '2026-11-02T08:00:00Z'},
    ]);
    expect(find.text('Kofi shared a win: Got the grant!'), findsOneWidget);
    expect(find.text('Ask Kofi about it — what was the best part?'), findsOneWidget);
    await tapInReach(t, find.byTooltip('Not now'));
    await t.pumpAndSettle();
    expect(g.calls.where((c) => c.$1 == 'dismiss_win_card').single.$2, {'p_event_id': 'w1'});
    expect(find.text('Kofi shared a win: Got the grant!'), findsNothing);
  });

  testWidgets('a win card stays when the chat cannot open (Spec 7 final review M-10)', (t) async {
    final g = await _pump(t, wins: [
      {'event_id': 'w1', 'title': 'Got the grant!', 'created_at': '2026-11-02T08:00:00Z'},
    ]);
    await t.tap(find.text('Kofi shared a win: Got the grant!'));
    await t.pumpAndSettle();
    expect(g.calls.where((c) => c.$1 == 'dismiss_win_card'), isEmpty);
    expect(find.text('Kofi shared a win: Got the grant!'), findsOneWidget);
  });

  testWidgets('an empty today says so, quietly', (t) async {
    await _pump(t, upcoming: [_row('gym', '2026-11-04', title: 'Gym')]);
    expect(find.text('Nothing planned today.'), findsOneWidget);
  });

  testWidgets('a new couple sees three ways to start', (t) async {
    await _pump(t);
    expect(find.text('Your life together starts here'), findsOneWidget);
    expect(find.text('Add your anniversary'), findsOneWidget);
    expect(find.text('Add a birthday'), findsOneWidget);
    expect(find.text('Set up a ritual'), findsOneWidget);
  });

  // Spec 1 W5 (§3.8, §5.2): with couple_profile on, "Add your anniversary"
  // is About us's AU6, and About us has its own row; off, as before.
  testWidgets('About us on: the anniversary is AU6, and About us has a row', (
    t,
  ) async {
    final server = FakeCoupleProfileServer();
    await _pump(t, aboutUs: true, aboutUsServer: server);
    expect(find.text('About us'), findsOneWidget);
    await tapInReach(t, find.text('Add your anniversary'));
    await t.pumpAndSettle();
    expect(find.text('Should we remind you of your anniversary?'), findsOneWidget);
    // Preflight F-3: an empty About us never dead-ends here. "The day you
    // got together" is always offered; it asks the whole date and saves it
    // with the anniversary in one write.
    // The dates show once the switch is on (owner 2026-12-02).
    await t.tap(find.byType(AppToggleSwitch));
    await t.pumpAndSettle();
    await t.tap(find.text('The day you got together'));
    await t.pumpAndSettle();
    expect(find.text('What day was it?'), findsOneWidget);
    Future<void> choose(String key, String item) async {
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.tap(find.byKey(ValueKey(key)));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text(item).hitTestable(),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await t.pumpAndSettle();
      await t.tap(find.text(item).last);
      await t.pumpAndSettle();
    }

    await choose('about-us-anniversary-year', '2019');
    await choose('about-us-anniversary-month', 'October');
    // Saved as it is given (owner 2026-12-03: no Save button); Back leaves.
    await choose('about-us-anniversary-day', '14');
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    final updates = server.calls.where((c) => c.$1 == 'update_couple_profile');
    expect(updates.length, 1, reason: 'one write');
    expect(updates.single.$2, {
      'p_relationship_id': 'r1',
      'p_patch': {
        'together_since': '2019-10-14',
        'together_since_precision': 'day',
        'anniversary_source': 'together_since',
      },
    });
    expect(find.text('Should we remind you of your anniversary?'), findsNothing);
  });

  testWidgets('About us off: Start with is as it was', (t) async {
    await _pump(t);
    expect(find.text('About us'), findsNothing);
    await tapInReach(t, find.text('Add your anniversary'));
    await t.pumpAndSettle();
    expect(find.text('Add reminder'), findsOneWidget);
  });

  testWidgets('tapping an event opens its editor', (t) async {
    await _pump(t, upcoming: [_row('rent', '2026-11-02', title: 'Rent')]);
    await t.tap(find.text('Rent'));
    await t.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('this week: dividers run between every row, across days', (
    t,
  ) async {
    await _pump(
      t,
      upcoming: [
        _row('a', '2026-11-03', title: 'A'),
        _row('b', '2026-11-04', title: 'B'),
        _row('c', '2026-11-04', title: 'C', startsAt: '2026-11-04T10:00:00Z'),
      ],
    );
    final rows =
        t
            .widgetList<InfoRowWidget>(find.byType(InfoRowWidget))
            .where((w) => ['A', 'B', 'C'].contains(w.title))
            .map((w) => w.showDivider)
            .toList();
    expect(rows, [true, true, false]);
  });

  testWidgets('a failed load offers Try again, and trying again refetches', (
    t,
  ) async {
    await _pump(
      t,
      upcoming: [_row('rent', '2026-11-02', title: 'Rent')],
      failFirst: true,
    );
    expect(find.text('Try again'), findsOneWidget);
    _stopFailing();
    await tapInReach(t, find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('Rent'), findsOneWidget);
  });

  testWidgets('no active relationship says so instead of loading forever', (
    t,
  ) async {
    await _pump(t, relationshipId: null);
    expect(find.text('No active relationship found'), findsOneWidget);
  });

  testWidgets('tapping a reminder opens it, even on the first tap', (t) async {
    final row = _row(
      'rem-1',
      '2026-11-02',
      kind: 'reminder',
      title: "Mum's birthday",
    );
    row['source_ref'] = {'reminder_type': 'birthday'};
    await _pump(t, upcoming: [row]);
    await t.tap(find.text("Mum's birthday"));
    await t.pumpAndSettle();
    expect(find.text('Edit reminder'), findsOneWidget);
  });
  testWidgets('needs you sits on top and opens the right sheet', (t) async {
    await _pump(
      t,
      upcoming: [_row('rent', '2026-11-02', title: 'Rent')],
      needs: [
        {
          'need_kind': 'proposal',
          'item_id': 'e1',
          'title': 'Dinner at Buka',
          'due_date': null,
          'created_by': 'kofi',
          'detail': {
            'all_day': true,
            'proposed_to': 'ama',
            'expires_at': '2026-11-09T10:00:00+00:00',
            'options': [
              {
                'id': 'o1',
                'position': 1,
                'start_date': '2026-11-06',
                'end_date': null,
                'starts_at': null,
                'ends_at': null,
              },
            ],
          },
        },
      ],
    );
    expect(find.text('Needs you'), findsOneWidget);
    expect(find.text('Dinner at Buka'), findsOneWidget);
    await t.tap(find.text('Dinner at Buka'));
    await t.pumpAndSettle();
    expect(find.text('Kofi made a suggestion'), findsOneWidget);
  });

  testWidgets('needs you shows three and a More row, never a count of misses', (
    t,
  ) async {
    Map<String, dynamic> todo(int i) => {
      'need_kind': 'unowned_todo',
      'item_id': 't$i',
      'title': 'Task $i',
      'due_date': '2026-11-0${i + 2}',
      'created_by': null,
      'detail': {'entry_id': 'p1'},
    };
    await _pump(t, needs: [for (var i = 1; i <= 5; i++) todo(i)]);
    expect(find.text('Task 1'), findsOneWidget);
    expect(find.text('Task 3'), findsOneWidget);
    expect(find.text('Task 4'), findsNothing);
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('with nothing waiting, there is no Needs you section', (t) async {
    await _pump(t, upcoming: [_row('rent', '2026-11-02', title: 'Rent')]);
    expect(find.text('Needs you'), findsNothing);
  });
  testWidgets("my partner's big day shows a care card in Today", (t) async {
    final row = _row(
      'b1',
      '2026-11-02',
      title: 'Interview',
      startsAt: '2026-11-02T23:00:00Z',
    );
    row['participant_ids'] = ['kofi'];
    row['created_by'] = 'kofi';
    row['source_ref'] = {'kind': 'big_day'};
    await _pump(t, upcoming: [row]);
    expect(find.text("Kofi's big day: Interview"), findsOneWidget);
    expect(find.text('Send a word of luck'), findsOneWidget);
  });

  testWidgets('opening Together reports my time zone, so 8am means my 8am', (
    t,
  ) async {
    final g = await _pump(
      t,
      upcoming: [_row('rent', '2026-11-02', title: 'Rent')],
    );
    final call = g.calls.where((c) => c.$1 == 'set_planning_timezone');
    expect(call, isNotEmpty);
    expect(call.first.$2, {'p_relationship_id': 'r1', 'p_timezone': 'UTC'});
  });
  testWidgets(
    'rituals sit on the Agenda with their next time, and one can be added',
    (t) async {
      await _pump(
        t,
        upcoming: [_row('rent', '2026-11-02', title: 'Rent')],
        rituals: [
          {
            'ritual_id': 'rit-1',
            'template': 'date_night',
            'title': 'Date night',
            'cadence': 'weekly',
            'weekday': 5,
            'local_time': '19:00',
            'duration_min': 120,
            'tz': 'UTC',
            'status': 'active',
            'created_by': 'ama',
            'proposed_to': null,
            'next_event_id': 'e9',
            'next_starts_at': '2026-11-06T19:00:00+00:00',
          },
        ],
      );
      await t.scrollUntilVisible(
        find.text('Add a ritual'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Rituals'), findsOneWidget);
      expect(find.text('Date night'), findsOneWidget);
      await tapInReach(t, find.text('Add a ritual'));
      await t.pumpAndSettle();
      expect(find.text('A ritual for couples', skipOffstage: false), findsOneWidget); // no name chosen yet
      // Straight into the editor (owner 2026-12-08): the kind is a choice
      // on it, starting at Date night; the info note sits under the cards.
      expect(find.text('New ritual'), findsOneWidget);
      final kind = find.byKey(const ValueKey('ritual-kind'));
      expect(find.descendant(of: kind, matching: find.text('Date night')), findsOneWidget);
      final introAll = find.byKey(const ValueKey('ritual-intro'), skipOffstage: false);
      expect(find.descendant(of: introAll, matching: find.text('A ritual for couples', skipOffstage: false)), findsOneWidget);
      expect(find.descendant(of: introAll, matching: find.textContaining('something to look forward to', skipOffstage: false)), findsOneWidget);
      // What a ritual is sits under the Kind card (owner 2026-12-08).
      expect(find.textContaining('something small you do together', skipOffstage: false), findsOneWidget);
      expect(t.getTopLeft(introAll).dy, greaterThan(t.getBottomLeft(kind).dy));
    },
  );

  testWidgets('the ritual sheet is for the couple, by the name they chose', (t) async {
    await _pump(
        t,
        coupleName: 'The Harolds',
        upcoming: [_row('rent', '2026-11-02', title: 'Rent')],
        rituals: [
          {
            'ritual_id': 'rit-1',
            'template': 'date_night',
            'title': 'Date night',
            'cadence': 'weekly',
            'weekday': 5,
            'local_time': '19:00',
            'duration_min': 120,
            'tz': 'UTC',
            'status': 'active',
            'created_by': 'ama',
            'proposed_to': null,
            'next_event_id': 'e9',
            'next_starts_at': '2026-11-06T19:00:00+00:00',
          },
        ],
      );
    await t.scrollUntilVisible(find.text('Add a ritual'), 200, scrollable: find.byType(Scrollable).first);
    await tapInReach(t, find.text('Add a ritual'));
    await t.pumpAndSettle();
    expect(find.text('A ritual for The Harolds', skipOffstage: false), findsOneWidget);
  });

  testWidgets('my unanswered ritual suggestion opens to withdraw it', (
    t,
  ) async {
    await _pump(
      t,
      upcoming: [_row('rent', '2026-11-02', title: 'Rent')],
      rituals: [
        {
          'ritual_id': 'rit-5',
          'template': 'date_night',
          'title': 'Date night',
          'cadence': 'weekly',
          'weekday': 5,
          'local_time': '19:00',
          'duration_min': 120,
          'tz': 'UTC',
          'status': 'proposed',
          'created_by': 'ama',
          'proposed_to': 'kofi',
          'next_event_id': null,
          'next_starts_at': null,
        },
      ],
    );
    await t.scrollUntilVisible(
      find.text('Date night'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Date night'));
    // The waiting sheet's hourglass keeps turning: it never settles.
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Withdraw'), findsOneWidget);
  });

  testWidgets('a lived event asks for one line in Today; Not now hides it', (
    t,
  ) async {
    final g = await _pump(
      t,
      prompts: [
        {
          'event_id': 'e1',
          'title': 'Dinner at Buka',
          'event_day': '2026-11-01',
          'ended_at': '2026-11-01T20:00:00+00:00',
          'ritual_id': null,
        },
      ],
    );
    expect(find.text('Add a line about yesterday?'), findsOneWidget);
    // Narrow phones: the question wraps rather than being cut to "Add…".
    expect(
      t.widget<Text>(find.text('Add a line about yesterday?')).maxLines,
      2,
    );
    expect(find.text('Dinner at Buka'), findsOneWidget);
    await t.tap(find.text('Not now'));
    await t.pumpAndSettle();
    expect(g.calls.last.$1, 'dismiss_memory_prompt');
    expect(find.text('Add a line about yesterday?'), findsNothing);
  });

  testWidgets('On this day opens Our story, without a count', (t) async {
    await _pump(
      t,
      onThisDay: [
        {
          'item_kind': 'moment',
          'item_id': 'm1',
          'item_date': '2025-11-02',
          'title': 'First date',
          'note': null,
          'event_type': 'first',
          'years_ago': 1,
        },
      ],
    );
    await t.scrollUntilVisible(
      find.text('First date'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Our story'), findsOneWidget);
    expect(find.text('On this day - 1 year ago'), findsOneWidget);
  });

  testWidgets('All memories opens the archive', (t) async {
    t.view.physicalSize = const Size(1170, 4200);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await _pump(
      t,
      past: [_row('m1', '2026-10-30', kind: 'moment', title: 'Beach day')],
    );
    await t.scrollUntilVisible(
      find.text('All memories'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapInReach(t, find.text('All memories'));
    await t.pumpAndSettle();
    expect(find.text('Your relationship story starts here.'), findsOneWidget);
  });

  testWidgets("today's free window shows both clocks and opens a suggestion", (
    t,
  ) async {
    await _pump(
      t,
      windows: [
        {
          'starts_at': DateTime(2026, 11, 2, 19).toUtc().toIso8601String(),
          'ends_at': DateTime(2026, 11, 2, 22).toUtc().toIso8601String(),
          'partner_from': '14:00',
          'partner_to': '17:00',
          'partner_differs': true,
        },
        {
          'starts_at': DateTime(2026, 11, 4, 18).toUtc().toIso8601String(),
          'ends_at': DateTime(2026, 11, 4, 21).toUtc().toIso8601String(),
          'partner_from': '13:00',
          'partner_to': '16:00',
          'partner_differs': true,
        },
      ],
    );
    expect(find.textContaining('Both free'), findsWidgets);
    expect(find.text("That's 14:00–17:00 for Kofi"), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Free together'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Free together'), findsOneWidget);
  });

  testWidgets("at the strips level I see when my partner is busy today", (
    t,
  ) async {
    await _pump(
      t,
      strips: [
        {
          'is_mine': false,
          'starts_at': DateTime(2026, 11, 2, 9).toUtc().toIso8601String(),
          'ends_at': DateTime(2026, 11, 2, 12).toUtc().toIso8601String(),
        },
      ],
    );
    expect(find.textContaining('Kofi is busy'), findsOneWidget);
  });

  testWidgets('with the home-screen card on, the hub fills it with my plans', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({..._titlesOn, 'together_widget_enabled': true});
    final store = FakeWidgetStore();
    TogetherWidgetSync.store = store;
    await _pump(
      t,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(store.saved.where((s) => s != null).last, contains('Dinner'));
  });

  testWidgets('turning the card on fills it straight away', (t) async {
    SharedPreferences.setMockInitialValues({..._titlesOn});
    final store = FakeWidgetStore();
    TogetherWidgetSync.store = store;
    await _pump(
      t,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(store.saved, isEmpty);
    final container = ProviderScope.containerOf(
      t.element(find.byType(TogetherScreen)),
    );
    await container.read(togetherWidgetEnabledProvider.notifier).set(true);
    await t.pumpAndSettle();
    expect(store.saved.where((s) => s != null).last, contains('Dinner'));
  });

  testWidgets('turning plan titles on re-sends the card straight away '
      '(Spec 1b)', (t) async {
    SharedPreferences.setMockInitialValues({'together_widget_enabled': true});
    final store = FakeWidgetStore();
    TogetherWidgetSync.store = store;
    await _pump(
      t,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(store.saved.where((s) => s != null).last, contains('Next plan'));
    expect(store.saved.where((s) => s != null).last, isNot(contains('Dinner')));
    final container = ProviderScope.containerOf(
      t.element(find.byType(TogetherScreen)),
    );
    await container
        .read(togetherSurfaceTitlesProvider(widgetTitlesKey).notifier)
        .set(true);
    await t.pumpAndSettle();
    expect(store.saved.where((s) => s != null).last, contains('Dinner'));
  });

  testWidgets('with the card off (the default), nothing is written', (t) async {
    SharedPreferences.setMockInitialValues({..._titlesOn});
    final store = FakeWidgetStore();
    TogetherWidgetSync.store = store;
    await _pump(
      t,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(store.saved, isEmpty);
  });

  testWidgets(
    'with the lock-screen plan on, the hub shows tonight’s shared plan',
    (t) async {
      SharedPreferences.setMockInitialValues({..._titlesOn, 'together_live_enabled': true});
      final live = FakeLiveStore();
      await _pump(
        t,
        live: live,
        upcoming: [
          _row(
            'd',
            '2026-11-02',
            // 12:00 local; the clock says 09:00, so it's within 4 hours.
            startsAt: DateTime(2026, 11, 2, 12).toUtc().toIso8601String(),
            title: 'Lunch',
          ),
        ],
      );
      await t.pumpAndSettle();
      expect(live.shown.last.title, 'Lunch');
    },
  );

  testWidgets('an Agenda row added or deleted opens or closes, as in Planning', (
    t,
  ) async {
    final rows = [
      _row('a', '2026-11-02', title: 'Rent'),
      _row('b', '2026-11-02', title: 'Gym'),
    ];
    await _pump(t, upcoming: rows);
    await t.pumpAndSettle();
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    double height(String title) => t
        .getSize(find.ancestor(of: find.text(title), matching: find.byType(TogetherItemRow)))
        .height;
    final full = height('Gym');

    // Deleted: it closes rather than vanishing.
    rows.removeAt(1);
    c.invalidate(togetherRangeProvider);
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(find.text('Gym'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('Gym'), findsNothing);

    // Added: it opens.
    rows.add(_row('c', '2026-11-02', title: 'Dinner'));
    c.invalidate(togetherRangeProvider);
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final clip = find.ancestor(
      of: find.text('Dinner'),
      matching: find.byType(ClipRect),
    );
    expect(clip, findsWidgets);
    expect(t.getSize(clip.first).height, lessThan(full));
    await t.pumpAndSettle();
    expect(find.text('Dinner'), findsOneWidget);
  });

  testWidgets('a renamed plan updates the lock-screen plan on the next load', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({..._titlesOn, 'together_live_enabled': true});
    final live = FakeLiveStore();
    final rows = [
      _row(
        'd',
        '2026-11-02',
        startsAt: DateTime(2026, 11, 2, 12).toUtc().toIso8601String(),
        title: 'Lunch',
      ),
    ];
    await _pump(t, live: live, upcoming: rows);
    await t.pumpAndSettle();
    expect(live.shown.last.title, 'Lunch');
    rows[0] = {...rows[0], 'title': 'Lunch at Kozo'};
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    // What a realtime change does: the items refetch, the agenda follows.
    c.invalidate(togetherRangeProvider);
    await t.pumpAndSettle();
    expect(live.shown.last.title, 'Lunch at Kozo');
  });

  testWidgets('with no plan close, the hub ends the lock-screen plan', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({..._titlesOn, 'together_live_enabled': true});
    final live = FakeLiveStore();
    await _pump(
      t,
      live: live,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(live.shown, isEmpty);
    expect(live.ends, greaterThan(0));
  });

  testWidgets('turning the lock-screen plan on shows it straight away', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({..._titlesOn});
    final live = FakeLiveStore();
    await _pump(
      t,
      live: live,
      upcoming: [
        _row(
          'd',
          '2026-11-02',
          startsAt: DateTime(2026, 11, 2, 12).toUtc().toIso8601String(),
          title: 'Lunch',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(live.shown, isEmpty);
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    await c.read(togetherLiveEnabledProvider.notifier).set(true);
    await t.pumpAndSettle();
    expect(live.shown.last.title, 'Lunch');
  });

  testWidgets('with the calendar copy on, opening Together copies our plans', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({..._titlesOn, 'together_mirror_enabled': true});
    final mirror = FakeMirrorCalendar();
    await _pump(
      t,
      mirror: mirror,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(mirror.entries('Plans').map((e) => e.title), ['Dinner']);
  });

  testWidgets('turning the calendar copy on copies straight away', (t) async {
    SharedPreferences.setMockInitialValues({..._titlesOn});
    final mirror = FakeMirrorCalendar();
    await _pump(
      t,
      mirror: mirror,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(mirror.names, isEmpty);
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    await c.read(togetherMirrorEnabledProvider.notifier).set(true);
    await t.pumpAndSettle();
    expect(mirror.entries('Plans').map((e) => e.title), ['Dinner']);
  });

  testWidgets('the first visit copies each plan once, into one calendar', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({..._titlesOn, 'together_mirror_enabled': true});
    // A slow phone: the visit's sync is still waiting when the opt-in loads.
    final gate = Completer<void>();
    final mirror = FakeMirrorCalendar(gate: gate);
    await _pump(
      t,
      mirror: mirror,
      upcoming: [
        _row(
          'd',
          '2026-11-03',
          startsAt: '2026-11-03T19:00:00Z',
          title: 'Dinner',
        ),
      ],
    );
    await t.pumpAndSettle();
    gate.complete();
    await t.pumpAndSettle();
    expect(mirror.names, hasLength(1));
    expect(mirror.adds, 1);
  });

  testWidgets(
    'with no relationship any more, nothing of it is left on the phone',
    (t) async {
      SharedPreferences.setMockInitialValues({..._titlesOn, 'together_mirror_enabled': true});
      final mirror = FakeMirrorCalendar();
      final id = await mirror.create('Plans');
      (await SharedPreferences.getInstance()).setString(
        'together_mirror_calendar_id',
        id,
      );
      final live = FakeLiveStore();
      await _pump(t, relationshipId: null, mirror: mirror, live: live);
      await t.pumpAndSettle();
      expect(mirror.names, isEmpty);
      expect(live.ends, greaterThan(0));
    },
  );

  testWidgets('a pending share opens the new-event sheet once, then clears', (
    t,
  ) async {
    await _pump(t);
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    c.read(pendingShareProvider.notifier).state = PendingShare(
      'Picnic Sun',
      DateTime.now(),
    );
    await t.pumpAndSettle();
    expect(find.text('Add to the calendar'), findsOneWidget);
    expect(c.read(pendingShareProvider), isNull);
  });

  testWidgets('before Together is reachable a share waits, untouched', (
    t,
  ) async {
    await _pump(t, relationshipId: null);
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    c.read(pendingShareProvider.notifier).state = PendingShare(
      'Picnic Sun',
      DateTime.now(),
    );
    await t.pumpAndSettle();
    expect(find.text('Add to the calendar'), findsNothing);
    expect(c.read(pendingShareProvider)?.text, 'Picnic Sun');
  });

  testWidgets('a stale share is dropped quietly', (t) async {
    await _pump(t);
    final c = ProviderScope.containerOf(t.element(find.byType(TogetherScreen)));
    c.read(pendingShareProvider.notifier).state = PendingShare(
      'Old',
      DateTime.now().subtract(const Duration(minutes: 11)),
    );
    await t.pumpAndSettle();
    expect(find.text('Add to the calendar'), findsNothing);
    expect(c.read(pendingShareProvider), isNull);
  });

  testWidgets('a ritual suggestion waits in Needs you', (t) async {
    await _pump(
      t,
      needs: [
        {
          'need_kind': 'ritual_proposal',
          'item_id': 'rit-3',
          'title': 'Weekly call',
          'due_date': null,
          'created_by': 'kofi',
          'detail': {
            'template': 'weekly_call',
            'cadence': 'weekly',
            'weekday': 7,
            'local_time': '19:00',
            'duration_min': 60,
            'tz': 'UTC',
          },
        },
      ],
    );
    expect(find.text('Weekly call'), findsOneWidget);
    await t.tap(find.text('Weekly call'));
    await t.pumpAndSettle();
    expect(
      find.text("We're in"),
      findsOneWidget,
      reason: 'the suggestion sheet is open',
    );
  });
}
