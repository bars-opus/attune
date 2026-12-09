import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/planning_error.dart';
import '../data/planning_models.dart' show planningYmd;

/// Offline queue for checklist ticks, item adds and (Round 1) item edits,
/// deletes, moves and expense lines (spec §10). Bounded
/// (200), persisted, replayed in order with exponential backoff + full
/// jitter (checklist 3.9: base 500ms, cap 30s, 6 attempts). Permanent
/// errors drop the op and are reported, never retried (3.10). Each op
/// carries a stable id so a replay after a lost response cannot apply
/// twice (server dedupes on it: planning_applied_ops / client item ids).
sealed class OutboxOp {
  const OutboxOp({required this.opId, required this.relationshipId, required this.entryId});

  final String opId;
  final String relationshipId;
  final String entryId;

  Map<String, dynamic> toJson();

  static OutboxOp? fromJson(Map<String, dynamic> j) {
    try {
      return switch (j['kind']) {
        'check' => CheckItemOp(
            opId: j['op_id'] as String, relationshipId: j['relationship_id'] as String,
            entryId: j['entry_id'] as String, itemId: j['item_id'] as String,
            checked: j['checked'] as bool, dueDate: j['due_date'] as String?,
            amountMinor: (j['amount_minor'] as num?)?.toInt()),
        'add' => AddItemOp(
            opId: j['op_id'] as String, relationshipId: j['relationship_id'] as String,
            entryId: j['entry_id'] as String, itemId: j['item_id'] as String,
            blockId: j['block_id'] as String, text: j['text'] as String,
            section: j['section'] as String?, afterId: j['after_id'] as String?),
        'edit' => EditItemOp(
            opId: j['op_id'] as String, relationshipId: j['relationship_id'] as String,
            entryId: j['entry_id'] as String, blockId: j['block_id'] as String,
            itemId: j['item_id'] as String, baseVersion: (j['base_version'] as num).toInt(),
            text: j['text'] as String, section: j['section'] as String?,
            assignedTo: j['assigned_to'] as String?,
            dueDate: j['due_date'] == null ? null : DateTime.parse(j['due_date'] as String),
            detailsJson: Map<String, dynamic>.from(j['details'] as Map)),
        'delete' => DeleteItemOp(
            opId: j['op_id'] as String, relationshipId: j['relationship_id'] as String,
            entryId: j['entry_id'] as String, blockId: j['block_id'] as String,
            itemId: j['item_id'] as String),
        'move' => MoveItemOp(
            opId: j['op_id'] as String, relationshipId: j['relationship_id'] as String,
            entryId: j['entry_id'] as String, blockId: j['block_id'] as String,
            itemId: j['item_id'] as String, afterId: j['after_id'] as String?),
        'rich' => SaveRichItemOp(
            opId: j['op_id'] as String, relationshipId: j['relationship_id'] as String,
            entryId: j['entry_id'] as String, blockId: j['block_id'] as String,
            itemId: j['item_id'] as String, baseVersion: (j['base_version'] as num?)?.toInt(),
            afterId: j['after_id'] as String?,
            fieldsJson: Map<String, dynamic>.from(j['fields'] as Map)),
        _ => null,
      };
    } on TypeError {
      return null;
    }
  }
}

class CheckItemOp extends OutboxOp {
  const CheckItemOp({
    required super.opId,
    required super.relationshipId,
    required super.entryId,
    required this.itemId,
    required this.checked,
    this.dueDate,
    this.amountMinor,
  });

  final String itemId;
  final bool checked;

  /// Bills v2: this time's amount, paying a repeating bill.
  final int? amountMinor;

  /// The occurrence the tick was shown (yyyy-mm-dd), repeating items only:
  /// a replay of an occurrence that has moved on does nothing.
  final String? dueDate;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'check', 'op_id': opId, 'relationship_id': relationshipId,
        'entry_id': entryId, 'item_id': itemId, 'checked': checked,
        if (dueDate != null) 'due_date': dueDate,
        if (amountMinor != null) 'amount_minor': amountMinor,
      };
}

/// The item's own client-generated id is its op id: add is idempotent
/// by item id on the server.
class AddItemOp extends OutboxOp {
  const AddItemOp({
    required super.opId,
    required super.relationshipId,
    required super.entryId,
    required this.itemId,
    required this.blockId,
    required this.text,
    required this.section,
    required this.afterId,
  });

  final String itemId;
  final String blockId;
  final String text;
  final String? section;
  final String? afterId;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'add', 'op_id': opId, 'relationship_id': relationshipId,
        'entry_id': entryId, 'item_id': itemId, 'block_id': blockId,
        'text': text, 'section': section, 'after_id': afterId,
      };
}

/// An item edit made offline: the fields as saved, against the version the
/// edit was made on. [detailsJson] is the details diff (`p_details`), so a
/// replay only overwrites the details this edit changed. A stale replay
/// becomes a [PlanningItemConflict] for the user to settle.
class EditItemOp extends OutboxOp {
  const EditItemOp({
    required super.opId,
    required super.relationshipId,
    required super.entryId,
    required this.blockId,
    required this.itemId,
    required this.baseVersion,
    required this.text,
    required this.section,
    required this.assignedTo,
    required this.dueDate,
    required this.detailsJson,
  });

