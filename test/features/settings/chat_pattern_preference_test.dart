import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/settings/data/chat_pattern_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'never chosen: no choice stored; a choice persists on this phone',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(chatPatternPreferenceProvider), isNull);
      await container
          .read(chatPatternPreferenceProvider.notifier)
          .setShown(false);
      expect(container.read(chatPatternPreferenceProvider), isFalse);
      expect(prefs.getBool('chat_pattern_shown'), isFalse);
    },
  );

  test('a saved choice is read back', () async {
    SharedPreferences.setMockInitialValues({'chat_pattern_shown': false});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    expect(container.read(chatPatternPreferenceProvider), isFalse);
  });

  test('without stored preferences it still works, in memory', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(chatPatternPreferenceProvider), isNull);
  });

  test('shown: on by default, off with Increase Contrast, a choice wins', () {
    expect(chatPatternShown(null, highContrast: false), isTrue);
    expect(chatPatternShown(null, highContrast: true), isFalse);
    expect(chatPatternShown(true, highContrast: true), isTrue);
    expect(chatPatternShown(false, highContrast: false), isFalse);
  });
}
