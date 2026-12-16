// Date nights v2: the manual's Date ideas topic covers links, Plan this
// date's question, Last time, Memories, the Idea link and the in-app nudge.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Date ideas explains the v2 changes', () {
    final arb = jsonDecode(File('lib/i10n/app_en.arb').readAsStringSync())
        as Map<String, dynamic>;
    final src = [
      for (final e in arb.entries)
        if (e.key.startsWith('manual_planning') && e.value is String) e.value,
    ].join('\n');
    for (final s in [
      '**A link on an idea:**',
      "When's the date?",
      '**Last time:**',
      'What we loved and Memories',
      'an Idea link',
      'photos and videos you took together',
      '**On your calendar and map:**',
      'with a plane pin',
      'It never sends a notification.',
      'for a few days after a date',
    ]) {
      expect(src, contains(s), reason: s);
    }
  });
}
