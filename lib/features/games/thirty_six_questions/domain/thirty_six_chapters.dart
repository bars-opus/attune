import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// One chapter of 36 Questions, as the screens name it.
@immutable
class ThirtySixChapterInfo {
  const ThirtySixChapterInfo({required this.number});

  /// The `game_sessions.chapter` value: 1, 2 or 3.
  final int number;

  /// The chapter's name, in the reader's language.
  String name(AppLocalizations l) => switch (number) {
    1 => l.games_thirtySix_chapterName1,
    2 => l.games_thirtySix_chapterName2,
    _ => l.games_thirtySix_chapterName3,
  };

  /// A line under the title, before the chapter starts.
  String description(AppLocalizations l) => switch (number) {
    1 => l.games_thirtySix_chapterDesc1,
    2 => l.games_thirtySix_chapterDesc2,
    _ => l.games_thirtySix_chapterDesc3,
  };
}

/// The chapters, in the order they are played. The one place their names
/// are written.
const List<ThirtySixChapterInfo> thirtySixChapters = [
  ThirtySixChapterInfo(number: 1),
  ThirtySixChapterInfo(number: 2),
  ThirtySixChapterInfo(number: 3),
];

ThirtySixChapterInfo? _info(int chapter) {
  for (final info in thirtySixChapters) {
    if (info.number == chapter) return info;
  }
  return null;
}

/// 'Deeper'; 'Chapter 4' for a number not listed.
String thirtySixChapterName(AppLocalizations l, int chapter) =>
    _info(chapter)?.name(l) ?? l.games_thirtySix_chapterNumbered(chapter);

/// 'Chapter 2: Deeper'; 'Chapter 4' for a number not listed.
String thirtySixChapterTitle(AppLocalizations l, int chapter) {
  final info = _info(chapter);
  return info == null
      ? l.games_thirtySix_chapterNumbered(chapter)
      : l.games_thirtySix_chapterTitle(chapter, info.name(l));
}

/// The chapter's line; '' for a number not listed.
String thirtySixChapterDescription(AppLocalizations l, int chapter) =>
    _info(chapter)?.description(l) ?? '';
