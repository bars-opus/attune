// Personal journal: never lose writing (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 7).
//
// The journal's own outbox, modelled on Planning's (planning_outbox.dart,
// untouched): every read-modify-write under one lock, one replay at a time,
// first in first out, backoff with jitter, one pending save per text block.
// Kept per account in the encrypted store (journal_outbox_store.dart). A
// stale replay becomes a conflict kept for the next visit, never dropped;
// a part the server refuses is kept too. Once an entry's writing (or title)
// lands, one reflection is asked for it (it carries the crisis check), after
// the entry is closed.
import 'dart:async';
import 'dart:io' show HttpException, SocketException;
import 'dart:math';

import 'package:attune/features/planning/domain/delta_sanitizer.dart';
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/reflection_journal/data/cache/reflection_journal_cache.dart';
import 'package:attune/features/reflection_journal/data/models/journal_analysis.dart';
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_ops.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/data/repositories/reflection_journal_repository.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_support_providers.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException, PostgrestException, Supabase;
import 'package:uuid/uuid.dart';

/// A refusal the server will give again (final review C1): the journal's
/// own domain errors. Anything else (no signal, an expired or missing
/// session, 408, 429, 5xx, a timeout, a body that isn't JSON) is
/// transient and retried; queued writing is never dropped for it.
bool journalPermanentError(Object e) {
  if (e is JournalNotFound || e is JournalLimitReached || e is JournalTooLong) return true;
  if (e is PostgrestException) {
    final m = e.message;
    return m.contains('journal:') && !m.contains('journal:unauthenticated');
  }
  return false;
}

/// The session expired or isn't there yet: refresh it before the retry.
bool journalSessionError(Object e) {
  if (e is PostgrestException) {
    return e.code == '401' || e.code == 'PGRST301' || e.code == 'PGRST303' ||
        e.message.contains('journal:unauthenticated') || e.message.contains('JWT expired');
  }
  if (e is FunctionException) return e.status == 401;
  return false;
}

/// A reflection call refused for good (final review I1): only these use up
/// one of its tries; no signal, a timeout or the service being down never do.
bool journalReflectRefused(Object e) {
  if (e is SocketException || e is HttpException || e is TimeoutException) return false;
  if (e is FunctionException) {
    final s = e.status;
    return s >= 400 && s < 500 && s != 401 && s != 408 && s != 429;
  }
  if (e is PostgrestException) return journalPermanentError(e);
  if (e is JournalNotFound) return true;
  // ClientException and friends: the request never got an answer.
  return false;
}

class JournalSync extends ChangeNotifier {
  JournalSync({
    required JournalOutboxStore store,
    required ReflectionJournalRepository repo,
    required this.userId,
    required this.onAnalysis,
    this.onSessionExpired,
    Random? random,
  }) : _store = store,
       _repo = repo,
       _random = random ?? Random();

  final JournalOutboxStore _store;
  final ReflectionJournalRepository _repo;
  final String userId;
  final void Function(String entryId, JournalAnalysis answer) onAnalysis;

  /// Refreshes the session after a 401 / missing session (final review C1).
  final Future<void> Function()? onSessionExpired;
  final Random _random;

  static const _uuid = Uuid();
  static const maxReflectAttempts = 5;

  /// How long one send may wait for an answer (final review M3).
  static const sendTimeout = Duration(seconds: 30);
  static const _maxKnown = 500;

  // ---- state (persisted) ----
  final List<JournalOp> _ops = [];
  final List<JournalConflict> _conflicts = [];
  final Map<String, Map<String, dynamic>> _snapshots = {};
  final Map<String, int> _known = {};
  final Map<String, int> _knownTitle = {};

  // ---- this run only ----
  final Map<String, JournalEntryDetail> _newLocal = {};
  final Set<String> _open = {};
  final Map<String, NoteSaveResult> _results = {};

