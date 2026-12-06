import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/reflection_journal/data/cache/reflection_journal_cache.dart';
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/chat/data/cache/chat_cache_cipher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _userA = 'user-aaa';
const _userB = 'user-bbb';

JournalEntry _entry(String id, {String content = 'entry content'}) {
  return JournalEntry(
    id: id,
    userId: _userA,
    content: content,
    promptUsed: 'What made today good?',
    tone: 'reflective',
    createdAt: DateTime.utc(2026, 8, 1, 9),
    updatedAt: DateTime.utc(2026, 8, 1, 9),
  );
}

Future<ReflectionJournalCache> _makeCache() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      journalCacheCipherProvider.overrideWithValue(() async => ChatCacheCipher.forTesting()),
    ],
  );
  addTearDown(container.dispose);
  final cache = container.read(reflectionJournalCacheProvider);
  await cache.ready();
  return cache;
}

void main() {
  group('ReflectionJournalCache', () {
    test('the cache keeps list summaries, never the full text', () async {
      final cache = await _makeCache();
      final long = 'word ' * 100;
      await cache.writeEntries(_userA, [_entry('long', content: long)]);
      final read = cache.readEntries(_userA).single;
      expect(read.content.length, lessThanOrEqualTo(80));
      expect(long.startsWith(read.content.substring(0, 20)), isTrue);
    });

    test('round-trips every field an entry carries', () async {
      final cache = await _makeCache();
      final original = _entry('e1', content: 'Today I felt calmer.');

      await cache.writeEntries(_userA, [original]);
      final restored = cache.readEntries(_userA).single;

      expect(restored.id, original.id);
      expect(restored.userId, original.userId);
      expect(restored.content, original.content);
      expect(restored.promptUsed, original.promptUsed);
      expect(restored.tone, original.tone);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
    });

    test('handles null promptUsed/tone', () async {
      final cache = await _makeCache();
      final noPrompt = JournalEntry(
        id: 'e2',
        userId: _userA,
        content: 'no prompt used',
        promptUsed: null,
        tone: null,
        createdAt: DateTime.utc(2026, 8, 1),
        updatedAt: DateTime.utc(2026, 8, 1),
      );

      await cache.writeEntries(_userA, [noPrompt]);
      final restored = cache.readEntries(_userA).single;

      expect(restored.promptUsed, isNull);
      expect(restored.tone, isNull);
    });

    test('returns empty on a cold miss', () async {
      final cache = await _makeCache();
      expect(cache.readEntries(_userA), isEmpty);
    });

    test('isolates users', () async {
      final cache = await _makeCache();
      await cache.writeEntries(_userA, [_entry('a')]);

      expect(cache.readEntries(_userB), isEmpty);
      expect(cache.readEntries(_userA), isNotEmpty);
    });

    test('treats a corrupt payload as a miss', () async {
      SharedPreferences.setMockInitialValues({
        'reflection_journal_cache_${_userA}_entries_enc': 'not valid json{{',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          journalCacheCipherProvider.overrideWithValue(() async => ChatCacheCipher.forTesting()),
        ],
      );
      addTearDown(container.dispose);
      final cache = container.read(reflectionJournalCacheProvider);
      await cache.ready();

      expect(cache.readEntries(_userA), isEmpty);
    });

    test('overwrites rather than appending on repeat writes', () async {
      final cache = await _makeCache();

      await cache.writeEntries(_userA, [_entry('first')]);
      await cache.writeEntries(_userA, [_entry('second')]);

      final restored = cache.readEntries(_userA);
      expect(restored, hasLength(1));
      expect(restored.single.id, 'second');
    });
  });

  group('encrypted on the phone (final review I9)', () {
    test('no title or first words are stored in plain text', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = ReflectionJournalCache(prefs, cipher: () async => ChatCacheCipher.forTesting());
      await cache.writeEntries(_userA, [
        JournalEntry(
          id: 'e1', userId: _userA, content: 'my secret words', title: 'Private title',
          createdAt: DateTime.utc(2026, 8, 1), updatedAt: DateTime.utc(2026, 8, 1)),
      ]);
      final stored = [for (final k in prefs.getKeys()) prefs.get(k).toString()].join();
      expect(stored, isNot(contains('my secret words')));
      expect(stored, isNot(contains('Private title')));
      expect(prefs.getKeys().every((k) => k.startsWith('reflection_journal_cache_')), isTrue);
      expect(cache.readEntries(_userA).single.title, 'Private title');
    });

    test('no key: nothing cached, nothing read (fail closed)', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = ReflectionJournalCache(prefs, cipher: () async => null);
      await cache.writeEntries(_userA, [_entry('e1')]);
      expect(prefs.getKeys(), isEmpty);
      expect(cache.readEntries(_userA), isEmpty);
    });

    test('an old plain-text cache is deleted on upgrade', () async {
      SharedPreferences.setMockInitialValues({
        'reflection_journal_cache_${_userA}_entries': '{"v":2,"rows":[{"title":"Old title"}]}',
        'theme': 'dark',
      });
      final prefs = await SharedPreferences.getInstance();
      ReflectionJournalCache(prefs, cipher: () async => ChatCacheCipher.forTesting());
      expect(prefs.getKeys(), {'theme'});
    });
  });
}
