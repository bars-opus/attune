import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/notes/note_entry_skeleton.dart';
import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_field_mic.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/core/widgets/info_pill.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../planning_providers.dart';
import '../planning_contact_share.dart'
    show planningPlanSendEnabledProvider, sendPlanningPlanInChat;
import '../planning_ui.dart';
import '../../data/planning_error.dart';
import '../../domain/planning_money.dart';
import '../widgets/block_tool_tray.dart';
import '../widgets/planning_feature_notes_section.dart';
import '../widgets/budget_block_view.dart';
import '../widgets/checklist_block_view.dart';
import '../widgets/countdown_block_view.dart';
import '../widgets/date_poll_block_view.dart';
import '../widgets/dual_clock_block_view.dart';
import '../widgets/goal_reached_card.dart';
import '../widgets/progress_block_view.dart';
import '../widgets/date_block_view.dart';
import '../widgets/expenses_block_view.dart';
import '../../domain/planning_bills.dart';
import '../../domain/expense_view.dart';
import '../widgets/link_block_view.dart';
import '../widgets/photo_block_view.dart';
import '../widgets/date_idea_library_view.dart' show DateIdeaSearchField, planningIdeaSearchProvider;
import '../widgets/trip_cover_hero.dart';
import '../widgets/date_night_hero.dart';
import '../widgets/planning_event_cover.dart';
import '../../domain/planning_countdown.dart';
import '../widgets/place_block_view.dart';
import '../widgets/table_block_view.dart';
import '../widgets/pick_list_block_view.dart';
import '../widgets/contacts_block_view.dart';
import '../widgets/planning_block_picker.dart';
import '../widgets/wishlist_block_view.dart';
import '../widgets/inline_text_block.dart';
import '../widgets/planning_block_motion.dart';
import '../widgets/planning_doc_scope.dart';
import '../widgets/planning_ribbon.dart';
import '../widgets/planning_snooze_sheet.dart';
import '../widgets/conflict_sheet.dart';
import '../planning_workspace_flag.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../../domain/delta_sanitizer.dart';
import 'package:attune/core/ui/text/large_text.dart';

enum _EntryMenu { sendInChat, done, reopen, putAway, next, splitOn, splitOff, activity, delete }

enum _BlockMenu { edit, kind, checkin, up, down, delete }

/// Shown as part of the note rather than in a card: text always, and a
/// content block once it holds something.
bool _readsAsNote(PlanningBlock b) => switch (b.type) {
  PlanningBlockType.text => true,
  PlanningBlockType.date => b.dateStart != null,
  PlanningBlockType.table => b.items.isNotEmpty,
  PlanningBlockType.photo => b.photoPaths.isNotEmpty,
  PlanningBlockType.link => (b.linkUrl ?? '').trim().isNotEmpty,
  PlanningBlockType.place => b.place != null,
  _ => false,
};

/// One plan, laid out as a document: its title, then its blocks, with a
/// Home | Insert ribbon above the keyboard. Text is edited in place.
/// With [openEditor] (a new note) the cursor starts in the first text block.
class PlanningEntryScreen extends ConsumerStatefulWidget {
  const PlanningEntryScreen({
    super.key,
    required this.relationshipId,
    required this.entryId,
    this.openEditor = false,
    this.categoryId,
    this.categoryName,
    this.highlightItemId,
    this.offerSnooze = false,
  });
  final String relationshipId;
  final String entryId;
  final bool openEditor;

  /// Opened from a single-item reminder push (Round 1): "Remind me again"
  /// is offered once, if [highlightItemId] is still open.
  final bool offerSnooze;

  /// Opened at a checklist item (a To-dos row, a reminder): the page
  /// scrolls to it and tints it for a moment.
  final String? highlightItemId;

  /// When opened from its category's list: the app-bar title is shown at
  /// once and flies in from the list. Otherwise it appears once loaded.
  final String? categoryId;
  final String? categoryName;

  @override
  ConsumerState<PlanningEntryScreen> createState() => _PlanningEntryScreenState();
}

class _PlanningEntryScreenState extends ConsumerState<PlanningEntryScreen> {
  final _doc = PlanningDocController();

  /// "Remind me again", once: when opened from a reminder push at an item
  /// that is still open, with the round's flag on.
  void _listenForSnooze() {
    final id = widget.highlightItemId;
    if (!widget.offerSnooze || id == null) return;
    var offered = false;
    ref.listenManual(
      planningEntryProvider((relationshipId: widget.relationshipId, entryId: widget.entryId)),
      (_, next) {
        final d = next.valueOrNull;
        if (offered || d == null) return;
        offered = true;
        final open = d.blocks.any((b) => b.items.any((i) => i.id == id && !i.isChecked));
        if (!open) return;
        WidgetsBinding.instance.addPostFrameCallback((_) => _offerSnooze(id));
      },
      fireImmediately: true,
    );
  }

