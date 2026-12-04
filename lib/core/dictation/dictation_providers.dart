// Dictation (speech to text in place): the app-wide providers
// (plan docs/superpowers/plans/2026-12-03-dictation.md).
import 'dart:async';

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_device_store.dart';
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_service.dart';
import 'package:attune/core/dictation/speech_to_text_dictation_service.dart';
import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/services/media/microphone_claim.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The `feature_flags` key that shows or hides every mic.
const kDictationFlag = 'dictation';

/// Where the flag's last known value is kept, so a cold start shows the
/// mic on its first frame and an offline resume doesn't hide every mic.
const kDictationFlagCacheKey = 'attune.dictation.flag.v1';

/// Reads the flag from the server. Throws when it can't (no Supabase, no
/// network, a timeout); the caller then keeps the last known value.
final dictationFlagReaderProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    final row = await Supabase.instance.client
        .from('feature_flags')
        .select('enabled')
        .eq('key', kDictationFlag)
        .maybeSingle()
        .timeout(kDictationFlagTimeout);
    return row == null
        ? ChatFeatureFlags.defaultFor(kDictationFlag)
        : row['enabled'] == true;
  },
);

/// Whether dictation is on. The last known value answers at once (the
/// fresh read follows and updates it when it differs); a read that fails
/// keeps it. With nothing known yet, the read is waited for, and a failure
/// counts as off. Re-read on resume (`refreshedFlagProviders`) and warmed
/// from the start by FeatureFlagRefresher.
final dictationEnabledProvider = FutureProvider<bool>((ref) {
  final read = ref.watch(dictationFlagReaderProvider);
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } catch (_) {
    prefs = null; // not set up (tests, early start): no memory
  }
  Future<bool> fresh() => read().then((on) {
    unawaited(prefs?.setBool(kDictationFlagCacheKey, on));
    return on;
  });
  final cached = prefs?.getBool(kDictationFlagCacheKey);
  if (cached == null) return fresh().catchError((Object _) => false);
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

/// True while the flag is read for the first time (no last known value)
/// on a phone that may dictate: a dictating field keeps the mic's place,
/// so a mic that then appears fades in without moving anything.
final dictationMicPendingProvider = Provider<bool>((ref) {
  final flag = ref.watch(dictationEnabledProvider);
  if (flag.hasValue || !flag.isLoading) return false;
  try {
    if (ref.watch(dictationDeviceStoreProvider).unavailable) return false;
  } catch (_) {
    // Stored settings not set up (screen tests): nothing remembered.
  }
  return defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
});

/// The recogniser (platform). Tests override it with a fake.
final dictationServiceProvider = Provider<DictationService>(
  (ref) => SpeechToTextDictationService(),
);

final dictationPermissionsProvider = Provider<DictationPermissions>(
  (ref) => const PermissionHandlerDictationPermissions(),
);

/// Remembers a phone that can never dictate.
final dictationDeviceStoreProvider = Provider<DictationDeviceStore>(
  (ref) => PrefsDictationDeviceStore(ref.watch(sharedPreferencesProvider)),
);

/// The app's chosen language (en, de, es, fr, it, pt), which picks the
/// recogniser's locale.
final dictationLanguageCodeProvider = Provider<String>(
  (ref) => ref.watch(localeNotifierProvider).code,
);

/// One microphone at a time with chat voice messages (Decision 8).
final microphoneClaimProvider = Provider<MicrophoneClaim>(
  (ref) => MicrophoneClaim.instance,
);
