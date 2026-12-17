/// Paywall copy (Subscriptions phase 2, exact). No urgency, no counters,
/// no guilt; the couple's chosen name, never "both of you".
///
/// Every line reads from the language files; each takes the person's
/// [AppLocalizations].
library;

import 'package:attune/i10n/generated/app_localizations.dart';

import '../data/subscription_products.dart';

String paywallCouplesTitle(AppLocalizations l) => l.subscriptions_couplesTitle;
String paywallSoloTitle(AppLocalizations l) => l.subscriptions_soloTitle;
String paywallCouplesWhat(AppLocalizations l) => l.subscriptions_couplesWhat;
String paywallCouplesCovers(AppLocalizations l, String couple) =>
    l.subscriptions_couplesCovers(couple);
String paywallSoloWhat(AppLocalizations l) => l.subscriptions_soloWhat;
String paywallSoloJustYou(AppLocalizations l, String couple) =>
    l.subscriptions_soloJustYou(couple);
String paywallTrialLine(AppLocalizations l, String date) =>
    l.subscriptions_trialLine(date);
String paywallAnnualPrice(AppLocalizations l, String price) =>
    l.subscriptions_annualPrice(price);
String paywallMonthlyPrice(AppLocalizations l, String price) =>
    l.subscriptions_monthlyPrice(price);
String paywallCoveredBy(AppLocalizations l, String name, String couple) =>
    l.subscriptions_coveredBy(name, couple);
String paywallUpgradeLine(AppLocalizations l) => l.subscriptions_upgradeLine;
String paywallUnavailable(AppLocalizations l) => l.subscriptions_unavailable;
String paywallLoadFailed(AppLocalizations l) => l.subscriptions_loadFailed;
String paywallRetry(AppLocalizations l) => l.subscriptions_retry;
String paywallRestore(AppLocalizations l) => l.subscriptions_restore;
String paywallTerms(AppLocalizations l) => l.subscriptions_terms;
String paywallPrivacy(AppLocalizations l) => l.subscriptions_privacy;
String paywallPurchased(AppLocalizations l) => l.subscriptions_purchased;
String paywallPending(AppLocalizations l) => l.subscriptions_pending;
String paywallFailed(AppLocalizations l) => l.subscriptions_failed;
String paywallRestored(AppLocalizations l) => l.subscriptions_restored;
String paywallNothingToRestore(AppLocalizations l) =>
    l.subscriptions_nothingToRestore;
String paywallRestoreFailed(AppLocalizations l) =>
    l.subscriptions_restoreFailed;

/// Shown instead of prices when the person already has this plan.
String paywallAlreadyHave(AppLocalizations l, PlanKind kind) =>
    kind == PlanKind.couples
        ? l.subscriptions_alreadyHaveCouples
        : l.subscriptions_alreadyHaveSolo;

/// The person's other plan is billed by the other store: it can't be
/// replaced from here, so they're told where to cancel it.
String paywallOtherStore(
  AppLocalizations l,
  PlanKind kind, {
  required bool play,
}) {
  final plan =
      kind == PlanKind.couples ? l.subscriptions_planCouples : l.subscriptions_planSolo;
  return play
      ? l.subscriptions_otherStorePlay(plan)
      : l.subscriptions_otherStoreApple(plan);
}
