/// Paywall copy (Subscriptions phase 2, exact). No urgency, no counters,
/// no guilt; the couple's chosen name, never "both of you".
library;

import '../data/subscription_products.dart';

const paywallCouplesTitle = 'Go deeper together';
const paywallSoloTitle = 'More for you';
const paywallCouplesWhat =
    '36 Questions, AI insights and sessions, Pulse history, more packs';
String paywallCouplesCovers(String couple) => 'One plan covers $couple';
const paywallSoloWhat = 'Journal reflections and your own Pulse history';
String paywallSoloJustYou(String couple) =>
    'Just for you — $couple features need Couples';
String paywallTrialLine(String date) =>
    "You're on your free month until $date. Subscribing now starts your plan today.";
String paywallAnnualPrice(String price) => '$price / year';
String paywallMonthlyPrice(String price) => '$price / month';
String paywallCoveredBy(String name, String couple) =>
    '$name already covers $couple.';
const paywallUpgradeLine = 'Your Solo time left counts toward it.';
const paywallUnavailable = "Plans aren't available on this build.";
const paywallLoadFailed = "Plans couldn't load. Try again in a moment.";
const paywallRetry = 'Try again';
const paywallRestore = 'Restore purchases';
const paywallTerms = 'Terms';
const paywallPrivacy = 'Privacy';
const paywallPurchased = "You're all set.";
const paywallPending = "We'll unlock it as soon as the store confirms.";
const paywallFailed =
    "That didn't go through. If you were charged, it will show here shortly.";
const paywallRestored = 'Restored.';
const paywallNothingToRestore = 'No purchases found for this account.';
const paywallRestoreFailed =
    "Couldn't restore right now. Try again in a moment.";

/// Shown instead of prices when the person already has this plan.
String paywallAlreadyHave(PlanKind kind) =>
    kind == PlanKind.couples
        ? 'You already have Couples.'
        : 'You already have Solo.';

/// The person's other plan is billed by the other store: it can't be
/// replaced from here, so they're told where to cancel it.
String paywallOtherStore(PlanKind kind, {required bool play}) =>
    "Your ${kind == PlanKind.couples ? 'Couples' : 'Solo'} plan is billed by "
    "${play ? 'Google Play' : 'the App Store'}. Cancel it there so you don't pay for both.";
