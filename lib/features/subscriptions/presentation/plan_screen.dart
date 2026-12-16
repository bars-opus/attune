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
import 'package:attune/i10n/generated/app_localizations.dart';

String _day(DateTime d) => MyDateFormat.toDate(d.toLocal());

/// Settings → Plan: shown only while subscriptions are on, signed in.
SettingsConfig? planSetting(BuildContext context, WidgetRef ref) {
  if (ref.watch(currentUserProvider) == null) return null;
  final state = ref.watch(subscriptionStateProvider).valueOrNull;
  if (state == null || !state.enabled) return null;
  return SettingsConfig(
    id: 'plan',
    title: AppLocalizations.of(context)!.subscriptions_plan,
    subtitle: planRowSubtitle(AppLocalizations.of(context)!, state),
    icon: Icons.workspace_premium_outlined,
    type: SettingsItemType.navigation,
    routeName: RouteNames.planSettings,
    onTap: () => context.push(RouteNames.planSettings),
    iconColor: Colors.amber.shade800,
    order: 6,
  );
}

String planRowSubtitle(AppLocalizations l, SubscriptionState s) {
  // Phase 4: a note other than the free month's own stage (which the trial
  // line below already says) leads with its first sentence.
  final note = s.notes.isEmpty ? null : s.notes.first;
  if (note != null && !note.kind.isTrialReminder) return note.firstSentence;
  final trialEnds = s.trialEndsAt;
  if (s.source == PlanSource.trial && trialEnds != null) {
    return l.subscriptions_rowTrial(_day(trialEnds));
  }
  if (s.source == PlanSource.partner) {
    return l.subscriptions_rowCovered(
      s.covererName ?? l.subscriptions_yourPartnerLower,
    );
  }
  return switch (s.tier) {
    PremiumTier.couples => l.subscriptions_planCouples,
    PremiumTier.solo => l.subscriptions_planSolo,
    PremiumTier.none => l.subscriptions_planFree,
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
    final l = AppLocalizations.of(context)!;
    setState(() => _restoring = true);
    try {
      final found = await ref.read(subscriptionControllerProvider).restore();
      if (!mounted) return;
      if (found) {
        context.showSuccessSnackbar(paywallRestored(l));
      } else {
        context.showInfoSnackbar(paywallNothingToRestore(l));
      }
    } catch (e) {
      debugPrint('plan_restore_failed: ${e.runtimeType}');
      if (mounted) context.showErrorSnackbar(paywallRestoreFailed(l));
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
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
                  ? Text(paywallLoadFailed(l), style: text.bodyLarge)
                  : CircularProgressIndicator(
                    semanticsLabel: AppLocalizations.of(context)!.subscriptions_loadingPlan,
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
      final partner = state.covererName ?? l.subscriptions_yourPartner;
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
        line(l.subscriptions_paymentProblem);
      }
      if (state.redundant) {
        line(l.subscriptions_redundant(partner, couple));
      } else if (state.coveredByPartner) {
        line(l.subscriptions_partnerCovers(partner, couple));
      } else if (mine != null) {
        final kind =
            mine.entitlement == PlanKind.couples
                ? l.subscriptions_planCouples
                : l.subscriptions_planSolo;
        final planLine = switch (periodOf(mine.productId)) {
          PlanPeriod.annual => l.subscriptions_planYearly(kind),
          PlanPeriod.monthly => l.subscriptions_planMonthly(kind),
          null => kind,
        };
        line(planLine, style: text.titleMedium);
        final until = mine.expiresAt;
        if (until != null) {
          line(
            mine.willRenew
                ? l.subscriptions_renewsOn(_day(until))
                : l.subscriptions_endsOn(_day(until)),
            style: text.bodyMedium,
          );
        }
        if (mine.entitlement == PlanKind.couples && relId == null) {
          line(l.subscriptions_couplesForTwo);
          actions.add(
            FlowPrimaryButton(
              label: AppLocalizations.of(context)!.subscriptions_switchToSolo,
              onPressed:
                  () => showPaywallSheet(context, topic: PaywallTopic.solo),
            ),
          );
        } else if (state.upgradeOffer) {
          actions.add(
            FlowPrimaryButton(
              label: AppLocalizations.of(context)!.subscriptions_seePlans,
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
          line(l.subscriptions_freeMonthUntil(_day(trialEnds)));
          actions.add(
            FlowPrimaryButton(
              label: AppLocalizations.of(context)!.subscriptions_seePlans,
              onPressed:
                  () => showPaywallSheet(context, topic: PaywallTopic.couples),
            ),
          );
        }
      } else {
        line(l.subscriptions_onFree);
        // Not in a relationship: Solo is what they can use (final review).
        final topic = relId == null ? PaywallTopic.solo : PaywallTopic.couples;
        actions.add(
          FlowPrimaryButton(
            label: AppLocalizations.of(context)!.subscriptions_seePlans,
            onPressed: () => showPaywallSheet(context, topic: topic),
          ),
        );
      }
      if (state.relationshipPaused) {
        line(l.subscriptions_paused, style: text.bodyMedium);
      }
      if (mine != null) {
        if (actions.isNotEmpty) actions.add(const SizedBox(height: Spacing.sm));
        actions.add(
          FlowSecondaryButton(
            label: manageLabel(l, mine),
            onPressed: () => openManageSubscription(ref, mine),
          ),
        );
      }
      if (available && !state.coveredByPartner) {
        actions.add(
          TextButton(
            onPressed: _restoring ? null : _restore,
            child: Text(paywallRestore(l)),
          ),
        );
      }
    }

    return Scaffold(
      appBar: CircleAppBar(title: Text(l.subscriptions_plan)),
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
