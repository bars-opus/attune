import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/utils/timezone_utils.dart';
import 'package:uuid/uuid.dart';

import '../data/planning_error.dart';
import '../data/planning_media.dart';
import '../data/planning_models.dart';
import '../data/planning_repository.dart';
import '../domain/bill_spend.dart';
import '../domain/goal_history.dart';
import '../domain/planning_groceries.dart';
import '../domain/planning_item_details.dart';
import '../domain/planning_outbox.dart';
import 'planning_workspace_flag.dart';
import 'widgets/planning_item_details_sheet.dart' show PlanningItemEdit, planningEditOwner;

const _uuid = Uuid();

/// Feature-local copy of the active relationship id, following the same
/// per-feature convention `reminders_providers.dart`/`story_providers.dart`
/// already use rather than importing across feature boundaries.
final currentRelationshipIdProvider = FutureProvider<String?>((ref) async {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return null;

  final response = await supabase
      .from('relationships')
      .select('id')
      .or('user_a.eq.$userId,user_b.eq.$userId')
      .eq('status', 'active')
      .maybeSingle();
  return response?['id'] as String?;
});


// --- Realtime signal ---

final _signalControllers = <String, StreamController<void>>{};
final _signalChannels = <String, RealtimeChannel>{};

/// Emits once per meaningful Planning change for [relationshipId], and
/// once more on every successful (re)subscribe (including the first) —
/// closing the gap a websocket drop-and-reconnect would otherwise leave,
/// the same reasoning `story_read_repository.dart`'s own
/// `watchChangeSignal` gives. The payload (version/updated_at) is
/// intentionally dropped; only "something changed, refetch" survives —
/// Realtime is a refetch signal here, never a second source of truth
/// (spec §6.4).
final planningChangeSignalProvider = StreamProvider.autoDispose
    .family<void, String>((ref, relationshipId) {
      final supabase = Supabase.instance.client;
      ref.onDispose(() {
        final channel = _signalChannels.remove(relationshipId);
        if (channel != null) unawaited(supabase.removeChannel(channel));
        _signalControllers.remove(relationshipId)?.close();
      });

      final controller = StreamController<void>.broadcast();
      _signalControllers[relationshipId] = controller;

      final channel = supabase
          .channel('planning-signals:$relationshipId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'planning_change_signals',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'relationship_id',
              value: relationshipId,
            ),
            callback: (_) {
              if (!controller.isClosed) controller.add(null);
            },
          )
          .subscribe((status, error) {
            if (status == RealtimeSubscribeStatus.subscribed) {
              if (!controller.isClosed) controller.add(null);
            }
          });
      _signalChannels[relationshipId] = channel;

      // While backgrounded the socket is torn down entirely, so a
      // resume always re-reads canonical state through the same
      // refetch pipe rather than relying on the (also correct, but
      // insufficient alone) resubscribe emission above.
      final lifecycleListener = AppLifecycleListener(
        onResume: () {
          if (!controller.isClosed) controller.add(null);
        },
      );
      ref.onDispose(lifecycleListener.dispose);

      return controller.stream;
    });


final planningRepositoryProvider = Provider<PlanningRepository>(
  (ref) => PlanningRepository(SupabasePlanningRpcGateway(Supabase.instance.client)),
);

final planningMediaGatewayProvider = Provider<PlanningMediaGateway>(
  (ref) => SupabasePlanningMediaGateway(Supabase.instance.client),
);

/// How long a signed photo URL is reused: re-signed two minutes before its
/// 10-minute life ends, so an image never loads from an expired link.
const planningSignedUrlReuse = Duration(minutes: 8);

/// A signed URL per stored path, reused for most of its life so scrolling a
/// plan does not re-sign every photo.
final planningSignedUrlProvider = FutureProvider.autoDispose.family<String, String>((ref, path) async {
  final url = await ref.watch(planningMediaGatewayProvider).signedUrl(path);
  final link = ref.keepAlive();
  final timer = Timer(planningSignedUrlReuse, link.close);
  ref.onDispose(timer.cancel);
  return url;
});

/// The device's IANA zone, reported when Planning opens so countdown pushes
/// arrive at 08:00 local (spec §8.2).
final planningDeviceTimezoneProvider = FutureProvider<String?>((ref) => TimezoneUtils.getDeviceTimezone());

/// Minutes ahead of UTC for a zone, refreshed hourly (DST changes).
/// Bills v2's Spent tab: one period of a block's bill spend. [stamp]
/// changes whenever the block's lines do (a payment, a top-up), so the
/// figures follow without a manual refresh.
final planningBillSpendProvider = FutureProvider.autoDispose
    .family<PlanningBillSpend, ({String blockId, DateTime from, DateTime to, int stamp})>(
  (ref, k) => ref.read(planningRepositoryProvider).billSpend(k.blockId, from: k.from, to: k.to),
);

final planningTimezoneOffsetProvider = FutureProvider.autoDispose.family<int?, String>((ref, tz) async {
  final offset = await ref.watch(planningRepositoryProvider).timezoneOffsetMinutes(tz);
  final link = ref.keepAlive();
  final timer = Timer(const Duration(hours: 1), link.close);
  ref.onDispose(timer.cancel);
  return offset;
});

/// The couple's gallery ideas (per relationship: ideas they have are hidden,
/// fitting ones are suggested first).
final planningGalleryProvider = FutureProvider.autoDispose.family<List<PlanningGalleryTemplate>, String>(
    (ref, relationshipId) => ref.watch(planningRepositoryProvider).listGallery(relationshipId));

final planningCurrentUserIdProvider =
    Provider<String?>((ref) => Supabase.instance.client.auth.currentUser?.id);

final planningOutboxStoreProvider = Provider<OutboxStore>((ref) => SharedPreferencesOutboxStore());

/// Clashes waiting for a choice, kept across restarts (review I4).
final planningConflictStoreProvider =
    Provider<OutboxStore>((ref) => SharedPreferencesOutboxStore(key: 'planning_v2_conflicts_v1'));

final planningOutboxSleepProvider =
    Provider<Future<void> Function(Duration)>((ref) => Future<void>.delayed);

/// One outbox for the app session (not autoDispose): queued ticks must
/// outlive the screen that made them.
final planningOutboxProvider = Provider<PlanningOutbox>((ref) {
  final repo = ref.watch(planningRepositoryProvider);
  // Versions this device's own replayed ticks and edits produced: an edit
  // queued behind its own tick of the same item is not a clash.
  final own = <String, int>{};
  Future<void> edit(EditItemOp op, int version) async {
    final saved = await repo.updateItem(
        id: op.itemId, version: version, text: op.text, section: op.section,
        assignedTo: op.assignedTo, dueDate: op.dueDate, detailsPatch: op.detailsJson);
    own[op.itemId] = saved.version;
  }

  return PlanningOutbox(
    store: ref.watch(planningOutboxStoreProvider),
    sleep: ref.watch(planningOutboxSleepProvider),
    send: (op) async {
      switch (op) {
        case CheckItemOp():
          final saved = (await repo.checkItem(
                  id: op.itemId,
                  checked: op.checked,
                  opId: op.opId,
                  dueDate: op.dueDate == null ? null : DateTime.parse(op.dueDate!),
                  amountMinor: op.amountMinor))
              .item;
          own[op.itemId] = saved.version;
        case AddItemOp():
          await repo.addItem(
              id: op.itemId, blockId: op.blockId, text: op.text, section: op.section, afterId: op.afterId);
        case EditItemOp():
          try {
            await edit(op, op.baseVersion);
          } on PlanningStaleVersion catch (e) {
            final now = (e.current['version'] as num?)?.toInt();
            if (now == null || now != own[op.itemId]) rethrow;
            await edit(op, now);
          }
        case DeleteItemOp():
          await repo.deleteItem(op.itemId);
        case MoveItemOp():
          await repo.moveItem(op.itemId, afterId: op.afterId);
        case SaveRichItemOp():
          await repo.saveRichItem(
              id: op.itemId, blockId: op.blockId, version: op.baseVersion, fields: op.fieldsJson,
              afterId: op.afterId);
      }
    },
    handles: (op, error) {
      if (op is EditItemOp && error is PlanningStaleVersion) {
        try {
          ref.read(planningItemConflictsProvider.notifier).add(
              PlanningItemConflict.fromServer(op, error.current));
          return true;
        } catch (_) {
          return false; // no readable row: reported like any other refusal
        }
      }
      return error is PlanningNotFound && _isItemChange(op);
    },
    onReplayed: (r) {
      for (var i = 0; i < r.dropped.length; i++) {
        final op = r.dropped[i];
        if (r.errors[i] is PlanningNotFound && _isItemChange(op) && op is! DeleteItemOp) {
          ref.read(planningOfflineRemovedProvider.notifier).state++;
          return; // once per batch
        }
      }
    },
  );
});

/// Ops that change an existing item: refused as not found when the partner
/// removed the item (or the plan) first.
bool _isItemChange(OutboxOp op) =>
    op is EditItemOp || op is DeleteItemOp || op is MoveItemOp || (op is SaveRichItemOp && op.baseVersion != null);

/// Replay batches that dropped offline changes to items the partner had
/// removed, not yet told: the next plan the user opens (or the open one)
/// says so once and resets it (review I4).
final planningOfflineRemovedProvider = StateProvider<int>((ref) => 0);

/// An offline edit the partner beat to the server: theirs is now saved.
class PlanningItemConflict {
  const PlanningItemConflict({required this.mine, required this.theirs, required this.theirsJson});
  final EditItemOp mine;
  final PlanningItem theirs;

  /// Theirs as the server sent it, so the clash can be kept across restarts.
  final Map<String, dynamic> theirsJson;

  factory PlanningItemConflict.fromServer(EditItemOp mine, Map<String, dynamic> theirs) =>
      PlanningItemConflict(mine: mine, theirs: PlanningItem.fromJson(theirs), theirsJson: theirs);

  Map<String, dynamic> toJson() => {'mine': mine.toJson(), 'theirs': theirsJson};

  static PlanningItemConflict? fromJson(Map<String, dynamic> j) {
    try {
      final mine = OutboxOp.fromJson(Map<String, dynamic>.from(j['mine'] as Map));
      if (mine is! EditItemOp) return null;
      return PlanningItemConflict.fromServer(mine, Map<String, dynamic>.from(j['theirs'] as Map));
    } catch (_) {
      return null; // unreadable: dropped rather than blocking Planning
    }
  }
}

/// Clashes waiting for the user, by entry id; asked when that plan is open.
/// Kept in [planningConflictStoreProvider]: the op has left the outbox, so
/// this is the only record of the user's edit until they choose (review I4).
class PlanningItemConflicts extends Notifier<Map<String, List<PlanningItemConflict>>> {
  OutboxStore get _store => ref.read(planningConflictStoreProvider);

  @override
  Map<String, List<PlanningItemConflict>> build() {
    unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    final saved = [
      for (final j in await _store.read())
        if (PlanningItemConflict.fromJson(j) case final c?) c
    ];
    var next = state;
    for (final c in saved) {
      final list = next[c.mine.entryId] ?? const <PlanningItemConflict>[];
      if (list.any((x) => x.mine.itemId == c.mine.itemId)) continue; // a newer one already
      next = {...next, c.mine.entryId: [...list, c]};
    }
    if (!identical(next, state)) state = next;
  }

  Future<void> _persist() =>
      _store.write([for (final list in state.values) for (final c in list) c.toJson()]);

  void add(PlanningItemConflict c) {
    final entry = c.mine.entryId;
    state = {
      ...state,
      entry: [for (final x in state[entry] ?? const <PlanningItemConflict>[]) if (x.mine.itemId != c.mine.itemId) x, c],
    };
    unawaited(_persist());
  }

  void _remove(PlanningItemConflict c) {
    final entry = c.mine.entryId;
    final rest = [for (final x in state[entry] ?? const <PlanningItemConflict>[]) if (!identical(x, c)) x];
    state = {...state, entry: rest};
    unawaited(_persist());
  }

  /// Re-sends mine on their version, so it overwrites theirs.
  Future<OutboxReplayResult> keepMine(PlanningItemConflict c) async {
    final outbox = ref.read(planningOutboxProvider);
    await outbox.enqueueEdit(c.mine.rebased(_uuid.v4(), c.theirs.version));
    _remove(c);
    return outbox.replay();
  }

  /// Theirs stays; mine is gone.
  void useTheirs(PlanningItemConflict c) => _remove(c);
}

final planningItemConflictsProvider =
    NotifierProvider<PlanningItemConflicts, Map<String, List<PlanningItemConflict>>>(PlanningItemConflicts.new);

