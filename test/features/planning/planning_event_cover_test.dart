// An Events plan's cover (owner 2026-12-08: the Date nights cover moved to
// Events): painted in the kind's colour, its icon floating in a frosted
// circle, the event's name under it (tap to rename) and its kind (tap to
// change); the pills on the sheet below. Date nights back to the plain
// header.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/features/planning/domain/planning_event_type.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_event_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway({
  String title = "Ama's 30th",
  String seedKey = 'events',
  String? eventType = 'birthday',
  bool isTemplate = false,
}) {
  Map<String, dynamic> detail({String? type}) => fakeEntryDetailJson(
    title: title,
    seedKey: seedKey,
    isTemplate: isTemplate,
    categoryName: seedKey == 'events' ? 'Events' : 'Date nights',
    eventType: type,
    blocks: [
      fakeBlockJson(
        id: 'd1',
        type: 'date',
        payload: {'title': 'The day'},
        dateStart: '2099-12-18',
      ),
    ],
  );
  return FakePlanningGateway({
    'get_planning_entry': (_) => detail(type: eventType),
    'update_planning_entry':
        (p) => {
          'entry': {
            ...detail(type: eventType)['entry'] as Map,
            'title': p['p_title'],
          },
        },
    'set_planning_event_type': (p) => detail(type: p['p_type'] as String),
  });
}

late FakeHaptics _haptics;

Future<void> _open(WidgetTester t, FakePlanningGateway g) async {
  _haptics = FakeHaptics();
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    planningTestApp(
      g,
      _screen,
      overrides: [hapticsProvider.overrideWithValue(_haptics)],
    ),
  );
  await t.pumpAndSettle();
}

Finder get _cover => find.byType(PlanningEventCover);

