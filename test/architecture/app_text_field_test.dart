// Owner 2026-12-02: every text field in the app is AppTextFormField. The
// raw fields left are a different kind of control, listed here with why;
// a new raw one fails until it uses AppTextFormField or joins the list.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _allowed = {
  // The field itself, and the shared search and chat composer.
  'lib/core/widgets/app_text_form_field.dart': 1,
  'lib/core/widgets/search_text_field.dart': 1,
  'lib/features/chat/presentation/widgets/chat_text_field.dart': 1,
  // The one-time code's digit boxes.
  'lib/features/auth/sign_up/presentation/widgets/one_time_code_field.dart': 1,
  // Text on the page itself: a note's title and "Add item", a journal title.
  'lib/features/planning/presentation/screens/planning_entry_screen.dart': 1,
  'lib/features/planning/presentation/widgets/checklist_block_view.dart': 1,
  'lib/features/reflection_journal/presentation/screens/journal_entry_screen.dart':
      1,
  // White on a story's photo.
  'lib/features/stories/presentation/screens/story_reel_screen.dart': 1,
  // Games and Opinions are not changed from here (owner's standing rule).
  // The game shell's answer field (Truth or Dare's reveal moved onto it).
  'lib/features/games/platform/shell/game_answer_field.dart': 1,
  'lib/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_create_screen.dart':
      1,
  'lib/features/games/love_map/presentation/screens/love_map_question_screen.dart':
      1,
  'lib/features/games/this_or_that/presentation/screens/this_or_that_custom_create_screen.dart':
      2,
  'lib/features/games/mirror/presentation/screens/mirror_question_screen.dart':
      1,
  'lib/features/opinions/presentation/screen/comment_thread_screen.dart': 1,
  // The moderation console is its own web app.
  'lib/console/screens/console_lists.dart': 1,
  'lib/console/screens/launch_screens.dart': 1,
  'lib/console/screens/case_screen.dart': 2,
  'lib/console/console_app.dart': 1,
};

void main() {
  test('no raw text field outside the agreed few', () {
    final raw = RegExp(
      r'(?<![A-Za-z_])(?:TextField|TextFormField|CupertinoTextField)\(',
    );
    final found = <String, int>{};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync().where((l) => !l.trimLeft().startsWith('//'));
      final n = lines.fold<int>(0, (sum, l) => sum + raw.allMatches(l).length);
      if (n > 0) found[f.path] = n;
    }
    expect(found, _allowed);
  });
}
