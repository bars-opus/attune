import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/subscriptions/data/subscription_products.dart';
import 'package:attune/features/subscriptions/data/subscription_repository.dart';
import 'package:attune/features/subscriptions/data/subscription_state.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> fullJson() => {
  'enabled': true,
  'tier': 'couples',
  'source': 'own',
  'covered_by_partner': false,
  'coverer_name': null,
  'trial_ends_at': null,
  'relationship_paused': true,
  'redundant': false,
  'upgrade_offer': false,
  'relationship_id': 'rel-1',
  'mine': {
    'entitlement': 'couples',
    'product_id': 'attune_couples_annual',
    'store': 'APP_STORE',
    'expires_at': '2027-12-01T00:00:00+00:00',
    'will_renew': true,
    'billing_issue': false,
    'in_grace': false,
  },
};

void main() {
  test('parses_full_state', () {
    final s = SubscriptionState.fromJson(fullJson());
    expect(s.enabled, isTrue);
    expect(s.tier, PremiumTier.couples);
    expect(s.source, PlanSource.own);
    expect(s.relationshipPaused, isTrue);
    expect(s.relationshipId, 'rel-1');
    expect(s.mine!.entitlement, PlanKind.couples);
    expect(s.mine!.productId, 'attune_couples_annual');
    expect(s.mine!.store, 'APP_STORE');
    expect(s.mine!.expiresAt, DateTime.utc(2027, 12, 1));
    expect(s.mine!.willRenew, isTrue);
    expect(s.mine!.billingIssue, isFalse);
    expect(s.mine!.inGrace, isFalse);
  });

  test('parses_covered_partner', () {
    final s = SubscriptionState.fromJson({
      ...fullJson(),
      'source': 'partner',
      'covered_by_partner': true,
      'coverer_name': 'Ama',
      'redundant': true,
      'trial_ends_at': '2027-01-05T10:00:00Z',
      'mine': null,
    });
    expect(s.source, PlanSource.partner);
    expect(s.coveredByPartner, isTrue);
    expect(s.covererName, 'Ama');
    expect(s.redundant, isTrue);
    expect(s.trialEndsAt, DateTime.utc(2027, 1, 5, 10));
    expect(s.mine, isNull);
  });

  test('unknown_tier_is_none', () {
    final s = SubscriptionState.fromJson({
      ...fullJson(),
      'tier': 'platinum',
      'source': 'gift',
    });
    expect(s.tier, PremiumTier.none);
    expect(s.source, isNull);
  });

  test('malformed_is_disabled', () {
    expect(SubscriptionState.parse('nope'), SubscriptionState.disabled);
    expect(SubscriptionState.parse(null), SubscriptionState.disabled);
    expect(
      SubscriptionState.parse({...fullJson(), 'enabled': 'yes'}),
      SubscriptionState.disabled,
    );
    // A plan entry with an unknown entitlement is dropped, not fatal.
    final s = SubscriptionState.parse({
      ...fullJson(),
      'mine': {'entitlement': 'gold', 'product_id': 'x'},
    });
    expect(s.enabled, isTrue);
    expect(s.mine, isNull);
  });

  test('disabled_state_hides_everything', () {
    const d = SubscriptionState.disabled;
    expect(d.enabled, isFalse);
    expect(d.tier, PremiumTier.couples);
    expect(d.mine, isNull);
    expect(d.coveredByPartner, isFalse);
    expect(d.redundant, isFalse);
    expect(d.upgradeOffer, isFalse);
  });

  group('providers', () {
    late int fetches;
    late int refreshes;
    final user = User(
      id: 'u1',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-01T00:00:00Z',
    );

    ProviderContainer container({User? signedIn}) {
      fetches = 0;
      refreshes = 0;
      final c = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWithValue(signedIn),
          subscriptionRepositoryProvider.overrideWithValue(
            SubscriptionRepository(
              readState: () async {
                fetches++;
                return fullJson();
              },
              refreshFromServer: () async => refreshes++,
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('signed_out_is_disabled', () async {
      final c = container();
      final s = await c.read(subscriptionStateProvider.future);
      expect(s, SubscriptionState.disabled);
      expect(fetches, 0);
    });

    test('signed_in_reads_server_state', () async {
      final c = container(signedIn: user);
      final sub = c.listen(subscriptionStateProvider, (_, __) {});
      addTearDown(sub.close);
      final s = await c.read(subscriptionStateProvider.future);
      expect(s.tier, PremiumTier.couples);
      expect(fetches, 1);
    });

    test('refresh_syncs_then_rereads', () async {
      final c = container(signedIn: user);
      final sub = c.listen(subscriptionStateProvider, (_, __) {});
      addTearDown(sub.close);
      await c.read(subscriptionStateProvider.future);
      await c.read(subscriptionControllerProvider).refresh();
      await c.read(subscriptionStateProvider.future);
      expect(refreshes, 1);
      expect(fetches, 2);
    });
  });
}
