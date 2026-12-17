import 'package:attune/features/quiz/presentation/widgets/share_quiz_button.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Owner 2026-12-17: a shared conflict or communication result feeds the
  // AI monthly summary (generate-verdict), so the confirmation says so.
  for (final quiz in ['conflict', 'communication']) {
    test('$quiz: the confirmation says it joins Your monthly summary', () {
      final message = shareQuizConfirmationMessage(quiz);
      expect(
        message,
        contains(
          'It will also be part of Your monthly summary, which our AI '
          'provider writes for you both.',
        ),
      );
      expect(message, contains('You can stop sharing at any time.'));
    });
  }

  test('what feels loving never joins the summary, so it does not say so', () {
    expect(
      shareQuizConfirmationMessage('love_language'),
      isNot(contains('monthly summary')),
    );
  });
}
