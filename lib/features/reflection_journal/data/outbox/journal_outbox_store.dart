// The journal's outbox, kept on the phone until the server has it (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 5).
//
// Encrypted the way the story outbox is (story_outbox_store.dart): the same
// ChatCacheCipher (AES-256-GCM, key in the platform keystore) over the JSON
// before it reaches the disk, fail-closed — with no key nothing is written
// and nothing read (never plaintext journal text on the device). One
// envelope per account; wiped for every account at sign-out and quick exit
// (device_wipes.dart), so the next person on this phone inherits nothing.
import 'dart:convert';

import 'package:attune/features/chat/data/cache/chat_cache_cipher.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'journal_outbox_backend.dart';

class JournalOutboxStore {
  JournalOutboxStore() : _backend = null, _cipherUnavailable = false;

  @visibleForTesting
  JournalOutboxStore.forTesting(
    JournalOutboxBackend backend, {
    ChatCacheCipher? cipher,
    bool cipherUnavailable = false,
  }) : _backend = backend,
       _cipherUnavailable = cipherUnavailable,
       _cipher =
           cipherUnavailable ? null : (cipher ?? ChatCacheCipher.forTesting());

  /// The app's one store (the device wipe reaches it without a ref).
  static JournalOutboxStore instance = JournalOutboxStore();

  JournalOutboxBackend? _backend;
  bool _cipherUnavailable;
  ChatCacheCipher? _cipher;
  Future<bool>? _ready;

  /// Whether the store can be used; never throws (no plugin, no keystore).
  Future<bool> _ensure() async {
    final ok = await (_ready ??= _open());
    // Not ready (keystore locked, first unlock pending): asked again next
    // time rather than off for the whole run (final review M5).
    if (!ok) _ready = null;
    return ok;
  }

  Future<bool> _open() async {
    try {
      _backend ??= createDefaultJournalOutboxBackend();
      if (!_cipherUnavailable) _cipher ??= await ChatCacheCipher.create();
    } catch (e) {
      debugPrint('[journal_outbox] unavailable: ${e.runtimeType}');
    }
    return _backend != null && _cipher != null;
  }

  /// Tests: the keystore has become ready.
  @visibleForTesting
  void debugMakeCipherAvailable() {
    _cipherUnavailable = false;
    _cipher = ChatCacheCipher.forTesting();
  }

  int _epoch = 0;

  /// Bumped by every wipe: a write prepared before it is refused.
  int get epoch => _epoch;

  /// [userId]'s state: `{}` when nothing is kept, null when it can't be read
  /// (no key, or an envelope that doesn't open).
  Future<Map<String, dynamic>?> read(String userId) async {
    if (!await _ensure()) return null;
    try {
      final envelope = await _backend!.read(userId);
      if (envelope == null) return {};
      final raw = _cipher!.decryptString(envelope);
      if (raw == null) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (e) {
      debugPrint('[journal_outbox] read failed: ${e.runtimeType}');
      return null;
    }
  }

  /// False when nothing was written: no key (never plaintext), a wipe since
  /// [expectEpoch], or the disk refused.
  Future<bool> write(
    String userId,
    Map<String, dynamic> state, {
    int? expectEpoch,
  }) async {
    if (!await _ensure()) return false;
    if (expectEpoch != null && expectEpoch != _epoch) return false;
    try {
      final envelope = _cipher!.encryptString(jsonEncode(state));
      if (expectEpoch != null && expectEpoch != _epoch) return false;
      await _backend!.write(userId, envelope);
      return true;
    } catch (e) {
      debugPrint('[journal_outbox] write failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Every account's state, gone (sign-out and quick exit).
  Future<void> wipeAll() async {
    _epoch++;
    try {
      _backend ??= createDefaultJournalOutboxBackend();
      await _backend!.clearAll();
    } catch (e) {
      debugPrint('[journal_outbox] wipe failed: ${e.runtimeType}');
    }
  }
}

final journalOutboxStoreProvider = Provider<JournalOutboxStore>(
  (_) => JournalOutboxStore.instance,
);
