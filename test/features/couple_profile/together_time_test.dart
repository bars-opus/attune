import 'package:attune/features/couple_profile/domain/together_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('days together: whole calendar days, never below 0', () {
    expect(daysTogetherCount(DateTime(2025, 1, 1, 23, 59), DateTime(2025, 1, 2, 0, 1)), 1);
    expect(daysTogetherCount(DateTime(2026, 1, 1), DateTime(2025, 5, 5)), 0);
  });

  group('nextAnniversary', () {
    test('later this year: which one, and the last one before it', () {
      final a = nextAnniversary(DateTime(2021, 7, 3), DateTime(2025, 5, 1));
      expect(a.next, DateTime(2025, 7, 3));
      expect(a.number, 4);
      expect(a.previous, DateTime(2024, 7, 3));
    });

    test('already passed this year: next year', () {
      final a = nextAnniversary(DateTime(2021, 7, 3), DateTime(2025, 8, 1));
      expect(a.next, DateTime(2026, 7, 3));
      expect(a.number, 5);
    });

    test('on the day itself, it is today', () {
      final a = nextAnniversary(DateTime(2021, 7, 3), DateTime(2025, 7, 3, 9));
      expect(a.next, DateTime(2025, 7, 3));
      expect(a.number, 4);
    });

    test('before the first, it counts from the start', () {
      final a = nextAnniversary(DateTime(2025, 7, 3), DateTime(2025, 7, 3));
      expect(a.next, DateTime(2026, 7, 3));
      expect(a.number, 1);
      expect(a.previous, DateTime(2025, 7, 3));
    });

    test('29 February falls on the 28th without a leap day', () {
      final a = nextAnniversary(DateTime(2024, 2, 29), DateTime(2025, 1, 1));
      expect(a.next, DateTime(2025, 2, 28));
      expect(a.number, 1);
    });
  });

  test('ordinals', () {
    expect([1, 2, 3, 4, 11, 12, 13, 21, 22, 101, 111].map(ordinal).toList(),
        ['1st', '2nd', '3rd', '4th', '11th', '12th', '13th', '21st', '22nd', '101st', '111th']);
  });
}
