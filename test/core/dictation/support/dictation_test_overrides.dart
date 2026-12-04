// Dictation test support (plan 2026-12-03, Task 4): every provider a
// dictating field needs, faked. `ProviderScope(overrides:
// dictationTestOverrides(fake))` or `ProviderContainer(overrides: ...)`.
import 'package:attune/core/dictation/dictation_device_store.dart';
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/dictation_service.dart';
import 'package:attune/core/services/media/microphone_claim.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fake_dictation_permissions.dart';

List<Override> dictationTestOverrides(
  DictationService s, {
  bool flag = true,
  // False: the real flag provider runs (its reader and cache overridden by
  // the test).
  bool overrideFlag = true,
  DictationPermissions? permissions,
  String language = 'en',
  FakeHaptics? haptics,
  MicrophoneClaim? claim,
  DictationDeviceStore? deviceStore,
}) {
  return [
    if (overrideFlag) dictationEnabledProvider.overrideWith((ref) async => flag),
    dictationServiceProvider.overrideWithValue(s),
    dictationPermissionsProvider.overrideWithValue(
      permissions ?? FakeDictationPermissions(DictationPermission.granted),
    ),
    dictationDeviceStoreProvider.overrideWithValue(
      deviceStore ?? MemoryDictationDeviceStore(),
    ),
    dictationLanguageCodeProvider.overrideWithValue(language),
    hapticsProvider.overrideWithValue(haptics ?? FakeHaptics()),
    microphoneClaimProvider.overrideWithValue(claim ?? MicrophoneClaim()),
  ];
}