/// Change signal → refetch. The signal also fires on resubscribe and app
/// resume (planningChangeSignalProvider), which is when connectivity has likely returned,
/// so it is also the outbox replay trigger.
void _refetchOnSignal(Ref ref, String relationshipId, {bool replayOutbox = false}) {
  ref.listen(planningChangeSignalProvider(relationshipId), (_, __) {
    if (replayOutbox) {
      unawaited(ref.read(planningOutboxProvider).replay().then((r) {
        if (r.sent > 0 || r.dropped.isNotEmpty) ref.invalidateSelf();
      }));
    }
    ref.invalidateSelf();
  });
}

final planningHomeProvider =
    FutureProvider.autoDispose.family<List<PlanningCategory>, String>((ref, relationshipId) {
  // Every Planning screen replays the outbox on the signal (resubscribe / resume),
  // so ticks made offline sync on reconnect wherever the user is in
  // Planning, not only inside an entry (final review I2).
  _refetchOnSignal(ref, relationshipId, replayOutbox: true);
  return ref.watch(planningRepositoryProvider).getHome(relationshipId);
});

// ---- feeds ----------------------------------------------------------------

typedef PlanningCalendarRangeArgs = ({String relationshipId, DateTime start, DateTime end});

/// The calendar's Planning rows for a range; refetches on the change signal.
final planningCalendarEntriesProvider =
    FutureProvider.autoDispose.family<List<PlanningCalendarEntry>, PlanningCalendarRangeArgs>((ref, a) {
  _refetchOnSignal(ref, a.relationshipId);
  return ref.watch(planningRepositoryProvider).listCalendarEntries(a.relationshipId, start: a.start, end: a.end);
});

/// The Conversations card's Planning line; refetches on the change signal.
final planningSummaryProvider = FutureProvider.autoDispose.family<PlanningSummary?, String>((ref, relationshipId) {
  _refetchOnSignal(ref, relationshipId);
  final now = DateTime.now();
  return ref.watch(planningRepositoryProvider).getSummary(relationshipId, today: DateTime(now.year, now.month, now.day));
});

// ---- recent ----------------------------------------------------------------

/// How many recent plans the home screen shows; one more means See all.
const planningRecentShown = 5;

/// The home screen's Recent: one more than it shows, to know if there's
/// more to see. Refetches on the change signal.
final planningRecentProvider =
    FutureProvider.autoDispose.family<PlanningRecentPage, String>((ref, relationshipId) {
  _refetchOnSignal(ref, relationshipId);
  return ref
      .watch(planningRepositoryProvider)
      .listRecent(relationshipId, limit: planningRecentShown + 1)
      .then((page) {
        _settleRecentEdits(ref, relationshipId, [...page.pinned, ...page.entries]);
        return page;
      });
});

/// A fresh Recent fetch retires the pins and deletes made here that it has
/// caught up with (review I1), so a later change made elsewhere (in the
/// plan's category, or by the partner) is what shows.
void _settleRecentEdits(Ref ref, String relationshipId, List<PlanningRecentEntry> fetched) {
  final edits = planningRecentEditsProvider(relationshipId);
  if (!ref.exists(edits)) return;
  final notifier = ref.read(edits.notifier);
  // After this fetch's own state lands, never inside a provider's build.
  Future.microtask(() => notifier.settle(fetched));
}

class PlanningRecentState {
  const PlanningRecentState({
    required this.entries,
    required this.cursorAt,
    required this.cursorId,
    this.pinned = const [],
    this.loadingMore = false,
  });

  /// Not pinned, newest activity first (every page loaded so far).
  final List<PlanningRecentEntry> entries;

  /// Pinned, newest pin first (from the first page).
  final List<PlanningRecentEntry> pinned;
  final DateTime? cursorAt;
  final String? cursorId;
  final bool loadingMore;

  bool get hasMore => cursorId != null;
}

/// Keyset pager over every recent plan (the See all screen).
class PlanningRecentController
    extends AutoDisposeFamilyAsyncNotifier<PlanningRecentState, String> {
  PlanningRepository get _repo => ref.read(planningRepositoryProvider);

  @override
  Future<PlanningRecentState> build(String arg) async {
    _refetchOnSignal(ref, arg);
    final page = await _repo.listRecent(arg);
    _settleRecentEdits(ref, arg, [...page.pinned, ...page.entries]);
    return PlanningRecentState(
        entries: page.entries, pinned: page.pinned, cursorAt: page.nextCursorAt, cursorId: page.nextCursorId);
  }

  Future<void> loadMore() async {
    final s = state.valueOrNull;
    if (s == null || s.loadingMore || !s.hasMore) return;
    state = AsyncData(PlanningRecentState(
        entries: s.entries, pinned: s.pinned, cursorAt: s.cursorAt, cursorId: s.cursorId, loadingMore: true));
    try {
      final page = await _repo.listRecent(arg, cursorAt: s.cursorAt, cursorId: s.cursorId);
      _settleRecentEdits(ref, arg, [...page.pinned, ...page.entries]);
      final cur = state.valueOrNull ?? s;
      final shown = {for (final e in cur.entries) e.entry.id};
      final shownPinned = {for (final e in cur.pinned) e.entry.id};
      state = AsyncData(PlanningRecentState(
        entries: [...cur.entries, for (final e in page.entries) if (!shown.contains(e.entry.id)) e],
        // Only an older server's later pages carry pinned plans (split out
        // by the page); the current one sends them on the first page.
        pinned: [...cur.pinned, for (final e in page.pinned) if (!shownPinned.contains(e.entry.id)) e],
        cursorAt: page.nextCursorAt,
        cursorId: page.nextCursorId,
      ));
    } on PlanningError {
      // Keep what's shown; scrolling again retries.
      final cur = state.valueOrNull ?? s;
      state = AsyncData(PlanningRecentState(
          entries: cur.entries, pinned: cur.pinned, cursorAt: cur.cursorAt, cursorId: cur.cursorId));
    }
  }
}

final planningRecentListProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningRecentController, PlanningRecentState, String>(PlanningRecentController.new);

/// Pins and deletes made from Recent (the home's section and See all),
/// shown at once over whatever Recent last fetched, in both places.
class PlanningRecentEdits {
  const PlanningRecentEdits({this.removed = const {}, this.pins = const {}});

  /// Deleted here (until Undo).
  final Set<String> removed;

  /// Pinned or unpinned here: what the server said then ([was]), what
  /// was asked ([wanted]) and when, in order ([seq]: later is higher).
  /// Once a fetch says otherwise than [was], the fetch wins; once every
  /// live Recent fetch shows [wanted], the record is retired
  /// ([PlanningRecentEditsController.settle]).
  final Map<String, ({bool was, bool wanted, int seq})> pins;

  /// [r] as it should show: pinned or not.
  bool pinned(PlanningRecentEntry r) {
    final p = pins[r.entry.id];
    return p != null && r.entry.pinned == p.was ? p.wanted : r.entry.pinned;
  }

  /// Recent as it shows, from what was fetched ([fetchedPinned] newest pin
  /// first, [entries] by activity), without what was deleted here: the
  /// pinned plans first — those pinned here on top, latest first, as the
  /// server will order them, then the fetched ones — and the rest by last
  /// activity, so a plan unpinned here goes back to its place. A plan in
  /// both lists (a later page after a pin changed) shows once.
  ({List<PlanningRecentEntry> pinned, List<PlanningRecentEntry> rest}) arrange(
    List<PlanningRecentEntry> fetchedPinned,
    List<PlanningRecentEntry> entries,
  ) {
    final byId = <String, PlanningRecentEntry>{};
    for (final r in [...fetchedPinned, ...entries]) {
      if (!removed.contains(r.entry.id)) byId[r.entry.id] = r;
    }
    int? pinnedHere(PlanningRecentEntry r) {
      final p = pins[r.entry.id];
      return p != null && p.wanted && r.entry.pinned == p.was ? p.seq : null;
    }

    final here = [for (final r in byId.values) if (pinnedHere(r) != null) r]
      ..sort((a, b) => pinnedHere(b)!.compareTo(pinnedHere(a)!));
    final rest = [for (final r in byId.values) if (!pinned(r)) r]
      ..sort((a, b) {
        final at = b.entry.lastActivityAt.compareTo(a.entry.lastActivityAt);
        return at != 0 ? at : b.entry.id.compareTo(a.entry.id);
      });
    return (
      pinned: [
        ...here,
        for (final r in byId.values) if (pinnedHere(r) == null && pinned(r)) r,
      ],
      rest: rest,
    );
  }

  /// [list] as fetched, without what was deleted here (each row shows its
  /// own pin through [pinned]).
  List<PlanningRecentEntry> kept(List<PlanningRecentEntry> list) =>
      [for (final r in list) if (!removed.contains(r.entry.id)) r];
}

/// Pin and delete from Recent: the same RPCs as a plan row in a category
/// (pin_planning_entry, delete_planning_entry, restore_planning_entry),
/// optimistic through [PlanningRecentEdits]; a refusal puts the row back
/// and rethrows.
class PlanningRecentEditsController extends AutoDisposeFamilyNotifier<PlanningRecentEdits, String> {
  late PlanningRepository _repo;
  bool _alive = true;
  int _seq = 0;

  /// Deletes the server has confirmed: a fetch that still lists one of
  /// these was restored elsewhere, so it shows again.
  final Set<String> _deleted = {};

  @override
  PlanningRecentEdits build(String arg) {
    _alive = true;
    ref.onDispose(() => _alive = false);
    // Kept for Undo, which can come after the last Recent row has gone.
    _repo = ref.read(planningRepositoryProvider);
    return const PlanningRecentEdits();
  }

  void _pin(String id, ({bool was, bool wanted, int seq})? p) {
    if (!_alive) return;
    final pins = {...state.pins}..remove(id);
    if (p != null) pins[id] = p;
    state = PlanningRecentEdits(removed: state.removed, pins: pins);
  }

  void _removed(String id, {required bool removed}) {
    if (!_alive) return;
    final ids = {...state.removed};
    removed ? ids.add(id) : ids.remove(id);
    state = PlanningRecentEdits(removed: ids, pins: state.pins);
  }

  /// Retires what [fetched] has caught up with: a pin it shows as asked
  /// (and the other live Recent list agrees, so neither flickers back), and
  /// a confirmed delete it lists again (restored elsewhere).
  void settle(List<PlanningRecentEntry> fetched) {
    if (!_alive) return;
    final shownElsewhere = <String, bool>{};
    void note(List<PlanningRecentEntry>? rows) {
      for (final r in rows ?? const <PlanningRecentEntry>[]) {
        shownElsewhere[r.entry.id] = r.entry.pinned;
      }
    }

    final card = planningRecentProvider(arg);
    if (ref.exists(card)) {
      final page = ref.read(card).valueOrNull;
      note(page == null ? null : [...page.pinned, ...page.entries]);
    }
    final list = planningRecentListProvider(arg);
    if (ref.exists(list)) {
      final s = ref.read(list).valueOrNull;
      note(s == null ? null : [...s.pinned, ...s.entries]);
    }
    final pins = {...state.pins};
    final removed = {...state.removed};
    for (final r in fetched) {
      final id = r.entry.id;
      final p = pins[id];
      if (p != null &&
          r.entry.pinned == p.wanted &&
          (shownElsewhere[id] ?? p.wanted) == p.wanted) {
        pins.remove(id);
      }
      if (_deleted.remove(id)) removed.remove(id);
    }
    if (pins.length == state.pins.length && removed.length == state.removed.length) return;
    state = PlanningRecentEdits(removed: removed, pins: pins);
  }

  /// [r] as fetched (not as shown).
  Future<void> togglePin(PlanningRecentEntry r) async {
    final id = r.entry.id;
    final before = state.pins[id];
    final want = !state.pinned(r);
    _pin(id, (was: r.entry.pinned, wanted: want, seq: ++_seq));
    try {
      await _repo.pinEntry(id, pinned: want);
    } catch (_) {
      _pin(id, before);
      rethrow;
    }
  }

  /// Takes [r] off Recent at once; the caller offers Undo through [restore].
  /// The plan's category and its to-dos refetch.
  Future<void> delete(PlanningRecentEntry r) async {
    _removed(r.entry.id, removed: true);
    try {
      await _repo.deleteEntry(r.entry.id);
    } catch (_) {
      _removed(r.entry.id, removed: false);
      rethrow;
    }
    _deleted.add(r.entry.id);
    _refreshAround();
  }

  /// Undo for [delete]: the server restores the plan, and Recent refetches
  /// so it is back in its true place.
  Future<void> restore(String entryId) async {
    await _repo.restoreEntry(entryId);
    _deleted.remove(entryId);
    _removed(entryId, removed: false);
    if (!_alive) return;
    ref
      ..invalidate(planningRecentProvider(arg))
      ..invalidate(planningRecentListProvider(arg));
    _refreshAround();
  }

