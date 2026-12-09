// The built-in date idea library (owner 2026-12-07): a pool of ideas, by
// section, each explained with things to do. It lives in the app, not the
// couple's list: liking or planning one adds it to their ideas by name, so
// matches, Surprise us and Plan this date work as before.
library;

import 'package:flutter/material.dart';

import 'date_idea_library_data.dart';

export 'date_idea_library_data.dart' show dateIdeaLibrary;

/// A library section: one per idea, by kind.
enum DateIdeaSection {
  outdoors('Outdoors & nature', Icons.park_outlined, 'green'),
  active('Active & sporty', Icons.sports_tennis_rounded, 'rose'),
  games('Games & play', Icons.sports_esports_outlined, 'indigo'),
  home('Cosy at home', Icons.weekend_outlined, 'amber'),
  creative('Creative', Icons.palette_outlined, 'violet'),
  food('Food & drink', Icons.restaurant_rounded, 'orange'),
  culture('Culture & learning', Icons.museum_outlined, 'teal'),
  relax('Relax & pamper', Icons.spa_outlined, 'green'),
  adventure('Adventures & outings', Icons.explore_outlined, 'slate');

  const DateIdeaSection(this.label, this.icon, this.color);
  final String label;
  final IconData icon;

  /// A Planning colour key (planning_ui.dart's palette).
  final String color;
}

/// A filter across sections.
enum DateIdeaTag {
  free('Free'),
  atHome('At home'),
  daytime('Daytime'),
  evening('Evening'),
  rainyDay('Rainy day');

  const DateIdeaTag(this.label);
  final String label;
}

@immutable
class DateIdea {
  const DateIdea({
    required this.key,
    required this.title,
    required this.section,
    required this.about,
    required this.activities,
    this.tags = const {},
  });

  final String key;
  final String title;
  final DateIdeaSection section;

  /// What the date is, in a sentence or two.
  final String about;

  /// Things to do on it.
  final List<String> activities;
  final Set<DateIdeaTag> tags;
}

/// How names compare: case, spacing and curly quotes ignored.
String dateIdeaNameKey(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').replaceAll('’', "'");

final Map<String, DateIdea> _byName = {
  for (final i in dateIdeaLibrary) dateIdeaNameKey(i.title): i,
};

/// The library idea a list idea is (by name), if any.
DateIdea? dateIdeaNamed(String name) => _byName[dateIdeaNameKey(name)];

/// The library ideas shown for [query], [section] and [tags] (all when
/// empty), in library order. The query matches a title, its about, its
/// activities or its section's name, every word somewhere.
List<DateIdea> dateIdeasMatching({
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
          words.every((w) => _haystack(i).contains(w)))
        i,
  ];
}

String _haystack(DateIdea i) => dateIdeaNameKey(
  [i.title, i.about, ...i.activities, i.section.label].join(' '),
);

/// New plan's title suggestions (owner 2026-12-07): library ideas whose
/// title has a word starting with what was typed (two letters or more),
/// those starting with it first, then A to Z. None once the title is an
/// idea's own.
List<DateIdea> dateIdeaSuggestions(
  String typed, {
  int max = 3,
  List<DateIdea> from = dateIdeaLibrary,
}) {
  final q = dateIdeaNameKey(typed);
  if (q.length < 2 || dateIdeaNamed(q) != null) return const [];
  bool wordStarts(DateIdea i) =>
      ' ${dateIdeaNameKey(i.title)}'.contains(' $q');
  final hits = [for (final i in from) if (wordStarts(i)) i]
    ..sort((a, b) {
      final as = dateIdeaNameKey(a.title).startsWith(q) ? 0 : 1;
      final bs = dateIdeaNameKey(b.title).startsWith(q) ? 0 : 1;
      return as != bs ? as - bs : a.title.compareTo(b.title);
    });
  return hits.take(max).toList();
}

/// A text block's Quill delta with [idea] added at its end: what the date
/// is, then its things to do as bullets. The block's own lines (its "The
/// plan" heading) stay as they are.
List<Map<String, dynamic>> dateIdeaPlanDelta(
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
    {'insert': '${idea.about}\n'},
    for (final a in idea.activities) ...[
      {'insert': a},
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
    ],
  ];
}
