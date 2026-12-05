import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads the partner's name again. The name on screen stays until the new one
/// is in.
///
/// A re-read keeps the name it had while the new one is on its way
/// (`valueOrNull` is the old name), so nothing flashes to "your partner".
void rereadGamePartnerName(WidgetRef ref) {
  ref.invalidate(gamePartnerNameProvider);
}
