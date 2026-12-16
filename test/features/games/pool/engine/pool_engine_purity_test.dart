import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Spec §3.8: the engine is plain arithmetic, so a later server can run it
/// and get the same bytes. No trigonometry, no randomness, no clock, and no
/// Flutter beyond `immutable`.
void main() {
  final files =
      Directory('lib/features/games/pool/engine')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

  test('the engine uses no trigonometry, randomness or clock', () {
    expect(files, isNotEmpty);
    const banned = [
      'sin(',
      'cos(',
      'tan(',
      'atan',
      'pow(',
      'Random(',
      'DateTime',
      'Stopwatch',
    ];
    for (final f in files) {
      final src = f.readAsStringSync();
      for (final word in banned) {
        expect(src.contains(word), isFalse, reason: '${f.path} has "$word"');
      }
      for (final line in src.split('\n')) {
        final t = line.trim();
        if (!t.startsWith('import ')) continue;
        final ok =
            t == "import 'dart:typed_data';" ||
            t == "import 'dart:convert';" ||
            t == "import 'dart:math' show sqrt;" ||
            t == "import 'package:flutter/foundation.dart' show immutable;" ||
            (t.startsWith("import 'pool_") && !t.contains(':'));
        expect(ok, isTrue, reason: '${f.path}: $t');
      }
    }
  });
}
