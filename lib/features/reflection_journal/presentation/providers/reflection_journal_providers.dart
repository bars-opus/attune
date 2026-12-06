import 'dart:async';

import 'package:attune/core/flags/journal_offline_search_flag.dart';
import 'package:attune/features/auth/providers/auth_provider.dart' show currentUserProvider;
import 'package:attune/features/healing/presentation/providers/healing_providers.dart'
    show supabaseClientProvider;
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/reflection_journal/data/cache/reflection_journal_cache.dart';
import 'package:attune/features/reflection_journal/data/journal_media.dart';
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/data/repositories/reflection_journal_repository.dart';
import 'package:attune/features/planning/domain/delta_sanitizer.dart' show deltaPlainText;
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final reflectionJournalRepositoryProvider =
    Provider<ReflectionJournalRepository>((ref) {
      return ReflectionJournalRepository(ref.read(supabaseClientProvider));
    });

final journalEntriesProvider =
    AsyncNotifierProvider<JournalEntriesNotifier, List<JournalEntry>>(
      JournalEntriesNotifier.new,
    );

/// [value]'s entries when they are the signed-in [account]'s, else null
/// (unknown). Riverpod carries the last value through a reload and keeps it
/// after a failed read, so after an account change the previous account's
/// list is still there until the new account's read lands; each entry
/// carries its owner (`user_id`), so a list holding anyone else's entry is
/// never shown (D8 shared phones, batch-8 re-review N-1). Signed out
/// (null), no journal surface is on screen; the list is passed through.
List<JournalEntry>? ownJournalEntries(
  AsyncValue<List<JournalEntry>> value,
  String? account,
) {
  final entries = value.valueOrNull;
  if (entries == null || account == null) return entries;
  return entries.every((e) => e.userId == account) ? entries : null;
}

/// What the Conversations row and J1 read: [journalEntriesProvider], the
/// signed-in account's only (see [ownJournalEntries]).
final journalOwnEntriesProvider = Provider<List<JournalEntry>?>(
  (ref) => ownJournalEntries(
    ref.watch(journalEntriesProvider),
    ref.watch(journalAccountProvider),
  ),
);

/// Cache-then-refresh: paints the last-known entries immediately on a cold
/// start so ConversationsScreen's reflection row isn't showing its empty
/// prompt while the fetch runs, then swaps in fresh data when it lands.
/// Mirrors forums' _CachedTopicsNotifier (forum_providers.dart).
///
/// _servedCache is static so it survives this notifier being recreated by
/// invalidate() — after creating/editing/deleting an entry, serving cache
/// first would briefly re-show the pre-change list, which is exactly what
/// those callers just changed.
class JournalEntriesNotifier extends AsyncNotifier<List<JournalEntry>> {
  static bool _servedCache = false;

  @override
  Future<List<JournalEntry>> build() async {
    // Spec 1 W9c (D8, batch-8 fix round 1): the signed-in account's, read
    // again when it changes, so the Conversations row never shows the last
    // account's entry title.
    final userId = ref.watch(journalAccountProvider);
    final cache = ref.read(reflectionJournalCacheProvider);

    if (!_servedCache && userId != null) {
      _servedCache = true;
      // The cache is encrypted (final review I9). Its key is loaded at app
      // start (journalOutboxStarterProvider); until then there is no cache
      // to paint, and the fresh read is never held for the keystore.
      final cached = cache.readEntries(userId);
      if (cached.isNotEmpty) {
        _refreshInBackground(cache, userId);
        return cached;
      }
    }

    final entries = await _fetch();
    if (userId != null) {
      unawaited(cache.writeEntries(userId, entries));
    }
    return entries;
  }

  Future<List<JournalEntry>> _fetch() {
    return ref.read(reflectionJournalRepositoryProvider).getEntries();
  }

