import 'package:attune/features/games/word_hunt/services/word_hunt_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Local, matching Paint Ball and Snakes: each game owns its client
/// handle rather than depending on another feature's provider file.
final wordHuntClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final wordHuntGatewayProvider = Provider<WordHuntGateway>(
  (ref) => WordHuntService(ref.read(wordHuntClientProvider)),
);
