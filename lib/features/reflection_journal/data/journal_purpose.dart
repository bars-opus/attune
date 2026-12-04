// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): what the
// person would like their personal journal for, asked once on its first
// open, and the prompts that fit each answer.
import 'dart:math';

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
  List<String> get prompts => switch (this) {
    JournalPurpose.understand => const [
      "What's a moment today when you felt most like yourself?",
      "What's something you care about that shaped your day?",
      'What would you like to understand better about yourself right now?',
    ],
    JournalPurpose.workThrough => const [
      "What's on your mind that you'd like to work through?",
      'What happened, in your own words, and how did it feel?',
      "What's the hardest part of what you're carrying right now?",
    ],
    JournalPurpose.patterns => const [
      'When did a familiar feeling show up today, and what set it off?',
      'What keeps coming up for you lately?',
      'What tends to lift your mood, and what tends to drain it?',
    ],
  };
}

/// One of [purpose]'s prompts, at random. [random] makes it deterministic
/// for tests.
String journalPurposePrompt(JournalPurpose purpose, {Random? random}) {
  final prompts = purpose.prompts;
  return prompts[(random ?? Random()).nextInt(prompts.length)];
}