  /// Fetches behind an already-painted cached list. Never surfaces an
  /// AsyncLoading (that would flash the cache away) and swallows failure —
  /// the user keeps reading the cached list until a later refresh succeeds.
  Future<void> _refreshInBackground(
    ReflectionJournalCache cache,
    String userId,
  ) async {
    try {
      final entries = await _fetch();
      // Another account by now (D8): its own build has the list.
      if (ref.read(journalAccountProvider) != userId) return;
      state = AsyncData(entries);
      unawaited(cache.writeEntries(userId, entries));
    } catch (error) {
      debugPrint(
        '[reflection_journal] background refresh failed: ${error.runtimeType}',
      );
    }
  }
}

/// The signed-in account's id (null signed out). The journal's lists and
/// its in-memory support state are this account's only: they start again
/// when it changes (Spec 1 W9c, D8 shared phones; batch-8 review I-1).
final journalAccountProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider.select((u) => u?.id)),
);

/// Bumped when an analysis answer changes what Patterns may show (Spec 1
/// W9c, batch-8 review I-2): a support_offered answer must replace a summary
/// read earlier in the run.
class JournalPatternsEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final journalPatternsEpochProvider =
    NotifierProvider<JournalPatternsEpoch, int>(JournalPatternsEpoch.new);

final journalPatternsProvider =
    FutureProvider<({String status, String? summary, int entryCount})>((
      ref,
    ) async {
      ref.watch(journalAccountProvider);
      ref.watch(journalPatternsEpochProvider);
      return ref.read(reflectionJournalRepositoryProvider).getPatterns();
    });

/// The journal's in-memory support state (the offers, the hidden
/// reflections, Patterns' "Not now"), emptied on sign-out and on quick exit
/// through the device-wipe registry (lib/app/device_wipes.dart): on iOS
/// quick exit leaves the process on the neutral screen, so memory survives
/// it (batch-8 review I-1, M-1).
abstract final class JournalSupportMemory {
  static final _clears = <Object, void Function()>{};

  /// [owner]'s [clear], until [ref] is disposed or rebuilt.
  static void track(Object owner, Ref ref, void Function() clear) {
    _clears[owner] = clear;
    ref.onDispose(() => _clears.remove(owner));
  }

  static Future<void> clear() async {
    for (final clear in List.of(_clears.values)) {
      try {
        clear();
      } catch (_) {
        // A notifier being torn down has nothing left to clear.
      }
    }
  }
}

final journalMediaGatewayProvider = Provider<JournalMediaGateway>(
  (ref) => SupabaseJournalMediaGateway(ref.read(supabaseClientProvider)),
);

/// A stored photo's short-lived link (10 minutes), fetched while the photo
/// is on screen; the image itself is cached by its path.
final journalPhotoUrlProvider = FutureProvider.autoDispose.family<String, String>(
  (ref, path) => ref.watch(journalMediaGatewayProvider).signedUrl(path),
);

class JournalListState {
  const JournalListState({required this.pinned, required this.entries, required this.hasMore, this.offline = false});
  final List<JournalEntrySummary> pinned;
  final List<JournalEntrySummary> entries;
  final bool hasMore;

  /// The server couldn't be read: only entries written on this phone show.
  final bool offline;

  JournalListState copyWith({List<JournalEntrySummary>? pinned, List<JournalEntrySummary>? entries, bool? hasMore, bool? offline}) =>
      JournalListState(
        pinned: pinned ?? this.pinned,
        entries: entries ?? this.entries,
        hasMore: hasMore ?? this.hasMore,
        offline: offline ?? this.offline,
      );
}

/// The Entries tab: pinned first, then pages by the day written. Opening
/// it sweeps deletions left past their Undo window (the app closed mid-Undo).
class JournalListNotifier extends AsyncNotifier<JournalListState> {
  final Set<String> _discarded = {};
  bool _swept = false;
  static const _unset = Object();
  Object? _account = _unset;

  ReflectionJournalRepository get _repo => ref.read(reflectionJournalRepositoryProvider);

