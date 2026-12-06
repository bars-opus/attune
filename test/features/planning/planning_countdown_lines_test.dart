// The countdown's lines (owner 2026-12-06): days gone since it was added,
// lit; days left, dark. One line a day up to 20, then shared out across 20.
import 'package:attune/features/planning/domain/planning_countdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final added = DateTime(2026, 12, 1, 15, 30);

  test('one line a day: 10 days in all, 4 gone, 6 left', () {
    final l = planningCountdownLines(
      addedAt: added,
      target: DateTime(2026, 12, 11),
      today: DateTime(2026, 12, 5, 8),
    );
    expect((l.total, l.lit, l.gone, l.left, l.totalDays), (10, 4, 4, 6, 10));
  });

  test('more than 20 days: shared out across 20 lines', () {
    final l = planningCountdownLines(
      addedAt: added,
      target: DateTime(2027, 3, 11),
      today: DateTime(2027, 1, 20),
    );
    expect(l.totalDays, 100);
    expect(l.gone, 50);
    expect(l.total, 20);
    expect(l.lit, 10);
  });

  test(
    'a day still to go keeps one dark line; the first day gone lights one',
    () {
      final nearly = planningCountdownLines(
        addedAt: added,
        target: DateTime(2027, 12, 1),
        today: DateTime(2027, 11, 30),
      );
      expect(nearly.left, 1);
      expect(nearly.lit, nearly.total - 1);
      final first = planningCountdownLines(
        addedAt: added,
        target: DateTime(2027, 12, 1),
        today: DateTime(2026, 12, 2),
      );
      expect(first.gone, 1);
      expect(first.lit, 1);
    },
  );

  test('added today: nothing gone, all dark', () {
    final l = planningCountdownLines(
      addedAt: added,
      target: DateTime(2026, 12, 8),
      today: DateTime(2026, 12, 1, 20),
    );
    expect((l.lit, l.left, l.total), (0, 7, 7));
  });

  test('the day itself or after: every line lit', () {
    for (final today in [DateTime(2026, 12, 8), DateTime(2026, 12, 20)]) {
      final l = planningCountdownLines(
        addedAt: added,
        target: DateTime(2026, 12, 8),
        today: today,
      );
      expect(l.lit, l.total, reason: '$today');
      expect(l.left, 0);
    }
  });

  test(
    'no added date (a block just made here), or a date set before it: counted from today',
    () {
      final l = planningCountdownLines(
        addedAt: null,
        target: DateTime(2026, 12, 8),
        today: DateTime(2026, 12, 3),
      );
      expect((l.gone, l.left, l.total), (0, 5, 5));
      final odd = planningCountdownLines(
        addedAt: DateTime(2026, 12, 10),
        target: DateTime(2026, 12, 8),
        today: DateTime(2026, 12, 3),
      );
      expect(odd.lit, 0);
      expect(odd.left, 5);
    },
  );
}
