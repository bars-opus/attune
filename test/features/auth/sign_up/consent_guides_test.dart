// Owner 2026-11-28: the terms screen says why its links are there, and
// "User guides" opens the guides, as the intro's Read more.

import 'package:attune/app/documentations/user_manual/widgets/all_manual_widget.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/consent_step.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  testWidgets('the reason line, then User guides opens the guides', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => ConsentStep(onAgree: () {}, onNotNow: () {}),
    );
    expect(
      find.text(
        'For transparency, these are worth reading before you continue.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('User guides'));
    await tester.tap(find.text('User guides'));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentationList), findsOneWidget);
  });
}
