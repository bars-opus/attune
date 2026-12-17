import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/notes/note_section.dart';
import 'package:attune/core/notes/note_sections.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'package:gap/gap.dart';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_fab.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_models.dart';
import '../../data/planning_repository.dart' show PlanningRepository;
import '../../domain/planning_date_nights.dart';
import '../../domain/date_idea_library.dart';
import '../widgets/link_block_view.dart' show PlanningPreviewImage;
import '../planning_contact_share.dart'
    show planningPlanSendEnabledProvider, sendPlanningPlanInChat;
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import '../widgets/category_editor_sheet.dart';
import '../widgets/date_surprise_sheet.dart';
import '../widgets/planning_entry_actions.dart';
import '../widgets/planning_skeletons.dart';
import '../widgets/planning_new_plan_sheet.dart';
import 'planning_entry_screen.dart';
import 'package:attune/core/ui/text/large_text.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

enum _Menu { closed, editTemplate, edit, hide, reset, delete }

class PlanningCategoryScreen extends ConsumerStatefulWidget {
  const PlanningCategoryScreen({
    super.key,
    required this.relationshipId,
    required this.category,
    this.startNew = false,
  });
  final String relationshipId;
  final PlanningCategory category;

  /// Opened from the calendar's "Start a plan" (owner 2026-12-08): the New
  /// plan sheet (or a new note, in Notes) opens straight away, as if + was
  /// tapped here.
  final bool startNew;

  @override
  ConsumerState<PlanningCategoryScreen> createState() =>
      _PlanningCategoryScreenState();
}

