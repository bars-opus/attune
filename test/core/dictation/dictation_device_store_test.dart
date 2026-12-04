// Dictation (plan 2026-12-03, Task 4; review I1/I3): what a phone can't do
// is remembered, but never for good. "Can't dictate" is tied to the
// device's locale (an iPhone in a region Apple Speech doesn't support
// loses its recogniser only while it stays in that region) and expires
// after kDictationDeviceFactTtl. Per-locale gaps (no on-device speech, no
// recogniser) are remembered across launches the same way.
import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_device_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  var device = 'en-NG';
  var now = DateTime(2026, 12, 3, 9);

  PrefsDictationDeviceStore store() => PrefsDictationDeviceStore(
    prefs,
    deviceLocale: () => device,
    now: () => now,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    device = 'en-NG';
    now = DateTime(2026, 12, 3, 9);
  });

  test('unavailable is remembered across launches', () async {
    expect(store().unavailable, isFalse);
    await store().markUnavailable();
    expect(store().unavailable, isTrue);
    expect(prefs.getString(PrefsDictationDeviceStore.key), isNotNull);
  });

  test('a different device locale checks again', () async {
    await store().markUnavailable();
    device = 'en-US';
    expect(store().unavailable, isFalse);
    device = 'en-NG';
    expect(store().unavailable, isTrue);
  });

  test(
    'unavailable expires, so a lifted restriction brings the mic back',
    () async {
      await store().markUnavailable();
      now = now.add(kDictationDeviceFactTtl - const Duration(minutes: 1));
      expect(store().unavailable, isTrue);
      now = now.add(const Duration(minutes: 2));
      expect(store().unavailable, isFalse);
    },
  );

  test('a v1 bool from an earlier build is ignored', () async {
    SharedPreferences.setMockInitialValues({
      'attune.dictation.unavailable.v1': true,
    });
    prefs = await SharedPreferences.getInstance();
    expect(store().unavailable, isFalse);
  });

  test(
    'locale gaps are remembered per kind across launches, and expire',
    () async {
      await store().markLacking('it-IT', DictationLocaleGap.onDevice);
      await store().markLacking(null, DictationLocaleGap.onDevice);
      await store().markLacking('en-NG', DictationLocaleGap.recogniser);
      expect(store().lacking(DictationLocaleGap.onDevice), {'it-IT', ''});
      expect(store().lacking(DictationLocaleGap.recogniser), {'en-NG'});
      // Marking twice keeps one entry.
      await store().markLacking('it-IT', DictationLocaleGap.onDevice);
      expect(store().lacking(DictationLocaleGap.onDevice), hasLength(2));
      now = now.add(kDictationDeviceFactTtl + const Duration(minutes: 1));
      expect(store().lacking(DictationLocaleGap.onDevice), isEmpty);
      expect(store().lacking(DictationLocaleGap.recogniser), isEmpty);
    },
  );

  test('a corrupt entry is ignored', () async {
    await prefs.setString(PrefsDictationDeviceStore.key, 'nonsense');
    await prefs.setStringList(PrefsDictationDeviceStore.gapsKey, ['x']);
    expect(store().unavailable, isFalse);
    expect(store().lacking(DictationLocaleGap.onDevice), isEmpty);
  });
}
