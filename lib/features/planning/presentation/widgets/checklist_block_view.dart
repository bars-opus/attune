import 'dart:math' as math;
import 'dart:async';

import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_groceries.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../screens/planning_shop_screen.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'planning_contact_widgets.dart';
import 'planning_doc_scope.dart';
import 'planning_item_details_sheet.dart';
import 'planning_item_meta.dart';
import 'planning_rolling_amount.dart';
import '../planning_workspace_flag.dart';

class ChecklistBlockView extends ConsumerStatefulWidget {
  const ChecklistBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.members,
    this.menu,
    this.highlightItemId,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final List<PlanningMember> members;

  /// The item the plan was opened at: keyed so the page can scroll to it,
  /// and tinted for a moment.
  final String? highlightItemId;

  /// The block's options menu, shown at the end of the heading row so the
  /// items below get the full width.
  final Widget? menu;

  @override
  ConsumerState<ChecklistBlockView> createState() => _ChecklistBlockViewState();
}

class _ChecklistBlockViewState extends ConsumerState<ChecklistBlockView> {
  // A mic at the end of "Add item" (dictation, plan 2026-12-03).
  final _add = DictationTextEditingController(maxCodePoints: 500);
  final _addFocus = FocusNode();
  bool _showDone = false;

  // Round 3: "Bought before" shows 30 until Show all.
  bool _showAllBought = false;

  /// A shopping list with Round 3 on: aisles, prices, Bought before, the shop.
  bool get _groceries => ref.read(planningWorkspaceR3OnProvider) && widget.block.isGroceries;

  /// The group an item is shown in: its aisle in a shopping list (its section
  /// or, without one, the word list's), else its section.
  String? _groupOf(PlanningItem i) =>
      _groceries ? (i.section ?? planningClassifyAisle(i.text, memory: widget.block.aisleMemory)) : i.section;

  // A drag of one row by its handle (Round 1): which row, how far it has
  // been pulled. The row follows the finger; the move lands on release.
  String? _dragId;
  double _dragDy = 0;

  @override
  void initState() {
    super.initState();
    // Leaving the field keeps the words heard so far.
    _addFocus.addListener(() {
      if (!_addFocus.hasFocus) _add.keepDictatedWords();
    });
  }

  PlanningEntryController get _ctl =>
      ref.read(planningEntryProvider(widget.args).notifier);

  @override
  void dispose() {
    _add.dispose();
    _addFocus.dispose();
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
    _addFocus.requestFocus();
    await _guard(() => _ctl.addItem(widget.block.id, text));
  }

  Future<void> _delete(PlanningItem item) async {
    final index = widget.block.items.indexOf(item);
    await _guard(() => _ctl.deleteItem(widget.block.id, item.id));
    if (!mounted) return;
    context.showInfoSnackbar(
      AppLocalizations.of(context)!.planning_checklistRemoved(item.text),
      actionLabel: AppLocalizations.of(context)!.todos_undo,
      onAction:
          () => _guard(
            () => _ctl.restoreItem(widget.block.id, item.id, index: index),
          ),
    );
  }

