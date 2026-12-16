// A date's hero. Owner 2026-12-10: a short banner from the top of the
// screen, faint copies of the idea's icon in its colour drifting behind the
// clear bar and the name (once on opening), the name (tap to rename), then
// the pills centred. The circle, its hearts and its Memories photo are
// gone; a pull at the top grows the name and lets blossoms fall. No
// category name by back.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_idea_icon.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/date_night_hero.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Map<String, dynamic> _detail({
  String title = 'Beach day',
  String seedKey = 'date_nights',
  String? purpose,
  bool isTemplate = false,
  String? day = '2099-12-18',
  List<String> memories = const [],
}) => fakeEntryDetailJson(
  title: title,
  seedKey: seedKey,
  purpose: purpose,
  isTemplate: isTemplate,
  categoryName: 'Date nights',
  blocks: [
    fakeBlockJson(
      id: 'd1',
      type: 'date',
      payload: {'title': 'When'},
      dateStart: day,
    ),
    fakeBlockJson(
      id: 'p1',
      type: 'photo',
      payload: {'title': 'Memories', 'paths': memories},
    ),
  ],
);

FakePlanningGateway _gateway({
  String title = 'Beach day',
  String seedKey = 'date_nights',
  String? purpose,
  bool isTemplate = false,
  String? day = '2099-12-18',
  List<String> memories = const [],
}) {
  Map<String, dynamic> d() => _detail(
    title: title,
    seedKey: seedKey,
    purpose: purpose,
    isTemplate: isTemplate,
    day: day,
    memories: memories,
  );
  return FakePlanningGateway({
    'get_planning_entry': (_) => d(),
    'update_planning_entry':
        (p) => {
          'entry': {...d()['entry'] as Map, 'title': p['p_title']},
        },
  });
}

Future<void> _open(WidgetTester t, FakePlanningGateway g) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(planningTestApp(g, _screen));
  await t.pumpAndSettle();
}

Finder get _hero => find.byType(DateNightHero);
final _icons = find.byKey(const ValueKey('date-hero-icons'));
final _title = find.byKey(const ValueKey('date-hero-title'));
final _blossoms = find.byKey(const ValueKey('date-hero-blossoms'));

/// The name's pull scale (1 at rest).
double _titleScale(WidgetTester t) =>
    t
        .widget<Transform>(
          find.descendant(of: _title, matching: find.byType(Transform)),
        )
        .transform
        .getMaxScaleOnAxis();

