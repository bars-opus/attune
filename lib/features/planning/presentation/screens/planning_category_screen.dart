import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/notes/note_section.dart';
import 'package:attune/core/notes/note_sections.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'dart:async';
import 'package:gap/gap.dart';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_fab.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/planning_starter_questions.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import '../widgets/category_editor_sheet.dart';
import '../widgets/date_surprise_sheet.dart';
import '../widgets/planning_entry_actions.dart';
import '../widgets/planning_skeletons.dart';
import '../widgets/planning_starter_question_step.dart';
import 'planning_entry_screen.dart';
import 'package:attune/core/ui/text/large_text.dart';

enum _Menu { closed, editTemplate, edit, hide, reset, delete }

class PlanningCategoryScreen extends ConsumerStatefulWidget {
  const PlanningCategoryScreen({
    super.key,
    required this.relationshipId,
    required this.category,
  });
  final String relationshipId;
  final PlanningCategory category;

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
    final draft =
        await BottomSheetUtils.showDocumentationBottomSheet<
          ({String title, bool useTemplate, Map<String, dynamic>? answers})
        >(
          context: context,
          // Neutral, so the title field stands out against it.
          backgroundColor: Theme.of(context).colorScheme.neutral,
          widget: _NewEntrySheet(templateKey: _category.templateKey, currency: currency),
        );
    if (draft == null || !mounted) return;
    try {
      final detail = await ref
          .read(planningRepositoryProvider)
          .createEntry(
            id: const Uuid().v4(),
            categoryId: _category.id,
            title: draft.title,
            useTemplate: draft.useTemplate,
            currency: currency,
            answers: draft.answers,
          );
      ref.invalidate(planningEntriesProvider(_open));
      if (mounted) _openEntry(detail.entry.id);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  Future<void> _menu(_Menu action) async {
    final repo = ref.read(planningRepositoryProvider);
    try {
      switch (action) {
        case _Menu.closed:
          await Navigator.of(context).push(
            planningRoute(
              _ClosedEntriesScreen(args: _closed, onOpen: _openEntry),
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
            title: 'Reset the template?',
            message:
                'New plans will start from Attune\'s version. Plans you already made are not changed.',
            confirmText: 'Reset',
          );
          if (ok) await repo.resetTemplate(_category.id);
        case _Menu.delete:
          final n = _category.entryCount;
          final ok = await planningConfirm(
            context,
            title:
                'Delete ${_category.name} and its $n ${n == 1 ? 'plan' : 'plans'}?',
            message: 'You can ask support to restore it within 30 days.',
            confirmText: 'Delete',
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
            tooltip: 'Category options',
            circleIcon: Icons.more_vert, // vertical in app bars, on every platform
            onSelected: _menu,
            itemBuilder:
                (_) => [
                  const GlassMenuItem(
                    value: _Menu.closed,
                    label: 'Done & archived',
                  ),
                  if (_category.templateEntryId != null && !_isNotes)
                    const GlassMenuItem(
                      value: _Menu.editTemplate,
                      label: 'Edit template',
                    ),
                  const GlassMenuItem(
                    value: _Menu.edit,
                    label: 'Rename or restyle',
                  ),
                  GlassMenuItem(
                    value: _Menu.hide,
                    label: _category.hidden ? 'Show on Planning' : 'Hide',
                  ),
                  if (_category.isStarter && !_isNotes)
                    const GlassMenuItem(
                      value: _Menu.reset,
                      label: 'Reset template',
                    ),
                  if (_category.deletable)
                    const GlassMenuItem(
                      value: _Menu.delete,
                      label: 'Delete category',
                      destructive: true,
                    ),
                ],
          ),
        ],
      ),
      floatingActionButton: Tooltip(
        message: _isNotes ? 'New note' : 'New plan',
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
              label: _isNotes ? 'Loading notes' : 'Loading plans',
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
                    ..._entryTiles(s, _open, _openEntry, hideBank: r7, empty: [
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
                                _isNotes ? 'No notes yet' : 'No plans here yet',
                            detail:
                                _isNotes
                                    ? "Write something down; you'll both see it."
                                    : "Start a plan and you'll both see it here.",
                            actionLabel: _isNotes ? 'Write one' : 'Start one',
                            onAction: _isNotes ? _newNote : _newEntry,
                          ),
                        ),
                      ),
                    ]),
                    if (s.loadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                        padding: Spacing.allMd,
                        child: PlanningRowsCardSkeleton(rows: [0.55, 0.4], label: 'Loading more'),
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
                        child: const Text('Could not load more. Try again'),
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
  const _ClosedEntriesScreen({required this.args, required this.onOpen});
  final PlanningEntriesArgs args;
  final void Function(String) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Round 7 (final review M4): the ideas bank is never a finished plan.
    final r7 = ref.watch(planningWorkspaceR7OnProvider);
    return Scaffold(
    appBar: CircleAppBar(title: const Text('Done & archived')),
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
                  ..._entryTiles(s, args, onOpen, hideBank: r7, empty: [
                  if ([...s.entries, ...s.pinned].every((e) => r7 && e.isDateBank))
                    const Padding(
                      key: ValueKey('planning-empty'),
                      padding: Spacing.allMd,
                      child: Center(child: Text('Nothing finished yet')),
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
  PlanningEntriesState s,
  PlanningEntriesArgs args,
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
        if (pinned.isNotEmpty) section('Pinned', pinned),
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
    required this.now,
    required this.last,
    required this.onTap,
  });
  final PlanningEntrySummary entry;
  final PlanningEntriesArgs args;
  final DateTime now;

  /// The last row in its section card: no divider under it.
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parts = [
      planningRowDate(entry.lastActivityAt, now),
      if (entry.dateStart != null)
        formatPlanningRange(entry.dateStart, entry.dateEnd),
      if (entry.checklistTotal > 0)
        '${entry.checklistDone} of ${entry.checklistTotal} done',
    ];
    // Held here, not read at Undo: the row has left the list by then.
    final ctl = ref.read(planningEntriesProvider(args).notifier);
    return PlanningEntryActions(
      entry: entry,
      onTogglePin: () => ctl.togglePin(entry),
      onDelete: () => ctl.delete(entry),
      onRestore: () => ctl.restore(entry.id),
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

class _NewEntrySheet extends StatefulWidget {
  const _NewEntrySheet({required this.templateKey, required this.currency});

  /// Picks the question asked after Save with Use template on (owner
  /// 2026-12-06); none for a category without one.
  final String? templateKey;
  final String currency;

  @override
  State<_NewEntrySheet> createState() => _NewEntrySheetState();
}

class _NewEntrySheetState extends State<_NewEntrySheet> {
  // A mic in the title (dictation, plan 2026-12-03).
  final _title = DictationTextEditingController(maxCodePoints: 120);
  bool _useTemplate = true;

  /// Set once Save is tapped with no title, so the field says so.
  bool _tried = false;

  /// The template's question, shown after Save (null: the title step).
  PlanningStarterQuestion? _asking;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// Save creates the plan; with no title the sheet stays open and says so.
  void _save() {
    // Any Save (a screen reader's too, with no touch): the words heard land
    // first.
    _title.keepDictatedWords(DictationStopReason.submitted);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _tried = true);
      return;
    }
    final question = _useTemplate ? planningStarterQuestion(widget.templateKey) : null;
    if (question != null) {
      FocusScope.of(context).unfocus();
      setState(() => _asking = question);
      return;
    }
    popPlanningSheet(context, (title: title, useTemplate: _useTemplate, answers: null));
  }

  @override
  Widget build(BuildContext context) {
    final asking = _asking;
    if (asking != null) {
      return PlanningStarterQuestionStep(
        question: asking,
        currency: widget.currency,
        onBack: () => setState(() => _asking = null),
        onDone: (answers) =>
            popPlanningSheet(context, (title: _title.text.trim(), useTemplate: true, answers: answers)),
      );
    }
    return _titleStep(context);
  }

  Widget _titleStep(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BottomSheetHeader(title: 'New plan', actionLabel: 'Save', onPressed: _save),
      AppTextFormField(
        controller: _title,
        dictation: true,
        autofocus: true,
        label: 'Title',
        hintText: 'Lisbon in May',
        labelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        errorText: _tried && _title.text.trim().isEmpty ? 'Give it a title' : null,
        textInputAction: TextInputAction.done,
        inputFormatters: [CodePointLengthFormatter(120)],
        buildCounter: codePointCounter(_title, 120),
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        onFieldSubmitted: (_) => _save(),
      ),
      const Gap(Spacing.sm),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(
            value: true,
            label: Text('Use template'),
            icon: Icon(Icons.auto_awesome_rounded),
          ),
          ButtonSegment(
            value: false,
            label: Text('Start blank'),
            icon: Icon(Icons.note_add_outlined),
          ),
        ],
        selected: {_useTemplate},
        onSelectionChanged: (s) => setState(() => _useTemplate = s.first),
      ),
    ],
  );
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
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DateIdeasCard(
            relationshipId: relationshipId,
            category: category,
            onOpen: onOpen,
          ),
          const Gap(Spacing.sm),
          CardInkWell(
            margin: EdgeInsets.zero,
            child: InfoRowWidget(
              key: const ValueKey('planning-date-log-row'),
              icon: Icons.history_rounded,
              showAvatar: false,
              iconSize: 20,
              iconColor: Theme.of(context).colorScheme.primary,
              title: 'Past date nights',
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
    final nights = ref.watch(planningDateNightsProvider(args));
    if (nights.isLoading && !nights.hasValue) {
      return const PlanningRowsCardSkeleton(
        rows: [0.4, 0.8],
        label: 'Loading date ideas',
      );
    }
    final data = nights.valueOrNull;
    final hasMatches = data?.hasMatches ?? false;
    return CardInkWell(
      key: const ValueKey('planning-date-ideas-card'),
      margin: EdgeInsets.zero,
      padding: Spacing.allMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Date ideas', style: theme.textTheme.titleMedium),
          ),
          const Gap(Spacing.xs),
          Text(
            'Like ideas privately. Only the ones you both like show as matches.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (data == null)
            // A quiet retry; the plans below still show.
            TextButton(
              onPressed: () => ref.invalidate(planningDateNightsProvider(args)),
              child: const Text('Could not load ideas. Try again'),
            )
          else ...[
            const Gap(Spacing.md),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                AppButton(
                  label: 'Surprise us',
                  iconData: Icons.casino_outlined,
                  onPressed:
                      hasMatches
                          ? () => showDateSurpriseSheet(
                            context,
                            ref,
                            relationshipId: relationshipId,
                            categoryId: category.id,
                            categoryName: category.name,
                          )
                          : null,
                ),
                AppButton(
                  label: 'See ideas',
                  variant: ButtonVariant.outline,
                  onPressed: () => onOpen(data.ideasEntryId),
                ),
              ],
            ),
            if (!hasMatches) ...[
              const Gap(Spacing.sm),
              Text(
                'When you both like an idea, Surprise us can pick one.',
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
    return Scaffold(
      appBar: CircleAppBar(title: const Text('Past date nights')),
      body: log.when(
        skipLoadingOnReload: true,
        loading: () => const PlanningEntriesSkeleton(label: 'Loading'),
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
                  "Date nights you've had will show here.",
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
                    child: const Text('Could not load more. Try again'),
                  );
                }
                // The end of the list is on screen: fetch the next page.
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => ctl.loadMore(),
                );
                return const Padding(
                  padding: Spacing.allMd,
                  child: PlanningRowsCardSkeleton(rows: [0.55, 0.4], label: 'Loading more'),
                );
              }
              final r = s.rows[i];
              final loved = r.loved?.trim();
              return InfoRowWidget(
                key: ValueKey('date-log-${r.entryId}'),
                leadingWidget: const SizedBox.shrink(),
                avatarRadius: 0,
                iconSize: 0,
                padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                title: r.title,
                subtitle: MyDateFormat.join([
                  formatPlanningRange(r.dateStart, r.dateEnd),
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