  /// New entries whose create the server refused for good: kept on the
  /// phone (readable, copyable), not sent again this run (final review C1).
  final Set<String> _stuck = {};
  bool _available = false;
  bool _disposed = false;
  int _epoch = 0;
  Future<void>? _loaded;
  Future<void>? _draining;
  String? _sending;
  Timer? _retry;
  int _failures = 0;
  Set<String> _pending = const {};

  bool get available => _available;

  /// Entries with writing not yet on the server (a new set on every change).
  Set<String> get pendingEntries => _pending;

  bool hasPending(String entryId) => _pending.contains(entryId);

  /// Writing on this phone that isn't on the server: queued, or kept as a
  /// conflict (a wipe would delete it; final review I3).
  bool get hasUnsaved => _ops.any((o) => o is! ReflectOp) || _conflicts.isNotEmpty;

  @visibleForTesting
  int get queuedCount => _ops.where((o) => o is! ReflectOp).length;

  // ---------------------------------------------------------------- loading

  Future<void> start() => _loaded ??= _load();

  Future<void> _load() async {
    _epoch = _store.epoch;
    final s = await _store.read(userId);
    if (s == null) {
      // No key yet (keystore not ready): nothing kept, nothing written. The
      // next start tries again (final review M5).
      _loaded = null;
      return;
    }
    _available = true;
    for (final j in (s['ops'] as List? ?? const [])) {
      try {
        final op = JournalOp.fromJson(Map<String, dynamic>.from(j as Map));
        if (op != null) _ops.add(op);
      } catch (_) {}
    }
    for (final j in (s['conflicts'] as List? ?? const [])) {
      try {
        _conflicts.add(
          JournalConflict.fromJson(Map<String, dynamic>.from(j as Map)),
        );
      } catch (_) {}
    }
    (s['snapshots'] as Map? ?? const {}).forEach(
      (k, v) => _snapshots[k as String] = Map<String, dynamic>.from(v as Map),
    );
    (s['known'] as Map? ?? const {}).forEach(
      (k, v) => _known[k as String] = (v as num).toInt(),
    );
    (s['known_title'] as Map? ?? const {}).forEach(
      (k, v) => _knownTitle[k as String] = (v as num).toInt(),
    );
    _changed();
    if (_ops.isNotEmpty) unawaited(drain());
  }

  Map<String, dynamic> _toJson() => {
    'v': 1,
    'ops': [for (final o in _ops) o.toJson()],
    'conflicts': [for (final c in _conflicts) c.toJson()],
    'snapshots': _snapshots,
    'known': _known,
    'known_title': _knownTitle,
  };

  Future<bool> _persist() async {
    if (_disposed) return false;
    final ok = await _store.write(userId, _toJson(), expectEpoch: _epoch);
    if (!ok && _store.epoch != _epoch) {
      // Wiped (sign-out, quick exit): nothing of this account stays here.
      _ops.clear();
      _conflicts.clear();
      _snapshots.clear();
      _newLocal.clear();
      _available = false;
    }
    _changed();
    return ok;
  }

  void _changed() {
    _pending = Set.unmodifiable({
      for (final o in _ops)
        if (o is! ReflectOp) o.entryId,
    });
    if (!_disposed) notifyListeners();
  }

  // ------------------------------------------------------------------- lock

  Future<void>? _held;
  Future<T> _locked<T>(Future<T> Function() f) async {
    await start();
    while (_held != null) {
      await _held;
    }
    final done = Completer<void>();
    _held = done.future;
    try {
      return await f();
    } finally {
      _held = null;
      done.complete();
    }
  }

  // ------------------------------------------------------------ new entries

  /// A new entry, on this phone only until it has words or a title.
  JournalEntryDetail newLocal({
    required String entryId,
    required String blockId,
    String? prompt,
    DateTime? at,
  }) =>
      _newLocal[entryId] = journalLocalDetail(
        entryId: entryId,
        blockId: blockId,
        userId: userId,
        prompt: prompt,
        at: at ?? DateTime.now(),
      );

  JournalEntryDetail? localNew(String entryId) => _newLocal[entryId];

