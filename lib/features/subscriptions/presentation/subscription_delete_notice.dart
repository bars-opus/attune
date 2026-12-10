import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/subscription_products.dart';
import 'manage_subscription.dart';
import 'subscription_providers.dart';

/// In the delete-account confirmation, for someone with a plan of their
/// own: deleting doesn't stop the store charging (Spec §8). Nothing for
/// anyone else, or while subscriptions are off.
class SubscriptionDeleteNotice extends ConsumerWidget {
  const SubscriptionDeleteNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionStateProvider).valueOrNull;
    final mine = state?.mine;
    if (state == null || !state.enabled || mine == null) {
      return const SizedBox.shrink();
    }
    final plan = mine.entitlement == PlanKind.couples ? 'Couples' : 'Solo';
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Deleting your account doesn't cancel your $plan plan — the store keeps charging until you cancel it.",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: () => openManageSubscription(ref, mine),
            child: const Text('Manage subscription'),
          ),
        ],
      ),
    );
  }
}
