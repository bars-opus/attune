// Personal journal offline + search round (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 4): the
// flag, the entry's title version and the search page.
import 'package:attune/core/flags/journal_offline_search_flag.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('an entry reads its title version (missing is 1)', () {
    final base = {
      'id': 'e1',
      'user_id': 'u1',
      'content': '',
      'created_at': '2026-12-05T10:00:00Z',
      'updated_at': '2026-12-05T10:00:00Z',
    };
    expect(JournalEntry.fromJson(base).titleVersion, 1);
    final e = JournalEntry.fromJson({...base, 'title_version': 4});
    expect(e.titleVersion, 4);
    expect(e.toJson()['title_version'], 4);
    expect(e.copyWith(titleVersion: 5).titleVersion, 5);
  });

  test('a search page reads hits with their excerpt', () {
    final page = JournalSearchPage.fromJson({
      'results': [
        {
          'id': 'e1',
          'title': null,
          'snippet': 'Morning walk',
          'has_photo': false,
          'pinned': false,
          'created_at': '2026-12-05T10:00:00Z',
          'updated_at': '2026-12-05T10:00:00Z',
          'excerpt': '…by the sea, a morning walk…',
        },
      ],
      'has_more': true,
    });
    expect(page.hasMore, isTrue);
    expect(page.results.single.summary.id, 'e1');
    expect(page.results.single.excerpt, '…by the sea, a morning walk…');
  });

  group('the journal_offline_search flag', () {
    Future<ProviderContainer> container(Map<String, Object> stored, Future<bool> Function() reader) async {
      SharedPreferences.setMockInitialValues(stored);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        journalOfflineSearchFlagReaderProvider.overrideWithValue(reader),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('on when the server says so, and remembered', () async {
      final c = await container({}, () async => true);
      expect(await c.read(journalOfflineSearchEnabledProvider.future), isTrue);
      expect(c.read(journalOfflineSearchOnProvider), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(kJournalOfflineSearchFlagCacheKey), isTrue);
    });

    test('offline: the last known value answers', () async {
      final c = await container({kJournalOfflineSearchFlagCacheKey: false}, () async => throw Exception('offline'));
      expect(await c.read(journalOfflineSearchEnabledProvider.future), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(kJournalOfflineSearchFlagCacheKey), isFalse);
    });

    test('nothing known and no server: off', () async {
      final c = await container({}, () async => throw Exception('offline'));
      c.listen(journalOfflineSearchOnProvider, (_, __) {});
      await expectLater(c.read(journalOfflineSearchEnabledProvider.future), throwsException);
      expect(c.read(journalOfflineSearchOnProvider), isFalse);
    });
  });
}
