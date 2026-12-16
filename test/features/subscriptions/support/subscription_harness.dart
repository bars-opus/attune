import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/app/app.dart' show appLocalizationsDelegates;
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/subscriptions/data/purchases_identity.dart';
import 'package:attune/features/subscriptions/data/purchases_sdk.dart';
import 'package:attune/features/subscriptions/presentation/manage_subscription.dart';
import 'package:attune/features/subscriptions/data/subscription_repository.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'fake_purchases_sdk.dart';

const relId = 'rel-1';

final testUser = User(
  id: 'u-a',
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-10-01T00:00:00Z',
);

Map<String, dynamic> stateJson({
  bool enabled = true,
  String tier = 'none',
  String? source,
  bool covered = false,
  String? covererName,
  String? trialEndsAt,
  bool paused = false,
  bool redundant = false,
  bool upgradeOffer = false,
  String? relationshipId = relId,
  Map<String, dynamic>? mine,
  List<Map<String, dynamic>> notes = const [],
}) => {
  'enabled': enabled,
  'tier': tier,
  'source': source,
  'covered_by_partner': covered,
  'coverer_name': covererName,
  'trial_ends_at': trialEndsAt,
  'relationship_paused': paused,
  'redundant': redundant,
  'upgrade_offer': upgradeOffer,
  'relationship_id': relationshipId,
  'mine': mine,
  'notes': notes,
};

Map<String, dynamic> noteJson({
  required String kind,
  String? key,
  String body = 'A note.',
  String action = 'plans',
}) => {'key': key ?? 'k:$kind', 'kind': kind, 'body': body, 'action': action};

Map<String, dynamic> mineJson({
  String entitlement = 'couples',
  String productId = 'attune_couples_annual',
  String store = 'APP_STORE',
  String? expiresAt = '2027-12-01T00:00:00Z',
  bool willRenew = true,
  bool billingIssue = false,
  bool inGrace = false,
}) => {
  'entitlement': entitlement,
  'product_id': productId,
  'store': store,
  'expires_at': expiresAt,
  'will_renew': willRenew,
  'billing_issue': billingIssue,
  'in_grace': inGrace,
};

const fourPackages = [
  PlanPackage(
    productId: 'attune_solo_monthly',
    priceString: r'$3.99',
    kind: PlanKind.solo,
    period: PlanPeriod.monthly,
  ),
  PlanPackage(
    productId: 'attune_solo_annual',
    priceString: r'$29.99',
    kind: PlanKind.solo,
    period: PlanPeriod.annual,
  ),
  PlanPackage(
    productId: 'attune_couples_monthly',
    priceString: r'$9.99',
    kind: PlanKind.couples,
    period: PlanPeriod.monthly,
  ),
  PlanPackage(
    productId: 'attune_couples_annual',
    priceString: r'$69.99',
    kind: PlanKind.couples,
    period: PlanPeriod.annual,
  ),
];

/// A fake RevenueCat, a fake server (state JSON + counters) and the
/// couple's chosen name.
class SubsHarness {
  SubsHarness({Map<String, dynamic>? state, this.coupleName = 'The Harolds'})
    : state = state ?? stateJson() {
    sdk.nextPackages = fourPackages;
  }

  final sdk = FakePurchasesSdk();
  Map<String, dynamic> state;

  /// What the server answers after the next subscription-refresh.
  Map<String, dynamic>? stateAfterRefresh;
  final String? coupleName;
  /// When set, reads wait for it (a plan state still loading).
  Completer<void>? readGate;
  int fetches = 0;
  int refreshes = 0;
  /// Keys sent to dismiss_plan_note; feature keys sent to note_my_trial_use.
  final dismissed = <String>[];
  final trialUses = <String>[];
  final log = <String>[];

  /// The store this test device buys from.
  String deviceStore = 'APP_STORE';

  /// [withUser] false leaves the signed-in user to the caller's own
  /// container (the chat harness sets it).
  List<Override> overrides({
    String? apiKey = 'appl_test',
    User? user,
    bool withUser = true,
  }) => [
    deviceStoreProvider.overrideWithValue(deviceStore),
    if (withUser) currentUserProvider.overrideWithValue(user ?? testUser),
    purchasesSdkProvider.overrideWithValue(sdk),
    purchasesApiKeyProvider.overrideWithValue(apiKey),
    coupleNameProvider.overrideWith((ref, id) async => coupleName),
    subscriptionRepositoryProvider.overrideWithValue(
      SubscriptionRepository(
        readState: () async {
          if (readGate != null) await readGate!.future;
          fetches++;
          log.add('read');
          return state;
        },
        refreshFromServer: () async {
          refreshes++;
          log.add('refresh');
          if (stateAfterRefresh != null) state = stateAfterRefresh!;
        },
        dismissNote: (key) async {
          dismissed.add(key);
          state = {
            ...state,
            'notes': [
              for (final n in (state['notes'] as List? ?? const []))
                if ((n as Map)['key'] != key) n,
            ],
          };
        },
        noteTrialUse: (feature) async => trialUses.add(feature),
      ),
    ),
  ];

  Widget app(
    Widget home, {
    String? apiKey = 'appl_test',
    User? user,
    List<Override> extra = const [],
  }) => ProviderScope(
    overrides: [...overrides(apiKey: apiKey, user: user), ...extra],
    child: withScreenUtil(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        home: home,
      ),
    ),
  );
}