class _PlanningCategoryScreenState
    extends ConsumerState<PlanningCategoryScreen> {
  late PlanningCategory _category = widget.category;

  PlanningEntriesArgs get _open => (
    relationshipId: widget.relationshipId,
    categoryId: _category.id,
    group: 'open',
  );
  PlanningEntriesArgs get _closed => (
    relationshipId: widget.relationshipId,
    categoryId: _category.id,
    group: 'closed',
  );

  // No "seen" write here: the dots are per plan since 2026-10-18, and
  // opening a plan (get_planning_entry) is what clears them.

  bool get _isNotes => _category.seedKey == 'notes';

  @override
  void initState() {
    super.initState();
    if (widget.startNew) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startNewOnArrival());
    }
  }

  /// The New plan sheet waits for this screen to finish sliding in, then a
  /// short beat, so the two moves don't run over each other (owner
  /// 2026-12-08: it glitched when they did).
  Future<void> _startNewOnArrival() async {
    if (!mounted) return;
    final animation = ModalRoute.of(context)?.animation;
    if (animation != null && animation.status != AnimationStatus.completed) {
      final arrived = Completer<void>();
      void listener(AnimationStatus status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          animation.removeStatusListener(listener);
          if (!arrived.isCompleted) arrived.complete();
        }
      }

      animation.addStatusListener(listener);
      await arrived.future;
    }
    if (!mounted) return;
    if (!MediaQuery.disableAnimationsOf(context)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    // Left already (back tapped while it slid in): nothing to open.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _isNotes ? _newNote() : _newEntry();
  }

  void _openEntry(String entryId, {bool openEditor = false}) =>
      Navigator.of(context).push(
        planningRoute(
          PlanningEntryScreen(
            relationshipId: widget.relationshipId,
            entryId: entryId,
            // The title is there from the first frame, so it can fly in.
            categoryId: _category.id,
            categoryName: _category.name,
            openEditor: openEditor,
          ),
        ),
      );

  /// Notes skip the template choice: a blank sheet opens straight into the
  /// editor, and its title comes from the first line on save.
  bool _creatingNote = false;

  Future<void> _newNote() async {
    if (_creatingNote) return; // a double-tap must not make two notes
    _creatingNote = true;
    try {
      final detail = await ref
          .read(planningRepositoryProvider)
          .createEntry(
            id: const Uuid().v4(),
            categoryId: _category.id,
            title: planningNewNoteTitle,
            useTemplate: true,
            currency: planningDeviceCurrency(),
          );
      ref.invalidate(planningEntriesProvider(_open));
      if (mounted) _openEntry(detail.entry.id, openEditor: true);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      _creatingNote = false;
    }
  }

  Future<void> _newEntry() async {
    // One currency for the question's amounts and the plan.
    final currency = planningDeviceCurrency();
    // Date nights (owner 2026-12-07): the title suggests library ideas, and
    // "Need an idea?" opens the ideas instead.
    final dateNights = ref.read(planningWorkspaceR7OnProvider) && _category.seedKey == 'date_nights';
    final bank = dateNights
        ? ref.read(planningDateNightsProvider((relationshipId: widget.relationshipId, categoryId: _category.id)))
            .valueOrNull
            ?.ideasEntryId
        : null;
    // Subscriptions phase 3: a plan from the template needs Couples. Read
    // once the plan state has loaded, so a cold start never shows it open.
    final templateLocked = !await premiumAllows(ref, PremiumNeed.couples);
    if (!mounted) return;
    final draft = await showPlanningNewPlanSheet(
      context,
      templateKey: _category.templateKey,
      currency: currency,
      dateIdeas: dateNights,
      onBrowseIdeas: bank == null ? null : () => _openEntry(bank),
      templateLocked: templateLocked,
      unlockTemplate:
          (sheetContext) =>
              ensurePremium(sheetContext, ref, PremiumNeed.couples),
    );
    if (draft == null || !mounted) return;
    try {
      final repo = ref.read(planningRepositoryProvider);
      final detail = await repo.createEntry(
            id: const Uuid().v4(),
            categoryId: _category.id,
            title: draft.title,
            useTemplate: draft.useTemplate,
            currency: currency,
            answers: draft.answers,
          );
      if (draft.idea case final idea?) await _addIdeaToPlan(repo, detail, idea);
      ref.invalidate(planningEntriesProvider(_open));
      if (mounted) _openEntry(detail.entry.id);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  /// A picked library idea into the new plan's "The plan": what it is and
  /// things to try. The plan stands without it if this fails.
  Future<void> _addIdeaToPlan(PlanningRepository repo, PlanningEntryDetail detail, DateIdea idea) async {
    final text = detail.blocks
        .where((b) => b.type == PlanningBlockType.text && (b.plainText ?? '').trimLeft().startsWith('The plan'))
        .firstOrNull;
    if (text == null) return;
    try {
      await repo.updateBlock(
        id: text.id,
        version: text.version,
        payload: {...text.payload, 'delta': dateIdeaPlanDelta(AppLocalizations.of(context)!, text.payload['delta'] as List? ?? const [], idea)},
      );
    } catch (_) {}
  }

  Future<void> _menu(_Menu action) async {
    final repo = ref.read(planningRepositoryProvider);
    final l = AppLocalizations.of(context)!;
    try {
      switch (action) {
        case _Menu.closed:
          await Navigator.of(context).push(
            planningRoute(
              _ClosedEntriesScreen(args: _closed, category: _category, onOpen: _openEntry),
            ),
          );
        case _Menu.editTemplate:
          if (_category.templateEntryId != null)
            _openEntry(_category.templateEntryId!);
        case _Menu.edit:
          final d = await showCategoryEditorSheet(
            context,
            initial: (
              name: _category.name,
              icon: _category.icon,
              color: _category.color,
            ),
          );
          if (d == null) return;
          final updated = await repo.updateCategory(
            id: _category.id,
            name: d.name,
            icon: d.icon,
            color: d.color,
          );
          setState(
            () =>
                _category = _category.copyWith(
                  name: updated.name,
                  icon: updated.icon,
                  color: updated.color,
                ),
          );
        case _Menu.hide:
          await repo.setCategoryHidden(_category.id, hidden: !_category.hidden);
          setState(
            () => _category = _category.copyWith(hidden: !_category.hidden),
          );
        case _Menu.reset:
          final ok = await planningConfirm(
            context,
            title: l.planning_catScrResetTitle,
            message: l.planning_catScrResetBody,
            confirmText: l.planning_catScrResetConfirm,
          );
          if (ok) await repo.resetTemplate(_category.id);
        case _Menu.delete:
          final n = _category.entryCount;
          final ok = await planningConfirm(
            context,
            title: l.planning_catScrDeleteTitle(_category.name, n),
            message: l.planning_catScrDeleteBody,
            confirmText: l.planning_catScrDeleteConfirm,
            destructive: true,
          );
          if (!ok) return;
          await repo.deleteCategory(_category.id);
          if (mounted) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    } finally {
      ref.invalidate(planningHomeProvider(widget.relationshipId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final open = ref.watch(planningEntriesProvider(_open));
    // Round 7: the ideas bank is the card above, never a plan row.
    final r7 = ref.watch(planningWorkspaceR7OnProvider);
    final dateNights = r7 && _category.seedKey == 'date_nights';
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CircleAppBar(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        title: PlanningCategoryTitle(
          categoryId: _category.id,
          name: _category.name,
          icon: _category.icon,
          color: _category.color,
        ),

        actions: [
          GlassMenuButton<_Menu>(
            tooltip: l.planning_catScrOptionsTooltip,
            circleIcon: Icons.more_vert, // vertical in app bars, on every platform
            onSelected: _menu,
            itemBuilder:
                (_) => [
                  GlassMenuItem(
                    value: _Menu.closed,
                    label: l.planning_catScrMenuClosed,
                  ),
                  if (_category.templateEntryId != null && !_isNotes)
                    GlassMenuItem(
                      value: _Menu.editTemplate,
                      label: l.planning_catScrMenuEditTemplate,
                    ),
                  GlassMenuItem(
                    value: _Menu.edit,
                    label: l.planning_catScrMenuEdit,
                  ),
                  GlassMenuItem(
                    value: _Menu.hide,
                    label: _category.hidden ? l.planning_catScrMenuShow : l.planning_catScrMenuHide,
                  ),
                  if (_category.isStarter && !_isNotes)
                    GlassMenuItem(
                      value: _Menu.reset,
                      label: l.planning_catScrMenuReset,
                    ),
                  if (_category.deletable)
                    GlassMenuItem(
                      value: _Menu.delete,
                      label: l.planning_catScrMenuDelete,
                      destructive: true,
                    ),
                ],
          ),
        ],
      ),
      floatingActionButton: Tooltip(
        message: _isNotes ? l.planning_catScrNewNote : l.planning_catScrNewPlan,
        child: AppFab(
          heroTag: 'planning-new-plan',
          onPressed: _isNotes ? _newNote : _newEntry,
          icon: Icons.add_rounded,
        ),
      ),
      body: open.when(
        skipLoadingOnReload: true,
        loading:
            () => PlanningEntriesSkeleton(
              label: _isNotes ? l.planning_catScrLoadingNotes : l.planning_catScrLoadingPlans,
            ),
        error:
            (e, _) => PlanningErrorState(
              error: e,
              onRetry: () => ref.invalidate(planningEntriesProvider(_open)),
            ),
        data:
            (s) => AnimatedKeyedTravel(
              // A pinned plan glides up into Pinned, an unpinned one back
              // down among its dates.
              decorate: NoteSection.rowInFlight,
              child: RefreshIndicator(
              onRefresh:
                  () => ref.refresh(planningEntriesProvider(_open).future),
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.extentAfter < 400) {
                    unawaited(
                      ref
                          .read(planningEntriesProvider(_open).notifier)
                          .loadMore(),
                    );
                  }
                  return false;
                },
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                  padding: AppContentWidth.padded(
                    context,
                    const EdgeInsets.only(bottom: Spacing.xxl * 2),
                  ),
                  sliver: SliverMainAxisGroup(
                  slivers: [
                    if (dateNights)
                      SliverToBoxAdapter(
                        child: _DateNightsHeader(
                          relationshipId: widget.relationshipId,
                          category: _category,
                          onOpen: _openEntry,
                        ),
                      ),
                    ..._entryTiles(l, s, _open, _category, _openEntry, hideBank: r7, empty: [
                    if ([...s.entries, ...s.pinned].every((e) => r7 && e.isDateBank))
                      // The app's empty state, centred in the screen.
                      ConstrainedBox(
                        key: const ValueKey('planning-empty'),
                        // Spec 1 W10a: at large text the empty state stays
                        // centred in the same height while it fits, and
                        // takes the height it needs (scrolling with the
                        // list) when it doesn't; at the normal size, the
                        // fixed height as before.
                        constraints:
                            isTextScaledUp(context)
                                ? BoxConstraints(
                                  minHeight:
                                      MediaQuery.sizeOf(context).height * 0.6,
                                )
                                : BoxConstraints.tightFor(
                                  height:
                                      MediaQuery.sizeOf(context).height * 0.6,
                                ),
                        child: Center(
                          child: PlanningEmptyState(
                            icon: planningIcon(_category.icon),
                            message:
                                _isNotes ? l.planning_catScrNoNotes : l.planning_catScrNoPlans,
                            detail:
                                _isNotes
                                    ? l.planning_catScrNoNotesDetail
                                    : l.planning_catScrNoPlansDetail,
                            actionLabel: _isNotes ? l.planning_catScrWriteOne : l.planning_catScrStartOne,
                            onAction: _isNotes ? _newNote : _newEntry,
                          ),
                        ),
                      ),
                    ]),
                    if (s.loadingMore)
                      SliverToBoxAdapter(
                        child: Padding(
                        padding: Spacing.allMd,
                        child: PlanningRowsCardSkeleton(rows: const [0.55, 0.4], label: l.planning_catScrLoadingMore),
                      ),
                      ),
                    if (s.loadMoreFailed)
                      SliverToBoxAdapter(
                        child: TextButton(
                        onPressed:
                            () =>
                                ref
                                    .read(
                                      planningEntriesProvider(_open).notifier,
                                    )
                                    .loadMore(),
                        child: Text(l.planning_catScrLoadMoreFailed),
                      ),
                      ),
                  ],
                ),
                    ),
                  ],
                ),
              ),
            ),
            ),
      ),
    );
  }
}

