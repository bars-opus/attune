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
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/date_idea_library.dart';
import '../../domain/planning_idea_icon.dart';
import '../../domain/planning_pick.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'date_idea_library_view.dart';
import 'date_surprise_sheet.dart';
import 'link_block_view.dart' show PlanningPreviewImage;
import 'package:attune/i10n/generated/app_localizations.dart';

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
      context.showInfoSnackbar(_names
          ? AppLocalizations.of(context)!.planning_pickListBothLoveName(item.text)
          : AppLocalizations.of(context)!.planning_pickListBothLiked);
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
      if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_pickListAlreadyOnList);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  /// A library idea onto the couple's list (owner 2026-12-07), or the one
  /// already there by that name. Null when it failed (said here).
  Future<PlanningItem?> _addLibrary(DateIdea idea) async {
    PlanningItem? there() => block.items
        .where((i) => dateIdeaNameKey(i.text) == dateIdeaNameKey(idea.title(AppLocalizations.of(context)!)))
        .firstOrNull;
    final had = there();
    if (had != null) return had;
    try {
      return await _ctl.savePick(block.id, id: const Uuid().v4(), label: idea.title(AppLocalizations.of(context)!));
    } on PlanningPickDuplicate {
      return there();
    } catch (e) {
      if (mounted) showPlanningError(context, e);
      return null;
    }
  }

  /// The library's heart: added to the list and liked, as any idea.
  Future<void> _heartLibrary(DateIdea idea) async {
    final item = await _addLibrary(idea);
    if (item == null || !mounted || item.likedByMe) return;
    await _heart(item);
  }

  Future<void> _openLibrary(DateIdea idea) async {
    final choice = await showDateIdeaSheet(context, idea);
    if (choice == null || !mounted) return;
    final item = await _addLibrary(idea);
    if (item == null || !mounted) return;
    if (choice == DateIdeaChoice.add) {
      context.showInfoSnackbar(
          AppLocalizations.of(context)!.planning_pickListAddedToIdeas(idea.title(AppLocalizations.of(context)!)));
      return;
    }
    await planDateFromIdea(context, ref,
        relationshipId: widget.args.relationshipId,
        categoryId: widget.detail.entry.categoryId,
        categoryName: widget.detail.entry.categoryName,
        idea: item);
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
      AppLocalizations.of(context)!.planning_pickListRemoved(item.text),
      actionLabel: AppLocalizations.of(context)!.todos_undo,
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
            item.createdBy == me
                ? AppLocalizations.of(context)!.planning_pickListAddedByYou
                : AppLocalizations.of(context)!
                    .planning_pickListAddedBy(planningMemberName(context, members, item.createdBy)),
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
              // Date nights v2: an idea can hold a link.
              link: block.pickKind == PlanningPickKind.ideas,
              // Round 7: any idea in the Date nights bank can become a plan.
              planDate: widget.detail.entry.isDateBank && ref.read(planningWorkspaceR7OnProvider),
              // A library idea explains itself (owner 2026-12-07).
              about: block.pickKind == PlanningPickKind.ideas ? dateIdeaNamed(item.text) : null)),
    );
    if (result == null || !mounted) return;
    if (result.delete) return _delete(item);
    if (result.plan) {
      return planDateFromIdea(context, ref,
          relationshipId: widget.args.relationshipId,
          categoryId: widget.detail.entry.categoryId,
          categoryName: widget.detail.entry.categoryName,
          idea: item);
    }
    try {
      await _ctl.savePick(block.id, existing: item, label: result.label, note: result.note, url: result.url);
    } on PlanningPickDuplicate {
      if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_pickListAlreadyOnList);
    } on PlanningStaleVersion {
      if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_pickListPartnerChanged);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  Widget _row(PlanningItem item,
      {required bool template, bool isNew = false, Map<String, DateTime> lastDates = const {}}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = item.likedByMe;
    final l = AppLocalizations.of(context)!;
    final tooltip = on
        ? (_names ? l.planning_pickListLovedPrivate : l.planning_pickListLikedPrivate)
        : (_names ? l.planning_pickListLoveName(item.text) : l.planning_pickListLikeIdea(item.text));
    final note = item.details.notes;
    // Date nights v2: the idea's link (as a wish shows it) and when it was
    // last done.
    final url = _names ? null : item.url;
    final preview = item.linkPreview;
    final image = url != null && preview != null && preview.isOk ? preview.imagePath : null;
    final host = url == null ? null : (preview?.isOk == true ? preview!.host : null) ?? Uri.tryParse(url)?.host;
    final last = lastDates[item.id];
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
      // The app's standard row, as expenses (owner 2026-12-07): the idea's
      // icon (or its link's picture), the name, its note, then the heart.
      child: InfoRowWidget(
        title: item.text,
        titleStyle: theme.textTheme.titleSmall?.copyWith(
          color: scheme.onSurface,
          fontSize: 14.sp,
          fontWeight: FontWeight.normal,
        ),
        subtitle: note ?? '',
        titleMaxLines: 2,
        subTitleMaxLines: 2,
        showDivider: false,
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
        onTap: () => _open(item),
        leadingWidget: KeyedSubtree(
          key: ValueKey('pick-icon-${item.id}'),
          child: image != null
              ? SizedBox(width: 40, height: 40, child: PlanningPreviewImage(path: image, aspectRatio: 1))
              : ExcludeSemantics(
                  // Larger, each kind of idea in its own colour (owner
                  // 2026-12-07); names in rose.
                  child: Builder(builder: (context) {
                    final tone = planningTone(context, _names ? 'rose' : planningIdeaColor(item.text));
                    return CircleAvatar(
                      radius: 20,
                      backgroundColor: tone.container,
                      child: Icon(
                        _names ? Icons.child_care_rounded : planningIdeaIcon(item.text),
                        size: 22,
                        color: tone.onContainer,
                      ),
                    );
                  }),
                ),
        ),
        bottomWidget: (host == null || host.isEmpty) && last == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (host != null && host.isNotEmpty)
                    Row(
                      children: [
                        Icon(Icons.link_rounded, size: 14, color: scheme.primary),
                        const Gap(Spacing.xs),
                        Flexible(
                          child: Text(host, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary)),
                        ),
                      ],
                    ),
                  if (last != null)
                    Text(
                      planningLastTimeLabel(AppLocalizations.of(context)!, last),
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                ],
              ),
        trailing: !isNew && template
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isNew)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                      child: Text(l.planning_pickListNew, style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary)),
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
    );
  }

  /// A row on the grey container: [first] holds its top corners, [last] its
  /// bottom ones, with a little room inside; dividers between the rest.
  Widget _greyRow(PlanningItem item, Widget row, {required Key boxKey, required bool first, required bool last}) {
    const r = Radius.circular(BorderRadiusTokens.md);
    return Container(
      key: boxKey,
      padding: EdgeInsetsDirectional.only(
        start: Spacing.md,
        top: first ? Spacing.xs : 0,
        bottom: last ? Spacing.xs : 0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _matchGrey(Theme.of(context).colorScheme),
        borderRadius: first || last ? BorderRadius.vertical(top: first ? r : Radius.zero, bottom: last ? r : Radius.zero) : null,
      ),
      child: _divided(item, last: last, row),
    );
  }

  /// A row and the divider under it, moving together; none under the last
  /// of its group (owner 2026-12-07, as expenses).
  Widget _divided(PlanningItem item, Widget row, {required bool last}) => last
      ? row
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [row, AppDivider(key: ValueKey('pick-divider-${item.id}'))],
        );

  /// The matches' container: the checklist item box's grey.
  static Color _matchGrey(ColorScheme scheme) => scheme.onSurface.withValues(alpha: 0.05);

  /// One of the bank's cards: the plan's own card style (flat, a checklist's
  /// room inside), as planning_entry_screen draws every other block.
  Widget _bankCard(Key key, Widget child) => CardInkWell(
        key: key,
        elevation: 0,
        margin: EdgeInsets.zero,
        child: Padding(padding: const EdgeInsets.symmetric(vertical: Spacing.sm), child: child),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = ref.watch(planningWorkspaceR6OnProvider);
    final heading = Row(
      children: [
        Expanded(child: Text(block.title ?? (_names ? AppLocalizations.of(context)!.planning_pickListDefaultTitleNames : AppLocalizations.of(context)!.planning_pickListDefaultTitleIdeas), style: theme.textTheme.titleMedium)),
        // No info button here (owner 2026-12-07): the privacy note below
        // is the app's info box and opens how hearts work.
        if (widget.menu != null) widget.menu!,
      ],
    );
    // The flag still loading (it answers late after a restart): the app's
    // skeleton, so the plain list never flashes before the real one
    // (owner 2026-12-07).
    if (!ref.watch(planningWorkspaceR6Provider).hasValue) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
            child: SchimmerSkeletonLines(semanticsLabel: AppLocalizations.of(context)!.planning_pickListLoadingList),
          ),
        ],
      );
    }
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
    // Date nights v2: "Last time" in the bank only; none while it loads or
    // if it fails.
    final lastDates = widget.detail.entry.isDateBank && !_names && ref.watch(planningWorkspaceR7OnProvider)
        ? ref.watch(planningIdeaLastDatesProvider(block.id)).valueOrNull ?? const <String, DateTime>{}
        : const <String, DateTime>{};
    // The Date nights bank: the idea library under the couple's own ideas
    // (owner 2026-12-07), searched together, so search is always there.
    final bank = widget.detail.entry.isDateBank && !_names && !template && ref.watch(planningWorkspaceR7OnProvider);
    // The bank's search is in the app bar (owner 2026-12-07).
    final searching = block.items.length > _searchFrom && !bank;
    final bankSearch = bank ? ref.watch(planningIdeaSearchProvider(widget.args.entryId)) : null;
    final query = bank ? bankSearch ?? '' : (searching ? _search.text : '');
    // Searching the bank: the note and chips step aside so results start at
    // the top (owner 2026-12-07).
    final searchOpen = bankSearch != null;
    final groups = planningPickGroups(block.items, mineOnly: _mineOnly && !searchOpen, query: query);
    if (groups.matches.isNotEmpty && _seenLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _markSeen(groups.matches));
    }
    final shown = groups.matches.length + groups.rest.length;
    bool isNew(PlanningItem m) =>
        _seenLoaded && m.matchedAt != null && (_seenBefore == null || m.matchedAt!.isAfter(_seenBefore!));
    final addInput = AppTextFormField(
          key: const ValueKey('pick-add'),
          controller: _add,
          label: _names ? AppLocalizations.of(context)!.planning_pickListAddNameLabel : AppLocalizations.of(context)!.planning_pickListAddIdeaLabel,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [CodePointLengthFormatter(120)],
          onFieldSubmitted: (_) => _submitAdd(),
          suffixIcon: IconButton(
            tooltip: _names ? AppLocalizations.of(context)!.planning_pickListAddNameTooltip : AppLocalizations.of(context)!.planning_pickListAddIdeaTooltip,
            icon: const Icon(Icons.add_rounded),
            onPressed: _submitAdd,
          ),
        );
    final addField = <Widget>[const Gap(Spacing.sm), addInput];
    final top = <Widget>[
        heading,
        const Gap(Spacing.xs),
        // One column for the note, the chip, search and both parts: they
        // settle in one after another as the plan opens, as a table's rows
        // and the bills (owner 2026-12-07), and a row glides between the
        // parts when a match forms or breaks.
        AnimatedKeyedColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          cascadeIn: true,
          cascadeDelay: const Duration(milliseconds: 150),
          cascadeStep: const Duration(milliseconds: 90),
          children: [
            // The bank's note sits above its card (planning_entry_screen).
            if (!searchOpen && !bank)
            KeyedSubtree(
              key: const ValueKey('pick-note'),
              child: PlanningPickNote(
                text: template
                    ? (_names
                        ? AppLocalizations.of(context)!.planning_pickListTemplateNoteNames
                        : AppLocalizations.of(context)!.planning_pickListTemplateNoteIdeas)
                    : (_names ? AppLocalizations.of(context)!.planning_pickListPrivacyNames : null),
              ),
            ),
            if (!template && block.items.isNotEmpty && !searchOpen)
              Padding(
                key: const ValueKey('pick-only-mine'),
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppFilterChip(
                    label: _names ? AppLocalizations.of(context)!.planning_pickListOnlyMyHearts : AppLocalizations.of(context)!.planning_pickListOnlyMyLikes,
                    selected: _mineOnly,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (v) => setState(() => _mineOnly = v),
                  ),
                ),
              ),
            if (searching)
              Padding(
                key: const ValueKey('pick-search'),
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: SearchFormField(
                  controller: _search,
                  hintText: _names ? AppLocalizations.of(context)!.planning_pickListSearchNames : AppLocalizations.of(context)!.planning_pickListSearchIdeas,
                  onChanged: (_) => setState(() {}),
                  onClearPressed: () => setState(_search.clear),
                ),
              ),
            if (searching && query.trim().isNotEmpty)
              Padding(
                key: const ValueKey('pick-search-count'),
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Text(
                  _names
                      ? AppLocalizations.of(context)!.planning_pickListSearchCountNames(shown)
                      : AppLocalizations.of(context)!.planning_pickListSearchCountIdeas(shown),
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            // "You both liked this" and its rows on one grey container, the
            // checklist item box's grey (owner 2026-12-07): the heading
            // holds its top corners, the last match its bottom ones.
            if (groups.matches.isNotEmpty)
              Padding(
                key: const ValueKey('pick-match-heading'),
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Container(
                  key: const ValueKey('pick-match-box-heading'),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.xs),
                  decoration: BoxDecoration(
                    color: _matchGrey(scheme),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(BorderRadiusTokens.md)),
                  ),
                  child: Text(planningPickMatchLabel(AppLocalizations.of(context)!, block.pickKind), style: theme.textTheme.titleSmall),
                ),
              ),
            for (final (i, m) in groups.matches.indexed)
              KeyedSubtree(
                key: ValueKey('pick-${m.id}'),
                child: _greyRow(
                  m,
                  boxKey: ValueKey('pick-match-box-${m.id}'),
                  first: false, // the heading holds the top corners
                  last: i == groups.matches.length - 1,
                  _row(m, template: template, isNew: isNew(m), lastDates: lastDates),
                ),
              ),
            if (!bank && groups.matches.isNotEmpty && groups.rest.isNotEmpty)
              const SizedBox(key: ValueKey('pick-gap'), height: Spacing.sm),
            // The rest on their own grey container too (owner 2026-12-07);
            // in the bank, in their categories below instead.
            if (!bank)
            for (final (i, r) in groups.rest.indexed)
              KeyedSubtree(
                key: ValueKey('pick-${r.id}'),
                child: _greyRow(
                  r,
                  boxKey: ValueKey('pick-rest-box-${r.id}'),
                  first: i == 0,
                  last: i == groups.rest.length - 1,
                  _row(r, template: template, lastDates: lastDates),
                ),
              ),
          ],
        ),
    ];
    if (!bank) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...top, ...addField]);
    }
    // The bank in two cards (owner 2026-12-07): its likes ("Only my likes",
    // "You both liked this") on one, then the categories, theirs and the
    // library's, on a larger one below. Searching, the first steps aside
    // unless a match is found.
    final library = DateIdeaLibraryView(
            query: query,
            ownItems: groups.rest,
            onList: {for (final i in block.items) dateIdeaNameKey(i.text)},
            ownRow: (r) => KeyedSubtree(
              key: ValueKey('pick-${r.id}'),
              child: _row(r, template: template, lastDates: lastDates),
            ),
            mineOnly: _mineOnly && !searchOpen,
            searching: searchOpen,
            topGap: 0,
            addField: addInput,
            onHeart: _heartLibrary,
            onOpen: _openLibrary,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!searchOpen || groups.matches.isNotEmpty) ...[
          _bankCard(const ValueKey('pick-bank-likes-card'), Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: top)),
          const Gap(Spacing.smMd),
        ],
        _bankCard(const ValueKey('pick-bank-ideas-card'), library),
      ],
    );
  }
}

