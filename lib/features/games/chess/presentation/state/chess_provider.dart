import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Local, matching Snakes: each game owns its client handle rather than
/// depending on another feature's provider file.
final chessClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final chessGatewayProvider = Provider<ChessGateway>(
  (ref) => ChessService(ref.read(chessClientProvider)),
);
