// i18n wave 6 (Opus check): the quiz status lines are worded in the app's
// language; a locale with no words falls back to English and never hides
// the person's completed quizzes.
import 'dart:ui' show Locale;

import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a supported locale gets its own words', () {
    expect(quizStatusLocalizations(const Locale('fr')).localeName, 'fr');
  });

  test('an unsupported locale falls back to English, never throws', () {
    expect(quizStatusLocalizations(const Locale('xx')).localeName, 'en');
  });
}
