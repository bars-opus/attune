import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/settings/models/settings_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/purchases_identity.dart';
import '../data/subscription_products.dart';
import '../data/subscription_state.dart';
import 'manage_subscription.dart';
import 'paywall_copy.dart';
import 'paywall_sheet.dart';
import 'subscription_providers.dart';
import 'widgets/plan_note_card.dart';

String _day(DateTime d) => MyDateFormat.toDate(d.toLocal());

/// Settings → Plan: shown only while subscriptions are on, signed in.
SettingsConfig? planSetting(BuildContext context, WidgetRef ref) {
  if (ref.watch(currentUserProvider) == null) return null;
  final state = ref.watch(subscriptionStateProvider).valueOrNull;
  if (state == null || !state.enabled) return null;
  return SettingsConfig(
    id: 'plan',
    title: 'Plan',
    subtitle: planRowSubtitle(state),
    icon: Icons.workspace_premium_outlined,
    type: SettingsItemType.navigation,
    routeName: RouteNames.planSettings,
    onTap: () => context.push(RouteNames.planSettings),
    iconColor: Colors.amber.shade800,
    order: 6,
  );
}

String planRowSubtitle(SubscriptionState s) {
  // Phase 4: a note other than the free month's own stage (which the trial
  // line below already says) leads with its first sentence.
  final note = s.notes.isEmpty ? null : s.notes.first;
  if (note != null && !note.kind.isTrialReminder) return note.firstSentence;
  final trialEnds = s.trialEndsAt;
  if (s.source == PlanSource.trial && trialEnds != null) {
    return 'Couples — free month until ${_day(trialEnds)}';
  }
  if (s.source == PlanSource.partner) {
    return 'Couples — covered by ${s.covererName ?? 'your partner'}';
  }
  return switch (s.tier) {
    PremiumTier.couples => 'Couples',
    PremiumTier.solo => 'Solo',
    PremiumTier.none => 'Free',
  };
}

/// The person's plan, in plain words (Spec §6, §8): what covers them, when
/// it renews or ends, and the store's page to change it. Never prices for
/// someone a partner already covers; never a lockout.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  bool _restoring = false;

  Future<void> _restore() async {
    setState(() => _restoring = true);
    try {
      final found = await ref.read(subscriptionControllerProvider).restore();
      if (!mounted) return;
      if (found) {
        context.showSuccessSnackbar(paywallRestored);
      } else {
        context.showInfoSnackbar(paywallNothingToRestore);
      }
    } catch (e) {
      debugPrint('plan_restore_failed: ${e.runtimeType}');
      if (mounted) context.showErrorSnackbar(paywallRestoreFailed);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(subscriptionStateProvider);
    final state = async.valueOrNull;
    final available = ref.watch(purchasesIdentityProvider).available;

    final body = <Widget>[];
    final actions = <Widget>[];
    void line(String s, {TextStyle? style}) => body.add(
      Padding(
        padding: const EdgeInsets.only(bottom: Spacing.sm),
        child: Text(s, style: style ?? text.bodyLarge),
      ),
    );

    if (state == null) {
      body.add(
        Center(
          child:
              async.hasError
                  ? Text(paywallLoadFailed, style: text.bodyLarge)
                  : const CircularProgressIndicator(
                    semanticsLabel: 'Loading your plan',
                  ),
        ),
      );
    } else {
      final relId = state.relationshipId;
      final coupleName =
          relId == null
              ? null
              : ref.watch(coupleNameProvider(relId)).valueOrNull;
      final couple = coupleLabel(coupleName);
      final partner = state.covererName ?? 'Your partner';
      final mine = state.mine;
      final trialEnds = state.trialEndsAt;

      for (final note in state.notes) {
        body.add(
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.md),
            child: PlanNoteCard(key: ValueKey(note.key), note: note),
          ),
        );
      }
      if (mine != null && (mine.billingIssue || mine.inGrace)) {
        line(
          "There's a problem with your payment. Your plan stays on while the store retries.",
        );
      }
      if (state.redundant) {
        line(
          "$partner's plan already covers $couple, so yours isn't needed right now. "
          "Attune can't cancel it for you — you can in your store settings. "
          "The time already paid can't be refunded by Attune.",
        );
      } else if (state.coveredByPartner) {
        line("$partner's plan covers $couple.");
      } else if (mine != null) {
        final kind = mine.entitlement == PlanKind.couples ? 'Couples' : 'Solo';
        final period = switch (periodOf(mine.productId)) {
          PlanPeriod.annual => ' — yearly',
          PlanPeriod.monthly => ' — monthly',
          null => '',
        };
        line('$kind$period', style: text.titleMedium);
        final until = mine.expiresAt;
        if (until != null) {
          line(
            mine.willRenew
                ? 'Renews on ${_day(until)}'
                : 'Ends on ${_day(until)}',
            style: text.bodyMedium,
          );
        }
        if (mine.entitlement == PlanKind.couples && relId == null) {
          line(
            'Your Couples plan is for two. You can switch to Solo or cancel in your store settings.',
          );
          actions.add(
            FlowPrimaryButton(
              label: 'Switch to Solo',
              onPressed:
                  () => showPaywallSheet(context, topic: PaywallTopic.solo),
            ),
          );
        } else if (state.upgradeOffer) {
          actions.add(
            FlowPrimaryButton(
              label: 'See plans',
              onPressed:
                  () => showPaywallSheet(context, topic: PaywallTopic.couples),
            ),
          );
        }
      } else if (state.source == PlanSource.trial && trialEnds != null) {
        // Phase 4 (review I3): at day 25 and on the last day the note above
        // already says when the month ends, with its own See plans; one
        // date, one button.
        if (!state.notes.any((n) => n.kind.isTrialReminder)) {
          line('Your free month runs until ${_day(trialEnds)}.');
          actions.add(
            FlowPrimaryButton(
              label: 'See plans',
              onPressed:
                  () => showPaywallSheet(context, topic: PaywallTopic.couples),
            ),
          );
        }
      } else {
        line("You're on the free plan.");
        // Not in a relationship: Solo is what they can use (final review).
        final topic = relId == null ? PaywallTopic.solo : PaywallTopic.couples;
        actions.add(
          FlowPrimaryButton(
            label: 'See plans',
            onPressed: () => showPaywallSheet(context, topic: topic),
          ),
        );
      }
      if (state.relationshipPaused) {
        line('Paused — your plan is still active.', style: text.bodyMedium);
      }
      if (mine != null) {
        if (actions.isNotEmpty) actions.add(const SizedBox(height: Spacing.sm));
        actions.add(
          FlowSecondaryButton(
            label: manageLabel(mine),
            onPressed: () => openManageSubscription(ref, mine),
          ),
        );
      }
      if (available && !state.coveredByPartner) {
        actions.add(
          TextButton(
            onPressed: _restoring ? null : _restore,
            child: const Text(paywallRestore),
          ),
        );
      }
    }

    return Scaffold(
      appBar: const CircleAppBar(title: Text('Plan')),
      body: SafeArea(
        child: AppContentWidth(
          maxWidth: ContentWidth.form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...body,
                if (actions.isNotEmpty) const SizedBox(height: Spacing.md),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