/// Done and archived plans, grouped the same way. Opened from the app bar menu.
class _ClosedEntriesScreen extends ConsumerWidget {
  const _ClosedEntriesScreen({required this.args, required this.category, required this.onOpen});
  final PlanningEntriesArgs args;
  final PlanningCategory category;
  final void Function(String) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Round 7 (final review M4): the ideas bank is never a finished plan.
    final r7 = ref.watch(planningWorkspaceR7OnProvider);
    final l = AppLocalizations.of(context)!;
    return Scaffold(
    appBar: CircleAppBar(title: Text(l.planning_catScrMenuClosed)),
    body: ref
        .watch(planningEntriesProvider(args))
        .when(
          skipLoadingOnReload: true,
          loading: () => const PlanningEntriesSkeleton(),
          error:
              (e, _) => PlanningErrorState(
                error: e,
                onRetry: () => ref.invalidate(planningEntriesProvider(args)),
              ),
          data:
              (s) => AnimatedKeyedTravel(
                decorate: NoteSection.rowInFlight,
                child: CustomScrollView(
                slivers: [
                  SliverPadding(
                padding: AppContentWidth.padded(
                  context,
                  const EdgeInsets.only(bottom: Spacing.xxl),
                ),
                sliver: SliverMainAxisGroup(
                slivers: [
                  ..._entryTiles(l, s, args, category, onOpen, hideBank: r7, empty: [
                  if ([...s.entries, ...s.pinned].every((e) => r7 && e.isDateBank))
                    Padding(
                      key: const ValueKey('planning-empty'),
                      padding: Spacing.allMd,
                      child: Center(child: Text(l.planning_catScrNothingFinished)),
                    ),
                  ]),
                ],
              ),
                  ),
                ],
              ),
              ),
        ),
  );
  }
}

