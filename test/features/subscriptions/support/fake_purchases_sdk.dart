import 'dart:async';

import 'package:attune/features/subscriptions/data/purchases_sdk.dart';

/// Records every call; outcomes and packages are set by the test.
class FakePurchasesSdk implements PurchasesSdk {
  final calls = <String>[];
  final logins = <String>[];
  int logouts = 0;
  bool _configured = false;
  String? _current;

  List<PlanPackage> nextPackages = const [];
  Object? packagesError;
  PurchaseOutcome nextOutcome = PurchaseOutcome.purchased;
  String? lastUpgradeFrom;
  PlanPackage? lastPurchased;
  String? management = 'https://apps.apple.com/account/subscriptions';

  /// When set, logIn waits for it (to prove purchases wait for login).
  Completer<void>? loginGate;

  /// When set, purchase waits for it (a store sheet still open).
  Completer<void>? purchaseGate;

  @override
  bool get configured => _configured;

  @override
  Future<void> configure(String apiKey) async {
    calls.add('configure');
    _configured = true;
  }

  @override
  Future<void> logIn(String appUserId) async {
    calls.add('logIn:$appUserId');
    if (loginGate != null) await loginGate!.future;
    logins.add(appUserId);
    _current = appUserId;
  }

  @override
  Future<void> logOut() async {
    calls.add('logOut');
    logouts++;
    _current = null;
  }

  @override
  Future<String?> currentAppUserId() async => _current;

  @override
  Future<List<PlanPackage>> packages() async {
    calls.add('packages');
    if (packagesError != null) throw packagesError!;
    return nextPackages;
  }

  @override
  Future<PurchaseOutcome> purchase(
    PlanPackage p, {
    String? upgradeFromProductId,
  }) async {
    calls.add('purchase:${p.productId}');
    if (purchaseGate != null) await purchaseGate!.future;
    calls.add('purchased:${p.productId}');
    lastPurchased = p;
    lastUpgradeFrom = upgradeFromProductId;
    return nextOutcome;
  }

  @override
  Future<void> restore() async => calls.add('restore');

  @override
  Future<String?> managementUrl() async => management;
}
