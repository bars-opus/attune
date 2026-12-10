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
  List<PatternBirthday> birthdays = const [],
}) => resolveChatPattern(
  today: today,
  since: since,
  blocked: blocked,
  personalOn: personalOn,
  seasons: seasons,
  birthdays: birthdays,
);

PatternBirthday _birthday(
  DateTime date, {
  bool yearly = true,
  String title = "Ama's birthday",
}) => PatternBirthday(id: 'b1', title: title, date: date, yearly: yearly);

void main() {
  test('asset paths: standard is the version 2 tile, the rest by snake key', () {
    expect(
      ChatPatternKey.standard.asset,
      'assets/images/attune_chat_pattern_v2.png',
    );
    expect(
      ChatPatternKey.newYear.asset,
      'assets/images/chat_patterns/new_year_v2.png',
    );
    expect(
      ChatPatternKey.anniversary.asset,
      'assets/images/chat_patterns/anniversary.png',
    );
    expect(
      ChatPatternKey.christmas.asset,
      'assets/images/chat_patterns/christmas_v2.png',
    );
  });

  test('seasons: all on by default (owner 2026-12-10)', () {
    for (final s in ChatSeason.values) {
      expect(s.reviewed, isTrue);
    }
    expect(
      {for (final s in ChatSeason.values) if (s.onByDefault) s},
      ChatSeason.values.toSet(),
    );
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

  test('month or year precision: never anniversary or a day count', () {
    final month = TogetherSince(DateTime(2021, 12, 1), DatePrecision.month);
    expect(
      _resolve(DateTime(2026, 12, 1), since: month).key,
      ChatPatternKey.standard,
    );
    expect(
      _resolve(DateTime(2022, 3, 1), since: month).key,
      ChatPatternKey.standard,
    ); // day 90 if it were a day
  });

  test('milestones: 90, 500, every 1000; not 100 or 1500', () {
    final since = _day(2020, 1, 1);
    for (final n in [90, 500, 1000, 2000]) {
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
    expect(
      _resolve(since.date.add(const Duration(days: 100)), since: since).key,
      ChatPatternKey.standard,
    );
    expect(
      _resolve(since.date.add(const Duration(days: 90)), since: since).greeting,
      'Day 90 together 💛',
    );
  });

  group('6 months together (owner 2026-12-10)', () {
    test('six calendar months on, once', () {
      final since = _day(2026, 1, 15);
      final c = _resolve(DateTime(2026, 7, 15, 9), since: since);
      expect(c.key, ChatPatternKey.milestone);
      expect(c.greeting, '6 months together 💛');
      expect(c.windowId, 'milestone-6-months');
      expect(_resolve(DateTime(2026, 7, 14), since: since).key,
          ChatPatternKey.standard);
      expect(_resolve(DateTime(2027, 1, 15), since: since).key,
          ChatPatternKey.anniversary);
      expect(_resolve(DateTime(2027, 7, 15), since: since).key,
          ChatPatternKey.standard);
    });

    test('a short month: its last day', () {
      expect(
        _resolve(DateTime(2027, 2, 28), since: _day(2026, 8, 31)).key,
        ChatPatternKey.milestone,
      );
      expect(
        _resolve(DateTime(2028, 2, 29), since: _day(2027, 8, 31)).key,
        ChatPatternKey.milestone,
      );
    });

    test('only the month known: the 1st, six months on; a year alone: never', () {
      final month = TogetherSince(DateTime(2026, 3), DatePrecision.month);
      expect(_resolve(DateTime(2026, 9, 1), since: month).greeting,
          '6 months together 💛');
      final year = TogetherSince(DateTime(2026), DatePrecision.year);
      expect(_resolve(DateTime(2026, 7, 1), since: year).key,
          ChatPatternKey.standard);
    });

    test('off with the personal switch', () {
      expect(
        _resolve(DateTime(2026, 7, 15), since: _day(2026, 1, 15), personalOn: false).key,
        ChatPatternKey.standard,
      );
    });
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

  // More seasons (owner 2026-12-10): Christmas, Easter, Ramadan and both
  // Eids, each off until you turn it on.
  ChatPatternChoice on(DateTime day, ChatSeason season) =>
      _resolve(day, seasons: {season});

  group('Christmas', () {
    test('24 to 26 December', () {
      for (final d in [24, 25, 26]) {
        final c = on(DateTime(2026, 12, d), ChatSeason.christmas);
        expect(c.key, ChatPatternKey.christmas);
        expect(c.greeting, 'Merry Christmas');
        expect(c.windowId, 'christmas-2026');
      }
      expect(on(DateTime(2026, 12, 23), ChatSeason.christmas).key,
          ChatPatternKey.standard);
      expect(on(DateTime(2026, 12, 27), ChatSeason.christmas).key,
          ChatPatternKey.standard);
    });

    test('off by default: nothing on the day', () {
      expect(_resolve(DateTime(2026, 12, 25)).key, ChatPatternKey.standard);
    });
  });

  group('Easter, Good Friday to Easter Monday, worked out each year', () {
    for (final (year, sunday) in [
      (2026, DateTime(2026, 4, 5)),
      (2027, DateTime(2027, 3, 28)),
      (2028, DateTime(2028, 4, 16)),
      (2030, DateTime(2030, 4, 21)),
      (2038, DateTime(2038, 4, 25)),
    ]) {
      test('$year', () {
        expect(easterSunday(year), sunday);
        for (final offset in [-2, -1, 0, 1]) {
          final c = on(sunday.add(Duration(days: offset)), ChatSeason.easter);
          expect(c.key, ChatPatternKey.easter);
          expect(c.greeting, 'Happy Easter');
          expect(c.windowId, 'easter-$year');
        }
        expect(
          on(sunday.subtract(const Duration(days: 3)), ChatSeason.easter).key,
          ChatPatternKey.standard,
        );
        expect(
          on(sunday.add(const Duration(days: 2)), ChatSeason.easter).key,
          ChatPatternKey.standard,
        );
      });
    }
  });

  group('Ramadan and the Eids (Umm al-Qura dates)', () {
    test('Ramadan 2027: 8 February to the day before Eid', () {
      expect(on(DateTime(2027, 2, 7), ChatSeason.ramadan).key,
          ChatPatternKey.standard);
      for (final d in [DateTime(2027, 2, 8), DateTime(2027, 3, 8)]) {
        final c = on(d, ChatSeason.ramadan);
        expect(c.key, ChatPatternKey.ramadan);
        expect(c.greeting, 'Ramadan Mubarak');
        expect(c.windowId, 'ramadan-2027-02-08');
      }
      expect(on(DateTime(2027, 3, 9), ChatSeason.ramadan).key,
          ChatPatternKey.standard);
    });

    test('Eid al-Fitr 2027: three days from 9 March', () {
      for (final d in [9, 10, 11]) {
        final c = on(DateTime(2027, 3, d), ChatSeason.eidAlFitr);
        expect(c.key, ChatPatternKey.eid);
        expect(c.greeting, 'Eid Mubarak');
        expect(c.windowId, 'eidAlFitr-2027-03-09');
      }
      expect(on(DateTime(2027, 3, 12), ChatSeason.eidAlFitr).key,
          ChatPatternKey.standard);
    });

    test('Eid al-Adha 2027: four days from 16 May', () {
      for (final d in [16, 17, 18, 19]) {
        final c = on(DateTime(2027, 5, d), ChatSeason.eidAlAdha);
        expect(c.key, ChatPatternKey.eid);
        expect(c.windowId, 'eidAlAdha-2027-05-16');
      }
      expect(on(DateTime(2027, 5, 20), ChatSeason.eidAlAdha).key,
          ChatPatternKey.standard);
    });

    test('the table runs 2026 to 2030, the 2030 Ramadan into 2031', () {
      final all = {ChatSeason.ramadan, ChatSeason.eidAlFitr};
      expect(_resolve(DateTime(2026, 2, 18), seasons: all).key,
          ChatPatternKey.ramadan);
      expect(_resolve(DateTime(2026, 3, 20), seasons: all).key,
          ChatPatternKey.eid);
      expect(_resolve(DateTime(2031, 1, 10), seasons: all).key,
          ChatPatternKey.ramadan);
      expect(_resolve(DateTime(2031, 1, 24), seasons: all).key,
          ChatPatternKey.eid);
      // Past the table: nothing rather than a guessed date.
      expect(_resolve(DateTime(2031, 12, 20), seasons: all).key,
          ChatPatternKey.standard);
    });
  });

  group('when two overlap, the day itself wins over a longer season', () {
    test('Eid al-Fitr on Valentine\'s Day 2029', () {
      final c = _resolve(
        DateTime(2029, 2, 14),
        seasons: {ChatSeason.valentines, ChatSeason.eidAlFitr},
      );
      expect(c.key, ChatPatternKey.eid);
    });

    test('Christmas during Ramadan 2030', () {
      final c = _resolve(
        DateTime(2030, 12, 26),
        seasons: {ChatSeason.christmas, ChatSeason.ramadan},
      );
      expect(c.key, ChatPatternKey.christmas);
    });

    test('New Year during Ramadan 2030', () {
      final c = _resolve(
        DateTime(2031, 1, 1),
        seasons: {ChatSeason.newYear, ChatSeason.ramadan},
      );
      expect(c.key, ChatPatternKey.newYear);
    });

    test('your anniversary still comes first', () {
      final c = _resolve(
        DateTime(2026, 12, 25),
        since: _day(2020, 12, 25),
        seasons: {ChatSeason.christmas},
      );
      expect(c.key, ChatPatternKey.anniversary);
    });
  });

  group('birthdays (owner 2026-12-10: the milestone party)', () {
    test('yearly: every year on the day, with its name', () {
      final c = _resolve(
        DateTime(2026, 3, 4, 9),
        birthdays: [_birthday(DateTime(1995, 3, 4))],
      );
      expect(c.key, ChatPatternKey.birthday);
      expect(c.greeting, "Ama's birthday 🎂");
      expect(c.windowId, 'birthday-b1-2026');
      expect(ChatPatternKey.birthday.asset, ChatPatternKey.milestone.asset);
    });

    test('not the day → nothing', () {
      expect(
        _resolve(
          DateTime(2026, 3, 5),
          birthdays: [_birthday(DateTime(1995, 3, 4))],
        ).key,
        ChatPatternKey.standard,
      );
    });

    test('a one-off date only that day', () {
      final once = [_birthday(DateTime(2026, 3, 4), yearly: false)];
      expect(_resolve(DateTime(2026, 3, 4), birthdays: once).key,
          ChatPatternKey.birthday);
      expect(_resolve(DateTime(2027, 3, 4), birthdays: once).key,
          ChatPatternKey.standard);
    });

    test('born on 29 February: the 28th in other years', () {
      final leapling = [_birthday(DateTime(1996, 2, 29))];
      expect(_resolve(DateTime(2027, 2, 28), birthdays: leapling).key,
          ChatPatternKey.birthday);
      expect(_resolve(DateTime(2028, 2, 28), birthdays: leapling).key,
          ChatPatternKey.standard);
      expect(_resolve(DateTime(2028, 2, 29), birthdays: leapling).key,
          ChatPatternKey.birthday);
    });

    test('no name: Happy birthday', () {
      expect(
        _resolve(
          DateTime(2026, 3, 4),
          birthdays: [_birthday(DateTime(1995, 3, 4), title: '  ')],
        ).greeting,
        'Happy birthday 🎂',
      );
    });

    test('off with the anniversary and milestones switch, or blocked', () {
      final b = [_birthday(DateTime(1995, 3, 4))];
      expect(_resolve(DateTime(2026, 3, 4), birthdays: b, personalOn: false).key,
          ChatPatternKey.standard);
      expect(_resolve(DateTime(2026, 3, 4), birthdays: b, blocked: true).key,
          ChatPatternKey.standard);
    });

    test('the anniversary wins; a birthday beats a milestone and a season', () {
      // Together since 2025-12-04: day 90 on 2026-03-04.
      final since = _day(2025, 12, 4);
      final b = [_birthday(DateTime(1995, 3, 4))];
      expect(_resolve(DateTime(2026, 3, 4), since: since).key,
          ChatPatternKey.milestone);
      expect(_resolve(DateTime(2026, 3, 4), since: since, birthdays: b).key,
          ChatPatternKey.birthday);
      expect(
        _resolve(
          DateTime(2026, 12, 25),
          seasons: {ChatSeason.christmas},
          birthdays: [_birthday(DateTime(1990, 12, 25))],
        ).key,
        ChatPatternKey.birthday,
      );
      expect(
        _resolve(
          DateTime(2026, 3, 4),
          since: _day(2020, 3, 4),
          birthdays: b,
        ).key,
        ChatPatternKey.anniversary,
      );
    });
  });
}
