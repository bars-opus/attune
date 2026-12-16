import 'dart:math';

import 'package:attune/i10n/generated/app_localizations.dart';

/// Curated, hand-written prompt bank for the Reflection Journal's optional
/// daily inspiration banner. Rules (per design spec §4): concrete and
/// moment-anchored, never abstract; open-ended, never yes/no; never
/// therapy-coded.
List<String> journalPromptsFor(AppLocalizations loc) => [
    loc.reflectionJournal_prompt1,
    loc.reflectionJournal_prompt2,
    loc.reflectionJournal_prompt3,
    loc.reflectionJournal_prompt4,
    loc.reflectionJournal_prompt5,
    loc.reflectionJournal_prompt6,
    loc.reflectionJournal_prompt7,
    loc.reflectionJournal_prompt8,
    loc.reflectionJournal_prompt9,
    loc.reflectionJournal_prompt10,
    loc.reflectionJournal_prompt11,
    loc.reflectionJournal_prompt12,
    loc.reflectionJournal_prompt13,
    loc.reflectionJournal_prompt14,
    loc.reflectionJournal_prompt15,
    loc.reflectionJournal_prompt16,
    loc.reflectionJournal_prompt17,
    loc.reflectionJournal_prompt18,
    loc.reflectionJournal_prompt19,
    loc.reflectionJournal_prompt20,
    loc.reflectionJournal_prompt21,
    loc.reflectionJournal_prompt22,
    loc.reflectionJournal_prompt23,
    loc.reflectionJournal_prompt24,
    loc.reflectionJournal_prompt25,
    loc.reflectionJournal_prompt26,
    loc.reflectionJournal_prompt27,
    loc.reflectionJournal_prompt28,
    loc.reflectionJournal_prompt29,
    loc.reflectionJournal_prompt30,
    loc.reflectionJournal_prompt31,
    loc.reflectionJournal_prompt32,
  ];

/// [seed] makes the pick deterministic for tests; omit it in production
/// callers to get a real random pick each time.
String randomJournalPrompt(AppLocalizations loc, {int? seed}) {
  final random = seed == null ? Random() : Random(seed);
  final prompts = journalPromptsFor(loc);
  return prompts[random.nextInt(prompts.length)];
}
