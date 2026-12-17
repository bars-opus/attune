// "How this plan works" (owner 2026-12-06): after the last block of a plan.
// One note and Read more (owner 2026-12-10): Read more opens the template's
// guide, with what each of the plan's blocks does. Never on the category's
// template page; a couple's own category gets the general guide.
import 'dart:async';

import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/features/planning/domain/planning_template_guides.dart';
import 'package:attune/features/subscriptions/data/subscription_state.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
// The note's heading names the category (owner 2026-12-10).
final _heading = planningTemplateGuide('groceries').heading(_en);
const _note = ValueKey('planning-guide-note');
const _readMore = ValueKey('planning-guide-read-more');

final _list = fakeBlockJson(
  id: 'gl',
  payload: {'title': 'Shopping list', 'mode': 'groceries'},
  sortKey: 'A',
  items: [fakeItemJson(id: 'i1', text: 'Milk')],
);

final _budget = {
  ...fakeBlockJson(
    id: 'b1',
    type: 'budget',
    payload: {'title': 'Estimated total'},
    sortKey: 'B',
  ),
  'target_minor': null,
  'target_currency': 'GHS',
  'computed': {
    'spent_minor': 0,
    'other_currencies': [],
    'source': 'all',
    'source_block_id': null,
  },
};

Map<String, dynamic> _detail({
  bool isTemplate = false,
  String? seedKey = 'groceries',
}) {
  final d = fakeEntryDetailJson(
    isTemplate: isTemplate,
    blocks: [_list, _budget],
  );
  (d['entry'] as Map)['category_seed_key'] = seedKey;
  return d;
}

FakePlanningGateway _gateway(Map<String, dynamic> detail, {Object? home}) =>
    FakePlanningGateway({
      'get_planning_entry': (_) => detail,
      if (home != null) 'get_planning_home': (_) => home,
    });

Future<void> _toEnd(WidgetTester t) async {
  await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
  await t.pumpAndSettle();
}

final _en = AppLocalizationsEn();

void main() {
  testWidgets(
    'groceries plan: heading and the shop note after the last block',
    (t) async {
      // Tall enough for the last block and the heading at once (150 above it).
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
      await t.pumpAndSettle();
      await _toEnd(t);
      expect(find.text(_heading), findsOneWidget);
      // One note, not one per block: the blocks are in the guide.
      expect(find.byKey(_note), findsOneWidget);
      // The shop note's title lives in the guide now.
      expect(find.text('At the shop'), findsNothing);
      expect(
        t.getTopLeft(find.text(_heading)).dy,
        greaterThan(t.getBottomLeft(find.text('Estimated total').first).dy),
        reason: 'after the last block',
      );
    },
  );

  testWidgets('template entry: no notes', (t) async {
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(isTemplate: true)), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsNothing);
  });

  testWidgets("custom category: the general guide's note", (t) async {
    final home = {
      'categories': [fakeCategoryJson(id: 'c1', name: 'Our stuff')],
    };
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(seedKey: null), home: home), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(planningTemplateGuide(null).heading(_en)), findsOneWidget);
    expect(
      find.text(planningTemplateGuide(null).note(_en)),
      findsOneWidget,
    );
  });

  testWidgets('gallery category: notes shown', (t) async {
    final home = {
      'categories': [
        {
          ...fakeCategoryJson(id: 'c1', name: 'Wedding'),
          'gallery_key': 'wedding',
        },
      ],
    };
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(seedKey: null), home: home), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    // A gallery template with no guide of its own: the general one.
    expect(find.text(planningTemplateGuide('wedding').heading(_en)), findsOneWidget);
  });

  testWidgets('home not loaded: starter notes from the seed key', (t) async {
    final never = Completer<Map<String, dynamic>>();
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(), home: never.future), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('large text: no overflow', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
    await t.pumpAndSettle();
    await _toEnd(t);
    await _toEnd(t);
    expect(find.text(_heading), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Read more is a button named for its guide', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
    await t.pumpAndSettle();
    await _toEnd(t);
    final guide = planningTemplateGuide('groceries');
    expect(
      t.getSemantics(find.byKey(_readMore)),
      matchesSemantics(
        label: 'Read more: ${guide.title(_en)}',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets(
    "Read more opens the guide: its steps, the plan's blocks, FAQs",
    (t) async {
      await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
      await t.pumpAndSettle();
      await _toEnd(t);
      await t.tap(find.byKey(_readMore));
      await t.pumpAndSettle();
      final guide = planningTemplateGuide('groceries');
      Finder inGuide(String text) => find.descendant(
        of: find.byType(DocumentationTabView),
        matching: find.text(text, skipOffstage: false),
      );
      expect(inGuide(guide.title(_en)), findsOneWidget);
      expect(inGuide("What it's for"), findsOneWidget);
      expect(inGuide(guide.about(_en)), findsOneWidget);
      expect(inGuide('How to use it'), findsOneWidget);
      expect(inGuide(guide.steps.first.text(_en)), findsOneWidget);
      // What this plan's own blocks do, further down the guide.
      await t.scrollUntilVisible(
        inGuide('At the shop'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(DocumentationTabView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(inGuide(guide.blocksTitle(_en)), findsOneWidget);
      expect(inGuide('At the shop'), findsOneWidget);
      expect(find.text('FAQs'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    "shop view switched off: the guide reads the list as a plain checklist",
    (t) async {
      await t.pumpWidget(
        planningTestApp(_gateway(_detail()), _screen, workspaceR3: false),
      );
      await t.pumpAndSettle();
      await _toEnd(t);
      await t.tap(find.byKey(_readMore));
      await t.pumpAndSettle();
      expect(find.text('At the shop', skipOffstage: false), findsNothing);
      expect(
        find.text('More than a tick', skipOffstage: false),
        findsOneWidget,
      );
    },
  );

  group('the Plus question (owner 2026-12-10)', () {
    Future<void> openFaqs(WidgetTester t, PremiumTier tier, {bool on = true}) async {
      await t.pumpWidget(
        planningTestApp(
          _gateway(_detail()),
          _screen,
          overrides: [
            subscriptionStateProvider.overrideWith(
              (ref) async => SubscriptionState(enabled: on, tier: tier),
            ),
          ],
        ),
      );
      await t.pumpAndSettle();
      await _toEnd(t);
      await t.tap(find.byKey(_readMore));
      await t.pumpAndSettle();
      await t.tap(find.text('FAQs'));
      await t.pumpAndSettle();
    }

    testWidgets('without Plus: why a new plan started blank', (t) async {
      await openFaqs(t, PremiumTier.none);
      expect(find.text(planningTemplatePlusFaq.question(_en)), findsOneWidget);
    });

    testWidgets('with Couples: not asked', (t) async {
      await openFaqs(t, PremiumTier.couples);
      expect(find.text(planningTemplatePlusFaq.question(_en)), findsNothing);
    });

    testWidgets('subscriptions off: not asked', (t) async {
      await openFaqs(t, PremiumTier.none, on: false);
      expect(find.text(planningTemplatePlusFaq.question(_en)), findsNothing);
    });
  });
}
