// How a special day looks beyond its pattern (owner 2026-12-10): the
// garland over the Conversations cards, the tint of the chat pattern, the
// welcome moment, the greeting effect, the header hat and the day's
// reaction. One place, so every touch agrees on the day.
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:flutter/material.dart';

/// What hangs across the top of Conversations.
enum GarlandStyle {
  /// Fairy lights that twinkle (Christmas).
  fairyLights,

  /// Gold and silver streamers with little stars (New Year).
  streamers,

  /// Hanging hearts (Valentine's).
  hearts,

  /// Hearts between blush and gold pennants (anniversary).
  heartsAndPennants,

  /// Classic triangle bunting (milestones).
  bunting,

  /// Bunting of little painted eggs (Easter).
  eggs,

  /// Glowing lanterns on cords, a crescent between (Ramadan).
  lanterns,

  /// Pennants with a crescent or a star (Eid).
  crescentBunting,
}

/// The welcome moment's and the greeting effect's motion.
enum DayEffect {
  snow,
  fireworks,
  /// Gift boxes rising, lids popping into hearts (Valentine's, owner
  /// 2026-12-10: the lovers' day, something grand).
  gifts,
  hearts,
  confetti,

  /// The milestone's confetti, with one big birthday cake rising from the
  /// bottom (owner 2026-12-10).
  birthdayCake,
  blossoms,
  lanterns,
  stars,
}

/// What the header pill wears.
enum DayHat { santa, party, crescent, bunnyEars, heart }

@immutable
class DayLook {
  const DayLook({
    required this.garland,
    required this.palette,
    required this.tintLight,
    required this.tintDark,
    required this.effect,
    required this.emoji,
    required this.hat,
    required this.greetings,
  });

  final GarlandStyle garland;

  /// The garland's colours, in turn along the string.
  final List<Color> palette;

  /// The chat pattern's line colour on the day (light, dark).
  final Color tintLight;
  final Color tintDark;

  final DayEffect effect;

  /// Joins the reactions on the day.
  final String emoji;

  final DayHat hat;

  /// Messages that set off the effect for both of you (lower case, matched
  /// as words anywhere in the message).
  final List<String> greetings;

  Color tint(Brightness brightness) =>
      brightness == Brightness.dark ? tintDark : tintLight;
}

/// The reactions offered on a long press: the everyday six, or on a special
/// day its emoji first in place of the last (the rest stay a tap away in
/// More reactions), so the bar keeps its width.
List<String> dayReactionEmojis(DayLook? look) {
  const everyday = ['❤️', '👍', '😂', '🥹', '🤗', '😢'];
  if (look == null) return everyday;
  return [look.emoji, ...everyday.take(everyday.length - 1)];
}

