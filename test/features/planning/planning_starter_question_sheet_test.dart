// One question when a plan starts from a template (owner 2026-12-06): after
// Save with Use template on, the New plan sheet asks the category's question;
// Create sends the answer with the title, Skip sends none, Back returns to
// the title. Start blank, and categories with no question, never ask.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_starter_question_step.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

FakePlanningGateway _gateway() => FakePlanningGateway({
  'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
  'list_planning_entries': (_) => {'entries': [], 'next_cursor': null},
  'get_planning_entry': (p) => fakeEntryDetailJson(id: p['p_id'] as String),
  'create_planning_entry': (p) => fakeEntryDetailJson(id: p['p_id'] as String),
});

PlanningCategory _cat({String? seedKey, String? templateKey}) =>
    PlanningCategory.fromJson({
      ...fakeCategoryJson(id: 'c1', seedKey: seedKey, name: 'Plans'),
      'template_key': templateKey ?? seedKey,
    });

/// Opens New plan, types a title and taps Save.
Future<FakePlanningGateway> _save(
  WidgetTester t,
  PlanningCategory cat, {
  bool blank = false,
  double textScale = 1,
  double keyboard = 0,
}) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final g = _gateway();
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        textScaler: TextScaler.linear(textScale),
        viewInsets: EdgeInsets.only(bottom: keyboard),
      ),
      child: planningTestApp(
        g,
        PlanningCategoryScreen(relationshipId: 'r1', category: cat),
      ),
    ),
  );
  await t.pumpAndSettle();
  await t.tap(find.byTooltip('New plan'));
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField), 'Our plan');
  await t.pump();
  if (blank) {
    await t.tap(find.text('Start blank'));
    await t.pump();
  }
  await t.tap(find.text('Save'));
  await t.pumpAndSettle();
  return g;
}

Map<String, dynamic> _sent(FakePlanningGateway g) =>
    g.callsTo('create_planning_entry').single;

Future<void> _create(WidgetTester t) async {
  await t.tap(find.text('Create'));
  await t.pumpAndSettle();
}