  bool isLocalNew(String entryId) => _newLocal.containsKey(entryId);

  void forgetNew(String entryId) => _newLocal.remove(entryId);

  /// Before the first change of a new entry: its create goes first.
  void _queueCreate(String entryId) {
    final d = _newLocal.remove(entryId);
    if (d == null) return;
    _ops.add(
      CreateEntryOp(
        opId: _uuid.v4(),
        entryId: entryId,
        blockId: d.blocks.first.id,
        promptUsed: d.entry.promptUsed,
        createdAt: d.entry.createdAt,
      ),
    );
    _snapshots[entryId] ??= journalDetailToJson(d);
  }

  /// A new entry left empty after all: its queued changes go (best effort).
  Future<void> discard(String entryId) => _locked(() async {
    _newLocal.remove(entryId);
    _ops.removeWhere((o) => o.entryId == entryId && o.opId != _sending);
    _conflicts.removeWhere((c) => c.entryId == entryId);
    _snapshots.remove(entryId);
    await _persist();
  });

  // ----------------------------------------------------------------- saving

  void _snapshot(String entryId, JournalEntryDetail? d) {
    if (d != null) _snapshots[entryId] = journalDetailToJson(d);
  }

  /// Queues [blockId]'s words. False when nothing could be kept (no key).
  Future<bool> saveText(
    String entryId,
    String blockId,
    int baseVersion,
    List<Map<String, dynamic>> ops, {
    JournalEntryDetail? snapshot,
  }) async =>
      (await _queueText(entryId, blockId, baseVersion, ops, snapshot)) != null;

  Future<String?> _queueText(
    String entryId,
    String blockId,
    int baseVersion,
    List<Map<String, dynamic>> ops,
    JournalEntryDetail? snapshot,
  ) => _locked(() async {
    if (!_available) return null;
    _queueCreate(entryId);
    _snapshot(entryId, snapshot);
    // Folds into this block's last queued save, unless a split of the
    // block comes after it or it is on its way right now.
    var i = _ops.lastIndexWhere((o) => o is SaveTextOp && o.blockId == blockId);
    if (i >= 0 &&
        (_ops[i].opId == _sending ||
            _ops.skip(i + 1).any((o) => o is SplitOp && o.blockId == blockId)))
      i = -1;
    final String opId;
    if (i >= 0) {
      final prev = _ops[i] as SaveTextOp;
      opId = prev.opId;
      _ops[i] = SaveTextOp(
        opId: opId,
        entryId: entryId,
        blockId: blockId,
        baseVersion: prev.baseVersion,
        ops: ops,
      );
    } else {
      opId = _uuid.v4();
      _ops.add(
        SaveTextOp(
          opId: opId,
          entryId: entryId,
          blockId: blockId,
          baseVersion: baseVersion,
          ops: ops,
        ),
      );
    }
    return await _persist() ? opId : null;
  });

  /// Queues, then tries to send at once. Landed: its version. Still queued
  /// (offline): [baseVersion], so the editor carries on. A clash the open
  /// editor resolves itself (the stored copy goes). Removed elsewhere: gone.
  /// Never throws.
  Future<NoteSaveResult> saveTextNow(
    String entryId,
    String blockId,
    int baseVersion,
    List<Map<String, dynamic>> ops, {
    JournalEntryDetail? snapshot,
  }) async {
    final opId = await _queueText(entryId, blockId, baseVersion, ops, snapshot);
    if (opId == null) throw StateError('journal outbox unavailable');
    await drain(quick: true);
    if (_ops.any((o) => o.opId == opId))
      return NoteSaved(version: baseVersion, plainText: deltaPlainText(ops));
    final r =
        _results.remove(opId) ??
        NoteSaved(version: baseVersion, plainText: deltaPlainText(ops));
    if (r is NoteConflict) {
      await _locked(() async {
        _conflicts.removeWhere((c) => c.id == opId);
        _dropSnapshotIfDone(entryId);
        await _persist();
      });
    }
    return r;
  }

