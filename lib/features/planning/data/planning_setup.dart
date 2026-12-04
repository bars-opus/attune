// Journal onboarding Spec 2 (plan
// docs/superpowers/plans/2026-12-03-journal-onboarding.md): the couples
// journal's setup, as the server answers it (get_planning_setup,
// complete_planning_setup, skip_planning_setup in
// supabase/migrations/20261203500100_planning_setup.sql), and this phone's
// memory of the one-time "<Name> set up your journal" line.
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'planning_error.dart';

/// Whether [error] (get_planning_setup's) says the server has no such
/// function yet: an app newer than its server (PostgREST's PGRST202, "not
/// in the schema cache", or Postgres's 42883). Only then does the journal
/// open without its setup, as before Spec 2 (deploy-order safety). Any
/// other failure (offline, a timeout, a 5xx) keeps the setup's Retry, since
/// the home read would seed the starters (review C1).
bool planningSetupMissingOnServer(Object error) {
  final cause = error is PlanningNetwork ? error.cause : error;
  return cause is PostgrestException &&
      (cause.code == 'PGRST202' || cause.code == '42883');
}

/// Whether the couple still needs the setup, and who did it.
@immutable
class PlanningSetupStatus {
  const PlanningSetupStatus({
    required this.needsSetup,
    this.state,
    this.byName,
    this.byMe = false,
    this.already = false,
    this.entryIds = const [],
  });

  factory PlanningSetupStatus.fromJson(Map<String, dynamic> json) =>
      PlanningSetupStatus(
        needsSetup: json['needs_setup'] == true,
        state: json['state'] as String?,
        byName:
            (json['by_name'] as String?)?.trim().isEmpty ?? true
                ? null
                : (json['by_name'] as String).trim(),
        byMe: json['by_me'] == true,
        already: json['already'] == true,
        entryIds: [
          for (final id in (json['entry_ids'] as List? ?? const [])) '$id',
        ],
      );

  /// No setup row and no journal yet: ask before the first home read.
  final bool needsSetup;

  /// 'completed', 'skipped', or null (never set up).
  final String? state;

  /// The first name of the partner who set it up or skipped it (null when
  /// unknown, or when it is only a phone number).
  final String? byName;

  /// This account set it up (or skipped it).
  final bool byMe;

  /// complete_planning_setup only: it was already set up (or skipped), so
  /// nothing was made.
  final bool already;

  /// complete_planning_setup only: the plans made, in Recent order.
  final List<String> entryIds;

  bool get completed => state == 'completed';

  /// The partner set it up: this account is told once.
  bool get setUpByPartner => completed && !byMe;
}

/// The setup's step-3 picks, in their own order (the server's names).
enum PlanningSetupPick { trip, saving, moving, wedding, baby, todos }

/// The bills screen's answers (the Home & bills template's lines, then
/// "Something else"), the server's names, in order.
const planningSetupBills = [
  'rent',
  'electricity',
  'water',
  'internet',
  'tv',
  'other',
];

/// The date ideas screen's answers, the server's names, in order.
const planningSetupDateIdeas = [
  'dinner_out',
  'movies',
  'cooking',
  'walks',
  'live_music',
  'games_night',
  'new_food',
];

/// "`<Name>` set up your journal" is said once per account, per couple, on
/// this phone (`attune.flow.<uid>.planning_setup_seen` holds the
/// relationship it was said for). Sign-out clears it with the rest of the
/// account's keys (PreferencesService.clearUserData keeps only app
/// settings).
class PlanningSetupSeenStore {
  PlanningSetupSeenStore(this._prefs, {required String userId})
    : _userId = userId;

  final SharedPreferences _prefs;
  final String _userId;

  static String keyFor(String userId) =>
      'attune.flow.$userId.planning_setup_seen';

  /// Every account's key (the sign-out wipe, device_wipes.dart).
  static bool isKey(String key) =>
      key.startsWith('attune.flow.') && key.endsWith('.planning_setup_seen');

  bool seen(String relationshipId) =>
      _prefs.getString(keyFor(_userId)) == relationshipId;

  Future<void> markSeen(String relationshipId) =>
      _prefs.setString(keyFor(_userId), relationshipId);
}
