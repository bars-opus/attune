import 'package:attune/features/games/pool/services/pool_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Local, matching Chess: each game owns its client handle rather than
/// depending on another feature's provider file.
final poolClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final poolGatewayProvider = Provider<PoolGateway>(
  (ref) => PoolService(ref.read(poolClientProvider)),
);