  @override
  Future<JournalListState> build() async {
    // Spec 1 W9c (D8, batch-8 review I-1): another account on this phone
    // starts from its own list, never the last account's.
    final account = ref.watch(journalAccountProvider);
    if (account != _account) {
      _account = account;
      _discarded.clear();
      _swept = false;
    }
    if (!_swept) {
      _swept = true;
      unawaited(_repo.purgeMyDeleted().then((_) {}, onError: (Object _) {}));
    }
    // journal_offline_search: once writing reaches the server, the list
    // reads it again (the row loses "Not saved yet"); new local entries show.
    ref.listen<Set<String>>(journalPendingEntriesProvider, (prev, next) {
      if (prev != null && prev.any((id) => !next.contains(id))) {
        unawaited(refresh());
      } else if (next.length > (prev?.length ?? 0)) {
        final s = state.valueOrNull;
        if (s != null) state = AsyncData(_withLocal(s, offline: s.offline));
      }
    });
    try {
      final page = await _repo.listEntries();
      return _withLocal(JournalListState(pinned: _keep(page.pinned), entries: _keep(page.entries), hasMore: page.hasMore));
    } catch (_) {
      final local = _withLocal(const JournalListState(pinned: [], entries: [], hasMore: false), offline: true);
      if (local.entries.isEmpty) rethrow;
      return local;
    }
  }

  List<JournalEntrySummary> _keep(List<JournalEntrySummary> rows) =>
      [for (final r in rows) if (!_discarded.contains(r.id)) r];

  /// The outbox in use (flag on, signed in, key available), else null.
  JournalSync? get _sync {
    if (!ref.read(journalOfflineSearchOnProvider)) return null;
    final sync = ref.read(journalSyncProvider);
    return sync != null && sync.available ? sync : null;
  }