  Future<void> _offerSnooze(String itemId) async {
    // The round's flag may still be loading on a cold start from the push.
    final on = await ref.read(planningWorkspaceR1Provider.future).catchError((_) => false);
    if (!on || !mounted) return;
    final until = await showPlanningSnoozeSheet(context);
    if (until == null || !mounted) return;
    try {
      await ref
          .read(planningEntryProvider((relationshipId: widget.relationshipId, entryId: widget.entryId)).notifier)
          .snoozeReminder(itemId, until);
      if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.planning_entScrRemindAgain);
    } catch (e) {
      if (mounted) showPlanningError(context, e);
    }
  }

  /// The partner's first name in this plan, or null when it isn't known
  /// (the text then says "your partner").
  String? _partnerName() {
    final args = (relationshipId: widget.relationshipId, entryId: widget.entryId);
    final d = ref.read(planningEntryProvider(args)).valueOrNull;
    final me = ref.read(planningCurrentUserIdProvider);
    return planningFirstName(d?.members.where((m) => m.id != me).firstOrNull?.displayName);
  }

  bool _askingConflict = false;

  /// Offline edits the partner beat to the server (Round 1): asked one at a
  /// time while this plan is open, or when it is next opened.
  void _listenForConflicts() {
    ref.listenManual(
      planningItemConflictsProvider.select((m) => m[widget.entryId] ?? const <PlanningItemConflict>[]),
      (_, list) {
        if (list.isEmpty || _askingConflict) return;
        WidgetsBinding.instance.addPostFrameCallback((_) => _askConflict(list.first));
      },
      fireImmediately: true,
    );
    // Told once, by whichever plan is open next (the replay may have run
    // from Planning's home or To-dos): shown when the plan has loaded, so the
    // partner's name is known.
    ref.listenManual(planningOfflineRemovedProvider, (_, __) => _tellRemoved(), fireImmediately: true);
    ref.listenManual(
      planningEntryProvider((relationshipId: widget.relationshipId, entryId: widget.entryId)),
      (_, __) => _tellRemoved(),
    );
  }

  void _tellRemoved() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(planningOfflineRemovedProvider) == 0) return;
      final args = (relationshipId: widget.relationshipId, entryId: widget.entryId);
      if (!ref.read(planningEntryProvider(args)).hasValue) return;
      ref.read(planningOfflineRemovedProvider.notifier).state = 0;
      final l = AppLocalizations.of(context)!;
      final name = _partnerName();
      context.showInfoSnackbar(
        name == null ? l.planning_entScrOfflineRemovedNoName : l.planning_entScrOfflineRemoved(name),
      );
    });
  }

  Future<void> _askConflict(PlanningItemConflict c) async {
    if (!mounted || _askingConflict) return;
    _askingConflict = true;
    final l = AppLocalizations.of(context)!;
    final name = _partnerName();
    final choice = await showConflictSheet(
      context,
      title: name == null ? l.planning_entScrConflictTitleNoName : l.planning_entScrConflictTitle(name),
      theirs: c.theirs.text,
      mine: c.mine.text,
      offerCopy: false,
    );
    _askingConflict = false;
    if (!mounted || choice == null) return; // put away: asked again next time
    final args = (relationshipId: widget.relationshipId, entryId: widget.entryId);
    final conflicts = ref.read(planningItemConflictsProvider.notifier);
    if (choice == ConflictChoice.keepMine) {
      try {
        await conflicts.keepMine(c);
      } catch (e) {
        if (mounted) showPlanningError(context, e);
      }
    } else {
      conflicts.useTheirs(c);
    }
    if (mounted) ref.invalidate(planningEntryProvider(args));
  }

  @override
  void initState() {
    super.initState();
    _listenForSnooze();
    _listenForConflicts();
    // Loading the plan marked it seen on the server, so the dots that
    // pointed here (Recent, and the category on Planning's home and on
    // Conversations) refetch once — after this frame, never mid-build. The
    // container, not ref: this screen may close before the plan loads.
    final container = ProviderScope.containerOf(context, listen: false);
    final rel = widget.relationshipId;
    var refreshed = false;
    ref.listenManual(
      planningEntryProvider((relationshipId: rel, entryId: widget.entryId)),
      (_, next) {
        if (refreshed || !next.hasValue) return;
        refreshed = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          container
            ..invalidate(planningHomeProvider(rel))
            ..invalidate(planningRecentProvider(rel))
            ..invalidate(planningRecentListProvider(rel));
        });
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _doc.dispose();
    super.dispose();
  }

  /// A new note closed without writing anything is removed, so backing out
  /// never leaves empty "New note" plans behind (review m1). Anything
  /// typed (saved or not), renamed or added keeps the note.
  void _discardIfUntouched() {
    final args = (relationshipId: widget.relationshipId, entryId: widget.entryId);
    final detail = ref.read(planningEntryProvider(args)).valueOrNull;
    if (detail == null || _doc.anyText) return;
    final untouched =
        detail.entry.categorySeedKey == 'notes' &&
        detail.entry.title == planningNewNoteTitle &&
        detail.blocks.every((b) => b.type == PlanningBlockType.text && (b.plainText ?? '').trim().isEmpty);
    if (!untouched) return;
    final repo = ref.read(planningRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    final list = (relationshipId: widget.relationshipId, categoryId: detail.entry.categoryId, group: 'open');
    repo
        .deleteEntry(widget.entryId)
        .then(
          (_) => container.invalidate(planningEntriesProvider(list)),
          onError: (Object _) {},
        ); // keep the empty note rather than show an error for a non-action
  }

  /// Leaving the plan: the To-dos card and list drop what was ticked here
  /// (saved, or queued while offline) at once, then refetch, so what was
  /// added or dated here shows.
  void _reapplyTodos() {
    final todos = planningTodosProvider(widget.relationshipId);
    if (!ref.exists(todos)) return;
    final args = (relationshipId: widget.relationshipId, entryId: widget.entryId);
    final detail = ref.read(planningEntryProvider(args)).valueOrNull;
    final ticked = {
      for (final b in detail?.blocks ?? const <PlanningBlock>[])
        for (final i in b.items)
          if (i.isChecked) i.id,
    };
    unawaited(ref.read(todos.notifier).afterPlan(alsoChecked: ticked));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop && widget.openEditor) _discardIfUntouched();
      if (didPop) _reapplyTodos();
    },
    child: PlanningDocScope(
      controller: _doc,
      child: _EntryBody(
        relationshipId: widget.relationshipId,
        entryId: widget.entryId,
        doc: _doc,
        focusFirstText: widget.openEditor,
        categoryId: widget.categoryId,
        categoryName: widget.categoryName,
        highlightItemId: widget.highlightItemId,
      ),
    ),
  );
}

class _EntryBody extends ConsumerWidget {
  const _EntryBody({
    required this.relationshipId,
    required this.entryId,
    required this.doc,
    required this.focusFirstText,
    this.categoryId,
    this.categoryName,
    this.highlightItemId,
  });
  final String relationshipId;
  final String entryId;
  final PlanningDocController doc;
  final bool focusFirstText;
  final String? categoryId;
  final String? categoryName;
  final String? highlightItemId;

  PlanningEntryArgs get _args => (relationshipId: relationshipId, entryId: entryId);

  /// The template the plan's category comes from: a starter's seed key, else
  /// (a gallery category) the home's template key once home has loaded;
  /// null for a couple's own category.
  /// Watches only that key, so a home refetch doesn't rebuild the plan.
  String? _templateKey(WidgetRef ref, PlanningEntry entry) =>
      entry.categorySeedKey ??
      ref.watch(planningHomeProvider(relationshipId).select((home) =>
          home.valueOrNull?.where((c) => c.id == entry.categoryId).firstOrNull?.templateKey));

  /// The partner's first name for the activity row (null when unknown,
  /// blank or a phone number: the text then says "your partner").
  String? _partnerFirst(WidgetRef ref, PlanningEntryDetail d) {
    final me = ref.read(planningCurrentUserIdProvider);
    final partner = d.members.where((m) => m.id != me).firstOrNull;
    return planningFirstName(partner?.displayName);
  }

