// "I'm at the shop" (Planning workspace Round 3, plan
// docs/superpowers/plans/2026-12-05-planning-workspace-round3.md, Task 7):
// a large, aisle-sorted tick view of one shopping list that updates live
// (it reads the plan the change signal refreshes). Items ticked on this
// trip stay in place, struck through, so a slip can be unticked; what the
// partner adds after the trip began says "New". Done shopping ends the trip.
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_groceries.dart';
import '../../domain/planning_money.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../widgets/done_shopping_sheet.dart';
import '../widgets/planning_item_meta.dart' show PlanningItemBox, PlanningItemCheckbox, PlanningItemLine, planningItemPriceLabel, planningQuantityPrefix;

/// The large, aisle-sorted tick view for one shopping list.
class PlanningShopScreen extends ConsumerStatefulWidget {
  const PlanningShopScreen({super.key, required this.args, required this.blockId});

  final PlanningEntryArgs args;
  final String blockId;

  @override
  ConsumerState<PlanningShopScreen> createState() => _PlanningShopScreenState();
}

class _PlanningShopScreenState extends ConsumerState<PlanningShopScreen> {
  // Without a trip (opened offline), "this trip" began when the view opened.
  final DateTime _openedAt = DateTime.now();
  final _add = DictationTextEditingController(maxCodePoints: 500);
  // One id per Done shopping, so a retry after a lost answer logs once.
  final String _logId = const Uuid().v4();
  bool _ending = false;

  PlanningEntryController get _ctl => ref.read(planningEntryProvider(widget.args).notifier);

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  Future<void> _submit() async {
    final text = _add.text.trim();
    if (text.isEmpty) return;
    _add.clear();
    await _guard(() => _ctl.addItem(widget.blockId, text));
  }

  Future<void> _done(PlanningBlock block, List<PlanningItem> tickedThisTrip, String currency) async {
    final result = await showDoneShoppingSheet(
      context,
      suggestedMinor: tickedThisTrip.fold(0, (s, i) => s + planningItemEstimate(i)),
      currency: currency,
      target: block.shopTrip?.target,
    );
    if (result == null || !mounted) return;
    setState(() => _ending = true);
    try {
      final done = await _ctl.endShop(widget.blockId, totalMinor: result.totalMinor, log: result.log, logId: _logId);
      if (!mounted) return;
      if (result.log) {
        // Only a line the server really made is "Logged" (review C1).
        if (done == null || !done.logged) {
          context.showInfoSnackbar(AppLocalizations.of(context)!.planning_shopNothingLogged);
          return;
        }
        // Said before leaving, while this page's messenger is still at hand.
        context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_shopLogged(
            formatPlanningMoney(done.totalMinor ?? result.totalMinor!, currency),
            done.title ?? AppLocalizations.of(context)!.planning_shopThisPlan,
          ),
        );
      }
      Navigator.of(context).pop();
    } on PlanningNetwork {
      if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_shopOffline);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      if (mounted) setState(() => _ending = false);
    }
  }

  Widget _row(PlanningItem item, {required bool isNew, required String partner, required String currency}) {
    final theme = Theme.of(context);
    final shown = '${planningQuantityPrefix(item.details)}${item.text}';
    final price = planningItemPriceLabel(item, currency);
    void toggle() {
      selectionHaptic();
      _guard(() => _ctl.setChecked(widget.blockId, item, !item.isChecked));
    }

    // The whole row is one large target, for sighted taps and for a screen
    // reader (its own tap action, review I4); the line is the shared one (I5).
    return Semantics(
      key: ValueKey('shop-${item.id}'),
      container: true,
      checked: item.isChecked,
      label: [shown, if (price != null) price, if (isNew) 'new from $partner'].join(', '),
      excludeSemantics: true,
      onTap: toggle,
      // The list's own item: the shared box, checkbox and line (owner
      // 2026-12-07: exactly alike); the whole box ticks it.
      child: PlanningItemBox(
        onTap: toggle,
        children: [
          PlanningItemCheckbox(value: item.isChecked, onChanged: (_) => toggle()),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.smMd),
              child: PlanningItemLine(
                item: item,
                currency: currency,
                chip:
                    isNew
                        ? Container(
                          margin: const EdgeInsetsDirectional.only(start: Spacing.sm),
                          padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.xs),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(BorderRadiusTokens.sm),
                          ),
                          child: Text(AppLocalizations.of(context)!.planning_shopNew, style: theme.textTheme.labelSmall),
                        )
                        : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = ref.watch(planningEntryProvider(widget.args)).valueOrNull;
    final block = detail?.blocks.where((b) => b.id == widget.blockId).firstOrNull;
    if (detail == null || block == null) {
      return Scaffold(
        appBar: CircleAppBar(),
        body: Padding(
          padding: Spacing.allMd,
          child: Align(
            alignment: Alignment.topCenter,
            child: PlanningRowsCardSkeleton(
              rows: const [0.5, 0.65, 0.4, 0.55, 0.45],
              label: AppLocalizations.of(context)!.planning_shopLoadingList,
            ),
          ),
        ),
      );
    }
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final partner =
        planningFirstName(detail.members.where((m) => m.id != me).firstOrNull?.displayName) ?? AppLocalizations.of(context)!.planning_checklistYourPartner;
    final currency = detail.entry.currency;
    final since = block.shopTrip?.startedAt ?? _openedAt;
    final ticked = [
      for (final i in block.items)
        if (i.isChecked && i.checkedAt != null && !i.checkedAt!.isBefore(since)) i,
    ];
    final shown = [
      for (final i in block.items)
        if (!i.isChecked || ticked.contains(i)) i,
    ];
    final groups = planningAisleGroups(shown, block.aisleMemory);
    final left = planningEstimatedTotal(block.items);
    return Scaffold(
      appBar: CircleAppBar(title: Text(block.title ?? AppLocalizations.of(context)!.planning_shopTitleFallback)),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, Spacing.lg),
                children: [
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
                      child: Center(child: Text(AppLocalizations.of(context)!.planning_shopAllTicked, style: theme.textTheme.titleMedium)),
                    ),
                  for (final g in groups) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: Spacing.md, bottom: Spacing.xs),
                      child: Semantics(header: true, child: Text(g.aisle, style: theme.textTheme.titleSmall)),
                    ),
                    AnimatedKeyedColumn(
                      children: [
                        for (final i in g.items)
                          _row(
                            i,
                            isNew: i.createdBy != null && i.createdBy != me && i.createdAt.isAfter(since),
                            partner: partner,
                            currency: currency,
                          ),
                      ],
                    ),
                  ],
                  const Gap(Spacing.md),
                  AppTextFormField(
                    controller: _add,
                    dictation: true,
                    label: AppLocalizations.of(context)!.planning_shopAddItem,
                    hintText: AppLocalizations.of(context)!.planning_shopAddItemHint,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [CodePointLengthFormatter(500)],
                    onFieldSubmitted: (_) {
                      _add.keepDictatedWords(DictationStopReason.submitted);
                      _submit();
                    },
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, Spacing.md),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant))),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (left > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Spacing.sm),
                        child: Text(
                          AppLocalizations.of(context)!.planning_shopEstimatedTotal(formatPlanningMoney(left, currency)),
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    AppButton(
                      label: AppLocalizations.of(context)!.planning_shopDone,
                      isLoading: _ending,
                      onPressed: () => _done(block, ticked, currency),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
