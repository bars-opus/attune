import 'package:supabase_flutter/supabase_flutter.dart';

import 'subscription_state.dart';

/// Reads the caller's plan from the server, and asks the server to re-read
/// the caller from RevenueCat (subscription-refresh) after a purchase.
class SubscriptionRepository {
  SubscriptionRepository({
    required Future<Object?> Function() readState,
    required Future<void> Function() refreshFromServer,
    Future<void> Function(String key)? dismissNote,
    Future<void> Function(String feature)? noteTrialUse,
  }) : _readState = readState,
       _refreshFromServer = refreshFromServer,
       _dismissNote = dismissNote ?? _nothing,
       _noteTrialUse = noteTrialUse ?? _nothing;

  static Future<void> _nothing(String _) async {}

  factory SubscriptionRepository.supabase(SupabaseClient client) =>
      SubscriptionRepository(
        readState: () => client.rpc('my_subscription_state'),
        refreshFromServer: () async {
          await client.functions.invoke('subscription-refresh');
        },
        dismissNote: (key) async {
          await client.rpc('dismiss_plan_note', params: {'p_key': key});
        },
        noteTrialUse: (feature) async {
          await client.rpc('note_my_trial_use', params: {'p_feature': feature});
        },
      );

  final Future<Object?> Function() _readState;
  final Future<void> Function() _refreshFromServer;
  final Future<void> Function(String key) _dismissNote;
  final Future<void> Function(String feature) _noteTrialUse;

  Future<SubscriptionState> fetch() async =>
      SubscriptionState.parse(await _readState());

  Future<void> refreshFromStore() => _refreshFromServer();

  /// Phase 4: hides one of the caller's notes (dismiss_plan_note).
  Future<void> dismissNote(String key) => _dismissNote(key);

  /// Phase 4: tells the server a premium view was opened during the free
  /// month (note_my_trial_use; the server accepts only its two views).
  Future<void> noteTrialUse(String feature) => _noteTrialUse(feature);
}
