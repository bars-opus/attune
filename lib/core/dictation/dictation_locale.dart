// Dictation (speech to text in place): which recogniser locale to ask for
// (plan docs/superpowers/plans/2026-12-03-dictation.md, Task 4). Pure.
import 'dart:ui';

/// The region a language's recogniser defaults to when the device's region
/// has none.
const Map<String, String> kDictationDefaultRegion = {
  'en': 'US',
  'es': 'ES',
  'fr': 'FR',
  'de': 'DE',
  'it': 'IT',
  'pt': 'BR',
  'hi': 'IN',
  'ar': 'SA',
};

({String language, String region}) _parts(String id) {
  final parts = id.replaceAll('-', '_').split('_');
  return (
    language: parts.first.toLowerCase(),
    region: parts.length > 1 ? parts[1].toUpperCase() : '',
  );
}

/// The recogniser locale for the app's language, as the platform spells it
/// (`-` and `_` are treated alike, the language lowercased and the region
/// uppercased for comparison). In order: the app's language in the device's
/// region; in the language's default region; the first in id order; the
/// recogniser's own default when it is available; null (the platform's
/// default). Ids in [exclude] (found to have no recogniser, review I3) are
/// never picked.
String? resolveDictationLocale({
  required String appLanguage,
  required Locale deviceLocale,
  required List<String> available,
  String? systemLocaleId,
  Set<String> exclude = const {},
}) {
  if (exclude.isNotEmpty) {
    available = [
      for (final id in available)
        if (!exclude.contains(id)) id,
    ];
  }
  final language = appLanguage.toLowerCase();
  final same =
      available.where((id) => _parts(id).language == language).toList();
  if (same.isNotEmpty) {
    final deviceRegion = (deviceLocale.countryCode ?? '').toUpperCase();
    if (deviceRegion.isNotEmpty) {
      for (final id in same) {
        if (_parts(id).region == deviceRegion) return id;
      }
    }
    final region = kDictationDefaultRegion[language];
    if (region != null) {
      for (final id in same) {
        if (_parts(id).region == region) return id;
      }
    }
    String key(String id) {
      final p = _parts(id);
      return '${p.language}_${p.region}';
    }

    same.sort((a, b) => key(a).compareTo(key(b)));
    return same.first;
  }
  if (systemLocaleId != null) {
    final system = _parts(systemLocaleId);
    for (final id in available) {
      final p = _parts(id);
      if (p.language == system.language && p.region == system.region) {
        return id;
      }
    }
  }
  return null;
}
