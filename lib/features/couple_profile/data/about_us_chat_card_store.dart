import 'package:shared_preferences/shared_preferences.dart';

/// Journal onboarding Spec 1: the empty chat's "About us" card's "Not now",
/// per account on this phone (`attune.flow.<uid>.about_us_chat_not_now`,
/// the Me home's key shape). It holds the relationship it was said for, so
/// a new couple is asked again. Goes on sign-out for every account on the
/// phone (device_wipes.dart, `journal_onboarding.about_us_chat_card`).
class AboutUsChatCardStore {
  AboutUsChatCardStore(this._prefs, {required String userId})
    : _userId = userId;

  final SharedPreferences _prefs;
  final String _userId;

  static String keyFor(String userId) =>
      'attune.flow.$userId.about_us_chat_not_now';

  /// Every account's key (the sign-out wipe).
  static bool isKey(String key) =>
      key.startsWith('attune.flow.') && key.endsWith('.about_us_chat_not_now');

  /// "Not now" was said for [relationshipId] by this account on this phone.
  bool hiddenFor(String relationshipId) =>
      _prefs.getString(keyFor(_userId)) == relationshipId;

  Future<void> hide(String relationshipId) =>
      _prefs.setString(keyFor(_userId), relationshipId);
}
