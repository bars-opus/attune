// Cheap fixes (plan docs/superpowers/plans/2026-12-05-journal-offline-search.md,
// Task 11): audit I-4 (the latest-entry read), M-5 (unpin and paging),
// M-13 (the help button's name).
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/data/repositories/reflection_journal_repository.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_journal.dart';
import 'support/journal_offline_support.dart';
import 'support/journal_test_app.dart';

JournalEntrySummary _row(String id, DateTime at, {String? title, String snippet = '', bool pinned = false}) =>
    JournalEntrySummary(id: id, title: title, snippet: snippet, hasPhoto: false, pinned: pinned, createdAt: at, updatedAt: at);

/// The real repository with the list RPC stubbed.
class _ListOnly extends ReflectionJournalRepository {
  _ListOnly(this.page) : super(SupabaseClient('http://localhost', 'anon'));
  final JournalListPage page;
  final asked = <int>[];

  @override
  String? get currentUserId => fakeJournalUser;

  @override
  Future<JournalListPage> listEntries({DateTime? before, int limit = 30}) async {
    asked.add(limit);
    return page;
  }
}

void main() {
  test('I-4: the latest entry is one row with a snippet, never full text', () async {
    final now = DateTime.utc(2026, 12, 5, 12);
    final repo = _ListOnly(JournalListPage(
      pinned: [_row('old-pinned', now.subtract(const Duration(days: 9)), title: 'Pinned', pinned: true)],
      entries: [_row('newest', now, snippet: 'x' * 80)],
      hasMore: true,
    ));
    final got = await repo.getEntries();
    expect(repo.asked, [1]);
    expect(got.map((e) => e.id), ['newest']);
    expect(got.single.userId, fakeJournalUser);
    expect(got.single.content.length, lessThanOrEqualTo(80));
  });

  test('I-4: a newer pinned entry is the latest', () async {
    final now = DateTime.utc(2026, 12, 5, 12);
    final repo = _ListOnly(JournalListPage(
      pinned: [_row('pinned', now, title: 'Pinned', pinned: true)],
      entries: [_row('older', now.subtract(const Duration(days: 1)))],
      hasMore: false,
    ));
    expect((await repo.getEntries()).single.id, 'pinned');
  });

  test('M-5: unpinning an old entry never makes paging skip entries', () async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final now = DateTime.now();
    final ids = <String>[];
    for (var i = 0; i < 40; i++) {
      ids.add(repo.addEntry(title: 'E$i', text: 'x', createdAt: now.subtract(Duration(hours: i))).id);
    }
    final old = repo.addEntry(title: 'Old pinned', text: 'x', pinned: true, createdAt: now.subtract(const Duration(days: 30)));
    final c = ProviderContainer(overrides: [
      reflectionJournalRepositoryProvider.overrideWithValue(repo),
      ...OfflineJournal(on: false).overrides,
    ]);
    addTearDown(c.dispose);
    final list = c.read(journalListProvider.notifier);
    await c.read(journalListProvider.future);
    final pinned = c.read(journalListProvider).requireValue.pinned.single;
    await list.togglePin(pinned);
    await list.loadMore();
    final shown = c.read(journalListProvider).requireValue.entries.map((e) => e.id).toList();
    expect(shown.toSet().length, shown.length, reason: 'no duplicates');
    expect(shown, [...ids, old.id]);
  });

  testWidgets('M-13: the help button is called Journal help', (t) async {
    await pumpJournal(t, repo: FakeJournalRepository(now: DateTime.now()));
    expect(find.byTooltip('Journal help'), findsOneWidget);
    expect(find.byTooltip('Tags'), findsNothing);
  });
}
