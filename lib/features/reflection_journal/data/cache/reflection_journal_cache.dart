// lib/features/reflection_journal/data/cache/reflection_journal_cache.dart
//
// The last-known latest entry, so the Conversations row paints at once on a
// relaunch (and offline). Encrypted with the same per-user-device cipher as
// the journal outbox (ChatCacheCipher, AES-256-GCM, key in the keystore):
// no title or first words ever sit in plain text on the phone (final review
// I9). With no key, nothing is cached and nothing read (fail closed). Wiped
// at sign-out and quick exit by its key prefix (device_wipes.dart).

import 'dart:async';
import 'dart:convert';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/data/cache/chat_cache_cipher.dart';
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ChatCacheCipher?> _keystoreCipher() async {
  try {
    return await ChatCacheCipher.create();
  } catch (e) {
    debugPrint('[journal_cache] no key: ${e.runtimeType}');
    return null;
  }
}

/// Where the cache's key comes from (tests give a fixed one).
final journalCacheCipherProvider = Provider<Future<ChatCacheCipher?> Function()>((_) => _keystoreCipher);

final reflectionJournalCacheProvider = Provider<ReflectionJournalCache>((ref) {
  return ReflectionJournalCache(
    ref.watch(sharedPreferencesProvider),
    cipher: ref.watch(journalCacheCipherProvider),
  );
});

class ReflectionJournalCache {
  ReflectionJournalCache(this.prefs, {Future<ChatCacheCipher?> Function()? cipher})
    : _loadCipher = cipher ?? _keystoreCipher {
    _dropPlainText();
  }

  final SharedPreferences prefs;
  final Future<ChatCacheCipher?> Function() _loadCipher;
  ChatCacheCipher? _cipher;
  Future<ChatCacheCipher?>? _loading;

  static const keyPrefix = 'reflection_journal_cache_';
  static const _suffix = '_entries_enc';
  static const schemaVersion = 3;
  static const maxCachedItems = 20;
  static const maxAge = Duration(hours: 12);

  String _key(String userId) => '$keyPrefix$userId$_suffix';

  /// The plain-text cache of earlier versions, gone (on upgrade too).
  void _dropPlainText() {
    for (final k in prefs.getKeys().toList()) {
      if (k.startsWith(keyPrefix) && !k.endsWith(_suffix)) unawaited(prefs.remove(k));
    }
  }

  /// True once the key is loaded; false (asked again next time) without one.
  Future<bool> ready() async {
    if (_cipher != null) return true;
    final c = await (_loading ??= _loadCipher());
    if (c == null) {
      _loading = null;
      return false;
    }
    _cipher = c;
    return true;
  }

  /// The cached entries; empty on a miss, without a key, past [maxAge], or
  /// when the envelope doesn't open.
  List<JournalEntry> readEntries(String userId) {
    final cipher = _cipher;
    if (cipher == null) {
      unawaited(ready());
      return const [];
    }
    final stored = prefs.getString(_key(userId));
    if (stored == null || stored.isEmpty) return const [];
    try {
      final raw = cipher.decryptString(stored);
      if (raw == null) throw const FormatException('envelope');
      final env = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final at = env['writtenAt'] as int?;
      final age = at == null ? null : DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at));
      if (env['v'] != schemaVersion || age == null || age.isNegative || age > maxAge) {
        unawaited(clearEntries(userId));
        return const [];
      }
      return [
        for (final r in env['rows'] as List) JournalEntry.fromJson(Map<String, dynamic>.from(r as Map)),
      ];
    } catch (e) {
      debugPrint('[journal_cache] read failed: ${e.runtimeType}');
      unawaited(clearEntries(userId));
      return const [];
    }
  }

  /// List summaries only: the first words, never the full text (spec §6.4).
  Future<void> writeEntries(String userId, List<JournalEntry> entries) async {
    if (!await ready()) return; // no key: never plain text
    final rows = entries.length > maxCachedItems ? entries.sublist(0, maxCachedItems) : entries;
    try {
      await prefs.setString(
        _key(userId),
        _cipher!.encryptString(jsonEncode({
          'v': schemaVersion,
          'writtenAt': DateTime.now().millisecondsSinceEpoch,
          'rows': [for (final e in rows) {...e.toJson(), 'content': journalSnippet(e.content)}],
        })),
      );
    } catch (e) {
      debugPrint('[journal_cache] write failed: ${e.runtimeType}');
    }
  }

  Future<void> clearEntries(String userId) => prefs.remove(_key(userId));
}