/// What the row sheet chose: Save (label and note) or Delete.
class _PickEdit {
  const _PickEdit.save(this.label, this.note, [this.url])
      : delete = false,
        plan = false;
  const _PickEdit.remove()
      : delete = true,
        plan = false,
        label = '',
        note = null,
        url = null;

  /// Round 7: "Plan this date" (the bank only).
  const _PickEdit.plan()
      : delete = false,
        plan = true,
        label = '',
        note = null,
        url = null;

  final bool delete;
  final bool plan;
  final String label;
  final String? note;

  /// Date nights v2: the idea's link, normalized; '' clears it; null for a
  /// name (no link field).
  final String? url;
}

class _PickSheet extends StatefulWidget {
  const _PickSheet(
      {required this.item,
      required this.names,
      required this.addedBy,
      this.planDate = false,
      this.link = false,
      this.about});

  /// The library idea this one is, shown as what it is and what to do.
  final DateIdea? about;

  final PlanningItem item;

  /// Offer a Link field (an ideas list, Date nights v2).
  final bool link;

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
  late final _url = TextEditingController(text: widget.item.url ?? '');
  bool _tried = false;

  String? get _urlError => _url.text.trim().isEmpty ? null : planningUrlError(context, _url.text);

  @override
  void dispose() {
    _label.dispose();
    _note.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    final label = _label.text.trim();
    if (label.isEmpty || (widget.link && _urlError != null)) {
      setState(() => _tried = true);
      return;
    }
    final url = !widget.link
        ? null
        : _url.text.trim().isEmpty
            ? ''
            : normalizePlanningUrl(_url.text)!;
    popPlanningSheet(context, _PickEdit.save(label, _note.text.trim(), url));
  }

