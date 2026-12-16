// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): the
// personal journal's first run. Everything here is gated on the
// `journal_onboarding` flag; off, the journal is today's exactly.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math';

import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show userQuizzesStatusProvider;
import 'package:attune/features/reflection_journal/data/journal_prompts.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose_store.dart';
import 'package:attune/features/reflection_journal/presentation/journal_starting_point.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What this account answered on this phone: [recorded] once it chose or
/// skipped; [purpose] its answer (null when skipped).
typedef JournalPurposeRecord = ({bool recorded, JournalPurpose? purpose});

/// The signed-in account's first-run answer. Null when there is no account
/// or no device storage (nothing is asked then).
class JournalPurposeController extends Notifier<JournalPurposeRecord?> {
  JournalPurposeStore? _store;

  @override
  JournalPurposeRecord? build() {
    final account = ref.watch(journalAccountProvider);
    _store = null;
    if (account == null) return null;
    try {
      _store = JournalPurposeStore(
        ref.watch(sharedPreferencesProvider),
        userId: account,
      );
    } catch (_) {
      return null; // not set up (tests, early start)
    }
    return _read();
  }

  JournalPurposeRecord? _read() {
    final store = _store;
    if (store == null) return null;
    return (recorded: store.recorded, purpose: store.purpose);
  }

  /// Saved before the journal shows (fix round 1, M-8). A save that fails
  /// still lets the person in: this run treats it as answered, and with
  /// nothing on the phone the next launch asks again.
  Future<void> choose(JournalPurpose purpose) => _write(
    (store) => store.choose(purpose),
    (recorded: true, purpose: purpose),
  );

  /// Skip, or leaving the question: not asked again.
  Future<void> skip() =>
      _write((store) => store.skip(), (recorded: true, purpose: null));

  /// This account's journal was read with entries in it: never asked
  /// (fix round 1, I-1). Unlike an answer, a failed save leaves nothing
  /// recorded; the next open tries again, and the journal screen still
  /// never asks during a visit whose list has loaded.
  Future<void> markHadEntries() async {
    final store = _store;
    final current = state;
    if (store == null || current == null || current.recorded) return;
    try {
      await store.markHadEntries();
    } catch (error) {
      debugPrint('[journal_onboarding] mark failed: ${error.runtimeType}');
      return;
    }
    if (_store == store) state = (recorded: true, purpose: null);
  }

  Future<void> _write(
    Future<void> Function(JournalPurposeStore store) write,
    JournalPurposeRecord next,
  ) async {
    final store = _store;
    if (store == null) return;
    try {
      await write(store);
    } catch (error) {
      debugPrint('[journal_onboarding] save failed: ${error.runtimeType}');
    }
    // Another account by now: its own build has its answer.
    if (_store == store) state = next;
  }
}

final journalPurposeProvider =
    NotifierProvider<JournalPurposeController, JournalPurposeRecord?>(
      JournalPurposeController.new,
    );

/// Whether the journal opens on "What would you like this journal for?":
/// the flag on, this account not asked yet, and its journal readably empty.
/// Null while that isn't known (the flag's first read, the list loading),
/// so nothing is drawn and then swapped. A list that can't be read, or a
/// flag that can't, is today's journal.
final journalFirstRunProvider = Provider<bool?>((ref) {
  final flag = ref.watch(journalOnboardingEnabledProvider);
  if (!flag.hasValue) return flag.isLoading ? null : false;
  if (flag.value != true) return false;
  final record = ref.watch(journalPurposeProvider);
  if (record == null || record.recorded) return false;
  final list = ref.watch(journalListProvider);
  if (list.isLoading) return null;
  final page = list.valueOrNull;
  if (page == null || list.hasError) return false;
  return page.pinned.isEmpty && page.entries.isEmpty;
});

/// The prompt a new entry starts with: one that fits the first-run answer
/// while the journal has no entries yet (the first entry), else today's
/// random prompt.
String newJournalEntryPrompt(
  WidgetRef ref,
  AppLocalizations loc, {
  Random? random,
}) {
  if (ref.read(journalOnboardingOnProvider)) {
    final purpose = ref.read(journalPurposeProvider)?.purpose;
    final page = ref.read(journalListProvider).valueOrNull;
    if (purpose != null &&
        page != null &&
        page.pinned.isEmpty &&
        page.entries.isEmpty) {
      return journalPurposePrompt(loc, purpose, random: random);
    }
  }
  return randomJournalPrompt(loc);
}

/// What the Patterns tab's "Where you're starting" card shows: the two
/// ungated quizzes only (journal_starting_point.dart).
final journalStartingPointProvider = Provider<AsyncValue<JournalStartingPoint>>(
  (ref) => ref
      .watch(userQuizzesStatusProvider)
      .whenData(JournalStartingPoint.fromStatuses),
);