  Future<void> _edit(PlanningItem item) async {
    final result = await showPlanningItemDetails(
      context,
      relationshipId: widget.args.relationshipId,
      item: item,
      members: widget.members,
      meId: ref.read(planningCurrentUserIdProvider) ?? '',
      asks: true,
      // A shopping list (Round 3): Aisle instead of Section, and a price.
      aisles:
          _groceries
              ? [
                for (final a in [
                  ...kPlanningAisles,
                  for (final i in widget.block.items)
                    if (i.section != null) i.section!,
                ])
                  a,
              ].toSet().toList()
              : null,
      aisle: _groceries ? _groupOf(item) : null,
      currency:
          _groceries ? ref.read(planningEntryProvider(widget.args)).valueOrNull?.entry.currency ?? 'USD' : null,
      // Delete at the foot of the sheet (owner 2026-12-08), with Undo.
      onDelete: () => _delete(item),
    );
    if (result == null) return;
    try {
      await _ctl.updateItem(
        widget.block.id,
        item,
        text: result.text,
        section: result.section,
        // Asking hands it over with the ask's own push, not a second
        // "gave you something to do".
        assignedTo: planningEditOwner(
          item,
          result,
          me: ref.read(planningCurrentUserIdProvider),
          members: widget.members,
        ),
        dueDate: result.dueDate,
        details: result.details,
      );
      if (result.askPartner) {
        final saved = _current(item.id);
        if (saved != null) await _ctl.askItem(widget.block.id, saved);
      }
    } on PlanningStaleVersion {
      if (mounted) {
        context.showInfoSnackbar(planningItemChangedMessage(context));
      }
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  /// The item as the plan holds it now (after a save, its new version).
  PlanningItem? _current(String id) =>
      ref
          .read(planningEntryProvider(widget.args))
          .valueOrNull
          ?.blocks
          .expand((b) => b.items)
          .where((i) => i.id == id)
          .firstOrNull;

  /// The open items as shown (Important first when Round 1 is on).
  List<PlanningItem> _displayedOpen() {
    final open = [
      for (final i in widget.block.items)
        if (!i.isChecked) i,
    ];
    final sorted = ref.read(planningWorkspaceOnProvider) ? planningImportantFirst(open) : open;
    if (!_groceries) return sorted;
    return [for (final g in planningAisleGroups(sorted, widget.block.aisleMemory)) ...g.items];
  }

  /// The first and last index of the run of one section that holds [index].
  (int, int) _sectionRun(List<PlanningItem> list, int index) {
    var lo = index;
    var hi = index;
    final group = _groupOf(list[index]);
    while (lo > 0 && _groupOf(list[lo - 1]) == group) {
      lo--;
    }
    while (hi < list.length - 1 && _groupOf(list[hi + 1]) == group) {
      hi++;
    }
    return (lo, hi);
  }

  /// Moves [item] [steps] places within its section (never across one). The
  /// item after which it lands is the one shown just before its new place.
  Future<void> _reorder(PlanningItem item, int steps) async {
    final list = _displayedOpen();
    final from = list.indexWhere((i) => i.id == item.id);
    if (from < 0 || steps == 0) return;
    final (lo, hi) = _sectionRun(list, from);
    final to = (from + steps).clamp(lo, hi);
    if (to == from) return;
    final rest = [...list]..removeAt(from);
    var afterId = to == 0 ? null : rest[to - 1].id;
    if (_groceries && to == lo) {
      // First in its aisle: the aisles are not in the list's own order, so it
      // goes just before the aisle's first item in that order.
      final first = list[lo == from ? lo + 1 : lo];
      final at = widget.block.items.indexWhere((i) => i.id == first.id);
      afterId = at <= 0 ? null : widget.block.items[at - 1].id;
      if (afterId == item.id) return;
    }
    await _guard(() => _ctl.moveItem(widget.block.id, item, afterId));
  }

  void _dragEnd(PlanningItem item, double rowHeight) {
    final steps = rowHeight <= 0 ? 0 : (_dragDy / rowHeight).round();
    setState(() {
      _dragId = null;
      _dragDy = 0;
    });
    _reorder(item, steps);
  }

  /// How tall one line of an item's meta (bodySmall) is here.
  double _metaLineHeight(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: 'Due', /* i18n-ignore: measures a line's height only */ style: Theme.of(context).textTheme.bodySmall),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final h = painter.height;
    painter.dispose();
    return h;
  }

  Widget _row(PlanningItem item, {({bool up, bool down})? reorder, Widget? trailing, String? currency}) {
    final assignee =
        widget.members.where((m) => m.id == item.assignedTo).firstOrNull;
    final scheme = Theme.of(context).colorScheme;
    // Round 1 (flag planning_workspace_r1): the quantity before the text,
    // a star when Important, the shared meta line, a heart on a partner's tick.
    final r1 = ref.watch(planningWorkspaceOnProvider);
    final me = ref.watch(planningCurrentUserIdProvider) ?? '';
    final partnerTicked =
        r1 && item.isChecked && item.checkedBy != null && item.checkedBy != me;
    final shown = r1 ? '${planningQuantityPrefix(item.details)}${item.text}' : item.text;
    final priceLabel = planningItemPriceLabel(item, currency);
    void toggle(bool v) => _guard(() => _ctl.setChecked(widget.block.id, item, v));
    final starred = r1 && item.details.important;
    final hasMeta = r1 && PlanningItemMeta.shows(item, me);
    final metaLine = _metaLineHeight(context);
    final star = Padding(
      padding: const EdgeInsetsDirectional.only(start: Spacing.sm, end: Spacing.sm),
      child: Semantics(
        label: AppLocalizations.of(context)!.planning_checklistImportant,
        child: Icon(Icons.star_rounded, size: 16, color: scheme.primary),
      ),
    );
    // Who it's assigned to: the initial, right of the star (owner 2026-12-06).
    final initial = assignee == null
        ? null
        : Semantics(
          container: true,
          label: AppLocalizations.of(context)!.planning_checklistAssignedTo(assignee.displayName),
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: Spacing.sm),
            child: CircleAvatar(
              radius: 12,
              child: Text(assignee.initial, style: const TextStyle(fontSize: 12)),
            ),
          ),
        );
    // The line the badges share: as tall as the taller of the details line
    // and the initial.
    final lineH = math.max(metaLine, initial == null ? 16.0 : 24.0);
    // The star, then the initial, at the line's far right.
    final badges = !starred && initial == null
        ? null
        : Row(
          mainAxisSize: MainAxisSize.min,
          children: [if (starred) star, if (initial != null) initial],
        );
    return Dismissible(
      key: ValueKey('item-${item.id}'),
      direction:
          DismissDirection
              .startToEnd, // swipe right = delete, as everywhere in Planning
      background: Container(
        alignment: Alignment.centerLeft,
        padding: Spacing.horizontalMd,
        color: scheme.errorContainer,
        child: Icon(
          Icons.delete_outline_rounded,
          color: scheme.onErrorContainer,
        ),
      ),
      // The delete takes the row away itself (and puts it back if it fails),
      // so the swipe never leaves a dismissed widget in the tree.
      confirmDismiss: (_) async {
        await _delete(item);
        return false;
      },
      child: Builder(builder: (rowContext) => Transform.translate(
        offset: Offset(0, _dragId == item.id ? _dragDy : 0),
        // Each item on its own soft grey rounded box, a small gap between
        // (owner 2026-12-06).
        // The shared item box, as the shop view's (owner 2026-12-07).
        child: _highlighted(item, PlanningItemBox(
        boxKey: ValueKey('checklist-item-box-${item.id}'),
        children: [
          Semantics(
            container: true,
            label: priceLabel == null
                ? (item.isChecked
                    ? AppLocalizations.of(context)!.planning_checklistSemDone(shown)
                    : AppLocalizations.of(context)!.planning_checklistSemNotDone(shown))
                : (item.isChecked
                    ? AppLocalizations.of(context)!.planning_checklistSemPriceDone(shown, priceLabel)
                    : AppLocalizations.of(context)!.planning_checklistSemPriceNotDone(shown, priceLabel)),
            excludeSemantics: true,
            checked: item.isChecked,
            // The checkbox's own tap is excluded with its label, so the node
            // carries it (review I4): a screen reader can tick the item.
            onTap: () {
              selectionHaptic();
              toggle(!item.isChecked);
            },
            customSemanticsActions: {
              if (reorder != null && reorder.up)
                CustomSemanticsAction(label: AppLocalizations.of(context)!.planning_checklistMoveUp): () => _reorder(item, -1),
              if (reorder != null && reorder.down)
                CustomSemanticsAction(label: AppLocalizations.of(context)!.planning_checklistMoveDown): () => _reorder(item, 1),
            },
            child: PlanningItemCheckbox(
              value: item.isChecked,
              onChanged: withSelectionHaptic((v) => toggle(v ?? false)),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _edit(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.smMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Important: a star at the far right of the line
                    // with the due date and the rest, or of the text when
                    // there is none (owner 2026-12-06); never before the
                    // words, so every item's text lines up.
                    () {
                      final line = PlanningItemLine(
                        item: item,
                        showQuantity: r1,
                        currency: currency,
                      );
                      if (badges == null || hasMeta) return line;
                      return Row(children: [Expanded(child: line), badges]);
                    }(),
                    if (hasMeta)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            // Nudged down so its first line's middle meets
                            // the badges' middle.
                            child: Padding(
                            padding: EdgeInsets.only(top: (lineH - metaLine) / 2),
                            child: PlanningItemMeta(
                              item: item,
                              members: widget.members,
                              meId: me,
                              showTurns: ref.watch(planningWorkspaceR4OnProvider),
                              onAnswer:
                                  (accept, note) => _guard(
                                    () => _ctl.answerAsk(widget.block.id, item, accept: accept, note: note),
                                  ),
                            ),
                            ),
                          ),
                          // Centred on the first line (the due date), measured
                          // so it holds at every text size.
                          if (badges != null)
                            SizedBox(height: lineH, child: Center(child: badges)),
                        ],
                      ),
                    if (!r1 && item.dueDate != null)
                      Text(
                        AppLocalizations.of(context)!.planning_checklistDue(formatPlanningRange(context, item.dueDate, null)),
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: scheme.primary),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (trailing != null) trailing,
          // Contacts phase 3: call the item's contact in one tap.
          if (!item.isChecked && PlanningContactCallButton.shows(item))
            PlanningContactCallButton(
              key: ValueKey('planning-item-call-${item.id}'),
              card: item.details.contact,
            ),
          if (partnerTicked)
            PlanningCheerButton(
              sent: item.cheeredBy.contains(me),
              onCheer: (on) => _guard(() => _ctl.setCheer(widget.block.id, item, on)),
            ),
          if (reorder != null)
            ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (_) => setState(() {
                  _dragId = item.id;
                  _dragDy = 0;
                }),
                onVerticalDragUpdate: (d) => setState(() => _dragDy += d.delta.dy),
                onVerticalDragEnd: (_) => _dragEnd(item, rowContext.size?.height ?? 0),
                onVerticalDragCancel: () => setState(() {
                  _dragId = null;
                  _dragDy = 0;
                }),
                child: Tooltip(
                  message: AppLocalizations.of(context)!.planning_checklistReorder,
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.smMd),
                    child: Icon(Icons.drag_indicator_rounded, color: scheme.outline),
                  ),
                ),
              ),
            ),
        ],
      )))),
    );
  }

  /// The item the plan was opened at: keyed for the page's reveal and
  /// tinted for a moment. Every other row as it is.
  ///
  /// Only the open (unticked) row: while a tick or an untick animates, the
  /// leaving copy and the new copy are both in the tree, and one GlobalKey
  /// can't be in two places.
  Widget _highlighted(PlanningItem item, Widget row) {
    if (item.id != widget.highlightItemId || item.isChecked) return row;
    final doc = PlanningDocScope.read(context);
    if (doc == null) return _PlanningItemHighlight(tinted: true, child: row);
    return KeyedSubtree(
      key: doc.keyForItem(item.id),
      // Tinted the first time it is shown, not again when the lazy list rebuilds it.
      child: _PlanningItemHighlight(tinted: doc.tintOnce(item.id), child: row),
    );
  }

  // ---- Round 3: the shopping list ----

  String get _meId => ref.read(planningCurrentUserIdProvider) ?? '';

  String _partnerName() =>
      planningFirstName(widget.members.where((m) => m.id != _meId).firstOrNull?.displayName) ??
      AppLocalizations.of(context)!.planning_checklistYourPartner;

  Future<void> _openShop() => Navigator.of(context).push<void>(
    planningRoute(PlanningShopScreen(args: widget.args, blockId: widget.block.id)),
  );

  Future<void> _startShop() async {
    try {
      await _ctl.startShop(widget.block.id);
    } on PlanningNetwork {
      if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_checklistOfflineNotTold(_partnerName()));
    } catch (e) {
      if (mounted) showPlanningError(context, e);
      return;
    }
    if (mounted) await _openShop();
  }

  /// The heading, then "I'm at the shop" or who is at the shop now.
  Widget _shopBar(BuildContext context, String currency) {
    final detail = ref.watch(planningEntryProvider(widget.args)).valueOrNull;
    if (detail == null || detail.entry.isTemplate) return const SizedBox.shrink();
    final trip = widget.block.shopTrip;
    final theme = Theme.of(context);
    if (trip == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: AppLocalizations.of(context)!.planning_checklistAtTheShopButton,
            iconData: Icons.shopping_cart_outlined,
            variant: ButtonVariant.outline,
            center: false,
            onPressed: _startShop,
          ),
        ),
      );
    }
    final who =
        trip.shopper == _meId
            ? AppLocalizations.of(context)!.planning_checklistYouAtShop
            : MyDateFormat.join([
                AppLocalizations.of(context)!.planning_checklistPartnerAtShop(_partnerName()),
                AppLocalizations.of(context)!.planning_checklistShopSince(MyDateFormat.toTime(trip.startedAt.toLocal())),
              ]);
    // The app's semantic container (owner 2026-12-07), in the tint it had.
    final tint = theme.colorScheme.primaryContainer.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: SemanticContainerWidget(
        title: '',
        content: '',
        icon: Icons.shopping_cart_outlined,
        backgroundColor: tint,
        borderColor: tint,
        iconColor: theme.colorScheme.primary,
        textTheme: theme.textTheme,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Spacing.sm,
          children: [
            Text(who, style: theme.textTheme.bodyMedium),
            TextButton(onPressed: _openShop, child: Text(AppLocalizations.of(context)!.planning_checklistOpenShop)),
          ],
        ),
      ),
    );
  }

  Widget _groceriesBody(BuildContext context, List<PlanningItem> sortedOpen) {
    final theme = Theme.of(context);
    final currency =
        ref.watch(planningEntryProvider(widget.args)).valueOrNull?.entry.currency ?? 'USD';
    final groups = planningAisleGroups(sortedOpen, widget.block.aisleMemory);
    final flat = [for (final g in groups) ...g.items];
    final rows = <Widget>[];
    for (final g in groups) {
      final first = rows.isEmpty;
      rows.add(
        Column(
          key: ValueKey('aisle-${g.aisle}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!first) ...[const Gap(Spacing.sm), const AppDivider()],
            Padding(
              padding: EdgeInsetsDirectional.only(top: first ? Spacing.sm : Spacing.md, start: Spacing.xs),
              child: Semantics(header: true, child: Text(g.aisle, style: theme.textTheme.labelLarge)),
            ),
          ],
        ),
      );
      for (final item in g.items) {
        final n = flat.indexOf(item);
        final run = _sectionRun(flat, n);
        rows.add(
          _row(
            item,
            reorder: ref.watch(planningWorkspaceOnProvider) ? (up: n > run.$1, down: n < run.$2) : null,
            currency: currency,
          ),
        );
      }
    }
    final bought = planningBoughtBefore(widget.block.items);
    final shownBought = _showAllBought ? bought : bought.take(30).toList();
    final total = planningEstimatedTotal(widget.block.items);
    final unpriced = sortedOpen.where((i) => i.details.priceMinor == null).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.block.title ?? AppLocalizations.of(context)!.planning_checklistShoppingList,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
            if (widget.menu != null) widget.menu!,
          ],
        ),
        const Gap(Spacing.md),
        _shopBar(context, currency),
        AnimatedKeyedColumn(
          cascadeIn: true,
          // A short pause, then one after another, as expenses (owner 2026-12-07).
          cascadeDelay: const Duration(milliseconds: 150),
          cascadeStep: const Duration(milliseconds: 90),
          children: rows,
        ),
        // The list's own total, under its last item (owner 2026-12-07), once
        // something has a price. What has none is left out: it says so.
        if (total > 0) ...[
          const Gap(Spacing.sm),
          const AppDivider(),
          MergeSemantics(
            child: Padding(
              key: const ValueKey('groceries-total'),
              padding: const EdgeInsetsDirectional.only(start: Spacing.xs, top: Spacing.smMd),
              // A Wrap: with large text the amount drops under the words
              // instead of running off the edge.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Spacing.md,
                runSpacing: Spacing.xs,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.planning_checklistEstimatedTotal, style: theme.textTheme.titleSmall),
                      Text(
                        [
                          AppLocalizations.of(context)!.planning_checklistStillToBuy(sortedOpen.length),
                          if (unpriced > 0) AppLocalizations.of(context)!.planning_checklistWithoutPrice(unpriced),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  PlanningRollingMoney(
                    minor: total,
                    currency: currency,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
        const Gap(Spacing.md),
        _addField(),
        if (bought.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: Icon(_showDone ? Icons.expand_less_rounded : Icons.expand_more_rounded),
              label: Text(AppLocalizations.of(context)!.planning_checklistBoughtBefore),
              onPressed: () => setState(() => _showDone = !_showDone),
            ),
          ),
        AnimatedKeyedColumn(
          // Settles in as the plan opens (owner 2026-12-08).
          cascadeIn: true,
          // A short pause, then one after another, as expenses (owner 2026-12-07).
          cascadeDelay: const Duration(milliseconds: 150),
          cascadeStep: const Duration(milliseconds: 90),
          children: [
            if (_showDone)
              for (final i in shownBought)
                _row(
                  i,
                  trailing: Semantics(
                    container: true,
                    button: true,
                    label: AppLocalizations.of(context)!.planning_checklistAddAgainSem(i.text),
                    excludeSemantics: true,
                    // The button's tap is excluded with its label (review I4).
                    onTap: () => _guard(() => _ctl.setChecked(widget.block.id, i, false)),
                    child: TextButton(
                      onPressed: () => _guard(() => _ctl.setChecked(widget.block.id, i, false)),
                      child: Text(AppLocalizations.of(context)!.planning_checklistAddAgain),
                    ),
                  ),
                ),
          ],
        ),
        if (_showDone && !_showAllBought && bought.length > 30)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: () => setState(() => _showAllBought = true), child: Text(AppLocalizations.of(context)!.planning_checklistShowAll)),
          ),
      ],
    );
  }

  /// The "Add item" field: the app's field (owner 2026-12-07), with a
  /// clearly visible border; its own mic (dictation) at its end.
  Widget _addField() => AppTextFormField(
    controller: _add,
    focusNode: _addFocus,
    dictation: true,
    label: '',
    semanticsLabel: AppLocalizations.of(context)!.planning_checklistAddItem,
    hintText: AppLocalizations.of(context)!.planning_checklistAddItem,
    prefixIcon: Icons.add_rounded,
    // Thicker than the default resting border, so the field shows
    // against the card (owner 2026-12-07), as sign-up's fields.
    restingBorderWidth: 1.5,
    // The same corners as the item boxes above it (owner 2026-12-07).
    borderRadius: BorderRadiusTokens.mdAll,
    fillColor: Colors.transparent,
    textInputAction: TextInputAction.done,
    inputFormatters: [CodePointLengthFormatter(500)],
    // The field keeps the words heard before this runs.
    onFieldSubmitted: (_) => _submit(),
  );

  @override
  Widget build(BuildContext context) {
    final open = [
      for (final i in widget.block.items)
        if (!i.isChecked) i,
    ];
    final sortedOpen =
        ref.watch(planningWorkspaceOnProvider) ? planningImportantFirst(open) : open;
    final done = [
      for (final i in widget.block.items)
        if (i.isChecked) i,
    ];
    final rows = <Widget>[];
    String? section;
    final r1 = ref.watch(planningWorkspaceOnProvider);
    final groceries = ref.watch(planningWorkspaceR3OnProvider) && widget.block.isGroceries;
    if (groceries) return _groceriesBody(context, sortedOpen);
    for (var n = 0; n < sortedOpen.length; n++) {
      final item = sortedOpen[n];
      if (item.section != null && item.section != section) {
        // Each section after the first is set apart by a divider and room.
        final first = rows.isEmpty;
        rows.add(
          Column(
            key: ValueKey('section-${item.id}'), // keyed by its first item, for the list's motion
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!first) ...[const Gap(Spacing.sm), const AppDivider()],
              Padding(
                padding: EdgeInsets.only(
                  top: first ? Spacing.sm : Spacing.md,
                  left: Spacing.xs,
                ),
                child: Text(
                  item.section!,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        );
      }
      section = item.section;
      final run = r1 ? _sectionRun(sortedOpen, n) : null;
      rows.add(_row(item, reorder: run == null ? null : (up: n > run.$1, down: n < run.$2)));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Block headings share one look: the Date block's (smaller, not bold).
        Row(
          children: [
            Expanded(
              child: Text(
                widget.block.title ?? AppLocalizations.of(context)!.planning_checklistDefaultTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
            if (widget.menu != null) widget.menu!,
          ],
        ),
        const Gap(Spacing.md),
        // Items grow in, fold away when ticked or deleted, and glide back on Undo.
        AnimatedKeyedColumn(
          cascadeIn: true,
          // A short pause, then one after another, as expenses (owner 2026-12-07).
          cascadeDelay: const Duration(milliseconds: 150),
          cascadeStep: const Duration(milliseconds: 90),
          children: rows,
        ),
        const Gap(Spacing.md),
        _addField(),
        if (done.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: Icon(
                _showDone
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              label: Text(AppLocalizations.of(context)!.planning_checklistDoneCount(done.length)),
              onPressed: () => setState(() => _showDone = !_showDone),
            ),
          ),
        // Always there, so opening it lets the done items grow in.
        AnimatedKeyedColumn(children: [if (_showDone) for (final i in done) _row(i)]),
      ],
    );
  }
}

/// A row's primary-container tint (alpha 0.35) that fades to nothing 2 s
/// after it appears; with reduce motion it goes at once, without fading.
class _PlanningItemHighlight extends StatefulWidget {
  const _PlanningItemHighlight({required this.tinted, required this.child});

  /// False: shown plain (already tinted once on this page).
  final bool tinted;
  final Widget child;

  @override
  State<_PlanningItemHighlight> createState() => _PlanningItemHighlightState();
}

class _PlanningItemHighlightState extends State<_PlanningItemHighlight> {
  late bool _on = widget.tinted;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!_on) return;
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _on = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        color: _on
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : scheme.primaryContainer.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.sm),
      ),
      child: widget.child,
    );
  }
}
