// The journal with the offline round on (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md): the flag,
// an in-memory encrypted outbox, a signed-in account and a connectivity
// stream the test drives.
import 'dart:async';

import 'package:attune/core/flags/journal_offline_search_flag.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_backend.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_journal.dart';

class OfflineJournal {
  OfflineJournal({this.on = true});
  final bool on;
  final backend = MemoryJournalOutboxBackend();
  final online = StreamController<bool>.broadcast();

  List<Override> get overrides => [
    journalOfflineSearchOnProvider.overrideWithValue(on),
    journalOutboxStoreProvider.overrideWithValue(JournalOutboxStore.forTesting(backend)),
    journalConnectivityProvider.overrideWithValue(online.stream),
    journalAccountProvider.overrideWithValue(fakeJournalUser),
  ];
}

ProviderContainer journalContainer(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(Navigator).first));

JournalSync journalSync(WidgetTester t) => journalContainer(t).read(journalSyncProvider)!;

/// Lets the outbox finish what it is doing (no timers in the fakes).
Future<void> drainJournal(WidgetTester t) async {
  await journalSync(t).drain(quick: true);
  await t.pumpAndSettle();
}
