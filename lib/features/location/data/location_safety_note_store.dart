import 'package:shared_preferences/shared_preferences.dart';

/// What this phone remembers about request location's two safety notes
/// (send location phase 3), per person: whether the first-use note was
/// seen, and when the frequent-request note was put away in a chat.
///
/// On the phone only, keyed by the person's id. Sign-out clears every
/// such key (PreferencesService.clearUserData), so after signing in again
/// or reinstalling the first-use note shows once more: a safety note shown
/// again is harmless, and nothing about it is kept on the server.
abstract class LocationSafetyNoteStore {
  Future<bool> firstUseSeen(String userKey);
  Future<void> markFirstUseSeen(String userKey);
  Future<DateTime?> frequentDismissedAt(String userKey, String relationshipId);
  Future<void> dismissFrequent(
    String userKey,
    String relationshipId,
    DateTime at,
  );
}

class PrefsLocationSafetyNoteStore implements LocationSafetyNoteStore {
  const PrefsLocationSafetyNoteStore();

  static const firstUsePrefix = 'attune.location.first_use_note.';
  static const frequentPrefix = 'attune.location.frequent_note_hidden.';

  @override
  Future<bool> firstUseSeen(String userKey) async =>
      (await SharedPreferences.getInstance()).getBool(
        '$firstUsePrefix$userKey',
      ) ??
      false;

  @override
  Future<void> markFirstUseSeen(String userKey) async =>
      (await SharedPreferences.getInstance()).setBool(
        '$firstUsePrefix$userKey',
        true,
      );

  @override
  Future<DateTime?> frequentDismissedAt(
    String userKey,
    String relationshipId,
  ) async {
    final raw = (await SharedPreferences.getInstance()).getString(
      '$frequentPrefix$userKey.$relationshipId',
    );
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> dismissFrequent(
    String userKey,
    String relationshipId,
    DateTime at,
  ) async => (await SharedPreferences.getInstance()).setString(
    '$frequentPrefix$userKey.$relationshipId',
    at.toUtc().toIso8601String(),
  );
}