  Future<void> _guard(BuildContext context, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _menu(BuildContext context, WidgetRef ref, PlanningEntryDetail d, _EntryMenu m) async {
    final ctl = ref.read(planningEntryProvider(_args).notifier);
    switch (m) {
      case _EntryMenu.sendInChat:
        final category = ref
            .read(planningHomeProvider(relationshipId))
            .valueOrNull
            ?.where((c) => c.id == d.entry.categoryId)
            .firstOrNull;
        await sendPlanningPlanInChat(context, ref, relationshipId, (
          entryId: d.entry.id,
          title: d.entry.title,
          categoryName: category?.name ?? '',
          categoryIcon: category?.icon ?? '',
          categoryColor: category?.color ?? '',
        ));
      case _EntryMenu.done:
        await _guard(context, () => ctl.setStatus('done'));
      case _EntryMenu.reopen:
        await _guard(context, () => ctl.setStatus('active'));
      case _EntryMenu.putAway:
        await _guard(context, () async {
          await ctl.putAway();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.planning_entScrPutAwaySnack)),
          );
          await Navigator.of(context).maybePop();
        });
      case _EntryMenu.splitOn:
        await _guard(context, () => ctl.setSplit(true));
      case _EntryMenu.splitOff:
        await _guard(context, () => ctl.setSplit(false));
      case _EntryMenu.activity:
        // Ticked = told; a tap flips it (muted on the server per person).
        await _guard(context, () => ctl.setActivityMuted(!d.activityMuted));
      case _EntryMenu.delete:
        await _delete(context, ref, d);
      case _EntryMenu.next:
        await _guard(context, () async {
          final copy = await ref
              .read(planningRepositoryProvider)
              .duplicateEntry(sourceId: entryId, newId: const Uuid().v4(), title: d.entry.title);
          if (context.mounted) {
            await Navigator.of(context).pushReplacement(
              planningRoute(PlanningEntryScreen(relationshipId: relationshipId, entryId: copy.entry.id)),
            );
          }
        });
    }
  }

  /// Deletes the plan, closes it, and says so on the screen under it with
  /// Undo. The lists it sits in refetch, both ways, through the container:
  /// this screen is gone by the time Undo is tapped.
  Future<void> _delete(BuildContext context, WidgetRef ref, PlanningEntryDetail d) async {
    final repo = ref.read(planningRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    final host = Navigator.of(context).context;
    void refresh() => container
      ..invalidate(planningRecentProvider(relationshipId))
      ..invalidate(planningRecentListProvider(relationshipId))
      ..invalidate(planningHomeProvider(relationshipId))
      ..invalidate(planningTodosProvider(relationshipId))
      ..invalidate(planningEntriesProvider);
    try {
      await repo.deleteEntry(d.entry.id);
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
      return;
    }
    refresh();
    if (context.mounted) await Navigator.of(context).maybePop();
    if (!host.mounted) return;
    final hl = AppLocalizations.of(host)!;
    host.showInfoSnackbar(
      hl.planning_entScrDeleted(d.entry.title),
      actionLabel: hl.planning_entScrUndo,
      onAction: () async {
        try {
          await repo.restoreEntry(d.entry.id);
          refresh();
        } catch (e) {
          if (host.mounted) showPlanningError(host, e);
        }
      },
    );
  }

  /// A block's entrance and exit on the page (see [PlanningBlockMotion]).
  /// Listens to the document on its own, so only this block rebuilds.
  Widget _motion(PlanningBlock b, Widget child) {
    final enter = doc.appeared(b.id);
    return ListenableBuilder(
      listenable: doc,
      builder:
          (_, child) => PlanningBlockMotion(
            enter: enter,
            leaving: doc.isLeaving(b.id),
            onLeft: () => doc.left(b.id),
            child: child!,
          ),
      child: child,
    );
  }

  /// From the menu, the block collapses first; a swipe ([animate] false)
  /// has already animated it away. [context] must be the page's: the
  /// block's own is gone by the time the Undo snackbar shows.
  Future<void> _deleteBlock(
    BuildContext context,
    WidgetRef ref,
    PlanningEntryDetail d,
    PlanningBlock b, {
    bool animate = true,
  }) async {
    final index = d.blocks.indexOf(b);
    final ctl = ref.read(planningEntryProvider(_args).notifier);
    if (animate) {
      await doc.leave(b.id);
    } else {
      doc.unseen(b.id);
    }
    if (!context.mounted) return;
    await _guard(context, () => ctl.deleteBlock(b.id));
    if (!context.mounted) return;
    final l = AppLocalizations.of(context)!;
    context.showInfoSnackbar(
      l.planning_entScrBlockRemoved,
      actionLabel: l.planning_entScrUndo,
      onAction: () => _guard(context, () => ctl.restoreBlock(b.id, index: index)),
    );
  }

  /// Insert, as in a word processor: the new block goes where the cursor
  /// is. Mid-paragraph, the paragraph splits around it; otherwise it goes
  /// after the text the cursor is in, after the block last tapped, or at
  /// the end. Link and Place ask for their content first.
  Future<void> _addBlock(BuildContext context, WidgetRef ref, PlanningBlockType type) async {
    final ctl = ref.read(planningEntryProvider(_args).notifier);
    final l = AppLocalizations.of(context)!;
    Map<String, dynamic>? payload;
    if (type == PlanningBlockType.link) {
      final raw = await askPlanningText(
        context,
        title: l.planning_entScrAddLinkTitle,
        label: l.planning_entScrAddLinkLabel,
        hint: l.planning_entScrAddLinkHint,
        maxLength: 2048,
        keyboardType: TextInputType.url,
        validator: planningUrlValidator(context),
      );
      if (raw == null || !context.mounted) return;
      final url = normalizePlanningUrl(raw);
      if (url == null) return showPlanningError(context, const PlanningInvalidInput('url'));
      payload = {'url': url};
    } else if (type == PlanningBlockType.place) {
      final place = await showPlanningPlacePicker(context);
      if (place == null || !context.mounted) return;
      payload = place.toJson();
    } else if (type == PlanningBlockType.pickList) {
      // Round 6: "What are you choosing?" — names (Baby) or ideas.
      final kind = await pickPlanningLink(
        context,
        title: l.planning_entScrChoosingTitle,
        current: null,
        options: [
          PlanningLinkOption(id: 'names', title: l.planning_entScrChoosingNames, subtitle: l.planning_entScrChoosingNamesHint, icon: Icons.child_care_rounded),
          PlanningLinkOption(id: 'ideas', title: l.planning_entScrChoosingIdeas, subtitle: l.planning_entScrChoosingIdeasHint, icon: Icons.lightbulb_outline_rounded),
        ],
      );
      if (kind == null || !context.mounted) return;
      // The saved block title stays English, as before (stored, shared by both
      // partners); a block with no title shows its name in each one's language.
      payload = {'title': kind == 'names' ? 'Names we like' : 'Ideas', 'kind': kind}; // i18n-ignore
    }
    int? perWeek;
    if (type == PlanningBlockType.progress) {
      final r5 = await ref.read(planningWorkspaceR5Provider.future).catchError((_) => false);
      if (!context.mounted) return;
      payload = await _askProgressKind(context, r5: r5);
      if (payload == null || !context.mounted) return;
      // Round 5: a new habit asks how many times a week before it is added;
      // cancelling adds nothing.
      if (payload['mode'] == 'habit') {
        perWeek = await askPlanningTimesAWeek(context);
        if (perWeek == null || !context.mounted) return;
      }
    }
    // A habit's weekly number, once the goal exists.
    Future<void> setPerWeek(PlanningBlock added) async {
      if (perWeek != null) await ctl.setTarget(added, perWeek, null);
    }
    await _guard(context, () async {
      final blocks = ref.read(planningEntryProvider(_args)).valueOrNull?.blocks ?? const [];
      final active = doc.active;
      if (active != null && blocks.any((b) => b.id == active.blockId)) {
        if (!await active.flush()) return; // its text isn't saved; leave it as it is
        final c = active.controller;
        final plain = c.document.toPlainText();
        final at = c.selection.baseOffset.clamp(0, plain.length);
        final added =
            plain.substring(0, at).trim().isNotEmpty && plain.substring(at).trim().isNotEmpty
                ? await ctl.insertAtCursor(
                  type,
                  textBlockId: active.blockId,
                  version: active.version(),
                  before: sanitizeDelta(c.document.toDelta().slice(0, at).toJson()).ops,
                  after: sanitizeDelta(c.document.toDelta().slice(at).toJson()).ops,
                  payload: payload,
                )
                : await ctl.addBlock(type, payload: payload, afterId: active.blockId);
        await setPerWeek(added);
        if (type == PlanningBlockType.text) doc.focusWhenShown(added.id);
        return;
      }
      final selected = doc.selectedBlockId;
      final after = blocks.any((b) => b.id == selected) ? selected : null;
      final added = await ctl.addBlock(type, payload: payload, afterId: after);
      // Added at the end, possibly far below: scroll there so it is built
      // and its entrance is seen.
      if (after == null || after == blocks.last.id) doc.revealEnd();
      await setPerWeek(added);
      if (type == PlanningBlockType.text) doc.focusWhenShown(added.id);
    });
  }

  /// Round 5 on: the four kinds in the app's picker. Off: the earlier sheet.
  static Future<Map<String, dynamic>?> _askProgressKind(BuildContext context, {required bool r5}) async {
    if (r5) {
      final kind = await askPlanningGoalKind(context);
      return kind == null ? null : planningGoalKindPayload(kind);
    }
    return _askProgressKindR4(context);
  }

  static Future<Map<String, dynamic>?> _askProgressKindR4(BuildContext context) =>
      showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        showDragHandle: true,
        builder:
            (c) {
              final l = AppLocalizations.of(c)!;
              return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.savings_outlined),
                    title: Text(l.planning_entScrGoalMoney),
                    subtitle: Text(l.planning_entScrGoalMoneyHint),
                    onTap: () => Navigator.pop(c, {'mode': 'numeric', 'unit': 'money'}),
                  ),
                  ListTile(
                    leading: const Icon(Icons.exposure_plus_1_rounded),
                    title: Text(l.planning_entScrGoalCount),
                    subtitle: Text(l.planning_entScrGoalCountHint),
                    onTap: () => Navigator.pop(c, {'mode': 'numeric', 'unit': 'count'}),
                  ),
                  ListTile(
                    leading: const Icon(Icons.checklist_rounded),
                    title: Text(l.planning_entScrGoalChecklist),
                    subtitle: Text(l.planning_entScrGoalChecklistHint),
                    onTap: () => Navigator.pop(c, {'mode': 'checklist'}),
                  ),
                ],
              ),
            );
            },
      );

  /// Blocks that put their options menu in their own heading row, so their
  /// body gets the full width instead of sharing it with a menu column.
  static const _menuInHeading = {
    PlanningBlockType.table,
    PlanningBlockType.checklist,
    PlanningBlockType.photo,
    PlanningBlockType.link, // beside its address, so its preview spans the note
    PlanningBlockType.wishlist,
    PlanningBlockType.pickList,
    PlanningBlockType.contacts,
    // "Counts to" beside the menu, the panel full width under both.
    PlanningBlockType.countdown,
    // Its title beside the menu; the goal, its note and chart full width.
    PlanningBlockType.progress,
    // Title beside the menu; lines, totals, gauge and tabs full width
    // (owner 2026-12-06).
    PlanningBlockType.expenses,
    PlanningBlockType.budget,
  };

  /// Blocks whose body spans their card, with only the card's own padding.
  static const _spansCard = {
    PlanningBlockType.progress,
    PlanningBlockType.checklist,
    PlanningBlockType.expenses,
    PlanningBlockType.budget,
    // As a checklist (owner 2026-12-07).
    PlanningBlockType.pickList,
    // Contacts phase 2: rows as a checklist's.
    PlanningBlockType.contacts,
    // A date night's Memories, and every photo block with it (owner 2026-12-07).
    PlanningBlockType.photo,
  };

  /// Whether [b] places its own options menu, so its body takes the full width.
  static bool _menuInBlock(PlanningBlock b) => _menuInHeading.contains(b.type);

  /// A goal's pace line sits just above its card; every other card as it is.
  Widget _withPaceAbove(PlanningEntryDetail d, PlanningBlock b, Widget card) =>
      b.type == PlanningBlockType.progress
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [PlanningGoalPaceLine(block: b, defaultCurrency: d.entry.currency), card],
            )
          : card;

  Widget _blockBody(PlanningEntryDetail d, PlanningBlock b, {Widget? menu}) => switch (b.type) {
    PlanningBlockType.text => InlineTextBlock(
      args: _args,
      block: b,
      autofocus: focusFirstText && b.id == d.blocks.firstWhere((x) => x.type == PlanningBlockType.text).id,
    ),
    PlanningBlockType.checklist =>
      ChecklistBlockView(args: _args, block: b, members: d.members, menu: menu, highlightItemId: highlightItemId),
    PlanningBlockType.date => DateBlockView(args: _args, block: b),
    // Its money in its budget's currency (owner 2026-12-07).
    PlanningBlockType.table => TableBlockView(
        args: _args,
        block: b,
        currency: planningTableCurrency(b, d.blocks, planCurrency: d.entry.currency),
        menu: menu),
    PlanningBlockType.photo => PhotoBlockView(args: _args, block: b, menu: menu),
    PlanningBlockType.link => LinkBlockView(args: _args, block: b, menu: menu),
    PlanningBlockType.place => PlaceBlockView(args: _args, block: b),
    PlanningBlockType.expenses => ExpensesBlockView(args: _args, block: b, detail: d, menu: menu),
    PlanningBlockType.budget => BudgetBlockView(args: _args, block: b, defaultCurrency: d.entry.currency, menu: menu),
    PlanningBlockType.datePoll => DatePollBlockView(args: _args, block: b, members: d.members),
    PlanningBlockType.countdown => CountdownBlockView(args: _args, block: b, detail: d, menu: menu),
    PlanningBlockType.progress => ProgressBlockView(
      args: _args,
      block: b,
      defaultCurrency: d.entry.currency,
      members: d.members,
      menu: menu,
    ),
    PlanningBlockType.dualClock => DualClockBlockView(args: _args, block: b),
    PlanningBlockType.wishlist => WishlistBlockView(args: _args, block: b, detail: d, menu: menu),
    PlanningBlockType.pickList => PickListBlockView(args: _args, block: b, detail: d, menu: menu),
    PlanningBlockType.contacts => ContactsBlockView(args: _args, block: b, menu: menu),
    PlanningBlockType.unsupported => Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Text(AppLocalizations.of(context)!.planning_entScrNewerVersion),
      ),
    ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watched here, not in the menu's builder, so it has loaded by the
    // time the menu opens.
    final planSendOn = ref.watch(planningPlanSendEnabledProvider).valueOrNull ?? false;
    // The page's context. Blocks' own contexts go away when a block is
    // deleted, so anything that runs after (the Undo snackbar) uses this.
    final page = context;
    final l = AppLocalizations.of(context)!;
    final async = ref.watch(planningEntryProvider(_args));
    final entry = async.valueOrNull?.entry;
    final titleId = categoryId ?? entry?.categoryId;
    final titleName = categoryName ?? entry?.categoryName;
    // Every Trips page (plans and templates) opens on its cover, edge to
    // edge, under the app bar's buttons (owner 2026-12-07).
    final cover = switch (async.valueOrNull) {
      final d? => planningTripCover(d, templateKey: _templateKey(ref, d.entry)),
      null => null,
    };
    // Every Events plan opens on its painted cover (owner 2026-12-08).
    final eventCover = switch (async.valueOrNull) {
      final d? => planningHasEventCover(d, templateKey: _templateKey(ref, d.entry)),
      null => false,
    };
    final hasCover = cover != null || eventCover;
    // Every date opens on its hero: the idea's icon, its name (owner
    // 2026-12-08); no category name by back.
    final dateHero = switch (async.valueOrNull) {
      final d? => planningHasDateHero(d, templateKey: _templateKey(ref, d.entry)),
      null => false,
    };
    final ideaSearching = ref.watch(planningIdeaSearchProvider(entryId)) != null;
    // The ideas page (Browse ideas) carries no category name (owner 2026-12-07).
    final ideasPage = (async.valueOrNull?.entry.isDateBank ?? false) && ref.watch(planningWorkspaceR7OnProvider);
    // Nor an event's cover: the cover says it (owner 2026-12-08).
    final categoryTitle = ideasPage || eventCover || dateHero || titleId == null || titleName == null
        ? null
        : PlanningCategoryTitle(categoryId: titleId, name: titleName);
    // Tapping the page away from text, buttons and blocks hides the
    // keyboard (and so saves the text, which saves when it loses focus).
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // Over a cover the page starts at the very top, behind the bar.
        // A date's page runs up behind the bar too, so its hearts can rise
        // into it (owner 2026-12-08).
        extendBodyBehindAppBar: hasCover || dateHero,
        // Over a cover: see-through with a white title and clock until the
        // sheet scrolls up to it, then solid (owner 2026-12-07).
        appBar: TripCoverAppBar(
          scroll: doc.scroll,
          enabled: hasCover || dateHero,
          // A date's bar turns solid as soon as the page scrolls under it.
          coverHeight: eventCover
              ? eventCoverHeight
              : dateHero
              ? (c) => MediaQuery.paddingOf(c).top + kToolbarHeight + tripCoverSheetRadius + 1
              : tripCoverHeight,
          builder: (overCover) => CircleAppBar(
          centerTitle: false,
          // Searching the Date ideas bank, the bar is the field (as the
          // personal journal): back and the circles step aside.
          automaticallyImplyLeading: !ideaSearching,
          // Transparent, like the category's screen; solid once a cover's
          // sheet has scrolled under it.
          backgroundColor:
              // A date's bar stays clear, the page behind it (owner 2026-12-08).
              hasCover && !overCover ? Theme.of(context).colorScheme.neutral : Colors.transparent,
          // White clock and title only over a painted or photo cover.
          systemOverlayStyle:
              overCover && hasCover ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent) : null,
          title: ideaSearching
              ? DateIdeaSearchField(entryId: entryId)
              : !overCover || !hasCover || categoryTitle == null
              ? categoryTitle
              : Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: Theme.of(context).colorScheme.copyWith(onSurface: Colors.white),
                  ),
                  child: categoryTitle,
                ),
          actions: ideaSearching ? null : [
            if (async.valueOrNull case final d?)
              if (d.entry.isDateBank && ref.watch(planningWorkspaceR7OnProvider) && !d.entry.isTemplate)
                // Search the ideas, beside the menu (owner 2026-12-07).
                CircleIconButton(
                  key: const ValueKey('date-idea-search-open'),
                  icon: Icons.search_rounded,
                  tooltip: l.planning_entScrSearchIdeas,
                  onPressed: () => ref.read(planningIdeaSearchProvider(entryId).notifier).state = '',
                ),
            if (async.valueOrNull case final d?)
              if (d.entry.isDateBank && ref.watch(planningWorkspaceR7OnProvider) case final bank)
              GlassMenuButton<_EntryMenu>(
                tooltip: l.planning_entScrPlanOptions,
                circleIcon: Icons.more_vert, // vertical in app bars, on every platform
                // PopupMenuButton did nothing with no rows; a template has none.
                enabled: !d.entry.isTemplate,
                onSelected: (m) => _menu(context, ref, d, m),
                itemBuilder:
                    (_) => [
                      // The plan as a card in the couple chat, no caption
                      // (owner 2026-12-11); Attach > Plans in the chat
                      // takes one.
                      if (!d.entry.isTemplate && planSendOn)
                        GlassMenuItem(value: _EntryMenu.sendInChat, label: l.planning_entScrMenuSendInChat),
                      // Round 7: the Date nights ideas bank is never done,
                      // put away or repeated; it is the couple's list.
                      if (!d.entry.isTemplate && !bank && d.entry.status == 'active')
                        GlassMenuItem(value: _EntryMenu.done, label: l.planning_entScrMenuDone),
                      if (!d.entry.isTemplate && !bank && d.entry.status != 'active')
                        GlassMenuItem(value: _EntryMenu.reopen, label: l.planning_entScrMenuReopen),
                      // Spec 7 (B9 (c)): archived quietly, no notice to anyone.
                      if (!d.entry.isTemplate && !bank && d.entry.status != 'archived')
                        GlassMenuItem(value: _EntryMenu.putAway, label: l.planning_entScrMenuPutAway),
                      if (!d.entry.isTemplate && !bank)
                        GlassMenuItem(value: _EntryMenu.next, label: l.planning_entScrMenuNext),
                      if (!d.entry.isTemplate && d.entry.split == null)
                        GlassMenuItem(value: _EntryMenu.splitOn, label: l.planning_entScrMenuSplitOn),
                      if (!d.entry.isTemplate && d.entry.split != null)
                        GlassMenuItem(value: _EntryMenu.splitOff, label: l.planning_entScrMenuSplitOff),
                      // Round 1: the partner's activity digest for this plan.
                      if (!d.entry.isTemplate && ref.watch(planningWorkspaceOnProvider))
                        GlassMenuItem(
                          value: _EntryMenu.activity,
                          label: switch (_partnerFirst(ref, d)) {
                            final name? => l.planning_entScrMenuTellMe(name),
                            null => l.planning_entScrMenuTellMeNoName,
                          },
                          checked: !d.activityMuted,
                          dividerAbove: true,
                        ),
                      // Owner 2026-12-12: delete from inside the plan too,
                      // with Undo, as a long-pressed row does. Never the
                      // ideas bank (Round 7).
                      if (!d.entry.isTemplate && !bank)
                        GlassMenuItem(
                          value: _EntryMenu.delete,
                          label: l.planning_entScrMenuDelete,
                          destructive: true,
                          dividerAbove: true,
                        ),
                    ],
              ),
          ],
        ),
        ),
        body: Column(
          children: [
            Expanded(
              child: async.when(
                skipLoadingOnReload: true,
                loading: () => NoteEntrySkeleton(label: l.planning_entScrLoadingPlan),
                error:
                    (e, _) => PlanningErrorState(error: e, onRetry: () => ref.invalidate(planningEntryProvider(_args))),
                data: (d) {
                  doc.seed(d.blocks.map((b) => b.id)); // these appear without animating
                  // Opened at an item: scroll to it once, on the first frame it's in the plan.
                  final item = highlightItemId;
                  // Only an open item: a ticked one sits in the folded Done list.
                  // Only a checklist row is keyed for the reveal: an Expenses line
                  // (a bill) opens the plan at its top (final review I-1).
                  if (item != null &&
                      d.blocks.any((b) =>
                          b.type == PlanningBlockType.checklist && b.items.any((i) => i.id == item && !i.isChecked))) {
                    doc.revealItem(item, reduceMotion: MediaQuery.disableAnimationsOf(context));
                  }
                  return RefreshIndicator(
                    // Over a cover the list starts behind the bar: the
                    // spinner comes down below it.
                    edgeOffset: hasCover || dateHero ? MediaQuery.paddingOf(context).top : 0.0,
                    onRefresh: () => ref.refresh(planningEntryProvider(_args).future),
                    child: ReorderableListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
                      scrollController: doc.scroll,
                      // A date: elastic at the top on every phone, so a pull
                      // grows its circle (owner 2026-12-08).
                      physics: dateHero
                          ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                          : null,
                      buildDefaultDragHandles: false,
                      padding: AppContentWidth.padded(context, Spacing.horizontalMd),
                      header: dateHero
                          // Date nights: the hero, then the pills, centred.
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DateNightHero(
                                  args: _args,
                                  detail: d,
                                  scroll: doc.scroll,
                                  pills: _Hero(detail: d, args: _args, showTitle: false, centered: true),
                                ),
                                GoalReachedHost(args: _args),
                              ],
                            )
                          : eventCover
                          // Events: the painted cover, the name and kind on
                          // it, the pills on its sheet (owner 2026-12-08).
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                PlanningEventCover(
                                  args: _args,
                                  entry: d.entry,
                                  scroll: doc.scroll,
                                  sheet: _Hero(detail: d, args: _args, showTitle: false),
                                ),
                                GoalReachedHost(args: _args),
                              ],
                            )
                          : cover != null
                          // Trips: the cover, then the title and pills on its
                          // curved sheet (owner 2026-12-07).
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TripCoverHero(
                                  args: _args,
                                  block: cover.block,
                                  readOnly: cover.readOnly,
                                  place: planningTripPlace(d),
                                  scroll: doc.scroll,
                                  sheet: _Hero(detail: d, args: _args),
                                ),
                                GoalReachedHost(args: _args),
                              ],
                            )
                          : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Hero(detail: d, args: _args),
                          // Round 5: a goal reached — petals once, then its card.
                          GoalReachedHost(args: _args),
                        ],
                      ),
                      // "How this plan works" (owner 2026-12-06): only in a
                      // template's category, never on the template itself.
                      footer: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // A couple's own category too: its note opens the
                          // general guide (owner 2026-12-10).
                          if (!d.entry.isTemplate)
                            PlanningFeatureNotesSection(
                              blocks: d.blocks,
                              templateKey: _templateKey(ref, d.entry),
                            ),
                          const SizedBox(height: Spacing.xxl * 2),
                        ],
                      ),
                      itemCount: d.blocks.length,
                      onReorder:
                          (from, to) => _guard(
                            context,
                            () => ref
                                .read(planningEntryProvider(_args).notifier)
                                .moveBlock(d.blocks[from].id, to > from ? to - 1 : to),
                          ),
                      itemBuilder: (context, i) {
                        final b = d.blocks[i];
                        // The cover's photos are in the hero above: not twice.
                        // A countdown's When is shown and set in the
                        // countdown (owner 2026-12-07): not twice either.
                        if (b.id == cover?.block?.id ||
                            (ref.watch(planningWorkspaceR7OnProvider) &&
                                planningCountdownMergedDateIds(d).contains(b.id))) {
                          return KeyedSubtree(key: ValueKey('block-${b.id}'), child: const SizedBox.shrink());
                        }
                        final name = b.title ?? planningBlockLabel(AppLocalizations.of(context)!, b.type);
                        final ctl = ref.read(planningEntryProvider(_args).notifier);
                        final r5On = ref.watch(planningWorkspaceR5OnProvider);
                        // Its order as in effect (Bills v2: due order for a block with bills).
                        final billsV2 = ref.watch(planningBillsV2OnProvider);
                        final expenseView = b.type == PlanningBlockType.expenses
                            ? planningExpenseViewFor(ref.watch(planningExpenseViewProvider(b.id)), b, billsV2: billsV2)
                            : null;
                        final menu = GlassMenuButton<Object>(
                          tooltip: l.planning_entScrBlockOptions(name),
                          onSelected:
                              (m) => switch (m) {
                                _BlockMenu.edit => editPlanningLink(page, ref, _args, b),
                                _BlockMenu.kind => changePlanningGoalKind(page, ref, _args, b),
                                // Round 5: the weekly "How's it going?" on or off.
                                _BlockMenu.checkin => _guard(page, () => ctl.updateBlockPayload(b, {
                                      ...Map<String, dynamic>.from(b.payload)..remove('checkin'),
                                      if (!(b.progress?.checkinOn ?? false)) 'checkin': true,
                                    })),
                                _BlockMenu.up => _guard(page, () => ctl.moveBlock(b.id, i - 1)),
                                _BlockMenu.down => _guard(page, () => ctl.moveBlock(b.id, i + 1)),
                                _BlockMenu.delete => _deleteBlock(page, ref, d, b),
                                // An Expenses block's view: only what this person sees.
                                PlanningExpenseSort sort =>
                                  ref.read(planningExpenseViewProvider(b.id).notifier).update((v) => v.withSort(sort)),
                                PlanningExpensePayer payer =>
                                  ref.read(planningExpenseViewProvider(b.id).notifier).update((v) => v.withPayer(payer.id)),
                                _ => null,
                              },
                          itemBuilder:
                              (_) => [
                                if (b.type == PlanningBlockType.link && b.linkUrl != null)
                                  GlassMenuItem(value: _BlockMenu.edit, label: l.planning_entScrBlockEditLink),
                                if (b.type == PlanningBlockType.progress && b.progress != null && r5On)
                                  GlassMenuItem(value: _BlockMenu.kind, label: l.planning_entScrBlockChangeKind),
                                if (b.type == PlanningBlockType.progress && b.progress != null && r5On && !d.entry.isTemplate)
                                  GlassMenuItem(
                                    value: _BlockMenu.checkin,
                                    label: l.planning_entScrBlockCheckin,
                                    checked: b.progress!.checkinOn,
                                  ),
                                if (i > 0) GlassMenuItem(value: _BlockMenu.up, label: l.planning_entScrBlockUp),
                                if (i < d.blocks.length - 1)
                                  GlassMenuItem(value: _BlockMenu.down, label: l.planning_entScrBlockDown),
                                GlassMenuItem(value: _BlockMenu.delete, label: l.planning_entScrMenuDelete, destructive: true),
                                if (expenseView != null) ...[
                                  for (final (n, (sort, label)) in [
                                    if (billsV2 && planningBlockHasBills(b)) (PlanningExpenseSort.due, l.planning_entScrSortDue),
                                    (PlanningExpenseSort.added, l.planning_entScrSortAdded),
                                    (PlanningExpenseSort.lowest, l.planning_entScrSortLowest),
                                    (PlanningExpenseSort.highest, l.planning_entScrSortHighest),
                                  ].indexed)
                                    GlassMenuItem<Object>(
                                      value: sort,
                                      label: label,
                                      checked: expenseView.sort == sort,
                                      dividerAbove: n == 0,
                                    ),
                                  GlassMenuItem<Object>(
                                    value: const PlanningExpensePayer(null),
                                    label: l.planning_entScrPaidByAnyone,
                                    checked: expenseView.paidBy == null,
                                    dividerAbove: true,
                                  ),
                                  for (final m in d.members)
                                    GlassMenuItem<Object>(
                                      value: PlanningExpensePayer(m.id),
                                      label: l.planning_entScrPaidBy(planningMemberName(context, d.members, m.id)),
                                      checked: expenseView.paidBy == m.id,
                                    ),
                                ],
                              ],
                        );
                        // Text is part of the page, not a card: no drag (long-press
                        // selects words) and no swipe (it would fight text selection).
                        // Its menu still moves and deletes it. Content blocks read
                        // the same way once they hold something — a set date, a table
                        // with rows (its grid is its own frame, its rows own the
                        // swipe), photos (the stack is its own frame, the swipe
                        // browses it), a link's preview, a chosen place — and sit in
                        // a card only while empty, so there is something to tap.
                        // Tools (expenses, budget, countdown, checklist…) always do.
                        if (_readsAsNote(b)) {
                          final content = Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _menuInBlock(b)
                                ? [Expanded(child: _blockBody(d, b, menu: menu))]
                                : [Expanded(child: _blockBody(d, b)), menu],
                          );
                          // A table with rows sits in a flat card too, as the tools
                          // (owner 2026-12-07); still no card swipe: its rows own it.
                          final table = b.type == PlanningBlockType.table;
                          final body = Padding(
                            // Keyed so a pill under the title can bring it into view.
                            key: doc.keyForBlock(b.id),
                            padding: EdgeInsets.only(bottom: table ? Spacing.smMd : Spacing.sm),
                            child: table
                                ? CardInkWell(
                                    elevation: 0,
                                    semanticContainer: false,
                                    margin: EdgeInsets.zero,
                                    child: content,
                                  )
                                : content,
                          );
                          return KeyedSubtree(
                            key: ValueKey('block-${b.id}'),
                            child: _motion(
                              b,
                              b.type == PlanningBlockType.text
                                  ? body
                                  // Insert goes after the block last tapped.
                                  : Listener(onPointerDown: (_) => doc.select(b.id), child: body),
                            ),
                          );
                        }
                        return _DragWhenItFits(
                          key: ValueKey('block-${b.id}'),
                          index: i,
                          child: _motion(
                            b,
                            Dismissible(
                              key: ValueKey('dismiss-${b.id}'),
                              direction: DismissDirection.startToEnd, // swipe right = delete, as everywhere in Planning
                              // The delete takes the row away itself (and puts it back if it fails),
                              // so the swipe never leaves a dismissed widget in the tree.
                              confirmDismiss: (_) async {
                                await _deleteBlock(page, ref, d, b, animate: false);
                                return false;
                              },
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: Spacing.horizontalMd,
                                color: Theme.of(context).colorScheme.errorContainer,
                                child: const Icon(Icons.delete_outline_rounded),
                              ),
                              child: Listener(
                                // Insert goes after the block last tapped.
                                onPointerDown: (_) => doc.select(b.id),
                                // Keyed so a pill under the title can bring it into view.
                                child: KeyedSubtree(key: doc.keyForBlock(b.id), child: _withPaceAbove(d, b, planningBankDrawsOwnCards(ref, d, b)
                                  // The ideas bank draws its own two cards (owner 2026-12-07).
                                  ? Padding(
                                      padding: const EdgeInsets.only(bottom: Spacing.smMd),
                                      child: _blockBody(d, b, menu: menu),
                                    )
                                  : CardInkWell(
                                  // Flat, as the whole workspace (owner 2026-12-06).
                                  elevation: 0,
                                  margin: const EdgeInsets.only(bottom: Spacing.smMd),
                                  // The countdown panel nearly fills its card (owner 2026-12-06).
                                  padding: b.type == PlanningBlockType.countdown
                                      ? const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.md)
                                      // Under Set budget, the same gap as between it and the
                                      // divider above (owner 2026-12-07).
                                      : b.type == PlanningBlockType.budget
                                      ? const EdgeInsets.fromLTRB(Spacing.lg, Spacing.lg, Spacing.lg, Spacing.sm)
                                      : null,
                                  child: Padding(
                                    padding: b.type == PlanningBlockType.countdown
                                        ? const EdgeInsets.symmetric(vertical: Spacing.xs)
                                        // A goal, a checklist, expenses and a budget span their card:
                                        // only the card's own padding (owner 2026-12-06).
                                        // Less room above the title row (owner 2026-12-07).
                                        : b.type == PlanningBlockType.budget
                                            ? EdgeInsets.zero
                                        : _spansCard.contains(b.type)
                                            ? const EdgeInsets.symmetric(vertical: Spacing.sm)
                                            : const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, 0, Spacing.sm),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: _menuInBlock(b)
                                          ? [Expanded(child: _blockBody(d, b, menu: menu))]
                                          : [Expanded(child: _blockBody(d, b)), menu],
                                    ),
                                  ),
                                ))),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (async.hasValue) PlanningRibbon(
                onInsert: (type) => _addBlock(context, ref, type),
                // Round 2: Wishlist joins Insert only with its flag on.
                tools: planningInsertTools(
                    AppLocalizations.of(context)!,
                    wishlist: ref.watch(planningWorkspaceR2OnProvider),
                    pick: ref.watch(planningWorkspaceR6OnProvider)),
              ),
          ],
        ),
      ),
    );
  }
}

