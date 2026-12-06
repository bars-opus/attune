// Loading looks (owner 2026-12-06): in the journals' workspaces (Planning,
// the personal journal and the shared note editor) what is on its way shows
// as a skeleton shaped like it, never a spinner. Progress bars for an action
// under way (saving, a photo's upload) are not loading content and stay.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no spinner in the workspaces', () {
    final offenders = <String>[
      for (final dir in [
        'lib/features/planning',
        'lib/features/reflection_journal',
        'lib/core/notes',
      ])
        for (final f
            in Directory(dir).listSync(recursive: true).whereType<File>())
          if (f.path.endsWith('.dart') &&
              // A spinner has no value; a ring showing a share done (the
              // plan hero's checklist pill) is progress, not loading.
              RegExp(r'CircularProgressIndicator\((?![^)]*value:)').hasMatch(f.readAsStringSync()))
            f.path,
    ];
    expect(
      offenders,
      isEmpty,
      reason: 'use a skeleton (planning_skeletons.dart, NoteEntrySkeleton)',
    );
  });
}
