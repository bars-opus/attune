import 'package:attune/core/widgets/photo_source_sheet.dart';
import 'package:attune/core/notes/note_entry_skeleton.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:attune/core/dictation/dictation_machine.dart' show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_field_mic.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/planning/domain/code_point_limit.dart';
import 'package:attune/features/planning/domain/delta_sanitizer.dart';
import 'package:attune/features/planning/data/planning_models.dart' show PlanningBlockType;
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/planning/presentation/widgets/photo_block_view.dart' show planningPhotoPickerProvider;
import 'package:attune/features/planning/presentation/widgets/planning_block_motion.dart';
import 'package:attune/features/planning/presentation/widgets/planning_doc_scope.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:attune/features/opinions/presentation/widgets/need_support_link.dart';
import 'package:attune/features/planning/presentation/widgets/conflict_sheet.dart';
import 'package:attune/core/flags/journal_offline_search_flag.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/journal_note.dart';
import '../../data/repositories/reflection_journal_repository.dart';
import '../../data/outbox/journal_ops.dart' show JournalConflict;
import '../../domain/journal_text_split.dart';
import '../providers/journal_sync.dart';
import '../providers/reflection_journal_providers.dart';
import '../widgets/journal_held_photo.dart';
import '../widgets/journal_photo_block.dart';
import '../widgets/journal_save_status.dart';
import '../widgets/journal_support_card.dart';
import '../widgets/journal_text_saver.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/premium_notice.dart';

class JournalEntryArgs {
  const JournalEntryArgs({required this.entryId, this.isNew = false, this.prompt});
  final String entryId;
  final bool isNew;
  final String? prompt;
}

/// What Insert offers in a journal entry.
List<(PlanningBlockType, IconData, String)> journalBlockTools(
  AppLocalizations loc,
) => [
  (PlanningBlockType.text, Icons.notes_rounded, loc.reflectionJournal_blockText),
  (
    PlanningBlockType.photo,
    Icons.photo_library_outlined,
    loc.reflectionJournal_blockPhoto,
  ),
];

enum _EntryMenu { pin, unpin, delete, support }

enum _BlockMenu { up, down, remove }

/// A journal entry, written like a note: a title, then text and photos.
/// Private to its writer; nothing here reaches a partner.
class JournalEntryScreen extends ConsumerStatefulWidget {
  const JournalEntryScreen({super.key, required this.entryId, this.isNew = false, this.prompt});
  final String entryId;
  final bool isNew;
  final String? prompt;

  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  final _doc = PlanningDocController();
  final _visit = JournalVisit();
  // Captured while ref is usable: dispose (and the work it schedules) runs
  // after the widget is gone.
  late final ReflectionJournalRepository _repo;
  late final JournalListNotifier _list;
  late final JournalSupportOffers _offers;
  late final JournalAnalysisListener _onAnalysis;
  JournalEntryDetail? _last;
  bool _promptDismissed = false;

  /// journal_offline_search on: the outbox (null off or signed out).
  JournalSync? _sync;
  bool _conflictsChecked = false;

  /// Photos that couldn't go up yet (audit M-4): held, leaving the entry
  /// included, until Retry or Discard (journalHeldPhotosProvider).
  List<Uint8List> get _held => ref.read(journalHeldPhotosProvider)[widget.entryId] ?? const [];
  bool _retrying = false;