  final String blockId;
  final String itemId;
  final int baseVersion;
  final String text;
  final String? section;
  final String? assignedTo;
  final DateTime? dueDate;
  final Map<String, dynamic> detailsJson;

  /// The same edit, re-made on [version] under a new op id ("Keep mine").
  EditItemOp rebased(String newOpId, int version) => EditItemOp(
      opId: newOpId, relationshipId: relationshipId, entryId: entryId, blockId: blockId,
      itemId: itemId, baseVersion: version, text: text, section: section,
      assignedTo: assignedTo, dueDate: dueDate, detailsJson: detailsJson);

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'edit', 'op_id': opId, 'relationship_id': relationshipId,
        'entry_id': entryId, 'block_id': blockId, 'item_id': itemId,
        'base_version': baseVersion, 'text': text, 'section': section,
        'assigned_to': assignedTo, 'due_date': dueDate == null ? null : planningYmd(dueDate!),
        'details': detailsJson,
      };
}

class DeleteItemOp extends OutboxOp {
  const DeleteItemOp({
    required super.opId,
    required super.relationshipId,
    required super.entryId,
    required this.blockId,
    required this.itemId,
  });

  final String blockId;
  final String itemId;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'delete', 'op_id': opId, 'relationship_id': relationshipId,
        'entry_id': entryId, 'block_id': blockId, 'item_id': itemId,
      };
}

class MoveItemOp extends OutboxOp {
  const MoveItemOp({
    required super.opId,
    required super.relationshipId,
    required super.entryId,
    required this.blockId,
    required this.itemId,
    required this.afterId,
  });

  final String blockId;
  final String itemId;
  final String? afterId;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'move', 'op_id': opId, 'relationship_id': relationshipId,
        'entry_id': entryId, 'block_id': blockId, 'item_id': itemId, 'after_id': afterId,
      };
}

/// An expense line saved offline, through `save_planning_rich_item`: a
/// create when [baseVersion] is null (idempotent by the client's
/// [itemId]), else an update of the line read at [baseVersion].
class SaveRichItemOp extends OutboxOp {
  const SaveRichItemOp({
    required super.opId,
    required super.relationshipId,
    required super.entryId,
    required this.blockId,
    required this.itemId,
    required this.baseVersion,
    required this.afterId,
    required this.fieldsJson,
  });

  final String blockId;
  final String itemId;
  final int? baseVersion;
  final String? afterId;
  final Map<String, dynamic> fieldsJson;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'rich', 'op_id': opId, 'relationship_id': relationshipId,
        'entry_id': entryId, 'block_id': blockId, 'item_id': itemId,
        'base_version': baseVersion, 'after_id': afterId, 'fields': fieldsJson,
      };
}

abstract class OutboxStore {
  Future<List<Map<String, dynamic>>> read();
  Future<void> write(List<Map<String, dynamic>> ops);
}

class MemoryOutboxStore implements OutboxStore {
  List<Map<String, dynamic>> raw = [];

  @override
  Future<List<Map<String, dynamic>>> read() async => [...raw];

  @override
  Future<void> write(List<Map<String, dynamic>> ops) async => raw = [...ops];
}

class SharedPreferencesOutboxStore implements OutboxStore {
  SharedPreferencesOutboxStore({String key = 'planning_v2_outbox_v1'}) : _key = key;
  final String _key;

  @override
  Future<List<Map<String, dynamic>>> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_key);
      if (s == null) return [];
      return [for (final o in jsonDecode(s) as List) Map<String, dynamic>.from(o as Map)];
    } catch (_) {
      return []; // corrupt or unavailable storage must never block planning
    }
  }

  @override
  Future<void> write(List<Map<String, dynamic>> ops) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(ops));
  }
}

class OutboxFullException implements Exception {
  const OutboxFullException();
}

class OutboxReplayResult {
  const OutboxReplayResult({
    required this.sent,
    required this.dropped,
    required this.remaining,
    this.errors = const [],
  });
  final int sent;
  final List<OutboxOp> dropped;
  final int remaining;

  /// Why each of [dropped] was refused, in the same order.
  final List<PlanningError> errors;
}

typedef OutboxSender = Future<void> Function(OutboxOp op);

