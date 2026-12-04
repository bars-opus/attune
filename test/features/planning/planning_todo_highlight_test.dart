import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

/// A plan with 12 text blocks, then a checklist whose 5th item is 'i5'.
FakePlanningGateway _gateway() => FakePlanningGateway({
  'mark_planning_category_seen': (_) => {'seen_at': '2026-12-03T09:00:00Z'},
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        blocks: [
          for (var k = 0; k < 12; k++)
            fakeBlockJson(
              id: 'text$k',
              type: 'text',
              sortKey: 'a${k.toString().padLeft(2, '0')}',
              plainText: 'Paragraph $k',
              payload: {
                'delta': [
                  {
                    'insert':
                        'Paragraph $k\nA second line so the page is long.\nAnd a third.\n',
                  },
                ],
              },
            ),
          fakeBlockJson(
            id: 'list',
            sortKey: 'z',
            payload: {'title': 'To book'},
            items: [
              for (var k = 1; k <= 8; k++)
                fakeItemJson(id: 'i$k', text: 'Item $k', sortKey: 'k$k'),
            ],
          ),
        ],
      ),
});

Widget _app({String? highlight, bool reduceMotion = false}) {
  final app = planningTestApp(
    _gateway(),
    PlanningEntryScreen(
      relationshipId: 'r1',
      entryId: 'e1',
      highlightItemId: highlight,
    ),
  );
  return MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 700),
      disableAnimations: reduceMotion,
    ),
    child: app,
  );
}

/// True when [f]'s widget lies inside the page's visible area.
bool _inView(WidgetTester t, Finder f) {
  final rect = t.getRect(f);
  final page = t.getRect(find.byType(Scaffold).first);
  return rect.top >= page.top && rect.bottom <= page.bottom;
}

