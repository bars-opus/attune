// Which pattern the chat shows today (seasonal chat patterns, owner
// 2026-12-09): the couple's own days first (anniversary, milestones), then
// the seasons this person chose, else the standard pattern. Pure: the
// provider supplies today, the together date and the person's choices.
import 'package:intl/intl.dart';

import '../../couple_profile/domain/couple_profile.dart';
import '../../couple_profile/domain/together_time.dart';

enum ChatPatternKey {
  standard,
  anniversary,
  milestone,
  newYear,
  valentines;

  String get asset => switch (this) {
    standard => 'assets/images/attune_chat_pattern.png',
    anniversary => 'assets/images/chat_patterns/anniversary.png',
    milestone => 'assets/images/chat_patterns/milestone.png',
    newYear => 'assets/images/chat_patterns/new_year.png',
    valentines => 'assets/images/chat_patterns/valentines.png',
  };
}

/// The shared seasons a person can turn on. Faith and cultural seasons join
/// once their artwork has had a cultural review.
enum ChatSeason {
  newYear,
  valentines;

  /// Artwork reviewed and ready to show.
  bool get reviewed => true;

  bool get onByDefault => true;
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

bool _isMilestone(int days) =>
    days == 100 || days == 500 || (days > 0 && days % 1000 == 0);

ChatPatternChoice resolveChatPattern({
  required DateTime today,
  required TogetherSince? since,
  required bool blocked,
  required bool personalOn,
  required Set<ChatSeason> seasons,
}) {
  if (blocked) return ChatPatternChoice.standard;
  final day = _dateOnly(today);

  if (personalOn && since != null && since.hasDay) {
    final next = nextAnniversary(since.date, day);
    if (next.number >= 1 && _sameDay(next.next, day)) {
      return ChatPatternChoice(
        ChatPatternKey.anniversary,
        greeting: 'Happy anniversary 💛',
        windowId: 'anniversary-${_ymd(day)}',
      );
    }
    final days = daysTogetherCount(since.date, day);
    if (_isMilestone(days)) {
      return ChatPatternChoice(
        ChatPatternKey.milestone,
        greeting:
            'Day ${NumberFormat.decimalPattern('en').format(days)} together 💛',
        windowId: 'milestone-$days',
      );
    }
  }

  if (seasons.contains(ChatSeason.newYear)) {
    final endsYear =
        day.month == 12 && day.day == 31
            ? day.year + 1
            : (day.month == 1 && day.day <= 2 ? day.year : null);
    if (endsYear != null) {
      return ChatPatternChoice(
        ChatPatternKey.newYear,
        greeting: 'Happy New Year',
        windowId: 'newYear-$endsYear',
      );
    }
  }
  if (seasons.contains(ChatSeason.valentines) &&
      day.month == 2 &&
      day.day == 14) {
    return ChatPatternChoice(
      ChatPatternKey.valentines,
      greeting: "Happy Valentine's",
      windowId: 'valentines-${day.year}',
    );
  }
  return ChatPatternChoice.standard;
}
