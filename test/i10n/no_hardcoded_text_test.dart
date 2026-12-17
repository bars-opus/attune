// Once an area is translated (translation plan, Waves 2+), its widgets get
// every word a person sees from the ARB files. This fails if a translated
// area gains hard-coded English in a Text or a user-facing argument.
//
// A wave adds its folders to [doneAreas] when it finishes. A literal that
// truly isn't for people to read (a key, a debug label) goes in
// [allowed] with its file, or its line ends with `// i18n-ignore`.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Folders under lib/ whose wave is finished.
const doneAreas = <String>[
  'features/auth',
  'features/onboarding',
  'features/settings',
  'features/safety',
  'features/me',
  'features/profile',
  'features/relationships',
  'features/couple_profile',
  'features/account',
  'features/data_export',
  'features/quiet_states',
];
const doneAreas = <String>['features/together', 'features/reminders', 'features/appreciation', 'features/wins'];
const doneAreas = <String>['features/planning'];
  'features/healing',
  'features/pulse',
  'features/quiz',
  'features/reflection_journal',
  'features/games/platform',
  'features/games/presentation',
  'features/games/invites',
  'features/games/data',
  'features/games/chess',
  'features/games/pool',
  'features/games/snakes_and_ladders',
  'features/games/word_hunt',
  'features/games/thirty_six_questions',
  'features/games/this_or_that',
  'features/games/truth_or_dare',
  'features/games/paint_ball',
  'features/games/constellation',
  'features/games/dots_and_boxes',
  'features/games/love_map',
  'features/games/mirror',
  'features/games/scenario',
  'features/games/sliding_scale',
  'features/games/session_games',
  'features/stories',
  'features/opinions',
  'features/timeline',
  'features/couple_map',
  'features/location',
  'features/help',
  'features/subscriptions',
  'features/community',
  'features/conflict_toolkit',
  'features/conflict_translator',
  'features/verdict',
  'features/ai_assistant',
  'features/currency',
];
const doneAreas = <String>['features/chat'];
  // Wave 10: core, home and the app theme and info screens. Not listed:
  // lib/app/routing (app_router.dart waits for the final merge), the
  // documentations (Wave 11), and the staff console and lib/dev (English).
  'core',
  'home',
  'app/app_info',
  'app/theme',
];
const doneAreas = <String>['app/documentations'];

/// Literals allowed in a done area, by file (relative to the repo root).
const allowed = <String, List<String>>{
  // The glass kit's preview gallery: a developer screen, English only.
  'lib/core/ui/glass/preview/glass_gallery.dart': [
    'Voice memo',
    'Open camera',
    'Photo library',
    'Delete',
    'M',
    'Magma',
    'Video call',
    'Call',
    'Liquid Glass',
    'Add',
    'Draw',
    'Text style',
    'Go deeper',
    'Next',
    'More',
    'Select chats',
    'Read all',
    'Status privacy',
  ],
  // Context-free code, listed in the morning notes.
  'lib/core/notifications/config/notification_config.dart': [
    'Relationship Updates',
    'Feature Announcements',
  ],
  'lib/core/notifications/domain/usecases/notify_new_shop_nearby.dart': [
    'New Shop Nearby!',
  ],
  'lib/core/services/media/image_picker_service.dart': ['Crop Image'],
  'lib/core/utils/countdown/countdown.dart': [r'Day $day of $span', 'Now'],
};

final _text = RegExp(r'''\bText\(\s*(['"])((?:(?!\1).)*)\1''');
final _argument = RegExp(
  r'''\b(?:title|label|labelText|subtitle|hintText|helperText|semanticLabel|semanticsLabel|tooltip|message)\s*:\s*(['"])((?:(?!\1).)*)\1''',
);

/// Whether [literal] reads as words for a person: it has a letter outside
/// any `${...}` and isn't a lone key-like token.
bool _isWords(String literal) {
  final plain = literal.replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), '');
  if (!RegExp('[A-Za-z]').hasMatch(plain)) return false;
  // snake_case or dotted keys, asset paths, URLs.
  if (RegExp(r'^[a-z0-9_.\-/:]+$').hasMatch(plain)) return false;
  return true;
}

void main() {
  test('done areas have no hard-coded text', () {
    final found = <String>[];
    for (final area in doneAreas) {
      final dir = Directory('lib/$area');
      expect(dir.existsSync(), isTrue, reason: 'lib/$area is not a folder');
      for (final file in dir.listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        if (file.path.endsWith('.g.dart') ||
            file.path.endsWith('.freezed.dart')) {
          continue;
        }
        final ok = allowed[file.path] ?? const <String>[];
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          final trimmed = line.trimLeft();
          if (trimmed.startsWith('//') || line.contains('i18n-ignore')) {
            continue;
          }
          for (final match in [
            ..._text.allMatches(line),
            ..._argument.allMatches(line),
          ]) {
            final literal = match.group(2)!;
            if (_isWords(literal) && !ok.contains(literal)) {
              found.add('${file.path}:${i + 1}: "$literal"');
            }
          }
        }
      }
    }
    expect(found, isEmpty, reason: 'move these into lib/i10n/app_en.arb');
  });

  test('the check finds what it should', () {
    expect(_text.firstMatch("Text('Pick dates')")?.group(2), 'Pick dates');
    expect(_argument.firstMatch('title: "Read more",')?.group(2), 'Read more');
    expect(_isWords('Read more'), isTrue);
    expect(_isWords(r'${count}'), isFalse);
    expect(_isWords('planning_read_more'), isFalse);
    expect(_isWords('assets/images/a.png'), isFalse);
    expect(_isWords(r'$name, welcome'), isTrue);
  });
}
