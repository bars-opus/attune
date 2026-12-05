import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who is signed in at the moment of the call. Overridden in tests.
final gamesSignedInNowProvider = Provider<String? Function()>(
  (ref) => () => ref.read(supabaseClientProvider).auth.currentUser?.id,
);

/// When the account signed in now is not the one the hub's reads were made
/// for, drops them: the account id, the relationship, the partner's name, the
/// games in progress and the live channel. Does nothing when they agree, or
/// when the account id was never read. Call after a frame, never in a build.
///
/// Those reads are kept for the app run, so after a sign-out and a sign-in
/// on the same phone (both partners testing on one device) they would go on
/// naming the first account. Dropped, each is read again for the account
/// signed in now when next watched.
///
/// Every game card is dropped too, the chat's included: a card's
/// viewerAnswered and partnerAnswered are the viewer's, so a card read for
/// the first account ("waiting on the partner") would tell the second it is
/// waiting, and shut it out of its turn until the partner moved.
///
/// Does nothing either when who is signed in cannot be told (no client to
/// ask).
void followGamesAccount(WidgetRef ref) {
  if (!ref.exists(currentUserIdProvider)) return;
  try {
    final now = ref.read(gamesSignedInNowProvider)();
    if (now == ref.read(currentUserIdProvider)) return;
  } catch (_) {
    return;
  }
  ref
    ..invalidate(currentUserIdProvider)
    ..invalidate(currentRelationshipIdProvider)
    ..invalidate(gamePartnerNameProvider)
    ..invalidate(activeGamesProvider)
    ..invalidate(gameSessionEventsProvider)
    ..invalidate(gameCardProvider);
}

/// Reads the partner's name again. The name on screen stays until the new one
/// is in.
///
/// A re-read keeps the name it had while the new one is on its way
/// (`valueOrNull` is the old name), so nothing flashes to "your partner".
void rereadGamePartnerName(WidgetRef ref) {
  ref.invalidate(gamePartnerNameProvider);
}
