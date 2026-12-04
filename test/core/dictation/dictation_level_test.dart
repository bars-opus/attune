// Dictation (plan 2026-12-03, Task 4): the soft live level.
import 'package:attune/core/dictation/dictation_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final android in [true, false]) {
    final lo = android ? -2.0 : -50.0;
    final hi = android ? 10.0 : 0.0;
    group(android ? 'Android rmsdB' : 'iOS dB', () {
      test('monotonic in raw', () {
        var prev = -1.0;
        for (var i = 0; i <= 40; i++) {
          final raw = lo - 5 + (hi - lo + 10) * i / 40;
          final v = DictationLevelMeter(android: android).next(raw);
          expect(v, greaterThanOrEqualTo(prev), reason: 'raw $raw');
          prev = v;
        }
      });

      test('bounded to 0..1', () {
        final m = DictationLevelMeter(android: android);
        for (final raw in [-1000.0, lo, hi, 1000.0, double.nan]) {
          for (var i = 0; i < 20; i++) {
            final v = m.next(raw);
            expect(v, inInclusiveRange(0.0, 1.0), reason: 'raw $raw');
          }
        }
      });

      test('reset goes back to 0', () {
        final m = DictationLevelMeter(android: android);
        for (var i = 0; i < 10; i++) {
          m.next(hi);
        }
        m.reset();
        expect(m.next(lo), 0);
      });

      test('a falling input decays over at least 3 steps', () {
        final m = DictationLevelMeter(android: android);
        for (var i = 0; i < 20; i++) {
          m.next(hi);
        }
        final a = m.next(lo);
        final b = m.next(lo);
        final c = m.next(lo);
        expect(a, greaterThan(b));
        expect(b, greaterThan(c));
        expect(c, greaterThan(0.5), reason: 'still visible after 3 steps');
        // A rise is quick.
        m.reset();
        expect(m.next(hi), greaterThanOrEqualTo(0.6));
      });
    });
  }
}
