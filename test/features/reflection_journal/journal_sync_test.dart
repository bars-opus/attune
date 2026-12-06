// The journal's sync engine (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 7):
// queued writing, replay, conflicts kept, one reflection after sync.
import 'dart:async';
import 'dart:io' show SocketException;

import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:fake_async/fake_async.dart';
import 'package:attune/features/reflection_journal/data/models/journal_analysis.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_backend.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/data/repositories/reflection_journal_repository.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_journal.dart';

List<Map<String, dynamic>> words(String t) => [
  {'insert': '$t\n'},
];

class _TooLongRepo extends FakeJournalRepository {
  @override
  Future<({String status, JournalBlock block})> saveText(String blockId, int version, List<Map<String, dynamic>> ops) async =>
      throw const JournalTooLong();
}

void main() {
  late FakeJournalRepository repo;
  late MemoryJournalOutboxBackend backend;
  late List<String> reflected;

  JournalSync make({FakeJournalRepository? r, JournalOutboxStore? store, String user = fakeJournalUser}) => JournalSync(
    store: store ?? JournalOutboxStore.forTesting(backend),
    repo: r ?? repo,
    userId: user,
    onAnalysis: (id, JournalAnalysis _) => reflected.add(id),
  );

  setUp(() {
    repo = FakeJournalRepository();
    backend = MemoryJournalOutboxBackend();
    reflected = [];
  });

  String firstBlock(String entryId) => repo.blocks[entryId]!.first.id;

  test('offline save is queued and lands later', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    final r = await s.saveTextNow(e.id, b, 1, words('written on the bus'));
    expect(r, isA<NoteSaved>().having((x) => x.version, 'version', 1));
    expect(s.pendingEntries, {e.id});
    expect(backend.rows[fakeJournalUser], isNot(contains('written on the bus')));
    repo.offline = false;
    await s.drain(quick: true);
    expect(repo.blocks[e.id]!.first.plainText, 'written on the bus');
    expect(s.pendingEntries, isEmpty);
    expect(reflected, [e.id]);
  });

  test('edits fold into one op with the oldest base', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    for (final t in ['one', 'one two', 'one two three']) {
      await s.saveText(e.id, b, 1, words(t));
    }
    expect(s.queuedCount, 1);
    repo.offline = false;
    await s.drain(quick: true);
    expect(repo.blocks[e.id]!.first.version, 2);
    expect(repo.saves, ['one two three']);
  });

  test('replay after a landed-but-unanswered save is saved', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.loseNextSaveAnswer = true;
    final r = await s.saveTextNow(e.id, b, 1, words('landed'));
    expect(r, isA<NoteSaved>());
    await s.drain(quick: true);
    expect(s.conflictsFor(e.id), isEmpty);
    expect(s.pendingEntries, isEmpty);
    expect(repo.blocks[e.id]!.first.plainText, 'landed');
  });

  test('stale replay is kept as a conflict', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    await s.saveText(e.id, b, 1, words('mine, offline'));
    repo.offline = false;
    await repo.saveText(b, 1, words('theirs, other phone'));
    repo.calls.clear();
    await s.drain(quick: true);
    final c = s.conflictsFor(e.id).single;
    expect(c.blockId, b);
    expect(c.theirsText, 'theirs, other phone');
    expect(c.theirsVersion, 2);
    expect(c.mineOps!.single['insert'], 'mine, offline\n');
    expect(repo.blocks[e.id]!.first.plainText, 'theirs, other phone');
    expect(s.queuedCount, 0);
    await s.removeConflict(c.id);
    expect(s.conflictsFor(e.id), isEmpty);
  });

  test('the open editor gets its clash as a conflict, not stored', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    await repo.saveText(b, 1, words('theirs'));
    final r = await s.saveTextNow(e.id, b, 1, words('mine'));
    expect(r, isA<NoteConflict>().having((x) => x.plainText, 'theirs', 'theirs'));
    expect(s.conflictsFor(e.id), isEmpty);
  });

  test('new entry offline: create then text, in order, once', () async {
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    final d = s.newLocal(entryId: 'e-local', blockId: 'b-local', prompt: 'What stayed with you?');
    expect(s.isLocalNew('e-local'), isTrue);
    expect(d.blocks.single.id, 'b-local');
    repo.offline = true;
    await s.saveText('e-local', 'b-local', 1, words('first words'));
    expect(s.isLocalNew('e-local'), isFalse);
    expect(s.localDetail('e-local')!.blocks.single.plainText, 'first words');
    expect(s.localSummaries().single.id, 'e-local');
    repo.offline = false;
    await s.drain(quick: true);
    expect(repo.calls.where((c) => c != 'getEntryDetail').take(2), ['create_journal_entry_v2', 'save_journal_text']);
    expect(repo.entries['e-local']!.promptUsed, 'What stayed with you?');
    expect(repo.blocks['e-local']!.single.plainText, 'first words');
    repo.calls.clear();
    await s.drain(quick: true);
    expect(repo.calls, isEmpty);
    expect(s.localSummaries(), isEmpty);
  });

  test('an untouched new entry sends nothing', () async {
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    s.newLocal(entryId: 'e-x', blockId: 'b-x');
    s.forgetNew('e-x');
    await s.drain(quick: true);
    expect(repo.calls, isEmpty);
  });

  test('title: manual beats auto, conflict kept', () async {
    final e = repo.addEntry(text: 'start');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    await s.saveTitle(e.id, 1, 'Typed title');
    await s.saveTitle(e.id, 1, 'First line', ifUntitled: true);
    expect(s.queuedCount, 1);
    repo.offline = false;
    await s.drain(quick: true);
    expect(repo.entries[e.id]!.title, 'Typed title');

    // Another device renamed it since.
    repo.offline = true;
    await s.saveTitle(e.id, 2, 'Mine again');
    repo.offline = false;
    await repo.saveTitle(e.id, 2, 'Theirs');
    await s.drain(quick: true);
    final c = s.conflictsFor(e.id).single;
    expect(c.isTitle, isTrue);
    expect(c.mineTitle, 'Mine again');
    expect(c.theirsText, 'Theirs');
  });

  test('title-only edit is reflected', () async {
    final e = repo.addEntry(text: 'start');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    await s.saveTitle(e.id, 1, 'Only a title');
    await s.drain(quick: true);
    expect(reflected, [e.id]);
  });

  test('split chain lands in order', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    final snap = await repo.getEntryDetail(e.id);
    repo.offline = true;
    await s.split(e.id, b, 1, [words('one'), words('two'), words('three')], ['t1', 't2'], snapshot: snap);
    await s.saveText(e.id, 't2', 1, words('three and more'));
    expect(s.localDetail(e.id)!.blocks.map((x) => x.plainText), ['one', 'two', 'three and more']);
    repo.offline = false;
    await s.drain(quick: true);
    expect(repo.blocks[e.id]!.map((x) => x.plainText), ['one', 'two', 'three and more']);
    expect(repo.blocks[e.id]!.map((x) => x.id), [b, 't1', 't2']);
    expect(s.conflictsFor(e.id), isEmpty);
    // The editor of the first block still holds version 1: it is rebased.
    expect(s.baseFor(b, 1), 2);
  });

  test('too long is kept, not lost', () async {
    final r = _TooLongRepo();
    final e = r.addEntry(text: 'start');
    final s = make(r: r);
    addTearDown(s.dispose);
    await s.start();
    await s.saveText(e.id, r.blocks[e.id]!.first.id, 1, words('a very long text'));
    await s.drain(quick: true);
    final c = s.conflictsFor(e.id).single;
    expect(c.kept, isTrue);
    expect(c.mineOps!.single['insert'], 'a very long text\n');
  });

  test('no reflection while the entry is open', () async {
    final e = repo.addEntry(text: 'start');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    s.opened(e.id);
    await s.saveTextNow(e.id, firstBlock(e.id), 1, words('open'));
    await s.drain(quick: true);
    expect(reflected, isEmpty);
    s.closed(e.id);
    await s.drain(quick: true);
    expect(reflected, [e.id]);
    await s.drain(quick: true);
    expect(reflected, [e.id]);
  });

  test('survives a restart: a new store over the same backend replays', () async {
    final e = repo.addEntry(text: 'start');
    final first = make();
    await first.start();
    repo.offline = true;
    await first.saveText(e.id, firstBlock(e.id), 1, words('before the crash'));
    first.dispose();
    repo.offline = false;
    final second = make(store: JournalOutboxStore.forTesting(backend));
    addTearDown(second.dispose);
    await second.start();
    await second.drain(quick: true);
    expect(repo.blocks[e.id]!.first.plainText, 'before the crash');
  });

  test('sync only reads the signed-in account', () async {
    final e = repo.addEntry(text: 'start');
    final a = make();
    await a.start();
    repo.offline = true;
    await a.saveText(e.id, firstBlock(e.id), 1, words('Ama only'));
    a.dispose();
    final b = make(user: 'user-kofi');
    addTearDown(b.dispose);
    await b.start();
    expect(b.queuedCount, 0);
    expect(b.pendingEntries, isEmpty);
  });

  test('no cipher: saveText returns false', () async {
    final s = make(store: JournalOutboxStore.forTesting(backend, cipherUnavailable: true));
    addTearDown(s.dispose);
    await s.start();
    expect(s.available, isFalse);
    expect(await s.saveText('e', 'b', 1, words('x')), isFalse);
  });

  test('overlay shows queued words on the server copy', () async {
    final e = repo.addEntry(text: 'server words');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    await s.saveText(e.id, firstBlock(e.id), 1, words('newer words'));
    repo.offline = false;
    final server = await repo.getEntryDetail(e.id);
    final shown = s.overlay(server);
    expect(shown.blocks.first.plainText, 'newer words');
    expect(shown.blocks.first.version, 1);
  });

  // ---- final review fixes ----

  for (final blip in <(String, Object)>[
    ('a 503', const PostgrestException(message: 'Service Unavailable', code: '503')),
    ('an expired session', const PostgrestException(message: 'JWT expired', code: 'PGRST301')),
    ('no session yet', const PostgrestException(message: 'journal:unauthenticated', code: 'P0001')),
    ('a 429', const PostgrestException(message: 'Too Many Requests', code: '429')),
  ]) {
    test('C1: ${blip.$1} on an offline-made entry: it survives and lands later', () async {
      var refreshed = 0;
      final s = JournalSync(
        store: JournalOutboxStore.forTesting(backend),
        repo: repo,
        userId: fakeJournalUser,
        onAnalysis: (id, JournalAnalysis _) => reflected.add(id),
        onSessionExpired: () async => refreshed++,
      );
      addTearDown(s.dispose);
      await s.start();
      s.newLocal(entryId: 'e-new', blockId: 'b-new');
      repo.offline = true;
      await s.saveText('e-new', 'b-new', 1, words('written on a train'));
      await s.saveTitle('e-new', 1, 'Train');
      repo.offline = false;
      repo.failNext['create_journal_entry_v2'] = [blip.$2];
      await s.drain(quick: true);
      expect(s.pendingEntries, {'e-new'}, reason: 'kept, not dropped');
      expect(s.conflictsFor('e-new'), isEmpty);
      expect(s.localDetail('e-new')!.blocks.single.plainText, 'written on a train');
      if (blip.$1 == 'an expired session') expect(refreshed, 1);
      await s.drain(quick: true);
      expect(repo.blocks['e-new']!.single.plainText, 'written on a train');
      expect(repo.entries['e-new']!.title, 'Train');
      expect(s.pendingEntries, isEmpty);
    });
  }

  test('C1: a 503 on a save is retried, never a "couldn\'t be saved" conflict', () async {
    final e = repo.addEntry(text: 'start');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.failNext['save_journal_text'] = [const PostgrestException(message: 'Bad Gateway', code: '502')];
    await s.saveText(e.id, firstBlock(e.id), 1, words('kept through a blip'));
    await s.drain(quick: true);
    expect(s.conflictsFor(e.id), isEmpty);
    await s.drain(quick: true);
    expect(repo.blocks[e.id]!.first.plainText, 'kept through a blip');
  });

  test('C1: a create the server truly refuses is kept on the phone, never dropped', () async {
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    s.newLocal(entryId: 'e-bad', blockId: 'b-bad');
    await s.saveText('e-bad', 'b-bad', 1, words('my words'));
    repo.failNext['create_journal_entry_v2'] = [
      const PostgrestException(message: 'journal:invalid_input', code: 'P0001'),
      const PostgrestException(message: 'journal:invalid_input', code: 'P0001'),
    ];
    await s.drain(quick: true);
    await s.drain(quick: true);
    expect(s.localDetail('e-bad')!.blocks.single.plainText, 'my words');
    expect(s.localSummaries().map((x) => x.id), ['e-bad']);
  });

  test('I1: offline reflection failures never use up the tries', () async {
    final e = repo.addEntry(text: 'start');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    final n = JournalSync.maxReflectAttempts + 3;
    repo.failNext['analyse'] = [for (var i = 0; i < n; i++) const SocketException('offline')];
    await s.saveTextNow(e.id, firstBlock(e.id), 1, words('synced'));
    for (var i = 1; i < n; i++) {
      await s.drain(quick: true); // the first went with the save
    }
    expect(repo.failNext['analyse'], isEmpty);
    expect(reflected, isEmpty);
    await s.drain(quick: true);
    expect(reflected, [e.id]);
  });

  test('I1: definite refusals still stop after the cap', () async {
    final e = repo.addEntry(text: 'start');
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.failNext['analyse'] = [for (var i = 0; i < JournalSync.maxReflectAttempts; i++) FunctionException(status: 400, details: 'bad')];
    await s.saveTextNow(e.id, firstBlock(e.id), 1, words('synced'));
    for (var i = 1; i < JournalSync.maxReflectAttempts; i++) {
      await s.drain(quick: true); // the first went with the save
    }
    expect(repo.failNext['analyse'], isEmpty);
    repo.calls.clear();
    await s.drain(quick: true);
    expect(reflected, isEmpty);
    expect(repo.calls.where((c) => c == 'analyse'), isEmpty);
  });

  test('I7: words for a part deleted on another device are kept, the entry still there', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    await repo.insertBlock(e.id, kind: 'text', payload: {'delta': words('second part')});
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    await s.saveText(e.id, b, 1, words('typed offline'));
    repo.offline = false;
    await repo.deleteBlock(b);
    await s.drain(quick: true);
    final c = s.conflictsFor(e.id).single;
    expect(c.gone, isTrue);
    expect(c.mineOps!.single['insert'], 'typed offline\n');
  });

  test('I7: the whole entry deleted elsewhere: dropped', () async {
    final e = repo.addEntry(text: 'start');
    final b = firstBlock(e.id);
    final s = make();
    addTearDown(s.dispose);
    await s.start();
    repo.offline = true;
    await s.saveText(e.id, b, 1, words('typed offline'));
    repo.offline = false;
    repo.entries.remove(e.id);
    repo.blocks.remove(e.id);
    await s.drain(quick: true);
    expect(s.conflictsFor(e.id), isEmpty);
    expect(s.pendingEntries, isEmpty);
  });

  test('M3: a send that never answers times out and is retried', () {
    fakeAsync((async) {
      final e = repo.addEntry(text: 'start');
      repo.saveGate = Completer<void>();
      final s = make();
      s.start();
      async.flushMicrotasks();
      s.saveText(e.id, firstBlock(e.id), 1, words('stuck'));
      async.flushMicrotasks();
      expect(s.available, isTrue);
      expect(s.queuedCount, 1);
      var done = false;
      s.drain(quick: true).then((_) => done = true);
      async.elapse(const Duration(seconds: 1));
      expect(done, isFalse, reason: 'still waiting for an answer');
      async.elapse(const Duration(seconds: 30));
      expect(done, isTrue);
      expect(s.pendingEntries, {e.id});
      s.dispose();
    });
  });

  test('keystore not ready at first: the outbox turns on once it is', () async {
    final store = JournalOutboxStore.forTesting(backend, cipherUnavailable: true);
    final s = make(store: store);
    addTearDown(s.dispose);
    await s.start();
    expect(s.available, isFalse);
    store.debugMakeCipherAvailable();
    await s.start();
    expect(s.available, isTrue);
  });
}
