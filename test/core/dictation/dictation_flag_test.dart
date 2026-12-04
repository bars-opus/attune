// Dictation (plan 2026-12-03, Task 1): the `dictation` flag reads as off
// when it can't be read, and is re-read on resume like every other flag.
import 'package:attune/app/feature_flag_refresher.dart';
import 'package:attune/core/dictation/dictation_providers.dart';
import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('an unreadable flag is off', () async {
    // No Supabase initialised: Supabase.instance throws inside the provider.
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(dictationEnabledProvider.future), isFalse);
  });

  test('the flag is refreshed on resume', () {
    expect(refreshedFlagProviders, contains(dictationEnabledProvider));
  });

  test('the first read with no stored settings (a screen test) keeps the place without failing', () {
    // Plan 2026-12-03 Phase 2: a screen test with no shared preferences
    // set up builds a dictating field; reading whether to keep the mic's
    // place must not throw.
    final never = Completer<bool>();
    final container = ProviderContainer(overrides: [
      dictationFlagReaderProvider.overrideWithValue(() => never.future),
    ]);
    addTearDown(container.dispose);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(container.read(dictationMicPendingProvider), isTrue);
  });

  test('the flag key is dictation', () {
    expect(kDictationFlag, 'dictation');
  });

  group('the last known value (review fix I8)', () {
    Future<(ProviderContainer, SharedPreferences)> rig(
      Map<String, Object> stored,
      Future<bool> Function() reader,
    ) async {
      SharedPreferences.setMockInitialValues(stored);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dictationFlagReaderProvider.overrideWithValue(reader),
      ]);
      addTearDown(container.dispose);
      return (container, prefs);
    }

    test('a cached on is there at once, before the read answers', () async {
      final never = Completer<bool>();
      final (c, _) = await rig({kDictationFlagCacheKey: true}, () => never.future);
      expect(c.read(dictationEnabledProvider), const AsyncData(true));
    });

    test('a failed read (offline) keeps the last known value', () async {
      final (c, prefs) = await rig({kDictationFlagCacheKey: true}, () async => throw Exception('offline'));
      c.listen(dictationEnabledProvider, (_, __) {});
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(dictationEnabledProvider).valueOrNull, isTrue);
      expect(prefs.getBool(kDictationFlagCacheKey), isTrue);
    });

    test('a fresh read changes the value and is remembered', () async {
      final (c, prefs) = await rig({kDictationFlagCacheKey: true}, () async => false);
      c.listen(dictationEnabledProvider, (_, __) {});
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(dictationEnabledProvider).valueOrNull, isFalse);
      expect(prefs.getBool(kDictationFlagCacheKey), isFalse);
    });

    test('nothing cached: the read is waited for and remembered; a failure is off', () async {
      final (c, prefs) = await rig({}, () async => true);
      expect(await c.read(dictationEnabledProvider.future), isTrue);
      expect(prefs.getBool(kDictationFlagCacheKey), isTrue);
      final (c2, _) = await rig({}, () async => throw Exception('offline'));
      expect(await c2.read(dictationEnabledProvider.future), isFalse);
    });

    testWidgets('the refresher reads the flag from the start (warm)', (tester) async {
      var reads = 0;
      await tester.pumpWidget(ProviderScope(
        overrides: [
          dictationFlagReaderProvider.overrideWithValue(() async {
            reads++;
            return true;
          }),
        ],
        child: const MaterialApp(home: FeatureFlagRefresher(child: SizedBox())),
      ));
      await tester.pump();
      expect(reads, 1);
    });
  });
}
