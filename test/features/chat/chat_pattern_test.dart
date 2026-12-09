import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:flutter_test/flutter_test.dart';

TogetherSince _day(int y, int m, int d) =>
    TogetherSince(DateTime(y, m, d), DatePrecision.day);

ChatPatternChoice _resolve(
  DateTime today, {
  TogetherSince? since,
  bool blocked = false,
  bool personalOn = true,
  Set<ChatSeason> seasons = const {},
}) => resolveChatPattern(
  today: today,
  since: since,
  blocked: blocked,
  personalOn: personalOn,
  seasons: seasons,
);

void main() {
  test('asset paths: standard keeps its old path, the rest by snake key', () {
    expect(
      ChatPatternKey.standard.asset,
      'assets/images/attune_chat_pattern.png',
    );
    expect(
      ChatPatternKey.newYear.asset,
      'assets/images/chat_patterns/new_year.png',
    );
    expect(
      ChatPatternKey.anniversary.asset,
      'assets/images/chat_patterns/anniversary.png',
    );
  });

  test('seasons: both reviewed and on by default', () {
    for (final s in ChatSeason.values) {
      expect(s.reviewed, isTrue);
      expect(s.onByDefault, isTrue);
    }
  });

  test('blocked → standard, even on the anniversary', () {
    final c = _resolve(
      DateTime(2026, 12, 9),
      since: _day(2021, 12, 9),
      blocked: true,
      seasons: ChatSeason.values.toSet(),
    );
    expect(c.key, ChatPatternKey.standard);
    expect(c.greeting, isNull);
    expect(c.windowId, 'standard');
  });

  test('the anniversary day: anniversary pattern and greeting', () {
    final c = _resolve(DateTime(2026, 12, 9, 15, 30), since: _day(2021, 12, 9));
    expect(c.key, ChatPatternKey.anniversary);
    expect(c.greeting, 'Happy anniversary 💛');
    expect(c.windowId, 'anniversary-2026-12-09');
  });

  test('the start day itself is not an anniversary (year 0)', () {
    final c = _resolve(DateTime(2026, 12, 9), since: _day(2026, 12, 9));
    expect(c.key, ChatPatternKey.standard);
  });

  test(
    'a Feb 29 start counts on Feb 28 in other years, Feb 29 in leap years',
    () {
      final since = _day(2020, 2, 29);
      expect(
        _resolve(DateTime(2025, 2, 28), since: since).key,
        ChatPatternKey.anniversary,
      );
      expect(
        _resolve(DateTime(2024, 2, 29), since: since).key,
        ChatPatternKey.anniversary,
      );
      expect(
        _resolve(DateTime(2024, 2, 28), since: since).key,
        ChatPatternKey.standard,
      );
    },
  );

  test('month or year precision: never anniversary or milestone', () {
    final month = TogetherSince(DateTime(2021, 12, 1), DatePrecision.month);
    expect(
      _resolve(DateTime(2026, 12, 1), since: month).key,
      ChatPatternKey.standard,
    );
    expect(
      _resolve(DateTime(2022, 3, 11), since: month).key,
      ChatPatternKey.standard,
    ); // day 100 if it were a day
  });

  test('milestones: 100, 500, every 1000; not 1500', () {
    final since = _day(2020, 1, 1);
    for (final n in [100, 500, 1000, 2000]) {
      final c = _resolve(since.date.add(Duration(days: n)), since: since);
      expect(c.key, ChatPatternKey.milestone, reason: 'day $n');
    }
    final thousand = _resolve(
      since.date.add(const Duration(days: 1000)),
      since: since,
    );
    expect(thousand.greeting, 'Day 1,000 together 💛');
    expect(thousand.windowId, startsWith('milestone-'));
    expect(
      _resolve(since.date.add(const Duration(days: 1500)), since: since).key,
      ChatPatternKey.standard,
    );
  });

  test('personal off: no anniversary or milestone', () {
    final c = _resolve(
      DateTime(2026, 12, 9),
      since: _day(2021, 12, 9),
      personalOn: false,
    );
    expect(c.key, ChatPatternKey.standard);
  });

  test('New Year: Dec 31 to Jan 2, one window named for the year it ends', () {
    const s = {ChatSeason.newYear};
    for (final d in [
      DateTime(2026, 12, 31),
      DateTime(2027, 1, 1),
      DateTime(2027, 1, 2),
    ]) {
      final c = _resolve(d, seasons: s);
      expect(c.key, ChatPatternKey.newYear, reason: '$d');
      expect(c.greeting, 'Happy New Year');
      expect(c.windowId, 'newYear-2027');
    }
    expect(
      _resolve(DateTime(2027, 1, 3), seasons: s).key,
      ChatPatternKey.standard,
    );
    expect(
      _resolve(DateTime(2026, 12, 30), seasons: s).key,
      ChatPatternKey.standard,
    );
  });

  test("Valentine's only when chosen", () {
    expect(_resolve(DateTime(2027, 2, 14)).key, ChatPatternKey.standard);
    final c = _resolve(DateTime(2027, 2, 14), seasons: {ChatSeason.valentines});
    expect(c.key, ChatPatternKey.valentines);
    expect(c.greeting, "Happy Valentine's");
    expect(c.windowId, 'valentines-2027');
  });

  test('the anniversary wins over a season on the same day', () {
    final c = _resolve(
      DateTime(2027, 2, 14),
      since: _day(2020, 2, 14),
      seasons: {ChatSeason.valentines},
    );
    expect(c.key, ChatPatternKey.anniversary);
  });

  test('no together date: seasons still work', () {
    final c = _resolve(DateTime(2027, 1, 1), seasons: {ChatSeason.newYear});
    expect(c.key, ChatPatternKey.newYear);
  });
}
