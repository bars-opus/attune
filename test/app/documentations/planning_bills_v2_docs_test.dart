// Home & bills v2, Task 6: the manual's "Bills and what you spent" shows
// only while planning_bills_v2 (and Round 6, which bills build on) is on.
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(DocumentationRegistry.initialize);

  test('the passage declares its flags', () {
    expect(
      DocumentationRegistry.passageVisible('planningBillsV2', const {
        'planning_workspace_r6',
      }),
      isFalse,
    );
    expect(
      DocumentationRegistry.passageVisible('planningBillsV2', const {
        'planning_workspace_r6',
        'planning_bills_v2',
      }),
      isTrue,
    );
    expect(
      DocumentationRegistry.allRequiredFlags,
      contains('planning_bills_v2'),
    );
  });
}