  /// [s] with the entries written on this phone that the server doesn't
  /// have yet, newest first.
  JournalListState _withLocal(JournalListState s, {bool offline = false}) {
    final local = _sync?.localSummaries() ?? const <JournalEntrySummary>[];
    final shown = {for (final r in [...s.pinned, ...s.entries]) r.id};
    final add = [for (final r in local) if (!shown.contains(r.id) && !_discarded.contains(r.id)) r];
    if (add.isEmpty) return offline == s.offline ? s : s.copyWith(offline: offline);
    return s.copyWith(
      entries: [...add, ...s.entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      offline: offline,
    );
  }

  Future<void> refresh() async {
    // The Conversations "latest reflection" line reads the other list.
    ref.invalidate(journalEntriesProvider);
    try {
      final account = ref.read(journalAccountProvider);
      final page = await _repo.listEntries();
      // Another account by now (D8, batch-8 N-2): its own build has the list.
      if (ref.read(journalAccountProvider) != account) return;
      state = AsyncData(_withLocal(JournalListState(pinned: _keep(page.pinned), entries: _keep(page.entries), hasMore: page.hasMore)));
    } catch (_) {
      // Keep what's on screen (the next visit retries), with what was
      // written on this phone meanwhile.
      try {
        final s = state.valueOrNull;
        if (s != null && _sync != null) state = AsyncData(_withLocal(s, offline: true));
      } catch (_) {} // the list has gone (signed out, closed)
    }
  }

  bool _loadingMore = false;

  /// The next page, once at a time (scrolling asks repeatedly).
  Future<void> loadMore() async {
    // Never while the list is (re)loading: what it holds then may be the
    // last account's (D8, batch-8 N-2).
    if (state.isLoading) return;
    final s = state.valueOrNull;
    if (_loadingMore || s == null || !s.hasMore || s.entries.isEmpty) return;
    _loadingMore = true;
    try {
      final account = ref.read(journalAccountProvider);
      final page = await _repo.listEntries(before: s.entries.last.createdAt);
      if (ref.read(journalAccountProvider) != account) return;
      final now = state.valueOrNull ?? s;
      state = AsyncData(now.copyWith(entries: [...now.entries, ..._keep(page.entries)], hasMore: page.hasMore));
    } catch (_) {
      // the next scroll retries
    } finally {
      _loadingMore = false;
    }
  }

  /// A new entry left empty: gone from the list now, whatever a refresh says.
  void forget(String entryId) {
    _discarded.add(entryId);
    ref.invalidate(journalEntriesProvider);
    final s = state.valueOrNull;
    if (s == null) return;
    state = AsyncData(s.copyWith(
      pinned: [for (final r in s.pinned) if (r.id != entryId) r],
      entries: [for (final r in s.entries) if (r.id != entryId) r],
    ));
  }

  Future<void> togglePin(JournalEntrySummary e) async {
    final before = state.valueOrNull;
    if (before == null) return;
    final moved = e.withPinned(!e.pinned);
    // Unpinned, it goes back among the loaded entries only if it falls
    // within them; older than the last one loaded (more pages to come), its
    // own page brings it, and paging carries on from where it was (M-5).
    final beyond = e.pinned && before.hasMore && before.entries.isNotEmpty && e.createdAt.isBefore(before.entries.last.createdAt);
    state = AsyncData(before.copyWith(
      pinned: e.pinned ? [for (final r in before.pinned) if (r.id != e.id) r] : [moved, ...before.pinned],
      entries: e.pinned
          ? (beyond ? before.entries : ([...before.entries, moved]..sort((a, b) => b.createdAt.compareTo(a.createdAt))))
          : [for (final r in before.entries) if (r.id != e.id) r],
    ));
    try {
      await _repo.setPinned(e.id, !e.pinned);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }

  /// Hidden now (soft delete) so Undo can bring it back.
  Future<void> delete(JournalEntrySummary e) async {
    final before = state.valueOrNull;
    if (before == null) return;
    state = AsyncData(before.copyWith(
      pinned: [for (final r in before.pinned) if (r.id != e.id) r],
      entries: [for (final r in before.entries) if (r.id != e.id) r],
    ));
    try {
      await _repo.deleteEntry(e.id);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> restore(String entryId) async {
    await _repo.restoreEntry(entryId);
    _discarded.remove(entryId);
    await refresh();
  }

  /// After the Undo window: for good (best effort; the sweep retries).
  Future<void> purge(String entryId) async {
    try {
      await _repo.purgeEntry(entryId);
    } catch (_) {}
    ref.invalidate(journalEntriesProvider);
  }
}

final journalListProvider = AsyncNotifierProvider<JournalListNotifier, JournalListState>(JournalListNotifier.new);

/// One entry, as a note: its title and blocks.
class JournalEntryController extends AutoDisposeFamilyAsyncNotifier<JournalEntryDetail, String> {
  ReflectionJournalRepository get _repo => ref.read(reflectionJournalRepositoryProvider);
  JournalEntryDetail get _current => state.requireValue;

  @override
  Future<JournalEntryDetail> build(String entryId) async {
    // Spec 1 W9c: an answer that lands while the entry is open hides its
    // reflection at once.
    ref.listen(journalHiddenReflectionsProvider, (_, hidden) {
      final d = state.valueOrNull;
      if (d != null && hidden.contains(entryId)) _put(_visible(d));
    });
    final sync = ref.read(journalOfflineSearchOnProvider) ? ref.read(journalSyncProvider) : null;
    if (sync == null) return _visible(await _repo.getEntryDetail(entryId));
    await sync.start();
    // A new entry not yet on the server: nothing to read there.
    final fresh = sync.localNew(entryId);
    if (fresh != null) return fresh;
    try {
      // What is queued goes first (briefly: no signal must not hold the
      // page), then the server's copy with anything still queued on top.
      // Only when this entry has something waiting (final review I6): never
      // behind another entry's reflection call.
      if (sync.hasPending(entryId)) {
        await sync.drain(quick: true).timeout(const Duration(seconds: 3), onTimeout: () {});
      }
      return _visible(sync.overlay(await _repo.getEntryDetail(entryId)));
    } catch (e) {
      final local = sync.localDetail(entryId);
      if (local == null || (e is JournalNotFound && !sync.hasPending(entryId))) rethrow;
      return _visible(local);
    }
  }

  /// [d] without its reflection when the crisis check answered
  /// support_offered for this entry (Spec 1 W9c).
  JournalEntryDetail _visible(JournalEntryDetail d) =>
      d.analysis != null && ref.read(journalHiddenReflectionsProvider).contains(arg)
          ? JournalEntryDetail(entry: d.entry, blocks: d.blocks)
          : d;

  void _put(JournalEntryDetail d) {
    if (state.hasValue) state = AsyncData(d);
  }

  Future<void> _reload() async => _put(_visible(await _repo.getEntryDetail(arg)));

  Future<NoteSaveResult> saveText(String blockId, int version, List<Map<String, dynamic>> ops) async {
    try {
      final r = await _repo.saveText(blockId, version, ops);
      if (r.status == 'conflict') {
        return NoteConflict(ops: r.block.delta, version: r.block.version, plainText: r.block.plainText ?? '');
      }
      if (state.hasValue) {
        _put(_current.copyWith(blocks: [for (final b in _current.blocks) b.id == blockId ? r.block : b]));
      }
      return NoteSaved(version: r.block.version, plainText: r.block.plainText);
    } on JournalNotFound {
      return const NoteGone();
    }
  }

  Future<void> rename(String? title) async {
    final e = await _repo.rename(arg, title);
    _put(_current.copyWith(entry: e));
  }

  /// The entry as shown now (null while loading, or once closed).
  JournalEntryDetail? get currentOrNull {
    try {
      return state.valueOrNull;
    } catch (_) {
      return null; // disposed (the entry closed)
    }
  }

  /// Words kept on this phone (queued): shown as typed; [version] once the
  /// server has them.
  void putText(String blockId, List<Map<String, dynamic>> ops, {int? version}) {
    final d = currentOrNull;
    if (d == null) return;
    _put(d.copyWith(blocks: [
      for (final b in d.blocks)
        b.id == blockId
            ? JournalBlock(id: b.id, entryId: b.entryId, position: b.position, kind: b.kind, payload: {'delta': ops},
                plainText: deltaPlainText(ops), version: version ?? b.version)
            : b,
    ]));
  }

  /// Long text cut by the saver: [blockId] keeps chunks[0], each tail block
  /// (made on this phone) the next chunk.
  void applySplit(String blockId, List<List<Map<String, dynamic>>> chunks, List<String> tailIds) {
    final d = currentOrNull;
    if (d == null) return;
    final blocks = <JournalBlock>[];
    for (final b in d.blocks) {
      if (b.id != blockId) {
        blocks.add(b);
        continue;
      }
      blocks.add(JournalBlock(id: b.id, entryId: b.entryId, position: 0, kind: b.kind, payload: {'delta': chunks.first},
          plainText: deltaPlainText(chunks.first), version: b.version));
      for (var i = 0; i < tailIds.length; i++) {
        blocks.add(JournalBlock(id: tailIds[i], entryId: arg, position: 0, kind: 'text', payload: {'delta': chunks[i + 1]},
            plainText: deltaPlainText(chunks[i + 1]), version: 1));
      }
    }
    _put(d.copyWith(blocks: [for (var i = 0; i < blocks.length; i++) blocks[i].withPosition(i)]));
  }

  /// The title as typed (queued).
  void putTitle(String? title) {
    final d = currentOrNull;
    if (d == null) return;
    final t = (title ?? '').trim();
    _put(d.copyWith(entry: d.entry.copyWith(title: t.isEmpty ? null : t, clearTitle: t.isEmpty)));
  }

  Future<void> setPinned(bool pinned) async {
    await _repo.setPinned(arg, pinned);
    await _reload();
  }

  static const _emptyText = {
    'delta': [
      {'insert': '\n'},
    ],
  };

  Future<JournalBlock> addBlock(String kind, {Map<String, dynamic>? payload, String? afterId}) async {
    await _onServer();
    final b = await _repo.insertBlock(arg, afterId: afterId, kind: kind, payload: payload ?? _emptyText);
    await _reload();
    return b;
  }

  /// The entry must be on the server for a step that needs it there (a new
  /// entry written offline is created first); offline: [JournalOffline].
  Future<void> _onServer() async {
    final sync = ref.read(journalSyncProvider);
    if (sync != null && !await sync.ensureOnServer(arg)) throw const JournalOffline();
  }

  /// Mid-paragraph, as a word processor does: the text keeps what came
  /// before the cursor, the new block goes next, the rest follows it — in
  /// one call (audit I-3: nothing is ever half done).
  Future<JournalBlock> insertAtCursor(
    String kind, {
    required String textBlockId,
    required int version,
    required List<Map<String, dynamic>> before,
    required List<Map<String, dynamic>> after,
    Map<String, dynamic>? payload,
  }) async {
    final sync = ref.read(journalSyncProvider);
    var base = version;
    if (sync != null) {
      await _onServer();
      await sync.drain(quick: true);
      if (sync.hasQueuedFor(textBlockId)) throw const JournalOffline();
      base = sync.baseFor(textBlockId, version);
    }
    final midId = const Uuid().v4();
    final r = await _repo.splitBlock(textBlockId, base,
        before: before, after: after, afterId: const Uuid().v4(), midKind: kind, midPayload: payload ?? _emptyText, midId: midId);
    final detail = r.detail;
    if (r.status != 'saved' || detail == null) throw const JournalNotFound();
    _put(_visible(sync?.overlay(detail) ?? detail));
    return detail.blocks.firstWhere((b) => b.id == midId);
  }

  Future<void> deleteBlock(String blockId) async {
    await _repo.deleteBlock(blockId);
    await _reload();
  }

  Future<void> moveBlock(String blockId, int to) async {
    final blocks = List.of(_current.blocks);
    final i = blocks.indexWhere((b) => b.id == blockId);
    if (i >= 0) {
      final b = blocks.removeAt(i);
      blocks.insert(to.clamp(0, blocks.length), b);
      _put(_current.copyWith(blocks: blocks));
    }
    try {
      await _repo.moveBlock(blockId, to);
    } finally {
      await _reload();
    }
  }

  /// Where a new photo goes: inside the owner's own entry folder.
  String newPhotoPath() => '${_current.entry.userId}/$arg/${const Uuid().v4()}.jpg';

  Future<JournalBlock> addPhoto(Uint8List jpeg, {String? afterId}) async {
    final path = newPhotoPath();
    await ref.read(journalMediaGatewayProvider).uploadJpeg(path, jpeg); // nothing saved if this fails
    return addBlock('photo', payload: {'path': path}, afterId: afterId);
  }
}

/// Spec 1 W9c (batch-7 ruling R-1): entries whose analysis answered
/// support_offered, this run and this account only (never stored). Their reflection is never
/// shown: [JournalEntryController] drops it from its state, whenever it is
/// read and the moment an entry is added here. An entry leaves only when a
/// later answer is a fresh reflection (journalAnalysisListener).
class JournalHiddenReflections extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(journalAccountProvider);
    JournalSupportMemory.track(this, ref, () => state = const {});
    return const {};
  }

  void hide(String entryId) => state = {...state, entryId};

  void reveal(String entryId) => state = {...state}..remove(entryId);
}

final journalHiddenReflectionsProvider =
    NotifierProvider<JournalHiddenReflections, Set<String>>(
      JournalHiddenReflections.new,
    );

final journalEntryDetailProvider =
    AsyncNotifierProvider.autoDispose.family<JournalEntryController, JournalEntryDetail, String>(
      JournalEntryController.new,
    );

/// Photos that couldn't go up yet, per entry (audit M-4, final review):
/// held until Retry lands them or the writer discards them, leaving the
/// entry included. In memory only (never on disk), this account's only;
/// emptied at sign-out and quick exit with the journal's support memory.
class JournalHeldPhotos extends Notifier<Map<String, List<Uint8List>>> {
  @override
  Map<String, List<Uint8List>> build() {
    ref.watch(journalAccountProvider);
    JournalSupportMemory.track(this, ref, () => state = const {});
    return const {};
  }

  void hold(String entryId, Uint8List jpeg) => state = {
    ...state,
    entryId: [...?state[entryId], jpeg],
  };

  void release(String entryId, Uint8List jpeg) {
    final left = [for (final p in state[entryId] ?? const <Uint8List>[]) if (!identical(p, jpeg)) p];
    state = {...state}..[entryId] = left;
    if (left.isEmpty) state = {...state}..remove(entryId);
  }
}

final journalHeldPhotosProvider = NotifierProvider<JournalHeldPhotos, Map<String, List<Uint8List>>>(JournalHeldPhotos.new);
