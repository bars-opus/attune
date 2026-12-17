import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/purchases_identity.dart';
import '../data/subscription_state.dart';

const _appStoreManage = 'https://apps.apple.com/account/subscriptions';
const _playManage = 'https://play.google.com/store/account/subscriptions';

/// The store this device buys from, in RevenueCat's naming.
final deviceStoreProvider = Provider<String>(
  (_) =>
      defaultTargetPlatform == TargetPlatform.android
          ? 'PLAY_STORE'
          : 'APP_STORE',
);

/// Opens a store page outside the app; overridden in tests.
final manageSubscriptionOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (_) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// "Manage in the App Store" / "Manage in Google Play", by where it was bought.
String manageLabel(AppLocalizations l, MyPlan mine) =>
    mine.isPlayStore
        ? l.subscriptions_manageGooglePlay
        : l.subscriptions_manageAppStore;

/// Attune can't cancel a store subscription; this opens the store's own
/// page (RevenueCat's link for this account, else the store's general one).
Future<bool> openManageSubscription(WidgetRef ref, MyPlan? mine) async {
  String? url;
  try {
    // RevenueCat's link points at this device's store: a plan bought in
    // the other store goes to that store's own page instead.
    final sameStore =
        mine == null || mine.store == ref.read(deviceStoreProvider);
    if (sameStore && ref.read(purchasesIdentityProvider).available) {
      url = await ref.read(purchasesSdkProvider).managementUrl();
    }
  } catch (e) {
    debugPrint('manage_url_failed: ${e.runtimeType}');
  }
  url ??=
      mine?.isPlayStore == true ||
              (mine == null && defaultTargetPlatform == TargetPlatform.android)
          ? _playManage
          : _appStoreManage;
  return ref.read(manageSubscriptionOpenerProvider)(Uri.parse(url));
}