  /// A flat card, as the expense sheet's.
  Widget _card(Widget child, {double vertical = Spacing.lg}) => CardInkWell(
        elevation: 0,
        semanticContainer: false,
        margin: EdgeInsets.zero,
        padding: EdgeInsets.symmetric(horizontal: Spacing.md, vertical: vertical),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelColor = scheme.onSurface.withValues(alpha: 0.6);
    final l = AppLocalizations.of(context)!;
    final labelError = _tried && _label.text.trim().isEmpty ? l.planning_pickListWriteSomething : null;
    final urlError = _tried || _url.text.isNotEmpty ? _urlError : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: widget.names ? l.planning_pickListSheetNameTitle : '', actionLabel: l.commonSave, onPressed: _save),
        Flexible(
          child: SingleChildScrollView(
            // Room under the fields for the keyboard, so they scroll into
            // view (as the expense sheet).
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom + Spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Flat cards, as the expense sheet (owner 2026-12-07): the
                // idea and its note; its link; then what to do with it.
                const Gap(Spacing.lg),
                _card(Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextFormField(
                      key: const ValueKey('pick-sheet-label'),
                      controller: _label,
                      label: widget.names ? l.planning_pickListSheetNameTitle : l.planning_pickListSheetIdea,
                      labelColor: labelColor,
                      height: labelError == null ? FormTokens.compactFieldHeight : null,
                      inputFormatters: [CodePointLengthFormatter(120)],
                      errorText: labelError,
                      onChanged: (_) => setState(() {}),
                    ),
                    const Gap(Spacing.sm),
                    AppTextFormField(
                      key: const ValueKey('pick-sheet-note'),
                      controller: _note,
                      label: l.planning_pickListSheetNote,
                      hintText: widget.names ? l.planning_pickListSheetNoteHintNames : l.planning_pickListSheetNoteHintIdeas,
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
                  ],
                )),
                if (widget.about != null) ...[
                  const Gap(Spacing.sm),
                  DateIdeaAboutCard(idea: widget.about!),
                ],
                if (widget.link) ...[
                  const Gap(Spacing.sm),
                  _card(AppTextFormField(
                    key: const ValueKey('pick-sheet-link'),
                    controller: _url,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    enableSuggestions: false,
                    label: l.planning_pickListSheetLink,
                    hintText: l.planning_pickListSheetLinkHint,
                    labelColor: labelColor,
                    height: urlError == null ? FormTokens.compactFieldHeight : null,
                    errorText: urlError,
                    inputFormatters: [CodePointLengthFormatter(2048)],
                    onChanged: (_) => setState(() {}),
                  )),
                ],
                const Gap(Spacing.sm),
                // The actions as the app's rows, a divider between.
                _card(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InfoRowWidget(
                        key: const ValueKey('pick-sheet-delete'),
                        icon: Icons.delete_outline_rounded,
                        showAvatar: false,
                        iconSize: 20.h,
                        iconColor: scheme.error,
                        title: l.planning_pickListSheetDelete,
                        titleFontColor: scheme.error,
                        subtitle: '',
                        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                        showDivider: false,
                        onTap: () => popPlanningSheet(context, const _PickEdit.remove()),
                      ),
                    ],
                  ),
                  vertical: Spacing.sm,
                ),
                // Plan this date last, its own button as in Surprise us, well
                // clear of Delete (owner 2026-12-07).
                if (widget.planDate) ...[
                  const Gap(Spacing.xl),
                  AppButton(
                    key: const ValueKey('pick-sheet-plan-date'),
                    label: l.planning_pickListSheetPlanDate,
                    iconData: Icons.event_available_rounded,
                    onPressed: () => popPlanningSheet(context, const _PickEdit.plan()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The pick list's privacy note in the app's info box (owner 2026-12-07).
/// Tapping it opens how hearts work, when the manual has it.
class PlanningPickNote extends StatelessWidget {
  const PlanningPickNote({super.key, this.text});

  /// The note; null reads the ideas list's privacy note.
  final String? text;

  void _openManual(BuildContext context) {
    final module = DocumentationRegistry.getById(planningPickManualId);
    if (module == null) return;
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      showButtons: false,
      widget: DocumentationTabView(module: module, showDocumentationFirst: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canOpen = DocumentationRegistry.getById(planningPickManualId) != null;
    final box = SemanticContainerWidget(
      title: '',
      content: '',
      icon: Icons.info_outline_rounded,
      backgroundColor: scheme.info.withValues(alpha: 0.1),
      borderColor: scheme.info,
      iconColor: scheme.info,
      textTheme: theme.textTheme,
      child: Text(text ?? AppLocalizations.of(context)!.planning_pickListPrivacyIdeas, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface)),
    );
    if (!canOpen) return box;
    return Semantics(
      button: true,
      hint: AppLocalizations.of(context)!.planning_pickListNoteOpensHearts,
      child: InkWell(
        // The info box's own corners.
        borderRadius: BorderRadius.circular(BorderRadiusTokens.lg.r),
        onTap: () => _openManual(context),
        child: box,
      ),
    );
  }
}

/// The Date nights ideas bank draws its own two cards (owner 2026-12-07);
/// the plan leaves it unwrapped. Only once the flag has answered, so the
/// loading skeleton and the plain list keep the plan's card.
bool planningBankDrawsOwnCards(WidgetRef ref, PlanningEntryDetail d, PlanningBlock b) =>
    b.type == PlanningBlockType.pickList &&
    b.pickKind == PlanningPickKind.ideas &&
    d.entry.isDateBank &&
    !d.entry.isTemplate &&
    ref.watch(planningWorkspaceR6Provider).hasValue &&
    ref.watch(planningWorkspaceR6OnProvider) &&
    ref.watch(planningWorkspaceR7OnProvider);
