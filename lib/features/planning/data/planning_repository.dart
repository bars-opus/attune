import 'package:supabase_flutter/supabase_flutter.dart';

import 'planning_error.dart';
import 'planning_models.dart';
import 'planning_partner_ticks.dart';
import 'planning_setup.dart';

/// The seam the repository calls through, so tests fake it instead of the
/// heavily generic SupabaseClient RPC builder.
abstract class PlanningRpcGateway {
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params});
}

class SupabasePlanningRpcGateway implements PlanningRpcGateway {
  final SupabaseClient _supabase;
  const SupabasePlanningRpcGateway(this._supabase);

  @override
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) {
    return _supabase.rpc(function, params: params);
  }
}

/// One method per Planning RPC. Every failure surfaces as [PlanningError].
class PlanningRepository {
  const PlanningRepository(this._gateway);

  final PlanningRpcGateway _gateway;

  /// Every RPC this repository calls (asserted in debug builds by [_call]).
  static const rpcNames = {
    'get_planning_home', 'create_planning_category', 'update_planning_category',
    'set_planning_category_hidden', 'delete_planning_category', 'move_planning_category',
    'mark_planning_category_seen', 'list_planning_entries', 'create_planning_entry',
    'duplicate_planning_entry', 'update_planning_entry', 'delete_planning_entry',
    'get_planning_entry', 'reset_planning_template', 'add_planning_block',
    'update_planning_block', 'delete_planning_block', 'restore_planning_block',
    'move_planning_block', 'add_planning_block_item', 'update_planning_block_item',
    'set_planning_block_item_checked', 'delete_planning_block_item',
    'restore_planning_block_item', 'move_planning_block_item', 'pin_planning_entry',
    'restore_planning_entry', 'list_planning_calendar_entries', 'get_planning_summary',
    'save_planning_rich_item', 'update_planning_block_target', 'set_planning_entry_split',
    'settle_planning_split', 'add_planning_photo', 'remove_planning_photo',
    'vote_planning_poll', 'lock_planning_poll', 'set_planning_timezone', 'list_planning_gallery',
    'create_planning_category_from_gallery', 'planning_timezone_offset_minutes',
    'list_planning_recent', 'put_planning_entry_away', 'list_planning_todos',
    // Journal onboarding Spec 2: the couples journal setup.
    'get_planning_setup', 'complete_planning_setup', 'skip_planning_setup',
    // Partner ticks (plan 2026-12-04-planning-partner-ticks).
    'list_planning_partner_ticks', 'mark_planning_partner_ticks_seen',
  };

  Future<Map<String, dynamic>> _call(String fn, Map<String, dynamic> params) async {
    assert(rpcNames.contains(fn), '$fn missing from rpcNames');
    try {
      final result = await _gateway.rpc(fn, params: params);
      return Map<String, dynamic>.from(result as Map);
    } catch (e) {
      throw mapPlanningError(e);
    }
  }

  /// For RPCs that return a JSON array or a scalar.
  Future<dynamic> _callValue(String fn, Map<String, dynamic> params) async {
    assert(rpcNames.contains(fn), '$fn missing from rpcNames');
    try {
      return await _gateway.rpc(fn, params: params);
    } catch (e) {
      throw mapPlanningError(e);
    }
  }

  /// For RPCs that return a set of rows (`RETURNS TABLE`).
  Future<List<Map<String, dynamic>>> _callRows(String fn, Map<String, dynamic> params) async {
    assert(rpcNames.contains(fn), '$fn missing from rpcNames');
    try {
      final result = await _gateway.rpc(fn, params: params);
      return [for (final r in (result as List? ?? const [])) Map<String, dynamic>.from(r as Map)];
    } catch (e) {
      throw mapPlanningError(e);
    }
  }

  // ---- feeds ----

