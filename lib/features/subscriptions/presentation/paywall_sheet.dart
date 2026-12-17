import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/purchases_identity.dart';
import '../data/purchases_sdk.dart';
import '../data/subscription_state.dart';
import 'manage_subscription.dart';
import 'paywall_copy.dart';
import 'subscription_providers.dart';

/// Which plan the person reached for: [couples] for anything shared, [solo]
/// for personal-only features (Spec §6).
enum PaywallTopic { couples, solo }

/// The one paywall. Opens only when someone reaches for a premium item, the
/// Settings Plan row or a reminder (Spec §6); says what's on offer, the
/// store's prices (annual first, monthly always visible) and nothing about
/// counts or deadlines. A confirmation shows after it closes.
Future<void> showPaywallSheet(
  BuildContext context, {
  required PaywallTopic topic,
}) async {
  final message = await BottomSheetUtils.showDocumentationBottomSheet<String>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    widget: PaywallSheet(topic: topic),
  );
  if (message != null && context.mounted) context.showSuccessSnackbar(message);
}

class PaywallSheet extends ConsumerStatefulWidget {
  const PaywallSheet({super.key, required this.topic});
  final PaywallTopic topic;

  @override
  ConsumerState<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends ConsumerState<PaywallSheet> {
  List<PlanPackage>? _packages;
  bool _loadFailed = false;

  /// The product being bought, or 'restore'; everything else waits.
  String? _busy;
  String? _inline;

  PlanKind get _kind =>
      widget.topic == PaywallTopic.couples ? PlanKind.couples : PlanKind.solo;

  @override
  void initState() {
    super.initState();
    if (ref.read(purchasesIdentityProvider).available) _load();
  }

  Future<void> _load() async {
    setState(() {
      _packages = null;
      _loadFailed = false;
    });
    try {
      await ref.read(purchasesIdentityProvider).whenConfigured;
      final all = await ref.read(purchasesSdkProvider).packages();
      if (!mounted) return;
      setState(() {
        _packages = all;
        _loadFailed = all.isEmpty;
      });
    } catch (e) {
      debugPrint('paywall_packages_failed: ${e.runtimeType}');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _buy(PlanPackage p, String? changeFrom) async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = p.productId;
      _inline = null;
    });
    final outcome = await ref
        .read(subscriptionControllerProvider)
        .purchase(p, changeFrom: changeFrom);
    if (!mounted) return;
    switch (outcome) {
      case PurchaseOutcome.purchased:
        Navigator.of(context).pop(paywallPurchased(l));
      case PurchaseOutcome.pending:
        Navigator.of(context).pop(paywallPending(l));
      case PurchaseOutcome.cancelled:
        setState(() => _busy = null);
      case PurchaseOutcome.failed:
        setState(() {
          _busy = null;
          _inline = paywallFailed(l);
        });
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = 'restore';
      _inline = null;
    });
    try {
      final found = await ref.read(subscriptionControllerProvider).restore();
      if (!mounted) return;
      if (found) {
        Navigator.of(context).pop(paywallRestored(l));
        return;
      }
      setState(() => _inline = paywallNothingToRestore(l));
    } catch (e) {
      debugPrint('paywall_restore_failed: ${e.runtimeType}');
      if (mounted) setState(() => _inline = paywallRestoreFailed(l));
    }
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final state =
        ref.watch(subscriptionStateProvider).valueOrNull ??
        SubscriptionState.disabled;
    final relId = state.relationshipId;
    final coupleName =
        relId == null ? null : ref.watch(coupleNameProvider(relId)).valueOrNull;
    final couples = widget.topic == PaywallTopic.couples;
    final available = ref.watch(purchasesIdentityProvider).available;
    final mine = state.mine;
    final covered = couples && state.coveredByPartner;
    final alreadyHas = mine != null && mine.entitlement == _kind;
    // A plan of the other kind is replaced, not stacked (Google Play
    // credits the time left; iOS does this within the subscription group).
    // Only within this device's store: the other store can't replace it
    // (final review I-1), so the person is pointed there to cancel.
    final otherKind = mine != null && mine.entitlement != _kind;
    final sameStore = mine?.store == ref.watch(deviceStoreProvider);
    final changeFrom = otherKind && sameStore ? mine.productId : null;
    final otherStorePlan = otherKind && !sameStore ? mine : null;
    final trialEnds = state.trialEndsAt;

