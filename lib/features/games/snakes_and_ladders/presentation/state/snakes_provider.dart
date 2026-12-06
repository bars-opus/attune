import 'package:attune/features/games/snakes_and_ladders/services/snakes_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Local, matching Paint Ball: the games each own their client handle
/// rather than depending on another feature's provider file.
final snakesClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final snakesGatewayProvider = Provider<SnakesGateway>(
  (ref) => SnakesService(ref.read(snakesClientProvider)),
);