void main() {
  test('the look: the idea\'s icon and colour; their own date, a night out in rose', () {
    expect(planningDateLook('Beach day').icon, planningIdeaIcon('Beach day'));
    expect(planningDateLook('Beach day').color, planningIdeaColor('Beach day'));
    expect(planningDateLook('Our surprise').icon, Icons.nightlife_rounded);
    expect(planningDateLook('Our surprise').color, 'rose');
  });

  test('the memory photo: only once the date is over, the first in Memories', () {
    final today = DateTime(2026, 12, 8);
    PlanningEntryDetail d(String day, List<String> paths) =>
        PlanningEntryDetail.fromJson(_detail(day: day, memories: paths));
    expect(planningDateMemoryPhoto(d('2026-12-07', ['a.jpg', 'b.jpg']), today: today), 'a.jpg');
    expect(planningDateMemoryPhoto(d('2026-12-07', ['v.mp4']), today: today), 'v.jpg',
        reason: "a video's poster");
    expect(planningDateMemoryPhoto(d('2026-12-08', ['a.jpg']), today: today), isNull,
        reason: 'not on the day itself');
    expect(planningDateMemoryPhoto(d('2026-12-07', []), today: today), isNull);
  });

  testWidgets('a date opens on its hero: the icon, the name, the pills centred', (t) async {
    await _open(t, _gateway());
    expect(_hero, findsOneWidget);
    expect(_icons, findsOneWidget, reason: "the idea's icon, drifting faintly");
    expect(find.byKey(const ValueKey('date-hero-circle')), findsNothing, reason: 'no circle');
    expect(find.byKey(const ValueKey('date-hero-glow')), findsNothing, reason: 'no glow');
    expect(find.text('Date nights'), findsNothing, reason: 'no category name by back');
    expect(find.text('Beach day'), findsOneWidget, reason: 'the name once, on the hero');
    final mid = t.view.physicalSize.width / t.view.devicePixelRatio / 2;
    expect(t.getCenter(_title).dx, moreOrLessEquals(mid, epsilon: 1));
    final pill = find.byKey(const ValueKey('pill-in-date'));
    expect(t.getCenter(pill).dx, moreOrLessEquals(mid, epsilon: 1), reason: 'the only pill, centred');
    expect(t.getTopLeft(pill).dy, greaterThan(t.getBottomLeft(_title).dy));
  });

  testWidgets('the page runs up behind a clear bar: the banner from the top, the name just under the bar', (t) async {
    await _open(t, _gateway());
    final scaffold = t.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.extendBodyBehindAppBar, isTrue, reason: 'the icons drift behind the bar');
    final bar = t.getRect(find.byType(AppBar).first);
    expect(t.getRect(_icons).top, lessThanOrEqualTo(bar.top), reason: 'the banner starts at the top');
    expect(t.getTopLeft(_title).dy, greaterThan(bar.bottom), reason: 'the name starts under the bar');
  });

  testWidgets('the bar stays clear as the page scrolls under it', (t) async {
    await _open(t, _gateway());
    final list = find.byType(Scrollable).first;
    await t.drag(list, const Offset(0, -400));
    await t.pumpAndSettle();
    expect(t.widget<AppBar>(find.byType(AppBar).first).backgroundColor, Colors.transparent);
  });

  testWidgets('pulling down at the top: the name grows with the pull, '
      'blossoms fall, and it settles back on letting go', (t) async {
    await _open(t, _gateway());
    expect(_titleScale(t), 1);
    final g = await t.startGesture(t.getCenter(find.text('Beach day')) + const Offset(0, 200));
    await g.moveBy(const Offset(0, kTouchSlop + 1));
    await g.moveBy(const Offset(0, 40));
    await t.pump();
    final some = _titleScale(t);
    expect(some, greaterThan(1));
    await g.moveBy(const Offset(0, 80));
    await t.pump();
    expect(_titleScale(t), greaterThan(some));
    expect(_blossoms, findsOneWidget, reason: 'a pull at the top sets them off');
    await g.up();
    await t.pumpAndSettle();
    expect(_titleScale(t), 1);
    expect(_blossoms, findsNothing);
  });

  testWidgets('the icons drift once, then everything rests', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pump();
    await t.pump(const Duration(milliseconds: 900));
    expect(_icons, findsOneWidget);
    expect(t.binding.hasScheduledFrame, isTrue, reason: 'drifting');
    await t.pumpAndSettle();
    expect(_icons, findsOneWidget);
    expect(_blossoms, findsNothing);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('after the date: still the banner, no photo (the circle and '
      'its Memories photo are gone)', (t) async {
    await _open(t, _gateway(day: '2020-01-04', memories: ['m/1.jpg']));
    expect(_icons, findsOneWidget);
    expect(find.byKey(const ValueKey('date-hero-photo')), findsNothing);
    expect(find.descendant(of: _hero, matching: find.byType(Image)), findsNothing);
  });

  testWidgets('tapping the name renames the date', (t) async {
    final g = _gateway();
    await _open(t, g);
    await t.tap(find.byKey(const ValueKey('date-hero-title')));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, 'Beach day in Kokrobite');
    await t.pump();
    await t.tap(find.text('Save').last);
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(g.callsTo('update_planning_entry').single['p_title'], 'Beach day in Kokrobite');
  });

  testWidgets('the ideas list, the template and other categories: no hero', (t) async {
    await _open(t, _gateway(purpose: 'date_ideas', title: 'Date ideas'));
    expect(_hero, findsNothing);
    await _open(t, _gateway(isTemplate: true, title: 'Date night'));
    expect(_hero, findsNothing);
    await _open(t, _gateway(seedKey: 'groceries', title: 'Saturday shop'));
    expect(_hero, findsNothing);
  });

  testWidgets('on the day itself: more hearts, still resting after', (t) async {
    await _open(t, _gateway(day: _ymd(DateTime.now())));
    expect(_hero, findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('reduce motion: still, no blossoms', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    expect(_icons, findsOneWidget);
    final g = await t.startGesture(t.getCenter(find.text('Beach day')) + const Offset(0, 200));
    await g.moveBy(const Offset(0, kTouchSlop + 1));
    await g.moveBy(const Offset(0, 120));
    await t.pump();
    expect(_blossoms, findsNothing);
    await g.up();
    await t.pumpAndSettle();
  });

  testWidgets('large text: nothing spills', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, _gateway(title: 'Our long anniversary surprise by the sea at sunset'));
    expect(t.takeException(), isNull);
    expect(_hero, findsOneWidget);
  });
}
