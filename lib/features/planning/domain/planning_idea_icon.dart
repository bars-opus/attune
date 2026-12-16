/// An icon that fits a date idea, from its words (owner 2026-12-07). Whole
/// words, any case; the first match in this order wins, so "Picnic in the
/// park" is a picnic and "Dance class" a dance. Anything else: a light bulb.
/// Each carries a Planning colour key (planning_ui.dart's palette).
library;

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import 'date_idea_library.dart';

const _byWord = <(List<String>, IconData, String)>[
  (
    ['movie', 'movies', 'film', 'films', 'cinema'],
    Icons.movie_outlined,
    'violet',
  ),
  (
    ['cook', 'cooking', 'bake', 'baking', 'recipe'],
    Icons.soup_kitchen_outlined,
    'orange',
  ),
  (
    ['picnic', 'park', 'garden', 'hike', 'hiking', 'nature'],
    Icons.park_outlined,
    'green',
  ),
  (
    ['dance', 'dancing', 'concert', 'music', 'karaoke'],
    Icons.music_note_rounded,
    'indigo',
  ),
  (
    ['walk', 'stroll', 'sunset', 'sunrise'],
    Icons.directions_walk_rounded,
    'amber',
  ),
  (['coffee', 'cafe', 'café', 'tea'], Icons.local_cafe_outlined, 'orange'),
  (
    ['wine', 'bar', 'cocktail', 'cocktails', 'drinks'],
    Icons.wine_bar_outlined,
    'rose',
  ),
  (
    [
      'restaurant',
      'dinner',
      'lunch',
      'brunch',
      'breakfast',
      'food',
      'eat',
      'sushi',
    ],
    Icons.restaurant_rounded,
    'rose',
  ),
  (['beach', 'swim', 'swimming', 'pool'], Icons.beach_access_outlined, 'teal'),
  (['museum', 'gallery', 'art', 'exhibition'], Icons.museum_outlined, 'violet'),
  (['game', 'games', 'board', 'bowling'], Icons.casino_outlined, 'indigo'),
  (
    ['book', 'books', 'read', 'reading', 'library'],
    Icons.menu_book_outlined,
    'teal',
  ),
  (['spa', 'massage'], Icons.spa_outlined, 'green'),
  (['bike', 'cycle', 'cycling'], Icons.directions_bike_rounded, 'green'),
  (['drive', 'road'], Icons.directions_car_outlined, 'slate'),
  (['trip', 'weekend', 'getaway', 'travel'], Icons.luggage_outlined, 'teal'),
  (['stars', 'stargazing', 'night'], Icons.nightlight_outlined, 'indigo'),
  (
    ['gym', 'yoga', 'run', 'workout', 'sport', 'sports'],
    Icons.fitness_center_rounded,
    'rose',
  ),
  (['photo', 'photos', 'photoshoot'], Icons.photo_camera_outlined, 'violet'),
  (['market', 'shopping', 'shop'], Icons.storefront_outlined, 'amber'),
  (['class', 'workshop', 'course', 'learn'], Icons.school_outlined, 'indigo'),
];

/// The words to match: a library idea's English name (the lists above are
/// English, so an idea keeps its icon in every language), else [text].
String _words(String text) {
  final idea = dateIdeaNamed(text);
  return idea == null ? text : idea.title(lookupAppLocalizations(const Locale('en')));
}

(IconData, String)? _match(String text) {
  final words = _words(text).toLowerCase().split(RegExp(r"[^a-zà-ÿ']+")).toSet();
  for (final (keys, icon, color) in _byWord) {
    if (keys.any(words.contains)) return (icon, color);
  }
  return null;
}

/// Words first (so an idea keeps its icon), then a library idea's section
/// (owner 2026-12-07), then the light bulb.
IconData planningIdeaIcon(String text) =>
    _match(text)?.$1 ?? dateIdeaNamed(text)?.section.icon ?? Icons.lightbulb_outline_rounded;

/// The idea's colour: a Planning colour key (planningTone), one per kind of
/// idea (owner 2026-12-07); slate for anything else.
String planningIdeaColor(String text) =>
    _match(text)?.$2 ?? dateIdeaNamed(text)?.section.color ?? 'slate';