    Widget line(String s, {TextStyle? style}) => Padding(
      padding: EdgeInsets.only(bottom: Spacing.sm.h),
      child: Text(s, style: style ?? text.bodyLarge),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: EdgeInsets.only(bottom: Spacing.lg.h),
        children: [
          BottomSheetHeader(
            title: couples ? paywallCouplesTitle(l) : paywallSoloTitle(l),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (couples) ...[
                  line(paywallCouplesWhat(l)),
                  if (relId != null)
                    line(paywallCouplesCovers(l, coupleLabel(coupleName))),
                ] else ...[
                  line(paywallSoloWhat(l)),
                  if (relId != null)
                    line(paywallSoloJustYou(l, coupleInSentence(coupleName))),
                ],
                if (state.source == PlanSource.trial && trialEnds != null)
                  line(
                    paywallTrialLine(l, MyDateFormat.toDate(trialEnds.toLocal())),
                    style: text.bodyMedium,
                  ),
                Gap(Spacing.md),
                if (covered)
                  line(
                    paywallCoveredBy(l, 
                      state.covererName ?? l.subscriptions_yourPartner,
                      coupleLabel(coupleName),
                    ),
                  )
                else if (alreadyHas)
                  line(paywallAlreadyHave(l, _kind))
                else if (!available)
                  line(paywallUnavailable(l))
                else if (_loadFailed) ...[
                  line(paywallLoadFailed(l)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _busy == null ? _load : null,
                      child: Text(paywallRetry(l)),
                    ),
                  ),
                ] else if (_packages == null)
                  Padding(
                    padding: EdgeInsets.all(Spacing.md.w),
                    child: Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: AppLocalizations.of(context)!.subscriptions_loadingPlans,
                      ),
                    ),
                  )
                else ...[
                  if (otherStorePlan != null) ...[
                    line(
                      paywallOtherStore(l, 
                        otherStorePlan.entitlement,
                        play: otherStorePlan.isPlayStore,
                      ),
                      style: text.bodyMedium,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed:
                            () => openManageSubscription(ref, otherStorePlan),
                        child: Text(manageLabel(l, otherStorePlan)),
                      ),
                    ),
                  ],
                  ..._buyButtons(changeFrom),
                ],
                if (_inline != null)
                  Padding(
                    padding: EdgeInsets.only(top: Spacing.sm.h),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(_inline!, style: text.bodyMedium),
                    ),
                  ),
                Gap(Spacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    if (available && !covered)
                      TextButton(
                        onPressed: _busy == null ? _restore : null,
                        child: Text(paywallRestore(l)),
                      ),
                    TextButton(
                      onPressed: () => showTermsSheet(context),
                      child: Text(paywallTerms(l)),
                    ),
                    TextButton(
                      onPressed: () => showPrivacySheet(context),
                      child: Text(paywallPrivacy(l)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buyButtons(String? changeFrom) {
    final l = AppLocalizations.of(context)!;
    final mine = _packages!.where((p) => p.kind == _kind);
    final annual = mine.where((p) => p.period == PlanPeriod.annual).firstOrNull;
    final monthly =
        mine.where((p) => p.period == PlanPeriod.monthly).firstOrNull;
    final text = Theme.of(context).textTheme;
    return [
      if (changeFrom != null && _kind == PlanKind.couples)
        Padding(
          padding: EdgeInsets.only(bottom: Spacing.sm.h),
          child: Text(paywallUpgradeLine(l), style: text.bodyMedium),
        ),
      if (annual != null)
        FlowPrimaryButton(
          label: paywallAnnualPrice(l, annual.priceString),
          busy: _busy == annual.productId,
          onPressed: _busy == null ? () => _buy(annual, changeFrom) : null,
        ),
      if (annual != null && monthly != null) Gap(Spacing.sm),
      if (monthly != null)
        FlowSecondaryButton(
          label: paywallMonthlyPrice(l, monthly.priceString),
          busy: _busy == monthly.productId,
          onPressed: _busy == null ? () => _buy(monthly, changeFrom) : null,
        ),
    ];
  }
}