  /// The shared calendar for [start]..[end] (at most 42 days).
  Future<List<PlanningCalendarEntry>> listCalendarEntries(String relationshipId,
      {required DateTime start, required DateTime end}) async => [
        for (final r in await _callRows('list_planning_calendar_entries', {
          'p_relationship_id': relationshipId,
          'p_start_date': planningYmd(start),
          'p_end_date': planningYmd(end),
        }))
          PlanningCalendarEntry.fromJson(r)
      ];

  /// The Conversations card's line, or null when nothing is planned yet.
  Future<PlanningSummary?> getSummary(String relationshipId, {required DateTime today}) async {
    final rows = await _callRows(
        'get_planning_summary', {'p_relationship_id': relationshipId, 'p_today': planningYmd(today)});
    return rows.isEmpty ? null : PlanningSummary.fromJson(rows.first);
  }

  // ---- categories ----

  Future<List<PlanningCategory>> getHome(String relationshipId) async {
    final r = await _call('get_planning_home', {'p_relationship_id': relationshipId});
    return [
      for (final c in (r['categories'] as List? ?? const []))
        PlanningCategory.fromJson(Map<String, dynamic>.from(c as Map))
    ];
  }

  Future<PlanningCategory> createCategory({
    required String id,
    required String relationshipId,
    required String name,
    required String icon,
    required String color,
  }) async =>
      PlanningCategory.fromJson(await _call('create_planning_category', {
        'p_id': id, 'p_relationship_id': relationshipId, 'p_name': name,
        'p_icon': icon, 'p_color': color,
      }));

  Future<PlanningCategory> updateCategory({
    required String id,
    required String name,
    required String icon,
    required String color,
  }) async =>
      PlanningCategory.fromJson(await _call('update_planning_category',
          {'p_id': id, 'p_name': name, 'p_icon': icon, 'p_color': color}));

  Future<void> setCategoryHidden(String id, {required bool hidden}) =>
      _call('set_planning_category_hidden', {'p_id': id, 'p_hidden': hidden});

  Future<int> deleteCategory(String id) async =>
      ((await _call('delete_planning_category', {'p_id': id}))['deleted_entries'] as num).toInt();

  Future<void> moveCategory(String id, {required String? afterId}) =>
      _call('move_planning_category', {'p_id': id, 'p_after_id': afterId});

  Future<void> markCategorySeen(String id) => _call('mark_planning_category_seen', {'p_id': id});

  // ---- entries ----

  Future<PlanningEntriesPage> listEntries(
    String categoryId, {
    String group = 'open',
    DateTime? cursorAt,
    String? cursorId,
    int limit = 30,
  }) async =>
      PlanningEntriesPage.fromJson(await _call('list_planning_entries', {
        'p_category_id': categoryId, 'p_group': group,
        'p_cursor_at': cursorAt?.toUtc().toIso8601String(), 'p_cursor_id': cursorId,
        'p_limit': limit,
      }));

  /// The couple's plans across every category, most recently worked on
  /// first (Recent).
  Future<PlanningRecentPage> listRecent(
    String relationshipId, {
    DateTime? cursorAt,
    String? cursorId,
    int limit = 30,
  }) async =>
      PlanningRecentPage.fromJson(await _call('list_planning_recent', {
        'p_relationship_id': relationshipId,
        'p_cursor_at': cursorAt?.toUtc().toIso8601String(),
        'p_cursor_id': cursorId,
        'p_limit': limit,
      }));

  /// Every open to-do across the couple's plans (the To-dos card and screen).
  Future<PlanningTodos> listTodos(String relationshipId) async =>
      PlanningTodos.fromJson(await _call('list_planning_todos', {'p_relationship_id': relationshipId}));

  Future<PlanningEntryDetail> createEntry({
    required String id,
    required String categoryId,
    required String title,
    required bool useTemplate,
    required String currency,
  }) async =>
      PlanningEntryDetail.fromJson(await _call('create_planning_entry', {
        'p_id': id, 'p_category_id': categoryId, 'p_title': title,
        'p_use_template': useTemplate, 'p_currency': currency,
      }));

