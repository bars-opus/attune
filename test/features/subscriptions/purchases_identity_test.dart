import 'dart:async';

import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/subscriptions/data/purchases_identity.dart';
import 'package:attune/features/subscriptions/data/subscription_products.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:attune/features/subscriptions/data/purchases_sdk.dart';

import 'support/fake_purchases_sdk.dart';

const fourPackagesForIdentity = [
  PlanPackage(
    productId: 'attune_couples_annual',
    priceString: r'\$69.99',
    kind: PlanKind.couples,
    period: PlanPeriod.annual,
  ),
];

User _user(String id, {String? updatedAt}) => User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-10-01T00:00:00Z',
  updatedAt: updatedAt,
);

final _userState = StateProvider<User?>((_) => null);

({ProviderContainer container, FakePurchasesSdk sdk}) _setUp({
  User? user,
  String? apiKey = 'appl_test',
}) {
  final sdk = FakePurchasesSdk();
  final container = ProviderContainer(
    overrides: [
      _userState.overrideWith((_) => user),
      currentUserProvider.overrideWith((ref) => ref.watch(_userState)),
      purchasesSdkProvider.overrideWithValue(sdk),
      purchasesApiKeyProvider.overrideWithValue(apiKey),
    ],
  );
  addTearDown(container.dispose);
  return (container: container, sdk: sdk);
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('login_follows_user', () async {
    final s = _setUp(user: _user('A'));
    s.container.read(purchasesIdentityProvider);
    await _settle();
    expect(s.sdk.logins, ['A']);

    s.container.read(_userState.notifier).state = _user('B');
    await _settle();
    expect(s.sdk.logins, ['A', 'B']);

    // A token refresh re-emits the same person: no second logIn.
    s.container.read(_userState.notifier).state = _user(
      'B',
      updatedAt: '2026-10-02T00:00:00Z',
    );
    await _settle();
    expect(s.sdk.logins, ['A', 'B']);
  });

  test('logout_on_sign_out', () async {
    final s = _setUp(user: _user('A'));
    s.container.read(purchasesIdentityProvider);
    await _settle();
    s.container.read(_userState.notifier).state = null;
    await _settle();
    expect(s.sdk.logouts, 1);
    s.container.read(_userState.notifier).state = null;
    await _settle();
    expect(s.sdk.logouts, 1);
  });

  test('no_key_never_configures', () async {
    final s = _setUp(user: _user('A'), apiKey: null);
    final identity = s.container.read(purchasesIdentityProvider);
    await _settle();
    expect(s.sdk.calls, isEmpty);
    expect(identity.available, isFalse);
  });

  test('ready_completes_after_login', () async {
    final s = _setUp(user: _user('A'));
    s.sdk.loginGate = Completer<void>();
    final identity = s.container.read(purchasesIdentityProvider);
    var done = false;
    identity.ready.then((_) => done = true);
    await _settle();
    expect(done, isFalse);
    s.sdk.loginGate!.complete();
    await _settle();
    await _settle();
    expect(done, isTrue);
    expect(s.sdk.logins, ['A']);
  });

  test('purchase_holds_identity_changes', () async {
    final s = _setUp(user: _user('A'));
    final identity = s.container.read(purchasesIdentityProvider);
    await _settle();
    s.sdk.purchaseGate = Completer<void>();
    final buying = identity.whileSignedIn(
      () => s.sdk.purchase(fourPackagesForIdentity.first),
    );
    await _settle();
    // Signed out while the store sheet is open: the logOut waits.
    s.container.read(_userState.notifier).state = _user('B');
    await _settle();
    expect(s.sdk.logins, ['A']);
    s.sdk.purchaseGate!.complete();
    await buying;
    await _settle();
    final purchased = s.sdk.calls.indexOf('purchased:attune_couples_annual');
    final loginB = s.sdk.calls.indexOf('logIn:B');
    expect(purchased, greaterThan(-1));
    expect(loginB, greaterThan(purchased));
  });

  test('switched_before_start_refuses', () async {
    final s = _setUp(user: _user('A'));
    final identity = s.container.read(purchasesIdentityProvider);
    await _settle();
    s.sdk.loginGate = Completer<void>();
    s.container.read(_userState.notifier).state = _user('B');
    await _settle(); // the switch is seen; B's login is still in flight
    final buying = identity.whileSignedIn(
      () => s.sdk.purchase(fourPackagesForIdentity.first),
      expectedUserId: 'A',
    );
    s.sdk.loginGate!.complete();
    await expectLater(buying, throwsStateError);
    expect(s.sdk.calls.where((c) => c.startsWith('purchase')), isEmpty);
  });

  test('signed_out_refuses', () async {
    final s = _setUp(user: _user('A'));
    final identity = s.container.read(purchasesIdentityProvider);
    await _settle();
    s.container.read(_userState.notifier).state = null;
    await _settle();
    await expectLater(identity.ready, throwsStateError);
    await expectLater(identity.whileSignedIn(() async => 1), throwsStateError);
  });

  test('product_mapping', () {
    expect(kindOf('attune_solo_monthly'), PlanKind.solo);
    expect(periodOf('attune_solo_monthly'), PlanPeriod.monthly);
    expect(kindOf('attune_solo_annual'), PlanKind.solo);
    expect(periodOf('attune_solo_annual'), PlanPeriod.annual);
    expect(kindOf('attune_couples_monthly'), PlanKind.couples);
    expect(periodOf('attune_couples_monthly'), PlanPeriod.monthly);
    expect(kindOf('attune_couples_annual'), PlanKind.couples);
    expect(periodOf('attune_couples_annual'), PlanPeriod.annual);
    // Google Play reports "product:base-plan".
    expect(kindOf('attune_couples_annual:annual'), PlanKind.couples);
    expect(kindOf('something_else'), isNull);
    expect(periodOf('something_else'), isNull);
    expect(subscriptionProductIds, hasLength(4));
  });
}
