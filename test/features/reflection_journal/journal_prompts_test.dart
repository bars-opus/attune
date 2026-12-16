import 'package:attune/features/reflection_journal/data/journal_prompts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

void main() {
  test('journalPrompts has at least 30 entries, all non-empty and unique', () {
    expect(journalPromptsFor(AppLocalizationsEn()).length, greaterThanOrEqualTo(30));
    expect(journalPromptsFor(AppLocalizationsEn()).toSet().length, journalPromptsFor(AppLocalizationsEn()).length);
    for (final prompt in journalPromptsFor(AppLocalizationsEn())) {
      expect(prompt.trim(), isNotEmpty);
    }
  });

  test('no prompt is a yes/no question', () {
    for (final prompt in journalPromptsFor(AppLocalizationsEn())) {
      final lower = prompt.toLowerCase();
      final startsYesNo = lower.startsWith('did ') ||
          lower.startsWith('do you ') ||
          lower.startsWith('are you ') ||
          lower.startsWith('is ') ||
          lower.startsWith('was ');
      expect(startsYesNo, isFalse, reason: 'yes/no-shaped: $prompt');
    }
  });

  test('randomJournalPrompt with a fixed seed is deterministic', () {
    final a = randomJournalPrompt(AppLocalizationsEn(), seed: 42);
    final b = randomJournalPrompt(AppLocalizationsEn(), seed: 42);
    expect(a, b);
    expect(journalPromptsFor(AppLocalizationsEn()), contains(a));
  });
}
