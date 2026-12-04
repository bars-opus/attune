// Dictation (plan 2026-12-03, Task 4; Checklist 1.11 / 4.4): nothing under
// lib/core/dictation logs, reports or sends what it hears. No print,
// debugPrint, log(, Sentry or HTTP client, and the recogniser's own debug
// logging stays off.
//
// Ruling (Task 4): `dio`, `log(` and `print(` are matched as whole words, so
// the plan's own `DictationErrorKind.audio` ("au-dio") and words like
// "dialog(" don't trip the guard.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final banned = <String, RegExp>{
    'print(': RegExp(r'\bprint\('),
    'debugPrint(': RegExp(r'\bdebugPrint\('),
    'log(': RegExp(r'\blog\('),
    'Sentry': RegExp('Sentry'),
    'http.': RegExp(r'\bhttp\.'),
    'package:http': RegExp('package:http'),
    'dio': RegExp(r'\bdio\b', caseSensitive: false),
  };

  test('lib/core/dictation never logs, reports or sends', () {
    final files =
        Directory('lib/core/dictation')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final source = f.readAsStringSync();
      for (final e in banned.entries) {
        expect(
          e.value.hasMatch(source),
          isFalse,
          reason: '${f.path} contains ${e.key}',
        );
      }
    }
  });

  test("the recogniser's debug logging is off", () {
    final adapter =
        File(
          'lib/core/dictation/speech_to_text_dictation_service.dart',
        ).readAsStringSync();
    expect(adapter, contains('debugLogging: false'));
  });
}
