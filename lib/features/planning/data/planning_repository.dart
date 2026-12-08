import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/planning_item_details.dart';
import 'planning_error.dart';
import '../domain/bill_spend.dart';
import '../domain/goal_history.dart';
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
    'set_planning_event_type',
    'get_planning_entry', 'reset_planning_template', 'add_planning_block',
    'update_planning_block', 'delete_planning_block', 'restore_planning_block',
    'move_planning_block', 'add_planning_block_item', 'update_planning_block_item',
    'set_planning_block_item_checked', 'delete_planning_block_item',
    'restore_planning_block_item', 'move_planning_block_item', 'pin_planning_entry',
    'restore_planning_entry', 'list_planning_calendar_entries', 'get_planning_summary',
    'save_planning_rich_item', 'update_planning_block_target', 'set_planning_entry_split',
    'settle_planning_split', 'add_planning_photo', 'remove_planning_photo', 'add_planning_video', 'list_planning_map_places',
    'vote_planning_poll', 'lock_planning_poll', 'set_planning_timezone', 'list_planning_gallery',
    'create_planning_category_from_gallery', 'planning_timezone_offset_minutes',
    'list_planning_recent', 'put_planning_entry_away', 'list_planning_todos',
    // Journal onboarding Spec 2: the couples journal setup.
    'get_planning_setup', 'complete_planning_setup', 'skip_planning_setup',
    // Partner ticks (plan 2026-12-04-planning-partner-ticks).
    'list_planning_partner_ticks', 'mark_planning_partner_ticks_seen',
    // To-dos Done tab (plan 2026-12-04-todos-done-tab-tick-sequence).
    'list_planning_done_todos',
    // Item details (Round 1): asks, cheers, reminder snooze, activity mute.
    'ask_planning_item', 'answer_planning_item_ask', 'set_planning_item_cheer',
    'snooze_planning_item_reminder', 'set_planning_activity_muted',
    // Wishlist and gifts (Round 2).
    'save_planning_wish', 'set_planning_wish_owner', 'delete_planning_wish', 'claim_planning_wish',
    'give_planning_wish', 'save_planning_wish_idea', 'delete_planning_wish_idea', 'dismiss_planning_wish_notice',
    // "I got it" (owner 2026-12-07).
    'set_planning_wish_got',
    // Groceries (Round 3): "I'm at the shop" and "Done shopping".
    'start_planning_shop_trip', 'end_planning_shop_trip', 'log_planning_shop_total',
    // Goals (Round 5): progress over time, the weekly check-in, celebrated once each.
    'get_planning_progress_history', 'save_planning_goal_checkin', 'delete_planning_goal_checkin',
    'mark_planning_goal_celebration_seen',
    // Money and big days (Round 6): private hearts on a pick list.
    'set_planning_item_like',
    // The rest (Round 7): the Date nights ideas bank, Surprise us, the log.
    'get_planning_date_nights', 'surprise_planning_date', 'list_planning_date_log',
    // Search (owner 2026-12-06).
    'search_planning_entries',
    // Home & bills v2 (plan 2026-12-08-home-bills): prepaid top-ups.
    'add_planning_topup',
    // ... and the Spent tab.
    'get_planning_bill_spend',
    // Date nights v2: Plan this date carries the idea; "Last time".
    'plan_planning_date_idea', 'list_planning_idea_last_dates',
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

  /// The couple's plans whose title, writing or list items hold [query],
  /// newest activity first, 20 a page; [after] is the last hit shown, for
  /// the next page. Needs a connection; nothing searched is kept.
  Future<PlanningSearchPage> searchEntries(String relationshipId, String query, {PlanningSearchHit? after}) async =>
      PlanningSearchPage.fromJson(await _call('search_planning_entries', {
        'p_relationship_id': relationshipId,
        'p_query': query,
        'p_before_at': after?.recent.entry.lastActivityAt.toUtc().toIso8601String(),
        'p_before_id': after?.recent.entry.id,
        'p_limit': 20,
      }));

  /// Every open to-do across the couple's plans (the To-dos card and screen).
  Future<PlanningTodos> listTodos(String relationshipId) async =>
      PlanningTodos.fromJson(await _call('list_planning_todos', {'p_relationship_id': relationshipId}));

  /// The to-dos ticked off in the last 30 days, newest first (the To-dos
  /// screen's Done tab). A server without the RPC (an app newer than its
  /// server) answers null: no Done tab. Any other failure throws.
  Future<PlanningTodos?> listDoneTodos(String relationshipId) async {
    try {
      return PlanningTodos.fromJson(
          await _call('list_planning_done_todos', {'p_relationship_id': relationshipId}));
    } on PlanningError catch (e) {
      if (planningSetupMissingOnServer(e)) return null;
      rethrow;
    }
  }

  Future<PlanningEntryDetail> createEntry({
    required String id,
    required String categoryId,
    required String title,
    required bool useTemplate,
    required String currency,
    // The starter question's answer (planning_starter_questions.dart).
    Map<String, dynamic>? answers,
  }) async =>
      PlanningEntryDetail.fromJson(await _call('create_planning_entry', {
        'p_id': id, 'p_category_id': categoryId, 'p_title': title,
        'p_use_template': useTemplate, 'p_currency': currency,
        if (answers != null) 'p_answers': answers,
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

  /// Events: what kind of day the plan is (20261214103000).
  Future<PlanningEntryDetail> setEventType(String id, String type) async =>
      PlanningEntryDetail.fromJson(await _call('set_planning_event_type', {'p_id': id, 'p_type': type}));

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
    PlanningItemDetails? details,
    PlanningItemDetails? base,
    Map<String, dynamic>? detailsPatch,
  }) async =>
      PlanningItem.fromJson(await _call('update_planning_block_item', {
        'p_id': id, 'p_version': version, 'p_text': text, 'p_section': section,
        'p_assigned_to': assignedTo,
        'p_due_date': dueDate == null ? null : planningYmd(dueDate),
        // Only what changed against [base] (the item's current details).
        // [detailsPatch]: an offline edit's diff, as it was queued.
        'p_details': detailsPatch ??
            (details == null ? const <String, dynamic>{} : details.diffJson(base ?? const PlanningItemDetails())),
      }));

  Future<PlanningItem> askItem(String id, int version) async =>
      PlanningItem.fromJson(await _call('ask_planning_item', {'p_id': id, 'p_version': version}));

  Future<PlanningItem> answerAsk(String id, int version, {required bool accept, String? note}) async =>
      PlanningItem.fromJson(await _call(
          'answer_planning_item_ask', {'p_id': id, 'p_version': version, 'p_accept': accept, 'p_note': note}));

  Future<PlanningItem> setCheer(String id, bool on) async =>
      PlanningItem.fromJson(await _call('set_planning_item_cheer', {'p_id': id, 'p_on': on}));

  /// [until] must be in the future and within 7 days.
  Future<void> snoozeReminder(String id, DateTime until) async {
    await _callValue('snooze_planning_item_reminder', {'p_id': id, 'p_until': until.toUtc().toIso8601String()});
  }

  Future<void> setActivityMuted(String entryId, bool muted) async {
    await _callValue('set_planning_activity_muted', {'p_entry_id': entryId, 'p_muted': muted});
  }

  Future<PlanningItem> setItemChecked({required String id, required bool checked, required String opId}) async =>
      PlanningItem.fromJson(await _call('set_planning_block_item_checked',
          {'p_id': id, 'p_checked': checked, 'p_op_id': opId}));

  /// A tick that names the occurrence it was shown ([dueDate], repeating
  /// items only). [noop] is true when the server ignored it: that
  /// occurrence was already done, or (Undo) a later tick came after it.
  ///
  /// [amountMinor] (Bills v2): paying a repeating bill names this time's
  /// amount ("How much this time?").
  Future<({PlanningItem item, bool noop})> checkItem(
      {required String id, required bool checked, required String opId, DateTime? dueDate, int? amountMinor}) async {
    final j = await _call('set_planning_block_item_checked', {
      'p_id': id,
      'p_checked': checked,
      'p_op_id': opId,
      if (dueDate != null) 'p_due_date': planningYmd(dueDate),
      if (amountMinor != null) 'p_amount_minor': amountMinor,
    });
    return (item: PlanningItem.fromJson(j), noop: j['noop'] == true);
  }

  /// Bills v2: one top-up of a prepaid line ([amountMinor], who paid);
  /// idempotent per [opId]. Returns the line with its new last top-up.
  Future<PlanningItem> addTopup(
          {required String id, required int amountMinor, required String? paidBy, required String opId}) async =>
      PlanningItem.fromJson(await _call('add_planning_topup',
          {'p_id': id, 'p_amount_minor': amountMinor, 'p_paid_by': paidBy, 'p_op_id': opId}));

  /// Bills v2's Spent tab: what an Expenses block's bills took in
  /// [from]..[to] (calendar days, both included).
  Future<PlanningBillSpend> billSpend(String blockId, {required DateTime from, required DateTime to}) async =>
      PlanningBillSpend.fromJson(await _call('get_planning_bill_spend',
          {'p_block_id': blockId, 'p_from': planningYmd(from), 'p_to': planningYmd(to)}));

  Future<void> deleteItem(String id) => _call('delete_planning_block_item', {'p_id': id});

  Future<PlanningItem> restoreItem(String id) async =>
      PlanningItem.fromJson(await _call('restore_planning_block_item', {'p_id': id}));

  Future<PlanningItem> moveItem(String id, {required String? afterId}) async =>
      PlanningItem.fromJson(await _call('move_planning_block_item', {'p_id': id, 'p_after_id': afterId}));

  // ---- wishes (Round 2) ----

  /// Adds one of the caller's wishes when [version] is null (idempotent by
  /// [id]); otherwise edits the wish read at [version].
  Future<PlanningItem> saveWish({
    required String id,
    required String blockId,
    int? version,
    required Map<String, dynamic> fields,
    String? afterId,
  }) async =>
      PlanningItem.fromJson(await _call('save_planning_wish', {
        'p_id': id, 'p_block_id': blockId, 'p_version': version, 'p_fields': fields, 'p_after_id': afterId,
      }));

  /// "Move to my wishes / {partner}'s wishes" for a wish still to sort.
  Future<PlanningItem> setWishOwner(String id, int version, String owner) async =>
      PlanningItem.fromJson(await _call('set_planning_wish_owner', {'p_id': id, 'p_version': version, 'p_owner': owner}));

  Future<void> deleteWish(String id) => _call('delete_planning_wish', {'p_id': id});

  /// "I'll get this" on / off (secret from the wisher).
  Future<PlanningItem> claimWish(String id, bool on) async =>
      PlanningItem.fromJson(await _call('claim_planning_wish', {'p_id': id, 'p_on': on}));

  Future<PlanningItem> giveWish(String id) async =>
      PlanningItem.fromJson(await _call('give_planning_wish', {'p_id': id}));

  /// "I got it" / "Not yet" on my own wish, or one still to sort.
  Future<PlanningItem> setWishGot(String id, bool on) async =>
      PlanningItem.fromJson(await _call('set_planning_wish_got', {'p_id': id, 'p_on': on}));

  // ---- groceries (Round 3) ----

  /// Starts (or joins) the shopping list's trip; the partner may get one push.
  Future<PlanningShopTrip> startShopTrip(String blockId) async =>
      PlanningShopTrip.fromJson(await _call('start_planning_shop_trip', {'p_block_id': blockId}));

  /// Ends the trip; when [log], the total becomes a shared expense line.
  /// Answers what was really logged (an ended trip answers its stored line).
  Future<PlanningShopResult> endShopTrip({required String tripId, int? totalMinor, required bool log}) async =>
      PlanningShopResult.fromJson(await _call('end_planning_shop_trip', {
        'p_trip_id': tripId,
        'p_total_minor': totalMinor,
        'p_log': log,
      }));

  /// Logs a Done shopping total with no open trip (started offline, or the
  /// trip had already ended unlogged). [itemId] makes a retry harmless;
  /// [paidBy] null means the caller paid.
  Future<PlanningShopResult> logShopTotal({
    required String blockId,
    required int totalMinor,
    required String itemId,
    String? paidBy,
  }) async =>
      PlanningShopResult.fromJson(await _call('log_planning_shop_total', {
        'p_block_id': blockId,
        'p_total_minor': totalMinor,
        'p_item_id': itemId,
        'p_paid_by': paidBy,
      }));

  Future<PlanningWishIdea> saveWishIdea({
    required String id,
    required String blockId,
    int? version,
    required Map<String, dynamic> fields,
  }) async =>
      PlanningWishIdea.fromJson(await _call('save_planning_wish_idea', {
        'p_id': id, 'p_block_id': blockId, 'p_version': version, 'p_fields': fields,
      }));

  Future<void> deleteWishIdea(String id) => _call('delete_planning_wish_idea', {'p_id': id});

  Future<void> dismissWishNotice(String id) => _call('dismiss_planning_wish_notice', {'p_id': id});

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

  // ---- pick lists (Round 6) ----

  /// Hearts [id] (or takes the heart back). The reply is only my heart and
  /// whether we both hearted it; the partner's own heart never comes back.
  /// Round 7: the Date nights category's ideas bank (made on first call).
  Future<PlanningDateNights> getDateNights(String categoryId) async =>
      PlanningDateNights.fromJson(await _call('get_planning_date_nights', {'p_category_id': categoryId}));

  /// Round 7: one of the couple's matched ideas at random, or null with
  /// none. [skip]: the one just shown ("Another").
  Future<PlanningItem?> surpriseDate(String categoryId, {String? skip}) async {
    final r = await _call('surprise_planning_date', {'p_category_id': categoryId, 'p_skip': skip});
    final idea = r['idea'];
    return idea is Map ? PlanningItem.fromJson(Map<String, dynamic>.from(idea)) : null;
  }

  /// Round 7: past date nights, newest first (keyset by date and id).
  Future<PlanningDateLogPage> listDateLog(String categoryId, {DateTime? beforeDate, String? beforeId, int limit = 30}) async =>
      PlanningDateLogPage.fromJson(await _call('list_planning_date_log', {
        'p_category_id': categoryId,
        'p_before_date': beforeDate == null ? null : planningYmd(beforeDate),
        'p_before_id': beforeId,
        'p_limit': limit,
      }));

  /// Date nights v2: the plan from the template, with the idea's note,
  /// link and (when known) date. Retrying with the same [id] returns it.
  Future<PlanningEntryDetail> planDateIdea({
    required String id,
    required String ideaId,
    DateTime? date,
    required String currency,
  }) async =>
      PlanningEntryDetail.fromJson(await _call('plan_planning_date_idea', {
        'p_id': id,
        'p_idea_id': ideaId,
        'p_date': date == null ? null : planningYmd(date),
        'p_currency': currency,
      }));

  /// Date nights v2: per idea in [blockId], the latest past date planned.
  Future<Map<String, DateTime>> ideaLastDates(String blockId) async {
    final r = await _call('list_planning_idea_last_dates', {'p_block_id': blockId});
    return {
      for (final e in r.entries)
        if (e.value is String && DateTime.tryParse(e.value as String) != null)
          e.key: DateTime.parse(e.value as String),
    };
  }

  Future<PlanningLikeState> setLike(String id, bool on) async =>
      PlanningLikeState.fromJson(await _call('set_planning_item_like', {'p_id': id, 'p_on': on}));

  /// Adds (version null) or edits a pick list row: its label and note.
  /// A label already on the list is [PlanningPickDuplicate].
  Future<PlanningItem> savePick({
    required String id,
    required String blockId,
    int? version,
    required String label,
    String? note,
    // Date nights v2: an idea's link ('' clears it).
    String? url,
    String? afterId,
  }) =>
      saveRichItem(
        id: id,
        blockId: blockId,
        version: version,
        fields: {
          'label': label,
          if (note != null) 'note': note,
          if (url != null) 'url': url.isEmpty ? null : url,
        },
        afterId: afterId,
      );

  // ---- goals (Round 5) ----

  /// A goal's history for its chart (no user in it).
  Future<PlanningProgressHistory> progressHistory(String blockId) async =>
      PlanningProgressHistory.fromJson(await _call('get_planning_progress_history', {'p_block_id': blockId}));

  /// My "How's it going?" line for this week (replaces this week's).
  Future<void> saveGoalCheckin(String blockId, {required String line, required PlanningFeeling feeling}) =>
      _call('save_planning_goal_checkin', {'p_block_id': blockId, 'p_line': line, 'p_feeling': feeling.name});

  Future<void> deleteGoalCheckin(String id) => _callValue('delete_planning_goal_checkin', {'p_id': id});

  /// I have seen this goal's celebration.
  Future<void> markCelebrationSeen(String entryId) =>
      _callValue('mark_planning_goal_celebration_seen', {'p_entry_id': entryId});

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

  /// Date nights with a placed Where, for the couple map (102800).
  Future<List<PlanningMapPlace>> listMapPlaces(String relationshipId) async {
    return [
      for (final r in await _callRows('list_planning_map_places', {'p_relationship_id': relationshipId}))
        PlanningMapPlace.fromJson(r),
    ];
  }

  /// A video already uploaded with its poster (102700).
  Future<PlanningBlock> addVideo(String blockId, String path, {required int durationMs, required int width, required int height}) async =>
      PlanningBlock.fromJson(await _call('add_planning_video', {
        'p_block_id': blockId,
        'p_path': path,
        'p_duration_ms': durationMs,
        'p_width': width,
        'p_height': height,
      }));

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
