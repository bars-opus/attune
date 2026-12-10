import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/subscriptions/data/purchases_sdk.dart';
import 'package:attune/features/subscriptions/presentation/paywall_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/subscription_harness.dart';

Widget _host(PaywallTopic topic) => Scaffold(
  body: Builder(
    builder:
        (context) => Center(
          child: TextButton(
            onPressed: () => showPaywallSheet(context, topic: topic),
            child: const Text('Open'),
          ),
        ),
  ),
);

Future<void> _open(
  WidgetTester tester,
  SubsHarness h, {
  PaywallTopic topic = PaywallTopic.couples,
  String? apiKey = 'appl_test',
  bool settle = true,
}) async {
  await tester.pumpWidget(h.app(_host(topic), apiKey: apiKey));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows_annual_first', (tester) async {
    final h = SubsHarness();
    await _open(tester, h);
    expect(find.text('Go deeper together'), findsOneWidget);
    final annual = find.text(r'$69.99 / year');
    final monthly = find.text(r'$9.99 / month');
    expect(annual, findsOneWidget);
    expect(monthly, findsOneWidget);
    expect(
      find.ancestor(of: annual, matching: find.byType(FlowPrimaryButton)),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: monthly, matching: find.byType(FlowSecondaryButton)),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(annual).dy,
      lessThan(tester.getTopLeft(monthly).dy),
    );
    expect(find.textContaining(r'$3.99'), findsNothing);
    expect(find.text('Restore purchases'), findsOneWidget);
    expect(find.text('Terms'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
  });

  testWidgets('couples_line_uses_couple_name', (tester) async {
    final h = SubsHarness();
    await _open(tester, h);
    expect(
      find.text(
        '36 Questions, AI insights and sessions, Pulse history, more packs',
      ),
      findsOneWidget,
    );
    expect(find.text('One plan covers The Harolds'), findsOneWidget);
  });

  testWidgets('no_relationship_omits_cover_line', (tester) async {
    final h = SubsHarness(state: stateJson(relationshipId: null));
    await _open(tester, h);
    expect(find.textContaining('One plan covers'), findsNothing);
  });

  testWidgets('solo_lines', (tester) async {
    final h = SubsHarness();
    await _open(tester, h, topic: PaywallTopic.solo);
    expect(find.text('More for you'), findsOneWidget);
    expect(
      find.text('Journal reflections and your own Pulse history'),
      findsOneWidget,
    );
    expect(
      find.text('Just for you — The Harolds features need Couples'),
      findsOneWidget,
    );
    expect(find.text(r'$29.99 / year'), findsOneWidget);
    expect(find.text(r'$3.99 / month'), findsOneWidget);
    expect(find.textContaining(r'$69.99'), findsNothing);
  });

  testWidgets('trial_line_with_date', (tester) async {
    const end = '2027-01-05T10:00:00Z';
    final h = SubsHarness(
      state: stateJson(tier: 'couples', source: 'trial', trialEndsAt: end),
    );
    await _open(tester, h);
    final date = MyDateFormat.toDate(DateTime.parse(end).toLocal());
    expect(
      find.text(
        "You're on your free month until $date. Subscribing now starts your plan today.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('covered_partner_sees_no_buy', (tester) async {
    final h = SubsHarness(
      state: stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
      ),
    );
    await _open(tester, h);
    expect(find.text('Ama already covers The Harolds.'), findsOneWidget);
    expect(find.textContaining('/ year'), findsNothing);
    expect(find.textContaining('/ month'), findsNothing);
    expect(find.byType(FlowPrimaryButton), findsNothing);
  });

  testWidgets('upgrade_passes_old_product', (tester) async {
    final h = SubsHarness(
      state: stateJson(
        tier: 'solo',
        source: 'own',
        upgradeOffer: true,
        mine: mineJson(entitlement: 'solo', productId: 'attune_solo_monthly'),
      ),
    );
    await _open(tester, h);
    expect(find.text('Your Solo time left counts toward it.'), findsOneWidget);
    await _tap(tester, find.text(r'$69.99 / year'));
    expect(h.sdk.lastPurchased!.productId, 'attune_couples_annual');
    expect(h.sdk.lastUpgradeFrom, 'attune_solo_monthly');
  });

  testWidgets('cross_store_plan_is_not_replaced', (tester) async {
    final h = SubsHarness(
      state: stateJson(
        tier: 'solo',
        source: 'own',
        upgradeOffer: true,
        mine: mineJson(
          entitlement: 'solo',
          productId: 'attune_solo_monthly',
          store: 'PLAY_STORE',
        ),
      ),
    );
    await _open(tester, h);
    expect(find.text('Your Solo time left counts toward it.'), findsNothing);
    expect(
      find.text(
        "Your Solo plan is billed by Google Play. Cancel it there so you don't pay for both.",
      ),
      findsOneWidget,
    );
    expect(find.text('Manage in Google Play'), findsOneWidget);
    await _tap(tester, find.text(r'$69.99 / year'));
    expect(h.sdk.lastPurchased!.productId, 'attune_couples_annual');
    expect(h.sdk.lastUpgradeFrom, isNull);
  });

  testWidgets('purchase_waits_for_login', (tester) async {
    final h = SubsHarness();
    h.sdk.loginGate = Completer<void>();
    await _open(tester, h, settle: false);
    final annual = find.text(r'$69.99 / year');
    expect(annual, findsOneWidget, reason: 'prices load once configured');
    await tester.tap(annual);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(h.sdk.calls.where((c) => c.startsWith('purchase')), isEmpty);
    h.sdk.loginGate!.complete();
    await tester.pumpAndSettle();
    final login = h.sdk.calls.indexOf('logIn:u-a');
    final buy = h.sdk.calls.indexOf('purchase:attune_couples_annual');
    expect(buy, greaterThan(login));
    expect(h.sdk.logins, ['u-a']);
  });

  testWidgets('purchase_then_refresh_then_reread', (tester) async {
    final h = SubsHarness();
    h.stateAfterRefresh = stateJson(
      tier: 'couples',
      source: 'own',
      mine: mineJson(),
    );
    await _open(tester, h);
    expect(h.log, ['read']);
    await _tap(tester, find.text(r'$69.99 / year'));
    expect(h.log, ['read', 'refresh', 'read']);
    expect(find.text('Go deeper together'), findsNothing, reason: 'closed');
    expect(find.text("You're all set."), findsOneWidget);
  });

  testWidgets('pending_purchase_message', (tester) async {
    final h = SubsHarness();
    h.sdk.nextOutcome = PurchaseOutcome.pending;
    await _open(tester, h);
    await _tap(tester, find.text(r'$9.99 / month'));
    expect(h.refreshes, 1);
    expect(
      find.text("We'll unlock it as soon as the store confirms."),
      findsOneWidget,
    );
  });

  testWidgets('cancelled_purchase_is_quiet', (tester) async {
    final h = SubsHarness();
    h.sdk.nextOutcome = PurchaseOutcome.cancelled;
    await _open(tester, h);
    await _tap(tester, find.text(r'$69.99 / year'));
    expect(
      find.text('Go deeper together'),
      findsOneWidget,
      reason: 'stays open',
    );
    expect(find.textContaining("didn't go through"), findsNothing);
    expect(h.refreshes, 0);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('failed_purchase_message', (tester) async {
    final h = SubsHarness();
    h.sdk.nextOutcome = PurchaseOutcome.failed;
    await _open(tester, h);
    await _tap(tester, find.text(r'$69.99 / year'));
    expect(
      find.text(
        "That didn't go through. If you were charged, it will show here shortly.",
      ),
      findsOneWidget,
    );
    expect(find.text('Go deeper together'), findsOneWidget);
    expect(h.refreshes, 0);
  });

  testWidgets('restore_none_found', (tester) async {
    final h = SubsHarness();
    await _open(tester, h);
    await _tap(tester, find.text('Restore purchases'));
    expect(h.sdk.calls, contains('restore'));
    expect(h.log, ['read', 'refresh', 'read']);
    expect(find.text('No purchases found for this account.'), findsOneWidget);
  });

  testWidgets('restore_found', (tester) async {
    final h = SubsHarness();
    h.stateAfterRefresh = stateJson(
      tier: 'solo',
      source: 'own',
      mine: mineJson(entitlement: 'solo', productId: 'attune_solo_annual'),
    );
    await _open(tester, h);
    await _tap(tester, find.text('Restore purchases'));
    expect(find.text('Restored.'), findsOneWidget);
  });

  testWidgets('unconfigured_message', (tester) async {
    final h = SubsHarness();
    await _open(tester, h, apiKey: null);
    expect(find.text("Plans aren't available on this build."), findsOneWidget);
    expect(find.textContaining('/ year'), findsNothing);
    expect(h.sdk.calls, isEmpty);
  });

  testWidgets('packages_failed_retry', (tester) async {
    final h = SubsHarness();
    h.sdk.packagesError = Exception('offline');
    await _open(tester, h);
    expect(
      find.text("Plans couldn't load. Try again in a moment."),
      findsOneWidget,
    );
    h.sdk.packagesError = null;
    await _tap(tester, find.text('Try again'));
    expect(find.text(r'$69.99 / year'), findsOneWidget);
  });

  testWidgets('large_text_no_overflow', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = SubsHarness(
      state: stateJson(
        tier: 'solo',
        source: 'own',
        upgradeOffer: true,
        trialEndsAt: '2027-01-05T10:00:00Z',
        mine: mineJson(entitlement: 'solo', productId: 'attune_solo_monthly'),
      ),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(h.app(_host(PaywallTopic.couples)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final scale = MediaQuery.textScalerOf(
      tester.element(find.text(r'$69.99 / year')),
    ).scale(10);
    expect(scale, greaterThan(15), reason: 'large text really applied');
  });
}
