// What the journal's outbox holds (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 7): the
// writing not yet on the server, and the clashes kept for the next visit.
// Serialised to JSON inside the encrypted envelope (journal_outbox_store.dart).
import '../models/journal_entry.dart';
import '../models/journal_note.dart';

List<Map<String, dynamic>> _ops(Object? v) => [
  for (final op in (v as List? ?? const []))
    Map<String, dynamic>.from(op as Map),
];

/// One change waiting for the server.
sealed class JournalOp {
  const JournalOp({required this.opId, required this.entryId});
  final String opId;
  final String entryId;

  Map<String, dynamic> toJson();

  static JournalOp? fromJson(Map<String, dynamic> j) {
    final opId = j['op_id'] as String;
    final entryId = j['entry_id'] as String;
    switch (j['type']) {
      case 'create':
        return CreateEntryOp(
          opId: opId,
          entryId: entryId,
          blockId: j['block_id'] as String,
          promptUsed: j['prompt_used'] as String?,
          createdAt: DateTime.parse(j['created_at'] as String),
        );
      case 'text':
        return SaveTextOp(
          opId: opId,
          entryId: entryId,
          blockId: j['block_id'] as String,
          baseVersion: (j['base_version'] as num).toInt(),
          ops: _ops(j['ops']),
        );
      case 'title':
        return SaveTitleOp(
          opId: opId,
          entryId: entryId,
          baseVersion: (j['base_version'] as num).toInt(),
          title: j['title'] as String?,
          ifUntitled: j['if_untitled'] as bool? ?? false,
        );
      case 'split':
        return SplitOp(
          opId: opId,
          entryId: entryId,
          blockId: j['block_id'] as String,
          baseVersion: (j['base_version'] as num).toInt(),
          before: _ops(j['before']),
          after: _ops(j['after']),
          afterId: j['after_id'] as String,
        );
      case 'reflect':
        return ReflectOp(
          opId: opId,
          entryId: entryId,
          attempts: (j['attempts'] as num?)?.toInt() ?? 0,
        );
    }
    return null;
  }
}

/// A new entry, created with ids made on the phone (safe to send again).
final class CreateEntryOp extends JournalOp {
  const CreateEntryOp({
    required super.opId,
    required super.entryId,
    required this.blockId,
    this.promptUsed,
    required this.createdAt,
  });
  final String blockId;
  final String? promptUsed;
  final DateTime createdAt;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'create',
    'op_id': opId,
    'entry_id': entryId,
    'block_id': blockId,
    'prompt_used': promptUsed,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}

/// A text block's latest words (edits fold into one per block).
final class SaveTextOp extends JournalOp {
  const SaveTextOp({
    required super.opId,
    required super.entryId,
    required this.blockId,
    required this.baseVersion,
    required this.ops,
  });
  final String blockId;
  final int baseVersion;
  final List<Map<String, dynamic>> ops;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'text',
    'op_id': opId,
    'entry_id': entryId,
    'block_id': blockId,
    'base_version': baseVersion,
    'ops': ops,
  };
}

/// The title; [ifUntitled] for an auto-title (never over a title set elsewhere).
final class SaveTitleOp extends JournalOp {
  const SaveTitleOp({
    required super.opId,
    required super.entryId,
    required this.baseVersion,
    this.title,
    this.ifUntitled = false,
  });
  final int baseVersion;
  final String? title;
  final bool ifUntitled;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'title',
    'op_id': opId,
    'entry_id': entryId,
    'base_version': baseVersion,
    'title': title,
    'if_untitled': ifUntitled,
  };
}

/// Long text: the block keeps [before]; [after] goes on in block [afterId].
final class SplitOp extends JournalOp {
  const SplitOp({
    required super.opId,
    required super.entryId,
    required this.blockId,
    required this.baseVersion,
    required this.before,
    required this.after,
    required this.afterId,
  });
  final String blockId;
  final int baseVersion;
  final List<Map<String, dynamic>> before;
  final List<Map<String, dynamic>> after;
  final String afterId;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'split',
    'op_id': opId,
    'entry_id': entryId,
    'block_id': blockId,
    'base_version': baseVersion,
    'before': before,
    'after': after,
    'after_id': afterId,
  };
}

/// One reflection (it carries the crisis check) once the entry's writing
/// has reached the server.
final class ReflectOp extends JournalOp {
  const ReflectOp({
    required super.opId,
    required super.entryId,
    this.attempts = 0,
  });
  final int attempts;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'reflect',
    'op_id': opId,
    'entry_id': entryId,
    'attempts': attempts,
  };
}

/// Writing that could not simply be saved: a clash with another device
/// ([kept] false), or a part the server refused ([kept] true). Kept until
/// the person chooses on the conflict sheet; never dropped.
class JournalConflict {
  const JournalConflict({
    required this.id,
    required this.entryId,
    this.blockId,
    this.mineOps,
    this.mineTitle,
    required this.theirsText,
    required this.theirsVersion,
    this.kept = false,
    this.gone = false,
  });

  factory JournalConflict.fromJson(Map<String, dynamic> j) => JournalConflict(
    id: j['id'] as String,
    entryId: j['entry_id'] as String,
    blockId: j['block_id'] as String?,
    mineOps: j['mine_ops'] == null ? null : _ops(j['mine_ops']),
    mineTitle: j['mine_title'] as String?,
    theirsText: j['theirs_text'] as String? ?? '',
    theirsVersion: (j['theirs_version'] as num).toInt(),
    kept: j['kept'] as bool? ?? false,
    gone: j['gone'] as bool? ?? false,
  );

  final String id;
  final String entryId;

  /// Null: the title.
  final String? blockId;
  final List<Map<String, dynamic>>? mineOps;
  final String? mineTitle;
  final String theirsText;
  final int theirsVersion;
  final bool kept;

  /// The part was removed on another device (the entry is still there):
  /// keeping mine adds the words back as a new part.
  final bool gone;

  bool get isTitle => blockId == null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'entry_id': entryId,
    'block_id': blockId,
    'mine_ops': mineOps,
    'mine_title': mineTitle,
    'theirs_text': theirsText,
    'theirs_version': theirsVersion,
    'kept': kept,
    'gone': gone,
  };
}

Map<String, dynamic> journalBlockToJson(JournalBlock b) => {
  'id': b.id,
  'entry_id': b.entryId,
  'position': b.position,
  'kind': b.kind,
  'payload': b.payload,
  'plain_text': b.plainText,
  'version': b.version,
};

Map<String, dynamic> journalDetailToJson(JournalEntryDetail d) => {
  'entry': d.entry.toJson(),
  'blocks': [for (final b in d.blocks) journalBlockToJson(b)],
};

/// A detail that is only on this phone so far.
JournalEntryDetail journalLocalDetail({
  required String entryId,
  required String blockId,
  required String userId,
  String? prompt,
  required DateTime at,
}) => JournalEntryDetail(
  entry: JournalEntry(
    id: entryId,
    userId: userId,
    content: '',
    promptUsed: prompt,
    createdAt: at,
    updatedAt: at,
  ),
  blocks: [
    JournalBlock(
      id: blockId,
      entryId: entryId,
      position: 0,
      kind: 'text',
      payload: const {
        'delta': [
          {'insert': '\n'},
        ],
      },
      plainText: '',
      version: 1,
    ),
  ],
);