void main() {
  test('each kind has its own look; no kind yet celebrates in violet', () {
    expect(planningEventLook('wedding').color, 'violet');
    expect(planningEventLook('birthday').icon, Icons.cake_rounded);
    expect(planningEventLook('birthday').color, 'amber');
    expect(planningEventLook('anniversary').color, 'rose');
    expect(planningEventLook(null).icon, Icons.celebration_rounded);
    expect(planningEventLook('not-a-kind').color, 'violet');
    expect(
      PlanningEventType.values.map((t) => t.key),
      [
        'wedding',
        'birthday',
        'anniversary',
        'engagement',
        'baby_shower',
        'graduation',
        'party',
        'other',
      ],
      reason: 'the server\'s planning_v2_event_types()',
    );
    expect(PlanningEventType.wedding.whenPrompt(_en), "When's the wedding?");
    expect(PlanningEventType.other.whenPrompt(_en), "When's the day?");
  });

  testWidgets('an event opens on its cover: the icon, the name, its kind', (
    t,
  ) async {
    await _open(t, _gateway());
    expect(_cover, findsOneWidget);
    expect(
      find.byKey(const ValueKey('event-cover-icon')),
      findsNothing,
      reason: 'no centre icon (owner 2026-12-08)',
    );
    expect(find.text('Events'), findsNothing, reason: 'no category name by back');
    // The name is shown at full size, not shrunk to fit.
    final title = find.byKey(const ValueKey('event-cover-title'));
    expect(t.getRect(title).height, greaterThan(30));
    expect(
      find.descendant(of: _cover, matching: find.text("Ama's 30th")),
      findsOneWidget,
    );
    expect(find.text("Ama's 30th"), findsOneWidget, reason: 'not again below');
    expect(find.text('Birthday'), findsOneWidget);
    final sheet = find.byKey(const ValueKey('event-cover-sheet'));
    expect(
      find.descendant(of: sheet, matching: find.byIcon(Icons.event_rounded)),
      findsOneWidget,
    );
    expect(
      t.getCenter(find.byKey(const ValueKey('event-cover-title'))).dx,
      moreOrLessEquals(
        t.view.physicalSize.width / t.view.devicePixelRatio / 2,
        epsilon: 1,
      ),
    );
  });

  testWidgets('a short name at normal size: full size, not scaled down', (
    t,
  ) async {
    await _open(t, _gateway(title: 'Party'));
    final title = find.byKey(const ValueKey('event-cover-title'));
    expect(
      t.getRect(title).height,
      moreOrLessEquals(t.getSize(title).height, epsilon: 0.5),
    );
    // Above the middle of the space under the clock.
    final sheetTop =
        t.getTopLeft(find.byKey(const ValueKey('event-cover-sheet'))).dy;
    expect(t.getCenter(title).dy, lessThan(sheetTop / 2 + 30));
    // The kind keeps clear of the sheet's white edge.
    expect(
      sheetTop - t.getBottomLeft(find.byKey(const ValueKey('event-cover-kind'))).dy,
      greaterThanOrEqualTo(24),
    );
  });

  testWidgets('no kind yet: the cover asks for one', (t) async {
    await _open(t, _gateway(eventType: null));
    expect(find.text('What kind of event?'), findsOneWidget);
  });

  testWidgets('tapping the kind changes it', (t) async {
    final g = _gateway();
    await _open(t, g);
    await t.tap(find.byKey(const ValueKey('event-cover-kind')));
    await t.pumpAndSettle();
    // A short sheet.
    expect(
      t.getRect(find.text('What kind of event?')).top,
      greaterThan(844 - 360),
    );
    final chosen = t.widget<Material>(
      find.byKey(const ValueKey('event-type-birthday')),
    );
    // No outline; the chosen one washed in its colour, the rest plain.
    expect((chosen.shape! as RoundedRectangleBorder).side, BorderSide.none);
    final plain = t.widget<Material>(
      find.byKey(const ValueKey('event-type-wedding')),
    );
    expect(chosen.color, isNot(plain.color));
    await t.tap(find.byKey(const ValueKey('event-type-anniversary')));
    await t.pumpAndSettle();
    expect(_haptics.selectionCount, 1, reason: 'a click as it is chosen');
    expect(g.callsTo('set_planning_event_type').single, {
      'p_id': 'e1',
      'p_type': 'anniversary',
    });
    expect(find.text('Anniversary'), findsOneWidget);
  });

  testWidgets('the same kind again: no call', (t) async {
    final g = _gateway();
    await _open(t, g);
    await t.tap(find.byKey(const ValueKey('event-cover-kind')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('event-type-birthday')));
    await t.pumpAndSettle();
    expect(g.callsTo('set_planning_event_type'), isEmpty);
  });

  testWidgets('tapping the name renames the event', (t) async {
    final g = _gateway();
    await _open(t, g);
    await t.tap(find.byKey(const ValueKey('event-cover-title')));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, "Ama's 30th at the beach");
    await t.pump();
    await t.tap(find.text('Save').last);
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(
      g.callsTo('update_planning_entry').single['p_title'],
      "Ama's 30th at the beach",
    );
  });

  testWidgets('Date nights and the Events template: no cover', (t) async {
    await _open(t, _gateway(seedKey: 'date_nights', title: 'Beach day', eventType: null));
    expect(_cover, findsNothing);
    await _open(t, _gateway(isTemplate: true, title: 'Event'));
    expect(_cover, findsNothing);
  });

  testWidgets('the float plays twice, then rests (no endless work)', (t) async {
    await _open(t, _gateway());
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a long name and large text: scaled to fit, never spilling', (
    t,
  ) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(
      t,
      _gateway(title: 'Our long anniversary surprise by the sea at sunset'),
    );
    expect(t.takeException(), isNull);
    expect(_cover, findsOneWidget);
  });

  testWidgets('a long name: one line, ending in an ellipsis', (t) async {
    await _open(
      t,
      _gateway(title: 'Our long anniversary surprise by the sea at sunset'),
    );
    final text = t.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('event-cover-title')),
        matching: find.byType(Text),
      ),
    );
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    final title = find.byKey(const ValueKey('event-cover-title'));
    expect(
      t.getRect(title).height,
      moreOrLessEquals(t.getSize(title).height, epsilon: 0.5),
      reason: 'one line fits at full size',
    );
  });

  testWidgets('reduce motion: the cover stands still', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(t, _gateway());
    expect(_cover, findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
