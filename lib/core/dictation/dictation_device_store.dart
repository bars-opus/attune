// Dictation (speech to text in place): remembers what this phone can't do,
// so its mics stay hidden and failing first attempts aren't repeated (plan
// docs/superpowers/plans/2026-12-03-dictation.md, Task 4; review I1/I3).
// Nothing about what was said: only recogniser locale ids and times.
//
// Never for good (review I3): "can't dictate" holds only while the phone
// keeps the locale it was found under (an iPhone in a region Apple Speech
// doesn't cover gets dictation back when the region changes), and every
// fact expires after kDictationDeviceFactTtl, so a lifted restriction or a
// newly downloaded language is found again.
import 'dart:ui' show PlatformDispatcher;

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What a recogniser locale lacks on this phone.
enum DictationLocaleGap {
  /// No on-device recognition (iOS onDeviceError, Android 12+ on-device
  /// language gap): listen with the platform's recogniser straight away.
  onDevice,

  /// No recogniser at all (iOS lists the preferred language first even
  /// when Apple Speech has none for it): resolve another locale.
  recogniser,
}

abstract interface class DictationDeviceStore {
  /// This phone can't dictate (no recogniser, or speech restricted).
  bool get unavailable;
  Future<void> markUnavailable();

  /// Recogniser locale ids lacking [gap]; the platform default is ''.
  Set<String> lacking(DictationLocaleGap gap);
  Future<void> markLacking(String? localeId, DictationLocaleGap gap);
}

class PrefsDictationDeviceStore implements DictationDeviceStore {
  PrefsDictationDeviceStore(
    this._prefs, {
    String Function()? deviceLocale,
    DateTime Function()? now,
  }) : _deviceLocale =
           deviceLocale ??
           (() => PlatformDispatcher.instance.locale.toLanguageTag()),
       _now = now ?? DateTime.now;

  /// `<device locale tag>|<marked at, epoch ms>`. v1 (a bool kept for good)
  /// is ignored.
  static const key = 'attune.dictation.unavailable.v2';

  /// Entries `<gap>|<marked at, epoch ms>|<locale id>`.
  static const gapsKey = 'attune.dictation.localeGaps.v1';

  final SharedPreferences _prefs;
  final String Function() _deviceLocale;
  final DateTime Function() _now;

  bool _fresh(int markedAt) {
    final age = _now().millisecondsSinceEpoch - markedAt;
    return age >= 0 && age < kDictationDeviceFactTtl.inMilliseconds;
  }

  @override
  bool get unavailable {
    final raw = _prefs.getString(key);
    if (raw == null) return false;
    final cut = raw.lastIndexOf('|');
    if (cut < 0) return false;
    final at = int.tryParse(raw.substring(cut + 1));
    if (at == null || !_fresh(at)) return false;
    return raw.substring(0, cut) == _deviceLocale();
  }

  @override
  Future<void> markUnavailable() => _prefs.setString(
    key,
    '${_deviceLocale()}|${_now().millisecondsSinceEpoch}',
  );

  /// Fresh entries only, as (gap, locale) → marked at.
  Map<(String, String), int> _gaps() {
    final out = <(String, String), int>{};
    for (final raw in _prefs.getStringList(gapsKey) ?? const <String>[]) {
      final parts = raw.split('|');
      if (parts.length < 3) continue;
      final at = int.tryParse(parts[1]);
      if (at == null || !_fresh(at)) continue;
      out[(parts[0], parts.sublist(2).join('|'))] = at;
    }
    return out;
  }

  @override
  Set<String> lacking(DictationLocaleGap gap) => {
    for (final k in _gaps().keys)
      if (k.$1 == gap.name) k.$2,
  };

  @override
  Future<void> markLacking(String? localeId, DictationLocaleGap gap) {
    final gaps =
        _gaps()..[(gap.name, localeId ?? '')] = _now().millisecondsSinceEpoch;
    return _prefs.setStringList(gapsKey, [
      for (final e in gaps.entries) '${e.key.$1}|${e.value}|${e.key.$2}',
    ]);
  }
}