  /// Going to the background saves what was just typed (final review I4).
  AppLifecycleListener? _life;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(reflectionJournalRepositoryProvider);
    _list = ref.read(journalListProvider.notifier);
    _offers = ref.read(journalSupportOffersProvider.notifier);
    _onAnalysis = journalAnalysisListener(ref);
    if (ref.read(journalOfflineSearchOnProvider)) _sync = ref.read(journalSyncProvider);
    // No reflection while the entry is open; the queued one runs on close.
    _sync?.opened(widget.entryId);
    // Through the outbox, the words being typed are kept the moment the app
    // goes to the background (the system may close it there); journal only,
    // the shared editor is unchanged.
    if (_sync != null) {
      _life = AppLifecycleListener(onInactive: _keepTyping, onHide: _keepTyping);
    }
  }

  void _keepTyping() {
    final active = _doc.active;
    if (active != null) unawaited(active.flush().then((_) {}, onError: (Object _) {}));
  }

  @override
  void dispose() {
    _life?.dispose();
    _doc.dispose();
    // The blocks (children) have already queued their last saves. Once those
    // land: one reflection if any text changed, then a fresher list.
    final visit = _visit;
    final repo = _repo;
    final list = _list;
    final offers = _offers;
    final onAnalysis = _onAnalysis;
    final sync = _sync;
    final id = widget.entryId;
    scheduleMicrotask(() async {
      await visit.settled();
      // Through the outbox the reflection is queued with the writing and
      // runs once it has all reached the server (audit I-6).
      sync?.closed(id);
      // Spec 1 W9c: support_offered shows the writer's card and hides the
      // entry's reflection (this run only); any other answer puts it away.
      if (visit.textChanged) {
        final ticket = offers.nextTicket(id);
        unawaited(repo.analyseEntry(id).then((a) => onAnalysis(id, ticket, a), onError: (Object _) {}));
      }
      unawaited(list.refresh());
    });
    super.dispose();
  }

  /// A new entry closed with nothing written, titled or added is removed.
  void _onPop(bool didPop) {
    if (!didPop || !widget.isNew) return;
    final d = _last;
    if (d == null || _doc.anyText || !d.isUntouched || _held.isNotEmpty) return;
    final sync = _sync;
    _list.forget(widget.entryId);
    if (sync != null && sync.isLocalNew(widget.entryId)) {
      sync.forgetNew(widget.entryId); // never reached the server (audit M-6)
      return;
    }
    unawaited(() async {
      await sync?.discard(widget.entryId);
      await _repo.purgeEntry(widget.entryId);
    }().then((_) {}, onError: (Object _) {}));
  }

  /// Mine goes back (final review I7, I8): a removed part's words as a new
  /// part; long words in parts, as typing would; true once it is kept.
  Future<bool> _keepMine(JournalSync sync, JournalConflict c) async {
    final id = widget.entryId;
    if (c.isTitle) return sync.saveTitle(id, c.theirsVersion, c.mineTitle);
    final ops = c.mineOps;
    if (ops == null) return true;
    if (c.gone) {
      try {
        await _ctl.addBlock('text', payload: {'delta': ops});
        return true;
      } catch (_) {
        if (mounted) context.showWarningSnackbar(AppLocalizations.of(context)!.reflectionJournal_needsConnectionKept);
        return false;
      }
    }
    // A refused part goes on from what the server holds now.
    final now = _last?.blocks.where((b) => b.id == c.blockId).firstOrNull?.version;
    final base = c.kept ? (now ?? c.theirsVersion) : c.theirsVersion;
    final chunks = journalSplitDelta(ops);
    if (chunks.length > 1) {
      return sync.split(id, c.blockId!, base, chunks, [for (var i = 1; i < chunks.length; i++) const Uuid().v4()]);
    }
    return sync.saveText(id, c.blockId!, base, ops);
  }

  /// Writing kept from an earlier visit that couldn't simply be saved:
  /// each meets the conflict sheet once the entry shows. Dismissed, it
  /// stays for next time.
  Future<void> _showConflicts() async {
    final sync = _sync;
    if (sync == null) return;
    final id = widget.entryId;
    var changed = false;
    for (final c in sync.conflictsFor(id)) {
      if (!mounted) break;
      final mine = c.isTitle ? (c.mineTitle ?? '') : deltaPlainText(c.mineOps ?? const []);
      final choice = await showConflictSheet(
        context,
        theirs: c.theirsText,
        mine: mine,
        title: c.gone
            ? AppLocalizations.of(context)!.reflectionJournal_conflictGone
            : c.kept
            ? AppLocalizations.of(context)!.reflectionJournal_conflictKept
            : AppLocalizations.of(context)!.reflectionJournal_conflictChanged,
      );
      if (choice == null) break;
      var kept = true;
      switch (choice) {
        case ConflictChoice.keepMine:
          kept = await _keepMine(sync, c);
        case ConflictChoice.copyMine:
          await Clipboard.setData(ClipboardData(text: mine));
          if (mounted) context.showInfoSnackbar(AppLocalizations.of(context)!.reflectionJournal_textCopied);
        case ConflictChoice.useTheirs:
          break;
      }
      // Not kept (no key, no signal): the conflict stays for next time.
      if (!kept) break;
      await sync.removeConflict(c.id);
      changed = true;
    }
    if (!changed) return;
    await sync.drain(quick: true);
    if (mounted) ref.invalidate(journalEntryDetailProvider(id));
  }

  JournalEntryController get _ctl => ref.read(journalEntryDetailProvider(widget.entryId).notifier);

  /// Removes that came back (the server refused): their block grows in
  /// again under a fresh key.
  final Map<String, int> _cameBack = {};

  /// Blocks just put back that way: they grow in under their fresh key even
  /// if a rebuild in between already used up `appeared` (review M5).
  final Set<String> _growBack = {};

  /// As a plan's blocks (PlanningBlockMotion): a block inserted grows in,
  /// one removed folds away before it goes, so the page never jumps.
  Widget _motion(String id, Widget child) {
    final enter = _growBack.remove(id) || _doc.appeared(id);
    return ListenableBuilder(
      listenable: _doc,
      builder: (_, child) => PlanningBlockMotion(
        key: ValueKey('motion-$id-${_cameBack[id] ?? 0}'),
        enter: enter,
        leaving: _doc.isLeaving(id),
        onLeft: () => _doc.left(id),
        child: child!,
      ),
      child: child,
    );
  }

  Future<void> _remove(String id) async {
    await _doc.leave(id);
    if (!mounted) return;
    var removed = false;
    await _guard(() async {
      await _ctl.deleteBlock(id);
      removed = true;
    });
    if (!removed && mounted) {
      setState(() {
        _cameBack[id] = (_cameBack[id] ?? 0) + 1;
        _growBack.add(id);
      });
    }
  }

  Future<void> _guard(Future<void> Function() f) async {
    try {
      await f();
    } on JournalLimitReached {
      if (mounted) context.showWarningSnackbar(AppLocalizations.of(context)!.reflectionJournal_entryFull(50, 10));
    } on JournalOffline {
      if (mounted) context.showWarningSnackbar(AppLocalizations.of(context)!.reflectionJournal_needsConnectionKept);
    } catch (_) {
      if (mounted) context.showErrorSnackbar(AppLocalizations.of(context)!.reflectionJournal_actionFailed);
    }
  }

  /// Insert, as in a word processor: where the cursor is (splitting the
  /// paragraph mid-way), else after the block last tapped, else at the end.
  final _ribbonKey = GlobalKey();

  Future<void> _insert(PlanningBlockType type) async {
    Map<String, dynamic>? payload;
    if (type == PlanningBlockType.photo) {
      // Full: said before a photo is picked, never after it went up (I-5).
      final blocks = _last?.blocks ?? const <JournalBlock>[];
      if (blocks.length >= 50 || blocks.where((b) => b.isPhoto).length + _held.length >= 10) {
        context.showWarningSnackbar(AppLocalizations.of(context)!.reflectionJournal_entryFull(50, 10));
        return;
      }
      // A photo needs the entry on the server (one written offline is
      // created first).
      final sync = _sync;
      if (sync != null && !await sync.ensureOnServer(widget.entryId)) {
        if (mounted) context.showWarningSnackbar(AppLocalizations.of(context)!.reflectionJournal_photosNeedConnection);
        return;
      }
      if (!mounted) return;
      // The source menu grows from the ribbon (its tools give no rect).
      final ribbon = _ribbonKey.currentContext;
      final source = await showPhotoSourceSheet(context, anchor: ribbon == null || !ribbon.mounted ? null : globalRectOf(ribbon));
      if (source == null || !mounted) return;
      final picked = await ref.read(planningPhotoPickerProvider)(source, 1);
      if (!mounted) return;
      if (picked.photos.isEmpty) {
        if (picked.rejected > 0) context.showWarningSnackbar(AppLocalizations.of(context)!.reflectionJournal_photoRejected);
        return;
      }
      final path = await _upload(picked.photos.first);
      if (path == null) return;
      payload = {'path': path};
    }
    await _place(type == PlanningBlockType.photo ? 'photo' : 'text', payload);
  }

  /// The photo goes up first; only then is its block made (nothing is ever
  /// half-saved). A failure offers Retry.
  Future<String?> _upload(Uint8List jpeg) async {
    final path = _ctl.newPhotoPath();
    try {
      await ref.read(journalMediaGatewayProvider).uploadJpeg(path, jpeg);
      return path;
    } catch (_) {
      if (mounted && _sync != null) {
        // Held on the entry until Retry or Discard (audit M-4).
        ref.read(journalHeldPhotosProvider.notifier).hold(widget.entryId, jpeg);
      } else if (mounted) {
        context.showErrorSnackbar(AppLocalizations.of(context)!.reflectionJournal_photoAddFailed, actionLabel: AppLocalizations.of(context)!.reflectionJournal_retry, onAction: () async {
          final retried = await _upload(jpeg);
          if (retried != null) await _place('photo', {'path': retried});
        });
      }
      return null;
    }
  }

  Future<void> _retryHeld(Uint8List jpeg) async {
    ref.read(journalHeldPhotosProvider.notifier).release(widget.entryId, jpeg);
    setState(() => _retrying = true);
    try {
      final path = await _upload(jpeg); // a failure holds it again
      if (path != null && mounted) await _place('photo', {'path': path});
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  Future<void> _place(String kind, Map<String, dynamic>? payload) => _guard(() async {
    final blocks = ref.read(journalEntryDetailProvider(widget.entryId)).valueOrNull?.blocks ?? const <JournalBlock>[];
    final active = _doc.active;
    if (active != null && blocks.any((b) => b.id == active.blockId)) {
      if (!await active.flush()) return;
      final c = active.controller;
      final plain = c.document.toPlainText();
      final at = c.selection.baseOffset.clamp(0, plain.length);
      final added = plain.substring(0, at).trim().isNotEmpty && plain.substring(at).trim().isNotEmpty
          ? await _ctl.insertAtCursor(kind,
              textBlockId: active.blockId,
              version: active.version(),
              before: sanitizeDelta(c.document.toDelta().slice(0, at).toJson()).ops,
              after: sanitizeDelta(c.document.toDelta().slice(at).toJson()).ops,
              payload: payload)
          : await _ctl.addBlock(kind, payload: payload, afterId: active.blockId);
      if (kind == 'text') _doc.focusWhenShown(added.id);
      return;
    }
    final selected = _doc.selectedBlockId;
    final after = blocks.any((b) => b.id == selected) ? selected : null;
    final added = await _ctl.addBlock(kind, payload: payload, afterId: after);
    if (after == null) _doc.revealEnd();
    if (kind == 'text') _doc.focusWhenShown(added.id);
  });

  Future<void> _confirmDelete() async {
    await BottomSheetUtils.showDocumentationBottomSheet(
      // Fits the longer message (photos too) with no overflow; text
      // scaling is capped at 1.0 app-wide.
      maxHeight: 460.h,
      context: context,
      widget: ConfirmationDialog(
        type: ConfirmationType.warning,
        icon: Icons.delete,
        title: AppLocalizations.of(context)!.reflectionJournal_deleteEntryTitle,
        message: AppLocalizations.of(context)!.reflectionJournal_deleteEntryBody,
        confirmText: AppLocalizations.of(context)!.reflectionJournal_delete,
        onConfirm: () async {
          try {
            await _repo.purgeEntry(widget.entryId);
          } catch (_) {
            if (mounted) context.showErrorSnackbar(AppLocalizations.of(context)!.reflectionJournal_deleteEntryFailed);
            return;
          }
          _list.forget(widget.entryId);
          if (mounted) context.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final async = ref.watch(journalEntryDetailProvider(widget.entryId));
    _last = async.valueOrNull ?? _last;
    if (async.hasValue && !_conflictsChecked && _sync != null) {
      _conflictsChecked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showConflicts());
      });
    }
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _onPop(didPop),
      child: PlanningDocScope(
        controller: _doc,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(), // hides the keyboard, which saves
          child: Scaffold(
            appBar: CircleAppBar(
              centerTitle: false,
              title: _sync == null ? null : JournalSaveStatus(entryId: widget.entryId),
              actions: [
                if (async.valueOrNull case final d?)
                  GlassMenuButton<_EntryMenu>(
                    tooltip: loc.reflectionJournal_entryOptions,
                    circleIcon: Icons.more_vert,
                    onSelected: (m) => switch (m) {
                      _EntryMenu.pin => _guard(() => _ctl.setPinned(true)),
                      _EntryMenu.unpin => _guard(() => _ctl.setPinned(false)),
                      _EntryMenu.delete => _confirmDelete(),
                      _EntryMenu.support => openSupportNow(context, ref, SupportLinkSource.journal),
                    },
                    itemBuilder: (_) => [
                      if (d.entry.pinnedAt == null)
                        GlassMenuItem(value: _EntryMenu.pin, label: loc.reflectionJournal_pin)
                      else
                        GlassMenuItem(value: _EntryMenu.unpin, label: loc.reflectionJournal_unpin),
                      GlassMenuItem(value: _EntryMenu.delete, label: loc.reflectionJournal_delete, destructive: true),
                      // Spec 1 W9c: always there (batch-8 ruling I-4: support
                      // never waits for journal_ai_insights).
                      GlassMenuItem(
                        value: _EntryMenu.support,
                        label: loc.support_needSupportNow,
                      ),
                    ],
                  ),
              ],
            ),
            body: Column(children: [
              Expanded(
                child: async.when(
                  skipLoadingOnReload: true,
                  loading: () => NoteEntrySkeleton(label: loc.reflectionJournal_loadingEntry),
                  error: (e, _) => Center(
                    child: ErrorStateWidget(
                      title: loc.reflectionJournal_entryOpenFailed,
                      primaryActionLabel: loc.reflectionJournal_tryAgain,
                      onPrimaryAction: () => ref.invalidate(journalEntryDetailProvider(widget.entryId)),
                    ),
                  ),
                  data: _page,
                ),
              ),
              for (final jpeg in ref.watch(journalHeldPhotosProvider)[widget.entryId] ?? const <Uint8List>[])
                JournalHeldPhoto(
                  key: ObjectKey(jpeg),
                  jpeg: jpeg,
                  busy: _retrying,
                  onRetry: () => _retryHeld(jpeg),
                  onDiscard: () => ref.read(journalHeldPhotosProvider.notifier).release(widget.entryId, jpeg),
                ),
              if (async.hasValue)
                PlanningRibbon(key: _ribbonKey, tools: journalBlockTools(loc), onInsert: (t) => _insert(t)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _page(JournalEntryDetail d) {
    _doc.seed(d.blocks.map((b) => b.id));
    final firstText = d.blocks.where((b) => b.isText).firstOrNull?.id;
    final showPrompt = widget.isNew && widget.prompt != null && !_promptDismissed;
    return ReorderableListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      scrollController: _doc.scroll,
      buildDefaultDragHandles: false,
      padding: AppContentWidth.padded(context, Spacing.horizontalMd),
      header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _TitleField(entryId: widget.entryId, detail: d),
        if (showPrompt)
          _PromptCard(prompt: widget.prompt!, onDismiss: () => setState(() => _promptDismissed = true)),
      ]),
      footer: Column(children: [
        // Spec 1 W9c: the writer's card instead of any reflection (the
        // controller has already dropped a hidden one).
        if (ref.watch(journalSupportOffersProvider).contains(widget.entryId))
          JournalSupportCard(onNotNow: () => _offers.dismiss(widget.entryId))
        else ...[
          if (d.analysis case final a? when a.status == 'completed' && (a.observation ?? '').isNotEmpty)
            _ReflectionCard(tone: a.tone, observation: a.observation!),
          // Subscriptions phase 3: a new reflection needs Solo; one already
          // written stays above.
          if (ref.watch(journalPremiumAnswersProvider).contains(widget.entryId))
            Padding(
              padding: const EdgeInsets.only(top: Spacing.md),
              child: PremiumNotice(message: AppLocalizations.of(context)!.reflectionJournal_reflectionsSolo, need: PremiumNeed.solo),
            ),
        ],
        const SizedBox(height: Spacing.xxl * 2),
      ]),
      itemCount: d.blocks.length,
      onReorder: (from, to) => _guard(() => _ctl.moveBlock(d.blocks[from].id, to > from ? to - 1 : to)),
      itemBuilder: (context, i) {
        final b = d.blocks[i];
        final loc = AppLocalizations.of(context)!;
        final kind = b.isPhoto ? 'photo' : 'text';
        final menu = GlassMenuButton<_BlockMenu>(
          tooltip: loc.reflectionJournal_blockOptions(kind),
          // PopupMenuButton's own icon and colour.
          icon: Icon(Icons.adaptive.more, color: IconTheme.of(context).color),
          // PopupMenuButton did nothing with no rows; a lone block has none.
          enabled: d.blocks.length > 1,
          onSelected: (m) => switch (m) {
            _BlockMenu.up => _guard(() => _ctl.moveBlock(b.id, i - 1)),
            _BlockMenu.down => _guard(() => _ctl.moveBlock(b.id, i + 1)),
            _BlockMenu.remove => _remove(b.id),
          },
          itemBuilder: (_) => [
            if (i > 0) GlassMenuItem(value: _BlockMenu.up, label: loc.reflectionJournal_moveUp),
            if (i < d.blocks.length - 1) GlassMenuItem(value: _BlockMenu.down, label: loc.reflectionJournal_moveDown),
            if (d.blocks.length > 1) GlassMenuItem(value: _BlockMenu.remove, label: loc.reflectionJournal_remove, destructive: true),
          ],
        );
        final body = b.isText
            ? NoteTextBlock(
                key: ValueKey('text-${b.id}'),
                blockId: b.id,
                delta: b.delta,
                version: b.version,
                autofocus: widget.isNew && b.id == firstText,
                placeholder: loc.reflectionJournal_placeholder,
                saverFor: (ref) => JournalTextSaver(
                  ref,
                  widget.entryId,
                  visit: _visit,
                  titleFromFirstLine: () =>
                      b.id == firstText && (_last?.entry.title ?? '').trim().isEmpty,
                  loc: loc,
                ),
              )
            : JournalPhotoBlock(path: b.photoPath ?? '');
        return ReorderableDelayedDragStartListener(
          key: ValueKey('block-${b.id}'),
          index: i,
          child: _motion(
            b.id,
            GestureDetector(
              onTap: b.isPhoto ? () => _doc.select(b.id) : null,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: body), menu]),
            ),
          ),
        );
      },
    );
  }
}

class _TitleField extends ConsumerStatefulWidget {
  const _TitleField({required this.entryId, required this.detail});
  final String entryId;
  final JournalEntryDetail detail;

  @override
  ConsumerState<_TitleField> createState() => _TitleFieldState();
}

class _TitleFieldState extends ConsumerState<_TitleField> {
  // A mic at the end of the title (dictation, plan 2026-12-03).
  late final _c = DictationTextEditingController(text: widget.detail.entry.title ?? '', maxCodePoints: 120);
  final _focus = FocusNode();

  /// The title shown when a rename was held back by a dictation session
  /// (final review I1); null when nothing is held.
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
    // Titled from the first line, or renamed on another device; never under
    // a dictation session (held, and shown when it ends).
    final t = widget.detail.entry.title ?? '';
    if (t == _c.text) return;
    if (_c.isDictating) {
      // Focused or not: the mic focuses the title, but nothing is typed yet.
      _heldFrom ??= _c.text;
    } else if (!_focus.hasFocus) {
      _c.text = t;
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
    _c.text = widget.detail.entry.title ?? '';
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
    if (t == (widget.detail.entry.title ?? '')) return;
    final sync = ref.read(journalOfflineSearchOnProvider) ? ref.read(journalSyncProvider) : null;
    if (sync != null && sync.available) {
      // Kept on the phone and sent when it can be; never put back (M-3).
      final ctl = ref.read(journalEntryDetailProvider(widget.entryId).notifier);
      ctl.putTitle(t);
      if (await sync.saveTitle(widget.entryId, widget.detail.entry.titleVersion, t.isEmpty ? null : t, snapshot: ctl.currentOrNull)) {
        unawaited(sync.drain());
        return;
      }
    }
    try {
      await ref.read(journalEntryDetailProvider(widget.entryId).notifier).rename(t.isEmpty ? null : t);
    } catch (_) {
      if (mounted) {
        _c.text = widget.detail.entry.title ?? '';
        context.showErrorSnackbar(AppLocalizations.of(context)!.reflectionJournal_renameFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mic = dictationFieldSuffix(ref, _c);
    final hint = MyDateFormat.toDate(widget.detail.entry.createdAt.toLocal());
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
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
            hintText: _c.hintWhileDictating(hint),
            suffixIcon: mic,
            filled: false,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: Spacing.sm),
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

class _PromptCard extends StatelessWidget {
  const _PromptCard({required this.prompt, required this.onDismiss});
  final String prompt;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.sm),
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.xs, Spacing.sm),
      decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadiusTokens.mdAll),
      child: Row(children: [
        Icon(Icons.lightbulb_outline_rounded, color: scheme.primary, size: 20),
        const SizedBox(width: Spacing.sm),
        Expanded(child: Text(prompt, style: Theme.of(context).textTheme.bodyMedium)),
        IconButton(tooltip: AppLocalizations.of(context)!.reflectionJournal_dismissPrompt, icon: const Icon(Icons.close_rounded), onPressed: onDismiss),
      ]),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({required this.tone, required this.observation});
  final String? tone;
  final String observation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(top: Spacing.md),
      padding: Spacing.allMd,
      decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: BorderRadiusTokens.mdAll),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Spec 1 W10a: the tone chip moves under the title when they
        // no longer fit side by side.
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: Spacing.xs, children: [
          Text(AppLocalizations.of(context)!.reflectionJournal_aReflection, style: text.titleSmall),
          if (tone != null) ...[
            const SizedBox(width: Spacing.sm),
            Chip(label: Text(tone!), visualDensity: VisualDensity.compact),
          ],
        ]),
        const SizedBox(height: Spacing.xs),
        Text(observation, style: text.bodyMedium),
      ]),
    );
  }
}
