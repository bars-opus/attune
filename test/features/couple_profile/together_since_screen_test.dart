import 'dart:math' as math;
import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/couple_profile/presentation/widgets/together_hearts_hero.dart';
import 'package:attune/features/couple_profile/presentation/widgets/together_love_note.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:attune/features/couple_profile/presentation/screens/together_since_screen.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_sheet.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/stories/data/story_read_repository.dart' show StoryDayCount;
import 'package:attune/features/stories/presentation/providers/story_providers.dart' show storyDayCountsProvider;
import 'package:attune/home/home_seams.dart' show homeAuthProvider;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/glow_sheet_scroll.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_couple_profile.dart';
import '../stories/support/ring_test_kit.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart' show partnerNameProvider;
import '../../helpers/home_harness.dart' show FakeHomeAuth, testUser;

final _now = DateTime(2025, 12, 15, 10);

/// The days-together count under the hearts.
final _count = find.descendant(
  of: find.byKey(const ValueKey('together-days')),
  matching: find.text('1,626'),
);

/// The page's own list (the countdown panel scrolls too).
final _page = find.descendant(
  of: find.byKey(const ValueKey('together-since-scroll')),
  matching: find.byType(Scrollable),
).first;

TogetherItem _item(String id, DateTime day) => TogetherItem(
  kind: TogetherItemKind.event,
  id: id,
  date: DateTime(day.year, day.month, day.day),
  allDay: true,
  title: id,
  participantIds: const ['ama', 'kofi'],
);

