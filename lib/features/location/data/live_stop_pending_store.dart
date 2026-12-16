// Send location fix pass (final review I-3): a Stop, quick exit or sign-out
// that could not reach the server is owed, not forgotten. What is owed is
// kept here until the server confirms, and sent again at app start, when
// the network returns, at sign-in and on resume (LiveLocationStartup).
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The stops this phone still owes the server.
@immutable
class PendingLiveStops {
  const PendingLiveStops({this.tokens = const {}, this.allMineFor});

  /// Share id -> its stop token (stop_live_location_with_token works
  /// signed in or out, so it is retried whoever is signed in later).
  final Map<String, String> tokens;

  /// A "stop every live share of mine" (quick exit, sign-out) for this
  /// account, retried only while that same person is signed in.
  final String? allMineFor;

  bool get isEmpty => tokens.isEmpty && allMineFor == null;

  PendingLiveStops withToken(String shareId, String token) => PendingLiveStops(
    tokens: {...tokens, shareId: token},
    allMineFor: allMineFor,
  );

  PendingLiveStops withoutToken(String shareId) => PendingLiveStops(
    tokens: {...tokens}..remove(shareId),
    allMineFor: allMineFor,
  );

  PendingLiveStops withAllMine(String userId) =>
      PendingLiveStops(tokens: tokens, allMineFor: userId);

  PendingLiveStops withoutAllMine() => PendingLiveStops(tokens: tokens);

  String toJsonString() => jsonEncode({
    'tokens': tokens,
    if (allMineFor != null) 'all_mine_for': allMineFor,
  });

  static PendingLiveStops parse(String? raw) {
    if (raw == null || raw.isEmpty) return const PendingLiveStops();
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return const PendingLiveStops();
      final tokens = <String, String>{};
      final t = json['tokens'];
      if (t is Map) {
        t.forEach((k, v) {
          if (k is String && v is String) tokens[k] = v;
        });
      }
      final all = json['all_mine_for'];
      return PendingLiveStops(
        tokens: tokens,
        allMineFor: all is String && all.isNotEmpty ? all : null,
      );
    } catch (_) {
      return const PendingLiveStops();
    }
  }

  /// Redacted: tokens and ids never reach a log.
  @override
  String toString() =>
      'PendingLiveStops(${tokens.length} share(s), all mine: '
      '${allMineFor != null})';
}

abstract class LiveStopPendingStore {
  Future<PendingLiveStops> read();
  Future<void> write(PendingLiveStops value);
}

/// In the OS keystore, not SharedPreferences: sign-out empties
/// SharedPreferences right after a stop may have become owed (the same
/// reason as OwedPushReleaseStore). Only stop tokens and, while owed, the
/// account id whose shares must stop; removed once the server confirms.
class SecureLiveStopPendingStore implements LiveStopPendingStore {
  SecureLiveStopPendingStore({FlutterSecureStorage? storage})
    : _storage = storage ?? defaultStorage;

  /// Its own Android keystore file: a reset loses only this.
  static const defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
      sharedPreferencesName: 'attune_live_location',
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const key = 'live_location_pending_stop';

  final FlutterSecureStorage _storage;

  @override
  Future<PendingLiveStops> read() async =>
      PendingLiveStops.parse(await _storage.read(key: key));

  @override
  Future<void> write(PendingLiveStops value) => value.isEmpty
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value.toJsonString());
}

/// Adds to what is owed. Never throws.
Future<void> owePendingLiveStop(
  LiveStopPendingStore store,
  PendingLiveStops Function(PendingLiveStops now) change,
) async {
  try {
    await store.write(change(await store.read()));
  } catch (_) {}
}

/// Sends every stop still owed and forgets each one the server answered.
/// [userId] is who is signed in now (null: no one): an owed "stop all of
/// mine" is sent only for that same person, and dropped once someone else
/// signs in (their shares are not the ones to stop; the token covers this
/// phone's share). Never throws. True when nothing is owed afterwards.
Future<bool> flushPendingLiveStops({
  required LiveStopPendingStore store,
  required String? userId,
  required Future<bool> Function(String shareId, String token) stopWithToken,
  required Future<void> Function() stopAllMine,
  Duration timeout = const Duration(seconds: 8),
}) async {
  try {
    var owed = await store.read();
    if (owed.isEmpty) return true;
    final done = <String>{};
    for (final entry in owed.tokens.entries) {
      try {
        // True (ended now) or false (already over, or unknown): either way
        // nothing more is owed for it.
        await stopWithToken(entry.key, entry.value).timeout(timeout);
        done.add(entry.key);
      } catch (_) {
        // Still offline: kept for the next try.
      }
    }
    var dropAllMine = false;
    final allMine = owed.allMineFor;
    if (allMine != null && userId != null) {
      if (allMine == userId) {
        try {
          await stopAllMine().timeout(timeout);
          dropAllMine = true;
        } catch (_) {}
      } else {
        dropAllMine = true;
      }
    }
    // Read again: a stop owed meanwhile is kept.
    var now = await store.read();
    for (final id in done) {
      now = now.withoutToken(id);
    }
    if (dropAllMine && now.allMineFor == allMine) now = now.withoutAllMine();
    await store.write(now);
    return now.isEmpty;
  } catch (_) {
    return false;
  }
}
