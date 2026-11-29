// Owner 2026-11-28: A2 says why it asks for the date, for the path chosen on
// Welcome; with no path (settings, a guest) the plain hint stays.

import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/birth_date_step.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  for (final (path, hint) in <(AppPath?, String)>[
    (
      AppPath.relationship,
      'It helps make your time together with your partner personal. '
          'Attune is for adults 18+.',
    ),
    (
      AppPath.dating,
      "We use your age to introduce you to people in the age range you're "
          'after, and only ever show your age. Attune is for adults 18+, and '
          'a false date breaks our terms.',
    ),
    (
      AppPath.justMe,
      "Attune is for adults 18+. Adding your date of birth confirms you're "
          '18 or over, and a false date breaks our terms. We only ever show '
          'your age.',
    ),
    (null, 'We only ever show your age, never your birthday.'),
  ]) {
    testWidgets('${path?.wire ?? 'no path'}: its own hint', (tester) async {
      await pumpFlowScreen(
        tester,
        () => BirthDateStep(
          order: BirthDateOrder.dayMonthYear,
          todayUtc: DateTime.utc(2026, 11, 28),
          onSubmit: (_) {},
          path: path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(hint), findsOneWidget);
    });
  }
}