  Future<bool> saveTitle(
    String entryId,
    int baseVersion,
    String? title, {
    bool ifUntitled = false,
    JournalEntryDetail? snapshot,
  }) => _locked(() async {
    if (!_available) return false;
    _queueCreate(entryId);
    _snapshot(entryId, snapshot);
    final i = _ops.lastIndexWhere(
      (o) => o is SaveTitleOp && o.entryId == entryId && o.opId != _sending,
    );
    if (i >= 0) {
      final prev = _ops[i] as SaveTitleOp;
      // A typed title is never replaced by a first-line one.
      if (ifUntitled && !prev.ifUntitled) return true;
      _ops[i] = SaveTitleOp(
        opId: prev.opId,
        entryId: entryId,
        baseVersion: prev.baseVersion,
        title: title,
        ifUntitled: ifUntitled && prev.ifUntitled,
      );
    } else {
      _ops.add(
        SaveTitleOp(
          opId: _uuid.v4(),
          entryId: entryId,
          baseVersion: baseVersion,
          title: title,
          ifUntitled: ifUntitled,
        ),
      );
    }
    return _persist();
  });

  /// Long text: [blockId] keeps chunks[0]; each next chunk goes on in a new
  /// block (tailIds), one split after another.
  Future<bool> split(
    String entryId,
    String blockId,
    int baseVersion,
    List<List<Map<String, dynamic>>> chunks,
    List<String> tailIds, {
    JournalEntryDetail? snapshot,
  }) async {
    assert(chunks.length == tailIds.length + 1);
    final ok = await _locked(() async {
      if (!_available) return false;
      _queueCreate(entryId);
      _snapshot(entryId, snapshot);
      var from = blockId;
      var base = baseVersion;
      for (var i = 0; i < tailIds.length; i++) {
        _ops.add(
          SplitOp(
            opId: _uuid.v4(),
            entryId: entryId,
            blockId: from,
            baseVersion: base,
            before: chunks[i],
            after: chunks[i + 1],
            afterId: tailIds[i],
          ),
        );
        from = tailIds[i];
        base = 1;
      }
      return _persist();
    });
    if (ok) unawaited(drain());
    return ok;
  }

  /// True once the entry exists on the server (a photo needs it there).
  Future<bool> ensureOnServer(String entryId) async {
    await _locked(() async {
      if (_newLocal.containsKey(entryId) && _available) {
        _queueCreate(entryId);
        await _persist();
      }
    });
    if (!_ops.any((o) => o is CreateEntryOp && o.entryId == entryId))
      return !_newLocal.containsKey(entryId);
    await drain(quick: true);
    return !_ops.any((o) => o is CreateEntryOp && o.entryId == entryId);
  }

  /// True while [blockId] has words or a split waiting.
  bool hasQueuedFor(String blockId) => _ops.any((o) => (o is SaveTextOp && o.blockId == blockId) || (o is SplitOp && o.blockId == blockId));

  // --------------------------------------------------------------- versions

  /// The version to send for [blockId]: the editor's, or the version this
  /// phone's own last save landed as, if later (the editor carried on from
  /// its own words).
  int baseFor(String blockId, int v) => max(v, _known[blockId] ?? 0);

  int titleBaseFor(String entryId, int v) => max(v, _knownTitle[entryId] ?? 0);

  void _remember(Map<String, int> m, String key, int v) {
    m.remove(key);
    m[key] = max(v, 0);
    while (m.length > _maxKnown) {
      m.remove(m.keys.first);
    }
  }

  // ----------------------------------------------------------------- replay

  void opened(String entryId) => _open.add(entryId);

  void closed(String entryId) {
    _open.remove(entryId);
    unawaited(drain());
  }

  /// One replay at a time; callers share it. [quick]: no retry timer.
  Future<void> drain({bool quick = false}) async {
    await start();
    if (_disposed || !_available) return;
    while (_draining != null) {
      await _draining;
    }
    _draining = _drain(quick);
    try {
      await _draining;
    } finally {
      _draining = null;
    }
  }

