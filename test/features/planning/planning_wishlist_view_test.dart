// Planning workspace Round 2, Task 8: the Wishlist block view. Ama (u-a)
// is signed in; Kofi (u-b) is the partner.
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_wishlist_model_test.dart' show wishJson, wishlistBlockJson, ideaJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway({int gifts = 5000, bool template = false}) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'wishlist', isTemplate: template, blocks: [
            wishlistBlockJson(
              items: [
                wishJson(id: 'w0', text: 'Rug', owner: null),
                wishJson(id: 'w1', text: 'Necklace', owner: 'u-a', givenAt: '2026-12-05T10:00:00Z'),
                wishJson(id: 'w2', text: 'Watch', owner: 'u-b'),
                wishJson(id: 'w3', text: 'Boots', owner: 'u-b', claimedByMe: true),
              ],
              ideas: [ideaJson()],
              notices: [
                {'id': 'n1', 'wisher': 'u-b', 'text': 'Hat', 'created_at': '2026-12-05T09:00:00Z'},
              ],
              gifts: gifts,
            ),
          ]),
      'claim_planning_wish': (p) => wishJson(
          id: p['p_id'] as String, text: p['p_id'] == 'w2' ? 'Watch' : 'Boots', owner: 'u-b',
          claimedByMe: p['p_on'] as bool),
      'give_planning_wish': (p) => wishJson(
          id: p['p_id'] as String, text: 'Boots', owner: 'u-b', claimedByMe: true, givenAt: '2026-12-05T11:00:00Z'),
      'set_planning_wish_owner': (p) => wishJson(id: p['p_id'] as String, text: 'Rug', owner: p['p_owner'] as String),
      'dismiss_planning_wish_notice': (_) => {'dismissed': true},
      'get_planning_entry_computed': (_) => [],
    });

