import 'package:attune/features/settings/widgets/delete_account_action.dart';
import 'package:attune/features/subscriptions/presentation/manage_subscription.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/subscription_harness.dart';

const _notice =
    "Deleting your account doesn't cancel your Couples plan — the store keeps charging until you cancel it.";

Future<List<Uri>> _open(WidgetTester tester, Map<String, dynamic> state) async {
  final opened = <Uri>[];
  final h = SubsHarness(state: state);
  await tester.pumpWidget(
    h.app(
      Scaffold(
        body: Builder(
          builder:
              (context) => TextButton(
                onPressed:
                    () => DeleteAccountAction.confirmAndDelete(
                      context,
                      deleteAccount: () async {},
                      clearSurfaces: () async {},
                    ),
                child: const Text('Open'),
              ),
        ),
      ),
      extra: [
        manageSubscriptionOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  expect(find.text('Delete your account?'), findsOneWidget);
  return opened;
}

void main() {
  testWidgets('notice_when_paying', (tester) async {
    final opened = await _open(
      tester,
      stateJson(tier: 'couples', source: 'own', mine: mineJson()),
    );
    expect(find.text(_notice), findsOneWidget);
    await tester.ensureVisible(find.text('Manage subscription'));
    await tester.tap(find.text('Manage subscription'));
    await tester.pumpAndSettle();
    expect(opened, hasLength(1));
    expect(find.text('Delete your account?'), findsOneWidget, reason: 'stays');
  });

  testWidgets('no_notice_when_not_paying', (tester) async {
    await _open(
      tester,
      stateJson(
        tier: 'couples',
        source: 'partner',
        covered: true,
        covererName: 'Ama',
      ),
    );
    expect(find.textContaining("doesn't cancel"), findsNothing);
    expect(find.text('Manage subscription'), findsNothing);
  });

  testWidgets('no_notice_when_disabled', (tester) async {
    await _open(
      tester,
      stateJson(enabled: false, tier: 'couples', mine: mineJson()),
    );
    expect(find.textContaining("doesn't cancel"), findsNothing);
  });
}
