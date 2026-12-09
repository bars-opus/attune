/// The four store products Attune sells (Spec §3). The owner creates them
/// in App Store Connect and Google Play with exactly these ids.
library;

enum PlanKind { solo, couples }

enum PlanPeriod { monthly, annual }

const soloMonthlyId = 'attune_solo_monthly';
const soloAnnualId = 'attune_solo_annual';
const couplesMonthlyId = 'attune_couples_monthly';
const couplesAnnualId = 'attune_couples_annual';

const subscriptionProductIds = <String>[
  soloMonthlyId,
  soloAnnualId,
  couplesMonthlyId,
  couplesAnnualId,
];

/// Google Play reports a subscription as "productId:basePlanId".
String _baseId(String productId) => productId.split(':').first;

PlanKind? kindOf(String productId) => switch (_baseId(productId)) {
  soloMonthlyId || soloAnnualId => PlanKind.solo,
  couplesMonthlyId || couplesAnnualId => PlanKind.couples,
  _ => null,
};

PlanPeriod? periodOf(String productId) => switch (_baseId(productId)) {
  soloMonthlyId || couplesMonthlyId => PlanPeriod.monthly,
  soloAnnualId || couplesAnnualId => PlanPeriod.annual,
  _ => null,
};
