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

/// Subscriptions phase 4: a quiet note from the server (design §6, §7):
/// the free month's stage, a plan that lapsed, or a Couples cover that ended
/// with the relationship. The server writes the words; the app shows them.
enum PlanNoteKind {
  trialD25('trial_d25'),
  trialLast('trial_last'),
  trialEnded('trial_ended'),
  planEnded('plan_ended'),
  coverEnded('cover_ended'),
  payerAlone('payer_alone');

  const PlanNoteKind(this.wire);
  final String wire;

  /// The free month still running (its stage is already in the Plan row).
  bool get isTrialReminder => this == trialD25 || this == trialLast;

  static PlanNoteKind? fromWire(Object? v) {
    for (final k in values) {
      if (k.wire == v) return k;
    }
    return null;
  }
}

/// What the note's one button does: the plans sheet, the Solo plans sheet,
/// or the store's own subscription page.
enum PlanNoteAction { plans, solo, manage }

class PlanNote {
  const PlanNote({
    required this.key,
    required this.kind,
    required this.body,
    required this.action,
  });

  /// What dismiss_plan_note is given.
  final String key;
  final PlanNoteKind kind;
  final String body;
  final PlanNoteAction action;

  /// The note's first sentence, for a one-line place (the Plan row).
  String get firstSentence {
    final i = body.indexOf('. ');
    return i < 0 ? body : body.substring(0, i + 1);
  }

  /// Null for anything this build doesn't know (an older app, a newer server).
  static PlanNote? _fromJson(Object? raw) {
    if (raw is! Map) return null;
    final key = raw['key'];
    final body = raw['body'];
    final kind = PlanNoteKind.fromWire(raw['kind']);
    final action = switch (raw['action']) {
      'plans' => PlanNoteAction.plans,
      'solo' => PlanNoteAction.solo,
      'manage' => PlanNoteAction.manage,
      _ => null,
    };
    if (key is! String || body is! String || kind == null || action == null) {
      return null;
    }
    return PlanNote(key: key, kind: kind, body: body, action: action);
  }

  static List<PlanNote> _listFromJson(Object? raw) => [
    if (raw is List)
      for (final n in raw.map(_fromJson))
        if (n != null) n,
  ];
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
    this.notes = const [],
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

  /// The server's quiet notes, first shown first (phase 4).
  final List<PlanNote> notes;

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
      notes: PlanNote._listFromJson(json['notes']),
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