  void _refreshAround() {
    if (!_alive) return;
    ref
      ..invalidate(planningHomeProvider(arg))
      ..invalidate(planningTodosProvider(arg));
  }
}

final planningRecentEditsProvider = NotifierProvider.autoDispose
    .family<PlanningRecentEditsController, PlanningRecentEdits, String>(PlanningRecentEditsController.new);

// ---- to-dos ----------------------------------------------------------------

/// The device clock (tests set their own).
final planningClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The device's today (a calendar date) for "Overdue". Read again when
/// the app comes back to the foreground and at the next midnight, so a
/// list left open overnight never keeps yesterday's view.
final planningTodayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = ref.watch(planningClockProvider)();
  final today = DateTime(now.year, now.month, now.day);
  final midnight = Timer(
    DateTime(now.year, now.month, now.day + 1).difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    midnight.cancel();
    lifecycle.dispose();
  });
  return today;
});

/// The couple's open to-dos (the Planning home's card and the To-dos
/// screen). Ticks are optimistic and offline-safe through the Planning
/// outbox, exactly as a tick inside the plan (PlanningEntryController
/// .setChecked); a queued tick keeps its row hidden across refetches.
class PlanningTodosController extends AutoDisposeFamilyAsyncNotifier<PlanningTodos, String> {
  PlanningRepository get _repo => ref.read(planningRepositoryProvider);
  PlanningOutbox get _outbox => ref.read(planningOutboxProvider);

  bool _alive = true;

  @override
  Future<PlanningTodos> build(String arg) async {
    _alive = true;
    ref.onDispose(() => _alive = false);
    _refetchOnSignal(ref, arg, replayOutbox: true);
    final todos = await _repo.listTodos(arg);
    // The last queued tick per item wins: ticked → hidden, unticked → shown.
    final ticked = <String, bool>{
      for (final op in await _outbox.pending())
        if (op is CheckItemOp) op.itemId: op.checked,
    };
    return PlanningTodos(
      members: todos.members,
      todos: [for (final t in todos.todos) if (ticked[t.id] != true) t],
      truncated: todos.truncated,
    );
  }

  /// Where each row taken off was, so Undo puts it back in its place.
  final Map<String, int> _removedAt = {};

  void _remove(String itemId) {
    final s = state.valueOrNull;
    if (s == null) return;
    final i = s.todos.indexWhere((t) => t.id == itemId);
    if (i >= 0) _removedAt[itemId] = i;
    state = AsyncData(s.without(itemId));
  }

  void _putBack(PlanningTodo t) {
    final s = state.valueOrNull;
    if (s != null) state = AsyncData(s.withTodo(t, at: _removedAt.remove(t.id)));
  }

  /// Done (the To-dos screen's tab) reads again after a tick or an untick
  /// the server has (plan 2026-12-04-todos-done-tab-tick-sequence). Never
  /// after a queued one: the read would fail offline (review I1); the
  /// replay reads Done again once the op lands. A failed background read
  /// says nothing (the screen only speaks for pull to refresh).
  void _refreshDone() {
    if (_alive) ref.invalidate(planningDoneTodosProvider(arg));
  }

  /// Queues [op] behind this plan's older queued ops and starts a replay.
  Future<TickOutcome> _queue(CheckItemOp op, void Function() revert) async {
    try {
      await _outbox.enqueue(op);
    } on OutboxFullException {
      revert();
      rethrow;
    }
    unawaited(_outbox.replay().then((r) {
      if (_alive && (r.sent > 0 || r.dropped.isNotEmpty)) {
        ref.invalidateSelf();
        _refreshDone();
      }
    }));
    return TickOutcome.queued;
  }

  /// Sends [checked] for [t] now, or queues it when offline or when the plan
  /// already has queued ops (order). Not found and refusals rethrow.
  /// A tick names the occurrence it was shown (its due date), so a tick of
  /// one the partner already did is ignored: [TickOutcome.ignored]. So is
  /// an Undo after a later tick.
  Future<TickOutcome> _send(PlanningTodo t, bool checked, void Function() revert) async {
    final due = checked && t.dueDate != null ? planningYmd(t.dueDate!) : null;
    final op = CheckItemOp(
        opId: _uuid.v4(), relationshipId: arg, entryId: t.entryId, itemId: t.id, checked: checked, dueDate: due);
    if (await _outbox.hasPendingFor(t.entryId)) return _queue(op, revert);
    try {
      final r = await _repo.checkItem(
          id: t.id, checked: checked, opId: op.opId, dueDate: due == null ? null : t.dueDate);
      return r.noop ? TickOutcome.ignored : TickOutcome.synced;
    } on PlanningNetwork {
      try {
        await _outbox.enqueue(op);
        return TickOutcome.queued;
      } on OutboxFullException {
        revert();
        rethrow;
      }
    }
  }

  /// Ticks [t] off: the row goes at once. A deleted item stays gone
  /// (PlanningNotFound rethrown, never retried); any other refusal puts
  /// the row back and rethrows.
  Future<TickOutcome> tick(PlanningTodo t) async {
    _remove(t.id);
    final TickOutcome outcome;
    try {
      outcome = await _send(t, true, () => _putBack(t));
    } on PlanningNotFound {
      rethrow;
    } on PlanningError {
      _putBack(t);
      rethrow;
    }
    if (outcome == TickOutcome.synced) _refreshDone();
    // Ignored: the occurrence had moved on; read the list as it is now.
    if (outcome == TickOutcome.ignored && _alive) ref.invalidateSelf();
    return outcome;
  }

  /// Hides rows ticked elsewhere without a fetch: queued ticks in the
  /// outbox (a tick inside the plan while offline) and [alsoChecked] (items
  /// the plan already shows ticked). Called when a plan closes, so the card
  /// and list never show an item the user just ticked there.
  Future<void> reapplyPending({Set<String> alsoChecked = const {}}) async {
    final ticked = <String, bool>{
      for (final op in await _outbox.pending())
        if (op is CheckItemOp) op.itemId: op.checked,
    };
    final s = state.valueOrNull;
    if (s == null || !_alive) return;
    final hide = {
      for (final t in s.todos)
        if (ticked[t.id] == true || alsoChecked.contains(t.id)) t.id,
    };
    if (hide.isEmpty) return;
    state = AsyncData(PlanningTodos(
      members: s.members,
      todos: [for (final t in s.todos) if (!hide.contains(t.id)) t],
      truncated: s.truncated,
    ));
  }


  /// Leaving a plan: hide what was ticked there at once, then fetch in
  /// place (no loading flash), so a to-do made there, or one given a date
  /// or an owner, shows on the card (owner 2026-12-03: it vanished). The
  /// fetch still hides queued ticks and [alsoChecked], whose ticks may not
  /// have landed yet. A failed fetch keeps the list as it is.
  Future<void> afterPlan({Set<String> alsoChecked = const {}}) async {
    await reapplyPending(alsoChecked: alsoChecked);
    final PlanningTodos fresh;
    try {
      fresh = await _repo.listTodos(arg);
    } catch (_) {
      return;
    }
    final ticked = <String, bool>{
      for (final op in await _outbox.pending())
        if (op is CheckItemOp) op.itemId: op.checked,
    };
    if (!_alive) return;
    state = AsyncData(PlanningTodos(
      members: fresh.members,
      todos: [
        for (final t in fresh.todos)
          if (ticked[t.id] != true && !alsoChecked.contains(t.id)) t,
      ],
      truncated: fresh.truncated,
    ));
    _refreshDone();
  }

  /// Unticks [t] (the snackbar's Undo) with a new op id. Once the server has
  /// it, a refetch puts the row back in server order; a queued undo keeps
  /// the row as it is (the replay refetches when it lands), so an offline
  /// Undo never swaps the list for an error.
  Future<void> undo(PlanningTodo t) async {
    _putBack(t);
    final TickOutcome outcome;
    try {
      outcome = await _send(t, false, () => _remove(t.id));
    } on PlanningError {
      _remove(t.id);
      rethrow;
    }
    if (_alive && outcome != TickOutcome.queued) {
      ref.invalidateSelf();
      _refreshDone();
    }
  }

  /// To-dos with an edit (below) in flight: a second one is ignored.
  final Set<String> _editing = {};

  /// Gives [t] a new owner ([assignedTo]; null: no one) and due date
  /// ([dueDate]; null: none) through the checklist's own item edit
  /// (update_planning_block_item). That RPC writes every field and a null
  /// section clears it, and the To-dos read carries no section, so the
  /// item's section and text are read from its plan first and sent back as
  /// they are. [PlanningTodo.version] guards the write: when the plan
  /// already shows a newer version (a partner's change since the list
  /// loaded) it stops there with a [PlanningStaleVersion] and writes
  /// nothing; the server refuses a race the same way. An item gone from
  /// its plan is [PlanningNotFound].
  ///
  /// A save shows on the row at once (its new owner, date and version, so
  /// a quick second edit is not refused as stale), or takes it off when it
  /// no longer qualifies. While an edit of [t] is in flight another is
  /// ignored. Afterwards (saved or refused) the list is fetched in place.
  Future<void> edit(PlanningTodo t, {required String? assignedTo, required DateTime? dueDate}) async {
    if (!_editing.add(t.id)) return;
    try {
      final detail = await _repo.getEntry(t.entryId);
      final item = [
        for (final b in detail.blocks)
          for (final i in b.items)
            if (i.id == t.id) i,
      ].firstOrNull;
      if (item == null) throw const PlanningNotFound();
      if (item.version != t.version) throw const PlanningStaleVersion({});
      final saved = await _repo.updateItem(
        id: t.id,
        version: t.version,
        text: item.text,
        section: item.section,
        assignedTo: assignedTo,
        dueDate: dueDate,
      );
      _saved(t, saved);
    } finally {
      _editing.remove(t.id);
      if (_alive) await afterPlan();
    }
  }

  /// The item behind [t], fresh from its plan, for the details sheet. An
  /// item gone from its plan is [PlanningNotFound]; one changed since the
  /// list loaded is [PlanningStaleVersion].
  Future<PlanningItem> loadItem(PlanningTodo t) async {
    final detail = await _repo.getEntry(t.entryId);
    final item = [
      for (final b in detail.blocks)
        for (final i in b.items)
          if (i.id == t.id) i,
    ].firstOrNull;
    if (item == null) throw const PlanningNotFound();
    if (item.version != t.version) throw const PlanningStaleVersion({});
    return item;
  }

  /// Saves the details sheet's [edit] of [item] (read by [loadItem]); with
  /// [PlanningItemEdit.askPartner], the save keeps the owner and the ask
  /// hands it over (one push, the ask's). Shown on the row at once, then
  /// the list is fetched in place, as [edit].
  Future<void> editDetails(PlanningTodo t, PlanningItem item, PlanningItemEdit edit) async {
    if (!_editing.add(t.id)) return;
    try {
      var saved = await _repo.updateItem(
        id: item.id,
        version: item.version,
        text: edit.text,
        section: edit.section,
        assignedTo: planningEditOwner(item, edit,
            me: ref.read(planningCurrentUserIdProvider), members: state.valueOrNull?.members ?? const []),
        dueDate: edit.dueDate,
        details: edit.details,
        base: item.details,
      );
      if (edit.askPartner) saved = await _repo.askItem(saved.id, saved.version);
      _saved(t, saved);
    } finally {
      _editing.remove(t.id);
      if (_alive) await afterPlan();
    }
  }

  /// Answers an ask on [t] from the To-dos list (Accept, or Hand back with
  /// [note]); shown at once, then the list is fetched in place.
  Future<void> answerAsk(PlanningTodo t, {required bool accept, String? note}) async {
    final item = t.item;
    if (item == null || !_editing.add(t.id)) return;
    try {
      final saved = await _repo.answerAsk(item.id, item.version, accept: accept, note: note);
      _saved(t, saved);
    } finally {
      _editing.remove(t.id);
      if (_alive) await afterPlan();
    }
  }

  /// [t] as [saved] by the server, in place; gone when it no longer
  /// qualifies (no owner, no date, not in the To-dos category).
  void _saved(PlanningTodo t, PlanningItem saved) {
    final s = state.valueOrNull;
    if (s == null || !_alive) return;
    final keep = saved.assignedTo != null || saved.dueDate != null || t.inTodosCategory;
    state = AsyncData(PlanningTodos(
      members: s.members,
      truncated: s.truncated,
      todos: [
        for (final x in s.todos)
          if (x.id != t.id)
            x
          else if (keep)
            PlanningTodo(
              id: x.id,
              text: saved.text,
              assignedTo: saved.assignedTo,
              dueDate: saved.dueDate,
              version: saved.version,
              blockId: x.blockId,
              entryId: x.entryId,
              entryTitle: x.entryTitle,
              categoryId: x.categoryId,
              categoryName: x.categoryName,
              categoryIcon: x.categoryIcon,
              categoryColor: x.categoryColor,
              categorySeedKey: x.categorySeedKey,
              item: saved,
              isBill: x.isBill,
              inTodosCategory: x.inTodosCategory,
            ),
      ],
    ));
  }
}

final planningTodosProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningTodosController, PlanningTodos, String>(PlanningTodosController.new);

/// The to-dos ticked off in the last 30 days (the To-dos screen's Done tab),
/// newest first; null when the server has no Done read yet (no Done tab).
/// Bills never show here. Unticking goes through the open list's own path
/// ([PlanningTodosController.undo]: outbox, refetch), so both lists agree.
class PlanningDoneTodosController extends AutoDisposeFamilyAsyncNotifier<PlanningTodos?, String> {
  PlanningRepository get _repo => ref.read(planningRepositoryProvider);
  PlanningTodosController get _open => ref.read(planningTodosProvider(arg).notifier);

  final Map<String, int> _removedAt = {};

  @override
  Future<PlanningTodos?> build(String arg) async {
    _refetchOnSignal(ref, arg);
    final done = await _repo.listDoneTodos(arg);
    if (done == null) return null;
    // A queued untick keeps its row off Done until it lands (the last
    // queued op per item wins).
    final ticked = <String, bool>{
      for (final op in await ref.read(planningOutboxProvider).pending())
        if (op is CheckItemOp) op.itemId: op.checked,
    };
    return PlanningTodos(
      members: done.members,
      todos: [for (final t in done.todos) if (!t.isBill && ticked[t.id] != false) t],
      truncated: done.truncated,
    );
  }

  void _remove(String itemId) {
    final s = state.valueOrNull;
    if (s == null) return;
    final i = s.todos.indexWhere((t) => t.id == itemId);
    if (i >= 0) _removedAt[itemId] = i;
    state = AsyncData(s.without(itemId));
  }

  void _putBack(PlanningTodo t) {
    final s = state.valueOrNull;
    if (s != null) state = AsyncData(s.withTodo(t, at: _removedAt.remove(t.id)));
  }

  /// Unticks [t]: off Done at once and back on the open list. A deleted
  /// item stays gone (PlanningNotFound rethrown); any other refusal puts
  /// it back here and rethrows.
  Future<void> untick(PlanningTodo t) async {
    _remove(t.id);
    try {
      await _open.undo(t.reopened);
    } on PlanningNotFound {
      rethrow;
    } catch (_) {
      _putBack(t);
      rethrow;
    }
  }

  /// Undo for [untick]: ticked again, back on Done in its place, then read
  /// again (its new tick time) by the open list's tick.
  Future<void> retick(PlanningTodo t) async {
    _putBack(t);
    try {
      await _open.tick(t.reopened);
    } catch (_) {
      _remove(t.id);
      rethrow;
    }
  }
}

final planningDoneTodosProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningDoneTodosController, PlanningTodos?, String>(PlanningDoneTodosController.new);

// ---- entries list --------------------------------------------------------

typedef PlanningEntriesArgs = ({String relationshipId, String categoryId, String group});

