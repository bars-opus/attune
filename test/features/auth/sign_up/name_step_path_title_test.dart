// Owner 2026-11-28: A1's title follows the path chosen on Welcome, and the
// name question moves into the hint under it.

import 'package:attune/features/auth/sign_up/presentation/steps/name_step.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  const ask = 'What would you like to be called?\n';

  for (final (path, title, why) in [
    (
      AppPath.relationship,
      "Glad you'll use Attune with your partner.",
      "It's how your partner will see you.",
    ),
    (
      AppPath.dating,
      "Let's get you ready to meet someone.",
      "It's how the people you meet here will see you.",
    ),
    (
      AppPath.justMe,
      'A journey just for you.',
      "For now it's just for you. If you meet someone or add your partner "
          "later, it's how they'll see you.",
    ),
  ]) {
    testWidgets('${path.wire}: its own title, the question in the hint', (
      tester,
    ) async {
      await pumpFlowScreen(
        tester,
        () => NameStep(onSubmit: (_) {}, onBack: () {}, path: path),
      );
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text('$ask$why'), findsOneWidget);
    });
  }

  testWidgets('no path: the plain question and hint, as before', (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => NameStep(onSubmit: (_) {}));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to be called?'), findsOneWidget);
    expect(
      find.text(
        "It's how your partner, or someone you meet here, will see you.",
      ),
      findsOneWidget,
    );
  });
}
