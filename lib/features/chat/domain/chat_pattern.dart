// Which pattern the chat shows today (seasonal chat patterns, owner
// 2026-12-09): the couple's own days first (anniversary, milestones), then
// the seasons this person chose, else the standard pattern. Pure: the
// provider supplies today, the together date and the person's choices.
import 'package:attune/features/chat/utils/chat_text.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

import '../../couple_profile/domain/couple_profile.dart';
import '../../couple_profile/domain/together_time.dart';

enum ChatPatternKey {
  standard,
  anniversary,
  milestone,

  /// A birthday the couple saved (owner 2026-12-10): the milestone's
  /// party look and tile.
  birthday,
  newYear,
  valentines,
  christmas,
  easter,
  ramadan,
  eid;

  String get asset => switch (this) {
    standard => 'assets/images/attune_chat_pattern_v2.png',
    anniversary => 'assets/images/chat_patterns/anniversary.png',
    milestone || birthday => 'assets/images/chat_patterns/milestone.png',
    newYear => 'assets/images/chat_patterns/new_year_v2.png',
    valentines => 'assets/images/chat_patterns/valentines_v2.png',
    christmas => 'assets/images/chat_patterns/christmas_v2.png',
    easter => 'assets/images/chat_patterns/easter_v2.png',
    ramadan => 'assets/images/chat_patterns/ramadan_v2.png',
    eid => 'assets/images/chat_patterns/eid.png',
  };
}

/// The shared seasons a person can turn on. Faith and cultural seasons join
/// once their artwork has had a cultural review.
enum ChatSeason {
  newYear,
  valentines,
  christmas,
  easter,
  ramadan,
  eidAlFitr,
  eidAlAdha;

  /// Artwork reviewed and ready to show.
  bool get reviewed => true;

  /// Every season starts on (owner 2026-12-10); each person turns off
  /// the ones they don't keep.
  bool get onByDefault => true;

  /// The tile shown in this season's window (both Eids share one).
  ChatPatternKey get pattern => switch (this) {
    newYear => ChatPatternKey.newYear,
    valentines => ChatPatternKey.valentines,
    christmas => ChatPatternKey.christmas,
    easter => ChatPatternKey.easter,
    ramadan => ChatPatternKey.ramadan,
    eidAlFitr || eidAlAdha => ChatPatternKey.eid,
  };

  /// The greeting shown once in the chat when the window opens, in English.
  String get greeting => greetingText(chatEnglish());

  /// The same greeting in [loc]'s language.
  String greetingText(AppLocalizations loc) => switch (this) {
    newYear => loc.chat_greetingNewYear,
    valentines => loc.chat_greetingValentines,
    christmas => loc.chat_greetingChristmas,
    easter => loc.chat_greetingEaster,
    ramadan => loc.chat_greetingRamadan,
    eidAlFitr || eidAlAdha => loc.chat_greetingEid,
  };
}

class ChatPatternChoice {
  const ChatPatternChoice(this.key, {this.greeting, required this.windowId});

  static const standard = ChatPatternChoice(
    ChatPatternKey.standard,
    windowId: 'standard',
  );

  final ChatPatternKey key;

  /// The small line shown once in the chat while the pattern is on.
  final String? greeting;

  /// One id per occasion, so the greeting shows once per occasion.
  final String windowId;

  /// [greeting] in [loc]'s language. A saved birthday's own title stays as
  /// the person wrote it.
  String? greetingText(AppLocalizations loc) {
    final english = greeting;
    if (english == null) return null;
    final id = windowId;
    for (final season in ChatSeason.values) {
      if (id.startsWith('${season.name}-')) return season.greetingText(loc);
    }
    if (id.startsWith('anniversary-')) return loc.chat_greetingAnniversary;
    if (id == 'milestone-6-months') return loc.chat_greetingSixMonths;
    final days = RegExp(r'^milestone-(\d+)$').firstMatch(id)?.group(1);
    if (days != null) return loc.chat_greetingDayCount(int.parse(days));
    if (id.startsWith('birthday-') && english == chatEnglish().chat_greetingBirthday(chatEnglish().chat_happyBirthday)) {
      return loc.chat_greetingBirthday(loc.chat_happyBirthday);
    }
    return english;
  }