/// Pinned first, then Today, Yesterday, Previous 7 Days and so on — each a
/// titled card of rows, laid out like the Settings screen's sections; or
/// [empty] when there are none.
///
/// Slivers: the empty state (opening as the last plan closes), then the
/// sections, lazily (NoteSectionsSliver: only those on screen are built).
/// Each section animates its rows: a deleted plan closes up (its section
/// too, when it was the last), Undo opens it again in place, and with the
/// screen's AnimatedKeyedTravel a pinned plan glides up into Pinned.
List<Widget> _entryTiles(
  AppLocalizations l,
  PlanningEntriesState s,
  PlanningEntriesArgs args,
  PlanningCategory category,
  void Function(String) onOpen, {
  List<Widget> empty = const [],
  bool hideBank = false,
}) {
  final now = DateTime.now();
  List<PlanningEntrySummary> shown(List<PlanningEntrySummary> list) =>
      hideBank ? [for (final e in list) if (!e.isDateBank) e] : list;
  final pinned = shown(s.pinned);
  final entries = shown(s.entries);
  NoteSectionRows section(String title, List<PlanningEntrySummary> entries) => (
    title: title,
    rows: [
      for (var i = 0; i < entries.length; i++)
        _EntryTile(
          key: ValueKey('plan-${entries[i].id}'),
          entry: entries[i],
          args: args,
          category: category,
          now: now,
          last: i == entries.length - 1,
          onTap: () => onOpen(entries[i].id),
        ),
    ],
  );
  return [
    SliverToBoxAdapter(child: AnimatedKeyedColumn(children: empty)),
    NoteSectionsSliver(
      sections: [
        if (pinned.isNotEmpty) section(l.planning_catScrPinned, pinned),
        for (final g in planningDateSections(entries, now))
          section(g.title, g.entries),
      ],
    ),
  ];
}