  JournalOp? _next(Set<String> skipped) {
    for (final o in _ops) {
      if (o is! ReflectOp && !_stuck.contains(o.entryId)) return o;
    }
    for (final o in _ops) {
      if (o is ReflectOp &&
          !_open.contains(o.entryId) &&
          !skipped.contains(o.opId))
        return o;
    }
    return null;
  }

  Future<void> _drain(bool quick) async {
    final skipped = <String>{};
    while (!_disposed) {
      final op = _next(skipped);
      if (op == null) break;
      _sending = op.opId;
      try {
        await _send(op);
        _failures = 0;
      } catch (e) {
        if (op is ReflectOp) {
          skipped.add(op.opId);
          if (!journalReflectRefused(e)) {
            // No signal / the service down: tried again later, no try used.
            if (journalSessionError(e)) await _refreshSession();
            if (!quick) _scheduleRetry();
            continue;
          }
          await _locked(() async {
            final i = _ops.indexWhere((o) => o.opId == op.opId);
            if (i < 0) return;
            if (op.attempts + 1 >= maxReflectAttempts) {
              _ops.removeAt(i);
            } else {
              _ops[i] = ReflectOp(
                opId: op.opId,
                entryId: op.entryId,
                attempts: op.attempts + 1,
              );
            }
            await _persist();
          });
          continue;
        }
        if (journalPermanentError(e)) {
          // A part (or entry) removed on another device: is the entry still
          // there? Unknown (no signal): tried again later.
          bool? entryAlive;
          if (e is JournalNotFound && (op is SaveTextOp || op is SplitOp)) {
            try {
              entryAlive = await _entryAlive(op.entryId);
            } catch (_) {
              if (!quick) _scheduleRetry();
              break;
            }
          }
          await _locked(() async {
            _permanent(op, e, entryAlive: entryAlive ?? false);
            await _persist();
          });
          continue;
        }
        if (journalSessionError(e)) await _refreshSession();
        debugPrint('[journal_sync] waiting to retry: ${e.runtimeType}');
        if (!quick) _scheduleRetry();
        break;
      } finally {
        _sending = null;
      }
    }
  }

  Future<void> _refreshSession() async {
    try {
      await onSessionExpired?.call().timeout(const Duration(seconds: 10));
    } catch (_) {} // the retry tries again
  }

  Future<bool> _entryAlive(String entryId) async {
    try {
      await _repo.getEntryDetail(entryId).timeout(sendTimeout);
      return true;
    } on JournalNotFound {
      return false;
    }
  }

  void _scheduleRetry() {
    _retry?.cancel();
    final capMs = min(60000, 1000 * (1 << min(_failures, 6)));
    _failures++;
    _retry = Timer(
      Duration(
        milliseconds: (capMs * (0.5 + _random.nextDouble() / 2)).round(),
      ),
      () => unawaited(drain()),
    );
  }

