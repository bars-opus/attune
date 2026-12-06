// Every Done and Save button at the top of a sheet or screen is the round
// white pill (owner 2026-12-06): PillTextButton, or BottomSheetHeader which
// always uses it. A plain text Done or Save must not come back.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no plain text Done or Save button', () {
    final plain = RegExp(
      r"""AppTextButton\(\s*text:\s*('Done'|'Save'|widget\.appBartext)""",
    );
    final offenders = <String>[
      for (final f
          in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && plain.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty, reason: 'use PillTextButton');
  });
}
