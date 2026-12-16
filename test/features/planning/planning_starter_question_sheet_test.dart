// The New plan sheet (owner 2026-12-06): pages that slide across. The title
// page, then the template's question, then (Goals) the detail. The header
// says Next until the last page, then Create; the sheet's height follows
// the page. Skip sends no answer, Back goes a page back. Start blank, and
// categories with no question, are one page.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/stepped_sheet.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/planning/domain/planning_starter_questions.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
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

/// Opens New plan and types a title (page 1).
Future<FakePlanningGateway> _open(
  WidgetTester t,
  PlanningCategory cat, {
  bool blank = false,
  double textScale = 1,
  double keyboard = 0,
  bool reduceMotion = false,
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
        disableAnimations: reduceMotion,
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
    // The header's Next crossfades to Create.
    await t.pumpAndSettle();
  }
  return g;
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

/// The stepped sheet's back arrow (owner 2026-12-08: Back left the page).
Future<void> _back(WidgetTester t) async {
  await t.tap(find.byTooltip('Back'));
  await t.pumpAndSettle();
}

Map<String, dynamic> _sent(FakePlanningGateway g) =>
    g.callsTo('create_planning_entry').single;

double _sheetHeight(WidgetTester t) =>
    t.getSize(find.byType(SteppedSheet)).height;

void main() {
  group('Goals: three pages', () {
    testWidgets('an amount: kind, Next, the amount, Create', (t) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      expect(find.text('Next'), findsOneWidget);
      await _tap(t, 'Next');
      expect(find.text('What are you working toward?'), findsOneWidget);
      await _tap(t, 'Reach an amount');
      expect(
        find.text('Next'),
        findsOneWidget,
        reason: 'a detail page follows',
      );
      expect(
        find.byKey(const ValueKey('starter-amount')),
        findsNothing,
        reason: 'not under the choices',
      );
      await _tap(t, 'Next');
      expect(find.text('How much are you saving toward?'), findsOneWidget);
      expect(find.text('Create'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('starter-amount')), '500');
      await t.pump();
      expect(g.callsTo('create_planning_entry'), isEmpty);
      await _tap(t, 'Create');
      final call = _sent(g);
      expect(call['p_use_template'], isTrue);
      expect(call['p_title'], 'Our plan');
      expect(call['p_answers'], {
        'kind': 'money',
        'target': parsePlanningMoney('500', planningDeviceCurrency()),
        // Three months out unless changed (2026-12-06).
        'date': planningYmd(planningGoalDefaultDate(DateTime.now())),
      });
    });

    testWidgets('target, so far, and the target date on one page', (t) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      await _tap(t, 'Next');
      await _tap(t, 'Reach an amount');
      await _tap(t, 'Next');
      final target = find.byKey(const ValueKey('starter-amount'));
      final soFar = find.byKey(const ValueKey('starter-current'));
      final date = find.byKey(const ValueKey('starter-date'));
      expect(soFar, findsOneWidget);
      expect(
        t.getTopLeft(target).dy,
        t.getTopLeft(soFar).dy, reason: 'one row');
      expect(t.getCenter(target).dx, lessThan(t.getCenter(soFar).dx));
      expect(
        t.getTopLeft(date).dy,
        greaterThan(t.getBottomLeft(target).dy),
        reason: 'the date under them',
      );
      final card = find.byKey(const ValueKey('starter-goal-card'));
      expect(find.descendant(of: card, matching: target), findsOneWidget);
      expect(find.descendant(of: card, matching: soFar), findsOneWidget);
      expect(find.descendant(of: card, matching: date), findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.byType(CardInkWell)),
        findsNothing,
        reason: 'one card: the date has no card of its own',
      );
      expect(
        find.descendant(of: date, matching: find.text('Target date')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: date,
          matching: find.text(
            MyDateFormat.toDate(planningGoalDefaultDate(DateTime.now())),
          ),
        ),
        findsOneWidget,
        reason: 'three months out, shown',
      );
      await t.enterText(target, '5000');
      await t.enterText(soFar, '1200');
      await t.pump();
      await _tap(t, 'Create');
      final money = planningDeviceCurrency();
      expect(_sent(g)['p_answers'], {
        'kind': 'money',
        'target': parsePlanningMoney('5000', money),
        'current': parsePlanningMoney('1200', money),
        'date': planningYmd(planningGoalDefaultDate(DateTime.now())),
      });
    });

    testWidgets('a number: target, done so far', (t) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      await _tap(t, 'Next');
      await _tap(t, 'Reach a number');
      await _tap(t, 'Next');
      expect(find.text('Done so far'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('starter-amount')), '24');
      await t.enterText(find.byKey(const ValueKey('starter-current')), '3');
      await t.pump();
      await _tap(t, 'Create');
      expect(_sent(g)['p_answers'], {
        'kind': 'count',
        'target': 24,
        'current': 3,
        'date': planningYmd(planningGoalDefaultDate(DateTime.now())),
      });
    });

    testWidgets(
      'large text: target and so far stack, the date row still under',
      (t) async {
        await _open(t, _cat(seedKey: 'goals'), textScale: 2);
        await _tap(t, 'Next');
        await _tap(t, 'Reach an amount');
        await _tap(t, 'Next');
        expect(t.takeException(), isNull);
        final target = find.byKey(const ValueKey('starter-amount'));
        final soFar = find.byKey(const ValueKey('starter-current'));
        expect(
          t.getTopLeft(soFar).dy,
          greaterThan(t.getBottomLeft(target).dy - 1),
          reason: 'stacked',
        );
      },
    );

    testWidgets('a habit: times a week on the next page, 3 unless turned', (
      t,
    ) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      await _tap(t, 'Next');
      await _tap(t, 'Build a habit');
      await _tap(t, 'Next');
      expect(find.byKey(const ValueKey('starter-per-week')), findsOneWidget);
      await _tap(t, 'Create');
      expect(_sent(g)['p_answers'], {'kind': 'habit', 'target': 3});
    });

    testWidgets('steps: the target date on its own page', (t) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      await _tap(t, 'Next');
      await _tap(t, 'Finish steps');
      await _tap(t, 'Next');
      expect(find.text('When do you want it done?'), findsOneWidget);
      expect(find.byKey(const ValueKey('starter-date')), findsOneWidget);
      expect(find.byKey(const ValueKey('starter-amount')), findsNothing);
      await _tap(t, 'Create');
      expect(_sent(g)['p_answers'], {
        'kind': 'steps',
        'target': null,
        'date': planningYmd(planningGoalDefaultDate(DateTime.now())),
      });
    });

    testWidgets(
      'Next before choosing: says to choose, announced, makes nothing',
      (t) async {
        final g = await _open(t, _cat(seedKey: 'goals'));
        await _tap(t, 'Next');
        await _tap(t, 'Next');
        expect(g.callsTo('create_planning_entry'), isEmpty);
        expect(find.text('Choose one, or tap Skip'), findsOneWidget);
        final live = find.ancestor(
          of: find.text('Choose one, or tap Skip'),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.liveRegion == true,
          ),
        );
        expect(live, findsOneWidget);
      },
    );

    testWidgets('Skip: the template as it is, no answer', (t) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      await _tap(t, 'Next');
      await _tap(t, 'Skip');
      expect(_sent(g).containsKey('p_answers'), isFalse);
      expect(_sent(g)['p_use_template'], isTrue);
    });

    testWidgets('Back: a page back each time, the title as typed', (t) async {
      final g = await _open(t, _cat(seedKey: 'goals'));
      await _tap(t, 'Next');
      await _tap(t, 'Reach a number');
      await _tap(t, 'Next');
      expect(find.text('What number are you aiming for?'), findsOneWidget);
      await _back(t);
      expect(find.text('What are you working toward?'), findsOneWidget);
      await _back(t);
      expect(find.text('What are you working toward?'), findsNothing);
      expect(find.text('Our plan'), findsOneWidget);
      expect(g.callsTo('create_planning_entry'), isEmpty);
    });

    testWidgets(
      'habit, back, another kind, habit again: sends what the wheel shows',
      (t) async {
        final g = await _open(t, _cat(seedKey: 'goals'));
        await _tap(t, 'Next');
        await _tap(t, 'Build a habit');
        await _tap(t, 'Next');
        await t.drag(find.byType(CupertinoPicker), const Offset(0, -80));
        await t.pumpAndSettle();
        await _back(t);
        await _tap(t, 'Reach an amount');
        await _tap(t, 'Build a habit');
        await _tap(t, 'Next');
        final shown =
            t
                .widget<CupertinoPicker>(find.byType(CupertinoPicker))
                .scrollController!
                .selectedItem +
            1;
        await _tap(t, 'Create');
        expect(_sent(g)['p_answers'], {'kind': 'habit', 'target': shown});
      },
    );
  });

  group("the sheet takes each step's height", () {
    testWidgets('the title (a field) is the tall step; the choices fit theirs', (
      t,
    ) async {
      await _open(t, _cat(seedKey: 'goals'));
      final title = _sheetHeight(t);
      await _tap(t, 'Next');
      final choices = _sheetHeight(t);
      expect(choices, lessThan(title - 50));
      await _back(t);
      expect(_sheetHeight(t), closeTo(title, 2));
    });

    testWidgets('the height moves with the page, from the first frame, smoothly', (
      t,
    ) async {
      await _open(t, _cat(seedKey: 'goals'));
      final start = _sheetHeight(t);
      await t.tap(find.text('Next'));
      await t.pump();
      final heights = <double>[];
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        heights.add(_sheetHeight(t));
      }
      await t.pumpAndSettle();
      final end = _sheetHeight(t);
      expect(heights.first, lessThan(start), reason: 'no frame of lag');
      for (var i = 1; i < heights.length; i++) {
        expect(
          heights[i],
          lessThanOrEqualTo(heights[i - 1] + 0.5),
          reason: 'frame $i bounced',
        );
      }
      expect(heights.last, closeTo(end, 2), reason: 'no jump at the end');
      expect(find.text('Our plan'), findsNothing);
    });

    testWidgets('the keyboard up: the sheet stays put, the page scrolls clear', (
      t,
    ) async {
      await _open(t, _cat(seedKey: 'groceries'));
      await _tap(t, 'Next');
      final without = _sheetHeight(t);
      await t.pumpWidget(const SizedBox());
      await _open(t, _cat(seedKey: 'groceries'), keyboard: 300);
      await _tap(t, 'Next');
      expect(_sheetHeight(t), closeTo(without, 2));
      final scroll = t.widget<SingleChildScrollView>(
        find
            .ancestor(
              of: find.byKey(const ValueKey('starter-amount')),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect((scroll.padding as EdgeInsets?)?.bottom, greaterThanOrEqualTo(300));
    });

    testWidgets('reduce motion: the page and height change at once', (t) async {
      await _open(t, _cat(seedKey: 'goals'), reduceMotion: true);
      final title = _sheetHeight(t);
      await t.tap(find.text('Next'));
      await t.pump();
      await t.pump();
      expect(find.text('What are you working toward?'), findsOneWidget);
      // Already at the choices' height: nothing left to ease into. (The
      // title step hugs its field and the keyboard's room since
      // 2026-12-12, so the two are closer than they were.)
      final now = _sheetHeight(t);
      await t.pumpAndSettle();
      expect(now, closeTo(_sheetHeight(t), 1));
      expect(now, lessThan(title));
    });
  });

  testWidgets('Groceries: Next, the budget, Create', (t) async {
    final g = await _open(t, _cat(seedKey: 'groceries'));
    await _tap(t, 'Next');
    expect(find.text("What's your budget for the shop?"), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('starter-amount')), '200');
    await t.pump();
    await _tap(t, 'Create');
    expect(_sent(g)['p_answers'], {
      'budget': parsePlanningMoney('200', planningDeviceCurrency()),
    });
  });

  testWidgets('a budget left empty: Create sends no answer', (t) async {
    final g = await _open(t, _cat(seedKey: 'home_bills'));
    await _tap(t, 'Next');
    await _tap(t, 'Create');
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('Trips, not yet, nowhere yet: Next, Create, no answer', (t) async {
    final g = await _open(t, _cat(seedKey: 'trips'));
    await _tap(t, 'Next');
    expect(find.text('Do you know your dates?'), findsOneWidget);
    await _tap(t, 'Not yet');
    // Where they're going comes next (owner 2026-12-06).
    await _tap(t, 'Next');
    expect(find.text('Where are you going?'), findsOneWidget);
    expect(g.callsTo('create_planning_entry'), isEmpty);
    await _tap(t, 'Create');
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('Trips: where they are going, as typed, rides along', (t) async {
    final g = await _open(t, _cat(seedKey: 'trips'));
    await _tap(t, 'Next');
    await _tap(t, 'Not yet');
    await _tap(t, 'Next');
    await _tap(t, 'Destination');
    await t.enterText(find.byType(TextField).last, 'Lisbon');
    await t.pump(const Duration(milliseconds: 450));
    await t.pumpAndSettle();
    await _tap(t, 'Use "Lisbon"');
    expect(find.text('Lisbon'), findsOneWidget, reason: 'the row shows it');
    await _tap(t, 'Create');
    expect(_sent(g)['p_answers'], {
      'place': {'name': 'Lisbon'},
    });
  });

  testWidgets('Trips: Back from where returns to the dates', (t) async {
    await _open(t, _cat(seedKey: 'trips'));
    await _tap(t, 'Next');
    await _tap(t, 'Not yet');
    await _tap(t, 'Next');
    await _back(t);
    expect(find.text('Do you know your dates?'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Next visit asks no where: dates is the last page', (t) async {
    final g = await _open(t, _cat(seedKey: 'next_visit'));
    await _tap(t, 'Next');
    await _tap(t, 'Not yet');
    expect(find.text('Create'), findsOneWidget);
    await _tap(t, 'Create');
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('Diet: times a week', (t) async {
    final g = await _open(t, _cat(seedKey: 'diet'));
    await _tap(t, 'Next');
    expect(
      find.text('How many times a week do you want to cook at home?'),
      findsOneWidget,
    );
    await _tap(t, 'Create');
    expect(_sent(g)['p_answers'], {'per_week': 3});
  });

  group('Events: what you are celebrating, then when (owner 2026-12-08)', () {
    testWidgets('a kind, Next, no day yet: Create sends the kind', (t) async {
      final g = await _open(t, _cat(seedKey: 'events'));
      await _tap(t, 'Next');
      expect(find.text('What are you celebrating?'), findsOneWidget);
      expect(find.byKey(const ValueKey('event-type-wedding')), findsOneWidget);
      expect(find.byKey(const ValueKey('event-type-other')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('event-type-birthday')));
      await t.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget, reason: 'when comes next');
      await _tap(t, 'Next');
      expect(find.text("When's the birthday?"), findsOneWidget);
      expect(find.text('The day'), findsOneWidget);
      expect(find.byKey(const ValueKey('new-plan-when-later')), findsOneWidget);
      await _tap(t, 'Create');
      expect(_sent(g)['p_answers'], {'event_type': 'birthday', 'date': null});
    });

    testWidgets('the day picked rides along', (t) async {
      final g = await _open(t, _cat(seedKey: 'events'));
      await _tap(t, 'Next');
      await t.tap(find.byKey(const ValueKey('event-type-wedding')));
      await t.pumpAndSettle();
      await _tap(t, 'Next');
      expect(find.text("When's the wedding?"), findsOneWidget);
      await _tap(t, 'The day');
      // The wheel saves as it turns: closed on today.
      await t.tapAt(const Offset(20, 40));
      await t.pumpAndSettle();
      await _tap(t, 'Create');
      expect(_sent(g)['p_answers'], {
        'event_type': 'wedding',
        'date': planningYmd(DateTime.now()),
      });
    });

    testWidgets('Next before choosing a kind: says to choose', (t) async {
      final g = await _open(t, _cat(seedKey: 'events'));
      await _tap(t, 'Next');
      await _tap(t, 'Next');
      expect(find.text('Choose one, or tap Skip'), findsOneWidget);
      expect(find.text('What are you celebrating?'), findsOneWidget);
      expect(g.callsTo('create_planning_entry'), isEmpty);
    });

    testWidgets('Skip on when keeps the kind', (t) async {
      final g = await _open(t, _cat(seedKey: 'events'));
      await _tap(t, 'Next');
      await t.tap(find.byKey(const ValueKey('event-type-party')));
      await t.pumpAndSettle();
      await _tap(t, 'Next');
      await _tap(t, 'Skip');
      expect(_sent(g)['p_answers'], {'event_type': 'party', 'date': null});
    });

    testWidgets('Skip on the kind: the template as it is', (t) async {
      final g = await _open(t, _cat(seedKey: 'events'));
      await _tap(t, 'Next');
      await _tap(t, 'Skip');
      expect(_sent(g).containsKey('p_answers'), isFalse);
    });

    testWidgets('a gallery-made Events asks the same', (t) async {
      await _open(t, _cat(templateKey: 'events'));
      await _tap(t, 'Next');
      expect(find.text('What are you celebrating?'), findsOneWidget);
    });

    testWidgets('large text: the kinds two across, nothing spills', (t) async {
      await _open(t, _cat(seedKey: 'events'), textScale: 2);
      await _tap(t, 'Next');
      expect(t.takeException(), isNull);
      final wedding = t.getRect(find.byKey(const ValueKey('event-type-wedding')));
      final birthday = t.getRect(find.byKey(const ValueKey('event-type-birthday')));
      final anniversary = t.getRect(
        find.byKey(const ValueKey('event-type-anniversary')),
      );
      expect(birthday.top, wedding.top);
      expect(anniversary.top, greaterThan(wedding.top));
    });
  });

  testWidgets('Start blank: one page, Create', (t) async {
    final g = await _open(t, _cat(seedKey: 'goals'), blank: true);
    expect(find.text('Next'), findsNothing);
    await _tap(t, 'Create');
    expect(_sent(g)['p_use_template'], isFalse);
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('no question (To-dos): one page, Create', (t) async {
    final g = await _open(t, _cat(seedKey: 'todos'));
    await _tap(t, 'Create');
    expect(_sent(g).containsKey('p_answers'), isFalse);
  });

  testWidgets('a custom category: one page, Create', (t) async {
    final g = await _open(t, _cat());
    await _tap(t, 'Create');
    expect(g.callsTo('create_planning_entry'), hasLength(1));
  });

  testWidgets('no title: stays on the title page and says so', (t) async {
    final g = await _open(t, _cat(seedKey: 'goals'));
    await t.enterText(find.byType(TextField), '');
    await t.pump();
    await _tap(t, 'Next');
    expect(find.text('Give it a title'), findsOneWidget);
    expect(find.text('What are you working toward?'), findsNothing);
    expect(g.callsTo('create_planning_entry'), isEmpty);
  });

  testWidgets('large text: every Goals page fits (it scrolls)', (t) async {
    await _open(t, _cat(seedKey: 'goals'), textScale: 2);
    await _tap(t, 'Next');
    expect(t.takeException(), isNull);
    await _tap(t, 'Reach an amount');
    await _tap(t, 'Next');
    expect(t.takeException(), isNull);
    expect(find.byKey(const ValueKey('starter-amount')), findsOneWidget);
  });
}