  Future<void> _send(JournalOp op) async {
    switch (op) {
      case CreateEntryOp():
        await _repo
            .createEntryV2(
              promptUsed: op.promptUsed,
              entryId: op.entryId,
              blockId: op.blockId,
              createdAt: op.createdAt,
            )
            .timeout(sendTimeout);
        await _locked(() async {
          _remember(_known, op.blockId, max(1, _known[op.blockId] ?? 0));
          _remove(op);
          await _persist();
        });
      case SaveTextOp():
        final r = await _repo
            .saveText(op.blockId, baseFor(op.blockId, op.baseVersion), op.ops)
            .timeout(sendTimeout);
        await _locked(() async {
          if (r.status == 'conflict') {
            _conflicts.add(
              JournalConflict(
                id: op.opId,
                entryId: op.entryId,
                blockId: op.blockId,
                mineOps: op.ops,
                theirsText: r.block.plainText ?? '',
                theirsVersion: r.block.version,
              ),
            );
            _results[op.opId] = NoteConflict(
              ops: r.block.delta,
              version: r.block.version,
              plainText: r.block.plainText ?? '',
            );
          } else {
            _remember(_known, op.blockId, r.block.version);
            _results[op.opId] = NoteSaved(
              version: r.block.version,
              plainText: r.block.plainText,
            );
            _queueReflect(op.entryId);
          }
          _remove(op);
          await _persist();
        });
      case SaveTitleOp():
        final r = await _repo
            .saveTitle(
              op.entryId,
              titleBaseFor(op.entryId, op.baseVersion),
              op.title,
              ifUntitled: op.ifUntitled,
            )
            .timeout(sendTimeout);
        await _locked(() async {
          if (r.status == 'conflict') {
            _conflicts.add(
              JournalConflict(
                id: op.opId,
                entryId: op.entryId,
                mineTitle: op.title,
                theirsText: r.entry.title ?? '',
                theirsVersion: r.entry.titleVersion,
              ),
            );
          } else {
            _remember(_knownTitle, op.entryId, r.entry.titleVersion);
            if (r.status == 'saved') _queueReflect(op.entryId);
          }
          _remove(op);
          await _persist();
        });
      case SplitOp():
        final r = await _repo
            .splitBlock(
              op.blockId,
              baseFor(op.blockId, op.baseVersion),
              before: op.before,
              after: op.after,
              afterId: op.afterId,
            )
            .timeout(sendTimeout);
        await _locked(() async {
          if (r.status == 'conflict') {
            // Their words stay; all of mine (this part and what went on
            // after it) is kept for the sheet.
            _conflicts.add(
              JournalConflict(
                id: op.opId,
                entryId: op.entryId,
                blockId: op.blockId,
                mineOps: [...op.before, ..._takeChain(op.afterId, op.after)],
                theirsText: r.block?.plainText ?? '',
                theirsVersion: r.block?.version ?? op.baseVersion,
              ),
            );
          } else {
            for (final b in r.detail?.blocks ?? const <JournalBlock>[]) {
              if (b.id == op.blockId || b.id == op.afterId)
                _remember(_known, b.id, b.version);
            }
            _queueReflect(op.entryId);
          }
          _remove(op);
          await _persist();
        });
      case ReflectOp():
        final a = await _repo.analyseEntry(op.entryId).timeout(sendTimeout);
        await _locked(() async {
          _remove(op);
          await _persist();
        });
        try {
          onAnalysis(op.entryId, a);
        } catch (_) {}
    }
  }

  /// The words queued for [tailId] and the parts split from it, taken out
  /// of the queue (their split never happened).
  List<Map<String, dynamic>> _takeChain(
    String tailId,
    List<Map<String, dynamic>> after,
  ) {
    final saved =
        _ops
            .whereType<SaveTextOp>()
            .where((o) => o.blockId == tailId)
            .lastOrNull;
    final text = saved?.ops ?? after;
    final next =
        _ops.whereType<SplitOp>().where((o) => o.blockId == tailId).firstOrNull;
    _ops.removeWhere(
      (o) =>
          (o is SaveTextOp && o.blockId == tailId) ||
          (o is SplitOp && o.blockId == tailId),
    );
    if (next == null) return text;
    return [...next.before, ..._takeChain(next.afterId, next.after)];
  }

