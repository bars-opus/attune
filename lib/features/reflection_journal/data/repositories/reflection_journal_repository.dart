import 'package:attune/features/reflection_journal/data/models/journal_analysis.dart';
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class JournalNotFound implements Exception {
  const JournalNotFound();
}

class JournalLimitReached implements Exception {
  const JournalLimitReached();
}

class JournalTooLong implements Exception {
  const JournalTooLong();
}

/// The step needs the server and this phone is offline (or the entry's
/// writing hasn't reached it yet).
class JournalOffline implements Exception {
  const JournalOffline();
}

class ReflectionJournalRepository {
  ReflectionJournalRepository(this._supabase);

  final SupabaseClient _supabase;

  /// The signed-in account (null signed out).
  String? get currentUserId => _supabase.auth.currentUser?.id;

  /// The latest entry only (what the Conversations row and J1 read), as a
  /// summary: its snippet, never its full text (audit I-4: no entry's whole
  /// writing is read, or cached on the phone, for a one-line row).
  Future<List<JournalEntry>> getEntries() async {
    final userId = currentUserId;
    if (userId == null) return [];
    final page = await listEntries(limit: 1);
    final rows = [...page.pinned, ...page.entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final r = rows.firstOrNull;
    if (r == null) return [];
    return [
      JournalEntry(
        id: r.id,
        userId: userId,
        content: r.snippet,
        title: r.title,
        tone: r.tone,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
        pinnedAt: r.pinned ? r.updatedAt : null,
      ),
    ];
  }

  /// Hidden (soft delete) so Undo can bring it back; purged after.
  Future<void> deleteEntry(String entryId) => _rpc('delete_journal_entry', {'p_entry_id': entryId});

  Future<JournalAnalysis> analyseEntry(String entryId) async {
    final response = await _supabase.functions.invoke(
      'analyse-journal-entry',
      body: {'action': 'analyse_entry', 'entry_id': entryId},
    );
    return JournalAnalysis.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<({String status, String? summary, int entryCount})>
  getPatterns() async {
    final response = await _supabase.functions.invoke(
      'analyse-journal-entry',
      body: {'action': 'get_patterns'},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return (
      status: data['status'] as String,
      summary: data['summary'] as String?,
      entryCount: data['entry_count'] as int? ?? 0,
    );
  }

  Future<dynamic> _rpc(String fn, Map<String, dynamic> params) async {
    try {
      return await _supabase.rpc(fn, params: params);
    } on PostgrestException catch (e) {
      final m = e.message;
      if (m.contains('journal:not_found')) throw const JournalNotFound();
      if (m.contains('journal:limit')) throw const JournalLimitReached();
      if (m.contains('journal:too_long')) throw const JournalTooLong();
      rethrow;
    }
  }

  Map<String, dynamic> _map(dynamic v) => Map<String, dynamic>.from(v as Map);

  Future<JournalListPage> listEntries({DateTime? before, int limit = 30}) async => JournalListPage.fromJson(
    _map(await _rpc('list_journal_entries', {'p_before': before?.toUtc().toIso8601String(), 'p_limit': limit})),
  );

  /// With [entryId]/[blockId] (made on the phone) the call is safe to repeat:
  /// an entry already created comes back as it is. [createdAt]: when it was
  /// written (offline), clamped by the server.
  Future<JournalEntryDetail> createEntryV2({String? promptUsed, String? entryId, String? blockId, DateTime? createdAt}) async =>
      JournalEntryDetail.fromJson(_map(await _rpc('create_journal_entry_v2', {
        'p_prompt_used': promptUsed,
        if (entryId != null) 'p_entry_id': entryId,
        if (blockId != null) 'p_block_id': blockId,
        if (createdAt != null) 'p_created_at': createdAt.toUtc().toIso8601String(),
      })));

  /// The title, version-checked: `saved`, `kept` ([ifUntitled] and a title
  /// is already set) or `conflict` (the entry carries theirs).
  Future<({String status, JournalEntry entry})> saveTitle(String entryId, int version, String? title, {bool ifUntitled = false}) async {
    final r = _map(await _rpc('save_journal_title', {
      'p_entry_id': entryId,
      'p_version': version,
      'p_title': title,
      'p_if_untitled': ifUntitled,
    }));
    return (status: r['status'] as String, entry: JournalEntry.fromJson(_map(r['entry'])));
  }

  /// One step: the text block keeps [before], then an optional middle block,
  /// then [after] as a new text block ([afterId]; safe to repeat).
  Future<({String status, JournalEntryDetail? detail, JournalBlock? block})> splitBlock(
    String blockId,
    int version, {
    required List<Map<String, dynamic>> before,
    required List<Map<String, dynamic>> after,
    required String afterId,
    String? midKind,
    Map<String, dynamic>? midPayload,
    String? midId,
  }) async {
    final r = _map(await _rpc('split_journal_block', {
      'p_block_id': blockId,
      'p_version': version,
      'p_before': before,
      'p_after': after,
      'p_after_id': afterId,
      'p_mid_kind': midKind,
      'p_mid_payload': midPayload,
      'p_mid_id': midId,
    }));
    return (
      status: r['status'] as String,
      detail: r['detail'] == null ? null : JournalEntryDetail.fromJson(_map(r['detail'])),
      block: r['block'] == null ? null : JournalBlock.fromJson(_map(r['block'])),
    );
  }

  /// The owner's own entries matching [query] (title and text), newest first.
  Future<JournalSearchPage> searchEntries(String query, {DateTime? before, int limit = 20}) async =>
      JournalSearchPage.fromJson(_map(await _rpc('search_journal_entries', {
        'p_query': query,
        'p_before': before?.toUtc().toIso8601String(),
        'p_limit': limit,
      })));

  Future<JournalEntryDetail> getEntryDetail(String entryId) async =>
      JournalEntryDetail.fromJson(_map(await _rpc('get_journal_entry', {'p_entry_id': entryId})));

  Future<JournalEntry> rename(String entryId, String? title) async =>
      JournalEntry.fromJson(_map(await _rpc('rename_journal_entry', {'p_entry_id': entryId, 'p_title': title})));

  Future<void> setPinned(String entryId, bool pinned) =>
      _rpc('set_journal_pin', {'p_entry_id': entryId, 'p_pinned': pinned});

  Future<({String status, JournalBlock block})> saveText(
    String blockId,
    int version,
    List<Map<String, dynamic>> ops,
  ) async {
    final r = _map(await _rpc('save_journal_text', {'p_block_id': blockId, 'p_version': version, 'p_delta': ops}));
    return (status: r['status'] as String, block: JournalBlock.fromJson(_map(r['block'])));
  }

  Future<JournalBlock> insertBlock(
    String entryId, {
    String? afterId,
    required String kind,
    required Map<String, dynamic> payload,
  }) async => JournalBlock.fromJson(_map(await _rpc('insert_journal_block', {
    'p_entry_id': entryId,
    'p_after': afterId,
    'p_kind': kind,
    'p_payload': payload,
  })));

  Future<void> deleteBlock(String blockId) => _rpc('delete_journal_block', {'p_block_id': blockId});

  Future<void> moveBlock(String blockId, int to) => _rpc('move_journal_block', {'p_block_id': blockId, 'p_to': to});

  Future<void> restoreEntry(String entryId) => _rpc('restore_journal_entry', {'p_entry_id': entryId});

  Future<void> purgeEntry(String entryId) => _rpc('purge_journal_entry', {'p_entry_id': entryId});

  Future<int> purgeMyDeleted() async => (await _rpc('purge_my_deleted_journal_entries', const {}) as num).toInt();
}
