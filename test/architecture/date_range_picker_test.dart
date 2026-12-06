// One date range picker (owner 2026-12-06): every range is picked through
// showAppDateRangePicker, whose Done is the round white pill. A direct
// showDateRangePicker would bring back the plain text Save.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('showDateRangePicker is called only from the shared picker', () {
    final offenders = <String>[
      for (final f
          in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') &&
            !f.path.endsWith('core/widgets/app_date_range_picker.dart') &&
            f.readAsStringSync().contains('showDateRangePicker('))
          f.path,
    ];
    expect(offenders, isEmpty, reason: 'use showAppDateRangePicker');
  });
}
