import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/purchases_identity.dart';
import '../data/purchases_sdk.dart';
import '../data/subscription_repository.dart';
import '../data/subscription_state.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => SubscriptionRepository.supabase(ref.watch(supabaseClientProvider)),
);

/// The signed-in person's plan; [SubscriptionState.disabled] when signed
/// out. Re-reads when the person changes.
final subscriptionStateProvider = FutureProvider.autoDispose<SubscriptionState>(
  (ref) async {
    final userId = ref.watch(currentUserProvider.select((u) => u?.id));
    if (userId == null) return SubscriptionState.disabled;
    return ref.watch(subscriptionRepositoryProvider).fetch();
  },
);

final subscriptionControllerProvider = Provider<SubscriptionController>(
  SubscriptionController.new,
);

class SubscriptionController {
  SubscriptionController(this._ref);
  final Ref _ref;

  /// After a purchase or restore: the server re-reads the caller from
  /// RevenueCat (a purchase whose webhook hasn't landed still shows), then
  /// the app re-reads the server's answer. A failed server refresh still
  /// re-reads (the webhook may have landed meanwhile) and then rethrows.
  Future<void> refresh() async {
    try {
      await _ref.read(subscriptionRepositoryProvider).refreshFromStore();
    } finally {
      _ref.invalidate(subscriptionStateProvider);
    }
  }

  /// Buys [p] once RevenueCat is logged in as this person (never under a
  /// previous or anonymous id). Bought or waiting on the store: the server
  /// re-syncs and the app re-reads. [changeFrom] is the caller's current
  /// product (Google Play replaces it, crediting the time left).
  Future<PurchaseOutcome> purchase(PlanPackage p, {String? changeFrom}) async {
    final PurchaseOutcome outcome;
    try {
      final sdk = _ref.read(purchasesSdkProvider);
      outcome = await _ref
          .read(purchasesIdentityProvider)
          .whileSignedIn(
            () => sdk.purchase(p, upgradeFromProductId: changeFrom),
          );
    } catch (e) {
      debugPrint('subscription_purchase_failed: ${e.runtimeType}');
      return PurchaseOutcome.failed;
    }
    if (outcome == PurchaseOutcome.purchased ||
        outcome == PurchaseOutcome.pending) {
      try {
        await refresh();
      } catch (e) {
        // The webhook still lands; the re-read above already ran.
        debugPrint('subscription_refresh_failed: ${e.runtimeType}');
      }
    }
    return outcome;
  }

  /// Restores this store account's purchases to this person; true when the
  /// server then shows a plan of their own. Throws when the store fails.
  Future<bool> restore() async {
    final sdk = _ref.read(purchasesSdkProvider);
    await _ref.read(purchasesIdentityProvider).whileSignedIn(sdk.restore);
    try {
      await refresh();
    } catch (e) {
      debugPrint('subscription_refresh_failed: ${e.runtimeType}');
    }
    final state = await _ref.read(subscriptionStateProvider.future);
    return state.mine != null;
  }
}
