// Subscriptions phase 4, copy pass (design §7, §8, §11): every string the
// subscription screens show is calm — no urgency, no countdown, no counts —
// and names the couple by their chosen name, never "both of you".
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _urgency = RegExp(
  r"hurry|last chance|don't miss|don.t miss|act now|\bonly (a few|\d)|days? left|ends soon|expir(es|ing) soon|before it'?s too late",
  caseSensitive: false,
);

/// The string literals in a Dart source file ('...' and "...").
final _single = RegExp(r"'((?:[^'\\\n]|\\.)*)'");
final _double = RegExp(r'"((?:[^"\\\n]|\\.)*)"');

/// Comment lines are not copy.
String _code(String source) =>
    source.split('\n').where((l) => !l.trimLeft().startsWith('//')).join('\n');

List<String> _literals(String raw) => [
  for (final source in [_code(raw)]) ...[
    for (final m in _single.allMatches(source)) m.group(1)!,
    for (final m in _double.allMatches(source)) m.group(1)!,
  ],
];

void main() {
  final files = [
    ...Directory('lib/features/subscriptions/presentation')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart')),
    File(
      'lib/features/pulse/presentation/screens/my_pulse_history_screen.dart',
    ),
  ];

  test('subscription_copy_has_no_urgency', () {
    expect(files, isNotEmpty);
    final hits = <String>[];
    for (final f in files) {
      for (final s in _literals(f.readAsStringSync())) {
        if (_urgency.hasMatch(s)) hits.add('${f.path}: $s');
      }
    }
    expect(hits, isEmpty);
  });

  test('subscription_copy_names_the_couple', () {
    final hits = <String>[];
    for (final f in files) {
      for (final s in _literals(f.readAsStringSync())) {
        if (RegExp(r'both of (you|us)', caseSensitive: false).hasMatch(s)) {
          hits.add('${f.path}: $s');
        }
      }
    }
    expect(hits, isEmpty);
  });

  test('the server copy has no urgency either', () {
    // The reminder and note words live in SQL (one source for push + note).
    for (final path in [
      'supabase/migrations/20270110100320_subscription_trial_reminders.sql',
      'supabase/migrations/20270110100340_subscription_notes.sql',
    ]) {
      final sql = File(path).readAsStringSync();
      final copy = RegExp(r"'([^']*(?:''[^']*)*)'")
          .allMatches(sql)
          .map((m) => m.group(1)!)
          .where(
            (s) => s.contains(' ') && !s.contains('%') && !s.contains(':'),
          );
      for (final s in copy) {
        expect(_urgency.hasMatch(s), isFalse, reason: '$path: $s');
      }
    }
  });
}