/// A pill coming in: a fade and a short rise, each a little after the one
/// before ([order]); at rest under reduce motion (SettleIn).
class _PillIn extends StatelessWidget {
  const _PillIn({super.key, required this.order, required this.child});
  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) => SettleIn(
    beginOffset: const Offset(0, 0.35),
    duration: Duration(milliseconds: 320 + 90 * order),
    curve: Curves.easeOutCubic,
    child: child,
  );
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.detail, required this.args, this.showTitle = true, this.centered = false});
  final PlanningEntryDetail detail;
  final PlanningEntryArgs args;

  /// False under a cover or a date's hero, which carry the name itself.
  final bool showTitle;

  /// Under a date's hero: the pills centred (owner 2026-12-08).
  final bool centered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = detail.blocks.where((b) => b.type == PlanningBlockType.date && b.dateStart != null).firstOrNull;
    final items = [
      for (final b in detail.blocks)
        if (b.type == PlanningBlockType.checklist) ...b.items,
    ];
    final done = items.where((i) => i.isChecked).length;
    // Where the checklist pill goes: the first list with something open,
    // else the first list.
    final lists = detail.blocks.where((b) => b.type == PlanningBlockType.checklist && b.items.isNotEmpty);
    final list = lists.where((b) => b.items.any((i) => !i.isChecked)).firstOrNull ?? lists.firstOrNull;
    final doc = PlanningDocScope.read(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final outbox = ref.watch(planningOutboxProvider);
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    final syncNotices = <Widget>[
              ValueListenableBuilder<int>(
                valueListenable: outbox.pendingCount,
                builder:
                    (_, n, __) =>
                        n == 0
                            ? const SizedBox.shrink()
                            : Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: Spacing.xs,
                              children: [
                                _PillIn(
                                  key: const ValueKey('pill-in-sync'),
                                  order: 2,
                                  child: InfoPill(
                                  icon: Icons.cloud_upload_outlined,
                                  label: l.planning_entScrChangesWaiting(n),
                                ),
                                ),
                                TextButton(
                                  onPressed:
                                      () => outbox.replay().then((r) {
                                        if (r.sent > 0 || r.dropped.isNotEmpty) {
                                          ref.invalidate(planningEntryProvider(args));
                                        }
                                      }),
                                  child: Text(l.planning_entScrRetrySync),
                                ),
                              ],
                            ),
              ),
              ValueListenableBuilder<int>(
                valueListenable: outbox.droppedCount,
                builder:
                    (_, n, __) =>
                        n == 0
                            ? const SizedBox.shrink()
                            : _PillIn(
                              key: const ValueKey('pill-in-dropped'),
                              order: 3,
                              child: InfoPill(
                              icon: Icons.error_outline_rounded,
                              error: true,
                              label: l.planning_entScrChangesDropped(n),
                              onDismiss: outbox.acknowledgeDropped,
                            ),
                            ),
              ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          if (detail.entry.isTemplate)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: Spacing.smMd),
              padding: Spacing.allSm,
              decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadiusTokens.smAll),
              child: Text(l.planning_entScrTemplateNote, style: TextStyle(color: scheme.onTertiaryContainer)),
            ),
          // Searching the Date ideas bank, its title steps aside for the
          // results (owner 2026-12-07).
          if (showTitle && (!detail.entry.isDateBank || ref.watch(planningIdeaSearchProvider(detail.entry.id)) == null)) ...[
            _TitleField(entry: detail.entry, args: args),
            const Gap(Spacing.sm),
          ],
          // Opens in at the top when costs are split, closes away when
          // stopped (owner 2026-12-07); none with reduce motion.
          AnimatedSwitcher(
            duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SizeTransition(sizeFactor: a, axisAlignment: -1, child: child),
            ),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, if (current != null) current],
            ),
            child: switch (detail.entry.split) {
              final split? => _SplitCard(key: const ValueKey('planning-split-card'), detail: detail, split: split, args: args),
              null => const SizedBox(key: ValueKey('planning-split-none'), width: double.infinity),
            },
          ),
          // The plan's facts as soft pills (owner 2026-12-06, after the
          // "Coffee catch up" reference). No countdown pill: the countdown
          // block sits first, just under it.
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            alignment: centered ? WrapAlignment.center : WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (date != null)
                // Each pill fades and rises in, one after another (owner
                // 2026-12-06); keyed, so it plays once, and a pill that
                // shows later (sync) comes in the same way.
                _PillIn(
                  key: const ValueKey('pill-in-date'),
                  order: 0,
                  child: InfoPill(
                  icon: Icons.event_rounded,
                  label: formatPlanningRange(context, date.dateStart, date.dateEnd),
                  // Each pill takes you to its block (owner 2026-12-06).
                  // A When the countdown stands in for: the countdown.
                  onTap: doc == null
                      ? null
                      : () => doc.revealBlock(
                            detail.blocks
                                    .where((b) => planningCountdownMergedDate(b, detail)?.id == date.id)
                                    .firstOrNull
                                    ?.id ??
                                date.id,
                            reduceMotion: reduce),
                  tapHint: l.planning_entScrShowDate,
                ),
                ),
              if (items.isNotEmpty)
                _PillIn(
                  key: const ValueKey('pill-in-checklist'),
                  order: 1,
                  child: InfoPill(
                  // A ring for the share done, as the Today widget's; it
                  // sweeps up to it, and glides when a tick changes it.
                  leading: SizedBox.square(
                    dimension: 16,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: done / items.length),
                      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) => CircularProgressIndicator(
                        value: v,
                        strokeWidth: 2.5,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.outlineVariant,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  label: l.planning_entScrChecklistDone(done, items.length),
                  onTap: doc == null || list == null ? null : () => doc.revealBlock(list.id, reduceMotion: reduce),
                  tapHint: l.planning_entScrShowChecklist,
                ),
                ),
              // Sync notices: in the row; under it when centred, where a
              // hidden one's spacing would pull the pills off centre.
              if (!centered) ...syncNotices,
            ],
          ),
          if (centered) ...[
            for (final n in syncNotices) n,
          ],
          // The Date ideas bank's privacy note sits above its card, the
          // hero's md under it (owner 2026-12-07); not while searching.
          if (detail.entry.isDateBank &&
              !detail.entry.isTemplate &&
              ref.watch(planningWorkspaceR6OnProvider) &&
              ref.watch(planningWorkspaceR7OnProvider) &&
              ref.watch(planningIdeaSearchProvider(detail.entry.id)) == null)
            const Padding(
              key: ValueKey('pick-note'),
              padding: EdgeInsets.only(top: Spacing.sm),
              child: PlanningPickNote(),
            ),
        ],
      ),
    );
  }
}

