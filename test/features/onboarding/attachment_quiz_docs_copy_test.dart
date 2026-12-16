// Spec 5 (research 06 §3 F9 (3)): the attachment result is about you. The
// quiz's own docs never promise compatibility or a partner-facing reading.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('attachment quiz docs promise no compatibility and no partner view', () {
    // The docs text lives in the English ARB (onboarding_attachDoc* keys).
    final arb =
        jsonDecode(File('lib/i10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    final src = [
      for (final e in arb.entries)
        if (e.key.startsWith('onboarding_attachDoc')) e.value,
    ].join('\n');
    expect(src.toLowerCase(), isNot(contains('compatibility')));
    expect(src, isNot(contains('derived from both of your answers')));
    expect(src, contains('Your partner never sees your attachment result'));
  });
}
