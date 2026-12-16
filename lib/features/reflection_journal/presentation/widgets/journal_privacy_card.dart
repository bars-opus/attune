import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    as timeline;
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The `feature_flags` key under which AI reads personal journal entries
/// (analyse-journal-entry: reflections and Patterns). Off, the entries are
/// never sent to a model (the crisis check is deterministic).
const kJournalAiInsightsFlag = 'journal_ai_insights';

/// Whether AI reads this person's entries: true or false as the server
/// says, null when it can't be read. Unknown is never taken as off: the
/// card then promises nothing either way (review I2). Read again each time
/// the journal opens, so a flag change shows on the next visit.
final journalAiInsightsOnProvider = FutureProvider.autoDispose<bool?>((
  ref,
) async {
  try {
    final row = await Supabase.instance.client
        .from('feature_flags')
        .select('enabled')
        .eq('key', kJournalAiInsightsFlag)
        .maybeSingle()
        .timeout(const Duration(seconds: 10));
    return row == null
        ? ChatFeatureFlags.defaultFor(kJournalAiInsightsFlag)
        : row['enabled'] == true;
  } catch (_) {
    return null;
  }
});

/// Where "Got it" is remembered, per account on this phone.
String journalPrivacyNoteSeenKey(String? userId) =>
    'attune.journal.privacy_note_seen.v1.${userId ?? 'signed-out'}';

/// Whether this account has put the note away.
final journalPrivacyNoteSeenProvider =
    NotifierProvider<JournalPrivacyNoteSeen, bool>(JournalPrivacyNoteSeen.new);

class JournalPrivacyNoteSeen extends Notifier<bool> {
  String get _key =>
      journalPrivacyNoteSeenKey(ref.watch(currentUserProvider)?.id);

  @override
  bool build() {
    try {
      return ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;
    } catch (_) {
      return false; // no preferences (tests, early start): not seen
    }
  }

  void dismiss() {
    state = true;
    try {
      ref.read(sharedPreferencesProvider).setBool(_key, true);
    } catch (_) {
      // Kept for this run only.
    }
  }
}

/// The personal journal's promise, in the app's info box (owner
/// 2026-12-04): this is a diary only its writer reads; the partner (by
/// first name) never sees it; and, only while it is true, that AI reads the
/// entries to show the writer their own patterns. No promise about model
/// training until the Gemini key is on the paid tier (owner: not yet).
/// Nothing says "AI" before linking (product rule).
class JournalPrivacyCard extends ConsumerWidget {
  const JournalPrivacyCard({super.key, required this.onGotIt});

  final VoidCallback onGotIt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final linked =
        ref.watch(timeline.currentRelationshipIdProvider).valueOrNull != null;
    final partner =
        linked ? ref.watch(quiz.partnerNameProvider).valueOrNull?.trim() : null;
    final ai = ref.watch(journalAiInsightsOnProvider).valueOrNull;
    final loc = AppLocalizations.of(context)!;
    final body = journalPrivacyCopy(
      loc,
      partnerFirstName:
          partner == null || partner.isEmpty
              ? null
              : partner.split(RegExp(r'\s+')).first,
      linked: linked,
      aiFlag: ai,
    );
    final words = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    // Not merged: "Got it" stays its own button for screen readers, so the
    // card is never put away by touching its words (review M3).
    return SemanticContainerWidget(
      title: loc.reflectionJournal_privacyTitle,
      content: '',
      icon: Icons.lock_outline_rounded,
      backgroundColor: theme.colorScheme.info.withValues(alpha: 0.1),
      borderColor: theme.colorScheme.info,
      iconColor: theme.colorScheme.info,
      textTheme: theme.textTheme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.xs),
          Text(body, style: words),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: onGotIt, child: Text(loc.reflectionJournal_gotIt)),
          ),
        ],
      ),
    );
  }
}

/// The card's words, only what is true today. The partner line once
/// linked. The third line: what AI does while it reads entries (never
/// before linking: product rule); "never shared" only when AI is known to
/// be off; otherwise nothing ([aiFlag] null, or on before linking: entries
/// may still be read, so no promise either way).
String journalPrivacyCopy(
  AppLocalizations loc, {
  required String? partnerFirstName,
  required bool linked,
  required bool? aiFlag,
}) {
  final parts = <String>[
    loc.reflectionJournal_privacyDiary,
    if (linked)
      loc.reflectionJournal_privacyOnlyYouPartner(
        partnerFirstName == null ? 'unnamed' : 'named',
        partnerFirstName ?? '',
      )
    else
      loc.reflectionJournal_privacyOnlyYou,
    if (aiFlag == true && linked)
      loc.reflectionJournal_privacyAi
    else if (aiFlag == false)
      loc.reflectionJournal_privacyNothingShared,
  ];
  return parts.join(' ');
}