/// Who evens out with whom, per currency, inside this plan only (spec D6).
class _SplitCard extends ConsumerWidget {
  const _SplitCard({super.key, required this.detail, required this.split, required this.args});
  final PlanningEntryDetail detail;
  final PlanningSplit split;
  final PlanningEntryArgs args;

  Future<void> _settle(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
    final ok = await planningConfirm(
      context,
      title: l.planning_entScrSettleTitle,
      message: l.planning_entScrSettleBody,
      confirmText: l.planning_entScrSettleConfirm,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(planningEntryProvider(args).notifier).settleSplit();
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Spacing.smMd),
      padding: Spacing.allSm,
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadiusTokens.smAll),
      child: Row(
        children: [
          Icon(Icons.balance_rounded, color: scheme.onSecondaryContainer),
          const Gap(Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (split.isEven)
                  Text(l.planning_entScrAllEven, style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSecondaryContainer))
                else
                  for (final b in split.balances)
                    Text(
                      l.planning_entScrOwes(
                        planningMemberName(context, detail.members, b.owedBy),
                        planningMemberName(context, detail.members, b.owedTo),
                        formatPlanningMoney(b.minor, b.currency),
                      ),
                      style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSecondaryContainer),
                    ),
              ],
            ),
          ),
          if (!split.isEven)
            if (isTextScaledUp(context))
              // Spec 1 W10a: above 1.0 the button keeps to 40% of the screen
              // and the balances get the rest of the card.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
                child: TextButton(onPressed: () => _settle(context, ref), child: Text(l.planning_entScrMarkSettled)),
              )
            else
              TextButton(onPressed: () => _settle(context, ref), child: Text(l.planning_entScrMarkSettled)),
        ],
      ),
    );
  }
}