/// One plan in a category. Its hidden actions (swipe, long-press and
/// screen-reader Pin/Unpin and Delete with Undo) are the ones Recent shares:
/// PlanningEntryActions.
class _EntryTile extends ConsumerWidget {
  const _EntryTile({
    super.key,
    required this.entry,
    required this.args,
    required this.category,
    required this.now,
    required this.last,
    required this.onTap,
  });
  final PlanningEntrySummary entry;
  final PlanningEntriesArgs args;

  /// The plan card in the chat shows it (Send in chat).
  final PlanningCategory category;
  final DateTime now;

  /// The last row in its section card: no divider under it.
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parts = [
      planningRowDate(entry.lastActivityAt, now),
      if (entry.dateStart != null)
        formatPlanningRange(context, entry.dateStart, entry.dateEnd),
      if (entry.checklistTotal > 0)
        AppLocalizations.of(context)!.planning_catScrChecklistDone(entry.checklistDone, entry.checklistTotal),
    ];
    // Held here, not read at Undo: the row has left the list by then.
    final ctl = ref.read(planningEntriesProvider(args).notifier);
    return PlanningEntryActions(
      entry: entry,
      onTogglePin: () => ctl.togglePin(entry),
      onDelete: () => ctl.delete(entry),
      onRestore: () => ctl.restore(entry.id),
      // Owner 2026-12-12: Send in chat sits in the long-press menu too.
      onSendInChat:
          (ref.watch(planningPlanSendEnabledProvider).valueOrNull ?? false)
              ? () => sendPlanningPlanInChat(context, ref, args.relationshipId, (
                entryId: entry.id,
                title: entry.title,
                categoryName: category.name,
                categoryIcon: category.icon,
                categoryColor: category.color,
              ))
              : null,
      child: InfoRowWidget(
            // No leading icon: like Notes, the title and date carry the row.
            leadingWidget: const SizedBox.shrink(),
            avatarRadius: 0,
            iconSize: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.xs,
            ),
            title: entry.title,
            subtitle: MyDateFormat.join(parts),
            titleMaxLines: 1,
            subTitleMaxLines: 1,
            showDivider: !last,
            // Only the "new from your partner" dot, never an arrow.
            disableTrailing: !entry.hasNew,
            trailing: entry.hasNew ? const PlanningNewDot() : null,
            onTap: () {
              if (entry.hasNew) {
                ref.read(planningEntriesProvider(args).notifier).markSeen(entry.id);
              }
              onTap();
            },
          ),
    );
  }
}

/// Round 7, Date nights: the ideas card (private likes, Surprise us, See
/// ideas) and the way into past date nights. No counts anywhere.
class _DateNightsHeader extends ConsumerWidget {
  const _DateNightsHeader({
    required this.relationshipId,
    required this.category,
    required this.onOpen,
  });
  final String relationshipId;
  final PlanningCategory category;
  final void Function(String) onOpen;