  @override
  bool operator ==(Object other) =>
      other is ChatPatternChoice &&
      other.key == key &&
      other.greeting == greeting &&
      other.windowId == windowId;

  @override
  int get hashCode => Object.hash(key, greeting, windowId);
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The counted days (owner 2026-12-10): day 90 for a new couple, day 500,
/// then every 1,000 (with 6 months and each anniversary between them).
bool _isMilestone(int days) =>
    days == 90 || days == 500 || (days > 0 && days % 1000 == 0);

/// Six months on from [since], by the calendar: the same day of the month
/// (the month's last day if it has fewer); only the month known, its 1st.
DateTime _sixMonths(TogetherSince since) {
  final d = since.date;
  final first = DateTime(d.year, d.month + 6);
  if (!since.hasDay) return first;
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day > last ? last : d.day);
}

/// A birthday saved in Together (a reminder of type birthday).
class PatternBirthday {
  const PatternBirthday({
    required this.id,
    required this.title,
    required this.date,
    required this.yearly,
  });

  final String id;

  /// What they called it ("Ama's birthday"): the greeting says it, since
  /// it may be either of theirs, or someone else's.
  final String title;

  /// The day, in this phone's time.
  final DateTime date;

  /// Comes back every year (as birthdays do); else that one date only.
  final bool yearly;

  /// Whether [day] is this birthday. Born on 29 February: the 28th in
  /// other years.
  bool isOn(DateTime day) {
    if (!yearly) return _sameDay(date, day);
    if (date.month == 2 && date.day == 29) {
      final leap = DateTime(day.year, 2, 29).month == 2;
      return day.month == 2 && day.day == (leap ? 29 : 28);
    }
    return day.month == date.month && day.day == date.day;
  }
}

ChatPatternChoice resolveChatPattern({
  required DateTime today,
  required TogetherSince? since,
  required bool blocked,
  required bool personalOn,
  required Set<ChatSeason> seasons,
  List<PatternBirthday> birthdays = const [],
}) {
  if (blocked) return ChatPatternChoice.standard;
  final day = _dateOnly(today);

  if (personalOn && since != null && since.hasDay) {
    final next = nextAnniversary(since.date, day);
    if (next.number >= 1 && _sameDay(next.next, day)) {
      return ChatPatternChoice(
        ChatPatternKey.anniversary,
        greeting: chatEnglish().chat_greetingAnniversary,
        windowId: 'anniversary-${_ymd(day)}',
      );
    }
  }
  if (personalOn) {
    for (final birthday in birthdays) {
      if (!birthday.isOn(day)) continue;
      final title = birthday.title.trim();
      return ChatPatternChoice(
        ChatPatternKey.birthday,
        greeting: chatEnglish().chat_greetingBirthday(
          title.isEmpty ? chatEnglish().chat_happyBirthday : title,
        ),
        windowId: 'birthday-${birthday.id}-${day.year}',
      );
    }
  }
  // Six months together: by the month too, so a couple who saved only the
  // month they got together has it as well.
  if (personalOn &&
      since != null &&
      since.precision != DatePrecision.year &&
      _sameDay(_sixMonths(since), day)) {
    return ChatPatternChoice(
      ChatPatternKey.milestone,
      greeting: chatEnglish().chat_greetingSixMonths,
      windowId: 'milestone-6-months',
    );
  }
  if (personalOn && since != null && since.hasDay) {
    final days = daysTogetherCount(since.date, day);
    if (_isMilestone(days)) {
      return ChatPatternChoice(
        ChatPatternKey.milestone,
        greeting: chatEnglish().chat_greetingDayCount(days),
        windowId: 'milestone-$days',
      );
    }
  }

  // The day itself wins over a longer season: Eid, then Christmas, Easter,
  // New Year and Valentine's, then the month of Ramadan.
  for (final season in _seasonOrder) {
    if (!seasons.contains(season)) continue;
    final choice = _seasonOn(season, day);
    if (choice != null) return choice;
  }
  return ChatPatternChoice.standard;
}

