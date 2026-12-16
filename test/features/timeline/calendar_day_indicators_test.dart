// Tests for the calendar's per-author story avatars, the event color
// key, and the day sheet a date opens.
//
// House pattern, matching story_calendar_test.dart: never mock
// SupabaseClient or Riverpod internals — override
// `storyReadGatewayProvider` with a fake `StoryReadGateway` and drive
// the real providers/widgets through a `ProviderScope`.
//
// The load-bearing assertion here is the PER-AUTHOR one: a day both
// partners posted on must draw TWO story avatars, not one. That is the
// entire reason migration 20260951010000 exists — before it,
// `list_story_day_counts` returned one row per day with no author
// breakdown, so the calendar could only ever say "this date has
// stories". A test that only checked "an avatar appears" would pass
// just as well against the old single-row shape and prove nothing.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/reminders/presentation/reminder_icons.dart';
import 'package:attune/features/stories/data/story_read_repository.dart';
import 'package:attune/features/stories/presentation/providers/story_providers.dart';
import 'package:attune/features/stories/presentation/widgets/story_ring.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_indicators.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show partnerNameProvider;
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

const _myId = 'me-1';
const _partnerId = 'partner-1';
const _relationshipId = 'rel-1';

final _day = DateTime(2026, 6, 15);

/// Signed in as _myId, so the sheet can tell my ring from my partner's.
final _signedInUser = User(
  id: _myId,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-06-01T00:00:00Z',
);

StoryDayCount _count({
  required String authorId,
  int itemCount = 1,
  int dayItemCount = 1,
  String? thumbnailKey = 'story-media/thumb.jpg',
  DateTime? occurredOn,
}) {
  return StoryDayCount(
    occurredOn: occurredOn ?? _day,
    authorId: authorId,
    itemCount: itemCount,
    dayItemCount: dayItemCount,
    newestThumbnailKey: thumbnailKey,
  );
}

StoryItem _item({
  required String id,
  String authorId = _partnerId,
  String mediaType = 'image',
  bool hasBeenViewed = false,
}) {
  return StoryItem(
    id: id,
    clientStoryId: 'client-$id',
    relationshipId: _relationshipId,
    authorId: authorId,
    mediaType: mediaType,
    mediaKey: 'story-media/$id.jpg',
    thumbnailKey: 'story-media/$id-thumb.jpg',
    mediaWidth: 1080,
    mediaHeight: 1920,
    durationMs: null,
    occurredOn: _day,
    createdAt: DateTime(2026, 6, 15, 10),
    // Deliberately already expired: an expired story still belongs to
    // its calendar day (stories spec §1/§3.2), and nothing in this
    // widget path may filter it out.
    expiresAt: DateTime(2026, 6, 16, 10),
    hasBeenViewed: hasBeenViewed,
  );
}

class _FakeGateway implements StoryReadGateway {
  _FakeGateway({
    List<StoryDayCount> dayCounts = const [],
    List<StoryItem> dayItems = const [],
  }) : _dayCounts = dayCounts,
       _dayItems = dayItems;

  final List<StoryDayCount> _dayCounts;
  final List<StoryItem> _dayItems;

  @override
  Future<List<StoryDayCount>> listDayCounts({
    required String relationshipId,
    required DateTime startOn,
    required DateTime endOn,
  }) async => List.of(_dayCounts);

  @override
  Future<StoryItemPage> listDayItems({
    required String relationshipId,
    required DateTime occurredOn,
    StoryPageCursor? after,
    int limit = 50,
    String? authorId,
  }) async => StoryItemPage(items: List.of(_dayItems), nextCursor: null);

  @override
  Future<StoryItemPage> listActiveItems({
    required String relationshipId,
    required String authorId,
    StoryPageCursor? after,
    int limit = 50,
  }) async => const StoryItemPage(items: [], nextCursor: null);

  @override
  Future<List<StoryRingSummary>> getRingSummary({
    required String relationshipId,
  }) async => const [];

  @override
  Future<void> markViewed({required String storyItemId}) async {}