class PlanningEntriesState {
  const PlanningEntriesState({
    required this.entries,
    required this.cursorAt,
    required this.cursorId,
    this.pinned = const [],
    this.loadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<PlanningEntrySummary> entries;

  /// Pinned plans, shown above [entries]; never also inside [entries].
  final List<PlanningEntrySummary> pinned;
  final DateTime? cursorAt;
  final String? cursorId;
  final bool loadingMore;
  final bool loadMoreFailed;

  bool get hasMore => cursorId != null;

  /// Unset arguments keep their current value — an action never silently
  /// clears another one's in-flight flag (review I2).
  PlanningEntriesState copyWith({
    List<PlanningEntrySummary>? entries,
    List<PlanningEntrySummary>? pinned,
    bool? loadingMore,
    bool? loadMoreFailed,
  }) =>
      PlanningEntriesState(
        entries: entries ?? this.entries,
        pinned: pinned ?? this.pinned,
        cursorAt: cursorAt,
        cursorId: cursorId,
        loadingMore: loadingMore ?? this.loadingMore,
        loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      );
}

/// Keyset pager over a category's plans. Refresh keeps the previous list
/// visible (spec §6.4); AsyncNotifier keeps the old value while reloading.
///
/// Every edit is applied to the CURRENT state when it lands, never to a
/// snapshot taken before an await: a page load, a pin and a delete can all
/// be in flight at once (review I2).
class PlanningEntriesController
    extends AutoDisposeFamilyAsyncNotifier<PlanningEntriesState, PlanningEntriesArgs> {
  PlanningRepository get _repo => ref.read(planningRepositoryProvider);

  /// Plans deleted here whose pages may still be arriving.
  final Set<String> _removed = {};

  @override
  Future<PlanningEntriesState> build(PlanningEntriesArgs arg) async {
    _refetchOnSignal(ref, arg.relationshipId, replayOutbox: true);
    final page = await _repo.listEntries(arg.categoryId, group: arg.group);
    _removed.clear();
    return PlanningEntriesState(
        entries: page.entries, pinned: page.pinned, cursorAt: page.nextCursorAt, cursorId: page.nextCursorId);
  }

  void _update(PlanningEntriesState Function(PlanningEntriesState current) f) {
    final current = state.valueOrNull;
    if (current != null) state = AsyncData(f(current));
  }

  Future<void> loadMore() async {
    final s = state.valueOrNull;
    if (s == null || s.loadingMore || !s.hasMore) return;
    state = AsyncData(s.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final page = await _repo.listEntries(arg.categoryId, group: arg.group, cursorAt: s.cursorAt, cursorId: s.cursorId);
      _update((cur) {
        final shown = {for (final e in cur.entries) e.id, for (final e in cur.pinned) e.id, ..._removed};
        return PlanningEntriesState(
          entries: [...cur.entries, for (final e in page.entries) if (!shown.contains(e.id)) e],
          pinned: cur.pinned,
          cursorAt: page.nextCursorAt,
          cursorId: page.nextCursorId,
        );
      });
    } on PlanningError {
      _update((cur) => cur.copyWith(loadingMore: false, loadMoreFailed: true));
    }
  }

  List<PlanningEntrySummary> _without(List<PlanningEntrySummary> list, String id) =>
      [for (final e in list) if (e.id != id) e];

  /// Optimistic: the plan moves between the pinned group and the list at
  /// once; if the server refuses (e.g. the 20-pin limit) only this plan
  /// moves back.
  Future<void> togglePin(PlanningEntrySummary entry) async {
    final pin = !entry.pinned;
    void place(bool pinned) => _update((cur) {
          final moved = entry.copyWith(pinned: pinned);
          final entries = _without(cur.entries, entry.id);
          final pinnedList = _without(cur.pinned, entry.id);
          return cur.copyWith(
            pinned: pinned ? [moved, ...pinnedList] : pinnedList,
            entries: pinned ? entries : [moved, ...entries],
          );
        });
    place(pin);
    try {
      await _repo.pinEntry(entry.id, pinned: pin);
    } on PlanningError {
      if (!_removed.contains(entry.id)) place(!pin);
      rethrow;
    }
  }

  /// Optimistic delete; the caller offers Undo through [restore].
  Future<void> delete(PlanningEntrySummary entry) async {
    _removed.add(entry.id);
    _update((cur) => cur.copyWith(pinned: _without(cur.pinned, entry.id), entries: _without(cur.entries, entry.id)));
    try {
      await _repo.deleteEntry(entry.id);
    } on PlanningError {
      _removed.remove(entry.id);
      _update((cur) => entry.pinned
          ? cur.copyWith(pinned: [entry, ..._without(cur.pinned, entry.id)])
          : cur.copyWith(entries: [entry, ..._without(cur.entries, entry.id)]));
      rethrow;
    }
  }

  /// Opening a plan marks it seen on the server (get_planning_entry), so its
  /// dot goes here at once rather than on the next refetch.
  void markSeen(String entryId) {
    List<PlanningEntrySummary> seen(List<PlanningEntrySummary> list) =>
        [for (final e in list) e.id == entryId ? e.copyWith(hasNew: false) : e];
    _update((cur) => cur.copyWith(pinned: seen(cur.pinned), entries: seen(cur.entries)));
  }

  /// Undo for [delete]: the server restores the plan; the list refetches so
  /// it reappears in its true place (pinned or by activity).
  Future<void> restore(String entryId) async {
    await _repo.restoreEntry(entryId);
    _removed.remove(entryId);
    ref.invalidateSelf();
  }
}

final planningEntriesProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningEntriesController, PlanningEntriesState, PlanningEntriesArgs>(PlanningEntriesController.new);

// ---- one entry -----------------------------------------------------------

typedef PlanningEntryArgs = ({String relationshipId, String entryId});

/// [ignored]: the server did nothing (a repeating occurrence already done,
/// or an Undo after a later tick); no petals, no Undo.
enum TickOutcome { synced, queued, ignored }

sealed class TextSaveResult {
  const TextSaveResult();
}

class TextSaved extends TextSaveResult {
  const TextSaved(this.block);
  final PlanningBlock block;
}

class TextConflict extends TextSaveResult {
  const TextConflict(this.theirs);
  final PlanningBlock theirs;
}

class TextGone extends TextSaveResult {
  const TextGone();
}

class PlanningEntryController extends AutoDisposeFamilyAsyncNotifier<PlanningEntryDetail, PlanningEntryArgs> {
  PlanningRepository get _repo => ref.read(planningRepositoryProvider);
  PlanningOutbox get _outbox => ref.read(planningOutboxProvider);

  bool _alive = true;

  @override
  Future<PlanningEntryDetail> build(PlanningEntryArgs arg) async {
    _alive = true;
    ref.onDispose(() => _alive = false);
    _refetchOnSignal(ref, arg.relationshipId, replayOutbox: true);
    final detail = await _repo.getEntry(arg.entryId);
    final pending = [for (final op in await _outbox.pending()) if (op.entryId == arg.entryId) op];
    return _overlay(detail, pending);
  }

  /// Applies queued-but-unsent ops so an offline tick or add never
  /// visually reverts on refetch.
  PlanningEntryDetail _overlay(PlanningEntryDetail d, List<OutboxOp> ops) {
    var out = d;
    for (final op in ops) {
      switch (op) {
        case CheckItemOp():
          for (final b in out.blocks) {
            for (final i in b.items) {
              if (i.id == op.itemId) {
                out = _withItem(out, b.id, op.checked
                    ? i.copyWith(checkedAt: i.checkedAt ?? DateTime.now(), checkedBy: i.checkedBy)
                    : i.copyWith(clearChecked: true));
              }
            }
          }
        case AddItemOp():
          final exists = out.blocks.any((b) => b.items.any((i) => i.id == op.itemId));
          if (!exists && out.blocks.any((b) => b.id == op.blockId)) {
            out = _withBlockItems(out, op.blockId, (items) => [...items, _localItem(op.itemId, op.text, op.section)]);
          }
        case EditItemOp():
          out = _withBlockItems(out, op.blockId, (items) => [for (final i in items) i.id == op.itemId ? _applyEdit(i, op) : i]);
        case DeleteItemOp():
          out = _withBlockItems(out, op.blockId, (items) => [for (final i in items) if (i.id != op.itemId) i]);
        case MoveItemOp():
          out = _withBlockItems(out, op.blockId, (items) {
            final moving = items.where((i) => i.id == op.itemId).firstOrNull;
            if (moving == null) return items;
            return _placed(items, moving, op.afterId);
          });
        case SaveRichItemOp():
          out = _withBlockItems(out, op.blockId, (items) {
            final existing = items.where((i) => i.id == op.itemId).firstOrNull;
            final local = _richItem(op.itemId, existing, op.fieldsJson);
            return existing == null ? [...items, local] : [for (final i in items) i.id == op.itemId ? local : i];
          });
      }
    }
    return out;
  }

  /// [item] as an offline edit left it.
  static PlanningItem _applyEdit(PlanningItem item, EditItemOp op) => item.copyWith(
      text: op.text,
      section: op.section,
      clearSection: op.section == null,
      assignedTo: op.assignedTo,
      clearAssignee: op.assignedTo == null,
      dueDate: op.dueDate,
      clearDue: op.dueDate == null,
      details: item.details.withPatch(op.detailsJson));

  /// [items] with [moving] right after [afterId] (first when null).
  static List<PlanningItem> _placed(List<PlanningItem> items, PlanningItem moving, String? afterId) {
    final rest = [for (final i in items) if (i.id != moving.id) i];
    final at = afterId == null ? 0 : rest.indexWhere((i) => i.id == afterId) + 1;
    return [...rest]..insert(at, moving);
  }

  /// An expense line as saved offline: [fields] over [existing].
  static PlanningItem _richItem(String id, PlanningItem? existing, Map<String, dynamic> f) {
    T? pick<T>(String key, T? old) => f.containsKey(key) ? f[key] as T? : old;
    final due = f['due_date'];
    // A Contacts block's person (Contacts phase 2): its name is the text.
    final card = f.containsKey('contact') ? ContactCard.tryParse(f['contact']) : existing?.contact;
    return PlanningItem(
      id: id,
      sortKey: existing?.sortKey ?? '~',
      text: f.containsKey('contact') ? card?.name ?? '' : pick<String>('label', existing?.text) ?? '',
      section: existing?.section,
      checkedAt: existing?.checkedAt,
      checkedBy: existing?.checkedBy,
      assignedTo: existing?.assignedTo,
      dueDate: f.containsKey('due_date') ? (due == null ? null : DateTime.parse(due as String)) : existing?.dueDate,
      version: existing?.version ?? 1,
      createdAt: existing?.createdAt ?? DateTime.now(),
      createdBy: existing?.createdBy,
      amountMinor: (pick<num>('amount_minor', existing?.amountMinor))?.toInt(),
      currency: pick<String>('currency', existing?.currency),
      paidBy: pick<String>('paid_by', existing?.paidBy),
      splitShareMinor: f['split_pct'] != null
          ? null
          : (pick<num>('split_share_minor', existing?.splitShareMinor))?.toInt(),
      // Round 6: a percentage and an amount never both stand.
      splitPct: f.containsKey('split_pct')
          ? (f['split_pct'] as num?)?.toInt()
          : (f['split_share_minor'] != null ? null : existing?.splitPct),
      details: !f.containsKey('repeat')
          ? existing?.details ?? const PlanningItemDetails()
          : (existing?.details ?? const PlanningItemDetails()).copyWith(
              repeat: PlanningRepeat.fromJson(f['repeat']), clearRepeat: f['repeat'] == null),
      lastDone: existing?.lastDone,
      cells: existing?.cells ?? const {},
      topup: pick<bool>('topup', existing?.topup) ?? false,
      contact: card,
    );
  }

  PlanningItem _localItem(String id, String text, String? section) => PlanningItem(
      id: id, sortKey: '~', text: text, section: section, checkedAt: null, checkedBy: null,
      assignedTo: null, dueDate: null, version: 1, createdAt: DateTime.now());

  PlanningEntryDetail get _current => state.requireValue;
  void _set(PlanningEntryDetail d) => state = AsyncData(d);

  PlanningEntryDetail _withBlocks(PlanningEntryDetail d, List<PlanningBlock> blocks) => d.copyWith(blocks: blocks);

  PlanningEntryDetail _withBlock(PlanningEntryDetail d, PlanningBlock b) =>
      _withBlocks(d, [for (final x in d.blocks) x.id == b.id ? b : x]);

  PlanningEntryDetail _withBlockItems(
          PlanningEntryDetail d, String blockId, List<PlanningItem> Function(List<PlanningItem>) f) =>
      _withBlocks(d, [for (final x in d.blocks) x.id == blockId ? x.copyWith(items: f(x.items)) : x]);

  PlanningEntryDetail _withItem(PlanningEntryDetail d, String blockId, PlanningItem item) =>
      _withBlockItems(d, blockId, (items) => [for (final i in items) i.id == item.id ? item : i]);

  // ---- items ----

  /// Queues [op] behind older queued ops and starts a replay, so the server
  /// sees this entry's actions in the order the user made them.
  Future<TickOutcome> _queue(OutboxOp op, void Function() revert) async {
    try {
      await _outbox.enqueue(op);
    } on OutboxFullException {
      if (state.hasValue) revert();
      rethrow;
    }
    unawaited(_outbox.replay().then((r) {
      if (_alive && (r.sent > 0 || r.dropped.isNotEmpty)) ref.invalidateSelf();
    }));
    return TickOutcome.queued;
  }

  /// [amountMinor] (Bills v2): paying a repeating bill with this time's
  /// amount; the line shows it at once.
  Future<TickOutcome> setChecked(String blockId, PlanningItem item, bool checked, {int? amountMinor}) async {
    final me = ref.read(planningCurrentUserIdProvider);
    final shown = amountMinor == null ? item : item.copyWith(amountMinor: amountMinor);
    _set(_withItem(_current, blockId,
        checked ? shown.copyWith(checkedAt: DateTime.now(), checkedBy: me) : item.copyWith(clearChecked: true)));
    final opId = _uuid.v4();
    // A repeating tick names the occurrence it was shown (see _send in To-dos).
    final due = checked && item.details.repeat != null && item.dueDate != null ? item.dueDate : null;
    final op = CheckItemOp(
        opId: opId, relationshipId: arg.relationshipId, entryId: arg.entryId, itemId: item.id, checked: checked,
        dueDate: due == null ? null : planningYmd(due), amountMinor: checked ? amountMinor : null);
    void revert() => _set(_withItem(_current, blockId, item));
    if (await _outbox.hasPendingFor(arg.entryId)) return _queue(op, revert);
    try {
      final r = await _repo.checkItem(
          id: item.id, checked: checked, opId: opId, dueDate: due, amountMinor: checked ? amountMinor : null);
      if (state.hasValue) _set(_withItem(_current, blockId, r.item));
      _refreshProgress();
      // A tick changes a shopping list's Estimated total.
      if (_groceriesFeedBudget(blockId)) unawaited(_refreshComputedQuietly());
      return r.noop ? TickOutcome.ignored : TickOutcome.synced;
    } on PlanningNetwork {
      try {
        await _outbox.enqueue(op);
        return TickOutcome.queued;
      } on OutboxFullException {
        if (state.hasValue) _set(_withItem(_current, blockId, item));
        rethrow;
      }
    } on PlanningError {
      if (state.hasValue) _set(_withItem(_current, blockId, item));
      rethrow;
    }
  }

  Future<TickOutcome> addItem(String blockId, String text, {String? section}) async {
    final id = _uuid.v4();
    final block = _current.blocks.firstWhere((b) => b.id == blockId);
    // A shopping list (Round 3) sorts the new item into its aisle.
    if (section == null && block.isGroceries && ref.read(planningWorkspaceR3OnProvider)) {
      section = planningClassifyAisle(text, memory: block.aisleMemory);
    }
    final afterId = block.items.isEmpty ? null : block.items.last.id;
    _set(_withBlockItems(_current, blockId, (items) => [...items, _localItem(id, text.trim(), section)]));
    if (await _outbox.hasPendingFor(arg.entryId)) {
      return _queue(
        AddItemOp(opId: id, relationshipId: arg.relationshipId, entryId: arg.entryId, itemId: id,
            blockId: blockId, text: text.trim(), section: section, afterId: afterId),
        () => _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != id) i])),
      );
    }
    try {
      final saved = await _repo.addItem(id: id, blockId: blockId, text: text.trim(), section: section, afterId: afterId);
      if (state.hasValue) _set(_withItem(_current, blockId, saved));
      _refreshProgress();
      if (_groceriesFeedBudget(blockId)) unawaited(_refreshComputedQuietly());
      return TickOutcome.synced;
    } on PlanningNetwork {
      try {
        await _outbox.enqueue(AddItemOp(opId: id, relationshipId: arg.relationshipId, entryId: arg.entryId,
            itemId: id, blockId: blockId, text: text.trim(), section: section, afterId: afterId));
        return TickOutcome.queued;
      } on OutboxFullException {
        if (state.hasValue) _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != id) i]));
        rethrow;
      }
    } on PlanningError {
      if (state.hasValue) _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != id) i]));
      rethrow;
    }
  }

  /// Stale: the partner changed it first — adopt theirs and rethrow so the
  /// UI can say so. Not found: drop it.
  ///
  /// [details], when given, shows on the row at once and is sent as a diff
  /// against the item's current details; any other refusal puts the row back.
  Future<void> updateItem(String blockId, PlanningItem item,
      {required String text,
      String? section,
      String? assignedTo,
      DateTime? dueDate,
      PlanningItemDetails? details}) async {
    final op = EditItemOp(
        opId: _uuid.v4(), relationshipId: arg.relationshipId, entryId: arg.entryId, blockId: blockId,
        itemId: item.id, baseVersion: item.version, text: text, section: section, assignedTo: assignedTo,
        dueDate: dueDate, detailsJson: details == null ? const {} : details.diffJson(item.details));
    // Offline (or behind older queued changes): saved locally and replayed;
    // a clash on replay is the user's to settle (planningItemConflictsProvider).
    Future<void> queue() async {
      _set(_withItem(_current, blockId, _applyEdit(item, op)));
      try {
        await _outbox.enqueueEdit(op);
      } on OutboxFullException {
        if (state.hasValue) _set(_withItem(_current, blockId, item));
        rethrow;
      }
      unawaited(_outbox.replay().then((r) {
        if (_alive && (r.sent > 0 || r.dropped.isNotEmpty)) ref.invalidateSelf();
      }));
    }

    if (details != null) {
      _set(_withItem(_current, blockId,
          item.copyWith(text: text, section: section, assignedTo: assignedTo, details: details)));
    }
    if (await _outbox.hasPendingFor(arg.entryId)) return queue();
    try {
      final saved = await _repo.updateItem(
          id: item.id,
          version: item.version,
          text: text,
          section: section,
          assignedTo: assignedTo,
          dueDate: dueDate,
          details: details,
          base: item.details);
      _set(_withItem(_current, blockId, saved));
      if (_groceriesFeedBudget(blockId)) unawaited(_refreshComputedQuietly());
    } on PlanningNetwork {
      if (state.hasValue) await queue();
    } on PlanningStaleVersion catch (e) {
      _set(_withItem(_current, blockId, PlanningItem.fromJson(e.current)));
      rethrow;
    } on PlanningNotFound {
      _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != item.id) i]));
      rethrow;
    } on PlanningError {
      if (details != null && state.hasValue) _set(_withItem(_current, blockId, item));
      rethrow;
    }
  }

  /// Runs [call] with [optimistic] showing on the row; the server's item
  /// replaces it, a stale item is adopted, any other refusal restores [item].
  Future<void> _itemAction(
      String blockId, PlanningItem item, PlanningItem optimistic, Future<PlanningItem> Function() call) async {
    _set(_withItem(_current, blockId, optimistic));
    try {
      final saved = await call();
      if (state.hasValue) _set(_withItem(_current, blockId, saved));
    } on PlanningStaleVersion catch (e) {
      if (state.hasValue) _set(_withItem(_current, blockId, PlanningItem.fromJson(e.current)));
      rethrow;
    } on PlanningNotFound {
      if (state.hasValue) _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != item.id) i]));
      rethrow;
    } on PlanningError {
      if (state.hasValue) _set(_withItem(_current, blockId, item));
      rethrow;
    }
  }

  Future<void> askItem(String blockId, PlanningItem item) {
    final me = ref.read(planningCurrentUserIdProvider);
    return _itemAction(blockId, item, item.copyWith(askedBy: me, askState: PlanningAskState.pending),
        () => _repo.askItem(item.id, item.version));
  }

  /// Accepting takes the item on (asked-by cleared, assigned to me); declining
  /// sends it back with [note].
  Future<void> answerAsk(String blockId, PlanningItem item, {required bool accept, String? note}) {
    final me = ref.read(planningCurrentUserIdProvider);
    final optimistic = accept
        ? item.copyWith(clearAsk: true, assignedTo: me)
        : item.copyWith(askState: PlanningAskState.returned, askNote: note);
    return _itemAction(blockId, item, optimistic,
        () => _repo.answerAsk(item.id, item.version, accept: accept, note: note));
  }

  Future<void> setCheer(String blockId, PlanningItem item, bool on) {
    final me = ref.read(planningCurrentUserIdProvider);
    final others = [for (final u in item.cheeredBy) if (u != me) u];
    return _itemAction(blockId, item, item.copyWith(cheeredBy: on ? [...others, if (me != null) me] : others),
        () => _repo.setCheer(item.id, on));
  }

  // ---- wishes (Round 2) ----

  /// Totals (the Wishlist's and a Budget following it) are worked out by
  /// the server per person; only those figures are taken from a re-read, so
  /// rows on screen never flicker back. A failed re-read is quiet.
  Future<void> _refreshWishTotals() async {
    try {
      final fresh = await _repo.getEntry(arg.entryId);
      if (!_alive || !state.hasValue) return;
      final computed = {for (final b in fresh.blocks) b.id: b.computed};
      _set(_withBlocks(_current, [
        for (final b in _current.blocks) computed.containsKey(b.id) ? b.copyWith(computed: computed[b.id]) : b
      ]));
    } catch (_) {}
  }

  PlanningBlock _blockById(String blockId) => _current.blocks.firstWhere((b) => b.id == blockId);

  PlanningEntryDetail _withIdeas(
          PlanningEntryDetail d, String blockId, List<PlanningWishIdea> Function(List<PlanningWishIdea>) f) =>
      _withBlocks(d, [for (final x in d.blocks) x.id == blockId ? x.copyWith(ideas: f(x.ideas)) : x]);

  /// Adds one of my wishes ([existing] null; pass the same [id] on a retry)
  /// or edits one. A new or changed address asks the server for its preview.
  /// Wishes need a connection (no offline queue).
  Future<PlanningItem> saveWish(String blockId,
      {PlanningItem? existing, String? id, required Map<String, dynamic> fields}) async {
    final block = _blockById(blockId);
    final wishId = existing?.id ?? id ?? _uuid.v4();
    try {
      final saved = await _repo.saveWish(
        id: wishId,
        blockId: blockId,
        version: existing?.version,
        fields: fields,
        afterId: existing == null && block.items.isNotEmpty ? block.items.last.id : null,
      );
      if (_alive && state.hasValue) {
        _set(_blockById(blockId).items.any((i) => i.id == saved.id)
            ? _withItem(_current, blockId, saved)
            : _withBlockItems(_current, blockId, (items) => [...items, saved]));
      }
      final url = saved.url;
      if (url != null && (existing == null || existing.url != url || !(saved.linkPreview?.isOk ?? false))) {
        unawaited(_media.requestWishPreview(saved.id).then((_) {}, onError: (Object _) {}));
      }
      if (fields.containsKey('amount_minor')) await _refreshWishTotals();
      return saved;
    } on PlanningStaleVersion catch (e) {
      if (state.hasValue) _set(_withItem(_current, blockId, PlanningItem.fromJson(e.current)));
      rethrow;
    } on PlanningNotFound {
      if (existing != null && state.hasValue) {
        _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != existing.id) i]));
      }
      rethrow;
    }
  }

  /// Bills v2: tops up a prepaid line. Online only (a payment is a fact
  /// worth confirming); the line shows the server's answer.
  ///
  /// When an answer never came (no connection), the same top-up tried again
  /// reuses its op id, so the server keeps it once (review minor 5).
  Future<void> addTopup(String blockId, PlanningItem item, {required int amountMinor, required String? paidBy}) async {
    final last = _topupRetry[item.id];
    final opId = last != null && last.amount == amountMinor && last.paidBy == paidBy ? last.opId : _uuid.v4();
    _topupRetry[item.id] = (amount: amountMinor, paidBy: paidBy, opId: opId);
    try {
      await _itemAction(blockId, item, item,
          () => _repo.addTopup(id: item.id, amountMinor: amountMinor, paidBy: paidBy, opId: opId));
      _topupRetry.remove(item.id);
    } on PlanningNetwork {
      rethrow; // kept: it may have landed
    } catch (_) {
      _topupRetry.remove(item.id);
      rethrow;
    }
  }

  /// Top-ups sent with no answer, by line: what was sent and its op id.
  final _topupRetry = <String, ({int amount, String? paidBy, String opId})>{};

  /// "Move to my wishes / {partner}'s wishes" for a wish still to sort.
  Future<void> setWishOwner(String blockId, PlanningItem item, String owner) =>
      _itemAction(blockId, item, item, () => _repo.setWishOwner(item.id, item.version, owner));

  /// The wish goes at once; a refusal puts it back.
  Future<void> deleteWish(String blockId, PlanningItem item) async {
    final before = _current;
    _set(_withBlockItems(before, blockId, (items) => [for (final i in items) if (i.id != item.id) i]));
    try {
      await _repo.deleteWish(item.id);
    } on PlanningNotFound {
      return; // already gone
    } catch (_) {
      if (_alive && state.hasValue) _set(_withBlockItems(_current, blockId, (_) => before.blocks.firstWhere((b) => b.id == blockId).items));
      rethrow;
    }
    await _refreshWishTotals();
  }

  /// "I'll get this" / "Not getting it after all". Only the caller's own
  /// claim exists in the app; totals follow.
  Future<void> claimWish(String blockId, PlanningItem item, bool on) async {
    await _itemAction(blockId, item, item.copyWith(claimedByMe: on), () => _repo.claimWish(item.id, on));
    await _refreshWishTotals();
  }

  Future<void> giveWish(String blockId, PlanningItem item) =>
      _itemAction(blockId, item, item.copyWith(wishGivenAt: DateTime.now()), () => _repo.giveWish(item.id));

  /// "I got it" (owner 2026-12-07) on my own wish or one to sort, or "Not
  /// yet" to undo. Shows at once; a refusal (a gift already given) undoes it.
  Future<void> setWishGot(String blockId, PlanningItem item, bool on) => _itemAction(
        blockId,
        item,
        item.copyWith(wishGotSelf: on, wishGivenAt: on ? DateTime.now() : null, clearGiven: !on),
        () => _repo.setWishGot(item.id, on),
      );

  /// Adds ([existing] null) or edits one of my private ideas.
  Future<PlanningWishIdea> saveWishIdea(String blockId,
      {PlanningWishIdea? existing, String? id, required Map<String, dynamic> fields}) async {
    final saved = await _repo.saveWishIdea(
        id: existing?.id ?? id ?? _uuid.v4(), blockId: blockId, version: existing?.version, fields: fields);
    if (_alive && state.hasValue) {
      _set(_withIdeas(_current, blockId, (ideas) => ideas.any((d) => d.id == saved.id)
          ? [for (final d in ideas) d.id == saved.id ? saved : d]
          : [...ideas, saved]));
    }
    await _refreshWishTotals();
    return saved;
  }

  Future<void> deleteWishIdea(String blockId, PlanningWishIdea idea) async {
    final before = _blockById(blockId).ideas;
    _set(_withIdeas(_current, blockId, (ideas) => [for (final d in ideas) if (d.id != idea.id) d]));
    try {
      await _repo.deleteWishIdea(idea.id);
    } on PlanningNotFound {
      return;
    } catch (_) {
      if (_alive && state.hasValue) _set(_withIdeas(_current, blockId, (_) => before));
      rethrow;
    }
    await _refreshWishTotals();
  }

  // ---- groceries (Round 3) ----

  /// "I'm at the shop": starts or joins the list's trip.
  Future<PlanningShopTrip> startShop(String blockId) async {
    final trip = await _repo.startShopTrip(blockId);
    if (_alive && state.hasValue) {
      _set(_withBlocks(_current, [for (final x in _current.blocks) x.id == blockId ? x.copyWith(shopTrip: trip) : x]));
    }
    return trip;
  }

  /// "Done shopping": ends the trip; with [log], the total becomes a shared
  /// expense line. With no open trip (started offline), or a trip that had
  /// already ended unlogged, the total is still logged, once per [logId],
  /// paid by the trip's shopper when known. Answers what was really logged
  /// (null when there was no trip and nothing to log).
  Future<PlanningShopResult?> endShop(
    String blockId, {
    int? totalMinor,
    required bool log,
    required String logId,
  }) async {
    final trip = _blockById(blockId).shopTrip;
    PlanningShopResult? result;
    if (trip != null) {
      result = await _repo.endShopTrip(tripId: trip.id, totalMinor: totalMinor, log: log);
      if (_alive && state.hasValue) {
        _set(_withBlocks(_current, [for (final x in _current.blocks) x.id == blockId ? x.copyWith(clearShopTrip: true) : x]));
      }
    }
    if (log && totalMinor != null && !(result?.logged ?? false)) {
      result = await _repo.logShopTotal(
        blockId: blockId,
        totalMinor: totalMinor,
        itemId: logId,
        paidBy: trip?.shopper,
      );
    }
    if (_alive && state.hasValue && (result?.logged ?? false) && result!.expenseEntryId == arg.entryId) {
      await _refreshComputedQuietly();
    }
    return result;
  }

  Future<void> dismissWishNotice(String blockId, String noticeId) async {
    final before = _blockById(blockId).wishNotices;
    _set(_withBlocks(_current, [
      for (final x in _current.blocks)
        x.id == blockId ? x.copyWith(wishNotices: [for (final n in x.wishNotices) if (n.id != noticeId) n]) : x
    ]));
    try {
      await _repo.dismissWishNotice(noticeId);
    } on PlanningNotFound {
      return;
    } catch (_) {
      if (_alive && state.hasValue) {
        _set(_withBlocks(_current, [for (final x in _current.blocks) x.id == blockId ? x.copyWith(wishNotices: before) : x]));
      }
      rethrow;
    }
  }

  /// Puts [item] right after [afterId] (first when null) at once; the server's
  /// row (its new sort key) replaces the local one, a refusal puts the list back.
  Future<void> moveItem(String blockId, PlanningItem item, String? afterId) async {
    final before = _current;
    _set(_withBlockItems(before, blockId, (items) => _placed(items, item, afterId)));
    final op = MoveItemOp(opId: _uuid.v4(), relationshipId: arg.relationshipId, entryId: arg.entryId,
        blockId: blockId, itemId: item.id, afterId: afterId);
    if (await _outbox.hasPendingFor(arg.entryId)) {
      await _queue(op, () => _set(before));
      return;
    }
    try {
      final saved = await _repo.moveItem(item.id, afterId: afterId);
      if (state.hasValue) {
        _set(_withBlockItems(_current, blockId,
            (items) => [for (final i in items) i.id == item.id ? saved : i]));
      }
    } on PlanningNetwork {
      if (state.hasValue) await _queue(op, () => _set(before));
    } on PlanningError {
      if (state.hasValue) _set(before);
      rethrow;
    }
  }

  /// Nothing shows locally: the reminder is the server's to hold back.
  Future<void> snoozeReminder(String itemId, DateTime until) => _repo.snoozeReminder(itemId, until);

  Future<void> setActivityMuted(bool muted) async {
    final before = _current;
    _set(before.copyWith(activityMuted: muted));
    try {
      await _repo.setActivityMuted(arg.entryId, muted);
    } on PlanningError {
      if (state.hasValue) _set(_current.copyWith(activityMuted: before.activityMuted));
      rethrow;
    }
  }

  Future<void> deleteItem(String blockId, String itemId) async {
    final before = _current;
    _set(_withBlockItems(before, blockId, (items) => [for (final i in items) if (i.id != itemId) i]));
    final op = DeleteItemOp(opId: _uuid.v4(), relationshipId: arg.relationshipId, entryId: arg.entryId,
        blockId: blockId, itemId: itemId);
    if (await _outbox.hasPendingFor(arg.entryId)) {
      await _queue(op, () => _set(before));
      return;
    }
    try {
      await _repo.deleteItem(itemId);
    } on PlanningNetwork {
      if (state.hasValue) await _queue(op, () => _set(before));
      return;
    } on PlanningError {
      _set(before);
      rethrow;
    }
    if (_feedsBudget(blockId)) await _refreshComputedQuietly();
    _refreshProgress();
  }

  Future<void> restoreItem(String blockId, String itemId, {required int index}) async {
    // Undo of a delete still queued offline: take it back out; the server
    // never lost the item.
    if (await _outbox.removeWhere((o) => o is DeleteItemOp && o.itemId == itemId)) {
      ref.invalidateSelf();
      return;
    }
    final restored = await _repo.restoreItem(itemId);
    _set(_withBlockItems(_current, blockId, (items) {
      final list = [for (final i in items) if (i.id != itemId) i];
      list.insert(index.clamp(0, list.length), restored);
      return list;
    }));
    if (_feedsBudget(blockId)) await _refreshComputedQuietly();
  }

  // ---- blocks ----

  PlanningMediaGateway get _media => ref.read(planningMediaGatewayProvider);

  static Map<String, dynamic> _defaultPayload(PlanningBlockType type) => switch (type) {
        PlanningBlockType.text => {
            'delta': [{'insert': '\n'}]
          },
        PlanningBlockType.table => {
            'columns': [
              {'key': 'c0', 'label': 'Item', 'type': 'text'},
              {'key': 'c1', 'label': 'Notes', 'type': 'text'},
            ]
          },
        _ => <String, dynamic>{},
      };

  /// Link and Place need their [payload] (url / name) from the caller.
  /// Adds a block after [afterId] (where the cursor is), or at the end.
  Future<PlanningBlock> addBlock(PlanningBlockType type, {Map<String, dynamic>? payload, String? afterId}) async {
    final blocks = _current.blocks;
    // A countdown starts at the top (owner 2026-12-06); the couple can move
    // it after. Everything else goes where it was added.
    var after = type == PlanningBlockType.countdown
        ? null
        : afterId ?? (blocks.isEmpty ? null : blocks.last.id);
    // A goal's "Why this matters to us" stays last (owner 2026-12-06): a
    // block added after it, while it is last, goes just above it. Once the
    // couple moves it up, blocks go where they're added.
    if (after != null && blocks.isNotEmpty && blocks.last.id == after && planningIsWhyLine(blocks.last)) {
      after = blocks.length < 2 ? null : blocks[blocks.length - 2].id;
    }
    final block = await _repo.addBlock(
      id: _uuid.v4(),
      entryId: arg.entryId,
      type: type,
      payload: _linkToOnly(type, payload ?? _defaultPayload(type), blocks),
      afterId: after,
    );
    if (_alive && state.hasValue) {
      final list = [for (final b in _current.blocks) if (b.id != block.id) b];
      final i = after == null ? -1 : list.indexWhere((b) => b.id == after);
      list.insert(after == null ? 0 : (i < 0 ? list.length : i + 1), block);
      _set(_withBlocks(_current, list));
    }
    if (type == PlanningBlockType.link) _askForPreview(block.id);
    return block;
  }

  /// A new budget, countdown or checklist progress follows the plan's only
  /// candidate (Expenses block or money table / dated Date block /
  /// checklist), so adding another later never moves it. With several, or
  /// none, it is left for the couple to choose (or the server's default).
  static Map<String, dynamic> _linkToOnly(
      PlanningBlockType type, Map<String, dynamic> payload, List<PlanningBlock> blocks) {
    String? only(bool Function(PlanningBlock) fits) {
      final c = [for (final b in blocks) if (fits(b)) b];
      return c.length == 1 ? c.single.id : null;
    }

    final (key, id) = switch (type) {
      PlanningBlockType.budget => ('source_block_id', only(isBudgetSource)),
      PlanningBlockType.countdown =>
        ('date_block_id', only((b) => b.type == PlanningBlockType.date && b.dateStart != null)),
      PlanningBlockType.progress when payload['mode'] == 'checklist' =>
        ('checklist_block_id', only((b) => b.type == PlanningBlockType.checklist)),
      _ => ('', null),
    };
    if (id == null || payload.containsKey(key)) return payload;
    return {...payload, key: id};
  }

  /// Inserting into the middle of a paragraph, as a word processor does:
  /// the text block keeps what came before the cursor, the new block goes
  /// next, and what came after the cursor follows in a new text block.
  Future<PlanningBlock> insertAtCursor(
    PlanningBlockType type, {
    required String textBlockId,
    required int version,
    required List<Map<String, dynamic>> before,
    required List<Map<String, dynamic>> after,
    Map<String, dynamic>? payload,
  }) async {
    final cut = await saveText(textBlockId, version, before);
    if (cut is! TextSaved) throw const PlanningStaleVersion({});
    final inserted = await addBlock(type, payload: payload, afterId: textBlockId);
    await addBlock(PlanningBlockType.text, payload: {'delta': after}, afterId: inserted.id);
    return inserted;
  }

  void _askForPreview(String blockId) =>
      unawaited(_media.requestLinkPreview(blockId).then((_) {}, onError: (Object _) {}));

  /// Title, table columns, link url/label, place. Stale: adopt theirs and
  /// rethrow so the UI can say so.
  Future<void> updateBlockPayload(PlanningBlock block, Map<String, dynamic> payload) async {
    try {
      final saved = await _repo.updateBlock(
          id: block.id, version: block.version, payload: payload, dateStart: block.dateStart, dateEnd: block.dateEnd);
      if (_alive && state.hasValue) _set(_withBlock(_current, saved));
      // A table's columns decide what a budget following it counts.
      if (block.type == PlanningBlockType.table && _alive && state.hasValue && _hasBudget) {
        await _refreshComputedQuietly();
      }
      // A new address needs a preview; so does one whose preview never came
      // (a site that failed before can work now).
      if (block.type == PlanningBlockType.link &&
          (payload['url'] != block.linkUrl || !(block.linkPreview?.isOk ?? false))) {
        _askForPreview(block.id);
      }
    } on PlanningStaleVersion catch (e) {
      _set(_withBlock(_current, PlanningBlock.fromJson(e.current)));
      rethrow;
    }
  }

  /// Budget or numeric Progress target.
  Future<void> setTarget(PlanningBlock block, int? targetMinor, String? currency) async {
    try {
      final saved = await _repo.updateBlockTarget(
          id: block.id, version: block.version, targetMinor: targetMinor, currency: currency);
      _set(_withBlock(_current, saved));
    } on PlanningStaleVersion catch (e) {
      _set(_withBlock(_current, PlanningBlock.fromJson(e.current)));
      rethrow;
    }
  }

  // ---- goals (Round 5) ----

  /// One habit mark: today, or [day] (up to 6 days back). The server allows
  /// one a day for the couple; a taken day throws PlanningHabitDayTaken.
  Future<PlanningItem> markHabit(String blockId, {DateTime? day}) => saveRichItem(blockId, fields: {
        if (day != null)
          'day': '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-'
              '${day.day.toString().padLeft(2, '0')}',
      });

  /// My "How's it going?" line for this week; the plan is re-read so the
  /// story shows it.
  Future<void> saveGoalCheckin(String blockId, {required String line, required PlanningFeeling feeling}) async {
    await _repo.saveGoalCheckin(blockId, line: line, feeling: feeling);
    await _refreshComputedQuietly();
  }

  Future<void> deleteGoalCheckin(String id) async {
    await _repo.deleteGoalCheckin(id);
    await _refreshComputedQuietly();
  }

  /// I've seen this goal's celebration. A nicety: a failure shows nothing
  /// (it celebrates again on the next open).
  Future<void> markCelebrationSeen() async {
    try {
      await _repo.markCelebrationSeen(arg.entryId);
    } catch (_) {}
  }

  /// Re-reads the plan so server-computed figures (budget spent, split
  /// balances) follow an expense change.
  Future<void> _refreshComputed() async {
    final fresh = await _repo.getEntry(arg.entryId);
    final pending = [for (final op in await _outbox.pending()) if (op.entryId == arg.entryId) op];
    if (_alive) _set(_overlay(fresh, pending));
  }

  /// Checklist ticks move checklist-mode Progress; re-read it in the
  /// background. Only the server-computed figures are taken from the
  /// re-read: items keep their on-screen state, so a tick made while the
  /// re-read was in flight never flickers back.
  void _refreshProgress() {
    if (!state.hasValue || !_current.blocks.any((b) => b.type == PlanningBlockType.progress)) return;
    unawaited(_repo.getEntry(arg.entryId).then((fresh) {
      if (!_alive || !state.hasValue) return;
      final computed = {for (final b in fresh.blocks) b.id: b.computed};
      final next = _withBlocks(_current, [
        for (final b in _current.blocks) computed.containsKey(b.id) ? b.copyWith(computed: computed[b.id]) : b
      ]);
      // Round 5: a tick that reached a goal brings its celebration with it.
      final reached = fresh.entry.celebratedAt != _current.entry.celebratedAt ||
          fresh.entry.celebrationSeen != _current.entry.celebrationSeen;
      _set(reached ? next.copyWith(entry: fresh.entry) : next);
    }, onError: (Object _) {}));
  }

  /// After a save that already succeeded: a failed re-read must not make
  /// the save look failed (the change signal re-reads again anyway).
  Future<void> _refreshComputedQuietly() async {
    try {
      await _refreshComputed();
    } catch (_) {}
  }

  /// Expense lines (budgets and split balances) always; table cells only
  /// when a budget could be counting them.
  bool _feedsBudget(String blockId) => _current.blocks.any((b) =>
      b.id == blockId &&
      (b.type == PlanningBlockType.expenses ||
          ((b.type == PlanningBlockType.table || b.type == PlanningBlockType.wishlist || b.isGroceries) &&
              _hasBudget)));

  /// A shopping list a budget could be counting (its Estimated total).
  bool _groceriesFeedBudget(String blockId) =>
      _hasBudget && _current.blocks.any((b) => b.id == blockId && b.isGroceries);

  bool get _hasBudget => _current.blocks.any((b) => b.type == PlanningBlockType.budget);

  /// What a budget can count: Expenses blocks, tables with a money column,
  /// and Wishlists (the viewer's own gifts and ideas).
  static bool isBudgetSource(PlanningBlock b) =>
      b.type == PlanningBlockType.expenses ||
      b.type == PlanningBlockType.wishlist ||
      b.isGroceries ||
      (b.type == PlanningBlockType.table && b.columns.any((c) => c.type == PlanningColumnType.money));

  /// Table rows, expense lines, poll options, contributions. Creates when
  /// [existing] is null. Pass the same [id] when retrying a create so the
  /// server's idempotent create can't save it twice. A create goes after
  /// [after] when given (Round 7: an itinerary day), else at the end.
  Future<PlanningItem> saveRichItem(String blockId,
      {PlanningItem? existing, String? id, String? after, required Map<String, dynamic> fields}) async {
    final block = _current.blocks.firstWhere((b) => b.id == blockId);
    final itemId = existing?.id ?? id ?? _uuid.v4();
    final afterId = existing != null
        ? null
        : after != null && block.items.any((i) => i.id == after)
            ? after
            : block.items.isNotEmpty
                ? block.items.last.id
                : null;
    // Where a new row shows until the next fetch: after [afterId].
    List<PlanningItem> placed(List<PlanningItem> items, PlanningItem row) {
      final rest = [for (final i in items) if (i.id != row.id) i];
      final at = rest.indexWhere((i) => i.id == afterId);
      return at < 0 ? [...rest, row] : [...rest.take(at + 1), row, ...rest.skip(at + 1)];
    }
    // Expense lines also save offline (Round 1), and so do contacts
    // (Contacts phase 2, as checklist items); other rich rows need a connection.
    final offline = block.type == PlanningBlockType.expenses || block.type == PlanningBlockType.contacts;
    Future<PlanningItem> queue() async {
      final local = _richItem(itemId, existing, fields);
      final before = _current;
      _set(existing == null
          ? _withBlockItems(before, blockId, (items) => placed(items, local))
          : _withItem(before, blockId, local));
      await _queue(
          SaveRichItemOp(opId: _uuid.v4(), relationshipId: arg.relationshipId, entryId: arg.entryId,
              blockId: blockId, itemId: itemId, baseVersion: existing?.version, afterId: afterId, fieldsJson: fields),
          () => _set(before));
      return local;
    }

    if (offline && await _outbox.hasPendingFor(arg.entryId)) return queue();
    try {
      final saved = await _repo.saveRichItem(
        id: itemId,
        blockId: blockId,
        version: existing?.version,
        fields: fields,
        afterId: afterId,
      );
      _set(existing == null && !block.items.any((i) => i.id == saved.id)
          ? _withBlockItems(_current, blockId, (items) => placed(items, saved))
          : _withItem(_current, blockId, saved));
      if (block.type == PlanningBlockType.expenses ||
          block.type == PlanningBlockType.progress ||
          (block.type == PlanningBlockType.table && _hasBudget)) {
        await _refreshComputedQuietly();
      }
      return saved;
    } on PlanningNetwork {
      if (offline && state.hasValue) return queue();
      rethrow;
    } on PlanningStaleVersion catch (e) {
      _set(_withItem(_current, blockId, PlanningItem.fromJson(e.current)));
      rethrow;
    } on PlanningNotFound {
      if (existing != null) {
        _set(_withBlockItems(_current, blockId, (items) => [for (final i in items) if (i.id != existing.id) i]));
      }
      rethrow;
    }
  }

  // ---- pick lists (Round 6) ----

  /// Hearts [item] (or takes the heart back), privately. Only that row's
  /// heart state changes on screen; nothing else is refetched. Hearts need
  /// a connection: on failure the row reverts and the error is rethrown.
  Future<PlanningLikeState> setLike(String blockId, PlanningItem item, bool on) async {
    _set(_withItem(_current, blockId,
        item.withLike(likedByMe: on, matched: on && item.matched, matchedAt: item.matchedAt)));
    try {
      final r = await _repo.setLike(item.id, on);
      if (_alive && state.hasValue) {
        final now = _blockById(blockId).items.where((i) => i.id == item.id).firstOrNull ?? item;
        _set(_withItem(_current, blockId,
            now.withLike(likedByMe: r.likedByMe, matched: r.matched, matchedAt: r.matchedAt)));
      }
      return r;
    } catch (_) {
      if (_alive && state.hasValue) {
        final now = _blockById(blockId).items.where((i) => i.id == item.id).firstOrNull;
        if (now != null) {
          _set(_withItem(_current, blockId,
              now.withLike(likedByMe: item.likedByMe, matched: item.matched, matchedAt: item.matchedAt)));
        }
      }
      rethrow;
    }
  }

  /// Adds ([existing] null) or edits a pick list row. Pass the same [id]
  /// when retrying an add. A label already there throws [PlanningPickDuplicate].
  /// [url] (Date nights v2, an idea's link): '' clears it; a new link
  /// asks for its preview, as a wish's does.
  Future<PlanningItem> savePick(String blockId,
      {PlanningItem? existing, String? id, required String label, String? note, String? url}) async {
    final saved = await saveRichItem(blockId, existing: existing, id: id, fields: {
      'label': label,
      if (note != null) 'note': note,
      if (url != null) 'url': url.isEmpty ? null : url,
    });
    final link = saved.url;
    if (url != null && link != null && (existing?.url != link || !(saved.linkPreview?.isOk ?? false))) {
      unawaited(_media.requestWishPreview(saved.id).then((_) {}, onError: (Object _) {}));
    }
    return saved;
  }

  // ---- contacts (Contacts phase 2) ----

  /// Adds ([existing] null) or edits a Contacts block's person. Pass the
  /// same [id] when retrying an add. Saves offline like a checklist item:
  /// the row shows at once and the outbox sends it later. [card] is saved
  /// normalized; an invalid card is refused here as the server would.
  Future<PlanningItem> saveContact(String blockId, {PlanningItem? existing, String? id, required ContactCard card}) {
    final normalized = card.normalized();
    if (!normalized.isValid) return Future.error(const PlanningInvalidInput('contact'));
    return saveRichItem(blockId, existing: existing, id: id, fields: {'contact': normalized.toJson()});
  }

  // ---- photos ----

  /// [jpeg] is already prepared (re-encoded, EXIF stripped) by the caller.
  Future<void> addPhoto(String blockId, Uint8List jpeg) async {
    final path = '${arg.relationshipId}/${arg.entryId}/${_uuid.v4()}.jpg';
    await _media.uploadJpeg(path, jpeg);
    final saved = await _repo.addPhoto(blockId, path);
    if (_alive && state.hasValue) _set(_withBlock(_current, saved));
  }

  /// A video (102700): its poster first, then the video, then the block
  /// lists it, so no one ever sees a video without its picture.
  Future<void> addVideo(String blockId, PlanningPreparedVideo video) async {
    final stem = '${arg.relationshipId}/${arg.entryId}/${_uuid.v4()}';
    try {
      await _media.uploadJpeg('$stem.jpg', video.poster);
      await _media.uploadVideo('$stem.mp4', video.file);
    } finally {
      // The compressed copy (up to 25 MB) is the phone's own temp file; an
      // unlink, so done at once.
      try {
        video.file.deleteSync();
      } catch (_) {}
    }
    final saved = await _repo.addVideo(blockId, '$stem.mp4',
        durationMs: video.durationMs, width: video.width, height: video.height);
    if (_alive && state.hasValue) _set(_withBlock(_current, saved));
  }

  /// A photo from a web address (owner 2026-12-07): the server fetches,
  /// stores and adds it; the saved block replaces ours.
  Future<void> addPhotoFromLink(String blockId, String url) async {
    final saved = PlanningBlock.fromJson(await _media.addPhotoFromLink(blockId, url));
    if (_alive && state.hasValue) _set(_withBlock(_current, saved));
  }

  Future<void> removePhoto(String blockId, String path) async {
    final saved = await _repo.removePhoto(blockId, path);
    if (_alive && state.hasValue) _set(_withBlock(_current, saved));
  }

  // ---- date poll ----

  /// Optimistic "works for me"; the server's poll replaces it.
  Future<void> vote(String blockId, PlanningItem option, bool works) async {
    final me = ref.read(planningCurrentUserIdProvider);
    final votes = [for (final v in option.votes) if (v != me) v, if (works && me != null) me];
    _set(_withItem(_current, blockId, option.withVotes(votes)));
    try {
      final saved = await _repo.votePoll(option.id, vote: works);
      if (_alive && state.hasValue) _set(_withBlock(_current, saved));
    } on PlanningError {
      if (state.hasValue) _set(_withItem(_current, blockId, option));
      rethrow;
    }
  }

  Future<void> addPollOption(String blockId, DateTime start, DateTime? end) => saveRichItem(blockId, fields: {
        'date_start': planningYmd(start),
        if (end != null && end != start) 'date_end': planningYmd(end),
      });

  /// The poll becomes a Date block; countdowns that follow the plan's date
  /// change with it, so the plan is re-read.
  Future<void> lockPoll(String blockId, String optionId) async {
    final saved = await _repo.lockPoll(blockId, optionId);
    if (!_alive || !state.hasValue) return;
    _set(_withBlock(_current, saved));
    await _refreshComputedQuietly();
  }

  // ---- split ----

  Future<void> setSplit(bool enabled) async {
    final e = await _repo.setEntrySplit(arg.entryId, enabled: enabled);
    if (_alive && state.hasValue) _set(_current.copyWith(entry: e));
  }

  Future<void> settleSplit() async {
    final e = await _repo.settleSplit(arg.entryId);
    if (_alive && state.hasValue) _set(_current.copyWith(entry: e));
  }

  Future<void> deleteBlock(String blockId) async {
    final before = _current;
    _set(_withBlocks(before, [for (final b in before.blocks) if (b.id != blockId) b]));
    try {
      await _repo.deleteBlock(blockId);
    } on PlanningError {
      _set(before);
      rethrow;
    }
    // A budget following it falls back to all expenses.
    final gone = before.blocks.where((b) => b.id == blockId).firstOrNull;
    if (gone != null && isBudgetSource(gone) && _hasBudget) await _refreshComputedQuietly();
  }

  Future<void> restoreBlock(String blockId, {required int index}) async {
    final restored = await _repo.restoreBlock(blockId);
    final list = [for (final b in _current.blocks) if (b.id != blockId) b];
    list.insert(index.clamp(0, list.length), restored);
    _set(_withBlocks(_current, list));
    if (isBudgetSource(restored) && _hasBudget) await _refreshComputedQuietly();
  }

  /// [newIndex] is the block's index after the move.
  Future<void> moveBlock(String blockId, int newIndex) async {
    final before = _current;
    final list = [...before.blocks];
    final moving = list.firstWhere((b) => b.id == blockId);
    list.remove(moving);
    final at = newIndex.clamp(0, list.length);
    list.insert(at, moving);
    _set(_withBlocks(before, list));
    try {
      await _repo.moveBlock(blockId, afterId: at == 0 ? null : list[at - 1].id);
    } on PlanningError {
      _set(before);
      rethrow;
    }
  }

  /// [payload]: with the dates (a countdown that stops following a Date
  /// block); the block's own otherwise.
  Future<void> setDate(PlanningBlock block, DateTime? start, DateTime? end, {Map<String, dynamic>? payload}) async {
    try {
      final saved = await _repo.updateBlock(
          id: block.id, version: block.version, payload: payload ?? block.payload, dateStart: start, dateEnd: end);
      _set(_withBlock(_current, saved));
      // A countdown following this date counts to it now (worked out on the server).
      if (block.type == PlanningBlockType.date && _current.blocks.any((b) => b.type == PlanningBlockType.countdown)) {
        await _refreshComputedQuietly();
      }
    } on PlanningStaleVersion catch (e) {
      _set(_withBlock(_current, PlanningBlock.fromJson(e.current)));
      rethrow;
    }
  }

  Future<TextSaveResult> saveText(String blockId, int version, List<Map<String, dynamic>> ops) async {
    try {
      final saved = await _repo.updateBlock(id: blockId, version: version, payload: {'delta': ops});
      _set(_withBlock(_current, saved));
      return TextSaved(saved);
    } on PlanningStaleVersion catch (e) {
      final theirs = PlanningBlock.fromJson(e.current);
      _set(_withBlock(_current, theirs));
      return TextConflict(theirs);
    } on PlanningNotFound {
      _set(_withBlocks(_current, [for (final b in _current.blocks) if (b.id != blockId) b]));
      return const TextGone();
    }
  }

  // ---- entry ----

  Future<void> rename(String title) async {
    final e = await _repo.updateEntry(id: arg.entryId, title: title, status: _current.entry.status);
    _set(_current.copyWith(entry: e));
  }

  /// Events: the kind of day (the cover's look follows it).
  Future<void> setEventType(String type) async {
    final d = await _repo.setEventType(arg.entryId, type);
    _set(_current.copyWith(entry: d.entry));
  }

  Future<void> setStatus(String status) async {
    final e = await _repo.updateEntry(id: arg.entryId, title: _current.entry.title, status: status);
    _set(_current.copyWith(entry: e));
  }

  /// Puts the plan away gently, then reads it back (the server returns
  /// nothing).
  Future<void> putAway() async {
    await _repo.putEntryAway(arg.entryId);
    _set(await _repo.getEntry(arg.entryId));
  }
}

final planningEntryProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningEntryController, PlanningEntryDetail, PlanningEntryArgs>(PlanningEntryController.new);

/// A goal's history for its chart (Round 5). [stamp] changes whenever the
/// goal moves (version and computed figures), so the chart re-reads.
final planningProgressHistoryProvider = FutureProvider.autoDispose
    .family<PlanningProgressHistory, ({String blockId, String stamp})>(
  (ref, key) => ref.read(planningRepositoryProvider).progressHistory(key.blockId),
);

/// The [planningProgressHistoryProvider] stamp for [block].
String planningProgressStamp(PlanningBlock block) {
  final c = block.computed;
  return '${block.version}:${c['current']}:${c['done']}:${c['total']}:${block.targetMinor}:${block.items.length}';
}

// ---- Round 7: Date nights -------------------------------------------------

typedef PlanningDateNightsArgs = ({String relationshipId, String categoryId});

/// The Date nights category's ideas bank (made on the first read) and
/// whether the couple have a match. Refetches on the change signal.
final planningDateNightsProvider =
    FutureProvider.autoDispose.family<PlanningDateNights, PlanningDateNightsArgs>((ref, a) {
  _refetchOnSignal(ref, a.relationshipId);
  return ref.watch(planningRepositoryProvider).getDateNights(a.categoryId);
});

