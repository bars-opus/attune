import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/core/flags/journal_offline_search_flag.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/journal_text_split.dart';
import '../providers/journal_sync.dart';

import '../../data/repositories/reflection_journal_repository.dart';
import '../providers/reflection_journal_providers.dart';

/// One visit to an entry: the saves still landing as the page closes, and
/// whether any text changed (the reflection runs once, after, if so).
class JournalVisit {
  final List<Future<void>> _pending = [];
  bool textChanged = false;

  void track(Future<void> f) => _pending.add(f.then((_) {}, onError: (Object _) {}));

  Future<void> settled() => Future.wait(List.of(_pending));
}

/// A journal text block's words go to the owner's own entry. With the
/// `journal_offline_search` flag on (and the encrypted outbox usable) they
/// go through the outbox (journal_sync.dart): kept on the phone until the
/// server has them, never an error snackbar for no signal, long text going
/// on in a new block. Otherwise as before.
class JournalTextSaver extends NoteTextSaver {
  JournalTextSaver(WidgetRef ref, this._entryId, {required this.visit, required this.titleFromFirstLine, required AppLocalizations loc})
    : _loc = loc,
      _ctl = ref.read(journalEntryDetailProvider(_entryId).notifier),
      _repo = ref.read(reflectionJournalRepositoryProvider),
      _on = ref.read(journalOfflineSearchOnProvider),
      _sync = ref.read(journalSyncProvider);

  final bool _on;
  final JournalSync? _sync;

  /// The words this saver shows (the entry screen's language).
  final AppLocalizations _loc;

  /// The outbox is used (decided per save: it may finish opening later).
  JournalSync? get _outbox => _on && (_sync?.available ?? false) ? _sync : null;

  final String _entryId;
  final JournalVisit visit;

  /// True for the entry's first text block while the entry has no title.
  final bool Function() titleFromFirstLine;
  final JournalEntryController _ctl;

  // Captured up front: closing the entry disposes its controller before the
  // last save runs, so that save goes straight to the repository.
  final ReflectionJournalRepository _repo;

  // Through the outbox long text is cut (splitIfLong), never refused.
  @override
  int get maxPlainChars => _outbox != null ? 500000 : 10000;
  @override
  int get maxPayloadBytes => _outbox != null ? 1000000 : 16384;
  @override
  String goneMessage(AppLocalizations l) => l.reflectionJournal_partRemovedSnack;
  @override
  String conflictTitle(AppLocalizations l) => l.reflectionJournal_conflictChanged;

  /// Tracked by the visit too: leaving while this is on its way waits for
  /// it before reflecting (otherwise the reflection reads the old text).
  @override
  Future<NoteSaveResult> save(String blockId, int version, List<Map<String, dynamic>> ops) {
    final sync = _outbox;
    if (sync != null) return _saveThrough(sync, blockId, version, ops);
    final f = _ctl.saveText(blockId, version, ops).then((r) {
      if (r is NoteSaved) visit.textChanged = true;
      return r;
    });
    visit.track(f);
    return f;
  }

  Future<NoteSaveResult> _saveThrough(JournalSync sync, String blockId, int version, List<Map<String, dynamic>> ops) async {
    _ctl.putText(blockId, ops);
    try {
      final r = await sync.saveTextNow(_entryId, blockId, version, ops, snapshot: _ctl.currentOrNull);
      if (r is NoteSaved && r.version != version) _ctl.putText(blockId, ops, version: r.version);
      return r;
    } catch (_) {
      // The outbox couldn't keep it (no key): today's direct save.
      return _ctl.saveText(blockId, version, ops);
    }
  }

  @override
  NoteSplit? splitIfLong(String blockId, int version, List<Map<String, dynamic>> ops) {
    final sync = _outbox;
    if (sync == null) return null;
    final chunks = journalSplitDelta(ops);
    if (chunks.length < 2) return null;
    final tails = [for (var i = 1; i < chunks.length; i++) const Uuid().v4()];
    _ctl.applySplit(blockId, chunks, tails);
    // The outbox couldn't keep it (the disk refused): straight to the
    // server, as a save would (final review I5).
    visit.track(sync.split(_entryId, blockId, version, chunks, tails, snapshot: _ctl.currentOrNull).then((ok) async {
      if (!ok) await _splitDirect(blockId, version, chunks, tails, update: true);
    }));
    return NoteSplit(kept: chunks.first, continueIn: tails.last);
  }

