// Owner 2026-12-02: Together since shows how long, large, above the date.
import 'package:attune/features/couple_profile/presentation/about_us_copy.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  (int, int, int) span(DateTime a, DateTime b) {
    final t = timeTogether(a, b);
    return (t.years, t.months, t.days);
  }

  test('whole years, months and days', () {
    expect(span(DateTime(2021, 3, 2), DateTime(2024, 6, 6)), (3, 3, 4));
    expect(span(DateTime(2024, 6, 6), DateTime(2024, 6, 6)), (0, 0, 0));
    expect(span(DateTime(2023, 6, 7), DateTime(2024, 6, 6)), (0, 11, 30));
    // A 29 February's year is up on 28 February.
    expect(span(DateTime(2020, 2, 29), DateTime(2021, 2, 28)), (1, 0, 0));
    expect(span(DateTime(2020, 2, 29), DateTime(2021, 3, 1)), (1, 0, 1));
  });

  test('a month end steps to a short month\'s last day', () {
    expect(span(DateTime(2024, 1, 31), DateTime(2024, 3, 1)), (0, 1, 1));
    expect(span(DateTime(2024, 1, 31), DateTime(2024, 2, 29)), (0, 1, 0));
    expect(span(DateTime(2023, 12, 31), DateTime(2024, 1, 30)), (0, 0, 30));
  });

  test('never negative; a future date reads as today', () {
    expect(span(DateTime(2030, 1, 1), DateTime(2024, 1, 1)), (0, 0, 0));
  });

  test('in words, the zero parts left out', () async {
    final loc = await AppLocalizations.delegate.load(const Locale('en'));
    expect(
      timeTogetherText(loc, DateTime(2021, 3, 2), DateTime(2024, 6, 6)),
      '3 years, 3 months, 4 days',
    );
    expect(
      timeTogetherText(loc, DateTime(2023, 6, 6), DateTime(2024, 6, 6)),
      '1 year',
    );
    expect(
      timeTogetherText(loc, DateTime(2024, 5, 5), DateTime(2024, 6, 6)),
      '1 month, 1 day',
    );
    expect(
      timeTogetherText(loc, DateTime(2024, 6, 6), DateTime(2024, 6, 6)),
      'Starting today',
    );
  });

  test('the warm line, by how long', () async {
    final loc = await AppLocalizations.delegate.load(const Locale('en'));
    final today = DateTime(2024, 6, 6);
    expect(
      timeTogetherCheer(loc, DateTime(2024, 1, 1), today),
      "Every story starts somewhere. Here's to yours.",
    );
    expect(
      timeTogetherCheer(loc, DateTime(2021, 1, 1), today),
      "Look how far you've come together.",
    );
    expect(
      timeTogetherCheer(loc, DateTime(2018, 1, 1), today),
      'Years of choosing each other.',
    );
    expect(
      timeTogetherCheer(loc, DateTime(2010, 1, 1), today),
      "A decade and more. That's something to celebrate.",
    );
  });

  test('the next anniversary, and how long until it', () async {
    final loc = await AppLocalizations.delegate.load(const Locale('en'));
    final today = DateTime(2024, 6, 6);
    expect(nextAnniversary(DateTime(2019, 10, 14), today), DateTime(2024, 10, 14));
    expect(nextAnniversary(DateTime(2019, 3, 1), today), DateTime(2025, 3, 1));
    expect(nextAnniversary(DateTime(2020, 2, 29), DateTime(2025, 1, 1)), DateTime(2025, 2, 28));
    expect(
      anniversaryCountdownText(loc, DateTime(2019, 10, 14), today),
      'Your next anniversary is in 4 months, 8 days',
    );
    expect(
      anniversaryCountdownText(loc, DateTime(2019, 6, 7), today),
      'Your next anniversary is in 1 day',
    );
    expect(
      anniversaryCountdownText(loc, DateTime(2019, 6, 6), today),
      'Your anniversary is today',
    );
  });
}