class PlanningDateLogState {
  const PlanningDateLogState({
    required this.rows,
    this.nextDate,
    this.nextId,
    this.loadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<PlanningDateLogRow> rows;
  final DateTime? nextDate;
  final String? nextId;
  final bool loadingMore;
  final bool loadMoreFailed;

  bool get hasMore => nextId != null;
}

/// Past date nights, newest first, a page at a time.
class PlanningDateLogController
    extends AutoDisposeFamilyAsyncNotifier<PlanningDateLogState, PlanningDateNightsArgs> {
  PlanningRepository get _repo => ref.read(planningRepositoryProvider);

  @override
  Future<PlanningDateLogState> build(PlanningDateNightsArgs arg) async {
    _refetchOnSignal(ref, arg.relationshipId);
    final page = await _repo.listDateLog(arg.categoryId);
    return PlanningDateLogState(rows: page.rows, nextDate: page.nextDate, nextId: page.nextId);
  }

  Future<void> loadMore() async {
    final s = state.valueOrNull;
    if (s == null || s.loadingMore || !s.hasMore) return;
    state = AsyncData(PlanningDateLogState(rows: s.rows, nextDate: s.nextDate, nextId: s.nextId, loadingMore: true));
    try {
      final page = await _repo.listDateLog(arg.categoryId, beforeDate: s.nextDate, beforeId: s.nextId);
      final shown = {for (final r in s.rows) r.entryId};
      state = AsyncData(PlanningDateLogState(
        rows: [...s.rows, for (final r in page.rows) if (!shown.contains(r.entryId)) r],
        nextDate: page.nextDate,
        nextId: page.nextId,
      ));
    } on PlanningError {
      state = AsyncData(PlanningDateLogState(rows: s.rows, nextDate: s.nextDate, nextId: s.nextId, loadMoreFailed: true));
    }
  }
}

/// Date nights v2: "Last time" per idea in a bank's ideas list (block id).
final planningIdeaLastDatesProvider =
    FutureProvider.autoDispose.family<Map<String, DateTime>, String>(
  (ref, blockId) => ref.watch(planningRepositoryProvider).ideaLastDates(blockId),
);

final planningDateLogProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningDateLogController, PlanningDateLogState, PlanningDateNightsArgs>(PlanningDateLogController.new);