  Future<PlanningEntryDetail> duplicateEntry({
    required String sourceId,
    required String newId,
    required String title,
  }) async =>
      PlanningEntryDetail.fromJson(await _call('duplicate_planning_entry',
          {'p_source_id': sourceId, 'p_new_id': newId, 'p_title': title}));

  Future<PlanningEntry> updateEntry({required String id, required String title, required String status}) async {
    final r = await _call('update_planning_entry', {'p_id': id, 'p_title': title, 'p_status': status});
    return PlanningEntry.fromJson(Map<String, dynamic>.from(r['entry'] as Map));
  }

  Future<void> deleteEntry(String id) => _call('delete_planning_entry', {'p_id': id});

  /// Spec 7 (research 06 B9 (c)): archives a plan without a sound — no
  /// activity bump, its pending countdowns cancelled, out of Recent and the
  /// shared calendar. Reopen brings it back.
  Future<void> putEntryAway(String id) =>
      _callValue('put_planning_entry_away', {'p_entry_id': id});

  /// Shared by both partners; at most 20 pinned plans per category.
  Future<PlanningEntry> pinEntry(String id, {required bool pinned}) async {
    final r = await _call('pin_planning_entry', {'p_id': id, 'p_pinned': pinned});
    return PlanningEntry.fromJson(Map<String, dynamic>.from(r['entry'] as Map));
  }

  /// Undo for a delete: restores the plan and exactly what that delete removed.
  Future<PlanningEntry> restoreEntry(String id) async {
    final r = await _call('restore_planning_entry', {'p_id': id});
    return PlanningEntry.fromJson(Map<String, dynamic>.from(r['entry'] as Map));
  }

  Future<PlanningEntryDetail> getEntry(String id) async =>
      PlanningEntryDetail.fromJson(await _call('get_planning_entry', {'p_id': id}));

  Future<PlanningEntryDetail> resetTemplate(String categoryId) async =>
      PlanningEntryDetail.fromJson(await _call('reset_planning_template', {'p_category_id': categoryId}));

  // ---- blocks ----

  Future<PlanningBlock> addBlock({
    required String id,
    required String entryId,
    required PlanningBlockType type,
    required Map<String, dynamic> payload,
    DateTime? dateStart,
    DateTime? dateEnd,
    String? afterId,
  }) async =>
      PlanningBlock.fromJson(await _call('add_planning_block', {
        'p_id': id, 'p_entry_id': entryId, 'p_block_type': planningBlockTypeToWire(type),
        'p_payload': payload,
        'p_date_start': dateStart == null ? null : planningYmd(dateStart),
        'p_date_end': dateEnd == null ? null : planningYmd(dateEnd),
        'p_after_id': afterId,
      }));

  Future<PlanningBlock> updateBlock({
    required String id,
    required int version,
    required Map<String, dynamic> payload,
    DateTime? dateStart,
    DateTime? dateEnd,
  }) async =>
      PlanningBlock.fromJson(await _call('update_planning_block', {
        'p_id': id, 'p_version': version, 'p_payload': payload,
        'p_date_start': dateStart == null ? null : planningYmd(dateStart),
        'p_date_end': dateEnd == null ? null : planningYmd(dateEnd),
      }));

  Future<void> deleteBlock(String id) => _call('delete_planning_block', {'p_id': id});

  Future<PlanningBlock> restoreBlock(String id) async =>
      PlanningBlock.fromJson(await _call('restore_planning_block', {'p_id': id}));

  Future<PlanningBlock> moveBlock(String id, {required String? afterId}) async =>
      PlanningBlock.fromJson(await _call('move_planning_block', {'p_id': id, 'p_after_id': afterId}));

  // ---- items ----

