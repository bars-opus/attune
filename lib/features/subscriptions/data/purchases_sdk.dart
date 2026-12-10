import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'subscription_products.dart';

export 'subscription_products.dart' show PlanKind, PlanPeriod;

/// One store product the paywall can sell.
class PlanPackage {
  const PlanPackage({
    required this.productId,
    required this.priceString,
    required this.kind,
    required this.period,
    this.raw,
  });

  /// The product id without any Google base-plan suffix.
  final String productId;
  final String priceString;
  final PlanKind kind;
  final PlanPeriod period;

  /// The SDK's own product object; only [RevenueCatPurchasesSdk] reads it.
  final Object? raw;
}

enum PurchaseOutcome { purchased, cancelled, pending, failed }

/// The slice of RevenueCat Attune uses, behind an interface so the app can
/// be tested without the plugin's channels (the PushSdk pattern). The app
/// never decides entitlement from this: the server's my_subscription_state
/// is the only truth shown.
abstract class PurchasesSdk {
  bool get configured;
  Future<void> configure(String apiKey);
  Future<void> logIn(String appUserId);
  Future<void> logOut();
  Future<String?> currentAppUserId();
  Future<List<PlanPackage>> packages();
  Future<PurchaseOutcome> purchase(
    PlanPackage p, {
    String? upgradeFromProductId,
  });
  Future<void> restore();
  Future<String?> managementUrl();
}

/// Every purchases_flutter call lives here.
class RevenueCatPurchasesSdk implements PurchasesSdk {
  bool _configured = false;

  @override
  bool get configured => _configured;

  @override
  Future<void> configure(String apiKey) async {
    if (_configured) return;
    await Purchases.configure(PurchasesConfiguration(apiKey));
    _configured = true;
  }

  @override
  Future<void> logIn(String appUserId) => Purchases.logIn(appUserId);

  @override
  Future<void> logOut() async {
    // Logging out an anonymous RevenueCat user throws; nothing to undo then.
    if (await Purchases.isAnonymous) return;
    await Purchases.logOut();
  }

  @override
  Future<String?> currentAppUserId() async => Purchases.appUserID;

  @override
  Future<List<PlanPackage>> packages() async {
    final products = await Purchases.getProducts(subscriptionProductIds);
    final out = <PlanPackage>[];
    for (final p in products) {
      final kind = kindOf(p.identifier);
      final period = periodOf(p.identifier);
      if (kind == null || period == null) continue;
      out.add(
        PlanPackage(
          productId: p.identifier.split(':').first,
          priceString: p.priceString,
          kind: kind,
          period: period,
          raw: p,
        ),
      );
    }
    return out;
  }

  @override
  Future<PurchaseOutcome> purchase(
    PlanPackage p, {
    String? upgradeFromProductId,
  }) async {
    final product = p.raw;
    if (product is! StoreProduct) return PurchaseOutcome.failed;
    try {
      await Purchases.purchase(
        PurchaseParams.storeProduct(
          product,
          // Android only (iOS upgrades within one subscription group on
          // its own): the Solo time left is credited to Couples (Spec §3).
          productChangeInfo:
              upgradeFromProductId == null
                  ? null
                  : StoreProductChangeInfo(
                    upgradeFromProductId,
                    replacementMode: StoreReplacementMode.withTimeProration,
                  ),
        ),
      );
      return PurchaseOutcome.purchased;
    } on PlatformException catch (e) {
      return switch (PurchasesErrorHelper.getErrorCode(e)) {
        PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
        PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
        _ => PurchaseOutcome.failed,
      };
    }
  }

  @override
  Future<void> restore() async {
    await Purchases.restorePurchases();
  }

  @override
  Future<String?> managementUrl() async =>
      (await Purchases.getCustomerInfo()).managementURL;
}
