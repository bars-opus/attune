// Where the journal's outbox state is kept on the phone: one encrypted
// envelope per account (plan docs/superpowers/plans/2026-12-05-journal-offline-search.md,
// Task 5). The envelope is written by JournalOutboxStore, which encrypts it
// first; a backend never sees plaintext.
import 'journal_outbox_backend_stub.dart'
    if (dart.library.io) 'journal_outbox_backend_io.dart';

abstract class JournalOutboxBackend {
  /// [userId]'s envelope, or null when there is none.
  Future<String?> read(String userId);

  Future<void> write(String userId, String envelope);

  /// Every account's envelope, gone (sign-out, quick exit).
  Future<void> clearAll();
}

/// In memory: tests, and platforms without files.
class MemoryJournalOutboxBackend implements JournalOutboxBackend {
  final rows = <String, String>{};

  @override
  Future<String?> read(String userId) async => rows[userId];

  @override
  Future<void> write(String userId, String envelope) async =>
      rows[userId] = envelope;

  @override
  Future<void> clearAll() async => rows.clear();
}

JournalOutboxBackend createDefaultJournalOutboxBackend() =>
    createJournalOutboxBackend();