  PlanningDateNightsArgs get _args =>
      (relationshipId: relationshipId, categoryId: category.id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      // Room above the first card (owner 2026-12-07).
      padding: const EdgeInsets.fromLTRB(
        Spacing.md,
        Spacing.xl,
        Spacing.md,
        Spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LovedNudge(args: _args, onOpen: onOpen),
          _DateIdeasCard(
            relationshipId: relationshipId,
            category: category,
            onOpen: onOpen,
          ),
          const Gap(Spacing.md),
          CardInkWell(
            margin: EdgeInsets.zero,
            child: InfoRowWidget(
              key: const ValueKey('planning-date-log-row'),
              icon: Icons.history_rounded,
              showAvatar: false,
              iconSize: 24,
              iconColor: Theme.of(context).colorScheme.primary,
              title: AppLocalizations.of(context)!.planning_catScrPreviousDates,
              subtitle: '',
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.xs,
              ),
              showDivider: false,
              showTrailingArrow: true,
              onTap:
                  () => Navigator.of(context).push(
                    planningRoute(_DateLogScreen(args: _args, onOpen: onOpen)),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Date nights v2: "How was {title}? Add what you loved." for the newest
/// date 1 to 3 days past with nothing written yet. Tapping opens it; "Not
/// now" hides it for that date on this phone. Nothing while the log loads
/// or fails.
class _LovedNudge extends ConsumerStatefulWidget {
  const _LovedNudge({required this.args, required this.onOpen});
  final PlanningDateNightsArgs args;
  final void Function(String) onOpen;

  @override
  ConsumerState<_LovedNudge> createState() => _LovedNudgeState();
}

class _LovedNudgeState extends ConsumerState<_LovedNudge> {
  Set<String>? _dismissed;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _dismissed = {...?p.getStringList(planningLovedNudgeDismissedKey)});
      }
    });
  }

  Future<void> _notNow(String entryId) async {
    setState(() => _dismissed = {...?_dismissed, entryId});
    final prefs = await SharedPreferences.getInstance();
    final kept = {...?prefs.getStringList(planningLovedNudgeDismissedKey), entryId};
    // Only recent dates can show, so the newest few are all worth keeping.
    await prefs.setStringList(planningLovedNudgeDismissedKey, kept.toList().reversed.take(50).toList().reversed.toList());
  }

