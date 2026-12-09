import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Planning's form fields use the app's AppTextFormField. The only raw
/// TextField is the plan's title, part of the note itself. A checklist's
/// "Add item" is the app's field too, borderless (owner 2026-12-07).
void main() {
  test('no raw TextField in Planning outside the plan title', () {
    final allowed = {
      'lib/features/planning/presentation/screens/planning_entry_screen.dart': 1,
    };
    final found = <String, int>{};
    for (final f in Directory('lib/features/planning').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final n = RegExp(r'(?<![A-Za-z])TextF(?:ield|ormField)\(').allMatches(f.readAsStringSync()).length;
      if (n > 0) found[f.path] = n;
    }
    expect(found, allowed);
  });
}
