import 'package:supabase_flutter/supabase_flutter.dart';

import 'subscription_state.dart';

/// Reads the caller's plan from the server, and asks the server to re-read
/// the caller from RevenueCat (subscription-refresh) after a purchase.
class SubscriptionRepository {
  SubscriptionRepository({
    required Future<Object?> Function() readState,
    required Future<void> Function() refreshFromServer,
  }) : _readState = readState,
       _refreshFromServer = refreshFromServer;

  factory SubscriptionRepository.supabase(SupabaseClient client) =>
      SubscriptionRepository(
        readState: () => client.rpc('my_subscription_state'),
        refreshFromServer: () async {
          await client.functions.invoke('subscription-refresh');
        },
      );

  final Future<Object?> Function() _readState;
  final Future<void> Function() _refreshFromServer;

  Future<SubscriptionState> fetch() async =>
      SubscriptionState.parse(await _readState());

  Future<void> refreshFromStore() => _refreshFromServer();
}