class PlanningOutbox {
  PlanningOutbox({
    required OutboxStore store,
    required OutboxSender send,
    Random? random,
    Future<void> Function(Duration)? sleep,
    this.capacity = 200,
    this.maxAttempts = 6,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 30),
    this.handles,
    this.onReplayed,
  })  : _store = store,
        _send = send,
        _random = random ?? Random(),
        _sleep = sleep ?? Future<void>.delayed {
    unawaited(pending());
  }

  final OutboxStore _store;
  final OutboxSender _send;
  final Random _random;
  final Future<void> Function(Duration) _sleep;
  final int capacity;
  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;

  /// Claims a permanent refusal the app settles itself (a clash to choose
  /// on, an edit to an item the partner removed): claimed drops are not
  /// counted in [droppedCount], so they are never reported twice.
  final bool Function(OutboxOp op, PlanningError error)? handles;

  /// Runs after each replay batch, with what it sent and dropped.
  final void Function(OutboxReplayResult result)? onReplayed;

  final ValueNotifier<int> pendingCount = ValueNotifier<int>(0);

  /// Ops the server refused permanently since the user last dismissed the
  /// notice. Shown, never dropped silently (spec §10, checklist 4.14).
  final ValueNotifier<int> droppedCount = ValueNotifier<int>(0);
  Future<OutboxReplayResult>? _inFlight;

  void acknowledgeDropped() => droppedCount.value = 0;

  /// True when an older op for [entryId] is still queued: a newer action in
  /// that entry must queue behind it, or it could reach the server first
  /// and be overwritten by the replay (final review I2).

  Future<List<OutboxOp>> pending() async {
    final ops = [
      for (final j in await _store.read())
        if (OutboxOp.fromJson(j) case final op?) op
    ];
    pendingCount.value = ops.length;
    return ops;
  }

  Future<void> _save(List<OutboxOp> ops) async {
    await _store.write([for (final o in ops) o.toJson()]);
    pendingCount.value = ops.length;
  }

  Future<bool> hasPendingFor(String entryId) async => (await pending()).any((o) => o.entryId == entryId);

  /// Every read-then-write of the queue runs one at a time, so an op queued
  /// while a replay saves is never overwritten (review I3).
  Future<void>? _held;
  Future<T> _locked<T>(Future<T> Function() f) async {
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

  Future<void> enqueue(OutboxOp op) => _locked(() => _enqueue(op));

  Future<void> _enqueue(OutboxOp op) async {
    final ops = await pending();
    if (ops.any((o) => o.opId == op.opId)) return;
    if (ops.length >= capacity) throw const OutboxFullException();
    await _save([...ops, op]);
  }

  /// An edit to an item whose earlier edit is still queued folds into that
  /// one (same place, same base version, the details diffs merged), so the
  /// replay never clashes with the user's own earlier edit. Not into the op
  /// a replay may be sending right now.
  Future<void> enqueueEdit(EditItemOp op) => _locked(() async {
    final ops = await pending();
    final i = ops.indexWhere((o) => o is EditItemOp && o.itemId == op.itemId);
    if (i < 0 || (i == 0 && _inFlight != null)) return _enqueue(op);
    final prev = ops[i] as EditItemOp;
    ops[i] = EditItemOp(
        opId: prev.opId, relationshipId: op.relationshipId, entryId: op.entryId, blockId: op.blockId,
        itemId: op.itemId, baseVersion: prev.baseVersion, text: op.text, section: op.section,
        assignedTo: op.assignedTo, dueDate: op.dueDate,
        detailsJson: {...prev.detailsJson, ...op.detailsJson});
    await _save(ops);
  });

  /// Takes queued ops back out (an undone offline delete). True if any were.
  Future<bool> removeWhere(bool Function(OutboxOp op) test) => _locked(() async {
    final ops = await pending();
    final kept = [for (final o in ops) if (!test(o)) o];
    if (kept.length == ops.length) return false;
    await _save(kept);
    return true;
  });

  Duration _backoff(int attempt) {
    final capMs = min(maxDelay.inMilliseconds, baseDelay.inMilliseconds * (1 << attempt));
    return Duration(milliseconds: (_random.nextDouble() * capMs).round());
  }

  /// One replay at a time; concurrent callers share the in-flight run.
  Future<OutboxReplayResult> replay() => _inFlight ??= _replay().then((r) {
        onReplayed?.call(r);
        return r;
      }).whenComplete(() => _inFlight = null);

  Future<OutboxReplayResult> _replay() async {
    var ops = await pending();
    var sent = 0;
    final dropped = <OutboxOp>[];
    final errors = <PlanningError>[];
    var unclaimed = 0;
    while (ops.isNotEmpty) {
      final op = ops.first;
      var delivered = false;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          await _send(op);
          delivered = true;
          sent++;
          break;
        } catch (e) {
          final error = mapPlanningError(e);
          // Entry gates fix round: the account isn't set up yet (a queued
          // A5, a hold). Not this op's fault: stop, keep it and the rest
          // for a later replay, no retries now.
          if (error is PlanningAccountNotReady) break;
          if (error.isPermanent) {
            dropped.add(op);
            errors.add(error);
            if (!(handles?.call(op, error) ?? false)) unclaimed++;
            delivered = true; // resolved: never retry a permanent failure
            break;
          }
          if (attempt < maxAttempts - 1) await _sleep(_backoff(attempt));
        }
      }
      if (!delivered) {
        droppedCount.value += unclaimed;
        return OutboxReplayResult(sent: sent, dropped: dropped, remaining: ops.length, errors: errors);
      }
      // Re-read: ops queued while this one was sending must not be lost.
      ops = await _locked(() async {
        final rest = [for (final o in await pending()) if (o.opId != op.opId) o];
        await _save(rest);
        return rest;
      });
    }
    droppedCount.value += unclaimed;
    return OutboxReplayResult(sent: sent, dropped: dropped, remaining: 0, errors: errors);
  }
}