/// The plan's title, edited in place like a document title. Saves when
/// the cursor leaves it or on Done; a blank title is put back.
class _TitleField extends ConsumerStatefulWidget {
  const _TitleField({required this.entry, required this.args});
  final PlanningEntry entry;
  final PlanningEntryArgs args;

  @override
  ConsumerState<_TitleField> createState() => _TitleFieldState();
}

class _TitleFieldState extends ConsumerState<_TitleField> {
  // A mic at the end of the title (dictation, plan 2026-12-03).
  late final _c = DictationTextEditingController(text: widget.entry.title, maxCodePoints: 120);
  final _focus = FocusNode();

  /// The title shown when a partner's rename was held back by a dictation
  /// session (final review I1); null when nothing is held.
  String? _heldFrom;

  @override
  void initState() {
    super.initState();
    _c.dictationFocusNode = _focus;
    _c.addListener(_onDictation);
    _focus.addListener(() {
      if (!_focus.hasFocus) {
        // The words heard so far land before the save reads the title.
        _c.keepDictatedWords();
        if (_applyHeldRename()) return;
        _save();
      }
    });
  }

  @override
  void didUpdateWidget(_TitleField old) {
    super.didUpdateWidget(old);
    // A partner's rename, or a new note titled from its first line; never
    // under a dictation session (held, and shown when it ends).
    if (widget.entry.title == _c.text) return;
    if (_c.isDictating) {
      // Focused or not: the mic focuses the title, but nothing is typed yet.
      _heldFrom ??= _c.text;
    } else if (!_focus.hasFocus) {
      _c.text = widget.entry.title;
    }
  }