  @override
  Widget build(BuildContext context) {
    final dismissed = _dismissed;
    final rows = ref.watch(planningDateLogProvider(widget.args)).valueOrNull?.rows;
    if (dismissed == null || rows == null) return const SizedBox.shrink();
    final now = ref.watch(planningClockProvider)();
    PlanningDateLogRow? row;
    for (final r in rows) {
      if (!dismissed.contains(r.entryId) && planningLovedNudge(r, now)) {
        row = r;
        break;
      }
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: row == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: Spacing.sm),
              child: CardInkWell(
                key: const ValueKey('planning-loved-nudge'),
                margin: EdgeInsets.zero,
                padding: const EdgeInsetsDirectional.fromSTEB(Spacing.md, Spacing.sm, Spacing.xs, Spacing.sm),
                onTap: () => widget.onOpen(row!.entryId),
                child: Row(
                  children: [
                    Icon(Icons.favorite_outline_rounded, color: scheme.primary, size: 20),
                    const Gap(Spacing.sm),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.planning_catScrLovedNudge(row.title),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _notNow(row!.entryId),
                      child: Text(AppLocalizations.of(context)!.flow_notNow),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _DateIdeasCard extends ConsumerWidget {
  const _DateIdeasCard({
    required this.relationshipId,
    required this.category,
    required this.onOpen,
  });
  final String relationshipId;
  final PlanningCategory category;
  final void Function(String) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final args = (relationshipId: relationshipId, categoryId: category.id);
    final l = AppLocalizations.of(context)!;
    final nights = ref.watch(planningDateNightsProvider(args));
    if (nights.isLoading && !nights.hasValue) {
      return PlanningRowsCardSkeleton(
        rows: const [0.4, 0.8],
        label: l.planning_catScrLoadingDateIdeas,
      );
    }
    final data = nights.valueOrNull;
    final hasMatches = data?.hasMatches ?? false;
    final surprise = AppButton(
      label: l.planning_catScrSurpriseUs,
      iconData: Icons.casino_outlined,
      // Any idea, liked or not (owner 2026-12-08).
      onPressed:
          data == null
              ? null
              : () => showDateSurpriseSheet(
                context,
                ref,
                relationshipId: relationshipId,
                categoryId: category.id,
                ideasEntryId: data.ideasEntryId,
                ideasBlockId: data.ideasBlockId,
                categoryName: category.name,
              ),
    );
    final browse = AppButton(
      label: l.planning_catScrBrowseIdeas,
      variant: ButtonVariant.outline,
      onPressed: data == null ? null : () => onOpen(data.ideasEntryId),
    );
    // Owner 2026-12-07: an invitation to plan a date, with the two ways in:
    // browse the ideas, or let Surprise us pick one.
    return CardInkWell(
      key: const ValueKey('planning-date-ideas-card'),
      margin: EdgeInsets.zero,
      // Roomy: the screen's first card (owner 2026-12-07).
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRowWidget(
            // Not a heart: the app bar has one (owner 2026-12-07).
            icon: Icons.nightlife_rounded,
            iconColor: scheme.primary,
            title: l.planning_catScrReadyTitle,
            titleBuilder: (title) => Semantics(header: true, child: title),
            subtitle: l.planning_catScrReadyBody,
            subTitleMaxLines: 4,
            padding: EdgeInsets.zero,
            showDivider: false,
            disableTrailing: true,
          ),
          if (data == null)
            // A quiet retry; the plans below still show.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => ref.invalidate(planningDateNightsProvider(args)),
                child: Text(l.planning_catScrIdeasRetry),
              ),
            )
          else ...[
            const Gap(Spacing.md),
            // Side by side; stacked when the text is large.
            if (isTextScaledUp(context)) ...[
              surprise,
              const Gap(Spacing.sm),
              browse,
            ] else
              Row(
                children: [
                  Expanded(child: surprise),
                  const Gap(Spacing.sm),
                  Expanded(child: browse),
                ],
              ),
            if (!hasMatches) ...[
              const Gap(Spacing.sm),
              Text(
                l.planning_catScrLikesPrivate,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.outline,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Past date nights, newest first, paged as the list scrolls. A row opens
/// its plan. No counts, no totals.
class _DateLogScreen extends ConsumerWidget {
  const _DateLogScreen({required this.args, required this.onOpen});
  final PlanningDateNightsArgs args;
  final void Function(String) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final log = ref.watch(planningDateLogProvider(args));
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CircleAppBar(title: Text(l.planning_catScrPreviousDates)),
      body: log.when(
        skipLoadingOnReload: true,
        loading: () => PlanningEntriesSkeleton(label: l.planning_catScrLoading),
        error:
            (e, _) => PlanningErrorState(
              error: e,
              onRetry: () => ref.invalidate(planningDateLogProvider(args)),
            ),
        data: (s) {
          if (s.rows.isEmpty) {
            return Center(
              child: Padding(
                padding: Spacing.allMd,
                child: Text(
                  l.planning_catScrNoDatesYet,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.outline),
                ),
              ),
            );
          }
          final ctl = ref.read(planningDateLogProvider(args).notifier);
          final tail = s.hasMore || s.loadMoreFailed ? 1 : 0;
          return ListView.builder(
            padding: AppContentWidth.padded(
              context,
              const EdgeInsets.fromLTRB(
                Spacing.md,
                Spacing.sm,
                Spacing.md,
                Spacing.xxl,
              ),
            ),
            itemCount: s.rows.length + tail,
            itemBuilder: (context, i) {
              if (i == s.rows.length) {
                if (s.loadMoreFailed) {
                  return TextButton(
                    onPressed: ctl.loadMore,
                    child: Text(l.planning_catScrLoadMoreFailed),
                  );
                }
                // The end of the list is on screen: fetch the next page.
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => ctl.loadMore(),
                );
                return Padding(
                  padding: Spacing.allMd,
                  child: PlanningRowsCardSkeleton(rows: const [0.55, 0.4], label: l.planning_catScrLoadingMore),
                );
              }
              final r = s.rows[i];
              final loved = r.loved?.trim();
              final photo = r.photoPath;
              return InfoRowWidget(
                key: ValueKey('date-log-${r.entryId}'),
                // Date nights v2: the night's first photo beside it.
                leadingWidget: photo == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(end: Spacing.sm),
                        child: SizedBox(
                          key: ValueKey('date-log-photo-${r.entryId}'),
                          width: 40,
                          height: 40,
                          // A video's poster (102700).
                          child: PlanningPreviewImage(path: planningPosterPath(photo), aspectRatio: 1),
                        ),
                      ),
                avatarRadius: 0,
                iconSize: 0,
                padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                title: r.title,
                subtitle: MyDateFormat.join([
                  formatPlanningRange(context, r.dateStart, r.dateEnd),
                  r.placeName ?? '',
                ]),
                titleMaxLines: 2,
                subTitleMaxLines: 2,
                showDivider: i < s.rows.length - 1,
                disableTrailing: true,
                bottomWidget:
                    loved == null || loved.isEmpty
                        ? null
                        : Text(
                          loved,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                onTap: () => onOpen(r.entryId),
              );
            },
          );
        },
      ),
    );
  }
}
