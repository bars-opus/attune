// lib/features/conflict_toolkit/data/toolkit_texts.dart
//
// Spec 8 (research 06 B3, 05 Part C; plan review M2, M3): the toolkit's
// fixed words, bound verbatim, and the two scaffolds that put a person's
// own words into the composer. Nothing here sends.
//
// The pause words below stay English: the server holds the same words
// (`pause_text`) and sends them to the partner. The repair phrases, notes
// and sentence scaffolds read from the language files.

import 'package:attune/i10n/generated/app_localizations.dart';

/// The three pause messages; the server holds the same words
/// (`pause_text`) and the client sends only which one. 2 and 3 await
/// clinician wording.
// i18n-ignore: server-held words (pause_text); the client sends only the number.
const kPauseTexts = <int, String>{
  1:
      "I'm getting flooded. I'm stepping back for 30 minutes, not away from "
      "you. I'll come back.",
  2:
      "[DRAFT] I need a short break so I don't say something I don't mean. "
      "I'll be back in 20 minutes.",
  3:
      '[DRAFT] This matters to me and I want to get it right. Can we come '
      'back to it in 45 minutes?',
};

/// The return each pause names, for the sender's own timer.
const kPauseMinutes = <int, int>{1: 30, 2: 20, 3: 45};

/// The partner's one optional answer.
// i18n-ignore: server-held words, sent as the partner's reply.
const kPauseReplyText = "Okay. I'll be here.";

/// Part C, verbatim. Six short lines that fill the composer; they read from
/// the language files.
List<String> repairPhrases(AppLocalizations l) => [
  l.toolkit_repair1,
  l.toolkit_repair2,
  l.toolkit_repair3,
  l.toolkit_repair4,
  l.toolkit_repair5,
  l.toolkit_repair6,
];

String apologyLine(AppLocalizations l) => l.toolkit_apologyLine;

/// Shown when an apology asks for forgiveness (Part C: never a request).
String noForgivenessNote(AppLocalizations l) => l.toolkit_noForgivenessNote;

/// The sender's own card while the pause runs.
String selfSoothingCopy(AppLocalizations l) => l.toolkit_selfSoothing;

/// Generic on purpose: it says nothing to anyone glancing at the screen.
String returnPrompt(AppLocalizations l) => l.toolkit_returnPrompt;

/// The seven needs (the translator's taxonomy), as they read after
/// "I need". The seventh's definition awaits clinician sign-off.
Map<String, String> conversationNeeds(AppLocalizations l) => {
  'respect': l.toolkit_need_respect,
  'fairness': l.toolkit_need_fairness,
  'affection': l.toolkit_need_affection,
  'security': l.toolkit_need_security,
  'autonomy': l.toolkit_need_autonomy,
  'rest': l.toolkit_need_rest,
  'communal_obligation': l.toolkit_need_communal_obligation,
};

/// Both flags, so the toolkit never shows without the safety check that
/// gates its one conjoint step (plan review I5).
bool toolkitVisible({required bool toolkit, required bool safetyCheck}) =>
    toolkit && safetyCheck;

String _clause(String s) =>
    s.trim().replaceFirst(RegExp(r'[.!?,;:\s]+$'), '').trim();

/// "I'm sorry I …. I know that …. To make it right, I'll …. Next time,
/// I'll …." from the four fields; null without the first. Never adds a
/// request for forgiveness.
String? assembleApology(
  AppLocalizations l, {
  required String did,
  String cost = '',
  String repair = '',
  String different = '',
}) {
  final d = _clause(did);
  if (d.isEmpty) return null;
  final c = _clause(cost);
  final r = _clause(repair);
  final n = _clause(different);
  return [
    l.toolkit_apology_did(d),
    if (c.isNotEmpty) l.toolkit_apology_cost(c),
    if (r.isNotEmpty) l.toolkit_apology_repair(r),
    if (n.isNotEmpty) l.toolkit_apology_different(n),
  ].join(' ');
}

/// Observation, feeling, need, request; null without the first two.
String? assembleConversationStart(
  AppLocalizations l, {
  String observation = '',
  String feeling = '',
  String? need,
  String request = '',
}) {
  final o = _clause(observation);
  final f = _clause(feeling);
  if (o.isEmpty || f.isEmpty) return null;
  final n = need == null ? null : conversationNeeds(l)[need];
  final q = _clause(request);
  return [
    l.toolkit_start_feeling(o, f),
    if (n != null) l.toolkit_start_need(n),
    if (q.isNotEmpty) l.toolkit_start_request(q),
  ].join(' ');
}