  /// The session ended: a rename held back is shown, unless words landed.
  void _onDictation() {
    if (_heldFrom != null && !_c.isDictating && !_focus.hasFocus) _applyHeldRename();
  }

  /// True when the held rename was shown (the title wasn't changed here).
  bool _applyHeldRename() {
    final from = _heldFrom;
    if (from == null || _c.isDictating) return false;
    _heldFrom = null;
    if (_c.text != from) return false; // words landed: the person's title
    _c.text = widget.entry.title;
    return true;
  }

  @override
  void dispose() {
    _c.removeListener(_onDictation);
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = _c.text.trim();
    if (t.isEmpty) {
      _c.text = widget.entry.title;
      return;
    }
    if (t == widget.entry.title) return;
    try {
      await ref.read(planningEntryProvider(widget.args).notifier).rename(t);
    } catch (e) {
      if (mounted) {
        _c.text = widget.entry.title;
        showPlanningError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mic = dictationFieldSuffix(ref, _c);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48), // tap target (spec §5)
      child: ListenableBuilder(
        listenable: _c,
        builder: (context, _) => TextField(
          controller: _c,
          focusNode: _focus,
          style: Theme.of(context).textTheme.headlineSmall,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [CodePointLengthFormatter(120)],
          maxLines: null,
          // Dictation: a touch elsewhere or inside keeps the words; the caret
          // waits until they land.
          onTap: mic == null ? null : _c.onTapInsideWhileDictating,
          onTapOutside: _c.isDictating ? _c.onTapOutsideWhileDictating : null,
          showCursor: _c.dictationPreview.isNotEmpty ? false : null,
          decoration: InputDecoration(
            hintText: _c.hintWhileDictating(AppLocalizations.of(context)!.planning_entScrTitleHint),
            suffixIcon: mic,
            // Plain document title: no fill and no outline in any state (the
            // app's input theme adds both to text fields).
            filled: false,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          onSubmitted: (_) {
            _c.keepDictatedWords(DictationStopReason.submitted);
            _focus.unfocus();
          },
        ),
      ),
    );
  }
}

/// Long-press drag-to-reorder for a block, offered only while the block fits
/// on screen. A block taller than the list (an Expenses block with its
/// chart, a long checklist) can't be dragged without the list's auto-scroll
/// failing, so it is moved with Move up / Move down in its menu instead.
class _DragWhenItFits extends StatefulWidget {
  const _DragWhenItFits({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<_DragWhenItFits> createState() => _DragWhenItFitsState();
}

class _DragWhenItFitsState extends State<_DragWhenItFits> {
  final _measured = GlobalKey();
  bool _fits = true;

  void _check() {
    if (!mounted) return;
    final box = _measured.currentContext?.findRenderObject();
    final viewport = Scrollable.maybeOf(context)?.position;
    if (box is! RenderBox || !box.hasSize || viewport == null || !viewport.hasViewportDimension) return;
    final fits = box.size.height < viewport.viewportDimension;
    if (fits != _fits) setState(() => _fits = fits);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    return ReorderableDelayedDragStartListener(
      index: widget.index,
      enabled: _fits,
      child: KeyedSubtree(key: _measured, child: widget.child),
    );
  }
}
