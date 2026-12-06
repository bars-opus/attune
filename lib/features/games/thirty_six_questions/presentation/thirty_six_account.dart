import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Follows the account signed in now: when it is not the one the game's
/// cached id names, the reads kept for that first account are dropped.
///
/// The game's currentUserIdProvider reads the account once and keeps it for
/// the app run, and the relationship, the partner's name and where the
/// couple stands are read through it. After a sign-out and a sign-in on the
/// same phone they would go on naming the first account. Dropped, each is
/// read again for the account signed in now when next watched.
///
/// Does nothing while the account has not changed, or when who is signed
/// in cannot be told (no client to ask). Never call it while a widget is
/// building: it invalidates providers. True when it dropped them.
bool thirtySixFollowAccount(ProviderContainer container) {
  try {
    final now = container.read(thirtySixSignedInNowProvider)();
    if (now == container.read(currentUserIdProvider)) return false;
  } catch (_) {
    return false;
  }
  container
    ..invalidate(currentUserIdProvider)
    ..invalidate(currentRelationshipIdProvider)
    ..invalidate(partnerNameProvider)
    ..invalidate(thirtySixStandingProvider);
  return true;
}