  Future<PlanningItem> addItem({
    required String id,
    required String blockId,
    required String text,
    String? section,
    String? assignedTo,
    DateTime? dueDate,
    String? afterId,
  }) async =>
      PlanningItem.fromJson(await _call('add_planning_block_item', {
        'p_id': id, 'p_block_id': blockId, 'p_text': text, 'p_section': section,
        'p_assigned_to': assignedTo,
        'p_due_date': dueDate == null ? null : planningYmd(dueDate),
        'p_after_id': afterId,
      }));

  Future<PlanningItem> updateItem({
    required String id,
    required int version,
    required String text,
    String? section,
    String? assignedTo,
    DateTime? dueDate,
  }) async =>
      PlanningItem.fromJson(await _call('update_planning_block_item', {
        'p_id': id, 'p_version': version, 'p_text': text, 'p_section': section,
        'p_assigned_to': assignedTo,
        'p_due_date': dueDate == null ? null : planningYmd(dueDate),
      }));

  Future<PlanningItem> setItemChecked({required String id, required bool checked, required String opId}) async =>
      PlanningItem.fromJson(await _call('set_planning_block_item_checked',
          {'p_id': id, 'p_checked': checked, 'p_op_id': opId}));

  Future<void> deleteItem(String id) => _call('delete_planning_block_item', {'p_id': id});

  Future<PlanningItem> restoreItem(String id) async =>
      PlanningItem.fromJson(await _call('restore_planning_block_item', {'p_id': id}));

  Future<PlanningItem> moveItem(String id, {required String? afterId}) async =>
      PlanningItem.fromJson(await _call('move_planning_block_item', {'p_id': id, 'p_after_id': afterId}));

  // ---- rich items (table rows, expense lines) ----

  /// Creates when [version] is null (idempotent by [id]); otherwise updates
  /// the row read at [version].
  Future<PlanningItem> saveRichItem({
    required String id,
    required String blockId,
    int? version,
    required Map<String, dynamic> fields,
    String? afterId,
  }) async =>
      PlanningItem.fromJson(await _call('save_planning_rich_item', {
        'p_id': id, 'p_block_id': blockId, 'p_version': version, 'p_fields': fields, 'p_after_id': afterId,
      }));

  Future<PlanningBlock> updateBlockTarget({
    required String id,
    required int version,
    required int? targetMinor,
    required String? currency,
  }) async =>
      PlanningBlock.fromJson(await _call('update_planning_block_target',
          {'p_id': id, 'p_version': version, 'p_target_minor': targetMinor, 'p_currency': currency}));

  // ---- split ----

  Future<PlanningEntry> setEntrySplit(String entryId, {required bool enabled}) async {
    final r = await _call('set_planning_entry_split', {'p_entry_id': entryId, 'p_enabled': enabled});
    return PlanningEntry.fromJson(Map<String, dynamic>.from(r['entry'] as Map));
  }

  Future<PlanningEntry> settleSplit(String entryId) async {
    final r = await _call('settle_planning_split', {'p_entry_id': entryId});
    return PlanningEntry.fromJson(Map<String, dynamic>.from(r['entry'] as Map));
  }

  // ---- photos ----

  /// [path] must already be uploaded to planning-media (PlanningMediaGateway).
  Future<PlanningBlock> addPhoto(String blockId, String path) async =>
      PlanningBlock.fromJson(await _call('add_planning_photo', {'p_block_id': blockId, 'p_path': path}));

  Future<PlanningBlock> removePhoto(String blockId, String path) async =>
      PlanningBlock.fromJson(await _call('remove_planning_photo', {'p_block_id': blockId, 'p_path': path}));

  // ---- date poll ----

  /// "Works for me" on/off. Returns the whole poll (votes on every option).
  Future<PlanningBlock> votePoll(String itemId, {required bool vote}) async =>
      PlanningBlock.fromJson(await _call('vote_planning_poll', {'p_item_id': itemId, 'p_vote': vote}));

