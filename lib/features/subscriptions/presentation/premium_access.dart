import 'package:attune/features/subscriptions/data/premium_errors.dart';
import 'package:attune/features/subscriptions/data/subscription_state.dart';
import 'package:attune/features/subscriptions/presentation/paywall_sheet.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:attune/features/subscriptions/data/premium_errors.dart'
    show PremiumNeed, premiumNeedOf;

/// Game tones that need Couples to start (Spec §4.1); the light tones and
/// accepting a partner's game stay free.
const premiumGameTones = {'spicy', 'intimate'};

/// What this person may start, from the plan state. While the state is
/// loading or could not be read, everything is allowed and no marks show:
/// the server still has the last word on every start.
class PremiumAccess {
  const PremiumAccess._(this._state);

  final SubscriptionState? _state;

  bool allows(PremiumNeed need) {
    final s = _state;
    if (s == null || !s.enabled) return true;
    return switch (need) {
      PremiumNeed.couples => s.tier == PremiumTier.couples,
      PremiumNeed.solo => s.tier != PremiumTier.none,
    };
  }

  /// Whether the plan state has been read (a reload keeps the last one).
  bool get known => _state != null;

  /// Plus marks show only while subscriptions are on.
  bool get showMarks => _state?.enabled ?? false;

  /// Whether an entry needing [need] carries the Plus mark.
  bool shouldMark(PremiumNeed need) => showMarks && !allows(need);
}

final premiumAccessProvider = Provider.autoDispose<PremiumAccess>(
  (ref) => PremiumAccess._(ref.watch(subscriptionStateProvider).valueOrNull),
);

/// Before starting a premium thing: true when the plan allows it; otherwise
/// opens the paywall and answers whether the plan allows it once that
/// closes (a purchase in the sheet re-reads the state). Waits for the plan
/// state when it is still loading; a state that cannot be read allows the
/// start (the server still decides).
Future<bool> ensurePremium(
  BuildContext context,
  WidgetRef ref,
  PremiumNeed need,
) => _ensure(context, () => ref.read(subscriptionStateProvider.future), need);

/// [ensurePremium] for callers that hold a [ProviderContainer] rather than
/// a live `WidgetRef` (a menu action that runs after its route has gone).
Future<bool> ensurePremiumIn(
  BuildContext context,
  ProviderContainer container,
  PremiumNeed need,
) => _ensure(
  context,
  () => container.read(subscriptionStateProvider.future),
  need,
);

/// Whether the plan allows [need], waiting for the plan state when it is
/// still loading: for drawing a lock at the moment it is opened (the New
/// plan sheet). A state that cannot be read allows.
Future<bool> premiumAllows(WidgetRef ref, PremiumNeed need) async {
  try {
    return PremiumAccess._(
      await ref.read(subscriptionStateProvider.future),
    ).allows(need);
  } catch (_) {
    return true;
  }
}

/// True only when the plan state is already known and does not cover
/// [need]: for a synchronous opener that cannot wait. Unknown means no.
bool premiumKnownLocked(ProviderContainer container, PremiumNeed need) {
  try {
    final state = container.read(subscriptionStateProvider).valueOrNull;
    return state != null && !PremiumAccess._(state).allows(need);
  } catch (_) {
    return false;
  }
}

/// For a step that must not run on a guess (marking new insights seen):
/// null while the plan state is still loading; otherwise whether [need] is
/// allowed. A state that cannot be read allows, as everywhere else.
bool? premiumSettledAllows(ProviderContainer container, PremiumNeed need) {
  final AsyncValue<SubscriptionState> s;
  try {
    s = container.read(subscriptionStateProvider);
  } catch (_) {
    return true;
  }
  if (s.hasError) return true;
  final state = s.valueOrNull;
  if (state == null) return null;
  return PremiumAccess._(state).allows(need);
}

/// Opens the paywall for [need] (used where a start was refused).
Future<void> showPremiumPaywall(
  BuildContext context,
  PremiumNeed need,
) => showPaywallSheet(
  context,
  topic: need == PremiumNeed.couples ? PaywallTopic.couples : PaywallTopic.solo,
);

Future<bool> _ensure(
  BuildContext context,
  Future<SubscriptionState> Function() read,
  PremiumNeed need,
) async {
  final SubscriptionState state;
  try {
    state = await read();
  } catch (_) {
    return true;
  }
  if (PremiumAccess._(state).allows(need)) return true;
  if (!context.mounted) return false;
  await showPremiumPaywall(context, need);
  try {
    return PremiumAccess._(await read()).allows(need);
  } catch (_) {
    return false;
  }
}