  void _permanent(JournalOp op, Object e, {bool entryAlive = false}) {
    switch (op) {
      case CreateEntryOp():
        // Never dropped: the entry stays on this phone (final review C1).
        _stuck.add(op.entryId);
        return;
      case SaveTextOp() when e is JournalNotFound && entryAlive:
        // The part was removed on another device; the words are offered
        // back as a new part (final review I7). An open editor hears it.
        _results[op.opId] = const NoteGone();
        _conflicts.add(
          JournalConflict(
            id: op.opId,
            entryId: op.entryId,
            blockId: op.blockId,
            mineOps: op.ops,
            theirsText: '',
            theirsVersion: op.baseVersion,
            kept: true,
            gone: true,
          ),
        );
      case SplitOp() when e is JournalNotFound && entryAlive:
        _conflicts.add(
          JournalConflict(
            id: op.opId,
            entryId: op.entryId,
            blockId: op.blockId,
            mineOps: [...op.before, ..._takeChain(op.afterId, op.after)],
            theirsText: '',
            theirsVersion: op.baseVersion,
            kept: true,
            gone: true,
          ),
        );
      case SaveTextOp() when e is! JournalNotFound:
        _conflicts.add(
          JournalConflict(
            id: op.opId,
            entryId: op.entryId,
            blockId: op.blockId,
            mineOps: op.ops,
            theirsText: '',
            theirsVersion: op.baseVersion,
            kept: true,
          ),
        );
      case SplitOp() when e is! JournalNotFound:
        _conflicts.add(
          JournalConflict(
            id: op.opId,
            entryId: op.entryId,
            blockId: op.blockId,
            mineOps: [...op.before, ..._takeChain(op.afterId, op.after)],
            theirsText: '',
            theirsVersion: op.baseVersion,
            kept: true,
          ),
        );
      case SaveTextOp():
        _results[op.opId] = const NoteGone();
      default:
        break; // removed elsewhere (entry, part): nothing left to save into
    }
    _remove(op);
  }

  void _queueReflect(String entryId) {
    if (_ops.any((o) => o is ReflectOp && o.entryId == entryId)) return;
    _ops.add(ReflectOp(opId: _uuid.v4(), entryId: entryId));
  }

  void _remove(JournalOp op) {
    _ops.removeWhere((o) => o.opId == op.opId);
    _dropSnapshotIfDone(op.entryId);
  }

  void _dropSnapshotIfDone(String entryId) {
    if (_ops.any((o) => o.entryId == entryId && o is! ReflectOp) ||
        _conflicts.any((c) => c.entryId == entryId))
      return;
    _snapshots.remove(entryId);
  }

  // -------------------------------------------------------------- conflicts

  List<JournalConflict> conflictsFor(String entryId) => [
    for (final c in _conflicts)
      if (c.entryId == entryId) c,
  ];

  Future<void> removeConflict(String id) => _locked(() async {
    final c = _conflicts.where((x) => x.id == id).firstOrNull;
    _conflicts.removeWhere((x) => x.id == id);
    if (c != null) _dropSnapshotIfDone(c.entryId);
    await _persist();
  });

  // ---------------------------------------------------------------- reading

  /// [server] with this phone's queued writing on top (server versions kept).
  JournalEntryDetail overlay(JournalEntryDetail server) {
    final id = server.entry.id;
    final blocks = List.of(server.blocks);
    var entry = server.entry;
    for (final op in _ops.where((o) => o.entryId == id)) {
      switch (op) {
        case SaveTextOp():
          final i = blocks.indexWhere((b) => b.id == op.blockId);
          if (i >= 0) blocks[i] = _withText(blocks[i], op.ops);
        case SplitOp():
          final i = blocks.indexWhere((b) => b.id == op.blockId);
          if (i < 0) break;
          blocks[i] = _withText(blocks[i], op.before);
          if (!blocks.any((b) => b.id == op.afterId)) {
            blocks.insert(
              i + 1,
              JournalBlock(
                id: op.afterId,
                entryId: id,
                position: i + 1,
                kind: 'text',
                payload: {'delta': op.after},
                plainText: deltaPlainText(op.after),
                version: 1,
              ),
            );
          }
        case SaveTitleOp():
          if (!op.ifUntitled || (entry.title ?? '').trim().isEmpty) {
            final t = (op.title ?? '').trim();
            entry = entry.copyWith(
              title: t.isEmpty ? null : t,
              clearTitle: t.isEmpty,
            );
          }
        default:
          break;
      }
    }
    return JournalEntryDetail(
      entry: entry,
      blocks: [
        for (var i = 0; i < blocks.length; i++) blocks[i].withPosition(i),
      ],
      analysis: server.analysis,
    );
  }

