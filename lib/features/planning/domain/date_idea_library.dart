// The built-in date idea library (owner 2026-12-07): a pool of ideas, by
// section, each explained with things to do. It lives in the app, not the
// couple's list: liking or planning one adds it to their ideas by name, so
// matches, Surprise us and Plan this date work as before.
library;

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import 'date_idea_library_data.dart';
import 'date_idea_library_text.dart';

export 'date_idea_library_data.dart' show dateIdeaLibrary;

/// A library section: one per idea, by kind.
enum DateIdeaSection {
  outdoors(Icons.park_outlined, 'green'),
  active(Icons.sports_tennis_rounded, 'rose'),
  games(Icons.sports_esports_outlined, 'indigo'),
  home(Icons.weekend_outlined, 'amber'),
  creative(Icons.palette_outlined, 'violet'),
  food(Icons.restaurant_rounded, 'orange'),
  culture(Icons.museum_outlined, 'teal'),
  relax(Icons.spa_outlined, 'green'),
  adventure(Icons.explore_outlined, 'slate');

  const DateIdeaSection(this.icon, this.color);
  final IconData icon;

  /// A Planning colour key (planning_ui.dart's palette).
  final String color;

  /// The section's name in [l]'s language.
  String label(AppLocalizations l) => switch (this) {
    outdoors => l.planning_dateIdeaSection_outdoors,
    active => l.planning_dateIdeaSection_active,
    games => l.planning_dateIdeaSection_games,
    home => l.planning_dateIdeaSection_home,
    creative => l.planning_dateIdeaSection_creative,
    food => l.planning_dateIdeaSection_food,
    culture => l.planning_dateIdeaSection_culture,
    relax => l.planning_dateIdeaSection_relax,
    adventure => l.planning_dateIdeaSection_adventure,
  };
}

/// A filter across sections.
enum DateIdeaTag {
  free,
  atHome,
  daytime,
  evening,
  rainyDay;

  /// The filter's name in [l]'s language.
  String label(AppLocalizations l) => switch (this) {
    free => l.planning_dateIdeaFilter_free,
    atHome => l.planning_dateIdeaFilter_atHome,
    daytime => l.planning_dateIdeaFilter_daytime,
    evening => l.planning_dateIdeaFilter_evening,
    rainyDay => l.planning_dateIdeaFilter_rainyDay,
  };
}

@immutable
class DateIdea {
  const DateIdea({
    required this.key,
    required this.section,
    this.tags = const {},
  });

  /// The idea's id (its ARB keys are planning_dateIdea_<key>_*).
  final String key;
  final DateIdeaSection section;
  final Set<DateIdeaTag> tags;

  /// The idea's name in [l]'s language.
  String title(AppLocalizations l) => dateIdeaTitleText(l, key);

  /// What the date is, in a sentence or two.
  String about(AppLocalizations l) => dateIdeaAboutText(l, key);

  /// Things to do on it.
  List<String> activities(AppLocalizations l) => dateIdeaActivitiesText(l, key);
}

/// How names compare: case, spacing and curly quotes ignored.
String dateIdeaNameKey(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').replaceAll('’', "'");

/// Every idea by its name in every supported language, so a name stored
/// in any of them finds the idea.
final Map<String, DateIdea> _byName = {
  for (final locale in AppLocalizations.supportedLocales)
    for (final i in dateIdeaLibrary)
      dateIdeaNameKey(i.title(lookupAppLocalizations(locale))): i,
};

/// The library idea a list idea is (by name), if any.
DateIdea? dateIdeaNamed(String name) => _byName[dateIdeaNameKey(name)];

/// The library ideas shown for [query], [section] and [tags] (all when
/// empty), in library order. The query matches a title, its about, its
/// activities or its section's name, every word somewhere.
List<DateIdea> dateIdeasMatching(
  AppLocalizations l, {
  String query = '',
  DateIdeaSection? section,
  Set<DateIdeaTag> tags = const {},
  List<DateIdea> from = dateIdeaLibrary,
}) {
  final words =
      dateIdeaNameKey(query).split(' ').where((w) => w.isNotEmpty).toList();
  return [
    for (final i in from)
      if ((section == null || i.section == section) &&
          tags.every(i.tags.contains) &&
          words.every((w) => _haystack(l, i).contains(w)))
        i,
  ];
}

String _haystack(AppLocalizations l, DateIdea i) => dateIdeaNameKey(
  [i.title(l), i.about(l), ...i.activities(l), i.section.label(l)].join(' '),
);

/// New plan's title suggestions (owner 2026-12-07): library ideas whose
/// title has a word starting with what was typed (two letters or more),
/// those starting with it first, then A to Z. None once the title is an
/// idea's own.
List<DateIdea> dateIdeaSuggestions(
  AppLocalizations l,
  String typed, {
  int max = 3,
  List<DateIdea> from = dateIdeaLibrary,
}) {
  final q = dateIdeaNameKey(typed);
  if (q.length < 2 || dateIdeaNamed(q) != null) return const [];
  bool wordStarts(DateIdea i) =>
      ' ${dateIdeaNameKey(i.title(l))}'.contains(' $q');
  final hits = [for (final i in from) if (wordStarts(i)) i]
    ..sort((a, b) {
      final as = dateIdeaNameKey(a.title(l)).startsWith(q) ? 0 : 1;
      final bs = dateIdeaNameKey(b.title(l)).startsWith(q) ? 0 : 1;
      return as != bs ? as - bs : a.title(l).compareTo(b.title(l));
    });
  return hits.take(max).toList();
}

/// A text block's Quill delta with [idea] added at its end: what the date
/// is, then its things to do as bullets. The block's own lines (its "The
/// plan" heading) stay as they are.
List<Map<String, dynamic>> dateIdeaPlanDelta(
  AppLocalizations l,
  List<dynamic> delta,
  DateIdea idea,
) {
  final ops = [for (final op in delta) Map<String, dynamic>.from(op as Map)];
  // The empty line after the heading makes way for the idea's lines.
  if (ops.isNotEmpty &&
      ops.last['insert'] == '\n' &&
      ops.last['attributes'] == null) {
    ops.removeLast();
  }
  return [
    ...ops,
    {'insert': '${idea.about(l)}\n'},
    for (final a in idea.activities(l)) ...[
      {'insert': a},
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
    ],
  ];
}
