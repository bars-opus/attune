// Personal journal: never lose writing, and find it again (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md). The one
// `journal_offline_search` feature flag: on, journal text saves through the
// encrypted outbox (offline writing, new entries with no signal, "Not saved
// yet"), and the Entries tab can be searched. Off means today's journal.
// Read like journal_onboarding: the last known value answers at once (an
// offline cold start still knows it) and a fresh read follows.
import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The `feature_flags` key.
const kJournalOfflineSearchFlag = 'journal_offline_search';

/// Where the flag's last known value is kept (app config, not user data).
const kJournalOfflineSearchFlagCacheKey =
    'attune.journal_offline_search.flag.v1';

/// Reads the flag from the server. Throws when it can't; the caller then
/// keeps the last known value. A missing row is off.
final journalOfflineSearchFlagReaderProvider =
    Provider<Future<bool> Function()>(
      (ref) => () async {
        final row = await Supabase.instance.client
            .from('feature_flags')
            .select('enabled')
            .eq('key', kJournalOfflineSearchFlag)
            .maybeSingle()
            .timeout(const Duration(seconds: 10));
        return row == null
            ? ChatFeatureFlags.defaultFor(kJournalOfflineSearchFlag)
            : row['enabled'] == true;
      },
    );

/// Whether the round is on: the last known value at once, then the server's.
/// With nothing known, the read is waited for and a failure is an error
/// (unknown); [journalOfflineSearchOnProvider] reads unknown as off.
final journalOfflineSearchEnabledProvider = FutureProvider<bool>((ref) {
  final read = ref.watch(journalOfflineSearchFlagReaderProvider);
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } catch (_) {
    prefs = null; // not set up (tests, early start): no memory
  }
  Future<bool> fresh() => read().then((on) {
    unawaited(prefs?.setBool(kJournalOfflineSearchFlagCacheKey, on));
    return on;
  });
  final cached = prefs?.getBool(kJournalOfflineSearchFlagCacheKey);
  if (cached == null) return fresh();
  var alive = true;
  ref.onDispose(() => alive = false);
  unawaited(
    fresh().then(
      (on) {
        if (alive && on != cached) ref.invalidateSelf();
      },
      onError: (Object _) {}, // offline: keep the last known value
    ),
  );
  return cached;
});

/// The flag as a plain bool: off until it is known.
final journalOfflineSearchOnProvider = Provider<bool>(
  (ref) => ref.watch(journalOfflineSearchEnabledProvider).valueOrNull ?? false,
);