Future<void> _pump(WidgetTester tester, FakePlanningGateway g, {bool r2 = true}) async {
  await tester.pumpWidget(planningTestApp(g, _screen, workspaceR2: r2));
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sections, viewer-relative titles, statuses, the private ideas line and the total', (tester) async {
    await _pump(tester, _gateway());
    expect(find.text('Ours — to sort'), findsOneWidget);
    expect(find.text('My wishes'), findsOneWidget);
    expect(find.text("Kofi's wishes"), findsOneWidget);
    expect(find.text('Ideas for Kofi'), findsOneWidget);
    expect(find.text('Only you can see this.'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget, reason: 'my given wish');
    expect(find.text("I'll get this"), findsOneWidget, reason: 'Watch, unclaimed');
    expect(find.text("You're getting this"), findsOneWidget, reason: 'Boots, mine to get');
    expect(find.text('Perfume'), findsOneWidget);
    expect(find.text("Kofi removed 'Hat' — it's in your Ideas for Kofi."), findsOneWidget);
    expect(find.text('Your gifts for Kofi: ${formatPlanningMoney(5000, 'GHS')}'), findsOneWidget);
  });

  // Owner 2026-12-07: a divider above every wish, and below each section's
  // last: lines before the first, between, and after the last.
  testWidgets('dividers before the first wish, between, and after the last', (tester) async {
    await _pump(tester, _gateway());
    int lines(String key) => find
        .descendant(of: find.byKey(ValueKey(key)), matching: find.byType(AppDivider))
        .evaluate()
        .length;
    expect(lines('wish-w2'), 1, reason: "Watch: first in Kofi's wishes, a line above");
    expect(lines('wish-w3'), 2, reason: 'Boots: last, a line above and below');
    for (final only in ['wish-w0', 'wish-w1']) {
      expect(lines(only), 2, reason: '$only: alone, above and below');
    }
    // Right under the Ideas box: no line above (owner 2026-12-08).
    expect(lines('idea-d1'), 1, reason: 'idea-d1: alone, a line below only');
  });

  testWidgets('no total line when nothing is claimed or planned', (tester) async {
    await _pump(tester, _gateway(gifts: 0));
    expect(find.textContaining('Your gifts for'), findsNothing);
  });

  testWidgets("I'll get this claims the wish", (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _show(tester, find.text("I'll get this"));
    await tester.tap(find.text("I'll get this"));
    await tester.pumpAndSettle();
    expect(g.callsTo('claim_planning_wish').single, {'p_id': 'w2', 'p_on': true});
    expect(find.text("You're getting this"), findsNWidgets(2));
  });

  testWidgets('a claimed wish: Mark as given asks first', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _show(tester, find.byTooltip('Gift options'));
    await tester.tap(find.byTooltip('Gift options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as given'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as given?'), findsOneWidget);
    expect(find.text('Kofi will see it as received.'), findsOneWidget);
    expect(g.callsTo('give_planning_wish'), isEmpty, reason: 'nothing until confirmed');
    await tester.tap(find.text('Mark as given').last);
    await tester.pumpAndSettle();
    expect(g.callsTo('give_planning_wish').single, {'p_id': 'w3'});
    expect(find.text('You gave this'), findsOneWidget);
  });

  testWidgets('a claimed wish: Not getting it after all unclaims', (tester) async {
    final g2 = _gateway();
    await _pump(tester, g2);
    await _show(tester, find.byTooltip('Gift options'));
    await tester.tap(find.byTooltip('Gift options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not getting it after all'));
    await tester.pumpAndSettle();
    expect(g2.callsTo('claim_planning_wish').single, {'p_id': 'w3', 'p_on': false});
  });

  testWidgets('a wish to sort moves to me or to Kofi', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    expect(find.text("Move to Kofi's wishes"), findsOneWidget);
    await _show(tester, find.text('Move to my wishes'));
    await tester.tap(find.text('Move to my wishes'));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_wish_owner').single, {'p_id': 'w0', 'p_version': 1, 'p_owner': 'u-a'});
    expect(find.text('Ours — to sort'), findsNothing, reason: 'nothing left to sort');
  });

  testWidgets('a notice dismisses', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _show(tester, find.byTooltip('Dismiss'));
    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pumpAndSettle();
    expect(g.callsTo('dismiss_planning_wish_notice').single, {'p_id': 'n1'});
    expect(find.textContaining('Kofi removed'), findsNothing);
  });

  testWidgets('a template says wishes go in each plan', (tester) async {
    await _pump(tester, _gateway(template: true));
    expect(find.text('Wishes are added in each plan, not the template.'), findsOneWidget);
    expect(find.text("I'll get this"), findsNothing);
  });

  testWidgets('flag off: names only, nothing to act on; Insert has no Wishlist', (tester) async {
    await _pump(tester, _gateway(), r2: false);
    expect(find.text('Watch'), findsOneWidget);
    expect(find.text("I'll get this"), findsNothing);
    expect(find.text('Ideas for Kofi'), findsNothing);
    expect(find.text('Perfume'), findsNothing);
    expect(find.textContaining('Your gifts'), findsNothing);
    await tester.tap(find.text('Insert'));
    await tester.pumpAndSettle();
    expect(find.text('Dual clock'), findsOneWidget);
    expect(find.text('Wishlist'), findsNWidgets(1), reason: 'the block heading only, not a tool');
  });

  testWidgets('flag on: Insert offers Wishlist', (tester) async {
    await _pump(tester, _gateway());
    await tester.tap(find.text('Insert'));
    await tester.pumpAndSettle();
    expect(find.text('Wishlist'), findsNWidgets(2), reason: 'the heading and the tool');
  });

  testWidgets('200% text: no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, _gateway());
    await _show(tester, find.text('Your gifts for Kofi: ${formatPlanningMoney(5000, 'GHS')}'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('right-to-left lays out', (tester) async {
    await tester.pumpWidget(planningTestApp(
      _gateway(),
      const Directionality(textDirection: TextDirection.rtl, child: _screen),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text("Kofi's wishes"), findsOneWidget);
  });
}