  /// One split after another, on the server directly; stops at a clash.
  Future<void> _splitDirect(
    String blockId,
    int version,
    List<List<Map<String, dynamic>>> chunks,
    List<String> tails, {
    bool update = false,
  }) async {
    var from = blockId;
    var base = version;
    try {
      for (var i = 0; i < tails.length; i++) {
        final r = await _repo.splitBlock(from, base, before: chunks[i], after: chunks[i + 1], afterId: tails[i]);
        if (r.status != 'saved') return;
        visit.textChanged = true;
        final landed = r.detail?.blocks.where((b) => b.id == from).firstOrNull;
        if (update && landed != null) _ctl.putText(from, chunks[i], version: landed.version);
        from = tails[i];
        base = 1;
      }
    } catch (e) {
      debugPrint('[journal] direct split failed: ${e.runtimeType}');
    }
  }

  @override
  void saveOnLeave(String blockId, int version, List<Map<String, dynamic>> ops) {
    final sync = _outbox;
    if (sync != null) {
      // Queued only: it is sent with the rest when the entry has closed.
      final titleIt = titleFromFirstLine();
      final snapshot = _ctl.currentOrNull;
      final chunks = journalSplitDelta(ops);
      visit.track(() async {
        final bool kept;
        if (chunks.length > 1) {
          final tails = [for (var i = 1; i < chunks.length; i++) const Uuid().v4()];
          kept = await sync.split(_entryId, blockId, version, chunks, tails, snapshot: snapshot);
          if (!kept) await _splitDirect(blockId, version, chunks, tails);
        } else {
          kept = await sync.saveText(_entryId, blockId, version, ops, snapshot: snapshot);
          // The outbox couldn't keep it: straight to the server (final
          // review I5), as with the flag off.
          if (!kept) {
            final r = await _repo.saveText(blockId, version, ops);
            if (r.status == 'saved') visit.textChanged = true;
          }
        }
        final title = firstLine(_plain(chunks.first));
        if (!titleIt || title == null) return;
        if (kept) {
          await sync.saveTitle(_entryId, snapshot?.entry.titleVersion ?? 1, title, ifUntitled: true);
        } else if (visit.textChanged) {
          await _repo.rename(_entryId, title);
        }
      }());
      return;
    }
    final titleIt = titleFromFirstLine();
    visit.track(_repo.saveText(blockId, version, ops).then((r) async {
      if (r.status != 'saved') return;
      visit.textChanged = true;
      final title = firstLine(r.block.plainText);
      if (titleIt && title != null) await _repo.rename(_entryId, title);
    }));
  }

  @override
  Future<void> afterSave(String? plainText) async {
    if (!titleFromFirstLine()) return;
    final title = firstLine(plainText);
    if (title == null) return;
    final sync = _outbox;
    if (sync != null) {
      // Never over a title set on another device (the server checks).
      _ctl.putTitle(title);
      await sync.saveTitle(_entryId, _ctl.currentOrNull?.entry.titleVersion ?? 1, title, ifUntitled: true, snapshot: _ctl.currentOrNull);
      return;
    }
    try {
      await _ctl.rename(title);
    } catch (_) {}
  }

  @override
  void showError(BuildContext context, Object error) =>
      context.showErrorSnackbar(
        error is JournalTooLong
            ? AppLocalizations.of(context)!.reflectionJournal_textTooLong
            : AppLocalizations.of(context)!.reflectionJournal_saveRetrying,
      );

  static String _plain(List<Map<String, dynamic>> ops) => [for (final op in ops) if (op['insert'] is String) op['insert'] as String].join();

  static String? firstLine(String? text) {
    final line = (text ?? '').split('\n').map((l) => l.trim()).firstWhere((l) => l.isNotEmpty, orElse: () => '');
    if (line.isEmpty) return null;
    final runes = line.runes.toList();
    return runes.length <= 120 ? line : String.fromCharCodes(runes.take(120));
  }
}
