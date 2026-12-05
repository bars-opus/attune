// Planning workspace Round 6: the pick list — hearts that stay private until
// you both heart the same row (plan
// docs/superpowers/plans/2026-12-05-planning-workspace-round6.md).
//
// The server decides everything private: a row says only whether I hearted
// it and whether we both did (then when the match formed). Nothing here
// counts hearts, says who hearted first, or (for names) who added a row.
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_filer_chip.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_pick.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'date_surprise_sheet.dart';

/// The manual the pick list's info button opens: Planning's, whose "Money
/// and big days" section explains private hearts (planning_private_hearts).
const planningPickManualId = 'planning';

/// Rows past which a pick list offers search.
const _searchFrom = 20;

class PickListBlockView extends ConsumerStatefulWidget {
  const PickListBlockView({super.key, required this.args, required this.block, required this.detail, this.menu});

  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;
  final Widget? menu;

  @override
  ConsumerState<PickListBlockView> createState() => _PickListBlockViewState();
}

class _PickListBlockViewState extends ConsumerState<PickListBlockView> {
  final _add = TextEditingController();
  final _search = TextEditingController();

  /// One id per typed row until it is saved, so a retry can't add it twice.
  String _addId = const Uuid().v4();
  bool _adding = false;
  bool _mineOnly = false;

  /// The newest match this device had seen before this visit: newer ones
  /// say "New". Null: none seen yet (every match is new).
  DateTime? _seenBefore;
  bool _seenLoaded = false;

  PlanningBlock get block => widget.block;
  bool get _names => block.pickKind == PlanningPickKind.names;
  String get _prefsKey => 'planning_pick_seen_${block.id}';

  @override
  void initState() {
    super.initState();
    _loadSeen();
  }

