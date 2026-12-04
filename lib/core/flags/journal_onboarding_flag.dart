// Journal onboarding (plan docs/superpowers/plans/2026-12-03-journal-onboarding.md,
// Global constraints): the one `journal_onboarding` feature flag that gates
// all three specs (About us "ask once" and its chat card, the couples
// journal's setup, the personal journal's first run). Off means today's
// behaviour exactly. Read like the dictation flag: the last known value
// answers at once and a fresh read follows.
import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The `feature_flags` key.
const kJournalOnboardingFlag = 'journal_onboarding';

/// Where the flag's last known value is kept, so a cold start knows it on
/// the first frame and an offline resume keeps it. App config, not user
/// data: kept on sign-out (PreferencesService.keptKeys), as the public
/// config's, so a sign-in never starts unknown (final review I-1).
const kJournalOnboardingFlagCacheKey = 'attune.journal_onboarding.flag.v1';

/// How long the flag read may take before it counts as failed.
const kJournalOnboardingFlagTimeout = Duration(seconds: 10);

/// Reads the flag from the server. Throws when it can't (no Supabase, no
/// network, a timeout); the caller then keeps the last known value. A
/// missing row is off (ChatFeatureFlags' default for an unknown key).
final journalOnboardingFlagReaderProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    final row = await Supabase.instance.client
        .from('feature_flags')
        .select('enabled')
        .eq('key', kJournalOnboardingFlag)
        .maybeSingle()
        .timeout(kJournalOnboardingFlagTimeout);
    return row == null
        ? ChatFeatureFlags.defaultFor(kJournalOnboardingFlag)
        : row['enabled'] == true;
  },
);

/// Whether journal onboarding is on. The last known value answers at once
/// (the fresh read follows and updates it when it differs); a read that
/// fails keeps it. With nothing known yet the read is waited for, and a
/// failure is an error: unknown, not off (final review I-1). Plain UI
/// reads [journalOnboardingOnProvider] (unknown is off); the couples
/// journal's setup gate shows Retry, since its home read would seed before
/// the setup. Read from app start (FeatureFlagRefresher) and re-read on
/// resume (`refreshedFlagProviders`).
final journalOnboardingEnabledProvider = FutureProvider<bool>((ref) {
  final read = ref.watch(journalOnboardingFlagReaderProvider);
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } catch (_) {
    prefs = null; // not set up (tests, early start): no memory
  }
  Future<bool> fresh() => read().then((on) {
    unawaited(prefs?.setBool(kJournalOnboardingFlagCacheKey, on));
    return on;
  });
  final cached = prefs?.getBool(kJournalOnboardingFlagCacheKey);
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

/// The flag as a plain bool for UI: off until it is known (and while it
/// can't be read with nothing known).
final journalOnboardingOnProvider = Provider<bool>(
  (ref) => ref.watch(journalOnboardingEnabledProvider).valueOrNull ?? false,
);