void main() {
  group('Goals', () {
    testWidgets('an amount: the kind and the amount go with the title', (
      t,
    ) async {
      final g = await _save(t, _cat(seedKey: 'goals'));
      expect(find.text('What are you working toward?'), findsOneWidget);
      expect(
        g.callsTo('create_planning_entry'),
        isEmpty,
        reason: 'nothing made yet',
      );
      await t.tap(find.text('Reach an amount'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('starter-amount')), '500');
      await t.pump();
      await _create(t);
      final call = _sent(g);
      expect(call['p_use_template'], isTrue);
      expect(call['p_title'], 'Our plan');
      expect(call['p_answers'], {
        'kind': 'money',
        'target': parsePlanningMoney('500', planningDeviceCurrency()),
      });
    });

    testWidgets('a habit: times a week, 3 unless turned', (t) async {
      final g = await _save(t, _cat(seedKey: 'goals'));
      await t.tap(find.text('Build a habit'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('starter-per-week')), findsOneWidget);
      await _create(t);
      expect(_sent(g)['p_answers'], {'kind': 'habit', 'target': 3});
    });

    testWidgets('steps: no detail to give', (t) async {
      final g = await _save(t, _cat(seedKey: 'goals'));
      await t.tap(find.text('Finish steps'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('starter-amount')), findsNothing);
      await _create(t);
      expect(_sent(g)['p_answers'], {'kind': 'steps', 'target': null});
    });

    testWidgets('Create before choosing: says to choose, makes nothing', (
      t,
    ) async {
      final g = await _save(t, _cat(seedKey: 'goals'));
      await _create(t);
      expect(g.callsTo('create_planning_entry'), isEmpty);
      expect(find.text('Choose one, or tap Skip'), findsOneWidget);
    });

    testWidgets('Skip: the template as it is, no answer', (t) async {
      final g = await _save(t, _cat(seedKey: 'goals'));
      await t.tap(find.text('Skip'));
      await t.pumpAndSettle();
      expect(_sent(g).containsKey('p_answers'), isFalse);
      expect(_sent(g)['p_use_template'], isTrue);
    });

    testWidgets('Back: the title again, as typed', (t) async {
      final g = await _save(t, _cat(seedKey: 'goals'));
      await t.tap(find.text('Back'));
      await t.pumpAndSettle();
      expect(find.text('What are you working toward?'), findsNothing);
      expect(find.text('Our plan'), findsOneWidget);
      expect(g.callsTo('create_planning_entry'), isEmpty);
    });
  });

  testWidgets('Groceries: the budget', (t) async {
    final g = await _save(t, _cat(seedKey: 'groceries'));
    expect(find.text("What's your budget for the shop?"), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('starter-amount')), '200');
    await t.pump();
    await _create(t);
    expect(_sent(g)['p_answers'], {
      'budget': parsePlanningMoney('200', planningDeviceCurrency()),
    });
  });

  testWidgets('a budget left empty: Create sends no answer', (t) async {
    final g = await _save(t, _cat(seedKey: 'home_bills'));
    await _create(t);
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('Trips, not yet: made at once, no answer', (t) async {
    final g = await _save(t, _cat(seedKey: 'trips'));
    expect(find.text('Do you know your dates?'), findsOneWidget);
    await t.tap(find.text('Not yet'));
    await t.pumpAndSettle();
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('Diet: times a week', (t) async {
    final g = await _save(t, _cat(seedKey: 'diet'));
    expect(
      find.text('How many times a week do you want to cook at home?'),
      findsOneWidget,
    );
    await _create(t);
    expect(_sent(g)['p_answers'], {'per_week': 3});
  });

  testWidgets('a gallery-made Wedding asks for the day', (t) async {
    await _save(t, _cat(templateKey: 'wedding'));
    expect(find.text("When's the day?"), findsOneWidget);
    expect(find.text('The day'), findsOneWidget);
  });

  testWidgets('Start blank: no question', (t) async {
    final g = await _save(t, _cat(seedKey: 'goals'), blank: true);
    expect(find.text('What are you working toward?'), findsNothing);
    expect(_sent(g)['p_use_template'], isFalse);
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('no question for Notes-like or custom categories', (t) async {
    final g = await _save(t, _cat(seedKey: 'todos'));
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('a custom category: no question', (t) async {
    final g = await _save(t, _cat());
    expect(g.callsTo('create_planning_entry'), hasLength(1));
  });

  testWidgets('large text: the goal step fits (it scrolls)', (t) async {
    await _save(t, _cat(seedKey: 'goals'), textScale: 2);
    await t.tap(find.text('Reach an amount'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byKey(const ValueKey('starter-amount')), findsOneWidget);
  });

  group('final review fixes', () {
    testWidgets(
      'habit, then another kind, then habit again: sends what the wheel shows',
      (t) async {
        final g = await _save(t, _cat(seedKey: 'goals'));
        await t.tap(find.text('Build a habit'));
        await t.pumpAndSettle();
        await t.drag(find.byType(CupertinoPicker), const Offset(0, -80));
        await t.pumpAndSettle();
        await t.tap(find.text('Reach an amount'));
        await t.pumpAndSettle();
        await t.tap(find.text('Build a habit'));
        await t.pumpAndSettle();
        final shown =
            t
                .widget<CupertinoPicker>(find.byType(CupertinoPicker))
                .scrollController!
                .selectedItem +
            1;
        await _create(t);
        expect(_sent(g)['p_answers'], {'kind': 'habit', 'target': shown});
      },
    );

    testWidgets('the keyboard up: the question scrolls clear of it', (t) async {
      await _save(t, _cat(seedKey: 'goals'), keyboard: 300);
      final scroll = t.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(PlanningStarterQuestionStep),
          matching: find.byType(SingleChildScrollView),
        ).first,
      );
      expect((scroll.padding as EdgeInsets?)?.bottom, 300);
    });

    testWidgets('"Choose one" is announced (a live region)', (t) async {
      await _save(t, _cat(seedKey: 'goals'));
      await _create(t);
      final live = find.ancestor(
        of: find.text('Choose one, or tap Skip'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      );
      expect(live, findsOneWidget);
    });
  });
}
