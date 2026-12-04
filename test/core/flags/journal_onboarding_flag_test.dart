// Journal onboarding (plan 2026-12-03, Global constraints): one flag,
// `journal_onboarding`, gates all three specs. Unknown (an error) when it
// can't be read and nothing is known: off for the cards and the personal
// journal, a Retry for the couples journal's setup gate (final review
// I-1). The last known value answers at once (as the dictation flag), is
// kept across sign-out as app config, and is read from app start and on
// resume.
import 'dart:async';

import 'package:attune/app/feature_flag_refresher.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/services/shared_preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the flag key is journal_onboarding', () {
    expect(kJournalOnboardingFlag, 'journal_onboarding');
  });

  test('an unreadable flag with nothing known is unknown (an error), and '
      'off for plain UI', () async {
    // No Supabase initialised: Supabase.instance throws inside the reader.
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(journalOnboardingEnabledProvider, (_, __) {});
    await expectLater(
      container.read(journalOnboardingEnabledProvider.future),
      throwsA(anything),
    );
    expect(container.read(journalOnboardingEnabledProvider).hasError, isTrue);
    expect(container.read(journalOnboardingOnProvider), isFalse);
  });

  test('its last known value is app config: kept across sign-out', () {
    expect(
      PreferencesService.keptKeys,
      contains(kJournalOnboardingFlagCacheKey),
    );
  });

  testWidgets('the refresher reads the flag from the start (warm)', (
    tester,
  ) async {
    var reads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journalOnboardingFlagReaderProvider.overrideWithValue(() async {
            reads++;
            return true;
          }),
        ],
        child: const MaterialApp(home: FeatureFlagRefresher(child: SizedBox())),
      ),
    );
    await tester.pump();
    expect(reads, 1);
  });

  test('the flag is refreshed on resume', () {
    expect(refreshedFlagProviders, contains(journalOnboardingEnabledProvider));
  });

  group('the last known value', () {
    Future<(ProviderContainer, SharedPreferences)> rig(
      Map<String, Object> stored,
      Future<bool> Function() reader,
    ) async {
      SharedPreferences.setMockInitialValues(stored);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          journalOnboardingFlagReaderProvider.overrideWithValue(reader),
        ],
      );
      addTearDown(container.dispose);
      return (container, prefs);
    }

    test('a cached on is there at once, before the read answers', () async {
      final never = Completer<bool>();
      final (c, _) = await rig({
        kJournalOnboardingFlagCacheKey: true,
      }, () => never.future);
      expect(c.read(journalOnboardingEnabledProvider), const AsyncData(true));
      expect(c.read(journalOnboardingOnProvider), isTrue);
    });

    test('a failed read (offline) keeps the last known value', () async {
      final (c, prefs) = await rig({
        kJournalOnboardingFlagCacheKey: true,
      }, () async => throw Exception('offline'));
      c.listen(journalOnboardingEnabledProvider, (_, __) {});
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(journalOnboardingEnabledProvider).valueOrNull, isTrue);
      expect(prefs.getBool(kJournalOnboardingFlagCacheKey), isTrue);
    });

    test('a fresh read changes the value and is remembered', () async {
      final (c, prefs) = await rig({
        kJournalOnboardingFlagCacheKey: true,
      }, () async => false);
      c.listen(journalOnboardingEnabledProvider, (_, __) {});
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(journalOnboardingEnabledProvider).valueOrNull, isFalse);
      expect(prefs.getBool(kJournalOnboardingFlagCacheKey), isFalse);
    });

    test('nothing cached: the read is waited for and remembered; a failure '
        'is unknown, off for plain UI, and nothing is remembered', () async {
      final (c, prefs) = await rig({}, () async => true);
      expect(await c.read(journalOnboardingEnabledProvider.future), isTrue);
      expect(prefs.getBool(kJournalOnboardingFlagCacheKey), isTrue);
      final (c2, prefs2) = await rig(
        {},
        () async => throw Exception('offline'),
      );
      c2.listen(journalOnboardingEnabledProvider, (_, __) {});
      await expectLater(
        c2.read(journalOnboardingEnabledProvider.future),
        throwsA(anything),
      );
      expect(c2.read(journalOnboardingOnProvider), isFalse);
      expect(prefs2.getBool(kJournalOnboardingFlagCacheKey), isNull);
    });
  });
}