  Future<void> _loadSeen() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (!mounted) return;
    setState(() {
      _seenBefore = raw == null ? null : DateTime.tryParse(raw);
      _seenLoaded = true;
    });
  }

  /// The match section has been on screen: remember its newest match.
  Future<void> _markSeen(List<PlanningItem> matches) async {
    final newest = matches.map((m) => m.matchedAt).whereType<DateTime>().fold<DateTime?>(
          null,
          (a, b) => a == null || b.isAfter(a) ? b : a,
        );
    if (newest == null) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = DateTime.tryParse(prefs.getString(_prefsKey) ?? '');
    if (stored == null || newest.isAfter(stored)) {
      await prefs.setString(_prefsKey, newest.toUtc().toIso8601String());
    }
  }

  @override
  void dispose() {
    _add.dispose();
    _search.dispose();
    super.dispose();
  }

  PlanningEntryController get _ctl => ref.read(planningEntryProvider(widget.args).notifier);

  Future<void> _heart(PlanningItem item) async {
    final was = item.matched;
    try {
      final r = await _ctl.setLike(block.id, item, !item.likedByMe);
      if (!mounted || was || !r.matched) return;
      // A new match: a light tap, petals once (none while quiet or with
      // reduce motion), and the words.
      final quiet = ref.read(isQuietProvider);
      ref.read(hapticsProvider).light();
      if (!quiet) showPetalBloom(context, origin: const Offset(0.5, 0.35));
      context.showInfoSnackbar(_names ? 'You both love ${item.text}' : 'You both liked this');
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  Future<void> _submitAdd() async {
    final label = _add.text.trim();
    if (label.isEmpty || _adding) return;
    setState(() => _adding = true);
    try {
      await _ctl.savePick(block.id, id: _addId, label: label);
      if (!mounted) return;
      _add.clear();
      _addId = const Uuid().v4();
    } on PlanningPickDuplicate {
      if (mounted) context.showInfoSnackbar("That's already on the list.");
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _delete(PlanningItem item) async {
    final index = block.items.indexOf(item);
    final ctl = _ctl;
    try {
      await ctl.deleteItem(block.id, item.id);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
      return;
    }
    if (!mounted) return;
    context.showInfoSnackbar(
      'Removed ${item.text}',
      actionLabel: 'Undo',
      onAction: () => ctl.restoreItem(block.id, item.id, index: index),
    );
  }

  Future<void> _open(PlanningItem item) async {
    final members = widget.detail.members;
    final me = ref.read(planningCurrentUserIdProvider);
    // Names never say who added them (owner 2026-12-05); ideas do.
    final addedBy = _names || item.createdBy == null
        ? null
        : MyDateFormat.join([
            'Added by ${item.createdBy == me ? 'you' : planningMemberName(members, item.createdBy)}',
            MyDateFormat.toDate(item.createdAt.toLocal()),
          ]);
    final result = await BottomSheetUtils.showDocumentationBottomSheet<_PickEdit>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      widget: DismissKeyboardOnTap(
          child: _PickSheet(
              item: item,
              names: _names,
              addedBy: addedBy,
              // Round 7: any idea in the Date nights bank can become a plan.
              planDate: widget.detail.entry.isDateBank && ref.read(planningWorkspaceR7OnProvider))),
    );
    if (result == null || !mounted) return;
    if (result.delete) return _delete(item);
    if (result.plan) {
      return planDateFromIdea(context, ref,
          relationshipId: widget.args.relationshipId,
          categoryId: widget.detail.entry.categoryId,
          categoryName: widget.detail.entry.categoryName,
          title: item.text);
    }
    try {
      await _ctl.savePick(block.id, existing: item, label: result.label, note: result.note);
    } on PlanningPickDuplicate {
      if (mounted) context.showInfoSnackbar("That's already on the list.");
    } on PlanningStaleVersion {
      if (mounted) context.showInfoSnackbar('Your partner just changed this. Showing theirs.');
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  void _openManual() {
    final module = DocumentationRegistry.getById(planningPickManualId);
    if (module == null) return;
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      showButtons: false,
      widget: DocumentationTabView(module: module, showDocumentationFirst: true),
    );
  }

  Widget _row(PlanningItem item, {required bool template, bool isNew = false}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = item.likedByMe;
    final tooltip = on
        ? (_names ? 'Loved, only you can see this' : 'Liked, only you can see this')
        : (_names ? 'Love ${item.text}' : 'Like ${item.text}');
    final note = item.details.notes;
    return Dismissible(
      key: ValueKey('pick-swipe-${item.id}'),
      direction: DismissDirection.startToEnd, // swipe right = delete, as everywhere in Planning
      background: Container(
        alignment: Alignment.centerLeft,
        padding: Spacing.horizontalMd,
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
      ),
      confirmDismiss: (_) async {
        await _delete(item);
        return false;
      },
      child: InkWell(
        onTap: () => _open(item),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.text, style: theme.textTheme.bodyLarge),
                    if (note != null && note.isNotEmpty)
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (isNew)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                  child: Text('New', style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary)),
                ),
              if (!template)
                IconButton(
                  key: ValueKey('pick-heart-${item.id}'),
                  tooltip: tooltip,
                  isSelected: on,
                  icon: Icon(Icons.favorite_border_rounded, color: scheme.onSurfaceVariant),
                  selectedIcon: Icon(Icons.favorite_rounded, color: scheme.primary),
                  onPressed: () => _heart(item),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = ref.watch(planningWorkspaceR6OnProvider);
    final heading = Row(
      children: [
        Expanded(child: Text(block.title ?? (_names ? 'Names we like' : 'Ideas'), style: theme.textTheme.titleMedium)),
        if (on && DocumentationRegistry.getById(planningPickManualId) != null)
          IconButton(
            tooltip: 'How hearts work',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: _openManual,
          ),
        if (widget.menu != null) widget.menu!,
      ],
    );
    // Flag off: a plain list of names, nothing to act on.
    if (!on) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          for (final i in block.items)
            Padding(padding: const EdgeInsets.symmetric(vertical: Spacing.xs), child: Text(i.text)),
        ],
      );
    }
    final template = widget.detail.entry.isTemplate;
    final searching = block.items.length > _searchFrom;
    final query = searching ? _search.text : '';
    final groups = planningPickGroups(block.items, mineOnly: _mineOnly, query: query);
    if (groups.matches.isNotEmpty && _seenLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _markSeen(groups.matches));
    }
    final shown = groups.matches.length + groups.rest.length;
    bool isNew(PlanningItem m) =>
        _seenLoaded && m.matchedAt != null && (_seenBefore == null || m.matchedAt!.isAfter(_seenBefore!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        Text(
          template
              ? (_names ? 'Hearts are added in each plan, not the template.' : 'Likes are added in each plan, not the template.')
              : (_names
                  ? 'Your hearts are private. A name shows here as loved only when you both heart it.'
                  : 'Your likes are private. An idea shows as liked only when you both like it.'),
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const Gap(Spacing.sm),
        if (!template && block.items.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: AppFilterChip(
              label: _names ? 'Only my hearts' : 'Only my likes',
              selected: _mineOnly,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onSelected: (v) => setState(() => _mineOnly = v),
            ),
          ),
        if (searching) ...[
          const Gap(Spacing.xs),
          SearchFormField(
            controller: _search,
            hintText: _names ? 'Search names' : 'Search ideas',
            onChanged: (_) => setState(() {}),
            onClearPressed: () => setState(_search.clear),
          ),
          if (query.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Text(
                '$shown ${_names ? (shown == 1 ? 'name' : 'names') : (shown == 1 ? 'idea' : 'ideas')}',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
        // One column for both parts, so a row glides between them when a
        // match forms or breaks.
        AnimatedKeyedColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (groups.matches.isNotEmpty)
              Padding(
                key: const ValueKey('pick-match-heading'),
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Text(planningPickMatchLabel(block.pickKind), style: theme.textTheme.titleSmall),
              ),
            for (final m in groups.matches)
              KeyedSubtree(key: ValueKey('pick-${m.id}'), child: _row(m, template: template, isNew: isNew(m))),
            if (groups.matches.isNotEmpty && groups.rest.isNotEmpty)
              const SizedBox(key: ValueKey('pick-gap'), height: Spacing.sm),
            for (final r in groups.rest)
              KeyedSubtree(key: ValueKey('pick-${r.id}'), child: _row(r, template: template)),
          ],
        ),
        const Gap(Spacing.sm),
        AppTextFormField(
          key: const ValueKey('pick-add'),
          controller: _add,
          label: _names ? 'Add a name' : 'Add an idea',
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [CodePointLengthFormatter(120)],
          onFieldSubmitted: (_) => _submitAdd(),
          suffixIcon: IconButton(
            tooltip: _names ? 'Add name' : 'Add idea',
            icon: const Icon(Icons.add_rounded),
            onPressed: _submitAdd,
          ),
        ),
      ],
    );
  }
}

/// What the row sheet chose: Save (label and note) or Delete.
class _PickEdit {
  const _PickEdit.save(this.label, this.note)
      : delete = false,
        plan = false;
  const _PickEdit.remove()
      : delete = true,
        plan = false,
        label = '',
        note = null;

  /// Round 7: "Plan this date" (the bank only).
  const _PickEdit.plan()
      : delete = false,
        plan = true,
        label = '',
        note = null;

  final bool delete;
  final bool plan;
  final String label;
  final String? note;
}

class _PickSheet extends StatefulWidget {
  const _PickSheet({required this.item, required this.names, required this.addedBy, this.planDate = false});

  final PlanningItem item;

  /// Offer "Plan this date" (the Date nights ideas bank, Round 7).
  final bool planDate;
  final bool names;
  final String? addedBy;

  @override
  State<_PickSheet> createState() => _PickSheetState();
}

class _PickSheetState extends State<_PickSheet> {
  late final _label = TextEditingController(text: widget.item.text);
  late final _note = TextEditingController(text: widget.item.details.notes ?? '');
  bool _tried = false;

  @override
  void dispose() {
    _label.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final label = _label.text.trim();
    if (label.isEmpty) {
      setState(() => _tried = true);
      return;
    }
    popPlanningSheet(context, _PickEdit.save(label, _note.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelColor = scheme.onSurface.withValues(alpha: 0.6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: widget.names ? 'Name' : 'Idea', actionLabel: 'Save', onPressed: _save),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextFormField(
                  key: const ValueKey('pick-sheet-label'),
                  controller: _label,
                  label: widget.names ? 'Name' : 'Idea',
                  labelColor: labelColor,
                  inputFormatters: [CodePointLengthFormatter(120)],
                  errorText: _tried && _label.text.trim().isEmpty ? 'Write something' : null,
                  onChanged: (_) => setState(() {}),
                ),
                const Gap(Spacing.sm),
                AppTextFormField(
                  key: const ValueKey('pick-sheet-note'),
                  controller: _note,
                  label: 'Note',
                  hintText: widget.names ? 'What it means, who it honours…' : 'Anything to remember',
                  labelColor: labelColor,
                  minLines: 2,
                  maxLines: 6,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  inputFormatters: [CodePointLengthFormatter(2000)],
                ),
                if (widget.addedBy != null) ...[
                  const Gap(Spacing.sm),
                  Text(widget.addedBy!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
                if (widget.planDate) ...[
                  const Gap(Spacing.sm),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const ValueKey('pick-sheet-plan-date'),
                      icon: const Icon(Icons.event_available_rounded),
                      label: const Text('Plan this date'),
                      onPressed: () => popPlanningSheet(context, const _PickEdit.plan()),
                    ),
                  ),
                ],
                const Gap(Spacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: scheme.error),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete'),
                    onPressed: () => popPlanningSheet(context, const _PickEdit.remove()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
