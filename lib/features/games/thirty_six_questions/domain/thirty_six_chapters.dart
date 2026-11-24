import 'package:flutter/foundation.dart';

/// One chapter of 36 Questions, as the screens name it.
@immutable
class ThirtySixChapterInfo {
  const ThirtySixChapterInfo({
    required this.number,
    required this.name,
    required this.description,
  });

  /// The `game_sessions.chapter` value: 1, 2 or 3.
  final int number;
  final String name;

  /// A line under the title, before the chapter starts.
  final String description;
}

/// The chapters, in the order they are played. The one place their names
/// are written.
const List<ThirtySixChapterInfo> thirtySixChapters = [
  ThirtySixChapterInfo(
    number: 1,
    name: 'Warm Up',
    description:
        "The conversation starts here. Let's get comfortable together.",
  ),
  ThirtySixChapterInfo(
    number: 2,
    name: 'Deeper',
    description: 'You have warmed up together. Chapter 2 goes deeper.',
  ),
  ThirtySixChapterInfo(
    number: 3,
    name: 'Vulnerable',
    description:
        'You have gone deeper than most couples do. '
        'Chapter 3 is the most vulnerable.',
  ),
];

ThirtySixChapterInfo? _info(int chapter) {
  for (final info in thirtySixChapters) {
    if (info.number == chapter) return info;
  }
  return null;
}

/// 'Deeper'; 'Chapter 4' for a number not listed.
String thirtySixChapterName(int chapter) =>
    _info(chapter)?.name ?? 'Chapter $chapter';

/// 'Chapter 2: Deeper'; 'Chapter 4' for a number not listed.
String thirtySixChapterTitle(int chapter) {
  final info = _info(chapter);
  return info == null ? 'Chapter $chapter' : 'Chapter $chapter: ${info.name}';
}

/// The chapter's line; '' for a number not listed.
String thirtySixChapterDescription(int chapter) =>
    _info(chapter)?.description ?? '';
