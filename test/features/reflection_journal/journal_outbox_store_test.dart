// The journal's encrypted outbox store (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 5):
// encrypted per user, fail-closed, wiped at sign-out and quick exit.
import 'package:attune/app/device_wipes.dart';
import 'package:attune/core/device/device_wipe_registry.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_backend.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryJournalOutboxBackend backend;
  late JournalOutboxStore store;

  setUp(() {
    backend = MemoryJournalOutboxBackend();
    store = JournalOutboxStore.forTesting(backend);
  });

  test('round trip is encrypted', () async {
    expect(await store.read('ama'), isEmpty);
    expect(await store.write('ama', {'ops': ['Dear diary, today was long']}), isTrue);
    expect(backend.rows['ama'], isNotNull);
    expect(backend.rows['ama'], isNot(contains('Dear diary')));
    expect((await store.read('ama'))!['ops'], ['Dear diary, today was long']);
  });

  test('rows are per user', () async {
    await store.write('ama', {'ops': ['mine']});
    expect(await store.read('kofi'), isEmpty);
  });

  test('no cipher writes nothing', () async {
    final closed = JournalOutboxStore.forTesting(backend, cipherUnavailable: true);
    expect(await closed.write('ama', {'ops': ['words']}), isFalse);
    expect(backend.rows, isEmpty);
    expect(await closed.read('ama'), isNull);
  });

  test('an envelope that cannot be read is unavailable, not empty', () async {
    backend.rows['ama'] = 'not an envelope';
    expect(await store.read('ama'), isNull);
  });

  test('a stale epoch is refused', () async {
    final before = store.epoch;
    await store.wipeAll();
    expect(await store.write('ama', {'ops': []}, expectEpoch: before), isFalse);
    expect(backend.rows, isEmpty);
  });

  test('wipe at sign-out and quick exit', () async {
    final entries = {for (final e in spec1DeviceWipes()) e.id: e};
    for (final id in ['journal.outbox', 'journal.list_cache']) {
      final e = entries[id];
      expect(e, isNotNull, reason: id);
      expect(e!.moments, {WipeMoment.signOut, WipeMoment.quickExit}, reason: id);
      expect(e.protective, isFalse, reason: id);
    }
    final previous = JournalOutboxStore.instance;
    addTearDown(() => JournalOutboxStore.instance = previous);
    JournalOutboxStore.instance = store;
    await store.write('ama', {'ops': ['words']});
    await entries['journal.outbox']!.run();
    expect(backend.rows, isEmpty);
  });
}
