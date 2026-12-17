// Guards for the translation files (translation plan, Wave 0): every key is
// in all six languages, placeholders match, nothing is empty, and every new
// key tells the translator what it is for.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _dir = 'lib/i10n';
const _languages = ['de', 'es', 'fr', 'it', 'pt'];

Map<String, dynamic> _read(String language) =>
    jsonDecode(File('$_dir/app_$language.arb').readAsStringSync())
        as Map<String, dynamic>;

Iterable<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@'));

/// The placeholder names [key] uses in English: those its metadata declares,
/// plus any `{name, plural|select …}` and, outside plurals, any `{name}`.
Set<String> _placeholders(Map<String, dynamic> en, String key) {
  final text = en[key] as String;
  final names = <String>{};
  final meta = en['@$key'];
  if (meta is Map && meta['placeholders'] is Map) {
    names.addAll((meta['placeholders'] as Map).keys.cast<String>());
  }
  names.addAll(
    RegExp(
      r'\{\s*(\w+)\s*,\s*(?:plural|select)',
    ).allMatches(text).map((m) => m.group(1)!),
  );
  if (!RegExp(r',\s*(?:plural|select)').hasMatch(text)) {
    names.addAll(RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!));
  }
  return names;
}

/// Whether [text] uses placeholder [name], plain or as a plural/select.
bool _uses(String text, String name) =>
    RegExp('\\{\\s*$name\\s*[},]').hasMatch(text);

/// The kinds of ICU message in [text], in order (`plural`, `select`).
List<String> _icu(String text) =>
    RegExp(
      r'\{\s*\w+\s*,\s*(plural|select)',
    ).allMatches(text).map((m) => m.group(1)!).toList();

void main() {
  final en = _read('en');
  final enKeys = _keys(en).toSet();

  for (final language in _languages) {
    group(language, () {
      final arb = _read(language);

      test('has every English key', () {
        final missing = enKeys.difference(_keys(arb).toSet()).toList()..sort();
        expect(missing, isEmpty, reason: '${missing.length} keys missing');
      });

      test('has no key English does not have', () {
        final extra = _keys(arb).toSet().difference(enKeys).toList()..sort();
        expect(extra, isEmpty);
      });

      test('keeps every placeholder and plural of the English', () {
        final wrong = <String>[];
        for (final key in _keys(arb).where(enKeys.contains)) {
          final text = arb[key];
          if (text is! String) continue;
          final english = en[key] as String;
          // Written with {count} and each language's own ordinal, not the
          // English {ordinal}; fr needs a plural for "1er".
          if (key == 'coupleProfile_stripAnniversary') {
            if (!_uses(text, 'count')) wrong.add('$key: no {count}');
            continue;
          }
          for (final name in _placeholders(en, key)) {
            if (_uses(english, name) && !_uses(text, name)) {
              wrong.add('$key: no {$name}');
            }
          }
          if (_icu(english).join(',') != _icu(text).join(',')) {
            wrong.add('$key: plural/select differs from English');
          }
        }
        expect(wrong, isEmpty);
      });

      test('has no empty text', () {
        final empty =
            _keys(arb).where((k) {
              final v = arb[k];
              return v is! String || v.trim().isEmpty;
            }).toList();
        expect(empty, isEmpty);
      });
    });
  }

  test('English has no empty text', () {
    final empty =
        enKeys.where((k) {
          final v = en[k];
          return v is! String || v.trim().isEmpty;
        }).toList();
    expect(empty, isEmpty);
  });

  // Keys from before Wave 0 that still have no description are listed in
  // the baseline file; every new key needs one. The list only shrinks.
  test('every English key outside the baseline has a description', () {
    final baseline =
        File('test/i10n/undescribed_keys_baseline.txt')
            .readAsLinesSync()
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty && !l.startsWith('#'))
            .toSet();
    bool described(String key) {
      final meta = en['@$key'];
      return meta is Map &&
          meta['description'] is String &&
          (meta['description'] as String).trim().isNotEmpty;
    }

    final undescribed =
        enKeys.where((k) => !described(k) && !baseline.contains(k)).toList()
          ..sort();
    expect(undescribed, isEmpty, reason: 'add a description to each');

    // Keep the baseline honest: drop keys that are gone or now described.
    final stale =
        baseline.where((k) => !enKeys.contains(k) || described(k)).toList()
          ..sort();
    expect(stale, isEmpty, reason: 'remove these from the baseline file');
  });
}