void main() {
  testWidgets('opening at an item scrolls it into view', (t) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(highlight: 'i5'));
    await t.pumpAndSettle();
    expect(find.text('Item 5'), findsOneWidget);
    expect(_inView(t, find.text('Item 5')), isTrue);
    final hero = find.text('Saturday shop');
    expect(
      hero.evaluate().isEmpty || !_inView(t, hero.first),
      isTrue,
      reason: 'the page moved down to the item',
    );
    // The tint fades after a moment.
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
  });

  testWidgets('reduce motion: no scroll animation', (t) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(highlight: 'i5', reduceMotion: true));
    // The plan loads; then the reveal runs frame by frame with no
    // animation (each pump is one frame).
    await t.pump();
    for (var k = 0; k < 10; k++) {
      await t.pump();
    }
    expect(find.text('Item 5'), findsOneWidget);
    expect(_inView(t, find.text('Item 5')), isTrue);
    final page =
        find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first;
    expect(
      t.state<ScrollableState>(page).position.isScrollingNotifier.value,
      isFalse,
      reason: 'no scroll animation: the page is already at rest',
    );
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
  });

  testWidgets('an unknown item id opens the plan normally', (t) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(highlight: 'nope'));
    for (var k = 0; k < 12; k++) {
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Saturday shop'), findsWidgets);
  });

  testWidgets(
    'opening at an Expenses line (a bill): the plan stays at its top, no error',
    (t) async {
      t.view.physicalSize = const Size(400, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final g = _gateway();
      g.handlers['get_planning_entry'] =
          (_) => fakeEntryDetailJson(
            blocks: [
              for (var k = 0; k < 12; k++)
                fakeBlockJson(
                  id: 'text$k',
                  type: 'text',
                  sortKey: 'a${k.toString().padLeft(2, '0')}',
                  plainText: 'Paragraph $k',
                  payload: {
                    'delta': [
                      {
                        'insert':
                            'Paragraph $k\nA second line so the page is long.\nAnd a third.\n',
                      },
                    ],
                  },
                ),
              fakeBlockJson(
                id: 'bills',
                type: 'expenses',
                sortKey: 'z',
                items: [
                  {
                    ...fakeItemJson(id: 'water', text: 'Water'),
                    'amount_minor': 15000,
                    'currency': 'GHS',
                    'due_date': '2026-12-11',
                  },
                ],
              ),
            ],
          );
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(400, 700)),
          child: planningTestApp(
            g,
            const PlanningEntryScreen(
              relationshipId: 'r1',
              entryId: 'e1',
              highlightItemId: 'water',
            ),
          ),
        ),
      );
      for (var k = 0; k < 12; k++) {
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final hero = find.text('Saturday shop');
      expect(hero, findsWidgets);
      expect(_inView(t, hero.first), isTrue, reason: 'never scrolled away');
    },
  );

  testWidgets('without an item the plan opens at its top', (t) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app());
    await t.pumpAndSettle();
    expect(find.text('Saturday shop'), findsWidgets);
    expect(find.text('Item 5'), findsNothing);
  });

  testWidgets('ticking the highlighted item with Done open: no duplicate key', (
    t,
  ) async {
    final g = FakePlanningGateway({
      'mark_planning_category_seen': (_) => {'seen_at': '2026-12-03T09:00:00Z'},
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              fakeBlockJson(
                id: 'list',
                payload: {'title': 'To book'},
                items: [
                  fakeItemJson(id: 'i1', text: 'Item 1', sortKey: 'a'),
                  fakeItemJson(id: 'i2', text: 'Item 2', sortKey: 'b'),
                  fakeItemJson(
                    id: 'd1',
                    text: 'Done one',
                    sortKey: 'c',
                    checkedAt: '2026-12-01T09:00:00Z',
                  ),
                ],
              ),
            ],
          ),
      'set_planning_block_item_checked':
          (p) => fakeItemJson(
            id: p['p_id'] as String,
            text: 'Item 1',
            sortKey: 'a',
            checkedAt: p['p_checked'] == true ? '2026-12-03T09:00:00Z' : null,
          ),
    });
    await t.pumpWidget(
      planningTestApp(
        g,
        const PlanningEntryScreen(
          relationshipId: 'r1',
          entryId: 'e1',
          highlightItemId: 'i1',
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('1 done'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Item 1, not done'));
    for (var k = 0; k < 30; k++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // And back (Undo-like untick) while the done copy folds away.
    await t.tap(find.bySemanticsLabel('Item 1, done'));
    for (var k = 0; k < 30; k++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('opening at an item already ticked stays at the top', (t) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final g = _gateway();
    final open = g.handlers['get_planning_entry']!;
    g.handlers['get_planning_entry'] = (p) {
      final d = open(p) as Map<String, dynamic>;
      final list = (d['blocks'] as List).last as Map<String, dynamic>;
      final items = list['items'] as List;
      items[4] = fakeItemJson(
        id: 'i5',
        text: 'Item 5',
        sortKey: 'k5',
        checkedAt: '2026-12-02T09:00:00Z',
      );
      return d;
    };
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(400, 700)),
        child: planningTestApp(
          g,
          const PlanningEntryScreen(
            relationshipId: 'r1',
            entryId: 'e1',
            highlightItemId: 'i5',
          ),
        ),
      ),
    );
    for (var k = 0; k < 12; k++) {
      await t.pump();
    }
    await t.pumpAndSettle();
    final page =
        find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first;
    expect(t.state<ScrollableState>(page).position.pixels, 0);
  });

  testWidgets('the item is tinted, then the tint fades', (t) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(highlight: 'i5'));
    await t.pumpAndSettle();
    Color? tint() {
      final box = find.ancestor(
        of: find.text('Item 5'),
        matching: find.byType(AnimatedContainer),
      );
      if (box.evaluate().isEmpty) return null;
      final d =
          t.widget<AnimatedContainer>(box.first).decoration as BoxDecoration?;
      return d?.color;
    }

    final scheme = Theme.of(t.element(find.text('Item 5'))).colorScheme;
    expect(tint(), scheme.primaryContainer.withValues(alpha: 0.35));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(tint()?.a, 0);
  });
}