  @override
  Future<void> deleteItem({required String storyItemId}) async {}

  @override
  Future<StoryReplyTarget?> getReplyTarget({
    required String storyItemId,
  }) async => null;

  /// Returning a non-null URL would make the widget reach for a real
  /// network image in a widget test; null exercises the neutral-fill
  /// branch, which is all these assertions need (they count avatars,
  /// they do not assert on decoded pixels).
  @override
  Future<String?> signMediaUrl(String storageKey) async => null;

  @override
  Stream<void> watchChangeSignal({required String relationshipId}) =>
      const Stream<void>.empty();

  @override
  void disposeChannel(String relationshipId) {}

  @override
  void disposeAllChannels() {}
}

Widget _wrap(
  Widget child,
  _FakeGateway gateway, {
  List<TogetherItem> items = const [],
}) {
  return ProviderScope(
    overrides: [
      storyReadGatewayProvider.overrideWithValue(gateway),
      currentUserProvider.overrideWithValue(_signedInUser),
      // The day's items, as the calendar's month read gives them.
      togetherRangeProvider.overrideWith((ref, a) async => items),
      togetherMeProvider.overrideWithValue(_myId),
      partnerNameProvider.overrideWith((ref) async => 'Kofi'),
      coupleNameProvider.overrideWith((ref, id) async => null),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: child)),
    ),
  );
}