  static JournalBlock _withText(
    JournalBlock b,
    List<Map<String, dynamic>> ops,
  ) => JournalBlock(
    id: b.id,
    entryId: b.entryId,
    position: b.position,
    kind: b.kind,
    payload: {'delta': ops},
    plainText: deltaPlainText(ops),
    version: b.version,
  );

  /// What this phone holds for [entryId] (new, or kept with queued writing).
  JournalEntryDetail? localDetail(String entryId) {
    final fresh = _newLocal[entryId];
    if (fresh != null) return fresh;
    final snap = _snapshots[entryId];
    if (snap == null) return null;
    try {
      return overlay(JournalEntryDetail.fromJson(snap));
    } catch (_) {
      return null;
    }
  }

  /// Entries created on this phone that the server doesn't have yet.
  List<JournalEntrySummary> localSummaries() => [
    for (final op in _ops.whereType<CreateEntryOp>())
      if (localDetail(op.entryId) case final d?)
        JournalEntrySummary(
          id: d.entry.id,
          title: d.entry.title,
          snippet: journalSnippet(
            d.blocks
                .where((b) => b.isText)
                .map((b) => b.plainText ?? '')
                .join(' '),
          ),
          hasPhoto: false,
          pinned: false,
          createdAt: op.createdAt,
          updatedAt: op.createdAt,
        ),
  ];

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    super.dispose();
  }
}

/// True when the phone says it is online (connectivity_plus); errors (no
/// plugin) are swallowed.
final journalConnectivityProvider = Provider<Stream<bool>>(
  (ref) => Connectivity().onConnectivityChanged
      .map((r) => r != ConnectivityResult.none)
      .handleError((Object _) {}),
);

/// The signed-in account's journal outbox (null signed out). It drains what
/// is queued whatever the flag, at start (journalOutboxStarterProvider, from
/// the app root: final review I2), when the phone comes back online and when
/// the app resumes. With nothing queued each of those is a no-op.
final journalSyncProvider = ChangeNotifierProvider<JournalSync?>((ref) {
  final user = ref.watch(journalAccountProvider);
  if (user == null) return null;
  var alive = true;
  final sync = JournalSync(
    store: ref.watch(journalOutboxStoreProvider),
    repo: ref.watch(reflectionJournalRepositoryProvider),
    userId: user,
    onSessionExpired: () async {
      await Supabase.instance.client.auth.refreshSession();
    },
    onAnalysis: (id, answer) {
      if (!alive) return;
      final offers = ref.read(journalSupportOffersProvider.notifier);
      journalAnalysisListenerOf(ref.read)(id, offers.nextTicket(id), answer);
    },
  );
  StreamSubscription<bool>? online;
  AppLifecycleListener? life;
  online = ref.read(journalConnectivityProvider).listen((up) {
    if (up) unawaited(sync.drain());
  }, onError: (Object _) {});
  try {
    life = AppLifecycleListener(onResume: () => unawaited(sync.drain()));
  } catch (_) {}
  ref.onDispose(() {
    alive = false;
    online?.cancel();
    life?.dispose();
  });
  unawaited(sync.start());
  return sync;
});

/// Entries with writing not yet on the server.
final journalPendingEntriesProvider = Provider<Set<String>>(
  (ref) => ref.watch(
    journalSyncProvider.select((s) => s?.pendingEntries ?? const <String>{}),
  ),
);

/// Read once from the app root (app.dart): the signed-in account's outbox
/// starts with the app, so writing queued in an earlier run reaches the
/// server, and gets its reflection (the crisis check), without the journal
/// being opened (final review I2). A new account gets its own.
final journalOutboxStarterProvider = Provider<void>((ref) {
  ref.watch(journalSyncProvider);
  // The encrypted list cache's key, ready before the Conversations row
  // first paints (final review I9).
  try {
    unawaited(ref.read(reflectionJournalCacheProvider).ready());
  } catch (_) {} // no preferences yet (early start, tests)
});
