import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/subscriptions/presentation/manage_subscription.dart';
import 'package:attune/features/subscriptions/presentation/plan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/subscription_harness.dart';

const _end = '2027-01-05T10:00:00Z';
String _date(String iso) => MyDateFormat.toDate(DateTime.parse(iso).toLocal());

/// The Plan row's subtitle, or 'hidden' when no row is built.
class _Row extends ConsumerWidget {
  const _Row();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = planSetting(context, ref);
    return Scaffold(
      body: Text(row == null ? 'hidden' : 'row: ${row.subtitle}'),
    );
  }
}

Future<SubsHarness> _screen(
  WidgetTester tester,
  Map<String, dynamic> state, {
  List<Uri>? opened,
}) async {
  final h = SubsHarness(state: state);
  await tester.pumpWidget(
    h.app(
      const PlanScreen(),
      extra: [
        manageSubscriptionOpenerProvider.overrideWithValue((uri) async {
          opened?.add(uri);
          return true;
        }),
      ],
    ),
  );
  await tester.pumpAndSettle();
  return h;
}

Future<void> _row(WidgetTester tester, Map<String, dynamic> state) async {
  await tester.pumpWidget(SubsHarness(state: state).app(const _Row()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('plan_row_hidden_when_disabled', (tester) async {
    await _row(tester, stateJson(enabled: false, tier: 'couples'));
    expect(find.text('hidden'), findsOneWidget);
  });

  testWidgets('row_subtitles', (tester) async {
    await _row(tester, stateJson());
    expect(find.text('row: Free'), findsOneWidget);
    await _row(
      tester,
      stateJson(
        tier: 'solo',
        source: 'own',
        mine: mineJson(entitlement: 'solo', productId: 'attune_solo_annual'),
      ),
    );
    expect(find.text('row: Solo'), findsOneWidget);
    await _row(
      tester,
      stateJson(tier: 'couples', source: 'own', mine: mineJson()),
    );
    expect(find.text('row: Couples'), findsOneWidget);
    await _row(
      tester,
      stateJson(tier: 'couples', source: 'trial', trialEndsAt: _end),
    );
    expect(
      find.text('row: Couples — free month until ${_date(_end)}'),
      findsOneWidget,
    );
    await _row(
      tester,
      stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
      ),
    );
    expect(find.text('row: Couples — covered by Ama'), findsOneWidget);
  });

  testWidgets('free_state', (tester) async {
    await _screen(tester, stateJson());
    expect(find.text("You're on the free plan."), findsOneWidget);
    expect(find.text('See plans'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);
    await tester.tap(find.text('See plans'));
    await tester.pumpAndSettle();
    expect(find.text('Go deeper together'), findsOneWidget);
  });

  testWidgets('unlinked_free_sees_solo_plans', (tester) async {
    await _screen(tester, stateJson(relationshipId: null));
    await tester.tap(find.text('See plans'));
    await tester.pumpAndSettle();
    expect(find.text('More for you'), findsOneWidget);
  });

  testWidgets('trial_state_date', (tester) async {
    await _screen(
      tester,
      stateJson(tier: 'couples', source: 'trial', trialEndsAt: _end),
    );
    expect(
      find.text('Your free month runs until ${_date(_end)}.'),
      findsOneWidget,
    );
    expect(find.text('See plans'), findsOneWidget);
  });

  testWidgets('own_renews_and_manage', (tester) async {
    final opened = <Uri>[];
    await _screen(
      tester,
      stateJson(
        tier: 'couples',
        source: 'own',
        mine: mineJson(expiresAt: '2027-12-01T00:00:00Z'),
      ),
      opened: opened,
    );
    expect(find.text('Couples — yearly'), findsOneWidget);
    expect(
      find.text('Renews on ${_date('2027-12-01T00:00:00Z')}'),
      findsOneWidget,
    );
    expect(find.text('Restore purchases'), findsOneWidget);
    await tester.tap(find.text('Manage in the App Store'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://apps.apple.com/account/subscriptions')]);
  });

  testWidgets('own_ends_on_play', (tester) async {
    await _screen(
      tester,
      stateJson(
        tier: 'solo',
        source: 'own',
        mine: mineJson(
          entitlement: 'solo',
          productId: 'attune_solo_monthly',
          store: 'PLAY_STORE',
          willRenew: false,
        ),
      ),
    );
    expect(find.text('Solo — monthly'), findsOneWidget);
    expect(
      find.text('Ends on ${_date('2027-12-01T00:00:00Z')}'),
      findsOneWidget,
    );
    expect(find.text('Manage in Google Play'), findsOneWidget);
  });

  testWidgets('billing_issue_payer_only', (tester) async {
    await _screen(
      tester,
      stateJson(
        tier: 'couples',
        source: 'own',
        mine: mineJson(billingIssue: true),
      ),
    );
    const msg =
        "There's a problem with your payment. Your plan stays on while the store retries.";
    expect(find.text(msg), findsOneWidget);
    expect(find.text('Manage in the App Store'), findsOneWidget);
    // The covered partner never hears about the payer's billing.
    await _screen(
      tester,
      stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
      ),
    );
    expect(find.text(msg), findsNothing);
  });

  testWidgets('covered_partner_sees_no_buy', (tester) async {
    await _screen(
      tester,
      stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
      ),
    );
    expect(find.text("Ama's plan covers The Harolds."), findsOneWidget);
    expect(find.text('See plans'), findsNothing);
    expect(find.textContaining(r'$'), findsNothing);
    expect(find.textContaining('Manage in'), findsNothing);
  });

  testWidgets('redundant_notice_has_manage_link', (tester) async {
    final opened = <Uri>[];
    await _screen(
      tester,
      stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
        redundant: true,
        mine: mineJson(),
      ),
      opened: opened,
    );
    expect(
      find.text(
        "Ama's plan already covers The Harolds, so yours isn't needed right now. "
        "Attune can't cancel it for you — you can in your store settings. "
        "The time already paid can't be refunded by Attune.",
      ),
      findsOneWidget,
    );
    expect(find.text('See plans'), findsNothing);
    await tester.tap(find.text('Manage in the App Store'));
    await tester.pumpAndSettle();
    expect(opened, hasLength(1));
  });

  testWidgets('paused_line', (tester) async {
    await _screen(
      tester,
      stateJson(tier: 'couples', source: 'own', paused: true, mine: mineJson()),
    );
    expect(find.text('Paused — your plan is still active.'), findsOneWidget);
  });

  testWidgets('after_ending_switch_to_solo', (tester) async {
    await _screen(
      tester,
      stateJson(
        tier: 'solo',
        source: 'own',
        relationshipId: null,
        mine: mineJson(),
      ),
    );
    expect(
      find.text(
        'Your Couples plan is for two. You can switch to Solo or cancel in your store settings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Manage in the App Store'), findsOneWidget);
    await tester.tap(find.text('Switch to Solo'));
    await tester.pumpAndSettle();
    expect(find.text('More for you'), findsOneWidget);
  });

  testWidgets('restore_from_plan_screen', (tester) async {
    final h = await _screen(tester, stateJson());
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();
    expect(h.sdk.calls, contains('restore'));
    expect(find.text('No purchases found for this account.'), findsOneWidget);
  });

  testWidgets('large_text_no_overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _screen(
      tester,
      stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
        redundant: true,
        paused: true,
        mine: mineJson(billingIssue: true),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