void main() {
  group('upcoming is filled, stories are outlined', () {
    BoxDecoration markFor(WidgetTester tester, String label) {
      final mark = find.descendant(
        of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
        matching: find.byType(Container),
      );
      return tester.widget<Container>(mark.first).decoration! as BoxDecoration;
    }

    testWidgets('a day with something upcoming shows a solid primary dot', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(relationshipId: _relationshipId, date: _day, eventTypes: const [], upcoming: const ['plan']),
          _FakeGateway(dayCounts: const []),
        ),
      );
      await tester.pumpAndSettle();
      final primary = Theme.of(tester.element(find.byType(CalendarDayIndicators))).colorScheme.primary;
      final d = markFor(tester, 'Upcoming');
      expect(d.color, primary); // filled, at full strength
      expect(d.border, isNull); // not an outline
    });

    testWidgets('the key matches: Upcoming filled, Story outlined', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: CalendarLegend(eventTypes: [], hasStories: true, hasUpcoming: true))),
      );
      final primary = Theme.of(tester.element(find.byType(CalendarLegend))).colorScheme.primary;
      BoxDecoration swatch(String label) => tester.widget<Container>(
        find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first, matching: find.byType(Container)).first,
      ).decoration! as BoxDecoration;
      expect(swatch('Upcoming').color, primary);
      expect(swatch('Upcoming').border, isNull);
      expect(swatch('Story').border, isNotNull);
    });
  });

  group('a dot per item, in its colour (owner 2026-12-08)', () {
    TogetherItem plan(String id, String color) => TogetherItem(
      kind: TogetherItemKind.planningDate,
      id: id,
      date: _day,
      allDay: true,
      title: 'Plan $id',
      participantIds: const [_myId, _partnerId],
      createdBy: _myId,
      sourceRef: {
        'category_name': 'Trips',
        'category_color': color,
        'category_icon': 'flight',
        'category_key': 'trips',
      },
    );

    List<Color> dotColors(WidgetTester tester) => [
      for (final c in tester.widgetList<Container>(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.label ?? '').contains('pcoming'),
          ),
          matching: find.byType(Container),
        ),
      ))
        (c.decoration! as BoxDecoration).color!,
    ];

    testWidgets('three plans draw three dots, each its category colour', (tester) async {
      final items = [plan('a', 'blue'), plan('b', 'green'), plan('c', 'pink')];
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(relationshipId: null, date: _day, eventTypes: const [], upcoming: items),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(CalendarDayIndicators));
      expect(find.bySemanticsLabel('3 upcoming'), findsOneWidget);
      expect(dotColors(tester), [
        for (final i in items) togetherItemColor(context, i, _myId),
      ]);
      // Distinct categories, distinct dots — not one green circle.
      expect(dotColors(tester).toSet().length, 3);
    });

    testWidgets('more than five shows four dots and a +count', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(
            relationshipId: null,
            date: _day,
            eventTypes: const [],
            upcoming: [for (var i = 0; i < 7; i++) plan('$i', 'blue')],
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('7 upcoming'), findsOneWidget);
      expect(dotColors(tester), hasLength(kCalendarMaxUpcomingDots - 1));
      expect(find.text('+3'), findsOneWidget);
    });
  });

  group('marks pop in when they arrive (owner 2026-12-08)', () {
    double dotScale(WidgetTester tester) {
      final scale = find.descendant(
        of: find.byType(CalendarDayIndicators),
        matching: find.byType(Transform),
      );
      if (scale.evaluate().isEmpty) return 1; // reduce motion: no wrapper
      return tester.widget<Transform>(scale.first).transform.storage[0]; // x scale
    }

    testWidgets('a new dot grows in, then rests at full size', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(relationshipId: null, date: _day, eventTypes: const [], upcoming: const ['plan']),
          _FakeGateway(),
        ),
      );
      expect(dotScale(tester), lessThan(0.5));
      await tester.pumpAndSettle();
      expect(dotScale(tester), closeTo(1, 0.001));
    });

    testWidgets('with reduce motion the dot is there at once', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _wrap(
            CalendarDayIndicators(relationshipId: null, date: _day, eventTypes: const [], upcoming: const ['plan']),
            _FakeGateway(),
          ),
        ),
      );
      expect(dotScale(tester), 1);
    });
  });

  group('reminders show their occasion, as in the Upcoming row', () {
    testWidgets('a birthday draws the pink cake, not the plain dot', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(
            relationshipId: null,
            date: _day,
            eventTypes: const [],
            reminderTypes: const ['birthday'],
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();
      final icon = tester.widget<Icon>(find.byIcon(reminderOccasionIcon('birthday')));
      expect(icon.color, reminderOccasionColor('birthday', tester.element(find.byType(CalendarDayIndicators))));
      expect(find.bySemanticsLabel('Birthday'), findsOneWidget);
      expect(find.bySemanticsLabel('Upcoming'), findsNothing);
    });

    testWidgets('a plan on the same day keeps its dot beside the occasion', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(
            relationshipId: null,
            date: _day,
            eventTypes: const [],
            reminderTypes: const ['anniversary', 'birthday'],
            upcoming: const ['plan'],
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();
      // One occasion per day (the day sheet lists the rest), plus the dot.
      expect(find.byIcon(reminderOccasionIcon('anniversary')), findsOneWidget);
      expect(find.byIcon(reminderOccasionIcon('birthday')), findsNothing);
      expect(find.bySemanticsLabel('Upcoming'), findsOneWidget);
    });

    testWidgets('the key names each occasion shown, with its icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: Scaffold(
            body: CalendarLegend(
              eventTypes: [],
              reminderTypes: ['birthday'],
              hasStories: false,
              hasUpcoming: false,
            ),
          ),
        ),
      );
      expect(find.text('Birthday'), findsOneWidget);
      expect(find.byIcon(reminderOccasionIcon('birthday')), findsOneWidget);
      expect(find.text('Upcoming'), findsNothing);
    });
  });

  group('CalendarDayIndicators — per-author story avatars', () {
    testWidgets(
      'a day BOTH partners posted on draws TWO story avatars, not one',
      (tester) async {
        final gateway = _FakeGateway(
          dayCounts: [
            _count(authorId: _myId, dayItemCount: 2),
            _count(authorId: _partnerId, dayItemCount: 2),
          ],
        );

        await tester.pumpWidget(
          _wrap(
            CalendarDayIndicators(
              relationshipId: _relationshipId,
              date: _day,
              eventTypes: const [],
            ),
            gateway,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('cal-story-$_myId')),
          findsOneWidget,
          reason: 'my own story on this day must draw its own avatar',
        );
        expect(
          find.byKey(const ValueKey('cal-story-$_partnerId')),
          findsOneWidget,
          reason: "the partner's story on this day must draw its own "
              'avatar — one avatar per author is the whole point of the '
              'per-author day-counts migration',
        );
      },
    );

    testWidgets('a day only one partner posted on draws exactly one avatar', (
      tester,
    ) async {
      final gateway = _FakeGateway(
        dayCounts: [_count(authorId: _partnerId)],
      );

      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(
            relationshipId: _relationshipId,
            date: _day,
            eventTypes: const [],
          ),
          gateway,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('cal-story-$_partnerId')), findsOneWidget);
      expect(find.byKey(const ValueKey('cal-story-$_myId')), findsNothing);
    });

    testWidgets('a day with no stories draws no story avatar', (tester) async {
      final gateway = _FakeGateway(
        // A story exists in the month, but on a DIFFERENT day.
        dayCounts: [
          _count(authorId: _partnerId, occurredOn: DateTime(2026, 6, 14)),
        ],
      );

      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(
            relationshipId: _relationshipId,
            date: _day,
            eventTypes: const [],
          ),
          gateway,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('cal-story-$_partnerId')), findsNothing);
    });

    testWidgets(
      'a null relationshipId renders no story avatars but still renders '
      'event indicators',
      (tester) async {
        final gateway = _FakeGateway(
          dayCounts: [_count(authorId: _partnerId)],
        );

        await tester.pumpWidget(
          _wrap(
            CalendarDayIndicators(
              relationshipId: null,
              date: _day,
              eventTypes: const ['milestone'],
            ),
            gateway,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('cal-story-$_partnerId')), findsNothing);
        expect(find.byIcon(Icons.flag), findsOneWidget);
      },
    );
  });

  group('CalendarDayIndicators — events', () {
    testWidgets(
      'each event type draws its own glyph, so the type survives a '
      'colorblind reading',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            CalendarDayIndicators(
              relationshipId: null,
              date: _day,
              eventTypes: const ['conflict'],
            ),
            _FakeGateway(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.bolt), findsOneWidget);
      },
    );

    testWidgets('an empty day with nothing at all renders nothing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDayIndicators(
            relationshipId: null,
            date: _day,
            eventTypes: const [],
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Row), findsNothing);
    });
  });

  group('CalendarLegend', () {
    testWidgets('renders only the event types actually present', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const CalendarLegend(
            eventTypes: ['milestone'],
            hasStories: true,
            hasUpcoming: true,
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Milestone'), findsOneWidget);
      expect(find.text('Story'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      // A type not present this month must not be advertised in the key.
      expect(find.text('Anniversary'), findsNothing);
      expect(find.text('Conflict'), findsNothing);
    });

    testWidgets('renders nothing when there is nothing to key', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const CalendarLegend(
            eventTypes: [],
            hasStories: false,
            hasUpcoming: false,
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Wrap), findsNothing);
    });
  });

  group('CalendarDaySheet', () {
    testWidgets(
      'a day BOTH partners posted on shows TWO rings, one per author — '
      'not one tile per story',
      (tester) async {
        final gateway = _FakeGateway(
          dayItems: [
            // Three items, two authors: the ring count must follow the
            // AUTHOR count (2), never the item count (3). A per-story
            // row would render three here.
            _item(id: 's1', authorId: _partnerId),
            _item(id: 's2', authorId: _myId),
            _item(id: 's3', authorId: _myId),
          ],
        );

        await tester.pumpWidget(
          _wrap(
            CalendarDaySheet(
              relationshipId: _relationshipId,
              date: _day,
            ),
            gateway,
          ),
        );
        await tester.pumpAndSettle();

        // Every item is already past its expiresAt — the rings must
        // still show, since expiry hides a story from the REEL, not
        // from the calendar.
        expect(find.text('3 stories'), findsOneWidget);
        expect(find.byType(StoryRing), findsNWidgets(2));
        expect(
          find.byKey(const ValueKey('day-story-ring-$_myId')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('day-story-ring-$_partnerId')),
          findsOneWidget,
        );

        // My ring carries BOTH my items as segments, the partner's
        // carries their one — proof the grouping is per author, not a
        // ring-per-item in disguise.
        // The ValueKey is on the _AuthorDayRing wrapper; the StoryRing
        // it builds is the descendant actually under test.
        StoryRing ringFor(String authorId) => tester.widget<StoryRing>(
          find.descendant(
            of: find.byKey(ValueKey('day-story-ring-$authorId')),
            matching: find.byType(StoryRing),
          ),
        );
        final mine = ringFor(_myId);
        final theirs = ringFor(_partnerId);
        expect(mine.segmentCount, 2);
        expect(mine.isMine, isTrue);
        expect(theirs.segmentCount, 1);
        expect(theirs.isMine, isFalse);
      },
    );

    testWidgets(
      'a day only one partner posted on shows exactly ONE ring',
      (tester) async {
        final gateway = _FakeGateway(
          dayItems: [
            _item(id: 's1', authorId: _partnerId),
            _item(id: 's2', authorId: _partnerId),
          ],
        );

        await tester.pumpWidget(
          _wrap(
            CalendarDaySheet(
              relationshipId: _relationshipId,
              date: _day,
            ),
            gateway,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(StoryRing), findsOneWidget);
        expect(
          find.byKey(const ValueKey('day-story-ring-$_myId')),
          findsNothing,
        );
      },
    );

    testWidgets(
      "my own ring renders every segment bright: hasBeenViewed on my own "
      'story means my PARTNER saw it, not that I did',
      (tester) async {
        final gateway = _FakeGateway(
          dayItems: [
            _item(id: 's1', authorId: _myId, hasBeenViewed: true),
            _item(id: 's2', authorId: _myId, hasBeenViewed: true),
            // The partner's, genuinely seen by me.
            _item(id: 's3', authorId: _partnerId, hasBeenViewed: true),
          ],
        );

        await tester.pumpWidget(
          _wrap(
            CalendarDaySheet(
              relationshipId: _relationshipId,
              date: _day,
            ),
            gateway,
          ),
        );
        await tester.pumpAndSettle();

        // The ValueKey is on the _AuthorDayRing wrapper; the StoryRing
        // it builds is the descendant actually under test.
        StoryRing ringFor(String authorId) => tester.widget<StoryRing>(
          find.descendant(
            of: find.byKey(ValueKey('day-story-ring-$authorId')),
            matching: find.byType(StoryRing),
          ),
        );
        final mine = ringFor(_myId);
        final theirs = ringFor(_partnerId);
        // Reading hasBeenViewed literally for my own ring would fade
        // every segment of it forever, since the author never marks
        // their own story viewed.
        expect(mine.unviewedCount, 2);
        // The partner's IS viewed, so it correctly reads as seen.
        expect(theirs.unviewedCount, 0);
      },
    );

    testWidgets('a day with no stories renders no story section', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDaySheet(
            relationshipId: _relationshipId,
            date: _day,
          ),
          _FakeGateway(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('stories'), findsNothing);
      expect(find.bySemanticsLabel('Story from this day'), findsNothing);
    });

    testWidgets("lists the day's moments as the Agenda's rows", (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CalendarDaySheet(
            relationshipId: _relationshipId,
            date: _day,
          ),
          _FakeGateway(),
          items: [
            TogetherItem(
              kind: TogetherItemKind.moment,
              id: 'm1',
              date: _day,
              allDay: true,
              title: 'Our first trip',
              participantIds: const [_myId],
              createdBy: _myId,
              sourceRef: const {'event_type': 'milestone', 'note': 'Lisbon'},
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.text('Our first trip'),
          matching: find.byType(TogetherItemRow),
        ),
        findsOneWidget,
      );
    });

    testWidgets('my ring on a past day draws no + (a capture would post today)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final gateway = _FakeGateway(dayItems: [_item(id: 's1', authorId: _myId)]);
      await tester.pumpWidget(
        _wrap(
          CalendarDaySheet(
            relationshipId: _relationshipId,
            date: _day,
          ),
          gateway,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Add to your story'), findsNothing);
      handle.dispose();
    });
  });
}
