// Planning workspace Round 5, Task 13: reaching a goal — petals once for
// each of you, the celebration marked seen, a card with Share a win.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/goal_reached_card.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/wins/presentation/share_win_sheet.dart';
import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _title = 'Save for a sofa';

Map<String, dynamic> _goal({int current = 10}) => {
  ...fakeBlockJson(
    id: 'g',
    type: 'progress',
    payload: {'mode': 'numeric', 'unit': 'count'},
  ),
  'target_minor': 10,
  'computed': {'mode': 'numeric', 'current': current},
};

Map<String, dynamic> _detail({
  bool celebrated = true,
  bool seen = false,
  int current = 10,
  String title = _title,
}) {
  final j = fakeEntryDetailJson(
    title: title,
    seedKey: 'goals',
    categoryName: 'Goals',
    blocks: [_goal(current: current)],
  );
  (j['entry'] as Map)['celebrated_at'] =
      celebrated ? '2026-12-05T10:00:00Z' : null;
  (j['entry'] as Map)['celebration_seen'] = seen;
  return j;
}

Future<FakePlanningGateway> _open(
  WidgetTester t,
  Map<String, dynamic> Function() detail, {
  bool r5 = true,
  bool quiet = false,
  bool wins = true,
  bool reduce = false,
  String? coupleName,
  double scale = 1,
  TextDirection? dir,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => detail(),
    'mark_planning_goal_celebration_seen': (_) => null,
    'get_planning_progress_history': (_) => {'mode': 'numeric', 'points': []},
  });
  Widget app = planningTestApp(
    g,
    _screen,
    workspaceR5: r5,
    coupleName: coupleName,
    overrides: [
      hapticsProvider.overrideWithValue(FakeHaptics()),
      isQuietProvider.overrideWithValue(quiet),
      winsEnabledProvider.overrideWith((ref) async => wins),
    ],
  );
  if (dir != null) app = Directionality(textDirection: dir, child: app);
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData.fromView(t.view).copyWith(
        disableAnimations: reduce,
        textScaler: TextScaler.linear(scale),
      ),
      child: app,
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump();
  }
  return g;
}

final _bloom = find.byKey(const ValueKey('petal-bloom'));

Future<void> _settle(WidgetTester t) async {
  await t.pump(const Duration(seconds: 3));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('reached and unseen: petals, marked seen once, the card', (
    t,
  ) async {
    final g = await _open(t, () => _detail());
    expect(_bloom, findsOneWidget);
    await _settle(t);
    expect(g.callsTo('mark_planning_goal_celebration_seen').single, {
      'p_entry_id': 'e1',
    });
    expect(find.text('Goal reached'), findsOneWidget);
    expect(find.text('Couples reached "$_title"'), findsOneWidget);
  });

  testWidgets("the couple's chosen name", (t) async {
    await _open(t, () => _detail(), coupleName: 'The Harolds');
    await _settle(t);
    expect(find.text('The Harolds reached "$_title"'), findsOneWidget);
  });

  testWidgets('a refetch still unseen: no second bloom', (t) async {
    final g = await _open(t, () => _detail());
    await _settle(t);
    ProviderScope.containerOf(
      t.element(find.byType(PlanningEntryScreen)),
    ).invalidate(planningEntryProvider((relationshipId: 'r1', entryId: 'e1')));
    for (var i = 0; i < 6; i++) {
      await t.pump();
    }
    expect(_bloom, findsNothing);
    expect(g.callsTo('mark_planning_goal_celebration_seen').length, 1);
  });

  testWidgets('seen already: nothing', (t) async {
    final g = await _open(t, () => _detail(seen: true));
    expect(_bloom, findsNothing);
    await t.pumpAndSettle();
    expect(find.text('Goal reached'), findsNothing);
    expect(g.callsTo('mark_planning_goal_celebration_seen'), isEmpty);
  });

  testWidgets('my contribution reaches it: petals and card right away', (
    t,
  ) async {
    var reached = false;
    final g = await _open(
      t,
      () => _detail(celebrated: reached, current: reached ? 10 : 9),
    );
    await t.pumpAndSettle();
    expect(find.text('Goal reached'), findsNothing);
    g.handlers['save_planning_rich_item'] = (p) {
      reached = true;
      return {
        ...fakeItemJson(id: p['p_id'] as String, text: ''),
        'amount_minor': 1,
      };
    };
    await t.ensureVisible(find.byKey(const ValueKey('goal-add')));
    await t.tap(find.byKey(const ValueKey('goal-add')));
    await t.pumpAndSettle();
    await t.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .first,
      '1',
    );
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Add'));
    for (var i = 0; i < 6; i++) {
      await t.pump();
    }
    expect(_bloom, findsOneWidget);
    await _settle(t);
    expect(find.text('Goal reached'), findsOneWidget);
  });

  testWidgets('Share a win: with wins on, prefilled; hidden with wins off', (
    t,
  ) async {
    await _open(t, () => _detail());
    await _settle(t);
    await t.tap(find.text('Share a win'));
    await t.pumpAndSettle();
    expect(find.byType(ShareWinSheet), findsOneWidget);
    final field = t.widget<TextField>(
      find.descendant(
        of: find.byKey(const ValueKey('win-title')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller!.text, 'We reached: $_title');
  });

  testWidgets('wins off: no Share a win', (t) async {
    await _open(t, () => _detail(), wins: false);
    await _settle(t);
    expect(find.text('Goal reached'), findsOneWidget);
    expect(find.text('Share a win'), findsNothing);
  });

  test('a long title is cut to 80', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final w = planningWinTitle(l, 'x' * 120);
    expect(w.length, 80);
    expect(w.startsWith('We reached: '), isTrue);
    expect(planningWinTitle(l, '👩‍❤️‍👨' * 60).runes.isNotEmpty, isTrue);
  });

  testWidgets('quiet: no bloom, the card', (t) async {
    final g = await _open(t, () => _detail(), quiet: true);
    expect(_bloom, findsNothing);
    await _settle(t);
    expect(find.text('Goal reached'), findsOneWidget);
    expect(g.callsTo('mark_planning_goal_celebration_seen').length, 1);
  });

  testWidgets('reduce motion: no bloom, the card', (t) async {
    await _open(t, () => _detail(), reduce: true);
    expect(_bloom, findsNothing);
    await t.pumpAndSettle();
    expect(find.text('Goal reached'), findsOneWidget);
  });

  testWidgets('Round 5 off: nothing', (t) async {
    final g = await _open(t, () => _detail(), r5: false);
    expect(_bloom, findsNothing);
    await _settle(t);
    expect(find.text('Goal reached'), findsNothing);
    expect(g.callsTo('mark_planning_goal_celebration_seen'), isEmpty);
  });

  testWidgets('200% text, RTL: the card buttons wrap', (t) async {
    await _open(t, () => _detail(), scale: 2, dir: TextDirection.rtl);
    await _settle(t);
    expect(t.takeException(), isNull);
    expect(find.text('Share a win'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    expect(find.text('Goal reached'), findsNothing);
  });
}
