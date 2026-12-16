import 'package:attune/i10n/generated/app_localizations.dart';
// Planning workspace Round 1, Task 13: the manual describes item details,
// Ask, hearts, reminders and the activity switch only while
// planning_workspace_r1 (and, for the switch, planning_activity_push) is on.
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> _contentIds(WidgetTester tester, Set<String> flags) async {
  late BuildContext context;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentationFlagsProvider.overrideWith((ref) async => flags),
      ],
      child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,         home: Consumer(
          builder: (c, ref, _) {
            ref.watch(documentationFlagsProvider);
            context = c;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final module = DocumentationRegistry.getById('planning')!;
  return [
    for (final s in module.getSections(context)) ...[
      s.id,
      for (final c in s.contents) c.id,
    ],
  ];
}

void main() {
  setUp(DocumentationRegistry.initialize);

  test('the passages declare their flags', () {
    expect(
      DocumentationRegistry.passageVisible('planningWorkspace', const {}),
      isFalse,
    );
    expect(
      DocumentationRegistry.passageVisible('planningWorkspace', const {
        'planning_workspace_r1',
      }),
      isTrue,
    );
    expect(
      DocumentationRegistry.passageVisible('planningActivity', const {
        'planning_workspace_r1',
      }),
      isFalse,
    );
    expect(
      DocumentationRegistry.passageVisible('planningActivity', const {
        'planning_workspace_r1',
        'planning_activity_push',
      }),
      isTrue,
    );
    expect(DocumentationRegistry.requiredFlags('planning'), isEmpty);
  });

  testWidgets('flag off: the Round 1 section is hidden', (tester) async {
    final ids = await _contentIds(tester, const {});
    expect(ids, isNot(contains('planning_item_details')));
    expect(ids, isNot(contains('planning_ask')));
  });

  testWidgets('flag on: the section shows; the switch needs its own flag', (
    tester,
  ) async {
    var ids = await _contentIds(tester, const {'planning_workspace_r1'});
    expect(ids, contains('planning_item_details'));
    expect(ids, contains('planning_ask'));
    expect(ids, contains('planning_offline_conflict'));
    expect(ids, isNot(contains('planning_activity_switch')));
    ids = await _contentIds(tester, const {
      'planning_workspace_r1',
      'planning_activity_push',
    });
    expect(ids, contains('planning_activity_switch'));
  });

  // Round 2: Wishlist and gifts, only under planning_workspace_r2.
  test('the Wishlist passage declares its flag', () {
    expect(DocumentationRegistry.passageVisible('planningWishlist', const {}), isFalse);
    expect(
      DocumentationRegistry.passageVisible('planningWishlist', const {'planning_workspace_r2'}),
      isTrue,
    );
  });

  testWidgets('Wishlist: hidden with the flag off, shown with it on', (tester) async {
    var ids = await _contentIds(tester, const {'planning_workspace_r1'});
    expect(ids, isNot(contains('planning_wishlist')));
    ids = await _contentIds(tester, const {'planning_workspace_r2'});
    expect(ids, containsAll(['planning_wishlist', 'planning_wish_add', 'planning_wish_secret', 'planning_wish_ideas']));
  });

  // Round 3: Groceries, only under planning_workspace_r3.
  test('the Groceries passage declares its flag', () {
    expect(DocumentationRegistry.passageVisible('planningGroceries', const {}), isFalse);
    expect(DocumentationRegistry.passageVisible('planningGroceries', const {'planning_workspace_r3'}), isTrue);
  });

  testWidgets('Groceries: hidden with the flag off, shown with it on', (tester) async {
    var ids = await _contentIds(tester, const {'planning_workspace_r1', 'planning_workspace_r2'});
    expect(ids, isNot(contains('planning_groceries')));
    ids = await _contentIds(tester, const {'planning_workspace_r3'});
    expect(
      ids,
      containsAll([
        'planning_groceries',
        'planning_groceries_prices',
        'planning_groceries_aisles',
        'planning_groceries_again',
        'planning_groceries_shop',
        'planning_groceries_done',
      ]),
    );
  });

  // Round 4: To-dos (take turns, Today / Upcoming), only under planning_workspace_r4.
  test('the To-dos Round 4 passage declares its flag', () {
    expect(DocumentationRegistry.passageVisible('planningTodosR4', const {}), isFalse);
    expect(DocumentationRegistry.passageVisible('planningTodosR4', const {'planning_workspace_r4'}), isTrue);
  });

  testWidgets('To-dos Round 4: hidden with the flag off, shown with it on', (tester) async {
    var ids = await _contentIds(
      tester,
      const {'planning_workspace_r1', 'planning_workspace_r2', 'planning_workspace_r3'},
    );
    expect(ids, contains('planning_todos_view'));
    expect(ids, isNot(contains('planning_todos_turns')));
    expect(ids, isNot(contains('planning_todos_today_upcoming')));
    ids = await _contentIds(tester, const {'planning_workspace_r4'});
    expect(ids, containsAll(['planning_todos_turns', 'planning_todos_today_upcoming']));
  });

  // Round 5: Goals (kinds, habits, who and when, the chart, the check-in,
  // reaching a goal), only under planning_workspace_r5.
  const goals = [
    'planning_goals_kinds',
    'planning_goals_habits',
    'planning_goals_who_when',
    'planning_goals_chart',
    'planning_goals_checkin',
    'planning_goals_reached',
  ];

  test('the Goals Round 5 passage declares its flag', () {
    expect(DocumentationRegistry.passageVisible('planningGoalsR5', const {}), isFalse);
    expect(DocumentationRegistry.passageVisible('planningGoalsR5', const {'planning_workspace_r5'}), isTrue);
  });

  testWidgets('Goals Round 5: hidden with the flag off, shown with it on', (tester) async {
    var ids = await _contentIds(
      tester,
      const {'planning_workspace_r1', 'planning_workspace_r2', 'planning_workspace_r3', 'planning_workspace_r4'},
    );
    expect(ids, isNot(contains('planning_goals')));
    for (final id in goals) {
      expect(ids, isNot(contains(id)), reason: id);
    }
    ids = await _contentIds(tester, const {'planning_workspace_r5'});
    expect(ids, contains('planning_goals'));
    expect(ids, containsAll(goals));
  });

  // Round 6: Money and big days, only under planning_workspace_r6.
  const money = [
    'planning_bills_repeat',
    'planning_split_percent',
    'planning_guest_list',
    'planning_private_hearts',
  ];

  test('the Money and big days Round 6 passage declares its flag', () {
    expect(DocumentationRegistry.passageVisible('planningMoneyR6', const {}), isFalse);
    expect(DocumentationRegistry.passageVisible('planningMoneyR6', const {'planning_workspace_r6'}), isTrue);
  });

  testWidgets('Money and big days Round 6: hidden with the flag off, shown with it on', (tester) async {
    var ids = await _contentIds(
      tester,
      const {
        'planning_workspace_r1',
        'planning_workspace_r2',
        'planning_workspace_r3',
        'planning_workspace_r4',
        'planning_workspace_r5',
      },
    );
    expect(ids, isNot(contains('planning_money_big_days')));
    for (final id in money) {
      expect(ids, isNot(contains(id)), reason: id);
    }
    ids = await _contentIds(tester, const {'planning_workspace_r6'});
    expect(ids, contains('planning_money_big_days'));
    expect(ids, containsAll(money));
  });

  // Round 7: The rest (date ideas, trip days, pick your dates), only under
  // planning_workspace_r7.
  const rest = [
    'planning_date_ideas',
    'planning_trip_days',
    'planning_pick_your_dates',
  ];

  test('the Round 7 passage declares its flag', () {
    expect(DocumentationRegistry.passageVisible('planningRestR7', const {}), isFalse);
    expect(DocumentationRegistry.passageVisible('planningRestR7', const {'planning_workspace_r7'}), isTrue);
  });

  testWidgets('Round 7: hidden with the flag off, shown with it on', (tester) async {
    var ids = await _contentIds(
      tester,
      const {
        'planning_workspace_r1',
        'planning_workspace_r2',
        'planning_workspace_r3',
        'planning_workspace_r4',
        'planning_workspace_r5',
        'planning_workspace_r6',
      },
    );
    expect(ids, isNot(contains('planning_rest')));
    for (final id in rest) {
      expect(ids, isNot(contains(id)), reason: id);
    }
    ids = await _contentIds(tester, const {'planning_workspace_r7'});
    expect(ids, contains('planning_rest'));
    expect(ids, containsAll(rest));
  });
}
