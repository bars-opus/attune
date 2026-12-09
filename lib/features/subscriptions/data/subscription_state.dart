import 'package:flutter/foundation.dart';

import 'subscription_products.dart';

enum PremiumTier { none, solo, couples }

enum PlanSource { own, partner, trial }

/// The caller's own store plan, as the server last synced it.
class MyPlan {
  const MyPlan({
    required this.entitlement,
    required this.productId,
    required this.store,
    this.expiresAt,
    this.willRenew = true,
    this.billingIssue = false,
    this.inGrace = false,
  });

  final PlanKind entitlement;
  final String productId;

  /// RevenueCat's store name: APP_STORE, PLAY_STORE, …
  final String store;
  final DateTime? expiresAt;
  final bool willRenew;
  final bool billingIssue;
  final bool inGrace;

  bool get isPlayStore => store == 'PLAY_STORE';

  static MyPlan? _fromJson(Object? raw) {
    if (raw is! Map) return null;
    final kind = switch (raw['entitlement']) {
      'solo' => PlanKind.solo,
      'couples' => PlanKind.couples,
      _ => null,
    };
    final productId = raw['product_id'];
    if (kind == null || productId is! String) return null;
    return MyPlan(
      entitlement: kind,
      productId: productId,
      store: raw['store'] is String ? raw['store'] as String : 'UNKNOWN',
      expiresAt: _date(raw['expires_at']),
      willRenew: raw['will_renew'] != false,
      billingIssue: raw['billing_issue'] == true,
      inGrace: raw['in_grace'] == true,
    );
  }
}

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toUtc() : null;

/// my_subscription_state, the only truth the app shows (Spec §8).
class SubscriptionState {
  const SubscriptionState({
    required this.enabled,
    required this.tier,
    this.source,
    this.coveredByPartner = false,
    this.covererName,
    this.trialEndsAt,
    this.relationshipPaused = false,
    this.redundant = false,
    this.upgradeOffer = false,
    this.relationshipId,
    this.mine,
  });

  final bool enabled;
  final PremiumTier tier;
  final PlanSource? source;
  final bool coveredByPartner;
  final String? covererName;
  final DateTime? trialEndsAt;
  final bool relationshipPaused;
  final bool redundant;
  final bool upgradeOffer;
  final String? relationshipId;
  final MyPlan? mine;

  /// Subscriptions off (or signed out, or unreadable): everyone has what
  /// Attune gives today and nothing about plans is shown.
  static const disabled = SubscriptionState(
    enabled: false,
    tier: PremiumTier.couples,
  );

  factory SubscriptionState.fromJson(Map<String, dynamic> json) {
    final enabled = json['enabled'];
    if (enabled is! bool) throw const FormatException('enabled');
    return SubscriptionState(
      enabled: enabled,
      tier: switch (json['tier']) {
        'solo' => PremiumTier.solo,
        'couples' => PremiumTier.couples,
        _ => PremiumTier.none,
      },
      source: switch (json['source']) {
        'own' => PlanSource.own,
        'partner' => PlanSource.partner,
        'trial' => PlanSource.trial,
        _ => null,
      },
      coveredByPartner: json['covered_by_partner'] == true,
      covererName:
          json['coverer_name'] is String
              ? json['coverer_name'] as String
              : null,
      trialEndsAt: _date(json['trial_ends_at']),
      relationshipPaused: json['relationship_paused'] == true,
      redundant: json['redundant'] == true,
      upgradeOffer: json['upgrade_offer'] == true,
      relationshipId:
          json['relationship_id'] is String
              ? json['relationship_id'] as String
              : null,
      mine: MyPlan._fromJson(json['mine']),
    );
  }

  /// Never throws: anything unreadable is [disabled], logged by kind only.
  static SubscriptionState parse(Object? raw) {
    try {
      if (raw is Map) {
        return SubscriptionState.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const FormatException('not a map');
    } catch (e) {
      debugPrint('subscription_state_unreadable: ${e.runtimeType}');
      return disabled;
    }
  }
}