const _seasonOrder = [
  ChatSeason.eidAlFitr,
  ChatSeason.eidAlAdha,
  ChatSeason.christmas,
  ChatSeason.easter,
  ChatSeason.newYear,
  ChatSeason.valentines,
  ChatSeason.ramadan,
];

/// [season]'s pattern if [day] is in one of its windows.
ChatPatternChoice? _seasonOn(ChatSeason season, DateTime day) {
  switch (season) {
    case ChatSeason.newYear:
      final endsYear =
          day.month == 12 && day.day == 31
              ? day.year + 1
              : (day.month == 1 && day.day <= 2 ? day.year : null);
      if (endsYear == null) return null;
      return ChatPatternChoice(
        season.pattern,
        greeting: season.greeting,
        windowId: 'newYear-$endsYear',
      );
    case ChatSeason.valentines:
      if (day.month != 2 || day.day != 14) return null;
      return ChatPatternChoice(
        season.pattern,
        greeting: season.greeting,
        windowId: 'valentines-${day.year}',
      );
    case ChatSeason.christmas:
      if (day.month != 12 || day.day < 24 || day.day > 26) return null;
      return ChatPatternChoice(
        season.pattern,
        greeting: season.greeting,
        windowId: 'christmas-${day.year}',
      );
    case ChatSeason.easter:
      // Good Friday to Easter Monday.
      final offset = _daysBetween(easterSunday(day.year), day);
      if (offset < -2 || offset > 1) return null;
      return ChatPatternChoice(
        season.pattern,
        greeting: season.greeting,
        windowId: 'easter-${day.year}',
      );
    case ChatSeason.ramadan:
      for (final (start, eid) in _ramadans) {
        if (!day.isBefore(start) && day.isBefore(eid)) {
          return ChatPatternChoice(
            season.pattern,
            greeting: season.greeting,
            windowId: 'ramadan-${_ymd(start)}',
          );
        }
      }
      return null;
    case ChatSeason.eidAlFitr:
      return _eid(season, day, [for (final (_, eid) in _ramadans) eid], 3);
    case ChatSeason.eidAlAdha:
      return _eid(season, day, _eidsAlAdha, 4);
  }
}

ChatPatternChoice? _eid(
  ChatSeason season,
  DateTime day,
  List<DateTime> firstDays,
  int length,
) {
  for (final first in firstDays) {
    final offset = _daysBetween(first, day);
    if (offset >= 0 && offset < length) {
      return ChatPatternChoice(
        season.pattern,
        greeting: season.greeting,
        windowId: '${season.name}-${_ymd(first)}',
      );
    }
  }
  return null;
}

/// Ramadan's first day and Eid al-Fitr's (the day after it ends), from the
/// Umm al-Qura calendar as published (checked 2026-12-10 against several
/// calendars). Local moon sighting can move a day either way; the Eids'
/// windows run several days. Past the table nothing shows rather than a
/// guessed date: extend it before 2031.
final List<(DateTime, DateTime)> _ramadans = [
  (DateTime(2026, 2, 18), DateTime(2026, 3, 20)),
  (DateTime(2027, 2, 8), DateTime(2027, 3, 9)),
  (DateTime(2028, 1, 28), DateTime(2028, 2, 26)),
  (DateTime(2029, 1, 16), DateTime(2029, 2, 14)),
  (DateTime(2030, 1, 5), DateTime(2030, 2, 4)),
  (DateTime(2030, 12, 26), DateTime(2031, 1, 24)),
];

/// Eid al-Adha's first day, from the same calendar.
final List<DateTime> _eidsAlAdha = [
  DateTime(2026, 5, 27),
  DateTime(2027, 5, 16),
  DateTime(2028, 5, 5),
  DateTime(2029, 4, 24),
  DateTime(2030, 4, 13),
];

/// Whole calendar days from [from] to [to], counted in UTC so a
/// daylight-saving change (a 23- or 25-hour day) never miscounts.
int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Western Easter Sunday for [year] (the Anonymous Gregorian algorithm).
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final dayOfMonth = ((h + l - 7 * m + 114) % 31) + 1;
  return DateTime(year, month, dayOfMonth);
}
