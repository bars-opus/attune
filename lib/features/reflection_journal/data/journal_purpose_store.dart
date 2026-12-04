import 'package:attune/features/reflection_journal/data/journal_purpose.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Journal onboarding Spec 3: the personal journal's first-run answer, per
/// account on this phone (`attune.flow.<uid>.journal_purpose`, the Me
/// home's key shape). It holds the purpose's key, `skipped` when the
/// person skipped (or left) the question, or `had_entries` when their
/// journal was first read with entries in it (fix round 1, I-1); in each
/// case it is not asked again. Kept on this phone rather than in the one
/// per-user journal row on the server (journal_reminder_settings, which is
/// the reminder's), so it needs no migration. Goes on sign-out for every
/// account on the phone (device_wipes.dart,
/// `journal_onboarding.journal_purpose`).
class JournalPurposeStore {
  JournalPurposeStore(this._prefs, {required String userId}) : _userId = userId;

  final SharedPreferences _prefs;
  final String _userId;

  static const skippedValue = 'skipped';
  static const hadEntriesValue = 'had_entries';

  static String keyFor(String userId) => 'attune.flow.$userId.journal_purpose';

  /// Every account's key (the sign-out wipe).
  static bool isKey(String key) =>
      key.startsWith('attune.flow.') && key.endsWith('.journal_purpose');

  String? get _value => _prefs.getString(keyFor(_userId));

  /// The question was answered or skipped by this account on this phone.
  bool get recorded =>
      _value == skippedValue ||
      _value == hadEntriesValue ||
      JournalPurpose.fromKey(_value) != null;

  /// The answer, or null (not asked yet, or skipped).
  JournalPurpose? get purpose => JournalPurpose.fromKey(_value);

  Future<void> choose(JournalPurpose purpose) =>
      _prefs.setString(keyFor(_userId), purpose.key);

  Future<void> skip() => _prefs.setString(keyFor(_userId), skippedValue);

  /// This account's journal already had entries: never asked.
  Future<void> markHadEntries() =>
      _prefs.setString(keyFor(_userId), hadEntriesValue);
}
