// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): what the
// person would like their personal journal for, asked once on its first
// open, and the prompts that fit each answer.
import 'dart:math';

import 'package:attune/i10n/generated/app_localizations.dart';

/// One answer to "What would you like this journal for?". [key] is what
/// the device keeps (JournalPurposeStore); it never changes.
enum JournalPurpose {
  understand('understand'),
  workThrough('work_through'),
  patterns('patterns');

  const JournalPurpose(this.key);

  final String key;

  static JournalPurpose? fromKey(String? key) {
    for (final purpose in values) {
      if (purpose.key == key) return purpose;
    }
    return null;
  }

  /// Three prompts that fit this answer, in the prompt bank's rules
  /// (journal_prompts.dart): concrete, open-ended, never yes/no, never
  /// therapy-coded, and about the writer only.
  List<String> promptsFor(AppLocalizations loc) => switch (this) {
    JournalPurpose.understand => [
      loc.reflectionJournal_purposePromptUnderstand1,
      loc.reflectionJournal_purposePromptUnderstand2,
      loc.reflectionJournal_purposePromptUnderstand3,
    ],
    JournalPurpose.workThrough => [
      loc.reflectionJournal_purposePromptWorkThrough1,
      loc.reflectionJournal_purposePromptWorkThrough2,
      loc.reflectionJournal_purposePromptWorkThrough3,
    ],
    JournalPurpose.patterns => [
      loc.reflectionJournal_purposePromptPatterns1,
      loc.reflectionJournal_purposePromptPatterns2,
      loc.reflectionJournal_purposePromptPatterns3,
    ],
  };
}

/// One of [purpose]'s prompts, at random. [random] makes it deterministic
/// for tests.
String journalPurposePrompt(
  AppLocalizations loc,
  JournalPurpose purpose, {
  Random? random,
}) {
  final prompts = purpose.promptsFor(loc);
  return prompts[(random ?? Random()).nextInt(prompts.length)];
}
