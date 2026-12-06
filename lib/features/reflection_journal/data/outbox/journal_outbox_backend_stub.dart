import 'journal_outbox_backend.dart';

JournalOutboxBackend createJournalOutboxBackend() =>
    MemoryJournalOutboxBackend();
