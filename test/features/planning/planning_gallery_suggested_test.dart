// Planning personalised starters (plan 2026-12-03, Phase 2): "New category"
// lists the couple's own gallery (list_planning_gallery(p_relationship_id)).
// The server leaves out ideas the couple already has and puts fitting ones
// first with suggested: true; the client renders exactly that, in order,
// under "Suggested for you" and "More ideas".
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> _idea(String key, String name, {bool? suggested}) => {
  'key': key,
  'name': name,
  'icon': 'ring',
  'color': 'violet',
  'description': '$name ideas',
  'block_types': ['checklist'],
  if (suggested != null) 'suggested': suggested,
};

FakePlanningGateway _gateway(List<Map<String, dynamic>> Function() gallery) =>
    FakePlanningGateway({
      'get_planning_home':
          (_) => {
            'categories': [
              fakeCategoryJson(
                id: 'c1',
                seedKey: 'goals',
                name: 'Goals',
                icon: 'flag',
              ),
            ],
          },
      'list_planning_gallery': (_) => gallery(),
    });

Future<void> _openChooser(WidgetTester tester, FakePlanningGateway g) async {
  await tester.pumpWidget(
    planningTestApp(g, const PlanningHomeScreen(relationshipId: 'r1')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('New category'));
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  group('repository', () {
    test(
      'listGallery asks for the couple\'s gallery and reads suggested',
      () async {
        final g = FakePlanningGateway({
          'list_planning_gallery':
              (_) => [
                _idea('wedding', 'Wedding', suggested: true),
                _idea('moving_house', 'Moving house', suggested: false),
                _idea('baby', 'Baby'), // an older server: no suggested field
              ],
        });
        final ideas = await PlanningRepository(g).listGallery('r1');
        expect(g.callsTo('list_planning_gallery').single, {
          'p_relationship_id': 'r1',
        });
        expect(
          [for (final i in ideas) (i.key, i.suggested)],
          [('wedding', true), ('moving_house', false), ('baby', false)],
        );
      },
    );

    test('PlanningGalleryTemplate.suggested defaults to false', () {
      expect(
        PlanningGalleryTemplate.fromJson(_idea('baby', 'Baby')).suggested,
        isFalse,
      );
      expect(
        PlanningGalleryTemplate.fromJson(
          _idea('baby', 'Baby', suggested: true),
        ).suggested,
        isTrue,
      );
    });
  });

  test('To-dos and Family icons are mapped and offered in the picker', () {
    expect(planningIcon('check'), Icons.checklist_rounded);
    expect(planningIcon('family'), Icons.family_restroom_rounded);
    expect(planningIconKeys, containsAll(['check', 'family']));
  });

  testWidgets(
    'suggested ideas come first under Suggested for you, the rest under More ideas',
    (tester) async {
      final g = _gateway(
        () => [
          _idea('wedding', 'Wedding', suggested: true),
          _idea('baby', 'Baby', suggested: true),
          _idea('moving_house', 'Moving house', suggested: false),
          _idea('next_visit', 'Next visit', suggested: false),
        ],
      );
      await _openChooser(tester, g);
      expect(g.callsTo('list_planning_gallery').single, {
        'p_relationship_id': 'r1',
      });
      expect(find.text('Start from an idea'), findsNothing);
      final order = [
        'Suggested for you',
        'Wedding',
        'Baby',
        'More ideas',
        'Moving house',
        'Next visit',
      ];
      for (var i = 1; i < order.length; i++) {
        expect(
          _y(tester, order[i - 1]),
          lessThan(_y(tester, order[i])),
          reason: '${order[i - 1]} before ${order[i]}',
        );
      }
      for (final idea in ['Wedding', 'Baby', 'Moving house', 'Next visit']) {
        expect(
          find.ancestor(
            of: find.text(idea),
            matching: find.byType(InfoRowWidget),
          ),
          findsOneWidget,
          reason: idea,
        );
      }
      // Headings are announced as headings.
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('Suggested for you')),
        matchesSemantics(label: 'Suggested for you', isHeader: true),
      );
      semantics.dispose();
    },
  );

  testWidgets(
    'with no suggested ideas the chooser looks as before: one Start from an idea list',
    (tester) async {
      final g = _gateway(
        () => [
          _idea('moving_house', 'Moving house', suggested: false),
          _idea('baby', 'Baby'),
        ],
      );
      await _openChooser(tester, g);
      expect(find.text('Start from an idea'), findsOneWidget);
      expect(find.text('Suggested for you'), findsNothing);
      expect(find.text('More ideas'), findsNothing);
      expect(
        _y(tester, 'Start from an idea'),
        lessThan(_y(tester, 'Moving house')),
      );
      expect(_y(tester, 'Moving house'), lessThan(_y(tester, 'Baby')));
    },
  );

  testWidgets('when every idea is suggested, More ideas is not shown', (
    tester,
  ) async {
    final g = _gateway(() => [_idea('wedding', 'Wedding', suggested: true)]);
    await _openChooser(tester, g);
    expect(find.text('Suggested for you'), findsOneWidget);
    expect(find.text('More ideas'), findsNothing);
    expect(find.text('Start from an idea'), findsNothing);
  });

  testWidgets(
    'when the couple has every idea, no idea heading is left hanging',
    (tester) async {
      final g = _gateway(() => []);
      await _openChooser(tester, g);
      expect(find.text('Blank category'), findsOneWidget);
      for (final heading in [
        'Start from an idea',
        'Suggested for you',
        'More ideas',
      ]) {
        expect(find.text(heading), findsNothing, reason: heading);
      }
    },
  );

  testWidgets(
    'renders exactly what the server returns: no idea added, dropped or re-sorted',
    (tester) async {
      // The server hid Wedding (the couple has it); the client never adds it
      // back, and keeps the server's order inside each group.
      final g = _gateway(
        () => [
          _idea('next_visit', 'Next visit', suggested: true),
          _idea('baby', 'Baby', suggested: false),
          _idea('moving_house', 'Moving house', suggested: false),
        ],
      );
      await _openChooser(tester, g);
      expect(find.text('Wedding'), findsNothing);
      final ideas =
          tester
              .widgetList<InfoRowWidget>(
                find.descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(InfoRowWidget),
                ),
              )
              .map((w) => w.title)
              .where((t) => t != 'Blank category')
              .toList();
      expect(ideas, ['Next visit', 'Baby', 'Moving house']);
    },
  );

  testWidgets(
    'after a category is made from an idea, the next chooser asks the server again',
    (tester) async {
      var gallery = [
        _idea('wedding', 'Wedding', suggested: true),
        _idea('moving_house', 'Moving house', suggested: false),
      ];
      final g = _gateway(() => gallery);
      g.handlers['create_planning_category_from_gallery'] = (p) {
        gallery = [_idea('moving_house', 'Moving house', suggested: false)];
        return fakeCategoryJson(id: p['p_id'] as String, name: 'Wedding');
      };
      await _openChooser(tester, g);
      await tester.tap(find.text('Wedding'));
      await tester.pumpAndSettle();
      expect(
        g
            .callsTo('create_planning_category_from_gallery')
            .single['p_gallery_key'],
        'wedding',
      );
      await tester.tap(find.text('New category'));
      await tester.pumpAndSettle();
      expect(g.callsTo('list_planning_gallery'), hasLength(2));
      expect(find.text('Wedding'), findsNothing);
      expect(find.text('Start from an idea'), findsOneWidget);
      expect(find.text('Moving house'), findsOneWidget);
    },
  );

  testWidgets(
    'at 200% text the chooser lays out without overflow and every heading is reachable',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final g = _gateway(
        () => [
          _idea('wedding', 'Wedding', suggested: true),
          _idea('baby', 'Baby', suggested: true),
          _idea('moving_house', 'Moving house', suggested: false),
          _idea('next_visit', 'Next visit', suggested: false),
        ],
      );
      await _openChooser(tester, g);
      expect(tester.takeException(), isNull);
      expect(find.text('Suggested for you'), findsOneWidget);
      final sheet =
          find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Scrollable),
              )
              .first;
      for (final text in ['More ideas', 'Next visit']) {
        await tester.scrollUntilVisible(
          find.text(text),
          100,
          scrollable: sheet,
        );
        await tester.pumpAndSettle();
        expect(find.text(text).hitTestable(), findsOneWidget, reason: text);
      }
      expect(tester.takeException(), isNull);
    },
  );

  // Owner 2026-12-04: the app's skeleton while ideas load; Blank category in
  // its own card; each group of ideas in one card, a divider between rows
  // but none under the last.
  group('the chooser\'s cards', () {
    CardInkWell cardOf(WidgetTester tester, String text) =>
        tester.widget<CardInkWell>(
          find.ancestor(of: find.text(text), matching: find.byType(CardInkWell)),
        );

    InfoRowWidget rowOf(WidgetTester tester, String text) =>
        tester.widget<InfoRowWidget>(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(InfoRowWidget),
          ),
        );

    testWidgets('while ideas load: the app\'s skeleton card, no bar', (
      tester,
    ) async {
      final pending = Completer<List<Map<String, dynamic>>>();
      final g = FakePlanningGateway({
        'get_planning_home':
            (_) => {
              'categories': [
                fakeCategoryJson(id: 'c1', seedKey: 'goals', name: 'Goals'),
              ],
            },
        'list_planning_gallery': (_) => pending.future,
      });
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        planningTestApp(g, const PlanningHomeScreen(relationshipId: 'r1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('New category'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PlanningRowsCardSkeleton), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.bySemanticsLabel('Loading ideas'), findsOneWidget);
      pending.complete([_idea('baby', 'Baby')]);
      await tester.pumpAndSettle();
      expect(find.byType(PlanningRowsCardSkeleton), findsNothing);
      expect(find.text('Baby'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Blank category is a plain row, outside any card', (
      tester,
    ) async {
      await _openChooser(
        tester,
        _gateway(() => [_idea('baby', 'Baby'), _idea('wedding', 'Wedding')]),
      );
      expect(
        find.ancestor(
          of: find.text('Blank category'),
          matching: find.byType(CardInkWell),
        ),
        findsNothing,
      );
      expect(rowOf(tester, 'Blank category').showDivider, isFalse);
    });

    testWidgets('the ideas card has room above and below its rows', (
      tester,
    ) async {
      await _openChooser(tester, _gateway(() => [_idea('baby', 'Baby')]));
      expect(
        cardOf(tester, 'Baby').padding,
        const EdgeInsets.symmetric(vertical: Spacing.md),
      );
    });

    testWidgets('the ideas share one card, divided except the last', (
      tester,
    ) async {
      await _openChooser(
        tester,
        _gateway(
          () => [
            _idea('baby', 'Baby'),
            _idea('wedding', 'Wedding'),
            _idea('moving_house', 'Moving house'),
          ],
        ),
      );
      final card = cardOf(tester, 'Baby');
      expect(identical(cardOf(tester, 'Wedding'), card), isTrue);
      expect(identical(cardOf(tester, 'Moving house'), card), isTrue);
      expect(rowOf(tester, 'Baby').showDivider, isTrue);
      expect(rowOf(tester, 'Wedding').showDivider, isTrue);
      expect(rowOf(tester, 'Moving house').showDivider, isFalse);
    });

    testWidgets('suggested and more ideas: a card each, each ending clean', (
      tester,
    ) async {
      await _openChooser(
        tester,
        _gateway(
          () => [
            _idea('wedding', 'Wedding', suggested: true),
            _idea('baby', 'Baby', suggested: true),
            _idea('moving_house', 'Moving house', suggested: false),
          ],
        ),
      );
      expect(
        identical(cardOf(tester, 'Wedding'), cardOf(tester, 'Baby')),
        isTrue,
      );
      expect(
        identical(cardOf(tester, 'Baby'), cardOf(tester, 'Moving house')),
        isFalse,
      );
      expect(rowOf(tester, 'Wedding').showDivider, isTrue);
      expect(rowOf(tester, 'Baby').showDivider, isFalse);
      expect(rowOf(tester, 'Moving house').showDivider, isFalse);
    });
  });
}