Future<FakeCoupleProfileServer> _pump(
  WidgetTester t, {
  String? since = '2021-07-03',
  String precision = 'day',
  bool readOnly = false,
  bool reduceMotion = false,
  bool settle = true,
  Completer<void>? hold,
  FakeHaptics? haptics,
  FakeSoundService? sounds,
  List<TogetherItem> together = const [],
  List<Override> extra = const [],
  List<DateTime> stories = const [],
  ThemeData? theme,
}) async {
  final server = FakeCoupleProfileServer(
    profiles: {
      'rel-1': aboutUsJson(
        togetherSince: since,
        precision: since == null ? null : precision,
        readOnly: readOnly,
      ),
    },
  )..hold = hold;
  // A phone's screen (390 × 844), as the page is laid out for.
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        coupleProfileEnabledProvider.overrideWithValue(true),
        coupleProfileRpcProvider.overrideWithValue(server.rpc),
        homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser('ama'))),
        hapticsProvider.overrideWithValue(haptics ?? FakeHaptics()),
        soundServiceProvider.overrideWithValue(sounds ?? FakeSoundService()),
        // The couple's calendar, as the month reads ask for it.
        togetherRangeProvider.overrideWith(
          (ref, a) async => [
            for (final i in together)
              if (!i.day.isBefore(a.start) && !i.day.isAfter(a.end)) i,
          ],
        ),
        // The calendar's story counts, by day.
        storyDayCountsProvider.overrideWith(
          (ref, k) async => [
            for (final d in stories)
              if (!d.isBefore(k.startOn) && !d.isAfter(k.endOn))
                StoryDayCount(occurredOn: d, itemCount: 1),
          ],
        ),
        ...extra,
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => MaterialApp(
              // The tests below describe the dark page unless told.
              theme: theme ?? AppTheme.darkTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder:
                  (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(disableAnimations: reduceMotion),
                    child: child!,
                  ),
              home: TogetherSinceScreen(relationshipId: 'rel-1', now: _now),
            ),
      ),
    ),
  );
  if (settle) await t.pumpAndSettle();
  return server;
}

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  testWidgets('light mode: the page stays dark with its green glow; only '
      'the rounded sheet is light (owner 2026-12-17)', (t) async {
    await _pump(t, theme: AppTheme.lightTheme);
    final scaffold = t.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, GlowPalette.darkPalette.ink);
    final count = t.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('together-days')),
        matching: find.byType(Text),
      ),
    );
    expect(count.style!.color, GlowPalette.darkPalette.text);
    final sheet = t.widget<Container>(
      find
          .descendant(of: find.byType(GlowSheet), matching: find.byType(Container))
          .first,
    );
    expect((sheet.decoration! as BoxDecoration).color, Colors.white);
  });

  testWidgets('dark mode: the rounded sheet and its cards follow the theme '
      '(owner 2026-12-17)', (t) async {
    final dark = AppTheme.darkTheme;
    await _pump(t, theme: dark);
    final sheet = t.widget<Container>(
      find
          .descendant(of: find.byType(GlowSheet), matching: find.byType(Container))
          .first,
    );
    final color = (sheet.decoration! as BoxDecoration).color;
    expect(color, isNot(Colors.white));
    expect(color, dark.colorScheme.surface);
    // The cards read in the app's own (dark) theme: their text is light.
    final sinceText = find.descendant(
      of: find.byType(TogetherLoveNote),
      matching: find.byType(Text),
    );
    final style = t.widget<Text>(sinceText.first).style!;
    expect(style.color!.computeLuminance(), greaterThan(0.5));
  });

  Color bar(WidgetTester t, int i) =>
      ((t.widget<DecoratedBox>(find.byKey(ValueKey('together-bar-$i'))).decoration) as BoxDecoration).color!;
  final strip = find.byKey(const ValueKey('together-strip'));
  // 3 Jul 2021 to 15 Dec 2025: today is bar 1,626; the 5th anniversary,
  // 200 days on, is bar 1,826, the last.
  const today = 1626;
  const anniversary = today + 200;
  String label(WidgetTester t) =>
      t.widget<Text>(find.byKey(const ValueKey('together-strip-label'))).data!;
  double centreOf(WidgetTester t, int i) =>
      t.getCenter(find.byKey(ValueKey('together-bar-$i'))).dx;
  double middle(WidgetTester t) => t.getCenter(strip).dx;
  double extent(WidgetTester t) =>
      t.getTopLeft(find.byKey(const ValueKey('together-bar-${today + 1}'))).dx -
      t.getTopLeft(find.byKey(const ValueKey('together-bar-$today'))).dx;
  ScrollPosition stripPosition(WidgetTester t) => t
      .state<ScrollableState>(find.descendant(of: strip, matching: find.byType(Scrollable)))
      .position;
  bool inView(WidgetTester t, int i) {
    final bars = find.byKey(ValueKey('together-bar-$i'));
    if (bars.evaluate().isEmpty) return false;
    final r = t.getRect(bars);
    final view = t.getRect(strip);
    return r.right > view.left && r.left < view.right;
  }

  testWidgets('a full date: the count, the strip, since, the days to the '
      'anniversary, then the breakdown', (t) async {
    await _pump(t);
    // 3 Jul 2021 to 15 Dec 2025.
    expect(find.text('Days together'), findsOneWidget);
    expect(_count, findsOneWidget);
    // No pills (owner 2026-12-08: removed).
    expect(find.text('Coming soon'), findsNothing);
    // A bar a day: it opens with today in the middle, white, its date
    // over the strip; the days before it green, the days to come grey.
    expect(label(t), MyDateFormat.join(['Today', 'Day 1,626']));
    expect(centreOf(t, today), moreOrLessEquals(middle(t), epsilon: 0.5));
    expect(bar(t, today), Colors.white);
    expect(bar(t, today - 1), bar(t, today - 4));
    expect(bar(t, today + 1), isNot(bar(t, today - 1)));
    expect(bar(t, today + 1), isNot(Colors.white));
    // The bars keep their size: as many as before fill the row, each the
    // full height (an empty box is 0 tall).
    final width = t.getSize(find.byKey(ValueKey('together-bar-$today'))).width;
    expect(width * togetherBars + 10 * (togetherBars - 1), moreOrLessEquals(t.getSize(strip).width, epsilon: 1));
    for (var i = today - 8; i <= today + 8; i++) {
      final size = t.getSize(find.byKey(ValueKey('together-bar-$i')));
      // The middle one a little taller (owner 2026-12-08).
      expect(size.height, i == today ? 68 : 60, reason: 'bar $i');
      expect(size.width, moreOrLessEquals(width), reason: 'bar $i');
    }
    // Centred on the others.
    expect(
      t.getCenter(find.byKey(const ValueKey('together-bar-$today'))).dy,
      moreOrLessEquals(t.getCenter(find.byKey(const ValueKey('together-bar-${today - 1}'))).dy),
    );
    // No numbers over the bars (owner 2026-12-08).
    expect(find.text('365'), findsNothing);
    expect(find.text('182'), findsNothing);
    // The date alone, no "Together since" over it (owner 2026-12-08).
    expect(find.text('Together since'), findsNothing);
    expect(find.byKey(const ValueKey('together-since-date')), findsOneWidget);
    expect(find.text('200 days to anniversary'), findsOneWidget);
    // The sheet, days first (owner 2026-12-08): from midnight on 3 Jul
    // 2021 to 10:00 on 15 Dec 2025.
    await t.scrollUntilVisible(find.byKey(const ValueKey('together-breakdown-seconds')), 200, scrollable: _page);
    final rows = ['days', 'hours', 'minutes', 'seconds'];
    final figures = ['1,626', '39,034', '2,342,040', '140,522,400'];
    for (var i = 0; i < rows.length; i++) {
      expect(
        find.descendant(of: find.byKey(ValueKey('together-breakdown-${rows[i]}')), matching: find.text(figures[i])),
        findsOneWidget,
        reason: rows[i],
      );
    }
    // Under the seconds: how far they've come (4 years) and the day's
    // message (owner 2026-12-08).
    await t.scrollUntilVisible(find.byKey(const ValueKey('together-love-note')), 200, scrollable: _page);
    expect(find.text('Look how far you\'ve come together.'), findsOneWidget);
    expect(find.text(togetherLoveNote(_en, 1626)), findsOneWidget);
    expect(
      t.getTopLeft(find.byKey(const ValueKey('together-love-note'))).dy,
      greaterThan(t.getTopLeft(find.byKey(const ValueKey('together-breakdown-seconds'))).dy),
    );
    final tops = rows
        .map((k) => t.getTopLeft(find.byKey(ValueKey('together-breakdown-$k'))).dy)
        .toList();
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('scrolling: the dark part draws back under the sheet, which '
      'stops at the bar', (t) async {
    await _pump(t);
    final scroll = find.byKey(const ValueKey('together-since-scroll'));
    double headerOpacity() => t.widget<Opacity>(
      find.ancestor(of: find.text('Days together'), matching: find.byType(Opacity)).first,
    ).opacity;
    expect(headerOpacity(), 1);
    final glow = find.byKey(const ValueKey('together-glow'));
    final glowAt = t.getRect(glow);
    await t.drag(scroll, const Offset(0, -150));
    await t.pump();
    // Part way: the glow hasn't moved or changed size; only what's on it
    // fades.
    expect(t.getRect(glow), glowAt);
    expect(find.ancestor(of: glow, matching: find.byType(Opacity)), findsNothing);
    expect(headerOpacity(), inExclusiveRange(0, 1));
    await t.drag(scroll, const Offset(0, -2000));
    await t.pumpAndSettle();
    // All the way: the dark part gone, the sheet's top at the bar's foot.
    expect(headerOpacity(), 0);
    final bar = t.getBottomLeft(find.byType(AppBar)).dy;
    final sheetTop = t.getTopLeft(find.byKey(const ValueKey('together-breakdown-days'))).dy;
    expect(sheetTop, greaterThanOrEqualTo(bar));
    expect(sheetTop, lessThan(bar + 80));
  });

  testWidgets('pulling down at the top: the heart grows with the pull, and '
      'settles back on letting go', (t) async {
    await _pump(t);
    final scroll = find.byKey(const ValueKey('together-since-scroll'));
    final heart = find.byType(TogetherHeartsHero);
    final rest = t.getRect(heart);
    final g = await t.startGesture(t.getCenter(scroll));
    await g.moveBy(const Offset(0, kTouchSlop + 1));
    await g.moveBy(const Offset(0, 60));
    await t.pump();
    final some = t.getRect(heart);
    expect(some.width, greaterThan(rest.width));
    // Further: bigger still; it keeps its middle over the page's.
    await g.moveBy(const Offset(0, 120));
    await t.pump();
    final more = t.getRect(heart);
    expect(more.width, greaterThan(some.width));
    expect(more.center.dx, moreOrLessEquals(rest.center.dx, epsilon: 0.5));
    // Never up into the bar: it grows from its foot, as far as the pull,
    // so its top stays where it was.
    expect(more.top, moreOrLessEquals(rest.top, epsilon: 0.5));
    await g.up();
    await t.pumpAndSettle();
    expect(t.getRect(heart), rest);
  });

  test('a different message each day, in turn', () {
    final notes = togetherLoveNotes(_en);
    expect(togetherLoveNote(_en, 0), notes.first);
    expect(togetherLoveNote(_en, 1), isNot(togetherLoveNote(_en, 0)));
    expect(togetherLoveNote(_en, notes.length), togetherLoveNote(_en, 0));
  });

  testWidgets('sliding: right to left, the days to come up to the '
      'anniversary; left to right, every day together back to the first',
      (t) async {
    await _pump(t);
    final green = bar(t, today - 1);
    final grey = bar(t, today + 1);
    expect(inView(t, anniversary), isFalse);
    await t.drag(strip, const Offset(-30000, 0));
    await t.pumpAndSettle();
    // The last bar is the anniversary, in the middle: its cake under it.
    expect(centreOf(t, anniversary), moreOrLessEquals(middle(t), epsilon: 0.5));
    expect(find.byKey(const ValueKey('together-bar-${anniversary + 1}')), findsNothing);
    expect(label(t), MyDateFormat.join([MyDateFormat.toDate(DateTime(2026, 7, 3)), 'Your 5th anniversary']));
    expect(find.byKey(const ValueKey('together-cake-$anniversary')), findsOneWidget);
    expect(bar(t, anniversary - 1), grey);
    await t.drag(strip, const Offset(60000, 0));
    await t.pumpAndSettle();
    // The first bar is the day they got together, a heart under it.
    expect(centreOf(t, 0), moreOrLessEquals(middle(t), epsilon: 0.5));
    expect(label(t), MyDateFormat.join([MyDateFormat.toDate(DateTime(2021, 7, 3)), 'The day you got together']));
    expect(find.byKey(const ValueKey('together-heart-0')), findsOneWidget);
    expect(bar(t, 1), green);
    expect(find.byKey(const ValueKey('together-bar--1')), findsNothing);
  });

  testWidgets('a slide settles a bar in the middle; each day passing ticks',
      (t) async {
    final haptics = FakeHaptics();
    await _pump(t, haptics: haptics);
    final e = extent(t);
    // A little over three bars, let go gently: it settles on the third.
    // (The first touch-slop of a drag only starts it.)
    await t.timedDrag(strip, Offset(-(3 * e + e * 0.3 + kTouchSlop), 0), const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(centreOf(t, today + 3), moreOrLessEquals(middle(t), epsilon: 0.5));
    expect(label(t), MyDateFormat.join([MyDateFormat.toDate(DateTime(2025, 12, 18)), 'In 3 days']));
    expect(haptics.selectionCount, greaterThanOrEqualTo(3));
    // And the taller bar moved with it.
    expect(t.getSize(find.byKey(const ValueKey('together-bar-${today + 3}'))).height, 68);
    expect(t.getSize(find.byKey(const ValueKey('together-bar-$today'))).height, 60);
  });

  testWidgets('a finger slide ticks once for every day that passes the '
      'middle', (t) async {
    final haptics = FakeHaptics();
    await _pump(t, haptics: haptics);
    final e = extent(t);
    final start = haptics.selectionCount;
    final gesture = await t.startGesture(t.getCenter(strip));
    // Past the touch slop, then one bar at a time, holding the finger down.
    await gesture.moveBy(const Offset(-kTouchSlop - 1, 0));
    await t.pump();
    for (var k = 0; k < 5; k++) {
      await gesture.moveBy(Offset(-e, 0));
      await t.pump();
    }
    // One tick for each day the middle moved on, never more or fewer.
    final moved = (stripPosition(t).pixels / e).round() - today;
    expect(moved, greaterThanOrEqualTo(4));
    expect(haptics.selectionCount - start, moved);
    await gesture.up();
    await t.pumpAndSettle();
  });

  testWidgets('a past anniversary has a heart and its name', (t) async {
    await _pump(t);
    // 3 Jul 2025, the 4th: bar 1,461.
    stripPosition(t).jumpTo(1461 * extent(t));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('together-heart-1461')), findsOneWidget);
    expect(label(t), MyDateFormat.join([MyDateFormat.toDate(DateTime(2025, 7, 3)), 'Your 4th anniversary']));
  });

  testWidgets('a day with anything on the calendar has a dot: its items '
      'and its stories', (t) async {
    await _pump(
      t,
      together: [_item('dinner', DateTime(2025, 12, 13)), _item('trip', DateTime(2025, 12, 20))],
      stories: [DateTime(2025, 12, 10), DateTime(2025, 11, 30)],
    );
    // A story alone: a dot too.
    expect(find.byKey(const ValueKey('together-dot-${today - 5}')), findsOneWidget);
    expect(find.byKey(const ValueKey('together-dot-${today - 2}')), findsOneWidget);
    expect(find.byKey(const ValueKey('together-dot-${today + 5}')), findsOneWidget);
    expect(find.byKey(const ValueKey('together-dot-${today - 1}')), findsNothing);
    expect(find.byKey(const ValueKey('together-dot-$today')), findsNothing);
    // Last month's, once it's in view.
    stripPosition(t).jumpTo((today - 15) * extent(t));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('together-dot-${today - 15}')), findsOneWidget);
  });

  testWidgets("the day in the middle: its dot grows (owner 2026-12-10)", (
    t,
  ) async {
    await _pump(t, together: [_item('dinner', DateTime(2025, 12, 13))]);
    // The row is the marks' height; the circle is the dot's width.
    final dot = find.byKey(ValueKey('together-dot-${today - 2}'));
    expect(t.getSize(dot).width, 5);
    stripPosition(t).jumpTo((today - 2) * extent(t));
    await t.pumpAndSettle();
    // Owner 2026-12-11: bigger when centred (was 9).
    expect(t.getSize(dot).width, 14);
    // Moved on: back to its size.
    stripPosition(t).jumpTo((today - 1) * extent(t));
    await t.pumpAndSettle();
    expect(t.getSize(dot).width, 5);
  });

  testWidgets('tapping a bar brings it to the middle and opens its day',
      (t) async {
    // The day sheet's own needs (its stories, the partner's name), as the
    // calendar's tests give them.
    await _pump(
      t,
      together: [_item('dinner', DateTime(2025, 12, 13))],
      extra: [
        ...ringContainerOverrides(RingGateway()),
        togetherMeProvider.overrideWithValue('ama'),
        partnerNameProvider.overrideWith((ref) async => 'Kofi'),
        coupleNameProvider.overrideWith((ref, id) async => null),
      ],
    );
    await t.tap(find.byKey(ValueKey('together-bar-${today - 2}')));
    await t.pumpAndSettle();
    expect(centreOf(t, today - 2), moreOrLessEquals(middle(t), epsilon: 0.5));
    final sheet = t.widget<CalendarDaySheet>(find.byType(CalendarDaySheet));
    expect(sheet.date, DateTime(2025, 12, 13));
    expect(sheet.relationshipId, 'rel-1');
    // In the app's own theme, as on the calendar: not this page's dark one.
    final sheetTheme = Theme.of(t.element(find.byType(CalendarDaySheet)));
    final appTheme = Theme.of(t.element(find.byType(TogetherSinceScreen)));
    expect(sheetTheme.brightness, appTheme.brightness);
    expect(sheetTheme.colorScheme, appTheme.colorScheme);
  });

  testWidgets('the anniversary itself: today is the last bar', (t) async {
    await _pump(t, since: '2020-12-15');
    expect(find.text('Anniversary today'), findsOneWidget);
    // 15 Dec 2020 to 15 Dec 2025: 1,826 days, today the last.
    expect(label(t), MyDateFormat.join(['Today', 'Day 1,826']));
    await t.drag(strip, const Offset(-30000, 0));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('together-bar-1827')), findsNothing);
    expect(centreOf(t, 1826), moreOrLessEquals(middle(t), epsilon: 0.5));
    // No cake: the day is here.
    expect(find.byKey(const ValueKey('together-cake-1826')), findsNothing);
  });

  testWidgets('only a month: no strip lit, no breakdown, and it asks for '
      'the day', (t) async {
    await _pump(t, since: '2024-10-01', precision: 'month');
    expect(find.byKey(const ValueKey('together-breakdown-days')), findsNothing);
    expect(find.byKey(const ValueKey('together-to-anniversary')), findsNothing);
    expect(bar(t, 0), bar(t, togetherBars - 1));
    await t.tap(find.text('Add the day'));
    await t.pumpAndSettle();
    expect(find.byType(AboutUsQuestionFlow), findsOneWidget);
  });

  testWidgets('read-only (paused, an ending): nothing asks', (t) async {
    await _pump(t, since: '2024-10-01', precision: 'month', readOnly: true);
    expect(find.text('Add the day'), findsNothing);
  });

  testWidgets('reduce motion: the hearts still and the count at once', (t) async {
    await _pump(t, reduceMotion: true, settle: false);
    await t.pump();
    expect(_count, findsOneWidget);
    expect(find.byKey(const ValueKey('together-hearts-fx')), findsNothing);
    // The green in view, lit at once.
    expect(bar(t, today - 8), bar(t, today - 1));
    expect(bar(t, today + 1), isNot(bar(t, today - 1)));
  });

  testWidgets('the hearts play, then rest; the heart is red and holds no '
      'count', (t) async {
    await _pump(t, settle: false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('together-hearts-fx')), findsOneWidget);
    await t.pumpAndSettle();
    expect(t.hasRunningAnimations, isFalse);
    final hero = t.widget<TogetherHeartsHero>(find.byType(TogetherHeartsHero));
    expect(hero.showCount, isFalse);
    expect(find.byKey(const ValueKey('together-heart-count')), findsNothing);
    expect(_count, findsOneWidget);
  });

  testWidgets('the hearts chime as they rise, each play; only a tap has a '
      'haptic, a firm one', (t) async {
    final haptics = FakeHaptics();
    final sounds = FakeSoundService();
    await _pump(t, haptics: haptics, sounds: sounds);
    // Opening: the chime once (and the count's ticks), no haptic.
    List<AppSound> chimes() =>
        [for (final s in sounds.played) if (s == AppSound.togetherHearts) s];
    expect(chimes(), [AppSound.togetherHearts]);
    expect((haptics.lightCount, haptics.selectionCount, haptics.mediumCount), (0, 0, 0));
    // A tap: a firm haptic, and the chime again as the hearts rise.
    await t.tap(find.byKey(const ValueKey('together-heart')));
    await t.pump();
    expect(haptics.mediumCount, 1);
    // The hearts come out at once, so the chime does too.
    expect(chimes(), hasLength(2));
    await t.pumpAndSettle();
    expect(chimes(), [AppSound.togetherHearts, AppSound.togetherHearts]);
    expect((haptics.lightCount, haptics.selectionCount, haptics.mediumCount), (0, 0, 1));
  });

  testWidgets('a tap plays only the hearts coming out: the big heart stays '
      '(owner 2026-12-12)', (t) async {
    await _pump(t);
    double scale() =>
        t.widget<Transform>(find.byKey(const ValueKey('together-heart-scale'))).transform.getMaxScaleOnAxis();
    expect(scale(), closeTo(1, 0.001));
    await t.tap(find.byKey(const ValueKey('together-heart')));
    var lowest = double.infinity;
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 40));
      lowest = math.min(lowest, scale());
    }
    expect(lowest, greaterThan(0.95), reason: 'never vanishes to pop in again');
    expect(find.byKey(const ValueKey('together-hearts-fx')), findsOneWidget);
    await t.pumpAndSettle();
    expect(scale(), closeTo(1, 0.001));
  });

  testWidgets('the count ticks as each number changes (owner 2026-12-10)',
      (t) async {
    final sounds = FakeSoundService();
    await _pump(t, sounds: sounds, settle: false);
    // Frame by frame through the 1.4 s count: a tick on each frame the
    // number moved on.
    for (var i = 0; i < 100; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final ticks =
        sounds.played.where((s) => s == AppSound.togetherCountTick).length;
    expect(ticks, greaterThan(40));
    await t.pumpAndSettle();
  });

  testWidgets('sliding to the days to come clicks deeper, one a day', (t) async {
    final sounds = FakeSoundService();
    await _pump(t, sounds: sounds);
    sounds.played.clear();
    final e = extent(t);
    final gesture = await t.startGesture(t.getCenter(strip));
    await gesture.moveBy(const Offset(-kTouchSlop - 1, 0));
    await t.pump(const Duration(milliseconds: 50));
    for (var k = 0; k < 5; k++) {
      await gesture.moveBy(Offset(-e, 0));
      await t.pump(const Duration(milliseconds: 50));
    }
    // Right to left: the days to come, so the pitched-down click.
    final future =
        sounds.played.where((s) => s == AppSound.togetherBarTickFuture).length;
    final moved = (stripPosition(t).pixels / e).round() - today;
    expect(moved, greaterThanOrEqualTo(4));
    expect(future, moved);
    expect(sounds.played, isNot(contains(AppSound.togetherBarTick)));
    await gesture.up();
    await t.pumpAndSettle();
  });

  testWidgets('sliding back through the days behind: the brighter click', (
    t,
  ) async {
    final sounds = FakeSoundService();
    await _pump(t, sounds: sounds);
    sounds.played.clear();
    final e = extent(t);
    final gesture = await t.startGesture(t.getCenter(strip));
    await gesture.moveBy(const Offset(kTouchSlop + 1, 0));
    await t.pump(const Duration(milliseconds: 50));
    for (var k = 0; k < 5; k++) {
      await gesture.moveBy(Offset(e, 0));
      await t.pump(const Duration(milliseconds: 50));
    }
    final past =
        sounds.played.where((s) => s == AppSound.togetherBarTick).length;
    final moved = today - (stripPosition(t).pixels / e).round();
    expect(moved, greaterThanOrEqualTo(4));
    expect(past, moved);
    expect(sounds.played, isNot(contains(AppSound.togetherBarTickFuture)));
    await gesture.up();
    await t.pumpAndSettle();
  });

  testWidgets('a fast slide: clicks at most one each 35 ms', (t) async {
    final sounds = FakeSoundService();
    await _pump(t, sounds: sounds);
    sounds.played.clear();
    final e = extent(t);
    final gesture = await t.startGesture(t.getCenter(strip));
    await gesture.moveBy(const Offset(-kTouchSlop - 1, 0));
    await t.pump(const Duration(milliseconds: 10));
    for (var k = 0; k < 6; k++) {
      await gesture.moveBy(Offset(-e, 0));
      await t.pump(const Duration(milliseconds: 10));
    }
    final clicks = sounds.played
        .where(
          (s) =>
              s == AppSound.togetherBarTick ||
              s == AppSound.togetherBarTickFuture,
        )
        .length;
    // Six days in about 60 ms: two clicks, not six.
    expect(clicks, lessThanOrEqualTo(3));
    expect(clicks, greaterThanOrEqualTo(1));
    await gesture.up();
    await t.pumpAndSettle();
  });

  testWidgets('reduce motion: silent, and no haptic', (t) async {
    final haptics = FakeHaptics();
    final sounds = FakeSoundService();
    await _pump(t, reduceMotion: true, haptics: haptics, sounds: sounds);
    await t.tap(find.byKey(const ValueKey('together-heart')));
    await t.pumpAndSettle();
    expect(sounds.played, isEmpty);
    expect(haptics.mediumCount, 0);
  });

  testWidgets('loading: the app bar stays, the page waits in the skeleton',
      (t) async {
    final hold = Completer<void>();
    await _pump(t, hold: hold, settle: false);
    await t.pump();
    expect(find.byType(CircleAppBar), findsOneWidget);
    expect(find.text('Our time together'), findsNothing);
    expect(find.byKey(const ValueKey('together-since-skeleton')), findsOneWidget);
    hold.complete();
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('together-since-skeleton')), findsNothing);
    expect(_count, findsOneWidget);
  });

  testWidgets('taken away since: it asks again', (t) async {
    await _pump(t, since: null);
    expect(find.text('Days together'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Add when you got together'), findsOneWidget);
  });
}