  /// Only an option both partners voted for; the poll comes back as a Date block.
  Future<PlanningBlock> lockPoll(String blockId, String itemId) async =>
      PlanningBlock.fromJson(await _call('lock_planning_poll', {'p_block_id': blockId, 'p_item_id': itemId}));

  // ---- time zones, gallery ----

  Future<void> setTimezone(String relationshipId, String timezone) =>
      _call('set_planning_timezone', {'p_relationship_id': relationshipId, 'p_timezone': timezone});

  /// Minutes ahead of UTC for [timezone] right now; null if unknown.
  Future<int?> timezoneOffsetMinutes(String timezone) async =>
      ((await _callValue('planning_timezone_offset_minutes', {'p_timezone': timezone})) as num?)?.toInt();

  /// The couple's gallery: ideas they already have are left out, fitting
  /// ones come first with `suggested` (the server's order is kept).
  Future<List<PlanningGalleryTemplate>> listGallery(String relationshipId) async => [
        for (final g in ((await _callValue('list_planning_gallery', {'p_relationship_id': relationshipId}))
                as List? ??
            const []))
          PlanningGalleryTemplate.fromJson(Map<String, dynamic>.from(g as Map))
      ];

  Future<PlanningCategory> createCategoryFromGallery({
    required String id,
    required String relationshipId,
    required String key,
  }) async =>
      PlanningCategory.fromJson(await _call('create_planning_category_from_gallery',
          {'p_id': id, 'p_relationship_id': relationshipId, 'p_gallery_key': key}));

  // ---- setup (journal onboarding Spec 2) ----

  /// Whether the couple's journal still needs its setup. Never seeds, so it
  /// is asked before the first [getHome].
  Future<PlanningSetupStatus> getSetup(String relationshipId) async =>
      PlanningSetupStatus.fromJson(await _call('get_planning_setup', {'p_relationship_id': relationshipId}));

  /// Seeds the starters that fit About us, then makes a plan for the
  /// screen-2 [answer] and each pick; `already` when the partner (or a
  /// skip) got there first, and nothing was made.
  Future<PlanningSetupStatus> completeSetup({
    required String relationshipId,
    required Map<String, Object?> answer,
    required List<PlanningSetupPick> picks,
    required String currency,
  }) async =>
      PlanningSetupStatus.fromJson(await _call('complete_planning_setup', {
        'p_relationship_id': relationshipId,
        'p_answer': answer,
        'p_picks': [for (final p in picks) p.name],
        'p_currency': currency,
      }));

  /// Records the setup as skipped (if nothing is recorded yet).
  Future<PlanningSetupStatus> skipSetup(String relationshipId) async =>
      PlanningSetupStatus.fromJson(await _call('skip_planning_setup', {'p_relationship_id': relationshipId}));

  // ---- partner ticks (plan 2026-12-04-planning-partner-ticks) ----

  /// The to-dos the partner ticked off since this account last saw them. A
  /// server without the RPC (an app newer than its server) answers
  /// nothing; any other failure throws [PlanningError].
  Future<PlanningPartnerTicks> listPartnerTicks(String relationshipId) async {
    try {
      return PlanningPartnerTicks.fromJson(
          await _call('list_planning_partner_ticks', {'p_relationship_id': relationshipId}));
    } on PlanningError catch (e) {
      if (planningSetupMissingOnServer(e)) return PlanningPartnerTicks.none;
      rethrow;
    }
  }

  /// Moves this account's "last seen" to [until] (the server never moves it
  /// back, nor past now). A server without the RPC: nothing to do.
  Future<void> markPartnerTicksSeen(String relationshipId, DateTime until) async {
    try {
      await _callValue('mark_planning_partner_ticks_seen', {
        'p_relationship_id': relationshipId,
        'p_until': until.toUtc().toIso8601String(),
      });
    } on PlanningError catch (e) {
      if (planningSetupMissingOnServer(e)) return;
      rethrow;
    }
  }
}
