import 'dart:convert';
import 'dart:io';

/// The text of a user-manual data file: its source plus the English of every
/// `manual_*` key it uses, so copy checks still see the sentences now that
/// they live in the language file.
String manualSource(String path) {
  final src = File(path).readAsStringSync();
  final arb =
      jsonDecode(File('lib/i10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
  final keys = RegExp(r'\.(manual_\w+)').allMatches(src).map((m) => m.group(1)!);
  return [
    src,
    for (final k in keys.toSet())
      if (arb[k] is String) arb[k] as String,
  ].join('\n');
}
