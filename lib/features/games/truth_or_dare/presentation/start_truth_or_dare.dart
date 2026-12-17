import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

/// Starts a game in [tone]. Returns the session's id, or null when it did
/// not start: no active relationship, Intimate declined, or an error
/// (already shown to the player).
///
/// The id is the couple's game already invited or under way, whatever its
/// tone, when there is one: the repository hands that back rather than
/// starting a second.
///
/// Opens nothing: where the game goes next is the caller's to decide. The
/// tone screen replaces itself with the game; the landing page pushes it.
Future<String?> startTruthOrDare(
  BuildContext context,
  WidgetRef ref, {
  required String tone,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context)!;
  final String? relationshipId;
  try {
    relationshipId = await ref.read(currentRelationshipIdProvider.future);
  } catch (_) {
    // The read is kept, error and all, for the rest of the app run unless
    // it is dropped: every later tap would fail the same way, silently.
    ref.invalidate(currentRelationshipIdProvider);
    if (context.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.games_truthOrDare_couldNotStart)),
      );
    }
    return null;
  }

  if (relationshipId == null) {
    if (!context.mounted) return null;
    messenger.showSnackBar(
      SnackBar(content: Text(l.games_truthOrDare_needsRelationship)),
    );
    return null;
  }

  // Subscriptions phase 3: Spicy and Intimate need Couples (the rows and
  // play-again both start here).
  if (premiumGameTones.contains(tone)) {
    if (!context.mounted) return null;
    if (!await ensurePremium(context, ref, PremiumNeed.couples)) return null;
  }

  if (tone == 'intimate') {
    if (!context.mounted) return null;
    final confirmed = await showDialog<bool>(
      context: context,
      // Asked over a game, whose screens are dark whatever the app is
      // doing; the route above it would otherwise take the app's theme.
      builder:
          (dialogContext) => Theme(
            data: gameMaterialTheme(dialogContext, truthOrDareTheme),
            child: AlertDialog(
              title: Text(l.games_truthOrDare_intimateDialogTitle),
              content: Text(l.games_truthOrDare_intimateDialogBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l.games_truthOrDare_cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l.games_truthOrDare_yesSetIntimate),
                ),
              ],
            ),
          ),
    );
    if (confirmed != true) return null;
  }

  try {
    final request = (relationshipId: relationshipId, tone: tone);
    // The create is cached by relationship and tone for the whole app run:
    // read again without being dropped, it would hand back the first game,
    // or the first error, instead of asking the server.
    ref.invalidate(createTruthOrDareSessionProvider(request));
    final session = await ref.read(
      createTruthOrDareSessionProvider(request).future,
    );
    return session.id;
  } catch (error) {
    // A start the server refused for want of a plan: the paywall.
    if (premiumNeedOf(error) != null && context.mounted) {
      showPremiumPaywall(context, PremiumNeed.couples);
      return null;
    }
    if (context.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.games_truthOrDare_couldNotStart)),
      );
    }
    return null;
  }
}
