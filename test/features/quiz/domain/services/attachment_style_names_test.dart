// Owner 2026-12-17: research names four adult attachment styles (secure,
// anxious, avoidant, fearful-avoidant). A middle-range score is shown as
// one of the four with a lean, never as an invented blended style
// ("Secure-avoidant" read like a pairing of two people).
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String name(String type) =>
      AttachmentScoringService.getDisplayNameFromType(type);

  test('the four styles keep their names', () {
    expect(name('secure'), 'Secure');
    expect(name('anxious'), 'Anxious');
    expect(name('avoidant'), 'Avoidant');
    expect(name('fearful'), 'Fearful-avoidant');
  });

  test('a middle-range score is a style with a lean', () {
    expect(name('anxious_secure'), 'Secure, leaning anxious');
    expect(name('secure_avoidant'), 'Secure, leaning avoidant');
    expect(name('anxious_avoidant'), 'Anxious, leaning fearful-avoidant');
    expect(name('avoidant_anxious'), 'Avoidant, leaning fearful-avoidant');
    expect(name('fearful_secure'), 'Between all four styles');
  });

  test('no invented blended name is ever shown', () {
    const types = [
      'secure', 'anxious', 'avoidant', 'fearful', 'anxious_secure',
      'secure_avoidant', 'anxious_avoidant', 'avoidant_anxious',
      'fearful_secure',
    ];
    for (final t in types) {
      expect(
        name(t),
        isNot(anyOf(
          'Anxious-secure',
          'Secure-avoidant',
          'Anxious-avoidant',
          'Avoidant-anxious',
          'Cautiously secure',
        )),
        reason: t,
      );
    }
  });
}
