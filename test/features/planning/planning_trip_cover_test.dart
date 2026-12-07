// A Trips plan's cover (owner 2026-12-07): once the Cover has a photo, the
// plan opens on it edge to edge, with the title and pills on a curved sheet
// below. Trips only; other plans, templates and empty Covers are unchanged.
import 'package:attune/core/widgets/media/stacked_media_cards.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/trip_cover_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _p = 'r1/e1';

FakePlanningGateway _gateway(
  List<String> paths, {
  String seedKey = 'trips',
  bool isTemplate = false,
  List<Map<String, dynamic>> more = const [],
  bool hasCover = true,
}) => FakePlanningGateway({
  'add_planning_block':
      (p) => fakeBlockJson(
        id: p['p_id'] as String,
        type: p['p_block_type'] as String,
        payload: Map<String, dynamic>.from(p['p_payload'] as Map),
      ),
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        title: 'Dubai',
        seedKey: seedKey,
        categoryName: seedKey == 'trips' ? 'Trips' : 'Groceries',
        isTemplate: isTemplate,
        blocks: [
          if (hasCover)
            fakeBlockJson(
              id: 'ph',
              type: 'photo',
              payload: {'title': 'Cover', 'paths': paths},
            ),
          ...more,
        ],
      ),
});

Future<void> _open(WidgetTester t, FakePlanningGateway g) async {
  await t.pumpWidget(
    planningTestApp(g, _screen, media: FakePlanningMediaGateway()),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a trip with a cover photo opens on it, title on the sheet', (
    t,
  ) async {
    await _open(t, _gateway(['$_p/1.jpg']));
    expect(find.byKey(const ValueKey('trip-cover-pages')), findsOneWidget);
    final sheet = find.byKey(const ValueKey('trip-cover-sheet'));
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('Dubai')),
      findsOneWidget,
      reason: 'the title sits on the curved sheet',
    );
    expect(
      find.byType(StackedMediaCards),
      findsNothing,
      reason: 'the Cover block is not shown twice',
    );
    expect(
      find.byKey(const ValueKey('trip-cover-counter')),
      findsNothing,
      reason: 'one photo: no counter',
    );
    final scaffold = t.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.extendBodyBehindAppBar, isTrue);
  });

  testWidgets('the cover runs the full screen width', (t) async {
    await _open(t, _gateway(['$_p/1.jpg']));
    final pages = t.getRect(find.byKey(const ValueKey('trip-cover-pages')));
    final screen = t.view.physicalSize / t.view.devicePixelRatio;
    expect(pages.left, 0);
    expect(pages.width, screen.width);
    expect(pages.top, 0, reason: 'under the app bar, from the very top');
  });

  testWidgets('several photos swipe, with a counter', (t) async {
    await _open(t, _gateway(['$_p/1.jpg', '$_p/2.jpg', '$_p/3.jpg']));
    expect(find.text('1 / 3'), findsOneWidget);
    await t.drag(
      find.byKey(const ValueKey('trip-cover-pages')),
      const Offset(-500, 0),
    );
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('the camera adds from the phone or a link, or removes one', (
    t,
  ) async {
    await _open(t, _gateway(['$_p/1.jpg']));
    await t.tap(find.byTooltip('Edit cover'));
    await t.pumpAndSettle();
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Add from a link'), findsOneWidget);
    expect(find.text('Remove this photo'), findsOneWidget);
  });

  testWidgets('a full cover offers only removing', (t) async {
    await _open(t, _gateway([for (var i = 0; i < 10; i++) '$_p/$i.jpg']));
    await t.tap(find.byTooltip('Edit cover'));
    await t.pumpAndSettle();
    expect(find.text('Add photos'), findsNothing);
    expect(find.text('Add from a link'), findsNothing);
    expect(find.text('Remove this photo'), findsOneWidget);
  });

  group('unchanged', () {
    for (final (name, gateway) in [
      ('another category', () => _gateway(['$_p/1.jpg'], seedKey: 'groceries')),
    ]) {
      testWidgets(name, (t) async {
        await _open(t, gateway());
        expect(find.byKey(const ValueKey('trip-cover-pages')), findsNothing);
        expect(find.byKey(const ValueKey('trip-cover-sheet')), findsNothing);
        final scaffold = t.widget<Scaffold>(find.byType(Scaffold).first);
        expect(scaffold.extendBodyBehindAppBar, isFalse);
      });
    }
  });

  group('phase 2', () {
    Map<String, dynamic> place(String id, String title, String? name) =>
        fakeBlockJson(
          id: id,
          type: 'place',
          payload: {
            'title': title,
            if (name != null) ...{'name': name, 'lat': 25.2, 'lng': 55.27},
          },
        );

    testWidgets('a set Destination shows See on map, which opens Maps', (
      t,
    ) async {
      final opened = <PlanningPlace>[];
      final was = tripCoverOpenMaps;
      tripCoverOpenMaps = (p) async => opened.add(p);
      addTearDown(() => tripCoverOpenMaps = was);
      await _open(
        t,
        _gateway(
          ['$_p/1.jpg'],
          more: [
            place('pl0', 'Hotel', 'Atlantis'),
            place('pl1', 'Destination', 'Dubai'),
          ],
        ),
      );
      await t.tap(find.text('See on map'));
      expect(opened.single.name, 'Dubai', reason: 'the Destination first');
    });

    testWidgets('no place chosen yet: no See on map', (t) async {
      await _open(
        t,
        _gateway(['$_p/1.jpg'], more: [place('pl1', 'Destination', null)]),
      );
      expect(find.text('See on map'), findsNothing);
      expect(find.byTooltip('Edit cover'), findsOneWidget);
    });

    testWidgets('the bar turns solid once the sheet scrolls up to it', (
      t,
    ) async {
      await _open(
        t,
        _gateway(
          ['$_p/1.jpg'],
          more: [
            for (var i = 0; i < 8; i++)
              fakeBlockJson(
                id: 't$i',
                type: 'text',
                payload: {'text': 'Line $i'},
              ),
          ],
        ),
      );
      Color bar() =>
          t.widget<CircleAppBar>(find.byType(CircleAppBar)).backgroundColor;
      expect(bar(), Colors.transparent);
      await t.drag(
        find.byKey(const ValueKey('trip-cover-sheet')),
        const Offset(0, -500),
      );
      await t.pumpAndSettle();
      expect(bar(), isNot(Colors.transparent));
      await t.drag(find.byType(Scrollable).first, const Offset(0, 800));
      await t.pumpAndSettle();
      expect(bar(), Colors.transparent, reason: 'back over the photo');
    });

    testWidgets(
      'pulled down, the photo stretches to fill the top',
      (t) async {
        await _open(t, _gateway(['$_p/1.jpg']));
        final pages = find.byKey(const ValueKey('trip-cover-pages'));
        final before = t.getRect(pages).height;
        final g = await t.startGesture(t.getCenter(pages));
        await g.moveBy(const Offset(0, 40));
        await g.moveBy(const Offset(0, 80));
        await t.pump();
        expect(t.getRect(pages).top, 0, reason: 'no gap above it');
        expect(t.getRect(pages).height, greaterThan(before));
        await g.up();
        await t.pumpAndSettle();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });

  testWidgets('a trip with no photo yet: a grey blank and the camera', (
    t,
  ) async {
    await _open(t, _gateway([]));
    expect(find.byKey(const ValueKey('trip-cover-blank')), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-cover-pages')), findsNothing);
    expect(find.byKey(const ValueKey('trip-cover-counter')), findsNothing);
    final sheet = find.byKey(const ValueKey('trip-cover-sheet'));
    expect(
      find.descendant(of: sheet, matching: find.text('Dubai')),
      findsOneWidget,
    );
    expect(find.text('Add photos'), findsNothing, reason: 'not in the body');
    await t.tap(find.byTooltip('Edit cover'));
    await t.pumpAndSettle();
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Add from a link'), findsOneWidget);
    expect(find.text('Remove this photo'), findsNothing);
  });

  testWidgets('the sheet is on the app\'s neutral', (t) async {
    await _open(t, _gateway(['$_p/1.jpg']));
    final box = t.widget<DecoratedBox>(
      find.byKey(const ValueKey('trip-cover-sheet')),
    );
    final ctx = t.element(find.byKey(const ValueKey('trip-cover-sheet')));
    expect(
      (box.decoration as BoxDecoration).color,
      Theme.of(ctx).colorScheme.neutral,
    );
  });

  testWidgets('a template looks like a trip, with no camera', (t) async {
    await _open(t, _gateway(['$_p/1.jpg'], isTemplate: true));
    expect(find.byKey(const ValueKey('trip-cover-pages')), findsOneWidget);
    expect(find.byKey(const ValueKey('trip-cover-sheet')), findsOneWidget);
    expect(find.byTooltip('Edit cover'), findsNothing);
  });

  testWidgets('a template with no photo: the grey blank, no camera', (t) async {
    await _open(t, _gateway([], isTemplate: true));
    expect(find.byKey(const ValueKey('trip-cover-blank')), findsOneWidget);
    expect(find.byTooltip('Edit cover'), findsNothing);
  });

  testWidgets('Cover removed: the blank stays, and the camera brings a Cover '
      'back to add to', (t) async {
    final g = _gateway([], hasCover: false);
    final media =
        FakePlanningMediaGateway()
          ..onPhotoLink =
              (id, _) => fakeBlockJson(
                id: id,
                type: 'photo',
                payload: {
                  'title': 'Cover',
                  'paths': ['$_p/link-1.jpg'],
                },
                version: 2,
              );
    await t.pumpWidget(planningTestApp(g, _screen, media: media));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('trip-cover-blank')), findsOneWidget);
    await t.tap(find.byTooltip('Edit cover'));
    await t.pumpAndSettle();
    expect(find.text('Remove this photo'), findsNothing);
    await t.tap(find.text('Add from a link'));
    await t.pumpAndSettle();
    final added = g.callsTo('add_planning_block').single;
    expect(added['p_block_type'], 'photo');
    expect((added['p_payload'] as Map)['title'], 'Cover');
    await t.enterText(find.byType(TextField).last, 'https://a.example/x.jpg');
    await t.pumpAndSettle();
    await t.tap(find.text('Save').last);
    await t.pumpAndSettle();
    expect(media.photoLinks.single.$1, added['p_id']);
    expect(find.byKey(const ValueKey('trip-cover-pages')), findsOneWidget);
  });
}