/// The day's look, or none on an ordinary day.
DayLook? dayLookFor(ChatPatternKey key) => switch (key) {
  ChatPatternKey.standard => null,
  ChatPatternKey.christmas => const DayLook(
    garland: GarlandStyle.fairyLights,
    palette: [
      Color(0xFFE25B5B),
      Color(0xFFF2C14E),
      Color(0xFF5BAF7A),
      Color(0xFF5B9BE2),
      Color(0xFFE88AC0),
    ],
    tintLight: Color(0xFFB9D4BE),
    tintDark: Color(0xFF9FC9A8),
    effect: DayEffect.snow,
    emoji: '🎄',
    hat: DayHat.santa,
    greetings: ['merry christmas', 'happy christmas', 'merry xmas'],
  ),
  ChatPatternKey.newYear => const DayLook(
    garland: GarlandStyle.streamers,
    palette: [Color(0xFFE3B94F), Color(0xFFA9B0BC), Color(0xFFD9A441)],
    tintLight: Color(0xFFD8C89A),
    tintDark: Color(0xFFE0C97A),
    effect: DayEffect.fireworks,
    emoji: '🎆',
    hat: DayHat.party,
    greetings: ['happy new year', 'happy new years'],
  ),
  ChatPatternKey.valentines => const DayLook(
    garland: GarlandStyle.hearts,
    palette: [Color(0xFFE5485F), Color(0xFFF59AAE), Color(0xFFD9304D)],
    tintLight: Color(0xFFEDBDC7),
    tintDark: Color(0xFFF2A5B6),
    effect: DayEffect.gifts,
    emoji: '💘',
    hat: DayHat.heart,
    greetings: [
      "happy valentine's",
      'happy valentines',
      'happy valentine',
      'be my valentine',
    ],
  ),
  ChatPatternKey.anniversary => const DayLook(
    garland: GarlandStyle.heartsAndPennants,
    palette: [Color(0xFFE88E9C), Color(0xFFE2BC7A), Color(0xFFF3C6CE)],
    tintLight: Color(0xFFE6C4B4),
    tintDark: Color(0xFFE8B9A3),
    effect: DayEffect.hearts,
    emoji: '💞',
    hat: DayHat.party,
    greetings: ['happy anniversary'],
  ),
  ChatPatternKey.milestone => const DayLook(
    garland: GarlandStyle.bunting,
    palette: [
      Color(0xFFF08A7E),
      Color(0xFFF5C35B),
      Color(0xFF7CC5A1),
      Color(0xFF7FA8E8),
      Color(0xFFB79AE6),
    ],
    tintLight: Color(0xFFCBC3E8),
    tintDark: Color(0xFFB9AEF0),
    effect: DayEffect.confetti,
    emoji: '🎉',
    hat: DayHat.party,
    greetings: ['happy milestone', 'days together'],
  ),
  // The milestone's party, for a birthday (owner 2026-12-10).
  ChatPatternKey.birthday => const DayLook(
    garland: GarlandStyle.bunting,
    palette: [
      Color(0xFFF08A7E),
      Color(0xFFF5C35B),
      Color(0xFF7CC5A1),
      Color(0xFF7FA8E8),
      Color(0xFFB79AE6),
    ],
    tintLight: Color(0xFFCBC3E8),
    tintDark: Color(0xFFB9AEF0),
    effect: DayEffect.birthdayCake,
    emoji: '🎂',
    hat: DayHat.party,
    greetings: ['happy birthday', 'happy bday', 'happy birthday to you'],
  ),
  ChatPatternKey.easter => const DayLook(
    garland: GarlandStyle.eggs,
    palette: [
      Color(0xFFF6B6C8),
      Color(0xFFB7D99A),
      Color(0xFFF7DC8C),
      Color(0xFFB4C8F0),
      Color(0xFFD3B8EC),
    ],
    tintLight: Color(0xFFD2C6E6),
    tintDark: Color(0xFFC3B2EE),
    effect: DayEffect.blossoms,
    emoji: '🐣',
    hat: DayHat.bunnyEars,
    greetings: ['happy easter', 'he is risen', 'christ is risen'],
  ),
  ChatPatternKey.ramadan => const DayLook(
    garland: GarlandStyle.lanterns,
    palette: [Color(0xFFE9B44C), Color(0xFFD98E3F), Color(0xFF3F8F87)],
    tintLight: Color(0xFFC3CEE3),
    tintDark: Color(0xFFA9BCE6),
    effect: DayEffect.lanterns,
    emoji: '🌙',
    hat: DayHat.crescent,
    greetings: ['ramadan mubarak', 'ramadan kareem'],
  ),
  ChatPatternKey.eid => const DayLook(
    garland: GarlandStyle.crescentBunting,
    palette: [Color(0xFF2E8B74), Color(0xFFE2B44F), Color(0xFF4A6FB5)],
    tintLight: Color(0xFFB8D8CF),
    tintDark: Color(0xFF8FD1BE),
    effect: DayEffect.stars,
    emoji: '🌙',
    hat: DayHat.crescent,
    greetings: ['eid mubarak', 'eid saeed', 'blessed eid'],
  ),
};
